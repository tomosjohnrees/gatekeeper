module Checks
  class IpReputationCheck
    def initialize(client: Vpnapi::Client.new)
      @client = client
    end

    def call(context)
      response = @client.lookup(context.ip)
      return skipped_result if response.nil?

      proxy = response.proxy? || response.tor?

      Result.new(
        passed: [ response.vpn?, proxy ].none?,
        metadata: { vpn: response.vpn?, proxy: proxy }
      )
    end

    private

    def skipped_result
      Result.new(passed: true, metadata: { skipped: true })
    end
  end
end
