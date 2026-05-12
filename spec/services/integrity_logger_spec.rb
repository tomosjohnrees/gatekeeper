require "rails_helper"

RSpec.describe IntegrityLogger do
  let(:adapter) { class_double(IntegrityLogger::Adapters::ActiveRecordAdapter, call: true) }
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

  before do
    @original_adapter = Rails.application.config.integrity_logger_adapter
    Rails.application.config.integrity_logger_adapter = adapter
  end

  after { Rails.application.config.integrity_logger_adapter = @original_adapter }

  it "forwards the payload to the configured adapter" do
    described_class.call(**payload)

    expect(adapter).to have_received(:call).with(payload)
  end
end
