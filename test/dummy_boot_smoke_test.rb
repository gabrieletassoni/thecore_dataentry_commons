require "test_helper"

# Guards against the dummy app silently failing to boot: the engine loads inside a Thecore stack
# (thecore_ui_rails_admin and its dependencies) and reaches its own test database.
class DummyBootSmokeTest < ActiveSupport::TestCase
  test "dummy app boots with the engine and reaches its own test database" do
    assert_includes Rails.application.railties.map(&:class), ThecoreDataentryCommons::Engine
    assert_equal "thecore_dataentry_commons_test", ActiveRecord::Base.connection_db_config.database
    assert_equal 1, ActiveRecord::Base.connection.select_value("SELECT 1").to_i
  end

  test "it has a version number" do
    assert_match(/\A\d+\.\d+\.\d+\z/, ThecoreDataentryCommons::VERSION)
  end
end
