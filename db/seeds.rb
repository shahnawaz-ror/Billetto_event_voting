if ENV["BILLETTO_API_KEY"].present? || ENV["BILLETTO_ACCESS_KEY_ID"].present?
  begin
    BillettoFetcher.new.call
  rescue BillettoFetcher::ApiError => e
    warn "Billetto API: #{e.message}"
  end
end
