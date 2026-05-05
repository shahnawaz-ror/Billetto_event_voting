require "net/http"
require "uri"
require "json"

class BillettoFetcher
  DEFAULT_ENDPOINTS = [
    "https://billetto.co.uk/api/v3/events"
  ].freeze

  class Error < StandardError; end
  class ApiError < Error; end

  def initialize(
    api_key: ENV["BILLETTO_ACCESS_KEY_ID"].presence || ENV["ACCESS_KEY_ID"].presence || ENV["BILLETTO_API_KEY"],
    access_key_secret: ENV["BILLETTO_ACCESS_KEY_SECRET"].presence || ENV["ACCESS_KEY_SECRET"],
    endpoint: ENV["BILLETTO_API_ENDPOINT"].presence,
    limit: 50,
    api_version: ENV["BILLETTO_API_VERSION"].presence
  )
    @api_key = api_key.to_s.strip
    @access_key_secret = access_key_secret.to_s.strip
    @limit = limit
    @api_version = api_version
    @endpoints = endpoint.present? ? [ endpoint ] : DEFAULT_ENDPOINTS
  end

  def call
    response = fetch_response
    ensure_json_response!(response)
    payload = JSON.parse(response.body)
    events = payload["events"] || payload["data"] || []
    raise ApiError, "Unexpected payload shape (no events array)" unless events.is_a?(Array)

    events.count { |raw| upsert_event!(raw) }
  end

  private

  attr_reader :api_key, :access_key_secret, :limit, :api_version, :endpoints

  def fetch_response
    errors = []
    endpoints.each do |endpoint|
      auth_strategies.each do |strategy|
        response = perform_request(endpoint, strategy)
        return response if response.is_a?(Net::HTTPSuccess)
        errors << build_error(endpoint, strategy, response)
      end
    end

    raise ApiError, "Billetto sync failed on all endpoints: #{errors.join(' | ')}"
  end

  def auth_strategies
    [
      {
        name: "x_api_key_secret",
        headers: (api_key.present? && access_key_secret.present?) ? {
          "X-API-Key" => api_key,
          "X-API-Secret" => access_key_secret
        } : {}
      },
      { name: "x_api_key", headers: api_key.present? ? { "X-API-Key" => api_key } : {} },
      { name: "bearer_api_key", headers: api_key.present? ? { "Authorization" => "Bearer #{api_key}" } : {} },
      { name: "bearer_secret", headers: access_key_secret.present? ? { "Authorization" => "Bearer #{access_key_secret}" } : {} },
      { name: "no_auth", headers: {} }
    ].reject { |strategy| strategy[:headers].blank? && strategy[:name] != "no_auth" }
  end

  def perform_request(endpoint, strategy)
    request_once(endpoint, strategy, follow_redirect: true)
  end

  def request_once(endpoint, strategy, follow_redirect:)
    uri = URI(endpoint)
    uri.query = URI.encode_www_form({ "limit" => limit })

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 30, open_timeout: 10) do |http|
      request = Net::HTTP::Get.new(uri)
      request["Accept"] = "application/json"
      request["Billetto-Version"] = api_version if api_version.present?
      strategy[:headers].each { |key, value| request[key] = value }
      http.request(request)
    end

    return response unless follow_redirect
    return response unless response.is_a?(Net::HTTPRedirection)

    location = response["location"].to_s
    return response if location.blank?

    redirected_endpoint = URI.join(endpoint, location).to_s
    request_once(redirected_endpoint, strategy, follow_redirect: false)
  end

  def build_error(endpoint, strategy, response)
    body_excerpt = response.body.to_s.gsub(/\s+/, " ").first(200)
    "#{endpoint} [#{strategy[:name]}] -> HTTP #{response.code}: #{body_excerpt}"
  end

  def ensure_json_response!(response)
    content_type = response["content-type"].to_s
    return if content_type.include?("json")

    excerpt = response.body.to_s.gsub(/\s+/, " ").first(200)
    raise ApiError, "Billetto returned non-JSON response (#{content_type.presence || 'unknown'}): #{excerpt}"
  end

  def upsert_event!(raw)
    external_id = raw["id"].to_s
    raise ApiError, "Event missing id" if external_id.blank?

    Event.find_or_initialize_by(external_id: external_id).tap do |event|
      event.title = raw["title"].to_s
      event.date = parse_time(raw["start_time"])
      event.image = extract_image_url(raw["image"])
      event.description = raw["description"].to_s
      event.save!
    end.persisted?
  end

  def parse_time(value)
    return if value.blank?

    Time.zone.parse(value.to_s)
  end

  def extract_image_url(image)
    case image
    when String then image.presence
    when Hash then image["url"] || image["original"] || image["cover"]
    else
      nil
    end
  end
end
