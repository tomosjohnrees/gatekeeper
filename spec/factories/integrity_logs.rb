FactoryBot.define do
  factory :integrity_log do
    sequence(:idfa) { |n| "00000000-0000-0000-0000-#{n.to_s.rjust(12, "0")}" }
    ban_status { "not_banned" }
    ip { "203.0.113.7" }
    rooted_device { false }
    country { "GB" }
    proxy { false }
    vpn { false }
  end
end
