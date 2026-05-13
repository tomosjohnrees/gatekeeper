class Eligibility
  module Rules
    module Country
      def self.call(context, whitelist: CountryWhitelist.new)
        country = context.country.to_s.strip.upcase.presence
        passed = country.present? && whitelist.include?(country)

        Result.new(passed: passed, metadata: { country: country })
      end
    end
  end
end
