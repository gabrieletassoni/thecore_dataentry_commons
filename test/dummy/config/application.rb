require_relative "boot"

require "rails/all"

# Stub config.assets: sprockets/propshaft is not in this gem's bundle, but thecore_backend_commons
# (a transitive dependency through thecore_ui_rails_admin) sets `config.assets.prefix` at boot.
# Same stub as thecore_ui_rails_admin's and thecore_download_documents' dummy apps.
stub_class = Class.new do
  def method_missing(name, *args, &block)
    name_s = name.to_s
    return false if name_s.end_with?("?")
    return nil   if name_s.end_with?("=") || args.any? || block
    ivar = :"@_s_#{name_s.gsub(/\W/, "_")}"
    instance_variable_get(ivar) || instance_variable_set(ivar, self.class.new)
  end
  def respond_to_missing?(name, *) = name.to_s != "to_ary"
end

Rails::Application::Configuration.prepend(Module.new do
  define_method(:assets) { @_stub_assets ||= stub_class.new }
end)

Bundler.require(*Rails.groups)
require "thecore_dataentry_commons"

# The Thecore engines expect the host app to define Ability, ApplicationCable::Connection and a
# Devise User (thecore_auth_commons ships its own User; loading it needs Devise's ActiveRecord
# adapter first). Same preload as thecore_ui_rails_admin's dummy app.
require File.expand_path("../app/models/ability", __dir__)
require File.expand_path("../app/channels/application_cable/connection", __dir__)
ActiveSupport.on_load(:active_record) do
  require "devise/orm/active_record"
end

module Dummy
  class Application < Rails::Application
    config.load_defaults Rails::VERSION::STRING.to_f
    config.eager_load = false
  end
end
