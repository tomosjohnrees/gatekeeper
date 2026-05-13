require "rails_helper"

RSpec.describe Eligibility::Context, type: :model do
  let(:valid_attributes) do
    { idfa: "8264148c-be95-4b2b-b260-6ee98dd53bf6", rooted_device: false, ip: "203.0.113.42", country: "GB" }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:idfa).with_message("is required") }
    it { is_expected.to allow_value("8264148c-be95-4b2b-b260-6ee98dd53bf6").for(:idfa) }
    it { is_expected.not_to allow_value("not-a-uuid").for(:idfa).with_message("is not a valid IDFA") }

    it { is_expected.to allow_value(true).for(:rooted_device) }
    it { is_expected.to allow_value(false).for(:rooted_device) }
    it { is_expected.not_to allow_value("yes").for(:rooted_device).with_message("must be true or false") }
    it { is_expected.not_to allow_value(nil).for(:rooted_device).with_message("must be true or false") }

    it "is valid with a UUID idfa and a boolean rooted_device" do
      expect(described_class.new(valid_attributes)).to be_valid
    end

    it "does not require ip or country" do
      expect(described_class.new(valid_attributes.merge(ip: nil, country: nil))).to be_valid
    end
  end

  describe "#details" do
    it "exposes the error messages per invalid attribute" do
      context = described_class.new(idfa: nil, rooted_device: "yes")
      context.valid?

      expect(context.details).to eq(
        idfa: [ "is required" ],
        rooted_device: [ "must be true or false" ]
      )
    end
  end

  def context_for_rooted(rooted_device)
    described_class.new(valid_attributes.merge(rooted_device: rooted_device))
  end

  describe "#rooted?" do
    it "is true when the device is rooted" do
      expect(context_for_rooted(true).rooted?).to be(true)
    end

    it "is false when the device is not rooted" do
      expect(context_for_rooted(false).rooted?).to be(false)
    end
  end

  describe "#not_rooted?" do
    it "is true when the device is not rooted" do
      expect(context_for_rooted(false).not_rooted?).to be(true)
    end

    it "is false when the device is rooted" do
      expect(context_for_rooted(true).not_rooted?).to be(false)
    end
  end
end
