require "rails_helper"

RSpec.describe Checks::RootedDeviceCheck do
  describe ".call" do
    it "fails when the device is rooted" do
      result = described_class.call(rooted_device: true)

      expect(result).to eq(Checks::Result.new(passed: false, metadata: { rooted_device: true }))
    end

    it "passes when the device is not rooted" do
      result = described_class.call(rooted_device: false)

      expect(result).to eq(Checks::Result.new(passed: true, metadata: { rooted_device: false }))
    end
  end
end
