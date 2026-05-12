require "faraday"

module Vpnapi
  class Client
    BASE_URL = "https://vpnapi.io".freeze
    CACHE_TTL = 1.day.to_i
    OPEN_TIMEOUT = 2
    READ_TIMEOUT = 3

    def initialize(
      http: self.class.default_http,
      cache: Rails.application.config.redis,
      api_key: ENV["VPNAPI_KEY"]
    )
      @http = http
      @cache = cache
      @api_key = api_key
    end

    def lookup(ip)
      cached = @cache.get(cache_key(ip))
      return Response.new(body: JSON.parse(cached)) if cached.present?

      response = @http.get("/api/#{ip}", key: @api_key)
      return nil unless response.success?

      body = JSON.parse(response.body)
      @cache.setex(cache_key(ip), CACHE_TTL, response.body)
      Response.new(body: body)
    rescue Faraday::Error, JSON::ParserError
      nil
    end

    def self.default_http
      Faraday.new(url: BASE_URL) do |conn|
        conn.options.open_timeout = OPEN_TIMEOUT
        conn.options.timeout = READ_TIMEOUT
      end
    end

    private

    def cache_key(ip)
      "vpnapi:lookup:#{ip}"
    end
  end
end
