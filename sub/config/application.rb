require_relative "boot"

require "rails/all"

Bundler.require(*Rails.groups)

module SubApp
  class Application < Rails::Application
    config.load_defaults 8.0

    config.time_zone = "Tokyo"
    config.i18n.default_locale = :ja
    config.i18n.available_locales = [:en, :ja]
    config.i18n.enforce_available_locales = false
  end
end
