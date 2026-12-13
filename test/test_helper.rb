# Configure Rails Environment
ENV["RAILS_ENV"] = "test"

require_relative "dummy/config/environment"
# The dummy app has no schema of its own: build the test database from the migrations the Thecore
# engines register on the app (thecore_settings, thecore_auth_commons, ...), as a host app does.
ActiveRecord::Migrator.migrations_paths = Rails.application.paths["db/migrate"].existent.uniq
ActiveRecord::Tasks::DatabaseTasks.migrate
require "rails/test_help"
require_relative "support/junit_report"
require_relative "support/scan_rendering"

class ActiveSupport::TestCase
  # Settings memoizes namespaces per process: start every test from an empty cache, so a value
  # rolled back with the previous test's transaction is not read back from memory.
  setup { Settings.unload! }
end
