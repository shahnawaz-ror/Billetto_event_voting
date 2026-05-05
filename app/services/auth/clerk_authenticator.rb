require "jwt"
require "net/http"
require "json"

module Auth
  class ClerkAuthenticator
    def initialize(token:)
      @token = token
    end

    def call
      return nil if token.blank?
      return nil if jwks_url.blank?

      payload, = JWT.decode(
        token,
        nil,
        true,
        {
          algorithms: [ "RS256" ],
          jwks: { keys: jwks_keys }
        }
      )
      payload["sub"]
    rescue JWT::DecodeError, JSON::ParserError
      nil
    end

    private

    attr_reader :token

    def jwks_url
      ENV["CLERK_JWKS_URL"]
    end

    def jwks_keys
      @jwks_keys ||= begin
        uri = URI(jwks_url)
        body = Net::HTTP.get(uri)
        json = JSON.parse(body)
        Array(json["keys"])
      end
    end
  end
end
