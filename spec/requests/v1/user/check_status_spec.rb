require "rails_helper"

RSpec.describe "POST /v1/user/check_status", type: :request do
  it "returns 200" do
    post "/v1/user/check_status"

    expect(response).to have_http_status(:ok)
  end

  it "responds with a ban_status key" do
    post "/v1/user/check_status"

    expect(response.parsed_body).to have_key("ban_status")
  end
end
