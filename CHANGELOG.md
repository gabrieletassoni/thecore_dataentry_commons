# Changelog

## 3.1.0 - 2026-12-13

Phase B of the ATOM test standard (thecore#43): the behaviour inventory is confirmed (27 entries,
DEC-001..DEC-029 without the two dropped ones) and every entry is covered by a test named after it.

- Scan screen: the scanned barcode is inserted as text (a barcode with markup no longer runs script);
  `info` stays HTML, which the caller's controller must escape (#2).
- Turbo Drive: the scan page's listeners run once per visit and leaving the page removes its send
  handler, keyboard capture and WebSocket poller: before, they kept running on every later RailsAdmin
  page (verified in a browser) (#3).
- `main.datawedge_scan_mode` is case-insensitive; an unknown value means `kp` and logs a warning
  instead of a 500 on every scan page (#4).
- Keyboard capture ignores keys typed into other inputs, textareas and selects, and removes only its
  own `keydown` handler (RailsAdmin's stay) (#5); it always listens to `keydown` and no longer reads
  `main.datawedge_kp_mode` (label updated, seed kept) (#6).
- New settings `main.datawedge_ws_address` / `main.datawedge_ws_port` (seeded, default
  `127.0.0.1:12345`) for the DataWedge WebSocket bridge (#7).
- Deleted: the unused DataWedge enable/disable commands, the uncalled date-picker partial
  `thecore_utils/_html_helpers` (#8), the initializer adding a missing `db/migrate` path (#9).
- README rewritten; `CLAUDE.md` and `docs/agents/` added (tracker: GitHub Issues).

## 3.0.5

On the ATOM test standard (thecore#43, #1); no change in behaviour.

- CI is the ATOM CI line `atom-ci/v3` (`.github/workflows/gempush.yml` is only its caller): lint,
  Dummy app tests with a coverage floor, gem SBOM (attached to the GitHub release), brakeman,
  bundler-audit and a blocking licence gate at every push, release and nightly.
- Gemspec: requires `rails >= 8.1, < 8.2`; the Gemfile no longer pins Rails.
- rubocop inherits the line's base, with the offences of 2026-12-10 frozen in `.rubocop_todo.yml`.
- `docs/BEHAVIOUR_INVENTORY.md`: header and seam index; no optional integration to classify.

## 3.0.4

Scan screen (`higher_level/barcode_simple_scan`, used by thecore_example_check_items' Check items and
thecore_tracker_tracks' Follow tracks):

- Keyboard mode: the barcode field is cleared once a scan's answer arrives (`cleanBarcode`); before,
  the next scan was appended to the previous barcode and the server received both. The data action
  posts the barcode of the last scan, not the cleared field.
- The partial renders the modal it uses (`rails_admin/main/modal_interaction`, now rendered once per
  page even if the screen renders it too): on a screen without it, a rejected scan threw
  `openModal is not defined`, showed no error and left the field disabled.
- `openModal` replaces the buttons' click handlers instead of adding one more at each opening, and
  hides a button the call does not ask for.
- WebSocket mode: a message that is not a scan is ignored instead of throwing; the data action no
  longer references keyboard capture, which exists only in keyboard mode.

## 3.0.3

- Fix: the English `ask_yes` label loaded as the boolean `true` (bare YAML `Yes`); it is now the string "Yes".
- Gemspec: GitHub homepage, source and changelog metadata, `required_ruby_version >= 3.1`.
- Test suite on PostgreSQL (dummy app on Rails 8.1) and a CI workflow that tests every push and pull request on release/3 and publishes only from release/3 after green tests.
