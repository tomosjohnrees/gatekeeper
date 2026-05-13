require "rails_helper"

RSpec.describe Eligibility::Rules::Country do
  let(:whitelist) { Set["GB"] }

  def context(country)
    Eligibility::Context.new(idfa: "1c5e9f7a-3d2b-4c8e-9f1a-2b3c4d5e6f70", rooted_device: false, ip: "203.0.113.42", country: country)
  end

  describe ".call" do
    it "passes when the country is in the whitelist" do
      result = described_class.call(context("GB"), whitelist: whitelist)

      expect(result).to eq(Eligibility::Result.new(passed: true, metadata: { country: "GB" }))
    end

    it "fails when the country is not in the whitelist" do
      result = described_class.call(context("KP"), whitelist: whitelist)

      expect(result).to eq(Eligibility::Result.new(passed: false, metadata: { country: "KP" }))
    end

    it "upcases the country code before checking" do
      result = described_class.call(context("gb"), whitelist: whitelist)

      expect(result.passed).to be(true)
    end

    it "fails when the country is blank" do
      result = described_class.call(context(""), whitelist: whitelist)

      expect(result).to eq(Eligibility::Result.new(passed: false, metadata: { country: nil }))
    end

    it "fails when the country is nil" do
      result = described_class.call(context(nil), whitelist: whitelist)

      expect(result).to eq(Eligibility::Result.new(passed: false, metadata: { country: nil }))
    end
  end
end
