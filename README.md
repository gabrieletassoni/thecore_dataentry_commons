# thecore_dataentry_commons

Part of the Thecore framework: https://github.com/gabrieletassoni/thecore/tree/release/3

Barcode-scanning screens for RailsAdmin root actions.

## The scan screen

In the view of a RailsAdmin root action:

```erb
<%= render "higher_level/barcode_simple_scan", start_disabled: false, hide_action: true %>
```

- `start_disabled` (default `false`): when true, the send button and the capture are not started;
  the page enables them later.
- `hide_action` (default `true`): when false, a "Process" button posts the last scan back to the
  action with `what_to_do: "data-action"`.

A scan sends `GET <action path>?barcode=...&parameters=<additionalData>`. Answer `2xx` JSON
`{info, barcode, ...}`: `info` is shown as **HTML** (the action's controller must escape what it echoes,
such as the barcode), `barcode` as text. Answer non-2xx JSON `{error, primary_btn?, secondary_btn?}`:
an error modal (`primary_btn`/`secondary_btn` name global JS objects `{lbl, func}`). The page may
redefine `contentHtmlString`, `barcodeScannedSuccess`, `barcodeScannedThen`, `setAll`, `resetAll`.

Other partials: `rails_admin/main/modal_interaction` (`openModal(title, message, primary, secondary)`,
`closeModal()`, rendered once per page), `rails_admin/main/dataentry_commons_data_container`.

## Settings (namespace `main`, seeded)

| Setting | Default | Meaning |
|---|---|---|
| `datawedge_scan_mode` | `auto` | `auto` (WebSocket on Android mobile browsers, keyboard elsewhere), `kp` (keyboard), `ws` (WebSocket); case-insensitive, anything else means `kp` |
| `datawedge_ws_address` | `127.0.0.1` | DataWedge WebSocket bridge address on the device |
| `datawedge_ws_port` | `12345` | its port |
| `datawedge_kp_mode` | `keypress` | not used: the keyboard capture always listens to `keydown` (kept for compatibility) |

The keyboard capture takes printable keys anywhere on the page except in other inputs, textareas and
selects; Enter sends, Ctrl+Space runs the "Process" action. Leaving the page (Turbo) stops the
capture and the WebSocket.

## Tests

PostgreSQL only: `bundle install`, `(cd test/dummy && bin/rails db:create)`, `bundle exec rake test`.
