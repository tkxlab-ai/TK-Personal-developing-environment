# 贡献指南

感谢你帮忙改进这套配置。[English](CONTRIBUTING.md)

## 改动怎样进来

这个仓库发布的是维护者机器上运行的终端配置。改动先在那里做好、测过，再作为新版本发布到这里，所以合并请求没法直接合并。请改用问题（issue）：

1. 先在[问题列表](https://github.com/tkxlab-ai/TK-Personal-developing-environment/issues)里搜一下，看是否已经有人报告。
2. 提交[缺陷报告](https://github.com/tkxlab-ai/TK-Personal-developing-environment/issues/new?template=bug.yml)或[功能建议](https://github.com/tkxlab-ai/TK-Personal-developing-environment/issues/new?template=feature.yml)。
3. 如果你有修复，把它以统一 diff 格式（`git diff` 的输出）贴进问题里。
4. 采纳的改动会在上游应用，作为新版本发布，并在[更新日志](CHANGELOG_CN.md)里致谢。

安全问题请按 [SECURITY.md](SECURITY.md)（英文）私下报告，不要开公开问题。

## 什么样的改动容易被采纳

- 一个文件一项职责：tmux 设置放在 `tmux.conf`，那一行信息放在 `sys_stats.sh`，复制放在 `trim_copy.sh`。
- 在 tmux 3.2（Ubuntu 22.04）和 3.6（macOS）上都能用。比 3.2 新的选项用 `set -q` 设置。
- `sys_stats.sh` 保持 POSIX `sh` 写法（它在 Ubuntu 上由 `dash` 运行），从不在前台等网络。
- 不含个人信息：没有主机名、地址、用户名、家目录路径或密钥。

## 提交 diff 前要跑的检查

```bash
sh -n sys_stats.sh && bash -n trim_copy.sh && bash -n tmux_auto_attach.sh && zsh -n tmux_auto_attach.sh
shellcheck -S warning sys_stats.sh trim_copy.sh tmux_auto_attach.sh
tmux -L cfgcheck -f /dev/null new-session -d \; source-file "$PWD/tmux.conf"; echo "exit $?"
tmux -L cfgcheck kill-server
```

- `shellcheck` 会对 `sys_stats.sh` 里的 `test -O` 报 SC3067。这是已知的：`dash` 和 `bash` 都支持 `-O`。
- 配置检查需要 `~/.tmux/plugins/tpm` 下装有 TPM，否则退出状态是 127。

## 版本号

每次发布的改动都有新版本号。主版本号变化表示安装路径或文件布局变了，次版本号变化表示行为变了或新增了文件，修订号变化表示修正了错误。
