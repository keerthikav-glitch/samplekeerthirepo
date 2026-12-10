# Keylogger Logs Directory

Store session `.log` files inside `keylogger/Windows/logs/` (for example, `YYYY-MM-DD__HH-MM-SS.log`).

The `commit-progression-changelog-builder` skill automatically scans `keylogger/Windows/logs/` for the most recently modified `.log` file and writes a 3–4 line comparison into `CHANGELOG.md`.
