require "test_helper"

# rails_admin/main/_barcode_scan_mode_detection picks how barcodes arrive: "ws" (DataWedge
# WebSocket) on an Android mobile browser when the scan mode setting is "auto", "kp" (keyboard
# emulation) on any other browser, or the mode the setting forces.
class ScanModeDetectionTest < ActiveSupport::TestCase
  ANDROID_MOBILE = "Mozilla/5.0 (Linux; Android 11; TC52) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36".freeze
  DESKTOP = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36".freeze

  # Renders the detection partial and then the input group, which shows the WebSocket connection
  # badge only in "ws" mode; the detected type is printed between markers.
  TEMPLATE = <<~ERB.freeze
    <%= render "rails_admin/main/barcode_scan_mode_detection" %>[type:<%= @type %>]
    <%= render "rails_admin/main/dataentry_commons_input_group" %>
  ERB

  def render_for(user_agent)
    ActionController::Base.renderer.new("HTTP_USER_AGENT" => user_agent).render(inline: TEMPLATE)
  end

  def detected_type(html)
    html[/\[type:(\w*)\]/, 1]
  end

  test "auto mode uses the WebSocket on an Android mobile browser" do
    Settings.datawedge_scan_mode = "auto"
    html = render_for(ANDROID_MOBILE)

    assert_equal "ws", detected_type(html)
    assert_includes html, 'id="connection"'
  end

  test "auto mode uses keyboard emulation on a desktop browser" do
    Settings.datawedge_scan_mode = "auto"
    html = render_for(DESKTOP)

    assert_equal "kp", detected_type(html)
    assert_not_includes html, 'id="connection"'
  end

  test "a forced mode wins over the browser" do
    Settings.datawedge_scan_mode = "kp"
    assert_equal "kp", detected_type(render_for(ANDROID_MOBILE))

    Settings.datawedge_scan_mode = "ws"
    assert_equal "ws", detected_type(render_for(DESKTOP))
  end
end
