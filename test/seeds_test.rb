# frozen_string_literal: true

require 'test_helper'

# db/seeds.rb sets the DataWedge defaults the scan partials read, without overriding a value an
# administrator already chose.
class SeedsTest < ActiveSupport::TestCase
  SEEDS = File.expand_path('../db/seeds.rb', __dir__)
  KEYS = %w[datawedge_kp_mode datawedge_scan_mode datawedge_ws_address datawedge_ws_port].freeze

  setup do
    ThecoreSettings::Setting.where(ns: 'main', key: KEYS).delete_all
    Settings.unload!
  end

  def run_seeds
    out, = capture_io { load SEEDS }
    Settings.unload!
    out
  end

  def rows
    ThecoreSettings::Setting.where(ns: 'main', key: KEYS).order(:key).pluck(:key, :raw)
  end

  test 'DEC-024 the defaults' do
    out = run_seeds

    assert_equal [%w[datawedge_kp_mode keypress], %w[datawedge_scan_mode auto],
                  %w[datawedge_ws_address 127.0.0.1], %w[datawedge_ws_port 12345]], rows
    assert_equal ['Loading ThecoreDataentryCommons seeds'] + KEYS.map { |k| "Seed setting main: #{k} written" },
                 out.lines.map(&:strip).grep(/Loading|Seed setting/)
  end

  test 'DEC-025 a value already set is kept' do
    Settings.datawedge_kp_mode = 'keydown'
    Settings.datawedge_ws_port = '9999'
    out = run_seeds

    assert_includes out, 'Seed setting main: datawedge_kp_mode kept'
    assert_includes out, 'Seed setting main: datawedge_scan_mode written'
    assert_includes out, 'Seed setting main: datawedge_ws_port kept'
    assert_equal [%w[datawedge_kp_mode keydown], %w[datawedge_scan_mode auto],
                  %w[datawedge_ws_address 127.0.0.1], %w[datawedge_ws_port 9999]], rows
  end
end
