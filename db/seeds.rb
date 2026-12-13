puts "Loading ThecoreDataentryCommons seeds"
# Not read by the scan screen any more (the keyboard capture always listens to keydown, DEC-015):
# kept so existing installations and their settings screen stay as they are.
Thecore::Seed.save_setting :main, :datawedge_kp_mode, "keypress"
# auto, kp (keyboard emulation) or ws (DataWedge WebSocket bridge)
Thecore::Seed.save_setting :main, :datawedge_scan_mode, "auto"
# The DataWedge WebSocket bridge on the device (DEC-018)
Thecore::Seed.save_setting :main, :datawedge_ws_address, ThecoreDataentryCommons::WS_ADDRESS
Thecore::Seed.save_setting :main, :datawedge_ws_port, ThecoreDataentryCommons::WS_PORT
