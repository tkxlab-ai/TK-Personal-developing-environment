# Changelog

Notable changes to this project, newest first. Versions follow [Semantic Versioning](https://semver.org/): a major version changes install paths or the file layout, a minor version changes behaviour or adds files, a patch fixes mistakes.

## v2.4.0 — 2026-12-03

### Added

- `README_CN.md`: the README in Chinese, with the same sections as the English one.
- `tmux_auto_attach.sh`: the auto-attach block exactly as it runs on the maintainer's macOS and Linux machines, with a short header on how to install it.
- `INSTALL.md`, `LICENSE` (MIT), `SECURITY.md`, `CONTRIBUTING.md`, `CONTRIBUTING_CN.md`, `CODE_OF_CONDUCT.md`, `CHANGELOG.md`, `CHANGELOG_CN.md`, issue forms and a pull request template.

### Changed

- `README.md` rewritten: how it works, key bindings, configuration values, testing, security notes, compatibility and FAQ.

### Fixed

- The README said the IP, CPU, memory and load readout was in the status bar. It is drawn in the top border of each pane (`pane-border-status top`); the status bar shows the session, the windows, the last two path levels and the host name.

### Removed

- `zshrc_tkx_block.txt`. It was a provisioning template that does not match the shell setup on the maintainer's machines. Its tmux part is now `tmux_auto_attach.sh`.

### Known issue

- On macOS, `trim_copy.sh` drops blank lines inside a selection and joins the text on either side of them: the `awk` that ships with macOS reads `RS="\0"` as paragraph mode. Linux is not affected. The fix will ship in a later release.

`tmux.conf`, `sys_stats.sh`, `trim_copy.sh`, `ghostty.conf` and `starship.toml` are unchanged.

## v2.3.0 — 2026-12-02

First release.

- `tmux.conf`: one file for tmux 3.6a on macOS and 3.2a on Linux; `allow-passthrough` is set with `-gq`; shorter window names and status-bar path.
- `sys_stats.sh`: works with both BSD and GNU `stat`; the cache, the lock and the public-IP cache live in a private per-user directory; no direct writes to the cache path on errors.
- `zshrc_tkx_block.txt`: section 8 attaches with `tmux new-session -A` and stays in the shell when tmux is missing.
- `ghostty.conf`, `starship.toml`: the versions in use at the time.
- `README.md`: what each file does and where it goes.

Earlier commits, from May 2026, were not released.
