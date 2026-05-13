require "rails_helper"

RSpec.describe Eligibility::CountryWhitelist do
  let(:redis) { Rails.application.config.redis }
  let(:whitelist) { described_class.new(redis: redis) }

  before { redis.flushdb }

  describe "#include?" do
    it "is true when the country has been added to the country_whitelist Redis Set" do
      redis.sadd("country_whitelist", "GB")

      expect(whitelist.include?("GB")).to be(true)
    end

    it "is false when the country is not in the country_whitelist Redis Set" do
      expect(whitelist.include?("KP")).to be(false)
    end
  end
end
