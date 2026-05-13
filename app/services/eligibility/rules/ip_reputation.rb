class Eligibility
  module Rules
    module IpReputation
      def self.call(context, client: Rails.application.config.vpnapi_client)
        response = client.lookup(context.ip)
        return Result.new(passed: true, metadata: { skipped: true }) if response.nil?

        proxy = response.proxy? || response.tor?

        Result.new(
          passed: [ response.vpn?, proxy ].none?,
          metadata: { vpn: response.vpn?, proxy: proxy }
        )
      end
    end
  end
end
