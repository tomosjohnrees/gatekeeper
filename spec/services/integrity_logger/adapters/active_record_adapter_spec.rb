require "rails_helper"

RSpec.describe IntegrityLogger::Adapters::ActiveRecordAdapter do
  describe ".call" do
    let(:payload) do
      {
        idfa: "11111111-2222-3333-4444-555555555555",
        ban_status: "not_banned",
        ip: "203.0.113.7",
        rooted_device: false,
        country: "GB",
        proxy: false,
        vpn: false
      }
    end

    it "persists an IntegrityLog row with the given attributes" do
      expect { described_class.call(payload) }.to change(IntegrityLog, :count).by(1)
      expect(IntegrityLog.last).to have_attributes(payload)
    end
  end
end
