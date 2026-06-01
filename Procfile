web: bin/rails server -p ${PORT:-3000}
worker: bundle exec sidekiq -C config/sidekiq.yml
release: bin/rails db:migrate
