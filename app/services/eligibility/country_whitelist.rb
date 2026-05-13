class Eligibility
  class CountryWhitelist
    REDIS_KEY = "country_whitelist"

    def initialize(redis: Rails.application.config.redis)
      @redis = redis
    end

    def include?(country_code)
      @redis.sismember(REDIS_KEY, country_code)
    end
  end
end
