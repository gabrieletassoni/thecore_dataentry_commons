# Changelog

## 3.0.3

- Fix: the English `ask_yes` label loaded as the boolean `true` (bare YAML `Yes`); it is now the string "Yes".
- Gemspec: GitHub homepage, source and changelog metadata, `required_ruby_version >= 3.1`.
- Test suite on PostgreSQL (dummy app on Rails 8.1) and a CI workflow that tests every push and pull request on release/3 and publishes only from release/3 after green tests.
