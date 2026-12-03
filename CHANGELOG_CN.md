# 更新日志

这里记录本项目的重要变化，最新版本在最上面。版本号遵循[语义化版本](https://semver.org/lang/zh-CN/)：主版本号变化表示安装路径或文件布局变了，次版本号变化表示行为变了或新增了文件，修订号变化表示修正了错误。

## v2.4.0 — 2026-12-03

### 新增

- `README_CN.md`：中文版 README，章节与英文版一致。
- `tmux_auto_attach.sh`：自动附加代码段，与维护者 macOS 和 Linux 机器上运行的完全相同，开头附有简短的安装说明。
- `INSTALL.md`、`LICENSE`（MIT）、`SECURITY.md`、`CONTRIBUTING.md`、`CONTRIBUTING_CN.md`、`CODE_OF_CONDUCT.md`、`CHANGELOG.md`、`CHANGELOG_CN.md`、问题表单和合并请求模板。

### 变更

- 重写 `README.md`：补充工作原理、按键、配置项、测试、安全说明、兼容性和常见问题。

### 修正

- README 原来说 IP、CPU、内存和负载显示在状态栏里。实际上它们画在每个窗格的上边框里（`pane-border-status top`）；状态栏显示会话、窗口、路径最后两级和主机名。

### 删除

- `zshrc_tkx_block.txt`。它是装机模板，和维护者机器上实际的 shell 配置不一致。其中 tmux 的那部分现在是 `tmux_auto_attach.sh`。

### 已知问题

- 在 macOS 上，`trim_copy.sh` 会删掉选区中间的空行，并把空行两边的文字拼在一起：macOS 自带的 `awk` 把 `RS="\0"` 当成段落模式。Linux 不受影响。修复会在之后的版本里发布。

`tmux.conf`、`sys_stats.sh`、`trim_copy.sh`、`ghostty.conf` 和 `starship.toml` 没有变化。

## v2.3.0 — 2026-12-02

首次发布。

- `tmux.conf`：macOS 上的 tmux 3.6a 和 Linux 上的 3.2a 共用一个文件；`allow-passthrough` 用 `-gq` 设置；窗口名和状态栏路径更短。
- `sys_stats.sh`：BSD 和 GNU 的 `stat` 都能用；缓存、锁和公网 IP 缓存放在每个用户私有的目录里；出错时不直接写缓存路径。
- `zshrc_tkx_block.txt`：第 8 节用 `tmux new-session -A` 附加，没装 tmux 时留在 shell 里。
- `ghostty.conf`、`starship.toml`：当时在用的版本。
- `README.md`：说明每个文件的作用和安装位置。

更早的提交（2026 年 5 月）没有发布版本。
