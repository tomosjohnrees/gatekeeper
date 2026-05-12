require "rails_helper"

RSpec.describe User, type: :model do
  describe "validations" do
    it "rejects duplicate idfa" do
      create(:user, idfa: "shared-idfa")
      expect(build(:user, idfa: "shared-idfa")).not_to be_valid
    end

    it "requires ban_status to be a known value" do
      user = build(:user)
      user.ban_status = "frozen"
      expect(user).not_to be_valid
      expect(user.errors[:ban_status]).to be_present
    end
  end

  describe "defaults" do
    it "defaults ban_status to not_banned" do
      user = User.create!(idfa: "fresh-idfa")
      expect(user.ban_status).to eq("not_banned")
    end
  end
end
