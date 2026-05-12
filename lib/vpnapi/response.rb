module Vpnapi
  Response = Data.define(:body) do
    def vpn?   = body.dig("security", "vpn") == true
    def proxy? = body.dig("security", "proxy") == true
    def tor?   = body.dig("security", "tor") == true
  end
end
