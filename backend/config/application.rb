require_relative "boot"
require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"
require "action_mailer/railtie"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups)

module FutureCore
  class Application < Rails::Application
    config.load_defaults 7.2
    config.api_only = true
    config.time_zone = "Asia/Jakarta"
    config.i18n.default_locale = :id
    config.active_record.default_timezone = :utc
    config.active_record.schema_format = :sql
    config.autoload_lib(ignore: %w[assets tasks])
    config.middleware.insert_before 0, Rack::Cors do
      allow do
        origins ENV.fetch("FRONTEND_ORIGIN", "http://localhost:3000")
        resource "/api/*", headers: :any, methods: %i[get post put patch delete options head]
      end
    end
  end
end
