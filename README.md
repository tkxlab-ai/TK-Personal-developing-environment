<div align="center">

# TK Personal Developing Environment — tmux, Ghostty and Starship setup for macOS and Linux

**One terminal setup for every machine you code on: each new terminal joins the same tmux session, every pane shows the machine's IP, CPU, memory and load, and copied text reaches your clipboard without stray whitespace.**

[![License: MIT](https://img.shields.io/badge/license-MIT-yellow.svg?style=for-the-badge)](LICENSE)
[![Release](https://img.shields.io/github/v/release/tkxlab-ai/TK-Personal-developing-environment?sort=semver&style=for-the-badge)](https://github.com/tkxlab-ai/TK-Personal-developing-environment/releases)
[![Platform](https://img.shields.io/badge/platform-macOS%20%C2%B7%20Linux-lightgrey.svg?style=for-the-badge)](#9-compatibility)
[![tmux](https://img.shields.io/badge/tmux-3.2%2B-blue.svg?style=for-the-badge)](#9-compatibility)

[English](README.md) · [中文](README_CN.md)

</div>

> 🔄 **Needs tmux 3.2 or later.** The same files run on macOS (Homebrew tmux) and Ubuntu 22.04 servers. AI coding CLIs such as Claude Code, Codex and OpenCode work inside it, and clipboard requests from programs in a pane are passed on to your terminal.

**[Documentation](#table-of-contents) · [Changelog](CHANGELOG.md) · [Report a bug](https://github.com/tkxlab-ai/TK-Personal-developing-environment/issues) · [Security](SECURITY.md)**

**Install**

```bash
git clone --depth 1 https://github.com/tkxlab-ai/TK-Personal-developing-environment.git
cd TK-Personal-developing-environment
[ -f ~/.tmux.conf ] && cp ~/.tmux.conf ~/.tmux.conf.bak   # keep your current config
mkdir -p ~/.tmux
cp tmux.conf ~/.tmux.conf
cp sys_stats.sh trim_copy.sh ~/.tmux/ && chmod +x ~/.tmux/sys_stats.sh ~/.tmux/trim_copy.sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
cat tmux_auto_attach.sh >> ~/.zshrc   # macOS (zsh); on Linux (bash) use ~/.bashrc
# upgrade: git pull here, repeat the two cp lines, then run: tmux source-file ~/.tmux.conf
```

Open a new terminal: it attaches to the `workspace` session. Details in [Quick Start](#4-quick-start) and [`INSTALL.md`](INSTALL.md).

---

## What's New

**v2.4.0 — 2026-12-03**

- README rewritten in English and Chinese. Corrected: the IP, CPU, memory and load readout is drawn in the **top border of each pane**, not in the status bar.
- `zshrc_tkx_block.txt` removed. It was a provisioning template that did not match the shell setup on the machines. [`tmux_auto_attach.sh`](tmux_auto_attach.sh) now holds the block that is actually in use.
- Added the MIT license, an install guide, a security policy, contributing guides, a code of conduct, and issue and pull request templates.

Full history → [`CHANGELOG.md`](CHANGELOG.md).

---

## Table of Contents

1. [Why TK Personal Developing Environment](#1-why-tk-personal-developing-environment)
2. [Philosophy](#2-philosophy)
3. [How It Works](#3-how-it-works)
4. [Quick Start](#4-quick-start)
5. [Command Surface](#5-command-surface)
6. [Configuration](#6-configuration)
7. [Testing](#7-testing)
8. [Security](#8-security)
9. [Compatibility](#9-compatibility)
10. [FAQ](#10-faq)
11. [Research & References](#11-research--references)
12. [Contributing](#12-contributing)
13. [License](#13-license)

---

## 1. Why TK Personal Developing Environment

Working across a laptop and several servers, it is easy to type into the wrong machine, lose a session when a window closes, or paste text with stray blank lines. This setup deals with each of these using plain tmux configuration and two small shell scripts.

| Situation | What goes wrong | How this setup handles it |
|---|---|---|
| Several machines open at once | A command lands on the wrong machine | Each machine's tmux shows its own IP in the top border of every pane and its short host name in the status bar. When you SSH into a server that has the same setup, the server's tmux opens inside your pane with its own readout |
| A terminal window closes or the connection drops | The shell and whatever runs in it are gone | Every new terminal attaches to the `workspace` session (`tmux new-session -A`), so work keeps running in tmux and the next terminal returns to it |
| Copying a selection out of tmux | Leading and trailing blank lines come along, or the text never reaches the system clipboard | Every copy (keys, mouse drag, double and triple click) goes through `trim_copy.sh`, which trims the selection as a whole and hands it to `pbcopy`, `xclip` or `xsel` |
| A program in a pane asks the terminal to copy (OSC 52) | tmux swallows the request | `set-clipboard on` and `allow-passthrough on` pass it on |
| A status helper waits on the network | The display stalls | `sys_stats.sh` prints the last sample at once and refreshes in the background; the public IP is looked up at most every 30 minutes, never in the foreground |
| Many windows named `zsh` or after a version number | Windows cannot be told apart | Window names show the directory and the running command; a version-shaped process name, which is how Claude Code appears, is shown as `claude` |

**Core approach.** The same tmux files run on every machine: one `tmux.conf` for tmux 3.6a on macOS and tmux 3.2a on Ubuntu, where an option that the older tmux lacks is set with `-q` and skipped quietly. The scripts pick the BSD or GNU form of each command at run time.

**Where it fits.** It is not a framework such as [Oh my tmux!](https://github.com/gpakosz/.tmux) and declares no plugins. It is the configuration the maintainer uses every day; before each release the tmux files are compared byte for byte with the copies running on their machines.

<sub>[↑ back to top](#table-of-contents)</sub>

---

## 2. Philosophy

Each principle comes from a source you can look up, followed by where this setup applies it.

### Do one thing well

> "Make each program do one thing well." — M. D. McIlroy, E. N. Pinson and B. A. Tague, [*UNIX Time-Sharing System: Foreword*](https://doi.org/10.1002/j.1538-7305.1978.tb02135.x), The Bell System Technical Journal (1978)

Each file has one job. `sys_stats.sh` only prints the readout, `trim_copy.sh` only trims and copies, and `tmux.conf` only configures tmux and calls the two scripts by path. TPM is loaded, but no plugin is declared.

### Fail-safe defaults

> "Base access decisions on permission rather than exclusion." — J. H. Saltzer and M. D. Schroeder, [*The Protection of Information in Computer Systems*](https://web.mit.edu/Saltzer/www/publications/protection/), Proceedings of the IEEE (1975)

`sys_stats.sh` keeps its cache in a directory it creates with mode 700. On every run it stops and shows `!CACHE-DIR` if that path is a symlink, is not a directory, or belongs to another user. Cache files are written under `umask 077` through `mktemp` and `mv`, so other users cannot read them or redirect the writes.

### Be liberal in what you accept

> "Be conservative in what you do, be liberal in what you accept from others." — J. Postel, [*RFC 793: Transmission Control Protocol*](https://www.rfc-editor.org/rfc/rfc793) (1981)

The same `tmux.conf` loads on tmux 3.2 and 3.6: `allow-passthrough`, which tmux 3.2 does not know, is set with `-gq` and skipped there. The scripts accept either tool family: `stat -f` or `stat -c`, `route` and `ipconfig` or `ip route`, `vm_stat` or `/proc/meminfo`, and `pbcopy`, `xclip` or `xsel`.

### Errors should never pass silently

> "Errors should never pass silently." — T. Peters, [*PEP 20: The Zen of Python*](https://peps.python.org/pep-0020/) (2004)

When a field cannot be sampled, the readout shows `!ERR` and that field reads 0. When the cache cannot be written it shows `!CACHE-WRITE-ERR`. `trim_copy.sh` exits with status 1 and prints a message when no clipboard tool exists.

<sub>[↑ back to top](#table-of-contents)</sub>

---

## 3. How It Works

```text
new terminal ─► ~/.zshrc or ~/.bashrc ─► auto-attach block
                (skipped inside tmux, in VS Code and JetBrains terminals, or without tmux)
                              │
                              ▼
               tmux new-session -A -s workspace     (attach, or create it)
                              │                      detach or exit ─► the terminal closes
                              ▼
┌ top border of every pane ──────────────────────────────────────────────────┐
│ IP: <LAN IP> → <public IP> │ CPU │ MEM │ LOAD │ processes      <full path> │
└────────────────────────────────────────────────────────────────────────────┘
  pane content
──────────────────────────────────────────────────────────────────────────────
 status bar:  session │ windows (directory + command) │ last two path levels | host
```

`pane-border-status top` turns the top border of each pane into a status line. Its left part is the output of `~/.tmux/sys_stats.sh`; its right part is the pane's full current path. The status bar at the bottom shows the session name (click it to switch sessions), the window list with the active window highlighted, and, on the right, the last two levels of the current path with your home folded to `~`, then the short host name.

tmux runs `sys_stats.sh` for each pane about every 5 seconds (`status-interval`). The script never waits for a sample:

```text
1. print the IP segment     LAN IP probed now; public IP read from its cache
2. print the last sample    or "(loading)" before the first one exists
3. sample older than 5 s?   take a lock, then in a background process:
                              public IP older than 30 min → curl, accept it only if it is IPv4, cache it
                              sample CPU, memory, load and processes → write the cache
```

| What you see | Produced by | Checked by |
|---|---|---|
| LAN IP | `get_ip` in `sys_stats.sh` on every run: the source address of the default route (`ip route get` on Linux, `route` and `ipconfig` on macOS), with fallbacks | Shown as `?` when every probe fails |
| Public IP | Background refresh, at most every 30 minutes: `ifconfig.me`, then `ipv4.icanhazip.com`. Shown after the LAN IP only when the two differ | Must be a valid IPv4 address before it is cached; on failure the old value stays |
| CPU, MEM, LOAD, processes | Background sample, at most every 5 seconds. LOAD is the 1-minute load average divided by the number of cores | `!ERR` when a field fails |
| Cache directory | `mkdir -m 700` under `${TMPDIR:-/tmp}` | Owner, type and symlink check on every run (`!CACHE-DIR`) |
| Window names | tmux `automatic-rename-format` | — |
| Copied text | `trim_copy.sh` | Exit status 1 and a message when no clipboard tool exists |

<sub>[↑ back to top](#table-of-contents)</sub>

---

## 4. Quick Start

### 1 · Prerequisites

- tmux 3.2 or later: `brew install tmux` on macOS, `sudo apt install tmux` on Ubuntu. Check with `tmux -V`.
- `git` to fetch TPM, and `curl` for the public IP (optional: without it only the LAN IP is shown).
- A Nerd Font selected in your terminal for the icons, for example JetBrainsMono Nerd Font.
- On a Linux desktop, `xclip` or `xsel` for the clipboard. macOS has `pbcopy`.

### 2 · Install

```bash
git clone --depth 1 https://github.com/tkxlab-ai/TK-Personal-developing-environment.git
cd TK-Personal-developing-environment
[ -f ~/.tmux.conf ] && cp ~/.tmux.conf ~/.tmux.conf.bak
mkdir -p ~/.tmux
cp tmux.conf ~/.tmux.conf
cp sys_stats.sh trim_copy.sh ~/.tmux/ && chmod +x ~/.tmux/sys_stats.sh ~/.tmux/trim_copy.sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
cat tmux_auto_attach.sh >> ~/.zshrc    # macOS (zsh)
cat tmux_auto_attach.sh >> ~/.bashrc   # Linux (bash)
```

Use one of the last two lines. Ghostty and Starship are optional; see [`INSTALL.md`](INSTALL.md).

### 3 · First use

Open a new terminal window. It attaches to the `workspace` session, or creates it. Then:

- Right-click a pane for the menu: new window, splits, switch, rename, close.
- Drag over text with the mouse. On release, the text is trimmed and copied.
- Press `Ctrl-b d` to detach. The terminal closes and the session keeps running; the next terminal you open returns to it.
- After editing `~/.tmux.conf`, press `Ctrl-b r` to reload it.

### Upgrade

```bash
cd TK-Personal-developing-environment && git pull
cp tmux.conf ~/.tmux.conf
cp sys_stats.sh trim_copy.sh ~/.tmux/
tmux source-file ~/.tmux.conf
```

Running sessions keep running, and the new `sys_stats.sh` is used from its next run. If the [changelog](CHANGELOG.md) lists a change to `tmux_auto_attach.sh`, replace the block in your shell startup file. An upgrade overwrites your own edits to these files.

### Uninstall

```bash
rm ~/.tmux.conf ~/.tmux/sys_stats.sh ~/.tmux/trim_copy.sh
rm -rf ~/.tmux/plugins/tpm   # only if you installed TPM for this setup
rm -rf "${TMPDIR:-/tmp}/tmux_sys_stats.$(id -u).d"
[ -f ~/.tmux.conf.bak ] && mv ~/.tmux.conf.bak ~/.tmux.conf
```

Then delete the auto-attach block from `~/.zshrc` or `~/.bashrc`. Sessions that are already running stay until you end them (`tmux kill-server` ends all of them). Full details in [`INSTALL.md`](INSTALL.md).

<details>
<summary><b>Troubleshooting</b></summary>

- **`'~/.tmux/plugins/tpm/tpm' returned 127` when tmux starts.** TPM is not installed at `~/.tmux/plugins/tpm`. Clone it as shown above, or delete the last line of `~/.tmux.conf`.
- **Icons show as boxes or question marks.** Select a Nerd Font in your terminal.
- **The pane border keeps showing `(loading)`.** No sample has been written yet. It normally appears after the next refresh; if it stays, the script cannot create files in its cache directory under `${TMPDIR:-/tmp}`. Check free space and permissions there.
- **`!CACHE-DIR`.** `${TMPDIR:-/tmp}/tmux_sys_stats.<uid>.d` is a symlink, is not a directory, or belongs to another user. Look at it, remove it, and the script creates it again.
- **`!ERR`.** One of CPU, memory, load or process count could not be read on this system; that value reads 0.
- **Only the LAN IP is shown.** There is no `curl`, no network, or neither lookup service answered. It is also normal on a server whose public IP is its own address, because the public IP is shown only when it differs from the LAN IP.
- **Copied text is not on the clipboard.** `trim_copy.sh` needs `pbcopy`, `xclip` or `xsel`. Without one, the text is still in tmux's paste buffer: `Ctrl-b ]` pastes it.

</details>

<sub>[↑ back to top](#table-of-contents)</sub>

---

## 5. Command Surface

The prefix is tmux's default, `Ctrl-b`; the config does not change it.

| Keys | Action |
|---|---|
| prefix `h` `j` `k` `l` | Move to the pane on the left, below, above, on the right |
| prefix `H` `J` `K` `L` | Resize the pane by 5 cells; repeatable without pressing the prefix again |
| prefix `z` | Zoom or unzoom the pane |
| prefix `S` | Toggle typing into every pane of the window at once (`synchronize-panes`) |
| prefix `m` / `M` | Mouse on / off |
| prefix `r` | Reload `~/.tmux.conf` |
| prefix `s` | Choose a session or window from a tree |
| prefix `X` | Kill the current session after confirming |
| prefix `e` | Open a shell in a popup, 80% of the width and height |

`l`, `L`, `m`, `M` and `r` replace tmux's defaults (last window, last session, mark pane, clear mark, refresh client).

| Mouse | Action |
|---|---|
| Right-click a pane | `DevOps Console` menu: `New Window` (`n`), `Split Vertical` (`v`, side by side), `Split Horizontal` (`s`, stacked), `Switch Session/Window` (`w`), `Rename Window` (`r`), `Kill Current Pane` (`x`), `Kill Current Window` (`q`) |
| Click the session name at the left of the status bar | Choose a session from a tree |
| Drag over text | Select it; on release it is trimmed and copied |
| Double-click / triple-click | Select a word / a line, then trim and copy it. When the program in the pane uses the mouse itself, the click goes to the program |
| Wheel in copy mode | Scroll 2 lines per step |

| Copy mode (vi keys) | Action |
|---|---|
| `v` | Start a selection |
| `Ctrl-v` | Toggle rectangle selection |
| `y` or `Enter` | Trim and copy the selection, then leave copy mode |

Double-click treats `_`, `-`, `/`, `.` and `:` as part of a word, because `word-separators` is set to the space and `='"()[]{}<>` only, so a whole path or variable name is selected in one go.

<sub>[↑ back to top](#table-of-contents)</sub>

---

## 6. Configuration

| Setting | Where | Value | Purpose |
|---|---|---|---|
| `TTL` | `sys_stats.sh` | `5` | Seconds before the CPU, memory, load and process sample is refreshed |
| `PUB_IP_TTL` | `sys_stats.sh` | `1800` | Seconds before the public IP is looked up again |
| `STALE_LOCK_SEC` | `sys_stats.sh` | `60` | A lock older than this whose process is gone is removed |
| `TMPDIR` | environment | `/tmp` when unset | Parent of the cache directory `tmux_sys_stats.<uid>.d` |
| `status-interval` | `tmux.conf` | `5` | Seconds between redraws of the status bar and pane borders |
| `history-limit` | `tmux.conf` | `50000` | Scrollback lines per pane |
| `escape-time` | `tmux.conf` | `50` | Milliseconds tmux waits after Esc for the rest of a key sequence; kept low so Esc in Vim acts at once |
| `base-index`, `pane-base-index` | `tmux.conf` | `1` | Windows and panes are numbered from 1; `renumber-windows` closes gaps |
| `default-terminal` | `tmux.conf` | `tmux-256color` | With true colour for outer `xterm-256color` terminals |
| `update-environment` | `tmux.conf` | `DISPLAY` `WAYLAND_DISPLAY` `XDG_RUNTIME_DIR` `WSL_DISTRO_NAME` `WSL_INTEROP` `SSH_AUTH_SOCK` `SSH_CONNECTION` | Copied from the attaching client into the session, so windows and panes opened after a reattach use your current SSH agent and display |

| File | Installed as | Notes |
|---|---|---|
| `tmux.conf` | `~/.tmux.conf` | Loads TPM on its last line |
| `sys_stats.sh` | `~/.tmux/sys_stats.sh` | Called by path from `pane-border-format` |
| `trim_copy.sh` | `~/.tmux/trim_copy.sh` | Called by path from the copy bindings |
| `tmux_auto_attach.sh` | Appended to `~/.zshrc` or `~/.bashrc` | Not installed as a file |
| `ghostty.conf` | `~/.config/ghostty/config` | macOS: theme `matrix`, font `JetBrainsMono NFM Bold` with `PingFang SC Semibold` for Chinese text, size 16, block cursor, cell height +10% |
| `starship.toml` | `~/.config/starship.toml` | Based on Starship's Tokyo Night preset; needs `eval "$(starship init zsh)"` in `~/.zshrc` |

At this release the tmux files are identical on all of the maintainer's machines; `ghostty.conf` and `starship.toml` are the settings of their main Mac.

To change a value, edit the installed copy and reload with `Ctrl-b r`. Note your edits: an upgrade copies the published files over them.

<sub>[↑ back to top](#table-of-contents)</sub>

---

## 7. Testing

There is no automated test suite and no CI in this repository; nothing runs on push. Before each release the maintainer runs these checks:

| Check | How |
|---|---|
| Shell syntax | `sh -n sys_stats.sh`, `bash -n trim_copy.sh`, `bash -n` and `zsh -n` on `tmux_auto_attach.sh` |
| Lint | `shellcheck -S warning` on the three shell files. It flags `test -O` in `sys_stats.sh` as outside POSIX (SC3067); `dash` and `bash`, the `/bin/sh` of Ubuntu and macOS, both support it |
| Config loads | `tmux.conf` sourced into a separate tmux server (`tmux -L`) exits with status 0 |
| Script behaviour | `sys_stats.sh` run with a temporary `TMPDIR` prints `(loading)`, then a full sample; a symlinked cache directory gives `!CACHE-DIR`. `trim_copy.sh` exits 1 when no clipboard tool exists |
| Same as in use | File hashes compared with the copies on the maintainer's macOS and Ubuntu machines |
| Nothing private | Every published file is scanned for addresses, host names, user paths, e-mail addresses and keys |

To check your own install:

```bash
sh -n ~/.tmux/sys_stats.sh && bash -n ~/.tmux/trim_copy.sh && echo "syntax ok"
tmux -L cfgcheck -f /dev/null new-session -d \; source-file ~/.tmux.conf; echo "exit $?"
tmux -L cfgcheck kill-server
```

`exit 0` means the config loaded. `exit 127` with `'~/.tmux/plugins/tpm/tpm' returned 127` means TPM is missing.

<sub>[↑ back to top](#table-of-contents)</sub>

---

## 8. Security

This setup touches your terminal, the tmux server you start, one cache directory under `$TMPDIR`, and two public web services.

- **Cache directory.** Created with mode 700 and checked on every run: owned by you, a real directory, not a symlink. Files in it are written under `umask 077` through `mktemp` and `mv`. Other users on a shared machine cannot read your public IP from it or redirect the writes.
- **Network.** The only traffic is the public IP lookup: an HTTPS request to `ifconfig.me`, then `ipv4.icanhazip.com` if needed, at most every 30 minutes, from the background. Those services see the request. The answer is kept only if it is an IPv4 address. [FAQ](#10-faq) shows how to turn the lookup off.
- **Escape sequences.** `allow-passthrough on` and `set-clipboard on` let programs in a visible pane send escape sequences to your terminal and set your clipboard. That is what lets AI CLIs and editors copy from inside tmux, but it applies to anything printed in the pane, such as an untrusted file or remote output. If that matters to you, set `allow-passthrough off`; `set-clipboard external` still lets tmux's own copies reach the terminal while ignoring requests from programs.
- **No credentials.** No file reads, stores or prints a secret. `SSH_AUTH_SOCK` is in `update-environment` only so that panes opened after a reattach use your current SSH agent.

Report vulnerabilities privately, as described in [`SECURITY.md`](SECURITY.md).

<sub>[↑ back to top](#table-of-contents)</sub>

---

## 9. Compatibility

| Surface | Support |
|---|---|
| macOS | tmux 3.6a from Homebrew; the maintainer's daily setup |
| Ubuntu 22.04 | tmux 3.2a from the distribution; the maintainer's servers |
| Other Linux | Expected to work where `ip`, `/proc`, `ps` and `curl` exist; not tested |
| tmux | 3.2 or later: `display-popup` and `terminal-features` were added in 3.2. `allow-passthrough`, added in 3.3, is skipped quietly on 3.2 |
| Shells | Auto-attach block: zsh and bash. `sys_stats.sh` runs as `/bin/sh`, which is bash on macOS and dash on Ubuntu. `trim_copy.sh`: bash |
| Terminals | Any 256-colour terminal; the icons need a Nerd Font. Used daily with Ghostty. VS Code and JetBrains terminals skip the auto-attach block |
| CI | None |

**Known issue (macOS).** `trim_copy.sh` drops blank lines inside a selection and joins the text on either side of them, because the `awk` that ships with macOS reads `RS="\0"` as paragraph mode. Selections without blank lines, and every copy on Linux, are not affected. A fix is being prepared; until it is released, paste such text inside tmux with `Ctrl-b ]`, which keeps the original selection.

<sub>[↑ back to top](#table-of-contents)</sub>

---

## 10. FAQ

<details>
<summary><b>Why is the readout at the top of each pane instead of in the status bar?</b></summary>

`tmux.conf` sets `pane-border-status top` and puts `#(~/.tmux/sys_stats.sh)` in `pane-border-format`, so every pane carries it, along with that pane's full path. The status bar keeps the session name, the window list, a short path and the host name. To move the readout, put `#(~/.tmux/sys_stats.sh)` in `status-left` or `status-right` instead.
</details>

<details>
<summary><b>What happens when I SSH from a tmux pane into a server with the same setup?</b></summary>

SSH does not pass `$TMUX` on, so the server's shell runs the auto-attach block and its own tmux opens inside your pane, with the server's IP in its pane border and the server's host name in its status bar. `Ctrl-b Ctrl-b` sends the prefix to the inner tmux (tmux's default `send-prefix` binding). Detaching from the inner tmux ends the SSH login, and the session waits on the server for your next login.
</details>

<details>
<summary><b>How do I turn off the public IP lookup?</b></summary>

In `~/.tmux/sys_stats.sh`, delete the block under `Public IP refresh (30-min TTL)` in Step 4, then delete `${TMPDIR:-/tmp}/tmux_sys_stats.<uid>.d/tmux_sys_stats.<uid>.pubip`, or the last value stays on screen. The LAN IP is still shown. Redo this after each upgrade.
</details>

<details>
<summary><b>How do I get a terminal without tmux?</b></summary>

VS Code and JetBrains terminals already skip the block. Anywhere else, remove the block from `~/.zshrc` or `~/.bashrc`, or comment it out.
</details>

<details>
<summary><b>Why does a window show <code>claude</code> instead of the program name?</b></summary>

When a pane's process name looks like a version number such as `2.1.30`, the window is named `claude`, because Claude Code presents its version as its process name. Any other program whose process name looks like a version is named `claude` too.
</details>

<details>
<summary><b>Does copying work on a server without a desktop?</b></summary>

`trim_copy.sh` finds no clipboard tool there and exits with an error, but tmux still keeps the text in its paste buffer (`Ctrl-b ]` pastes it). Because `set-clipboard` is on, tmux also asks your terminal to copy the text through OSC 52; whether that reaches your clipboard depends on your terminal's OSC 52 setting, and that copy is not trimmed.
</details>

<sub>[↑ back to top](#table-of-contents)</sub>

---

## 11. Research & References

| Work | Author / source | Used for |
|---|---|---|
| [tmux manual](https://man.openbsd.org/tmux) | tmux project | Format modifiers such as `#{s/…/…/:…}`, `#{=/N/…:…}` and `#{m/r:…}`; `set-clipboard`, `allow-passthrough` |
| [tmux CHANGES](https://github.com/tmux/tmux/blob/master/CHANGES) | tmux project | Which release added `display-popup`, `terminal-features` and `allow-passthrough` |
| [TPM](https://github.com/tmux-plugins/tpm) | tmux-plugins | Plugin manager loaded at the end of `tmux.conf` |
| [Tokyo Night preset](https://starship.rs/presets/tokyo-night) | Starship | Base of `starship.toml` |
| [Ghostty configuration](https://ghostty.org/docs/config) | Ghostty | Options in `ghostty.conf` |
| [Nerd Fonts](https://www.nerdfonts.com/) | Ryan L McIntyre and contributors | Icons in the pane border, status bar and prompt |
| [UNIX Time-Sharing System: Foreword](https://doi.org/10.1002/j.1538-7305.1978.tb02135.x) (1978) | M. D. McIlroy, E. N. Pinson, B. A. Tague | Principle: one job per file |
| [The Protection of Information in Computer Systems](https://web.mit.edu/Saltzer/www/publications/protection/) (1975) | J. H. Saltzer, M. D. Schroeder | Principle: fail-safe cache directory |
| [RFC 793](https://www.rfc-editor.org/rfc/rfc793) (1981) | J. Postel | Principle: accept both tool families and both tmux versions |
| [PEP 20](https://peps.python.org/pep-0020/) (2004) | T. Peters | Principle: visible error markers |
| [ifconfig.me](https://ifconfig.me), [icanhazip.com](https://icanhazip.com) | Their operators | Public IP lookups |

Further reading: [Oh my tmux!](https://github.com/gpakosz/.tmux), a larger, self-contained tmux configuration.

Thanks to the tmux, TPM, Starship, Ghostty and Nerd Fonts projects.

<sub>[↑ back to top](#table-of-contents)</sub>

---

## 12. Contributing

This repository publishes the setup that runs on the maintainer's machines. Changes are made there first and then published here, so pull requests are not merged directly.

1. Open an [issue](https://github.com/tkxlab-ai/TK-Personal-developing-environment/issues/new/choose) with what you saw, your OS, `tmux -V` and your terminal.
2. If you have a fix, attach it to the issue as a diff (`git diff` output).
3. Accepted changes are applied upstream, released as a new version and credited in the [changelog](CHANGELOG.md).

Details in [`CONTRIBUTING.md`](CONTRIBUTING.md). Community rules: [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md). Vulnerabilities go through [`SECURITY.md`](SECURITY.md), not public issues.

<sub>[↑ back to top](#table-of-contents)</sub>

---

## 13. License

[MIT](LICENSE) © 2026 TKXLAB.AI

---

<div align="center">

**[TK Personal Developing Environment](https://github.com/tkxlab-ai/TK-Personal-developing-environment)** · one tmux setup for every machine you code on

</div>
