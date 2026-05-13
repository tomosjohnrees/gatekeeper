require "rails_helper"
require "faraday"

RSpec.describe "POST /v1/user/check_status", type: :request do
  let(:idfa) { "8264148c-be95-4b2b-b260-6ee98dd53bf6" }
  let(:valid_params) { { idfa: idfa, rooted_device: false } }
  let(:redis) { Rails.application.config.redis }

  def post_check_status(params, headers: { "CF-IPCountry" => "GB" })
    post "/v1/user/check_status", params: params, as: :json, headers: headers
  end

  before { redis.flushdb }

  context "when the request is invalid" do
    it "returns 422 when idfa is missing" do
      post_check_status(valid_params.except(:idfa))

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq(
        "error" => "invalid_request",
        "details" => { "idfa" => [ "is required" ] }
      )
    end

    it "returns 422 when idfa is not a UUID" do
      post_check_status(valid_params.merge(idfa: "not-a-uuid"))

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq(
        "error" => "invalid_request",
        "details" => { "idfa" => [ "is not a valid IDFA" ] }
      )
    end

    it "returns 422 when rooted_device is missing" do
      post_check_status(valid_params.except(:rooted_device))

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq(
        "error" => "invalid_request",
        "details" => { "rooted_device" => [ "must be true or false" ] }
      )
    end

    it "returns 422 when rooted_device is not a boolean" do
      post_check_status(valid_params.merge(rooted_device: "yes"))

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq(
        "error" => "invalid_request",
        "details" => { "rooted_device" => [ "must be true or false" ] }
      )
    end
  end

  context "when every check passes" do
    before do
      redis.sadd("country_whitelist", "GB")
      stubs = Faraday::Adapter::Test::Stubs.new do |stub|
        stub.get(/\/api\/.+/) do
          [ 200, {}, JSON.generate("security" => { "vpn" => false, "proxy" => false, "tor" => false }) ]
        end
      end
      http = Faraday.new { |conn| conn.adapter(:test, stubs) }
      @original_vpnapi_client = Rails.application.config.vpnapi_client
      Rails.application.config.vpnapi_client = Vpnapi::Client.new(http: http, api_key: "test-key")

      post_check_status(valid_params)
    end

    after { Rails.application.config.vpnapi_client = @original_vpnapi_client }

    it "returns 200 with ban_status not_banned" do
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to eq("ban_status" => "not_banned")
    end

    it "persists the user with ban_status not_banned" do
      expect(User.find_by(idfa: idfa)).to have_attributes(ban_status: "not_banned")
    end

    it "writes an integrity log capturing the check result" do
      expect(IntegrityLog.last).to have_attributes(idfa: idfa, ban_status: "not_banned", country: "GB", vpn: false, proxy: false)
    end
  end

  context "when a check fails" do
    before do
      redis.sadd("country_whitelist", "GB")
      post_check_status(valid_params.merge(rooted_device: true))
    end

    it "returns 200 with ban_status banned" do
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to eq("ban_status" => "banned")
    end

    it "persists the user with ban_status banned" do
      expect(User.find_by(idfa: idfa)).to have_attributes(ban_status: "banned")
    end

    it "writes an integrity log capturing the failing check" do
      expect(IntegrityLog.last).to have_attributes(idfa: idfa, ban_status: "banned", rooted_device: true)
    end
  end
end
