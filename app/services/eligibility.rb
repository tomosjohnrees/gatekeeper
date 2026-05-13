class Eligibility
  Result = Data.define(:passed, :metadata)

  DEFAULT_RULES = [
    Rules::Country,
    Rules::RootedDevice,
    Rules::IpReputation
  ].freeze

  def initialize(rules: DEFAULT_RULES)
    @rules = rules
  end

  def call(context)
    metadata = {}

    @rules.each do |rule|
      result = rule.call(context)
      metadata.merge!(result.metadata) { |key, *| raise "duplicate metadata key: #{key}" }
      return Result.new(passed: false, metadata: metadata) unless result.passed
    end

    Result.new(passed: true, metadata: metadata)
  end
end
