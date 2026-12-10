# Behaviour inventory: thecore_dataentry_commons

- **ATOM**: thecore_dataentry_commons, release line 3 (3.0.5)
- **Last full audit**: none
- **Seams**: Scan screen (`higher_level/barcode_simple_scan`: data container, input group, data action) (not drafted) · Scan mode detection (`rails_admin/main/barcode_scan_mode_detection`: `datawedge_scan_mode` setting, Android mobile browser) (not drafted) · Keyboard capture (`rails_admin/main/kp`, `datawedge_kp_mode` setting) (not drafted) · WebSocket capture (`rails_admin/main/ws`) (not drafted) · Modal interaction (`rails_admin/main/modal_interaction`) (not drafted) · Seeds (`datawedge_kp_mode`, `datawedge_scan_mode` defaults) (not drafted) · Locales (not drafted)

The functional description of this ATOM and its test backlog (thecore ADR 0013). Entries are
drafted and confirmed seam by seam with the `behaviour-inventory` skill (thecore-skills plugin);
only `confirmed` entries drive `/tdd`, and test names start with the entry id (prefix `DEC-`, to
confirm with the first draft). Inventory, tests and code change in the same commit.

## Optional integrations

Every guard on a constant outside the gemspec's dependency closure, classified at the ATOM test
standard adoption (#1, 2026-12-10) per thecore ADR 0014.

| guard | seam | kind | action |
| --- | --- | --- | --- |
| `Ability`, `User`, `ApplicationCable::Connection` (unguarded, required by thecore_ui_rails_admin and the engines it builds on) | Scan screen | C | host contract: the host's classes; the Dummy app's `test/dummy/app/models` and `app/channels` stand in for them |

No guard on an optional constant exists: there is nothing of kind A, B or D. Not integrations:
`Settings` (thecore_settings) and `Thecore::Seed` (thecore_auth_commons) are in the closure
through thecore_ui_rails_admin; the views' `browser` helper is the `browser` gem, a direct
dependency. The partials' `(start_disabled rescue false)` / `(hide_action rescue true)` default
an optional partial local, not a constant.
