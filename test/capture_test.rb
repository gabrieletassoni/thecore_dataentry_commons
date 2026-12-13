# frozen_string_literal: true

require 'test_helper'

# The keyboard (rails_admin/main/_kp) and WebSocket (rails_admin/main/_ws) capture scripts and the
# modal (rails_admin/main/_modal_interaction), as the page receives them.
class CaptureTest < ActiveSupport::TestCase
  include ScanRendering

  def partial(name, mode: 'kp', **locals)
    render_page("<%= render 'rails_admin/main/#{name}', #{locals.inspect[1..-2].presence || 'x: nil'} %>", mode: mode)
  end

  test 'DEC-013 printable keys go into #barcode, Enter sends, Ctrl+Space runs the data action' do
    html = partial('kp')

    assert_includes html, '!event.ctrlKey && !event.altKey'
    ['(keycode > 47 && keycode < 58)', 'keycode == 32', '(keycode > 64 && keycode < 91)',
     '(keycode > 95 && keycode < 112)', '(keycode > 185 && keycode < 193)', '(keycode > 218 && keycode < 223)']
      .each { |range| assert_includes html, range }
    assert_includes html,
                    "if (event.ctrlKey && keycode == '32') {\n      // The data action (secondary form)\n      " \
                    '$("#data-action").click();'
    assert_includes html,
                    "} else if (keycode == '13') {\n      // Send the scan (main form)\n      $(\"#send\").click();"
    assert_includes html, 'return val + event.key;'
    assert_includes html, "event.stopPropagation();\n      event.preventDefault();"
    assert_includes html, '$("#barcode").focus();'
    assert_includes html, "$(window).on('keydown', manageScannedKeystrokes);"
  end

  test 'DEC-014 keys typed into another input are left alone; only the own handler is removed' do
    html = partial('kp')

    assert_includes html, 'if (target && target.id !== "barcode" && $(target).is("input, textarea, select")) return;'
    assert_not_includes html, "$(window).off('keydown')"
    assert_equal 2, html.scan("$(window).off('keydown', manageScannedKeystrokes);").size
  end

  test 'DEC-015 the capture always listens to keydown and no longer reads datawedge_kp_mode' do
    Settings.datawedge_kp_mode = 'keypress'
    html = partial('kp')

    assert_not_includes html, 'kpMode'
    assert_not_includes html, 'keypress'
    assert_includes html, "'keydown'"
  end

  test 'DEC-016 the bridge connection: Android only, every 1.5 s while closed, badge colours' do
    html = partial('ws', mode: 'ws')

    assert_includes html, 'isAndroid = ua.indexOf("android") > -1;'
    assert_includes html, 'wsPoller = setInterval(tryInit, 1500);'
    assert_includes html, "if (socketClosed) {\n      thecoreWsInit();"
    assert_includes html, 'ws = new WebSocket("ws://" + address + ":" + port + "/");'
    assert_includes html, 'setSocketStatus("bg-danger", "bg-success");'
    assert_includes html, 'setSocketStatus("bg-success", "bg-danger");'
    assert_includes html, 'startWS();'
    assert_not_includes partial('ws', mode: 'ws', start_disabled: true), 'startWS();'
  end

  test 'DEC-017 a scan message fills the field and the label type and sends; anything else is ignored' do
    html = partial('ws', mode: 'ws')

    assert_includes html, 'var barcodeScanRegExp = /Barcode \((.*)\) \[(.*)\]/;'
    assert_includes html, "$('input[name=barcode]').val(results[1]);"
    assert_includes html, "$('input[name=label-type]').val(results[2]);"
    assert_includes html, 'if (results === null) {'
    assert_includes html, '<input id="label-type" name="label-type" type="hidden"/>'
  end

  test 'DEC-018 the bridge address and port come from the settings, 127.0.0.1:12345 when blank' do
    html = partial('ws', mode: 'ws')
    assert_includes html, 'var address = "127.0.0.1";'
    assert_includes html, 'var port = "12345";'

    Settings.datawedge_ws_address = '10.0.0.5'
    Settings.datawedge_ws_port = '8080'
    html = partial('ws', mode: 'ws')
    assert_includes html, 'var address = "10.0.0.5";'
    assert_includes html, 'var port = "8080";'

    Settings.datawedge_ws_address = '"</script><script>alert(1)//'
    html = partial('ws', mode: 'ws')
    assert_not_includes html, '</script><script>alert(1)'
    assert_includes html, 'var address = "\\"\\u003c/script\\u003e\\u003cscript\\u003ealert(1)//";'
  end

  test 'DEC-020 the modal is rendered once per page' do
    html = render_page(<<~ERB)
      <%= render "higher_level/barcode_simple_scan" %>
      <%= render "rails_admin/main/modal_interaction" %>
    ERB

    assert_equal 1, html.scan('id="modal-interaction"').size
    assert_equal 1, html.scan('function openModal(').size
  end

  test 'DEC-021 openModal replaces the buttons handlers and hides what it is not given' do
    open_modal = partial('modal_interaction')[/function openModal\(.*?\n  \}\n/m]

    assert open_modal, 'openModal not found'
    %w[primary secondary].each do |button|
      assert_operator open_modal.index("$('#modal-interaction-#{button}').off('click');"), :<,
                      open_modal.index("$('#modal-interaction-#{button}').on('click'")
      assert_includes open_modal, "$('#modal-interaction-#{button}').hide();"
    end
    assert_includes open_modal, '$("#modal-interaction-footer").hide();'
  end

  test 'DEC-022 closeModal hides and resets everything' do
    close_modal = partial('modal_interaction')[/function closeModal\(.*?\n  \}\n/m]

    assert_includes close_modal, "$('#modal-interaction').modal('hide');"
    %w[label body primary secondary].each do |part|
      assert_includes close_modal, %($('#modal-interaction-#{part}').html("&nbsp;");)
    end
    %w[primary secondary].each { |b| assert_includes close_modal, "$('#modal-interaction-#{b}').off();" }
    assert_includes close_modal, '$("#modal-interaction-footer").hide();'
  end
end
