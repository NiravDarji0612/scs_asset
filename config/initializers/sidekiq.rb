require "sidekiq"
require "sidekiq/web"

redis_url = ENV.fetch("REDIS_URL", "redis://localhost:6379/0")

Sidekiq.configure_server do |config|
  config.redis = { url: redis_url }
end

Sidekiq.configure_client do |config|
  config.redis = { url: redis_url }
end

Sidekiq::Web.use Rack::Auth::Basic do |user, pass|
  user == ENV.fetch("SIDEKIQ_USER", "admin") &&
    pass == ENV.fetch("SIDEKIQ_PASSWORD", "admin")
end if Rails.env.production?
