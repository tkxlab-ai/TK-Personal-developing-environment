# shellcheck shell=bash
# tmux auto-attach: every new interactive terminal joins the "workspace" tmux session.
# Add the block below near the end of ~/.zshrc (macOS) or ~/.bashrc (Linux), e.g.
#   cat tmux_auto_attach.sh >> ~/.zshrc
# Skipped inside tmux, in non-interactive shells, in VS Code and JetBrains terminals,
# and when tmux is not installed. After a normal detach or exit the terminal closes.
# The block is the one in use on the maintainer's macOS and Linux machines.

# 每次打开终端，附加到既有 workspace session（-A 原子完成查找/附加/创建）
if [[ -z "$TMUX" && -n "$PS1" ]]; then
    if [[ "$TERM_PROGRAM" != "vscode" && "$TERMINAL_EMULATOR" != "JetBrains-JediTerm" ]]; then
        # tmux 缺失或起不来时留在当前 shell（不用 exec：exec 失败会直接关掉登录会话）；正常 detach/退出后关闭终端
        command -v tmux >/dev/null 2>&1 && tmux new-session -A -s workspace && exit
    fi
fi
