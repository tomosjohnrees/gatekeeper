require "rails_helper"
require "faraday"

RSpec.describe Vpnapi::Client do
  let(:redis) { Rails.application.config.redis }
  let(:ip) { "203.0.113.42" }
  let(:api_key) { "test-api-key" }
  let(:cache_key) { "vpnapi:lookup:#{ip}" }
  let(:payload) do
    {
      "ip" => ip,
      "security" => { "vpn" => false, "proxy" => false, "tor" => false, "relay" => false },
      "location" => { "country" => "United Kingdom", "country_code" => "GB" },
      "network" => { "network" => "203.0.113.0/24", "autonomous_system_organization" => "Example ISP" }
    }
  end
  let(:payload_json) { JSON.generate(payload) }

  before { redis.flushdb }

  def build_client(stubs)
    http = Faraday.new { |conn| conn.adapter(:test, stubs) }
    described_class.new(http: http, api_key: api_key)
  end

  describe "#lookup" do
    it "fetches from the API and returns a Response wrapping the parsed payload" do
      stubs = Faraday::Adapter::Test::Stubs.new do |stub|
        stub.get("/api/#{ip}") { [ 200, {}, payload_json ] }
      end

      result = build_client(stubs).lookup(ip)

      expect(result).to eq(Vpnapi::Response.new(body: payload))
    end

    it "sends the API key as a query parameter" do
      observed_key = nil
      stubs = Faraday::Adapter::Test::Stubs.new do |stub|
        stub.get("/api/#{ip}") do |env|
          observed_key = env.params["key"]
          [ 200, {}, payload_json ]
        end
      end

      build_client(stubs).lookup(ip)

      expect(observed_key).to eq(api_key)
    end

    it "caches successful responses for 24 hours" do
      stubs = Faraday::Adapter::Test::Stubs.new do |stub|
        stub.get("/api/#{ip}") { [ 200, {}, payload_json ] }
      end

      build_client(stubs).lookup(ip)

      expect(redis.get(cache_key)).to eq(payload_json)
      expect(redis.ttl(cache_key)).to be_within(5).of(24 * 60 * 60)
    end

    it "serves cached responses without hitting the API" do
      http_calls = 0
      stubs = Faraday::Adapter::Test::Stubs.new do |stub|
        stub.get("/api/#{ip}") do
          http_calls += 1
          [ 200, {}, payload_json ]
        end
      end
      client = build_client(stubs)

      client.lookup(ip)
      client.lookup(ip)

      expect(http_calls).to eq(1)
    end

    it "returns nil and does not cache on a 429 rate limit" do
      stubs = Faraday::Adapter::Test::Stubs.new do |stub|
        stub.get("/api/#{ip}") { [ 429, {}, "rate limited" ] }
      end

      result = build_client(stubs).lookup(ip)

      expect(result).to be_nil
      expect(redis.exists?(cache_key)).to be(false)
    end

    it "returns nil and does not cache on a 5xx server error" do
      stubs = Faraday::Adapter::Test::Stubs.new do |stub|
        stub.get("/api/#{ip}") { [ 503, {}, "service unavailable" ] }
      end

      result = build_client(stubs).lookup(ip)

      expect(result).to be_nil
      expect(redis.exists?(cache_key)).to be(false)
    end

    it "returns nil and does not cache on a timeout" do
      stubs = Faraday::Adapter::Test::Stubs.new do |stub|
        stub.get("/api/#{ip}") { raise Faraday::TimeoutError }
      end

      result = build_client(stubs).lookup(ip)

      expect(result).to be_nil
      expect(redis.exists?(cache_key)).to be(false)
    end

    it "returns nil and does not cache when the API returns malformed JSON" do
      stubs = Faraday::Adapter::Test::Stubs.new do |stub|
        stub.get("/api/#{ip}") { [ 200, {}, "<html>not json</html>" ] }
      end

      result = build_client(stubs).lookup(ip)

      expect(result).to be_nil
      expect(redis.exists?(cache_key)).to be(false)
    end
  end
end
