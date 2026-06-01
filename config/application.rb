require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module ScsAsset
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.0

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    config.time_zone = ENV.fetch("APP_TIME_ZONE", "UTC")
    config.active_job.queue_adapter = :sidekiq

    config.generators do |g|
      g.test_framework nil
      g.helper false
      g.assets false
    end

    config.middleware.use Rack::Cors do
      allow do
        origins ENV.fetch("CORS_ORIGINS", "*").split(",")
        resource "/api/*",
                 headers: :any,
                 methods: %i[get post put patch delete options head],
                 expose: %w[Authorization]
      end
    end
  end
end
