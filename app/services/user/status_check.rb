class User
  class StatusCheck
    def self.call(...) = new(...).call

    def initialize(context:,
                   eligibility: Eligibility.new,
                   logger: IntegrityLogger)
      @context = context
      @eligibility = eligibility
      @logger = logger
    end

    def call
      return "banned" if banned_user?

      @eligibility_result = @eligibility.call(@context)

      User.transaction do
        user.assign_attributes(ban_status: ban_status)
        log if log_required?
        user.save!
      end

      ban_status
    end

    private

    def user
      @user ||= User.find_or_initialize_by(idfa: @context.idfa)
    end

    def banned_user?
      user.persisted? && user.banned?
    end

    def ban_status
      @eligibility_result.passed ? "not_banned" : "banned"
    end

    def log_required?
      user.new_record? || user.ban_status_changed?
    end

    def log
      @logger.call(
        idfa: user.idfa,
        ban_status: ban_status,
        ip: @context.ip,
        rooted_device: @context.rooted_device,
        country: @eligibility_result.metadata[:country],
        proxy: @eligibility_result.metadata[:proxy],
        vpn: @eligibility_result.metadata[:vpn]
      )
    end
  end
end
