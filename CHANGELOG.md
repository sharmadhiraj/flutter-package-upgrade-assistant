# Changelog

## Unreleased

- Read the pub.dev API instead of scraping the HTML page.
- Read `dependencies` and `dev_dependencies` by section and rewrite only the matching line, keeping comments, quotes and `^`.
- Skip `path`, `git`, `sdk` dependencies, ranges and `any`; never downgrade.
- Add `--dry-run` and `--help`; exit with code 1 when pubspec.yaml is not found.
- Add tests and CI.

Migrating: usage is unchanged (`dart main.dart [path]`).
