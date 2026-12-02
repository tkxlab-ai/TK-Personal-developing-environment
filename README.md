# TK Personal Developing Environment

Terminal setup used on macOS development machines and Linux servers: tmux (status bar with live system stats, readable window names, clipboard copy), the shell block that attaches every terminal to one tmux session, Ghostty and Starship.

## tmux

| File | Install to | What it does |
|---|---|---|
| `tmux.conf` | `~/.tmux.conf` | Main config. The same file is used on tmux 3.6a (macOS) and 3.2a (Linux): `allow-passthrough` is set with `-gq`, so versions without that option skip it silently. |
| `sys_stats.sh` | `~/.tmux/sys_stats.sh` | Status-bar segment: CPU, memory, load, process count and public IP. Samples are cached in a private per-user directory under `$TMPDIR` (created with mode 700, refused if it is a symlink or owned by someone else). Works with both BSD (macOS) and GNU (Linux) `stat`. |
| `trim_copy.sh` | `~/.tmux/trim_copy.sh` | Copy-mode helper: trims leading and trailing whitespace of the whole selection (inner indentation is kept) and copies it with `pbcopy`, `xclip` or `xsel`. |
| [TPM](https://github.com/tmux-plugins/tpm) | `~/.tmux/plugins/tpm` | Plugin manager; it is the only plugin. |
| Section 8 of `zshrc_tkx_block.txt` | `~/.zshrc` (macOS) or `~/.bashrc` (Linux) | Every new terminal attaches to the `workspace` session (`tmux new-session -A -s workspace`) and closes after a normal detach or exit. Skipped inside tmux, in VS Code and JetBrains terminals, and when tmux is missing (the shell stays open). |

### Install

```sh
mkdir -p ~/.tmux
cp tmux.conf ~/.tmux.conf
cp sys_stats.sh trim_copy.sh ~/.tmux/
chmod +x ~/.tmux/sys_stats.sh ~/.tmux/trim_copy.sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
# Add section 8 of zshrc_tkx_block.txt to ~/.zshrc (macOS) or ~/.bashrc (Linux).
# Inside a running tmux, reload without closing sessions:
tmux source-file ~/.tmux.conf
```

### Notes

- Status-bar icons need a Nerd Font, for example JetBrainsMono Nerd Font.
- `sys_stats.sh` looks up the public IP through `ifconfig.me` / `icanhazip.com` and caches it. Remove that part if you do not want the lookup.
- Window names show the current directory (up to 15 columns) and the running command. A process name that looks like a version number is shown as `claude`, because Claude Code reports its version as the process name.
- The right side of the status bar shows the last two levels of the current path (with `$HOME` folded to `~`) and the short host name.

## Other files

| File | Install to |
|---|---|
| `ghostty.conf` | `~/.config/ghostty/config` — theme `matrix`, JetBrainsMono Nerd Font Mono (bold) with PingFang SC for CJK text |
| `starship.toml` | `~/.config/starship.toml` — powerline-style prompt (directory, git, Node/Rust/Go/PHP versions, time); needs a Nerd Font |
| `zshrc_tkx_block.txt` | The managed block in `~/.zshrc`: PATH, locale, pyenv, fnm, Rust, AI CLI aliases, tmux auto-attach and the Starship prompt |
