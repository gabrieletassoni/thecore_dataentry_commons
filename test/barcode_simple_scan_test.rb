# frozen_string_literal: true

require 'test_helper'

# higher_level/barcode_simple_scan, the scan screen hosts render (thecore_example_check_items'
# check_items, thecore_tracker_tracks' follow_tracks). JavaScript runs in no browser here: the
# tests check the script the page gets; a host system test drives it in a browser.
class BarcodeSimpleScanTest < ActiveSupport::TestCase
  include ScanRendering

  test 'DEC-001 the screen has its parts in keyboard mode' do
    html = scan_screen

    assert_includes html, 'id="barcode"'
    assert_includes html, 'placeholder="Manual input"'
    assert_includes html, '>Send</button>'
    assert_includes html, 'Loading'
    %w[info-container data-info data-content].each { |id| assert_includes html, %(id="#{id}") }
    assert_equal 1, html.scan('id="modal-interaction"').size
    assert_equal 1, html.scan('function openModal(').size
    assert_includes html, 'function manageScannedKeystrokes('
    assert_not_includes html, 'id="connection"'
  end

  test 'DEC-001 in WebSocket mode the connection badge and the WebSocket script replace the keyboard one' do
    html = scan_screen(mode: 'ws')

    assert_includes html, '<div id="connection" class="input-group-prepend bg-danger">'
    assert_includes html, 'function thecoreWsInit('
    assert_not_includes html, 'function manageScannedKeystrokes('
  end

  test 'DEC-002 send is a GET to the action route with the barcode and additionalData' do
    html = scan_screen

    assert_includes html, 'var additionalData = {};'
    assert_includes html, "code.prop('disabled', true);"
    assert_includes html, "lastBarcode = code.val();"
    assert_match(%r{\$\.get\('/app/', \{\s*barcode: lastBarcode,\s*parameters: additionalData\s*\}\)}, html)
  end

  test 'DEC-003 a successful scan shows info and the barcode, clears the field and calls barcodeScannedThen' do
    html = scan_screen

    assert_includes html, '.then(barcodeScannedSuccess).done(barcodeScannedThen).fail(barcodeScannedFailure)'
    assert_includes html, 'returnedData = data;'
    assert_includes html, '$("#data-info").html(data.info);'
    assert_includes html, 'var cleanBarcode = true;'
    assert_includes html, 'if (cleanBarcode) $("#barcode").val("");'
    assert_includes html, 'function barcodeScannedThen(appended){}'
  end

  test 'DEC-004 the scanned barcode is inserted as text' do
    html = scan_screen

    assert_includes html, 'return $("<span>").text(data.barcode);'
    assert_not_includes html, '"<span>" + data.barcode'
  end

  test 'DEC-005 a rejected scan opens the error modal with the caller buttons' do
    html = scan_screen

    assert_includes html, 'primary = window[errorObj.responseJSON.primary_btn];'
    assert_includes html, 'secondary = window[errorObj.responseJSON.secondary_btn];'
    assert_includes html, 'openModal("Error", errorObj.responseJSON.error, primary, secondary);'
    assert_includes html, "if(!primary && !secondary)\n            resetAll();"
  end

  test 'DEC-006 the data action posts to the action route and puts back only its own key handler' do
    html = scan_screen(hide_action: false)

    assert_includes html, 'dataAction.init();'
    assert_match(%r{\$\.post\('/app/', \{\s*barcode: \(lastBarcode !== undefined \? lastBarcode : code\.val\(\)\),\s*parameters: additionalData,\s*what_to_do: "data-action",\s*data: returnedData}, html)
    assert_includes html, 'class="btn btn-danger col-lg-12"'
    assert_includes html, '>Process</button>'
    assert_includes html, "openModal('Success', data.message || data.info);"
    assert_equal 3, html.scan('typeof manageScannedKeystrokes === "function"').size
    assert_not_includes html, "$(window).off('keydown');"
  end

  test 'DEC-006 the data action works in WebSocket mode, where keyboard capture does not exist' do
    html = scan_screen(mode: 'ws', hide_action: false)

    assert_not_includes html, 'function manageScannedKeystrokes('
    assert_includes html, 'dataAction.init();'
  end

  test 'DEC-007 start_disabled unbinds send and starts no capture; hide_action keeps the data action away' do
    disabled = scan_screen(start_disabled: true)
    assert_includes disabled, "$('#send').off('click', sendFunction);"
    assert_not_includes disabled, "$('#send').on('click', sendFunction);"
    assert_includes disabled, "$(\"#barcode\").focus();\n  }, { once: true });" # no capture started
    assert_not_includes scan_screen(mode: 'ws', start_disabled: true), 'startWS();'

    hidden = scan_screen
    assert_not_includes hidden, 'dataAction.init();'
    assert_not_includes hidden, '$("#data-action").show();'
  end

  test 'DEC-008 each page listener runs once per visit and leaving the page drops the handlers' do
    kp = scan_screen
    assert_equal 2, kp.scan('document.addEventListener("turbo:load"').size
    assert_equal 2, kp.scan('document.addEventListener("turbo:before-visit"').size
    assert_equal 4, kp.scan('}, { once: true });').size
    assert_includes kp, "$(window).off('keydown', manageScannedKeystrokes);\n  }, { once: true });"

    ws = scan_screen(mode: 'ws')
    assert_includes ws, 'clearInterval(wsPoller);'
    assert_includes ws, 'if (ws && !socketClosed) ws.close();'
    assert_includes ws, 'wsPoller = setInterval(tryInit, 1500);'
  end
end
