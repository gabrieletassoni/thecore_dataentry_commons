require "thecore_ui_rails_admin"
require "browser"
require "thecore_dataentry_commons/engine"

module ThecoreDataentryCommons
  MODES = %w[kp ws].freeze
  WS_ADDRESS = "127.0.0.1".freeze
  WS_PORT = "12345".freeze

  # How barcodes reach the scan screen (rails_admin/main/_barcode_scan_mode_detection): "ws" (the
  # DataWedge WebSocket bridge) or "kp" (keyboard emulation), from the setting
  # main.datawedge_scan_mode, compared case-insensitively. "auto" picks "ws" on an Android mobile
  # browser (browser.meta has both "android" and "mobile") and "kp" elsewhere; blank means "kp";
  # any other value means "kp" and logs a warning (DEC-009..DEC-012).
  def self.scan_mode(setting, browser_meta)
    mode = setting.to_s.strip.downcase
    return mode if MODES.include?(mode)
    return (browser_meta.include?("android") && browser_meta.include?("mobile") ? "ws" : "kp") if mode == "auto"

    unless mode.empty?
      Rails.logger.warn("[thecore_dataentry_commons] main.datawedge_scan_mode #{setting.inspect} " \
                        "is not auto, kp or ws: using kp")
    end
    "kp"
  end

  # The DataWedge WebSocket bridge's address (setting main.datawedge_ws_address), WS_ADDRESS when
  # blank (DEC-018).
  def self.ws_address(setting)
    setting.to_s.strip.presence || WS_ADDRESS
  end

  # The bridge's port (setting main.datawedge_ws_port), WS_PORT when blank (DEC-018).
  def self.ws_port(setting)
    setting.to_s.strip.presence || WS_PORT
  end
end
