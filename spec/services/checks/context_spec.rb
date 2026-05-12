require "rails_helper"

RSpec.describe Checks::Context do
  def context(rooted_device:)
    described_class.new(
      idfa: "1c5e9f7a-3d2b-4c8e-9f1a-2b3c4d5e6f70",
      rooted_device: rooted_device,
      ip: "203.0.113.42",
      country: "GB"
    )
  end

  describe "#rooted?" do
    it "is true when the device is rooted" do
      expect(context(rooted_device: true).rooted?).to be(true)
    end

    it "is false when the device is not rooted" do
      expect(context(rooted_device: false).rooted?).to be(false)
    end
  end

  describe "#not_rooted?" do
    it "is true when the device is not rooted" do
      expect(context(rooted_device: false).not_rooted?).to be(true)
    end

    it "is false when the device is rooted" do
      expect(context(rooted_device: true).not_rooted?).to be(false)
    end
  end
end
