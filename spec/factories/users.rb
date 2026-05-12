FactoryBot.define do
  factory :user do
    sequence(:idfa) { |n| "00000000-0000-0000-0000-#{n.to_s.rjust(12, "0")}" }
    ban_status { "not_banned" }

    trait :banned do
      ban_status { "banned" }
    end
  end
end
