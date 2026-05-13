require "rails_helper"

RSpec.describe User::StatusCheck do
  let(:idfa) { "8264148c-be95-4b2b-b260-6ee98dd53bf6" }
  let(:context) do
    Eligibility::Context.new(idfa: idfa, rooted_device: false, ip: "203.0.113.42", country: "GB")
  end

  let(:eligibility_spy) do
    Class.new do
      attr_reader :calls
      def initialize = @calls = []
      def call(context) = (@calls << context)
      def called? = @calls.any?
    end.new
  end

  describe ".call" do
    it "skips eligibility for an already-banned user" do
      create(:user, :banned, idfa: idfa)

      described_class.call(context: context, eligibility: eligibility_spy)

      expect(eligibility_spy.called?).to be(false)
    end
  end
end
