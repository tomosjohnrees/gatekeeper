module Checks
  module CountryWhitelistCheck
    def self.call(country_code:, whitelist: CountryWhitelist.new)
      country = country_code.to_s.strip.upcase.presence
      passed = country.present? && whitelist.include?(country)

      Result.new(passed: passed, metadata: { country: country })
    end
  end
end
