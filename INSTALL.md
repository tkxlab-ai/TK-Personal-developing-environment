# Install Guide

This guide covers every file in the repository: what it is, where it goes, how to check it, upgrade it and remove it. The short version is in the [README](README.md#4-quick-start).

| File | Installed as | Needed for |
|---|---|---|
| `tmux.conf` | `~/.tmux.conf` | tmux |
| `sys_stats.sh` | `~/.tmux/sys_stats.sh` | The IP, CPU, memory and load readout in the pane borders |
| `trim_copy.sh` | `~/.tmux/trim_copy.sh` | Trimmed copies to the system clipboard |
| [TPM](https://github.com/tmux-plugins/tpm) | `~/.tmux/plugins/tpm` | Loaded by the last line of `tmux.conf` |
| `tmux_auto_attach.sh` | Appended to `~/.zshrc` or `~/.bashrc` | Every new terminal joining the `workspace` session |
| `ghostty.conf` | `~/.config/ghostty/config` | Optional, macOS: the Ghostty terminal settings |
| `starship.toml` | `~/.config/starship.toml` | Optional: the Starship prompt |

Every step below backs up a file before replacing it.

## 1. Requirements

**macOS** (Homebrew):

```bash
brew install tmux git
brew install --cask font-jetbrains-mono-nerd-font   # icons; select it in your terminal
```

**Ubuntu 22.04 or later**:

```bash
sudo apt update && sudo apt install -y tmux git curl
sudo apt install -y xclip   # only on a machine with a desktop
```

Check the version with `tmux -V`; it must be 3.2 or later. The Nerd Font belongs on the computer whose terminal you look at, not on the servers you log in to.

## 2. tmux files

```bash
git clone --depth 1 https://github.com/tkxlab-ai/TK-Personal-developing-environment.git
cd TK-Personal-developing-environment
[ -f ~/.tmux.conf ] && cp ~/.tmux.conf ~/.tmux.conf.bak
mkdir -p ~/.tmux
cp tmux.conf ~/.tmux.conf
cp sys_stats.sh trim_copy.sh ~/.tmux/
chmod +x ~/.tmux/sys_stats.sh ~/.tmux/trim_copy.sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

If tmux is already running, load the new config without closing anything:

```bash
tmux source-file ~/.tmux.conf
```

## 3. Optional: Ghostty (macOS)

`ghostty.conf` uses the `matrix` theme, the fonts `JetBrainsMono NFM Bold` (from the Nerd Font above) and `PingFang SC Semibold` (part of macOS), size 16, a block cursor and 10% taller cells.

```bash
brew install --cask ghostty
mkdir -p ~/.config/ghostty
[ -f ~/.config/ghostty/config ] && cp ~/.config/ghostty/config ~/.config/ghostty/config.bak
cp ghostty.conf ~/.config/ghostty/config
/Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config && echo "config ok"
```

Reload a running Ghostty with `Cmd+Shift+,`.

## 4. Optional: Starship

`starship.toml` is based on Starship's [Tokyo Night preset](https://starship.rs/presets/tokyo-night): directory, git branch and status, Node.js, Rust, Go and PHP versions, and the time. It needs a Nerd Font.

```bash
brew install starship   # macOS; for other systems see https://starship.rs
mkdir -p ~/.config
[ -f ~/.config/starship.toml ] && cp ~/.config/starship.toml ~/.config/starship.toml.bak
cp starship.toml ~/.config/starship.toml
grep -q 'starship init zsh' ~/.zshrc || echo 'eval "$(starship init zsh)"' >> ~/.zshrc
```

Do this before step 5, so that the auto-attach block stays the last part of `~/.zshrc`.

## 5. Auto-attach block

`tmux_auto_attach.sh` holds the block that makes every new terminal attach to the `workspace` session, or create it. Append it to the startup file of your shell:

```bash
cp ~/.zshrc ~/.zshrc.bak && cat tmux_auto_attach.sh >> ~/.zshrc      # macOS (zsh)
cp ~/.bashrc ~/.bashrc.bak && cat tmux_auto_attach.sh >> ~/.bashrc   # Linux (bash)
```

How it behaves:

- It runs only in interactive shells that are not already inside tmux.
- It is skipped in the VS Code and JetBrains terminals.
- When tmux is missing or fails to start, you stay in the normal shell.
- After a normal detach (`Ctrl-b d`) or exit, the terminal closes; the session keeps running.
- On a server, put it in `~/.bashrc` there too: every SSH login then returns to the same session. When you log in from a tmux pane, the server's tmux opens inside it; `Ctrl-b Ctrl-b` sends the prefix to the inner one.

## 6. Verify

```bash
tmux -V                                                     # 3.2 or later
sh -n ~/.tmux/sys_stats.sh && bash -n ~/.tmux/trim_copy.sh && echo "syntax ok"
tmux -L cfgcheck -f /dev/null new-session -d \; source-file ~/.tmux.conf; echo "exit $?"
tmux -L cfgcheck kill-server
sh ~/.tmux/sys_stats.sh; echo   # the IP segment, then the last sample or "(loading)" before the first one
```

`exit 0` means the config loaded. `exit 127` with `'~/.tmux/plugins/tpm/tpm' returned 127` means TPM is missing.

From v2.4.0 on, each [release](https://github.com/tkxlab-ai/TK-Personal-developing-environment/releases) carries `checksums.txt`: the SHA-256 of every file in the repository at that version. To check a release:

```bash
TAG=v2.4.0   # the release to check
git clone --depth 1 --branch "$TAG" https://github.com/tkxlab-ai/TK-Personal-developing-environment.git tkenv-check
cd tkenv-check
curl -fsSLO "https://github.com/tkxlab-ai/TK-Personal-developing-environment/releases/download/$TAG/checksums.txt"
shasum -a 256 -c checksums.txt    # macOS; on Linux: sha256sum -c checksums.txt
```

## 7. Upgrade

```bash
cd TK-Personal-developing-environment && git pull
cp tmux.conf ~/.tmux.conf
cp sys_stats.sh trim_copy.sh ~/.tmux/
tmux source-file ~/.tmux.conf
```

- Running sessions keep running; the new `sys_stats.sh` is used from its next run.
- Copy `ghostty.conf` and `starship.toml` again if you use them.
- If the [changelog](CHANGELOG.md) lists a change to `tmux_auto_attach.sh`, replace the old block in `~/.zshrc` or `~/.bashrc` with the new one.
- An upgrade overwrites your own edits to the copied files, so note them before you upgrade.

## 8. Uninstall

```bash
rm ~/.tmux.conf ~/.tmux/sys_stats.sh ~/.tmux/trim_copy.sh
rm -rf ~/.tmux/plugins/tpm   # only if you installed TPM for this setup
rm -rf "${TMPDIR:-/tmp}/tmux_sys_stats.$(id -u).d"
[ -f ~/.tmux.conf.bak ] && mv ~/.tmux.conf.bak ~/.tmux.conf
```

- Delete the auto-attach block from `~/.zshrc` or `~/.bashrc`, or restore the `.bak` copy made in step 5 if you have not changed the file since.
- Ghostty and Starship: restore `~/.config/ghostty/config.bak` and `~/.config/starship.toml.bak`, or delete the copied files. Remove the `starship init` line from `~/.zshrc` if you added it.
- Sessions that are already running stay until you end them; `tmux kill-server` ends all of them.

## 9. Troubleshooting

See the troubleshooting list in the [README](README.md#4-quick-start) and the [FAQ](README.md#10-faq). If something is still wrong, [open an issue](https://github.com/tkxlab-ai/TK-Personal-developing-environment/issues/new/choose) with your OS, `tmux -V`, your terminal and what you saw.
