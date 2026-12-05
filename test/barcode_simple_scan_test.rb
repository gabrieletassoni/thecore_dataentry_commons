require "test_helper"

# higher_level/barcode_simple_scan is the scan screen hosts render (thecore_example_check_items'
# check_items, thecore_tracker_tracks' follow_tracks). These tests render it the way a RailsAdmin
# action does and check the page it produces.
class BarcodeSimpleScanTest < ActiveSupport::TestCase
  # RailsAdmin actions render their view inside RailsAdmin::MainController: unqualified partials
  # resolve under rails_admin/main, and URLs come from the action name (rails_admin.<action>_path).
  class ScanController < ActionController::Base
    def self.controller_path = "rails_admin/main"
    def action_name = "dashboard"
  end

  DESKTOP = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36".freeze

  def render_page(template)
    Settings.datawedge_scan_mode = "kp"
    ScanController.renderer.new("HTTP_USER_AGENT" => DESKTOP).render(inline: template)
  end

  test "the scan screen brings its own modal, so a rejected scan can show its error" do
    html = render_page('<%= render "higher_level/barcode_simple_scan" %>')

    assert_includes html, "function openModal("
    assert_equal 1, html.scan('id="modal-interaction"').size
  end

  test "a screen that also renders the modal itself still gets one modal" do
    html = render_page(<<~ERB)
      <%= render "higher_level/barcode_simple_scan" %>
      <%= render "rails_admin/main/modal_interaction" %>
    ERB

    assert_equal 1, html.scan('id="modal-interaction"').size
    assert_equal 1, html.scan("function openModal(").size
  end

  test "the field is cleared after a scan and the data action posts the barcode that was sent" do
    html = render_page('<%= render "higher_level/barcode_simple_scan", hide_action: false %>')

    assert_includes html, 'if (cleanBarcode) $("#barcode").val("");'
    assert_not_includes html, '$("#barcode").empty()'
    assert_includes html, "lastBarcode = code.val();"
    assert_includes html, "barcode: (lastBarcode !== undefined ? lastBarcode : code.val()),"
  end

  test "opening the modal replaces the buttons' click handlers instead of adding to them" do
    html = render_page('<%= render "rails_admin/main/modal_interaction" %>')
    open_modal = html[/function openModal\(.*?\n  \}\n/m]

    assert open_modal, "openModal not found"
    assert_operator open_modal.index("$('#modal-interaction-primary').off('click');"), :<,
                    open_modal.index("$('#modal-interaction-primary').on('click'")
    assert_operator open_modal.index("$('#modal-interaction-secondary').off('click');"), :<,
                    open_modal.index("$('#modal-interaction-secondary').on('click'")
  end

  test "a WebSocket message that is not a scan is ignored" do
    Settings.datawedge_scan_mode = "ws"
    html = ScanController.renderer.new("HTTP_USER_AGENT" => DESKTOP).render(inline: '<%= render "rails_admin/main/ws" %>')

    assert_includes html, "if (results === null) {"
  end

  test "the data action works in WebSocket mode, where keyboard capture does not exist" do
    Settings.datawedge_scan_mode = "ws"
    html = ScanController.renderer.new("HTTP_USER_AGENT" => DESKTOP)
                         .render(inline: '<%= render "higher_level/barcode_simple_scan", hide_action: false %>')

    assert_not_includes html, "function manageScannedKeystrokes("
    assert_equal 2, html.scan('if (typeof manageScannedKeystrokes === "function")').size
  end
end
