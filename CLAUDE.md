# thecore_dataentry_commons — AI Context

## What this is

A Rails engine of the Thecore framework with no Ruby API of its own beyond
`ThecoreDataentryCommons.scan_mode`/`ws_address`/`ws_port`: ERB partials for barcode-scanning screens in
RailsAdmin root actions (the scan screen `higher_level/barcode_simple_scan`, keyboard and DataWedge
WebSocket capture, a Bootstrap modal), two locale files and the seeds of its settings. The engine is not
isolated: its `rails_admin/main/_*` partials join the host's view paths, so RailsAdmin actions find
them by their global names (kept on purpose: callers render them by name). It depends on
`thecore_ui_rails_admin` (jQuery, Bootstrap, Turbo) and `browser` (gemspec). Part of the framework
documented at https://github.com/gabrieletassoni/thecore/tree/release/3.

Callers to keep working: thecore_example_check_items (`check_items`, overrides `contentHtmlString`) and
thecore_tracker_tracks (`follow_tracks` renders the screen and the modal, overrides
`barcodeScannedSuccess`; `order_details`, `location_details`, `stored_details` render the data
container), in the myfleet and mystore hosts.

## Key files

| File | Purpose |
|---|---|
| `app/views/higher_level/_barcode_simple_scan.html.erb` | The scan screen; locals `start_disabled` (false), `hide_action` (true); overridable JS functions (`contentHtmlString`, `barcodeScannedSuccess`, `barcodeScannedThen`, ...). The barcode is inserted as text; `info` is HTML the caller's controller must escape |
| `app/views/rails_admin/main/_barcode_scan_mode_detection.html.erb` | `@type` = `ThecoreDataentryCommons.scan_mode(Settings.datawedge_scan_mode, browser.meta)` |
| `app/views/rails_admin/main/_kp.html.erb` | Keyboard capture, always `keydown`, ignores other inputs, removes only its own handler |
| `app/views/rails_admin/main/_ws.html.erb` | WebSocket client to the DataWedge bridge (`datawedge_ws_address`/`_port`, default `127.0.0.1:12345`) |
| `app/views/rails_admin/main/_modal_interaction.html.erb` | `openModal`/`closeModal`, rendered once per page |
| `lib/thecore_dataentry_commons.rb` | `scan_mode`, `ws_address`, `ws_port` |
| `db/seeds.rb` | Settings `main.datawedge_scan_mode` (auto), `datawedge_kp_mode` (unused, kept), `datawedge_ws_address`, `datawedge_ws_port` |

Turbo Drive: every page listener is registered with `{ once: true }` and the page's handlers (key
capture, WebSocket poller, send) are removed on `turbo:before-visit`, so nothing leaks into the next
page (DEC-008, checked in a browser by a host system test).

## Running tests

Minitest in the Dummy app `test/dummy`, on **PostgreSQL only**, never SQLite.
`test/dummy/config/boot.rb` keeps `DATABASE_URL`'s server and credentials but always uses this gem's
own database (`thecore_dataentry_commons_<RAILS_ENV>`). The partials are rendered as a RailsAdmin
action does (`test/support/scan_rendering.rb`); their JavaScript runs in no browser here, so a browser
check belongs in a host system test (on demand, see the host's docs).

```bash
bundle install
(cd test/dummy && bin/rails db:create)
bundle exec rake test
```

## CI and release

The ATOM test standard (thecore docs/GUIDE.md section 4.2.3). `.github/workflows/gempush.yml` is
only a thin caller of the ATOM CI line `atom-ci/v3` (lint, Dummy app tests with the
`.coverage-floor.yml` floor, gem SBOM, brakeman + bundler-audit, blocking licence gate; release and
nightly), never a copy of its jobs. A version in `lib/thecore_dataentry_commons/version.rb` with no tag
yet, pushed to `release/3`, is published to RubyGems only when every job is green, with the SBOM
and the JUnit report on the GitHub release. Lint blocks since the 2026-12-10 freeze in
`.rubocop_todo.yml`: new code adds no offence, old ones are fixed when touched, never by mass
autocorrect. Never bump the version unless a release is intended. Then, in each host app,
`bundle update thecore_dataentry_commons --conservative` and commit `Gemfile.lock` together with the
moved submodule pointer.

Behaviour inventory: `docs/BEHAVIOUR_INVENTORY.md` (thecore ADR 0013); its Optional integrations
section classifies every guard on a constant outside the gemspec's closure (ADR 0014).

## Security scanning

The ATOM CI line's brakeman and bundler-audit block (see CI and release). The rest is configured
in the GitHub repository settings, not in files:

- **CodeQL** default setup (Ruby, the Actions workflows, and JavaScript/TypeScript where the gem
  ships any): on every push to `release/3`, on pull requests and weekly. Findings: Security → Code
  scanning. They never block a release: GitHub notifies the owner. When one needs work, open a
  GitHub issue (see Agent skills).
- **Secret scanning with push protection**: a push containing a recognised secret is rejected. If
  it fires on a real secret, remove it from the commit and rotate the secret; never bypass it.
- **Dependabot alerts and security updates**, but no `dependabot.yml`, so no routine version-bump
  pull requests. This gem commits no `Gemfile.lock`, so Dependabot only sees the gemspec and the
  workflow Actions: CVEs in the resolved Ruby dependencies are caught by the ATOM CI line's
  bundler-audit (blocking at release and nightly) and in the host apps' pipelines.

## Agent skills

### Issue tracker

Tasks, issues, bugs, tickets and specs for this repository live **only** in its GitHub Issues
(`gabrieletassoni/thecore_dataentry_commons`), handled with the `gh` CLI. See `docs/agents/issue-tracker.md`.

**Mandatory rule.** Whenever a skill or development work creates, reads, updates, comments on,
assigns, blocks or closes a task, issue, bug, ticket or spec (for example /to-tickets, /to-spec,
/triage, /wayfinder, /implement, /diagnosing-bugs, /code-review, closing a piece of work, a bug found
during a session), do it in this repository's GitHub Issues following `docs/agents/issue-tracker.md`.
Never use private tracker, `.scratch/` or local Markdown files as a tracker: private tracker is only for the repositories
on Bancolini's GitLab. `#123` means a GitHub issue number of this repository. If `gh` doesn't work,
stop and say so instead of falling back to another tracker.

### Triage labels

The five canonical triage roles map to GitHub labels with the same name (`needs-triage`,
`needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root, created lazily when the first
term or decision is resolved. See `docs/agents/domain.md`.

### Skills

Matt Pocock's skills come from the `mattpocock-skills` Claude Code plugin installed on the
developer's **host** (`claude plugins install mattpocock-skills`, official marketplace), never
vendored here: no `.agents/skills/`, `.claude/commands/` or `skills-lock.json`. Its `ask-matt` skill
maps how the skills connect.
