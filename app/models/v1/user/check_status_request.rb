module V1
  module User
    class CheckStatusRequest
      include ActiveModel::Model
      include ActiveModel::Attributes

      UUID_FORMAT = /\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i

      attribute :idfa, :string
      attribute :rooted_device

      validates :idfa, presence: { message: "is required" }
      validates :idfa, format: { with: UUID_FORMAT, message: "is not a valid IDFA" }, if: -> { idfa.present? }
      validates :rooted_device, inclusion: { in: [ true, false ], message: "must be true or false" }

      def details
        errors.messages
      end
    end
  end
end
