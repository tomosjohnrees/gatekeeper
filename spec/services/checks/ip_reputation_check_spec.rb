require "rails_helper"

RSpec.describe Checks::IpReputationCheck do
  let(:context) do
    Checks::Context.new(idfa: "1c5e9f7a-3d2b-4c8e-9f1a-2b3c4d5e6f70", rooted_device: false, ip: "203.0.113.42", country: "GB")
  end

  def client_returning(response)
    Class.new do
      define_method(:lookup) { |_ip| response }
    end.new
  end

  def vpnapi_response(vpn: false, proxy: false, tor: false)
    Vpnapi::Response.new(body: {
      "security" => { "vpn" => vpn, "proxy" => proxy, "tor" => tor }
    })
  end

  describe "#call" do
    it "passes a clean IP and surfaces vpn, proxy" do
      check = described_class.new(client: client_returning(vpnapi_response))

      result = check.call(context)

      expect(result).to eq(
        Checks::Result.new(passed: true, metadata: { vpn: false, proxy: false })
      )
    end

    it "fails a VPN IP" do
      check = described_class.new(client: client_returning(vpnapi_response(vpn: true)))

      result = check.call(context)

      expect(result).to eq(
        Checks::Result.new(passed: false, metadata: { vpn: true, proxy: false })
      )
    end

    it "fails a proxy IP" do
      check = described_class.new(client: client_returning(vpnapi_response(proxy: true)))

      result = check.call(context)

      expect(result).to eq(
        Checks::Result.new(passed: false, metadata: { vpn: false, proxy: true })
      )
    end

    it "fails a Tor exit node and folds it into the proxy flag for logging" do
      check = described_class.new(client: client_returning(vpnapi_response(tor: true)))

      result = check.call(context)

      expect(result).to eq(
        Checks::Result.new(passed: false, metadata: { vpn: false, proxy: true })
      )
    end

    it "passes when the client returns nil and marks the check as skipped" do
      check = described_class.new(client: client_returning(nil))

      result = check.call(context)

      expect(result).to eq(
        Checks::Result.new(passed: true, metadata: { skipped: true })
      )
    end
  end
end
