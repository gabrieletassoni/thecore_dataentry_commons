require "test_helper"

# db/seeds.rb sets the DataWedge defaults the scan partials read, without overriding a value an
# administrator already chose.
class SeedsTest < ActiveSupport::TestCase
  SEEDS = File.expand_path("../db/seeds.rb", __dir__)

  # Settings memoizes namespaces per process: drop the rows and the cache, so each test starts unset.
  setup do
    ThecoreSettings::Setting.where(ns: "main", key: %w[datawedge_kp_mode datawedge_scan_mode]).delete_all
    Settings.unload!
  end

  def run_seeds
    capture_io { load SEEDS }
    Settings.unload!
  end

  test "seeds the keypress mode and the automatic scan mode" do
    run_seeds

    assert_equal "keypress", Settings.datawedge_kp_mode
    assert_equal "auto", Settings.datawedge_scan_mode
  end

  test "keeps a scan mode already set" do
    Settings.datawedge_scan_mode = "ws"
    run_seeds

    assert_equal "ws", Settings.datawedge_scan_mode
  end
end
