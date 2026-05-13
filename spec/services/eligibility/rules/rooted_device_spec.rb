require "rails_helper"

RSpec.describe Eligibility::Rules::RootedDevice do
  def context(rooted_device)
    Eligibility::Context.new(idfa: "1c5e9f7a-3d2b-4c8e-9f1a-2b3c4d5e6f70", rooted_device: rooted_device, ip: "203.0.113.42", country: "GB")
  end

  describe ".call" do
    it "fails when the device is rooted" do
      result = described_class.call(context(true))

      expect(result).to eq(Eligibility::Result.new(passed: false, metadata: { rooted_device: true }))
    end

    it "passes when the device is not rooted" do
      result = described_class.call(context(false))

      expect(result).to eq(Eligibility::Result.new(passed: true, metadata: { rooted_device: false }))
    end
  end
end
