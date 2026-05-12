require "rails_helper"

RSpec.describe V1::User::CheckStatusRequest, type: :model do
  let(:valid_attributes) { { idfa: "8264148c-be95-4b2b-b260-6ee98dd53bf6", rooted_device: false } }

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
  end

  describe "#details" do
    it "exposes the error messages per invalid attribute" do
      check_status_request = described_class.new(idfa: nil, rooted_device: "yes")
      check_status_request.valid?

      expect(check_status_request.details).to eq(
        idfa: [ "is required" ],
        rooted_device: [ "must be true or false" ]
      )
    end
  end
end
