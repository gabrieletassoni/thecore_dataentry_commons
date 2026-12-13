# Behaviour inventory: thecore_dataentry_commons

- **ATOM**: thecore_dataentry_commons, release line 3 (3.0.5)
- **Last full audit**: none (full draft 2026-12-13, Phase B of thecore#43; to confirm)
- **Seams**: [Scan screen](#scan-screen) · [Scan mode detection](#scan-mode-detection) · [Keyboard capture](#keyboard-capture) · [WebSocket capture](#websocket-capture) · [Modal interaction](#modal-interaction) · [Date picker helpers](#date-picker-helpers) · [Seeds](#seeds) · [Locales](#locales) · [Engine wiring](#engine-wiring)

The functional description of this ATOM and its test backlog (thecore ADR 0013). Entries are
drafted and confirmed seam by seam with the `behaviour-inventory` skill (thecore-skills plugin);
only `confirmed` entries drive `/tdd`, and test names start with the entry id (prefix `DEC-`, picked
at the adoption and used from this first draft: to confirm). Inventory, tests and code change in the same commit.

The repository has no `CLAUDE.md` and no `docs/agents/` (unlike the other ATOMs of the test
standard): the tracker for bug tickets is assumed to be its GitHub Issues
(`gabrieletassoni/thecore_dataentry_commons`), as for every base ATOM on GitHub.

Every shipped file belongs to one seam: `app/views/higher_level/_barcode_simple_scan.html.erb`,
`rails_admin/main/_dataentry_commons_{input_group,input_group_logic,data_container,data_action}.html.erb`
(Scan screen); `rails_admin/main/_barcode_scan_mode_detection.html.erb` (Scan mode detection);
`rails_admin/main/_kp.html.erb` (Keyboard capture); `rails_admin/main/_ws.html.erb` (WebSocket
capture); `rails_admin/main/_modal_interaction.html.erb` (Modal interaction);
`thecore_utils/_html_helpers.html.erb` (Date picker helpers); `db/seeds.rb` (Seeds);
`config/locales/*.yml` (Locales); `lib/thecore_dataentry_commons.rb`, `lib/thecore_dataentry_commons/engine.rb`,
`lib/thecore_dataentry_commons/version.rb`, `config/initializers/add_to_db_migrations.rb` and
`app/views/.keep` (Engine wiring).

Values below come from probes in the Dummy app on PostgreSQL on 2026-12-13 (scratch database
`probe_dec_s4`, set by a preload script outside the repo because `test/dummy/config/boot.rb` always
names the database `thecore_dataentry_commons_<RAILS_ENV>`; a scratch test deleted afterwards, output
kept outside the repo), with the bundle CI resolves after `bundle update` (rails 8.1.4.1, browser
4.2.0, thecore_ui_rails_admin 3.13.0, thecore_settings 3.7.2, rails_admin 3.3.1). The partials were
rendered with `ActionController::Renderer` as a RailsAdmin action does (controller path
`rails_admin/main`, action `dashboard`, so the URLs read `/app/`); the JavaScript runs in no browser
here, so every client-side behaviour is read only. "Read only" marks a value taken from the code
without a probe.

Callers: five release/3 hosts resolve thecore_dataentry_commons 3.0.5, all through
thecore_spot_check_items 3.2.0: mytrack-default, mywarehouse-bancolini, mywarehouse-default,
mywarehouse-depetro and mywarehouse-imas (MyTask IMAS, the backend, and the other five hosts do not).
No host Gemfile names it directly (only a commented `path:` line). Call sites, all RailsAdmin root
actions in other ATOMs: thecore_spot_check_items' `check_items.html.erb:51`
(`render "higher_level/barcode_simple_scan"`; its controller answers the scan with
`{info: project_row.description, barcode: params[:barcode], …}`, `lib/root_actions/check_items.rb:37-38`);
thecore_tracker_tracks 3.7.0 (resolved by the same five hosts) `follow_tracks.html.erb:17-19`
(`barcode_simple_scan`, then `modal_interaction` itself) and `order_details`, `location_details`,
`stored_details` (`dataentry_commons_data_container` only). Nothing renders `thecore_utils/html_helpers`.
The page scripts rely on jQuery, Bootstrap's `.button()`/`.modal()` and Turbo's `turbo:load`, all from
thecore_ui_rails_admin's RailsAdmin assets.

## Scan screen

`higher_level/_barcode_simple_scan.html.erb`, the partial a scan page renders, with optional locals
`start_disabled` (default `false`) and `hide_action` (default `true`). It renders, in order, the mode
detection, the input group (`#barcode`, `#send`, and the `#connection` badge in `ws` mode), the data
container (`#info-container` with `#data-info`, `#data-content`), the data action script, the modal
(DEC-022), its own script (`sendFunction`, `barcodeScannedSuccess`, `barcodeScannedFailure`,
`resetAll`, `resetInfo`, `setAll`, `contentHtmlString`, `barcodeScannedThen`: the "overridable"
functions a caller may redefine) and the input group logic (`resetCurrentBtn`, then the `kp` or `ws`
partial).

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-001 | host contract | proposed | existing, not id-named: `test/barcode_simple_scan_test.rb` |
| DEC-002 | host contract | proposed | none (read only) |
| DEC-003 | host contract | proposed | none (read only) |
| DEC-004 | security | proposed | none (read only) |
| DEC-005 | host contract | proposed | existing, not id-named: `test/barcode_simple_scan_test.rb` |
| DEC-006 | host contract | proposed | existing, not id-named: `test/barcode_simple_scan_test.rb` |
| DEC-007 | other | proposed | none |
| DEC-008 | other | proposed | none (read only) |

**Open questions**

1. DEC-004, the scan answer's `barcode` is inserted as HTML (`$("<span>" + data.barcode + "</span>")`)
   and `info` with `.html()`. thecore_spot_check_items echoes `params[:barcode]` back, so a label whose
   barcode encodes `<img src=x onerror=…>` (Code 128 and QR carry any ASCII) runs script in the
   operator's RailsAdmin session when scanned. Options: (a) keep (the callers must escape);
   **(b) ★ recommended**: build the span with `.text(data.barcode)` (same visible text for every real
   barcode) and keep `info` as HTML, documenting that `info` must be escaped by the caller (it is
   "already formatted from the controller"); (c) treat `info` as text too (breaks callers that send
   formatted HTML).
2. DEC-008, the scripts register a `turbo:load` listener on `document` each time the page body runs
   (two per screen: the screen's and the `kp`/`ws` one). With Turbo Drive, a listener added on one visit
   stays for every later page: after a scan page, other RailsAdmin pages may still capture the keyboard
   (`$(window).off('keydown')` removes RailsAdmin's own handlers too) and start the WebSocket poller.
   Not verified in a browser. Options: (a) keep; **(b) ★ recommended**: verify in a host's system test
   (visit a scan page, then another page and type into a filter field), and if confirmed register the
   listeners with `{ once: true }` and remove the key and interval handlers on `turbo:before-visit`;
   (c) mark the scan pages `data-turbo="false"` (full reloads, slower).

**DEC-001 The screen's parts.** Given the scan mode `kp` and a desktop browser, when
`render "higher_level/barcode_simple_scan"` inside a RailsAdmin action, then the page has `#barcode`
(placeholder `Manual input`), `#send` (text `Send`, loading text `Loading`), `#info-container` with
`#data-info` and `#data-content`, exactly one `#modal-interaction` and one `function openModal(`, the
keyboard capture script (DEC-013) and no `#connection` badge; in `ws` mode the `#connection` badge
(`bg-danger` until connected) and the WebSocket script instead of the keyboard one.

**DEC-002 Send is a GET to the action's own route.** Given the screen in action `<action>`, when
`#send` is clicked, then the field is disabled, its value kept as `lastBarcode`, and jQuery sends
`GET rails_admin.<action>_path` with `{barcode: <value>, parameters: additionalData}` (`additionalData`
starts as `{}`; a caller page may fill it) (read only; the URL in the probe is `/app/` for `dashboard`).

**DEC-003 A successful scan.** Given the GET answers 2xx with JSON `{info, barcode, …}`, then
`returnedData` is the answer, `#data-info` shows `info` as HTML, `#data-content` gets
`<span>barcode</span>`, both are shown (and `#data-action` unless `hide_action`), the field is
re-enabled and emptied (`cleanBarcode` true), and the caller's `barcodeScannedThen(appended)` runs
(read only).

**DEC-004 Scan data is inserted as HTML.** Given an answer whose `barcode` is
`<img src=x onerror=alert(1)>`, then the browser parses it as markup inside `#data-content` (read only,
from `contentHtmlString`); `info` too. Open question 1.

**DEC-005 A rejected scan opens the error modal.** Given the GET answers non-2xx with JSON
`{error, primary_btn?, secondary_btn?}`, then the modal opens titled `Error` with `error` as body; when
`primary_btn`/`secondary_btn` name a global JavaScript object `{lbl, func}`, it becomes that modal
button; with neither, the screen resets (`resetAll`). A non-JSON answer (e.g. a 302 to sign-in) makes
`errorObj.responseJSON.primary_btn` throw and the field stays disabled (read only).

**DEC-006 The data action.** Given `hide_action: false`, then on `turbo:load` `dataAction.init()`
appends `#data-action` (text `Process` / `Elabora`, class `btn btn-danger`) to `#info-container` and
removes the keyboard handler if one exists; clicking it sends
`POST rails_admin.<action>_path` with `{barcode: lastBarcode (or the field), parameters: additionalData,
what_to_do: "data-action", data: returnedData}`; success opens the modal titled `Success` with
`message` (or `info`); failure goes to DEC-005; always the button resets, the action button is removed
and the keyboard handler is put back (read only, except the rendered strings). In `ws` mode it works
without a keyboard handler (`typeof manageScannedKeystrokes === "function"` guard, twice).

**DEC-007 `start_disabled` and `hide_action`.** Given `start_disabled: true`, then the page unbinds
`sendFunction` from `#send` instead of binding it (`$('#send').off('click', sendFunction)`) and neither
starts keyboard capture nor the WebSocket (the caller enables them later); given `hide_action` true (the
default), `dataAction.init()` is not called and `#data-action` is never shown or hidden. Rendered sizes
in the probe: 11,595 bytes (`kp`), 12,371 (`ws`), 11,544 (`start_disabled`), 11,690 (`hide_action: false`).

**DEC-008 Page listeners.** Given the screen, then its scripts add two `turbo:load` listeners on
`document` (the screen's and the capture partial's) every time the body runs (read only). Open
question 2.

## Scan mode detection

`rails_admin/main/_barcode_scan_mode_detection.html.erb`: sets `@type` from the setting
`main.datawedge_scan_mode` and the `browser` gem's `meta`; `_dataentry_commons_input_group_logic`
then renders the partial named `@type` (`kp` when blank).

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-009 | host contract | proposed | existing, not id-named: `test/scan_mode_detection_test.rb` |
| DEC-010 | host contract | proposed | existing, not id-named: `test/scan_mode_detection_test.rb` |
| DEC-011 | other | proposed | none |
| DEC-012 | other | proposed | none |

**Open questions**

1. DEC-010, `auto` picks the WebSocket only for a user agent with both `android` and `mobile`: a Zebra
   Android tablet (`ET51`, no `Mobile` in its user agent) gets keyboard mode although it runs DataWedge.
   Options: **(a) ★ recommended**: keep (keyboard emulation is DataWedge's default output and works on
   tablets; a site that wants `ws` sets it); (b) `android` alone selects `ws`.
2. DEC-012, a setting that is not `auto`, `kp`, `ws` or blank (`AUTO`, `foo`, a typo in RailsAdmin's
   settings) makes every scan page a 500 (`Missing partial rails_admin/main/_foo`), and the value is used
   as a partial name. Options: (a) keep; **(b) ★ recommended**: compare case-insensitively and treat any
   unknown value as `kp`, logging a warning; (c) validate the setting when saved (needs thecore_settings).

**DEC-009 Auto mode.** Given `datawedge_scan_mode` `auto`, then `@type` is `ws` for the user agent
`Mozilla/5.0 (Linux; Android 11; TC52) … Chrome/120.0.0.0 Mobile Safari/537.36` (`browser.meta`
`["unknown", "chrome", "mobile", "android", "webkit"]`) and `kp` for an Android tablet (`ET51`, meta
`[…, "android", "tablet", …]`), an iPhone, a desktop browser and an empty user agent.

**DEC-010 A forced mode wins.** Given `datawedge_scan_mode` `kp` (or `ws`), then `@type` is `kp` (or
`ws`) for every user agent above.

**DEC-011 No setting means keyboard.** Given no `datawedge_scan_mode` row, or the value `""`, then
`@type` is `nil` or `""` and the keyboard partial is rendered (`@type.presence || "kp"`).

**DEC-012 Any other value is a partial name.** Given `AUTO` or `foo`, then `@type` is that value for
every user agent, and rendering the screen raises `ActionView::Template::Error` ("Missing partial
rails_admin/main/_foo …"). Open question 2.

## Keyboard capture

`rails_admin/main/_kp.html.erb` (rendered for `kp`): `manageScannedKeystrokes(event)` on `window`
`keydown`, for a scanner in keyboard-emulation mode. `kpMode` is the setting `main.datawedge_kp_mode`
written into the script.

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-013 | host contract | proposed | none (read only) |
| DEC-014 | other | proposed | none (read only) |
| DEC-015 | other | proposed | none |

**Open questions**

1. DEC-014, the capture takes every printable key on the whole page and calls `preventDefault`, so no
   other input on a scan page can be typed into (a caller's quantity or note field), and on
   `turbo:load` it removes every `keydown` handler on `window`, RailsAdmin's included. Options:
   **(a) ★ recommended**: keep the capture but skip it when the event target is an `input`, `textarea`
   or `select` other than `#barcode`, and remove only its own handler (`$(window).off('keydown',
   manageScannedKeystrokes)`); (b) keep.
2. DEC-015, `datawedge_kp_mode` (`keypress`, `keyup`, `keydown`, as its label says) is only used to
   unbind events: the capture always listens to `keydown`. Options: (a) keep the setting as is;
   **(b) ★ recommended**: drop the setting from the label's promise (document that the capture is always
   `keydown`) and leave the seed in place for compatibility; (c) honour it (listen to the configured
   event).

**DEC-013 Keys are collected into the field.** Given the keyboard screen, when the scanner types
`8273878337383` then Enter, then each digit, letter, space, numpad key and `;=,-./\`[\]'` (without Ctrl
or Alt) is appended to `#barcode`, Enter clicks `#send`, Ctrl+Space clicks `#data-action`; those keys
are prevented and do not propagate; the field gets the focus on `turbo:load` (read only).

**DEC-014 The capture owns the page's keyboard.** Given the keyboard screen, then on `turbo:load` it
runs `$(window).off('keydown')` (every handler), unbinds `kpMode` events from `document` and `#barcode`,
and binds `manageScannedKeystrokes` to `window` unless `start_disabled` (read only). Open question 1.

**DEC-015 The keyboard mode setting.** Given `datawedge_kp_mode` `key"press</script>`, then the script
reads `var kpMode = "key&quot;press&lt;/script&gt;";` (HTML-escaped, so it cannot close the script; the
JavaScript string keeps the entities); the value only names events to unbind. Open question 2.

## WebSocket capture

`rails_admin/main/_ws.html.erb` (rendered for `ws`): a WebSocket client to the DataWedge bridge on the
device, `ws://127.0.0.1:12345/`, a hidden `#label-type`, and the `#connection` badge.

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-016 | external integrations | proposed | none (read only) |
| DEC-017 | external integrations | proposed | existing, not id-named: `test/barcode_simple_scan_test.rb` |
| DEC-018 | security | proposed | none (read only) |
| DEC-019 | other | proposed | none |

**Open questions**

1. DEC-018, any app on the device that listens on `127.0.0.1:12345` can type barcodes into the page,
   and the address and port are fixed in the script. Options: **(a) ★ recommended**: keep (the device is
   managed, the bridge is the site's own) and make address and port settings with today's values as
   defaults; (b) keep as is.
2. DEC-019, the `msg_input_plugin_enable` / `msg_input_plugin_disable` DataWedge commands are declared
   but never sent (the sender is commented out). Options: **(a) ★ recommended**: delete the dead
   declarations; (b) keep for a future scanner control.

**DEC-016 The bridge connection.** Given the WebSocket screen on a browser whose user agent contains
`android`, when `turbo:load` fires (and not `start_disabled`), then every 1.5 s, while the socket is
closed, it opens `ws://127.0.0.1:12345/`; on open the badge turns `bg-success`, on close back to
`bg-danger`; on error the socket is closed. On a browser without `android` nothing connects (read only).

**DEC-017 A scan message fills and sends.** Given a message `Barcode (8273878337383) [LABEL-TYPE-EAN13]`,
then `input[name=barcode]` is `8273878337383`, `#label-type` is `LABEL-TYPE-EAN13` and `#send` is
clicked; a message not matching `/Barcode \((.*)\) \[(.*)\]/` is ignored with a console warning (read
only; the test checks the guard is rendered).

**DEC-018 Fixed local endpoint.** Given the WebSocket screen, then the script holds
`var address = "127.0.0.1";` and `var port = "12345";` and trusts every matching message as a scan.
Open question 1.

**DEC-019 Unused DataWedge commands.** The script declares the `ACTION_SCANNERINPUTPLUGIN`
enable/disable messages and never sends them (read only). Open question 2.

## Modal interaction

`rails_admin/main/_modal_interaction.html.erb`: a Bootstrap modal `#modal-interaction` and
`openModal(title, message, buttonPrimary, buttonSecondary)` / `closeModal()`, rendered once per page
(`@thecore_modal_interaction_rendered`). Callers: the scan screen and thecore_tracker_tracks'
`follow_tracks` (which renders it after the screen).

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-020 | host contract | proposed | existing, not id-named: `test/barcode_simple_scan_test.rb` |
| DEC-021 | other | proposed | existing, not id-named: `test/barcode_simple_scan_test.rb` |
| DEC-022 | other | proposed | none (read only) |

**DEC-020 Once per page.** Given the scan screen and then `render "rails_admin/main/modal_interaction"`
in the same page, then the page has one `id="modal-interaction"` and one `function openModal(`.

**DEC-021 Buttons are replaced, not added.** Given `openModal` is called twice, then each call first
removes the buttons' `click` handlers and then binds the new `func`; a `null` button is hidden, and the
footer is hidden when both are `null`; title and message are set with `.html()` (read only, except the
order of `off`/`on`, which the test checks).

**DEC-022 `closeModal`.** Given an open modal, when `closeModal()`, then it hides, title, body and
button labels are reset to `&nbsp;`, both buttons hidden with every handler removed, and the footer
hidden (read only).

## Date picker helpers

`thecore_utils/_html_helpers.html.erb`: `buildDTPicker(id, label, initialValue, ro, date_only)` and
`buildDatePicker(id, initialValue)`, jQuery objects wired to the `datetimepicker` plugin
(bootstrap-datetimepicker), the first one writing the chosen date into `returnedData[<id with _>]`.

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-023 | other | proposed | none |

**Open questions**

1. DEC-023, no host or ATOM renders this partial, and RailsAdmin 3 ships no `datetimepicker` jQuery
   plugin (it uses flatpickr), so the helpers would throw if called. Options: **(a) ★ recommended**:
   delete the partial (no caller in any release/3 host); (b) keep it and port it to flatpickr.

**DEC-023 The helpers render.** Given `render "thecore_utils/html_helpers"`, then the page defines
`function buildDTPicker(` and `function buildDatePicker(` with the locale `I18n.locale`; calling them
needs a `$.fn.datetimepicker` the hosts do not load (read only). Open question 1.

## Seeds

`db/seeds.rb`, run by `thecore:db:seed`: prints `Loading ThecoreDataentryCommons seeds` and writes
two settings of namespace `main` through thecore_auth_commons' `Thecore::Seed.save_setting`.

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-024 | host contract | proposed | existing, not id-named: `test/seeds_test.rb` |
| DEC-025 | data integrity | proposed | existing, not id-named: `test/seeds_test.rb` (scan mode only) |

**DEC-024 The defaults.** Given neither setting exists, when the seeds run, then `main.datawedge_kp_mode`
is `"keypress"` and `main.datawedge_scan_mode` is `"auto"`, and the output is
`Loading ThecoreDataentryCommons seeds` followed by one `Seed setting main: <key> written` line each.

**DEC-025 A value already set is kept.** Given `datawedge_kp_mode` already `"keydown"` and no scan
mode, when the seeds run, then the output says `Seed setting main: datawedge_kp_mode kept` and
`Seed setting main: datawedge_scan_mode written`, and the rows are
`[["datawedge_kp_mode", "keydown"], ["datawedge_scan_mode", "auto"]]`.

## Locales

`config/locales/en.thecore_datawedge_websocket_helpers.yml` and `it.…`: top-level keys used by the
partials and by callers (`ask_yes`, `ask_no`, `question`, `barcode_found`, `barcode_cannot_be_empty`
are not used by this gem: thecore_spot_check_items and thecore_tracker_tracks use them), plus the
settings' labels.

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-026 | host contract | proposed | existing, not id-named: `test/locales_test.rb` |
| DEC-027 | other | proposed | existing, not id-named: `test/locales_test.rb` |

**DEC-026 The texts.** Given `en`, then `ask_yes`, `ask_no`, `error`, `success`, `question`,
`manual_barcode`, `barcode_found`, `barcode_cannot_be_empty`, `send`, `loading` are `Yes`, `Cancel`,
`Error`, `Success`, `Question`, `Manual input`, `Barcode found`, `Barcode cannot be empty`, `Send`,
`Loading`, and `barcode.action.name` is `Process`; in `it`: `Si`, `Annulla`, `Errore`, `Successo`,
`Domanda`, `Inserimento Manuale`, `Il codice a barre letto è stato trovato`, `Il codice a barre letto
non può essere vuoto`, `Invia`, `Caricamento`, and `Elabora`.

**DEC-027 Setting labels and parity.** Given `en`, then `settings.names.datawedge_scan_mode` is
`Scan Mode (auto, kp, ws)` and `settings.names.datawedge_kp_mode` is
`Keyboard Emulator Mode (keypress, keyup, keydown)` (`Modalità di Scansione (auto, kp, ws)` in `it`);
both files have the same keys and every value is a non-empty String.

## Engine wiring

`lib/thecore_dataentry_commons.rb` (requires `thecore_ui_rails_admin`, `browser` and the engine),
`ThecoreDataentryCommons::Engine` (plain, non-isolated: its views join the host's view paths, so its
`rails_admin/main/_*.html.erb` partials are found by RailsAdmin actions), `config/initializers/add_to_db_migrations.rb`,
the gemspec (`rails >= 8.1, < 8.2`, `thecore_ui_rails_admin ~> 3.0`, `browser ~> 4.1`).

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-028 | host contract | proposed | existing, not id-named: `test/dummy_boot_smoke_test.rb` |
| DEC-029 | other | proposed | none |

**Open questions**

1. DEC-029, the gem ships no `db/migrate`, yet the initializer appends `<gem>/db/migrate` to the host's
   migration paths; the README is the Rails plugin template (`ThecoreDatawedgeWebsocketHelpers`, "How to
   use my plugin"); the repository has no `CLAUDE.md` / `docs/agents/`. Options: **(a) ★ recommended**:
   delete the initializer, write a short README (the partials, their locals, the two settings) and add
   the standard `CLAUDE.md` and `docs/agents/` (tracker: GitHub Issues); (b) keep.
2. The partials are found by name because the engine is not isolated and they live under
   `rails_admin/main/` (a caller's `render "dataentry_commons_data_container"` resolves there):
   a host or ATOM with a partial of the same name wins or loses by load order. Options:
   **(a) ★ recommended**: keep (renaming breaks thecore_spot_check_items and thecore_tracker_tracks);
   (b) move them under `thecore_dataentry_commons/` and keep thin aliases for one release line.

**DEC-028 Requiring the gem.** Given a host with the gem, when Bundler requires it, then
`thecore_ui_rails_admin`, `Browser` and `ThecoreDataentryCommons::Engine` are loaded and the engine is
among `Rails.application.railties`; the gem draws no route.

**DEC-029 An empty migrations path.** Given the app booted, then
`Rails.application.config.paths["db/migrate"]` includes `<gem root>/db/migrate`, which does not exist.
Open question 1.

## Optional integrations

Every guard on a constant outside the gemspec's dependency closure, classified at the ATOM test
standard adoption (#1, 2026-12-10) per thecore ADR 0014, checked again by the full draft of
2026-12-13.

| guard | seam | kind | action |
| --- | --- | --- | --- |
| `Ability`, `User`, `ApplicationCable::Connection` (unguarded, required by thecore_ui_rails_admin and the engines it builds on) | Scan screen | C | host contract: the host's classes; the Dummy app's `test/dummy/app/models` and `app/channels` stand in for them |

No guard on an optional constant exists: there is nothing of kind A, B or D. Not integrations:
`Settings` (thecore_settings) and `Thecore::Seed` (thecore_auth_commons) are in the closure
through thecore_ui_rails_admin; the views' `browser` helper is the `browser` gem, a direct
dependency. The partials' `(start_disabled rescue false)` / `(hide_action rescue true)` default
an optional partial local, not a constant. The scripts' `typeof manageScannedKeystrokes === "function"`
probes this gem's own keyboard partial, and `window[errorObj.responseJSON.primary_btn]` a global the
caller's page defines (a JavaScript host contract of DEC-005, not a Ruby constant). jQuery, Bootstrap's
`.button()`/`.modal()` and Turbo come from thecore_ui_rails_admin's assets.
