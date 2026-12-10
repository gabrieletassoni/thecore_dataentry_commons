# Changelog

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
