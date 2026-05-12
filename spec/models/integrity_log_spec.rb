require "rails_helper"

RSpec.describe IntegrityLog, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:idfa) }
    it { is_expected.to validate_presence_of(:ban_status) }
  end
end
