require "rails_helper"

RSpec.describe Eligibility do
  def spy_rule(result)
    Class.new do
      attr_reader :calls
      define_method(:initialize) { @calls = [] }
      define_method(:call) { |context| @calls << context; result }
      define_method(:called?) { @calls.any? }
    end.new
  end

  let(:passing_country) { spy_rule(Eligibility::Result.new(passed: true, metadata: { country: "GB" })) }
  let(:passing_rooted)  { spy_rule(Eligibility::Result.new(passed: true, metadata: { rooted_device: false })) }
  let(:passing_ip)      { spy_rule(Eligibility::Result.new(passed: true, metadata: { vpn: false, proxy: false })) }

  let(:context) do
    Eligibility::Context.new(idfa: "1c5e9f7a-3d2b-4c8e-9f1a-2b3c4d5e6f70", rooted_device: false, ip: "203.0.113.42", country: "GB")
  end

  describe "#call" do
    it "passes with merged metadata when every rule passes" do
      eligibility = described_class.new(rules: [ passing_country, passing_rooted, passing_ip ])

      result = eligibility.call(context)

      expect(result).to eq(
        Eligibility::Result.new(passed: true, metadata: { country: "GB", rooted_device: false, vpn: false, proxy: false })
      )
    end

    it "fails fast and skips later rules when an earlier rule fails" do
      failing_country = spy_rule(Eligibility::Result.new(passed: false, metadata: { country: "KP" }))
      eligibility = described_class.new(rules: [ failing_country, passing_rooted, passing_ip ])

      result = eligibility.call(context)

      expect(result.passed).to be(false)
      expect(passing_rooted.called?).to be(false)
      expect(passing_ip.called?).to be(false)
    end

    it "fails when the final rule fails" do
      failing_ip = spy_rule(Eligibility::Result.new(passed: false, metadata: { vpn: true, proxy: false }))
      eligibility = described_class.new(rules: [ passing_country, passing_rooted, failing_ip ])

      result = eligibility.call(context)

      expect(result.passed).to be(false)
    end

    it "raises when a later rule would overwrite an earlier rule's metadata key" do
      first  = spy_rule(Eligibility::Result.new(passed: true, metadata: { country: "GB" }))
      second = spy_rule(Eligibility::Result.new(passed: true, metadata: { country: "FR" }))
      eligibility = described_class.new(rules: [ first, second ])

      expect { eligibility.call(context) }.to raise_error(/duplicate metadata key: country/)
    end

    it "omits metadata keys from rules that didn't run" do
      failing_country = spy_rule(Eligibility::Result.new(passed: false, metadata: { country: "KP" }))
      unreached_rooted = spy_rule(Eligibility::Result.new(passed: true, metadata: { rooted_device: true }))
      eligibility = described_class.new(rules: [ failing_country, unreached_rooted ])

      result = eligibility.call(context)

      expect(result.metadata).to eq(country: "KP")
    end
  end
end
