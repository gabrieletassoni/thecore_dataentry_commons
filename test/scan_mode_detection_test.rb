# frozen_string_literal: true

require 'test_helper'

# rails_admin/main/_barcode_scan_mode_detection (ThecoreDataentryCommons.scan_mode) picks how
# barcodes arrive: "ws" (DataWedge WebSocket) or "kp" (keyboard emulation).
class ScanModeDetectionTest < ActiveSupport::TestCase
  include ScanRendering

  TABLET = 'Mozilla/5.0 (Linux; Android 11; ET51) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
  IPHONE = 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) ' \
           'Version/17.0 Mobile/15E148 Safari/604.1'
  AGENTS = [ANDROID_MOBILE, TABLET, IPHONE, DESKTOP, ''].freeze

  TEMPLATE = <<~ERB
    <%= render "rails_admin/main/barcode_scan_mode_detection" %>[type:<%= @type %>]
    <%= render "rails_admin/main/dataentry_commons_input_group" %>
  ERB

  def detected(mode, user_agent)
    render_page(TEMPLATE, mode: mode, user_agent: user_agent)[/\[type:(\w*)\]/, 1]
  end

  test 'DEC-009 auto uses the WebSocket only on an Android mobile browser' do
    assert_equal 'ws', detected('auto', ANDROID_MOBILE)
    assert_includes render_page(TEMPLATE, mode: 'auto', user_agent: ANDROID_MOBILE), 'id="connection"'
    [TABLET, IPHONE, DESKTOP, ''].each { |agent| assert_equal 'kp', detected('auto', agent), agent }
  end

  test 'DEC-010 a forced mode wins for every browser' do
    AGENTS.each do |agent|
      assert_equal 'kp', detected('kp', agent)
      assert_equal 'ws', detected('ws', agent)
    end
  end

  test 'DEC-011 no setting or a blank one means keyboard' do
    assert_equal 'kp', detected('', DESKTOP)
    ThecoreSettings::Setting.where(ns: 'main', key: 'datawedge_scan_mode').delete_all
    Settings.unload!
    html = ScanController.renderer.new('HTTP_USER_AGENT' => DESKTOP).render(inline: TEMPLATE)
    assert_equal 'kp', html[/\[type:(\w*)\]/, 1]
  end

  test 'DEC-012 the setting is case-insensitive and an unknown value means keyboard, with a warning' do
    assert_equal 'ws', detected('AUTO', ANDROID_MOBILE)
    assert_equal 'kp', detected(' Kp ', ANDROID_MOBILE)
    assert_equal 'ws', detected('WS', DESKTOP)

    log = StringIO.new
    previous = Rails.logger
    Rails.logger = ActiveSupport::Logger.new(log)
    assert_equal 'kp', detected('foo', ANDROID_MOBILE)
    assert_includes render_page('<%= render "higher_level/barcode_simple_scan" %>', mode: 'foo'),
                    'function manageScannedKeystrokes('
    assert_includes log.string, 'main.datawedge_scan_mode "foo" is not auto, kp or ws: using kp'
  ensure
    Rails.logger = previous if previous
  end
end
