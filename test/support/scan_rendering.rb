# frozen_string_literal: true

# Renders the gem's partials the way a RailsAdmin action does: inside RailsAdmin::MainController
# (unqualified partials resolve under rails_admin/main, URLs come from rails_admin.<action>_path).
module ScanRendering
  class ScanController < ActionController::Base # rubocop:disable Rails/ApplicationController -- the Dummy app has none
    def self.controller_path = 'rails_admin/main'
    def action_name = 'dashboard'
  end

  DESKTOP = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) ' \
            'Chrome/120.0.0.0 Safari/537.36'
  ANDROID_MOBILE = 'Mozilla/5.0 (Linux; Android 11; TC52) AppleWebKit/537.36 (KHTML, like Gecko) ' \
                   'Chrome/120.0.0.0 Mobile Safari/537.36'

  def render_page(template, mode: 'kp', user_agent: DESKTOP)
    Settings.datawedge_scan_mode = mode
    ScanController.renderer.new('HTTP_USER_AGENT' => user_agent).render(inline: template)
  end

  def scan_screen(mode: 'kp', **locals)
    locals = locals.inspect[1..-2].presence || 'x: nil'
    render_page("<%= render 'higher_level/barcode_simple_scan', #{locals} %>", mode: mode)
  end
end
