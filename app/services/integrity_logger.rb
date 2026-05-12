module IntegrityLogger
  def self.call(idfa:, ban_status:, ip:, rooted_device:, country:, proxy:, vpn:,
                adapter: Rails.application.config.integrity_logger_adapter)
    adapter.call(
      idfa: idfa,
      ban_status: ban_status,
      ip: ip,
      rooted_device: rooted_device,
      country: country,
      proxy: proxy,
      vpn: vpn
    )
  end
end
