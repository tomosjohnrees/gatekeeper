module CheckStatusRunner
  Decision = Data.define(:ban_status, :metadata)

  DEFAULT_METADATA = { country: nil, proxy: nil, vpn: nil, rooted_device: nil }.freeze

  CHECKS = [
    Checks::CountryWhitelistCheck,
    Checks::RootedDeviceCheck,
    Checks::IpReputationCheck.new
  ].freeze

  def self.call(idfa:, rooted_device:, ip:, country:, checks: CHECKS)
    context = Checks::Context.new(idfa: idfa, rooted_device: rooted_device, ip: ip, country: country)
    metadata = DEFAULT_METADATA.dup

    checks.each do |check|
      result = check.call(context)
      metadata.merge!(result.metadata)
      return Decision.new(ban_status: "banned", metadata: metadata) unless result.passed
    end

    Decision.new(ban_status: "not_banned", metadata: metadata)
  end
end
