# Behaviour inventory: thecore_dataentry_commons

- **ATOM**: thecore_dataentry_commons, release line 3 (3.1.0)
- **Last full audit**: 2026-12-13 (every seam confirmed by the maintainer)
- **Seams**: [Scan screen](#scan-screen) · [Scan mode detection](#scan-mode-detection) · [Keyboard capture](#keyboard-capture) · [WebSocket capture](#websocket-capture) · [Modal interaction](#modal-interaction) · [Seeds](#seeds) · [Locales](#locales) · [Engine wiring](#engine-wiring)

The functional description of this ATOM and its test backlog (thecore ADR 0013). Entries are
drafted and confirmed seam by seam with the `behaviour-inventory` skill (thecore-skills plugin);
only `confirmed` entries drive `/tdd`, and test names start with the entry id (prefix `DEC-`, confirmed by
the maintainer on 2026-12-13). Inventory, tests and code change in the same commit.

Bug tickets go to the repository's GitHub Issues (`gabrieletassoni/thecore_dataentry_commons`, see
`docs/agents/issue-tracker.md`, added in 3.1.0).

Every shipped file belongs to one seam: `app/views/higher_level/_barcode_simple_scan.html.erb`,
`rails_admin/main/_dataentry_commons_{input_group,input_group_logic,data_container,data_action}.html.erb`
(Scan screen); `rails_admin/main/_barcode_scan_mode_detection.html.erb` (Scan mode detection);
`rails_admin/main/_kp.html.erb` (Keyboard capture); `rails_admin/main/_ws.html.erb` (WebSocket
capture); `rails_admin/main/_modal_interaction.html.erb` (Modal interaction);
`db/seeds.rb` (Seeds); `config/locales/*.yml` (Locales); `lib/thecore_dataentry_commons.rb`
(Scan mode detection and WebSocket capture helpers, Engine wiring), `lib/thecore_dataentry_commons/engine.rb`,
`lib/thecore_dataentry_commons/version.rb` and `app/views/.keep` (Engine wiring). 3.1.0 deleted the
date-picker partial `thecore_utils/_html_helpers.html.erb` (no caller; its entry DEC-023 is gone and
the id is not reused) and the migrations initializer.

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
| DEC-001 | host contract | confirmed | `test/barcode_simple_scan_test.rb` |
| DEC-002 | host contract | confirmed | `test/barcode_simple_scan_test.rb` |
| DEC-003 | host contract | confirmed | `test/barcode_simple_scan_test.rb` |
| DEC-004 | security | confirmed | `test/barcode_simple_scan_test.rb` |
| DEC-005 | host contract | confirmed | `test/barcode_simple_scan_test.rb` |
| DEC-006 | host contract | confirmed | `test/barcode_simple_scan_test.rb` |
| DEC-007 | other | confirmed | `test/barcode_simple_scan_test.rb` |
| DEC-008 | other | confirmed | `test/barcode_simple_scan_test.rb` |

**DEC-001 The screen's parts.** Given the scan mode `kp` and a desktop browser, when
`render "higher_level/barcode_simple_scan"` inside a RailsAdmin action, then the page has `#barcode`
(placeholder `Manual input`), `#send` (text `Send`, loading text `Loading`), `#info-container` with
`#data-info` and `#data-content`, exactly one `#modal-interaction` and one `function openModal(`, the
keyboard capture script (DEC-013) and no `#connection` badge; in `ws` mode the `#connection` badge
(`bg-danger` until connected) and the WebSocket script instead of the keyboard one.

**DEC-002 Send is a GET to the action's own route.** Given the screen in action `<action>`, when
`#send` is clicked, then the field is disabled, its value kept as `lastBarcode`, and jQuery sends
`GET rails_admin.<action>_path` with `{barcode: <value>, parameters: additionalData}` (`additionalData`
starts as `{}`; a caller page may fill it). The test checks the rendered script (`/app/` for
`dashboard`); a browser runs it in the host system test.

