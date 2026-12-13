# frozen_string_literal: true

require 'test_helper'

# The engine loads inside a Thecore stack (thecore_ui_rails_admin and its dependencies) and
# reaches its own test database.
class DummyBootSmokeTest < ActiveSupport::TestCase
  GEM_ROOT = File.expand_path('..', __dir__)

  test 'DEC-028 requiring the gem loads the engine, Browser and thecore_ui_rails_admin; no route' do
    assert_includes Rails.application.railties.map(&:class), ThecoreDataentryCommons::Engine
    assert defined?(Browser)
    assert defined?(ThecoreUiRailsAdmin)
    assert_not File.exist?(File.join(GEM_ROOT, 'config/routes.rb'))
    assert_equal 'thecore_dataentry_commons_test', ActiveRecord::Base.connection_db_config.database
    assert_match(/\A\d+\.\d+\.\d+\z/, ThecoreDataentryCommons::VERSION)
  end

  test 'DEC-029 no migrations path, no dead partials' do
    assert_not_includes Rails.application.config.paths['db/migrate'].to_a, File.join(GEM_ROOT, 'db/migrate')
    assert_not File.exist?(File.join(GEM_ROOT, 'config/initializers/add_to_db_migrations.rb'))
    assert_not File.exist?(File.join(GEM_ROOT, 'app/views/thecore_utils/_html_helpers.html.erb'))
    %w[CLAUDE.md docs/agents/issue-tracker.md docs/agents/triage-labels.md docs/agents/domain.md].each do |doc|
      assert File.exist?(File.join(GEM_ROOT, doc)), doc
    end
  end
end
