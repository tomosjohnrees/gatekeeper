require "rails_helper"

RSpec.describe Checks::CountryWhitelistCheck do
  let(:whitelist) { Set["GB"] }

  describe ".call" do
    it "passes when the country is in the whitelist" do
      result = described_class.call(country_code: "GB", whitelist: whitelist)

      expect(result).to eq(Checks::Result.new(passed: true, metadata: { country: "GB" }))
    end

    it "fails when the country is not in the whitelist" do
      result = described_class.call(country_code: "KP", whitelist: whitelist)

      expect(result).to eq(Checks::Result.new(passed: false, metadata: { country: "KP" }))
    end

    it "upcases the country code before checking" do
      result = described_class.call(country_code: "gb", whitelist: whitelist)

      expect(result.passed).to be(true)
    end

    it "fails when the country is blank" do
      result = described_class.call(country_code: "", whitelist: whitelist)

      expect(result).to eq(Checks::Result.new(passed: false, metadata: { country: nil }))
    end

    it "fails when the country is nil" do
      result = described_class.call(country_code: nil, whitelist: whitelist)

      expect(result).to eq(Checks::Result.new(passed: false, metadata: { country: nil }))
    end
  end
end
