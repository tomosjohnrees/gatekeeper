require "rails_helper"

RSpec.describe "POST /v1/user/check_status", type: :request do
  let(:valid_params) { { idfa: "8264148c-be95-4b2b-b260-6ee98dd53bf6", rooted_device: false } }

  def post_check_status(params)
    post "/v1/user/check_status", params: params, as: :json
  end

  context "with a valid request" do
    it "returns 200" do
      post_check_status(valid_params)

      expect(response).to have_http_status(:ok)
    end

    it "responds with a ban_status key" do
      post_check_status(valid_params)

      expect(response.parsed_body).to have_key("ban_status")
    end
  end

  context "when idfa is missing" do
    it "returns 422 with an invalid_request error" do
      post_check_status(valid_params.except(:idfa))

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq(
        "error" => "invalid_request",
        "details" => { "idfa" => [ "is required" ] }
      )
    end
  end

  context "when idfa is not a UUID" do
    it "returns 422 with an invalid_request error" do
      post_check_status(valid_params.merge(idfa: "not-a-uuid"))

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq(
        "error" => "invalid_request",
        "details" => { "idfa" => [ "is not a valid IDFA" ] }
      )
    end
  end

  context "when rooted_device is missing" do
    it "returns 422 with an invalid_request error" do
      post_check_status(valid_params.except(:rooted_device))

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq(
        "error" => "invalid_request",
        "details" => { "rooted_device" => [ "must be true or false" ] }
      )
    end
  end

  context "when rooted_device is not a boolean" do
    it "returns 422 with an invalid_request error" do
      post_check_status(valid_params.merge(rooted_device: "yes"))

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq(
        "error" => "invalid_request",
        "details" => { "rooted_device" => [ "must be true or false" ] }
      )
    end
  end
end
