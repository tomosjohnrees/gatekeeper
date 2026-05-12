class IntegrityLog < ApplicationRecord
  validates :idfa, :ban_status, presence: true
end
