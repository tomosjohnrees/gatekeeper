require "rails_helper"

RSpec.describe User, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:idfa) }
    it { is_expected.to define_enum_for(:ban_status).with_values(not_banned: "not_banned", banned: "banned").backed_by_column_of_type(:string) }

    it "rejects duplicate idfa" do
      create(:user, idfa: "6FFB9C9C-21D6-4F3C-AE3B-9DA46F0F8B6E")
      expect(build(:user, idfa: "6FFB9C9C-21D6-4F3C-AE3B-9DA46F0F8B6E")).not_to be_valid
    end
  end

  describe "defaults" do
    it "defaults ban_status to not_banned" do
      user = User.create!(idfa: "A1B2C3D4-E5F6-4A7B-8C9D-0E1F2A3B4C5D")
      expect(user.ban_status).to eq("not_banned")
    end
  end
end
