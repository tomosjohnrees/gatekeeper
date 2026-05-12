require "rails_helper"

RSpec.describe CheckStatusRunner do
  def spy_check(result)
    Class.new do
      attr_reader :calls
      define_method(:initialize) { @calls = [] }
      define_method(:call) { |context| @calls << context; result }
      define_method(:called?) { @calls.any? }
    end.new
  end

  let(:passing_country) { spy_check(Checks::Result.new(passed: true, metadata: { country: "GB" })) }
  let(:passing_rooted)  { spy_check(Checks::Result.new(passed: true, metadata: { rooted_device: false })) }
  let(:passing_ip)      { spy_check(Checks::Result.new(passed: true, metadata: { vpn: false, proxy: false })) }

  let(:args) do
    { idfa: "1c5e9f7a-3d2b-4c8e-9f1a-2b3c4d5e6f70", rooted_device: false, ip: "203.0.113.42", country: "GB" }
  end

  describe ".call" do
    it "returns not_banned with full metadata when every check passes" do
      decision = described_class.call(
        **args,
        checks: [ passing_country, passing_rooted, passing_ip ]
      )

      expect(decision).to eq(
        CheckStatusRunner::Decision.new(
          ban_status: "not_banned",
          metadata: { country: "GB", proxy: false, vpn: false, rooted_device: false }
        )
      )
    end

    it "bans and skips later checks when an earlier check fails" do
      failing_country = spy_check(Checks::Result.new(passed: false, metadata: { country: "KP" }))

      decision = described_class.call(
        **args.merge(country: "KP"),
        checks: [ failing_country, passing_rooted, passing_ip ]
      )

      expect(decision.ban_status).to eq("banned")
      expect(passing_rooted.called?).to be(false)
      expect(passing_ip.called?).to be(false)
    end

    it "bans when the final check fails" do
      failing_ip = spy_check(Checks::Result.new(passed: false, metadata: { vpn: true, proxy: false }))

      decision = described_class.call(
        **args,
        checks: [ passing_country, passing_rooted, failing_ip ]
      )

      expect(decision.ban_status).to eq("banned")
    end

    it "leaves nil in the metadata for checks that didn't run" do
      failing_country = spy_check(Checks::Result.new(passed: false, metadata: { country: "KP" }))
      unreached_rooted = spy_check(Checks::Result.new(passed: true, metadata: { rooted_device: true }))
      unreached_ip = spy_check(Checks::Result.new(passed: true, metadata: { vpn: true, proxy: true }))

      decision = described_class.call(
        **args.merge(country: "KP"),
        checks: [ failing_country, unreached_rooted, unreached_ip ]
      )

      expect(decision.metadata).to eq(country: "KP", proxy: nil, vpn: nil, rooted_device: nil)
    end
  end
end
