namespace :redis do
  desc "Replace the Redis country whitelist with the codes in config/country_whitelist.yml"
  task seed_country_whitelist: :environment do
    config = YAML.load_file(Rails.root.join("config/country_whitelist.yml"))
    codes = Array(config["countries"]).map { |code| code.to_s.strip.upcase }.reject(&:blank?)

    redis = Rails.application.config.redis
    redis.multi do |tx|
      tx.del(Eligibility::CountryWhitelist::REDIS_KEY)
      tx.sadd(Eligibility::CountryWhitelist::REDIS_KEY, codes) if codes.any?
    end

    puts "Seeded #{codes.size} country code(s) into Redis set '#{Eligibility::CountryWhitelist::REDIS_KEY}': #{codes.join(', ')}"
  end
end
