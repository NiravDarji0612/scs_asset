source "https://rubygems.org"

# Core
gem "rails", "~> 8.0.5"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"
gem "bootsnap", require: false
gem "propshaft"

# Frontend
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "tailwindcss-rails", "~> 3.0"
gem "jbuilder"
gem "image_processing", "~> 1.2"

# Auth / Authorization
gem "devise", "~> 4.9"
gem "pundit", "~> 2.3"

# Background jobs / cache
gem "sidekiq", "~> 7.3"
gem "redis", "~> 5.0"

# Auditing
gem "paper_trail", "~> 16.0"

# Pagination & search
gem "pagy", "~> 43.4"
gem "ransack", "~> 4.2"

# File storage (S3 optional)
gem "aws-sdk-s3", require: false

# API
gem "rack-cors"

# Charts
gem "chartkick"
gem "groupdate"

# Deployment
gem "kamal", require: false
gem "thruster", require: false

# Time zones on Windows / JRuby
gem "tzinfo-data", platforms: %i[windows jruby]

group :development, :test do
  gem "debug", platforms: %i[mri windows], require: "debug/prelude"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem "dotenv-rails"
  gem "factory_bot_rails"
  gem "faker"
end

group :development do
  gem "web-console"
  gem "letter_opener"
end

group :test do
  gem "capybara"
  gem "selenium-webdriver"
end