**DEC-003 A successful scan.** Given the GET answers 2xx with JSON `{info, barcode, …}`, then
`returnedData` is the answer, `#data-info` shows `info` as HTML, `#data-content` gets the barcode in a
`<span>` (DEC-004), both are shown (and `#data-action` unless `hide_action`), the field is re-enabled
and emptied (`cleanBarcode` true), and the caller's `barcodeScannedThen(appended)` runs (checked on the
rendered script).

**DEC-004 The scanned barcode is text; `info` is the caller's HTML.** Given an answer whose `barcode` is
`<img src=x onerror=alert(1)>`, then the default `contentHtmlString` builds
`$("<span>").text(data.barcode)`, so the page shows the markup as text (in a browser:
`<span>&lt;b&gt;x&lt;/b&gt;</span>` for `<b>x</b>`); `info` is still inserted with `.html()`, and
escaping what it echoes is the responsibility of the caller's controller (README, CLAUDE.md, the
partial's comment). A caller that redefines `contentHtmlString` (thecore_spot_check_items) owns its
own escaping. Fixed in 3.1.0 (#2): before it, the barcode was concatenated into HTML.

**DEC-005 A rejected scan opens the error modal.** Given the GET answers non-2xx with JSON
`{error, primary_btn?, secondary_btn?}`, then the modal opens titled `Error` with `error` as body; when
`primary_btn`/`secondary_btn` name a global JavaScript object `{lbl, func}`, it becomes that modal
button; with neither, the screen resets (`resetAll`). A non-JSON answer (e.g. a 302 to sign-in) makes
`errorObj.responseJSON.primary_btn` throw and the field stays disabled (read only).

**DEC-006 The data action.** Given `hide_action: false`, then on `turbo:load` `dataAction.init()`
appends `#data-action` (text `Process` / `Elabora`, class `btn btn-danger col-lg-12`) to
`#info-container` and removes the keyboard handler if one exists; clicking it sends
`POST rails_admin.<action>_path` with `{barcode: lastBarcode (or the field), parameters: additionalData,
what_to_do: "data-action", data: returnedData}`; success opens the modal titled `Success` with
`message` (or `info`); failure goes to DEC-005; always the button resets, the action button is removed
and only the keyboard capture's own handler is put back (never `$(window).off('keydown')`). In `ws`
mode it works without a keyboard handler (`typeof manageScannedKeystrokes === "function"` guards).

**DEC-007 `start_disabled` and `hide_action`.** Given `start_disabled: true`, then the page unbinds
`sendFunction` from `#send` instead of binding it (`$('#send').off('click', sendFunction)`) and neither
starts keyboard capture nor the WebSocket (the caller enables them later); given `hide_action` true (the
default), `dataAction.init()` is not called and `#data-action` is never shown or hidden.

**DEC-008 Page listeners run once per visit.** Given the screen, then its scripts register their
`turbo:load` listeners (the screen's and the capture partial's) with `{ once: true }`, and a
`turbo:before-visit` listener (also once) removes what the page added: the send handler, the keyboard
capture's own `keydown` handler, the WebSocket poller (`clearInterval(wsPoller)`) and an open socket.
In a browser (host mytrack-default, local system test of 2026-12-13): after a scan page, a Turbo visit
to `/app/user` runs none of the scan page's listeners, its filter field takes typed text, and
RailsAdmin's own `keydown` handlers fire; a second Turbo visit to the scan page runs its setup once.
Fixed in 3.1.0 (#3): before it, the listeners stayed for every later page (verified in the same test:
"Inside Barcode Simple Scan Debug" and "Inside KP Debug" ran on `/app/user`).

## Scan mode detection

`rails_admin/main/_barcode_scan_mode_detection.html.erb`: sets `@type` to
`ThecoreDataentryCommons.scan_mode(Settings.datawedge_scan_mode, browser.meta)` (`lib/thecore_dataentry_commons.rb`),
always `"kp"` or `"ws"`; `_dataentry_commons_input_group_logic` then renders that partial.

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-009 | host contract | confirmed | `test/scan_mode_detection_test.rb` |
| DEC-010 | host contract | confirmed | `test/scan_mode_detection_test.rb` |
| DEC-011 | other | confirmed | `test/scan_mode_detection_test.rb` |
| DEC-012 | other | confirmed | `test/scan_mode_detection_test.rb` |

**DEC-009 Auto mode.** Given `datawedge_scan_mode` `auto`, then `@type` is `ws` for the user agent
`Mozilla/5.0 (Linux; Android 11; TC52) … Chrome/120.0.0.0 Mobile Safari/537.36` (`browser.meta`
`["unknown", "chrome", "mobile", "android", "webkit"]`) and `kp` for an Android tablet (`ET51`, no
`Mobile`), an iPhone, a desktop browser and an empty user agent (`ThecoreDataentryCommons.scan_mode`).

**DEC-010 A forced mode wins.** Given `datawedge_scan_mode` `kp` (or `ws`), then `@type` is `kp` (or
`ws`) for every user agent above.

**DEC-011 No setting means keyboard.** Given no `datawedge_scan_mode` row, or the value `""`, then
`@type` is `"kp"` and the keyboard partial is rendered. Fixed in 3.1.0 (#4): before it, `@type` was
`nil` or `""` (the input group logic still fell back to `kp`).

**DEC-012 The setting is case-insensitive; anything else means keyboard.** Given `AUTO`, then it works
as `auto`; ` Kp ` as `kp`; `WS` as `ws`; given `foo`, then `@type` is `kp`, the keyboard screen renders
and the log gets the warning `[thecore_dataentry_commons] main.datawedge_scan_mode "foo" is not auto,
kp or ws: using kp`. Fixed in 3.1.0 (#4): before it, any other value was used as a partial name and
every scan page raised `ActionView::Template::Error` (500).

## Keyboard capture

`rails_admin/main/_kp.html.erb` (rendered for `kp`): `manageScannedKeystrokes(event)` on `window`
`keydown`, for a scanner in keyboard-emulation mode. Since 3.1.0 the setting `main.datawedge_kp_mode`
is not read (DEC-015).

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-013 | host contract | confirmed | `test/capture_test.rb` |
| DEC-014 | other | confirmed | `test/capture_test.rb` |
| DEC-015 | other | confirmed | `test/capture_test.rb` |

**DEC-013 Keys are collected into the field.** Given the keyboard screen, when the scanner types
`8273878337383` then Enter, then each digit, letter, space, numpad key and `;=,-./\`[\]'` (without Ctrl
or Alt) is appended to `#barcode`, Enter clicks `#send`, Ctrl+Space clicks `#data-action`; those keys
are prevented and do not propagate; the field gets the focus on `turbo:load` (checked on the rendered
script; in a browser by the host system test: a key typed on the page lands in `#barcode`).

**DEC-014 The capture leaves other inputs alone.** Given the keyboard screen, then a key whose target
is an `input`, `textarea` or `select` other than `#barcode` is not captured (in a browser: `12` typed
into another field of the scan page stays there, and `9` typed on the page body goes to `#barcode`);
the partial adds and removes only its own handler (`$(window).off('keydown',
manageScannedKeystrokes)`), never every `keydown` handler. Fixed in 3.1.0 (#5): before it, the capture
took every printable key of the page and `$(window).off('keydown')` removed RailsAdmin's handlers too.

**DEC-015 The capture is always keydown.** Given any `datawedge_kp_mode`, then the keyboard script
does not read it (no `kpMode`): it listens to `keydown` only; its label says so (DEC-027) and the seed
stays (DEC-024). Fixed in 3.1.0 (#6): before it, the value was written into the script as `kpMode` and
only named events to unbind, while the label promised keypress/keyup/keydown.

## WebSocket capture

`rails_admin/main/_ws.html.erb` (rendered for `ws`): a WebSocket client to the DataWedge bridge on the
device, `ws://<datawedge_ws_address>:<datawedge_ws_port>/` (`ThecoreDataentryCommons.ws_address`/`ws_port`,
default `127.0.0.1:12345`), a hidden `#label-type`, and the `#connection` badge. 3.1.0 deleted the
unused DataWedge enable/disable command declarations (DEC-019 gone, id not reused).

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-016 | external integrations | confirmed | `test/capture_test.rb` |
| DEC-017 | external integrations | confirmed | `test/capture_test.rb` |
| DEC-018 | security | confirmed | `test/capture_test.rb` |

**DEC-016 The bridge connection.** Given the WebSocket screen on a browser whose user agent contains
`android`, when `turbo:load` fires (and not `start_disabled`), then every 1.5 s, while the socket is
closed, it opens `ws://<address>:<port>/` (DEC-018); on open the badge turns `bg-success`, on close
back to `bg-danger`; on error the socket is closed. On a browser without `android` nothing connects;
leaving the page stops the poller (DEC-008). Checked on the rendered script.

**DEC-017 A scan message fills and sends.** Given a message `Barcode (8273878337383) [LABEL-TYPE-EAN13]`,
then `input[name=barcode]` is `8273878337383`, `#label-type` is `LABEL-TYPE-EAN13` and `#send` is
clicked; a message not matching `/Barcode \((.*)\) \[(.*)\]/` is ignored with a console warning
(checked on the rendered script).

**DEC-018 The bridge address and port are settings.** Given no `main.datawedge_ws_address` /
`main.datawedge_ws_port` (or blank ones), then the script holds `var address = "127.0.0.1";` and
`var port = "12345";`; given `10.0.0.5` and `8080`, those; the values are JSON-encoded, so
`"</script><script>alert(1)//` cannot close the script. Every matching message from the bridge is
trusted as a scan (the device and its bridge are the site's own). Fixed in 3.1.0 (#7): before it,
address and port were fixed in the script.

## Modal interaction

`rails_admin/main/_modal_interaction.html.erb`: a Bootstrap modal `#modal-interaction` and
`openModal(title, message, buttonPrimary, buttonSecondary)` / `closeModal()`, rendered once per page
(`@thecore_modal_interaction_rendered`). Callers: the scan screen and thecore_tracker_tracks'
`follow_tracks` (which renders it after the screen).

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-020 | host contract | confirmed | `test/capture_test.rb` |
| DEC-021 | other | confirmed | `test/capture_test.rb` |
| DEC-022 | other | confirmed | `test/capture_test.rb` |

**DEC-020 Once per page.** Given the scan screen and then `render "rails_admin/main/modal_interaction"`
in the same page, then the page has one `id="modal-interaction"` and one `function openModal(`.

**DEC-021 Buttons are replaced, not added.** Given `openModal` is called twice, then each call first
removes the buttons' `click` handlers and then binds the new `func`; a `null` button is hidden, and the
footer is hidden when both are `null`; title and message are set with `.html()` (checked on the
rendered script).

**DEC-022 `closeModal`.** Given an open modal, when `closeModal()`, then it hides, title, body and
button labels are reset to `&nbsp;`, both buttons hidden with every handler removed, and the footer
hidden (checked on the rendered script).

## Seeds

`db/seeds.rb`, run by `thecore:db:seed`: prints `Loading ThecoreDataentryCommons seeds` and writes
four settings of namespace `main` through thecore_auth_commons' `Thecore::Seed.save_setting`.

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-024 | host contract | confirmed | `test/seeds_test.rb` |
| DEC-025 | data integrity | confirmed | `test/seeds_test.rb` |

**DEC-024 The defaults.** Given none of the settings exists, when the seeds run, then the `main` rows
are `datawedge_kp_mode` `"keypress"`, `datawedge_scan_mode` `"auto"`, `datawedge_ws_address`
`"127.0.0.1"` and `datawedge_ws_port` `"12345"`, and the output is `Loading ThecoreDataentryCommons seeds`
followed by one `Seed setting main: <key> written` line each. Fixed in 3.1.0 (#7): before it, only the
first two were seeded.

**DEC-025 A value already set is kept.** Given `datawedge_kp_mode` already `"keydown"`,
`datawedge_ws_port` `"9999"` and nothing else, when the seeds run, then the output says
`Seed setting main: datawedge_kp_mode kept`, `… datawedge_scan_mode written` and
`… datawedge_ws_port kept`, and the rows are `keydown`, `auto`, `127.0.0.1`, `9999`.

## Locales

`config/locales/en.thecore_datawedge_websocket_helpers.yml` and `it.…`: top-level keys used by the
partials and by callers (`ask_yes`, `ask_no`, `question`, `barcode_found`, `barcode_cannot_be_empty`
are not used by this gem: thecore_spot_check_items and thecore_tracker_tracks use them), plus the
settings' labels.

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-026 | host contract | confirmed | `test/locales_test.rb` |
| DEC-027 | other | confirmed | `test/locales_test.rb` |

**DEC-026 The texts.** Given `en`, then `ask_yes`, `ask_no`, `error`, `success`, `question`,
`manual_barcode`, `barcode_found`, `barcode_cannot_be_empty`, `send`, `loading` are `Yes`, `Cancel`,
`Error`, `Success`, `Question`, `Manual input`, `Barcode found`, `Barcode cannot be empty`, `Send`,
`Loading`, and `barcode.action.name` is `Process`; in `it`: `Si`, `Annulla`, `Errore`, `Successo`,
`Domanda`, `Inserimento Manuale`, `Il codice a barre letto è stato trovato`, `Il codice a barre letto
non può essere vuoto`, `Invia`, `Caricamento`, and `Elabora`.

**DEC-027 Setting labels and parity.** Given `en`, then `settings.names.datawedge_scan_mode` is
`Scan Mode (auto, kp, ws)`, `datawedge_kp_mode` is `Keyboard Emulator Mode (not used, scans are always
read on keydown)`, `datawedge_ws_address` `DataWedge WebSocket address (default 127.0.0.1)` and
`datawedge_ws_port` `DataWedge WebSocket port (default 12345)` (`Modalità di Scansione (auto, kp, ws)`,
`Modalità di Emulazione Tastiera (non usata, la scansione è sempre letta su keydown)`, `Indirizzo
WebSocket DataWedge (predefinito 127.0.0.1)`, `Porta WebSocket DataWedge (predefinita 12345)` in `it`);
both files have the same keys and every value is a non-empty String. Fixed in 3.1.0 (#6, #7): before
it, the keyboard label promised keypress/keyup/keydown and the WebSocket settings did not exist.

## Engine wiring

`lib/thecore_dataentry_commons.rb` (requires `thecore_ui_rails_admin`, `browser` and the engine),
`ThecoreDataentryCommons::Engine` (plain, non-isolated: its views join the host's view paths, so its
`rails_admin/main/_*.html.erb` partials are found by RailsAdmin actions; their global names are kept on
purpose, maintainer 2026-12-13, since callers render them by name), the gemspec (`rails >= 8.1, < 8.2`, `thecore_ui_rails_admin ~> 3.0`, `browser ~> 4.1`).

| id | risk | status | test |
| --- | --- | --- | --- |
| DEC-028 | host contract | confirmed | `test/dummy_boot_smoke_test.rb` |
| DEC-029 | other | confirmed | `test/dummy_boot_smoke_test.rb` |

**DEC-028 Requiring the gem.** Given a host with the gem, when Bundler requires it, then
`thecore_ui_rails_admin`, `Browser` and `ThecoreDataentryCommons::Engine` are loaded and the engine is
among `Rails.application.railties`; the gem draws no route.

**DEC-029 No migrations path; docs of the ATOM.** Given the app booted, then
`Rails.application.config.paths["db/migrate"]` does not include `<gem root>/db/migrate` (the gem has
no migrations), and the repository has the standard `CLAUDE.md` and `docs/agents/` (tracker: GitHub
Issues) and a README naming the partials, their locals and the settings. Fixed in 3.1.0 (#9): before
it, an initializer appended the missing path and the README was the Rails plugin template.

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
