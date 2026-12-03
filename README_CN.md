<div align="center">

# TK Personal Developing Environment —— 适用于 macOS 与 Linux 的 tmux、Ghostty 与 Starship 配置

**在你写代码的每台机器上用同一套终端配置：每个新终端都进入同一个 tmux 会话，每个窗格都显示本机的 IP、CPU、内存和负载，复制的文字进剪贴板时不带多余的空白。**

[![License: MIT](https://img.shields.io/badge/license-MIT-yellow.svg?style=for-the-badge)](LICENSE)
[![Release](https://img.shields.io/github/v/release/tkxlab-ai/TK-Personal-developing-environment?sort=semver&style=for-the-badge)](https://github.com/tkxlab-ai/TK-Personal-developing-environment/releases)
[![Platform](https://img.shields.io/badge/platform-macOS%20%C2%B7%20Linux-lightgrey.svg?style=for-the-badge)](#9-兼容性)
[![tmux](https://img.shields.io/badge/tmux-3.2%2B-blue.svg?style=for-the-badge)](#9-兼容性)

[English](README.md) · [中文](README_CN.md)

</div>

> 🔄 **需要 tmux 3.2 或更高版本。** 同一套文件在 macOS（Homebrew 安装的 tmux）和 Ubuntu 22.04 服务器上都能用。Claude Code、Codex、OpenCode 等 AI 编程工具可以在里面正常使用，窗格里程序发出的剪贴板请求也会转给你的终端。

**[文档](#目录) · [更新日志](CHANGELOG_CN.md) · [报告缺陷](https://github.com/tkxlab-ai/TK-Personal-developing-environment/issues) · [安全](SECURITY.md)（英文）**

**安装**

```bash
git clone --depth 1 https://github.com/tkxlab-ai/TK-Personal-developing-environment.git
cd TK-Personal-developing-environment
[ -f ~/.tmux.conf ] && cp ~/.tmux.conf ~/.tmux.conf.bak   # 保留你现有的配置
mkdir -p ~/.tmux
cp tmux.conf ~/.tmux.conf
cp sys_stats.sh trim_copy.sh ~/.tmux/ && chmod +x ~/.tmux/sys_stats.sh ~/.tmux/trim_copy.sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
cat tmux_auto_attach.sh >> ~/.zshrc   # macOS（zsh）；Linux（bash）改用 ~/.bashrc
# 升级：在这里 git pull，重做上面两行 cp，再运行 tmux source-file ~/.tmux.conf
```

打开一个新终端，它会自动进入 `workspace` 会话。详见[快速开始](#4-快速开始)和 [`INSTALL.md`](INSTALL.md)（英文）。

---

## 更新摘要

**v2.4.0 — 2026-12-03**

- README 改写为中英两份。更正一处说明：IP、CPU、内存和负载显示在**每个窗格的上边框**里，不在状态栏。
- 删除 `zshrc_tkx_block.txt`。它是装机模板，和各台机器上实际的 shell 配置不一致。现在由 [`tmux_auto_attach.sh`](tmux_auto_attach.sh) 收录实际在用的那段代码。
- 新增 MIT 许可证、安装说明、安全策略、贡献指南、行为准则，以及问题和合并请求模板。

完整历史 → [`CHANGELOG_CN.md`](CHANGELOG_CN.md)。

---

## 目录

1. [为什么选择 TK Personal Developing Environment](#1-为什么选择-tk-personal-developing-environment)
2. [设计理念](#2-设计理念)
3. [工作原理](#3-工作原理)
4. [快速开始](#4-快速开始)
5. [命令面](#5-命令面)
6. [配置](#6-配置)
7. [测试](#7-测试)
8. [安全](#8-安全)
9. [兼容性](#9-兼容性)
10. [常见问题](#10-常见问题)
11. [研究与参考](#11-研究与参考)
12. [贡献](#12-贡献)
13. [许可](#13-许可)

---

## 1. 为什么选择 TK Personal Developing Environment

在一台笔记本和几台服务器之间来回工作，很容易在错的机器上敲命令、关掉窗口就丢了会话，或者粘贴出带多余空行的文字。这套配置只用 tmux 配置文件和两个小脚本来处理这些问题。

| 场景 | 会出什么问题 | 这套配置怎么处理 |
|---|---|---|
| 同时开着好几台机器 | 命令敲到了别的机器上 | 每台机器的 tmux 在每个窗格的上边框显示本机 IP，在状态栏显示短主机名。SSH 登录到装了同一套配置的服务器时，服务器的 tmux 会在你的窗格里打开，带着它自己的信息 |
| 终端窗口关了或连接断了 | shell 和里面运行的东西都没了 | 每个新终端都附加到 `workspace` 会话（`tmux new-session -A`），工作一直在 tmux 里运行，下一个终端会回到它 |
| 从 tmux 里复制一段选区 | 首尾的空行跟着进来，或者文字根本没进系统剪贴板 | 每次复制（按键、鼠标拖选、双击、三击）都经过 `trim_copy.sh`：把整段选区的首尾空白去掉，交给 `pbcopy`、`xclip` 或 `xsel` |
| 窗格里的程序请求终端复制（OSC 52） | tmux 把请求吞掉 | `set-clipboard on` 和 `allow-passthrough on` 把它转出去 |
| 状态栏小工具在等网络 | 显示卡住 | `sys_stats.sh` 立即输出上一次的采样，在后台刷新；公网 IP 最多每 30 分钟查一次，从不在前台查 |
| 一堆窗口都叫 `zsh` 或者叫一个版本号 | 分不清哪个是哪个 | 窗口名显示目录和正在运行的命令；看起来像版本号的进程名（Claude Code 就是这样显示的）显示为 `claude` |

**核心做法。** 每台机器用同一套 tmux 文件：macOS 上的 tmux 3.6a 和 Ubuntu 上的 tmux 3.2a 用同一份 `tmux.conf`，旧版本没有的选项用 `-q` 设置，在旧版本上悄悄跳过。脚本在运行时为每条命令选择 BSD 或 GNU 的写法。

**定位。** 它不是 [Oh my tmux!](https://github.com/gpakosz/.tmux) 那样的框架，也没有声明任何插件。它就是维护者每天在用的配置；每次发版前，这里的 tmux 文件都会与维护者机器上运行的副本逐字节比对。

<sub>[↑ 回到顶部](#目录)</sub>

---

## 2. 设计理念

每条原则都有可查的出处，后面写明这套配置在哪里落实它。

### 每个程序只做好一件事

> 「让每个程序只做好一件事。」——McIlroy、Pinson、Tague，[《UNIX 分时系统：前言》](https://doi.org/10.1002/j.1538-7305.1978.tb02135.x)，《贝尔系统技术期刊》（1978）

每个文件只有一项职责：`sys_stats.sh` 只输出那一行信息，`trim_copy.sh` 只去空白并复制，`tmux.conf` 只配置 tmux，并按路径调用这两个脚本。TPM 会被加载，但没有声明任何插件。

### 默认拒绝

> 「访问判定以许可为依据，而不是以排除为依据。」——Saltzer、Schroeder，[《计算机系统中的信息保护》](https://web.mit.edu/Saltzer/www/publications/protection/)，《IEEE 会刊》（1975）

`sys_stats.sh` 把缓存放在它自己用 700 权限建的目录里。每次运行时，只要这个路径是软链接、不是目录或属于别的用户，就停下来显示 `!CACHE-DIR`。缓存文件在 `umask 077` 下经 `mktemp` 和 `mv` 写入，其他用户读不到，也没法把写入转到别处。

### 对收到的东西宽容

> 「做事要保守，对别人送来的东西要宽容。」——Postel，[《RFC 793：传输控制协议》](https://www.rfc-editor.org/rfc/rfc793)（1981）

同一份 `tmux.conf` 在 tmux 3.2 和 3.6 上都能加载：tmux 3.2 不认识的 `allow-passthrough` 用 `-gq` 设置，在那里被跳过。脚本两类工具都接受：`stat -f` 或 `stat -c`，`route` 加 `ipconfig` 或 `ip route`，`vm_stat` 或 `/proc/meminfo`，以及 `pbcopy`、`xclip` 或 `xsel`。

### 错误不应悄悄放过

> 「错误不应悄悄放过。」——Peters，[《PEP 20：Python 之禅》](https://peps.python.org/pep-0020/)（2004）

某一项采样失败时，信息里出现 `!ERR`，那一项显示 0；缓存写不进去时显示 `!CACHE-WRITE-ERR`。找不到剪贴板工具时，`trim_copy.sh` 以状态 1 退出并输出一条提示。

<sub>[↑ 回到顶部](#目录)</sub>

---

## 3. 工作原理

```text
新终端 ─► ~/.zshrc 或 ~/.bashrc ─► 自动附加代码段
          （在 tmux 里、在 VS Code 和 JetBrains 终端里、或没装 tmux 时跳过）
                              │
                              ▼
               tmux new-session -A -s workspace     （有就附加，没有就新建）
                              │                      分离或退出 ─► 终端关闭
                              ▼
┌ 每个窗格的上边框 ─────────────────────────────────────────────────────┐
│ IP: <内网 IP> → <公网 IP> │ CPU │ MEM │ LOAD │ 进程数      <完整路径> │
└───────────────────────────────────────────────────────────────────────┘
  窗格内容
──────────────────────────────────────────────────────────────────────────
 状态栏：会话 │ 窗口（目录 + 命令） │ 路径最后两级 | 主机名
```

`pane-border-status top` 把每个窗格的上边框变成一行状态：左边是 `~/.tmux/sys_stats.sh` 的输出，右边是这个窗格当前的完整路径。底部状态栏依次显示会话名（点它可以切换会话）、窗口列表（当前窗口高亮），右侧是当前路径的最后两级（家目录折叠成 `~`）和短主机名。

tmux 大约每 5 秒（`status-interval`）为每个窗格运行一次 `sys_stats.sh`。这个脚本从不等待采样：

```text
1. 输出 IP 段          内网 IP 当场探测；公网 IP 从缓存读
2. 输出上一次的采样    第一次采样出来之前显示 "(loading)"
3. 采样超过 5 秒？     拿到锁，然后在后台进程里：
                         公网 IP 超过 30 分钟 → curl，确认是 IPv4 才写缓存
                         采样 CPU、内存、负载和进程数 → 写缓存
```

| 看到的内容 | 由谁产生 | 由谁检查 |
|---|---|---|
| 内网 IP | `sys_stats.sh` 里的 `get_ip`，每次运行都探测：取默认路由的源地址（Linux 用 `ip route get`，macOS 用 `route` 和 `ipconfig`），不行再换别的办法 | 全部探测失败时显示 `?` |
| 公网 IP | 后台刷新，最多每 30 分钟一次：先查 `ifconfig.me`，再查 `ipv4.icanhazip.com`。只有和内网 IP 不同时才显示在它后面 | 必须是合法的 IPv4 地址才写缓存；失败时保留旧值 |
| CPU、MEM、LOAD、进程数 | 后台采样，最多每 5 秒一次。LOAD 是 1 分钟平均负载除以核数 | 某项失败时显示 `!ERR` |
| 缓存目录 | 在 `${TMPDIR:-/tmp}` 下 `mkdir -m 700` | 每次运行都检查属主、类型和软链接（`!CACHE-DIR`） |
| 窗口名 | tmux 的 `automatic-rename-format` | — |
| 复制的文字 | `trim_copy.sh` | 没有剪贴板工具时以状态 1 退出并给出提示 |

<sub>[↑ 回到顶部](#目录)</sub>

---

## 4. 快速开始

### 1 · 前置条件

- tmux 3.2 或更高版本：macOS 上 `brew install tmux`，Ubuntu 上 `sudo apt install tmux`。用 `tmux -V` 查看版本。
- `git`（拉取 TPM）和 `curl`（查公网 IP；可选，没有它就只显示内网 IP）。
- 在终端里选用一款 Nerd Font 来显示图标，例如 JetBrainsMono Nerd Font。
- Linux 桌面上需要 `xclip` 或 `xsel` 来访问剪贴板；macOS 自带 `pbcopy`。

### 2 · 安装

```bash
git clone --depth 1 https://github.com/tkxlab-ai/TK-Personal-developing-environment.git
cd TK-Personal-developing-environment
[ -f ~/.tmux.conf ] && cp ~/.tmux.conf ~/.tmux.conf.bak
mkdir -p ~/.tmux
cp tmux.conf ~/.tmux.conf
cp sys_stats.sh trim_copy.sh ~/.tmux/ && chmod +x ~/.tmux/sys_stats.sh ~/.tmux/trim_copy.sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
cat tmux_auto_attach.sh >> ~/.zshrc    # macOS（zsh）
cat tmux_auto_attach.sh >> ~/.bashrc   # Linux（bash）
```

最后两行二选一。Ghostty 和 Starship 是可选的，见 [`INSTALL.md`](INSTALL.md)（英文）。

### 3 · 第一次使用

打开一个新终端窗口，它会附加到 `workspace` 会话（没有就新建）。然后：

- 在窗格上点右键打开菜单：新建窗口、分屏、切换、重命名、关闭。
- 用鼠标拖选文字，松开后去掉首尾空白并复制。
- 按 `Ctrl-b d` 分离：终端关闭，会话继续运行；下一个打开的终端会回到它。
- 改完 `~/.tmux.conf` 后按 `Ctrl-b r` 重新加载。

### 升级

```bash
cd TK-Personal-developing-environment && git pull
cp tmux.conf ~/.tmux.conf
cp sys_stats.sh trim_copy.sh ~/.tmux/
tmux source-file ~/.tmux.conf
```

正在运行的会话不受影响，新的 `sys_stats.sh` 从下一次运行起生效。如果[更新日志](CHANGELOG_CN.md)写了 `tmux_auto_attach.sh` 有改动，就替换 shell 启动文件里的那段代码。升级会覆盖你对这些文件做的改动。

### 卸载

```bash
rm ~/.tmux.conf ~/.tmux/sys_stats.sh ~/.tmux/trim_copy.sh
rm -rf ~/.tmux/plugins/tpm   # 只在 TPM 是为这套配置装的时候删
rm -rf "${TMPDIR:-/tmp}/tmux_sys_stats.$(id -u).d"
[ -f ~/.tmux.conf.bak ] && mv ~/.tmux.conf.bak ~/.tmux.conf
```

然后从 `~/.zshrc` 或 `~/.bashrc` 删掉自动附加代码段。已经在运行的会话会一直留着，直到你结束它们（`tmux kill-server` 会全部结束）。完整说明见 [`INSTALL.md`](INSTALL.md)（英文）。

<details>
<summary><b>排错</b></summary>

- **tmux 启动时提示 `'~/.tmux/plugins/tpm/tpm' returned 127`。** `~/.tmux/plugins/tpm` 下没有装 TPM。按上面的命令克隆它，或者删掉 `~/.tmux.conf` 的最后一行。
- **图标显示成方框或问号。** 在终端里选用 Nerd Font。
- **窗格边框一直显示 `(loading)`。** 还没有写出过采样。通常下一次刷新就会出现；如果一直不变，说明脚本没法在 `${TMPDIR:-/tmp}` 下它的缓存目录里建文件，检查那里的剩余空间和权限。
- **`!CACHE-DIR`。** `${TMPDIR:-/tmp}/tmux_sys_stats.<uid>.d` 是软链接、不是目录，或属于别的用户。先看一眼，删掉它，脚本会重新创建。
- **`!ERR`。** 这台机器上 CPU、内存、负载或进程数有一项读不出来，那一项显示 0。
- **只显示内网 IP。** 没有 `curl`、没有网络，或两个查询服务都没响应。服务器的公网 IP 就是它自己的地址时也是这样，因为公网 IP 只在和内网 IP 不同时才显示。
- **复制的文字不在剪贴板里。** `trim_copy.sh` 需要 `pbcopy`、`xclip` 或 `xsel`。没有的话文字仍在 tmux 的粘贴缓冲区里，按 `Ctrl-b ]` 粘贴。

</details>

<sub>[↑ 回到顶部](#目录)</sub>

---

## 5. 命令面

前缀键是 tmux 默认的 `Ctrl-b`，这份配置没有改它。

| 按键 | 作用 |
|---|---|
| 前缀 `h` `j` `k` `l` | 移到左、下、上、右边的窗格 |
| 前缀 `H` `J` `K` `L` | 把窗格调整 5 格；连按时不用再按前缀 |
| 前缀 `z` | 放大或还原窗格 |
| 前缀 `S` | 切换"同时输入到本窗口所有窗格"（`synchronize-panes`） |
| 前缀 `m` / `M` | 打开 / 关闭鼠标 |
| 前缀 `r` | 重新加载 `~/.tmux.conf` |
| 前缀 `s` | 从树形列表里选会话或窗口 |
| 前缀 `X` | 确认后结束当前会话 |
| 前缀 `e` | 在弹出窗口里打开一个 shell，宽高各占 80% |

`l`、`L`、`m`、`M`、`r` 会替换 tmux 的默认功能（上一个窗口、上一个会话、标记窗格、清除标记、刷新客户端）。

| 鼠标 | 作用 |
|---|---|
| 在窗格上点右键 | `DevOps Console` 菜单：`New Window`（`n`）、`Split Vertical`（`v`，左右分）、`Split Horizontal`（`s`，上下分）、`Switch Session/Window`（`w`）、`Rename Window`（`r`）、`Kill Current Pane`（`x`）、`Kill Current Window`（`q`） |
| 点状态栏左侧的会话名 | 从树形列表里选会话 |
| 拖选文字 | 选中；松开后去掉首尾空白并复制 |
| 双击 / 三击 | 选中一个词 / 一行，然后去空白并复制。窗格里的程序自己使用鼠标时，点击交给那个程序 |
| 复制模式下滚动滚轮 | 每格滚 2 行 |

| 复制模式（vi 键位） | 作用 |
|---|---|
| `v` | 开始选择 |
| `Ctrl-v` | 切换矩形选择 |
| `y` 或 `Enter` | 去空白并复制选区，然后退出复制模式 |

双击时 `_`、`-`、`/`、`.`、`:` 都算词的一部分，因为 `word-separators` 只设了空格和 `='"()[]{}<>`，所以一次就能选中整条路径或整个变量名。

<sub>[↑ 回到顶部](#目录)</sub>

---

## 6. 配置

| 设置 | 位置 | 值 | 作用 |
|---|---|---|---|
| `TTL` | `sys_stats.sh` | `5` | CPU、内存、负载和进程数采样的刷新间隔（秒） |
| `PUB_IP_TTL` | `sys_stats.sh` | `1800` | 公网 IP 重新查询的间隔（秒） |
| `STALE_LOCK_SEC` | `sys_stats.sh` | `60` | 锁存在超过这个秒数、且持有它的进程已不在时，会被清除 |
| `TMPDIR` | 环境变量 | 未设置时为 `/tmp` | 缓存目录 `tmux_sys_stats.<uid>.d` 的上级目录 |
| `status-interval` | `tmux.conf` | `5` | 状态栏和窗格边框重绘的间隔（秒） |
| `history-limit` | `tmux.conf` | `50000` | 每个窗格的回滚行数 |
| `escape-time` | `tmux.conf` | `50` | 按 Esc 后 tmux 等待后续按键的毫秒数；设得较小，Vim 里按 Esc 立即生效 |
| `base-index`、`pane-base-index` | `tmux.conf` | `1` | 窗口和窗格从 1 开始编号；`renumber-windows` 会补上空号 |
| `default-terminal` | `tmux.conf` | `tmux-256color` | 外层终端是 `xterm-256color` 时启用真彩色 |
| `update-environment` | `tmux.conf` | `DISPLAY` `WAYLAND_DISPLAY` `XDG_RUNTIME_DIR` `WSL_DISTRO_NAME` `WSL_INTEROP` `SSH_AUTH_SOCK` `SSH_CONNECTION` | 每次附加时从客户端复制到会话里，重新附加后新开的窗口和窗格会用上你当前的 SSH 代理和显示 |

| 文件 | 安装为 | 说明 |
|---|---|---|
| `tmux.conf` | `~/.tmux.conf` | 最后一行加载 TPM |
| `sys_stats.sh` | `~/.tmux/sys_stats.sh` | 由 `pane-border-format` 按路径调用 |
| `trim_copy.sh` | `~/.tmux/trim_copy.sh` | 由复制相关的按键绑定按路径调用 |
| `tmux_auto_attach.sh` | 追加到 `~/.zshrc` 或 `~/.bashrc` | 不作为文件安装 |
| `ghostty.conf` | `~/.config/ghostty/config` | macOS：主题 `matrix`，字体 `JetBrainsMono NFM Bold`，中文用 `PingFang SC Semibold`，字号 16，方块光标，行高增加 10% |
| `starship.toml` | `~/.config/starship.toml` | 基于 Starship 的 Tokyo Night 预设；需要在 `~/.zshrc` 里加上 `eval "$(starship init zsh)"` |

发布这一版时，tmux 文件在维护者所有机器上都一致；`ghostty.conf` 和 `starship.toml` 是维护者主力 Mac 上的设置。

要改某个值，就改安装后的那份，再按 `Ctrl-b r` 重新加载。记下你的改动：升级会用发布的文件把它们覆盖掉。

<sub>[↑ 回到顶部](#目录)</sub>

---

## 7. 测试

这个仓库没有自动化测试，也没有 CI，推送时不会运行任何检查。每次发版前，维护者会做下面这些检查：

| 检查 | 做法 |
|---|---|
| 语法 | `sh -n sys_stats.sh`、`bash -n trim_copy.sh`，对 `tmux_auto_attach.sh` 做 `bash -n` 和 `zsh -n` |
| 静态检查 | 对三个脚本文件运行 `shellcheck -S warning`。它把 `sys_stats.sh` 里的 `test -O` 标为不属于 POSIX（SC3067）；Ubuntu 和 macOS 的 `/bin/sh`（分别是 `dash` 和 `bash`）都支持它 |
| 配置能加载 | 在单独的 tmux 服务器（`tmux -L`）里加载 `tmux.conf`，退出状态为 0 |
| 脚本行为 | 用临时的 `TMPDIR` 运行 `sys_stats.sh`：先显示 `(loading)`，再显示完整采样；缓存目录是软链接时显示 `!CACHE-DIR`。没有剪贴板工具时 `trim_copy.sh` 以状态 1 退出 |
| 与在用的一致 | 与维护者 macOS 和 Ubuntu 机器上的副本比对文件哈希 |
| 没有隐私内容 | 扫描每个发布的文件，查找地址、主机名、用户路径、电子邮件地址和密钥 |

检查你自己的安装：

```bash
sh -n ~/.tmux/sys_stats.sh && bash -n ~/.tmux/trim_copy.sh && echo "syntax ok"
tmux -L cfgcheck -f /dev/null new-session -d \; source-file ~/.tmux.conf; echo "exit $?"
tmux -L cfgcheck kill-server
```

`exit 0` 表示配置加载成功。`exit 127` 并提示 `'~/.tmux/plugins/tpm/tpm' returned 127`，表示没装 TPM。

<sub>[↑ 回到顶部](#目录)</sub>

---

## 8. 安全

这套配置涉及你的终端、你启动的 tmux 服务器、`$TMPDIR` 下的一个缓存目录，以及两个公开的网络服务。

- **缓存目录。** 以 700 权限创建，每次运行都检查：属于你、是真正的目录、不是软链接。里面的文件在 `umask 077` 下经 `mktemp` 和 `mv` 写入。共用机器上的其他用户读不到你的公网 IP，也没法把写入转到别处。
- **网络。** 唯一的网络流量是查询公网 IP：在后台向 `ifconfig.me` 发一次 HTTPS 请求，必要时再向 `ipv4.icanhazip.com` 发，最多每 30 分钟一次。这两个服务能看到这次请求。只有返回的是 IPv4 地址才会保留。关闭方法见[常见问题](#10-常见问题)。
- **转义序列。** `allow-passthrough on` 和 `set-clipboard on` 让可见窗格里的程序能向你的终端发送转义序列、设置你的剪贴板。AI 命令行工具和编辑器正是靠它才能在 tmux 里复制，但它对窗格里显示的任何内容都有效，比如不可信的文件或远程输出。介意的话就设置 `allow-passthrough off`；`set-clipboard external` 会忽略程序的请求，但仍让 tmux 自己的复制传到终端。
- **没有凭证。** 没有任何文件读取、保存或输出密钥。`SSH_AUTH_SOCK` 放在 `update-environment` 里，只是为了让重新附加后新开的窗格用上你当前的 SSH 代理。

私下报告漏洞的方式见 [`SECURITY.md`](SECURITY.md)（英文）。

<sub>[↑ 回到顶部](#目录)</sub>

---

## 9. 兼容性

| 平台 | 支持情况 |
|---|---|
| macOS | Homebrew 的 tmux 3.6a；维护者日常使用的环境 |
| Ubuntu 22.04 | 发行版自带的 tmux 3.2a；维护者的服务器 |
| 其他 Linux | 有 `ip`、`/proc`、`ps` 和 `curl` 的系统上应该能用；没有测试过 |
| tmux | 3.2 或更高：`display-popup` 和 `terminal-features` 是 3.2 加入的。3.3 加入的 `allow-passthrough` 在 3.2 上会被悄悄跳过 |
| shell | 自动附加代码段：`zsh` 和 `bash`。`sys_stats.sh` 以 `/bin/sh` 运行，在 macOS 上是 `bash`，在 Ubuntu 上是 `dash`。`trim_copy.sh`：`bash` |
| 终端 | 任何支持 256 色的终端；图标需要 Nerd Font。日常使用 Ghostty。VS Code 和 JetBrains 的终端会跳过自动附加代码段 |
| CI | 无 |

**已知问题（macOS）。** `trim_copy.sh` 会删掉选区中间的空行，并把空行两边的文字拼在一起，因为 macOS 自带的 `awk` 把 `RS="\0"` 当成段落模式。没有空行的选区，以及 Linux 上的所有复制，都不受影响。修复正在准备；发布之前，这类文字请在 tmux 里用 `Ctrl-b ]` 粘贴，粘贴缓冲区里保留的是原始选区。

<sub>[↑ 回到顶部](#目录)</sub>

---

## 10. 常见问题

<details>
<summary><b>为什么这些信息显示在每个窗格的顶部，而不在状态栏里？</b></summary>

`tmux.conf` 设置了 `pane-border-status top`，并把 `#(~/.tmux/sys_stats.sh)` 放进 `pane-border-format`，所以每个窗格都带着这行信息和它自己的完整路径。状态栏保留会话名、窗口列表、简短路径和主机名。想换位置的话，把 `#(~/.tmux/sys_stats.sh)` 放到 `status-left` 或 `status-right` 里。
</details>

<details>
<summary><b>从 tmux 窗格 SSH 登录到装了同一套配置的服务器，会怎样？</b></summary>

SSH 不会把 `$TMUX` 传过去，所以服务器上的 shell 会执行自动附加代码段，服务器自己的 tmux 会在你的窗格里打开：它的窗格边框显示服务器的 IP，状态栏显示服务器的主机名。`Ctrl-b Ctrl-b` 把前缀键发给里层的 tmux（tmux 默认的 `send-prefix` 绑定）。从里层 tmux 分离会结束这次 SSH 登录，会话留在服务器上，等你下次登录。
</details>

<details>
<summary><b>怎样关掉公网 IP 查询？</b></summary>

在 `~/.tmux/sys_stats.sh` 里删掉 Step 4 中 `Public IP refresh (30-min TTL)` 下面那一段，然后删除 `${TMPDIR:-/tmp}/tmux_sys_stats.<uid>.d/tmux_sys_stats.<uid>.pubip`，否则屏幕上会一直留着上次的值。内网 IP 照常显示。每次升级后要重做一遍。
</details>

<details>
<summary><b>怎样得到一个不带 tmux 的终端？</b></summary>

VS Code 和 JetBrains 的终端本来就会跳过这段代码。其他地方，从 `~/.zshrc` 或 `~/.bashrc` 删掉这段，或者把它注释掉。
</details>

<details>
<summary><b>为什么有的窗口显示 <code>claude</code>，而不是程序名？</b></summary>

窗格的进程名看起来像版本号（例如 `2.1.30`）时，窗口会被命名为 `claude`，因为 Claude Code 会把自己的版本号当作进程名。其他进程名像版本号的程序也会被命名为 `claude`。
</details>

<details>
<summary><b>在没有桌面的服务器上能复制吗？</b></summary>

那里找不到剪贴板工具，`trim_copy.sh` 会报错退出，但 tmux 仍把文字留在粘贴缓冲区里（按 `Ctrl-b ]` 粘贴）。因为开着 `set-clipboard`，tmux 还会通过 OSC 52 请终端复制这段文字；能不能进到你的剪贴板，取决于终端的 OSC 52 设置，而且这份复制没有去空白。
</details>

<sub>[↑ 回到顶部](#目录)</sub>

---

## 11. 研究与参考

| 作品 | 作者 / 来源 | 用在哪里 |
|---|---|---|
| [tmux 手册](https://man.openbsd.org/tmux) | tmux 项目 | 格式修饰符，如 `#{s/…/…/:…}`、`#{=/N/…:…}`、`#{m/r:…}`；`set-clipboard`、`allow-passthrough` |
| [tmux 变更记录](https://github.com/tmux/tmux/blob/master/CHANGES) | tmux 项目 | 查 `display-popup`、`terminal-features`、`allow-passthrough` 是哪个版本加入的 |
| [TPM](https://github.com/tmux-plugins/tpm) | tmux-plugins | `tmux.conf` 末尾加载的插件管理器 |
| [Tokyo Night 预设](https://starship.rs/presets/tokyo-night) | Starship | `starship.toml` 的基础 |
| [Ghostty 配置说明](https://ghostty.org/docs/config) | Ghostty | `ghostty.conf` 里的选项 |
| [Nerd Fonts](https://www.nerdfonts.com/) | Ryan L McIntyre 及贡献者 | 窗格边框、状态栏和提示符里的图标 |
| [《UNIX 分时系统：前言》](https://doi.org/10.1002/j.1538-7305.1978.tb02135.x)（1978） | McIlroy、Pinson、Tague | 原则：一个文件一项职责 |
| [《计算机系统中的信息保护》](https://web.mit.edu/Saltzer/www/publications/protection/)（1975） | Saltzer、Schroeder | 原则：缓存目录默认拒绝 |
| [RFC 793](https://www.rfc-editor.org/rfc/rfc793)（1981） | Postel | 原则：两类工具、两个 tmux 版本都接受 |
| [PEP 20](https://peps.python.org/pep-0020/)（2004） | Peters | 原则：看得见的错误标记 |
| [ifconfig.me](https://ifconfig.me)、[icanhazip.com](https://icanhazip.com) | 各自的运营者 | 查询公网 IP |

延伸阅读：[Oh my tmux!](https://github.com/gpakosz/.tmux)，一套更大、自成一体的 tmux 配置。

感谢 tmux、TPM、Starship、Ghostty 和 Nerd Fonts 项目。

<sub>[↑ 回到顶部](#目录)</sub>

---

## 12. 贡献

这个仓库发布的是维护者机器上运行的配置。改动先在那里做，再发布到这里，所以合并请求不会被直接合并。

1. 开一个[问题](https://github.com/tkxlab-ai/TK-Personal-developing-environment/issues/new/choose)，写清你看到的现象、操作系统、`tmux -V` 的输出和你用的终端。
2. 如果你有修复，把它作为 diff（`git diff` 的输出）附在问题里。
3. 采纳的改动会在上游应用，作为新版本发布，并在[更新日志](CHANGELOG_CN.md)里致谢。

详见 [`CONTRIBUTING_CN.md`](CONTRIBUTING_CN.md)。社区约定见 [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md)（英文）。漏洞请按 [`SECURITY.md`](SECURITY.md)（英文）私下报告，不要开公开问题。

<sub>[↑ 回到顶部](#目录)</sub>

---

## 13. 许可

[MIT](LICENSE) © 2026 TKXLAB.AI

---

<div align="center">

**[TK Personal Developing Environment](https://github.com/tkxlab-ai/TK-Personal-developing-environment)** · 在你写代码的每台机器上用同一套 tmux 配置

</div>
