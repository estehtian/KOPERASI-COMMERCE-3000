FROM ruby:3.3-slim
RUN apt-get update -qq && apt-get install -y --no-install-recommends build-essential libpq-dev && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY Gemfile ./
RUN bundle install
COPY . .
ENV RAILS_ENV=production
EXPOSE 8080
CMD ["sh", "-c", "bin/rails db:prepare && bundle exec puma -b tcp://0.0.0.0:${PORT:-8080}"]
