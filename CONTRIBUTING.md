# Contributing

Thank you for helping improve this setup. [中文](CONTRIBUTING_CN.md)

## How changes flow

This repository publishes the terminal setup that runs on the maintainer's machines. Changes are made and tested there first, then published here as a new release, so pull requests cannot be merged directly. Please use issues instead:

1. Search the [issues](https://github.com/tkxlab-ai/TK-Personal-developing-environment/issues) to see whether it has been reported already.
2. Open a [bug report](https://github.com/tkxlab-ai/TK-Personal-developing-environment/issues/new?template=bug.yml) or a [feature request](https://github.com/tkxlab-ai/TK-Personal-developing-environment/issues/new?template=feature.yml).
3. If you have a fix, paste it into the issue as a unified diff (`git diff` output).
4. Accepted changes are applied upstream, released as a new version and credited in the [changelog](CHANGELOG.md).

Security problems go through [SECURITY.md](SECURITY.md), never a public issue.

## What makes a change easy to accept

- One job per file: tmux settings in `tmux.conf`, the readout in `sys_stats.sh`, copying in `trim_copy.sh`.
- It works on tmux 3.2 (Ubuntu 22.04) as well as 3.6 (macOS). Set options that are newer than 3.2 with `set -q`.
- `sys_stats.sh` stays POSIX `sh` (it runs under `dash` on Ubuntu) and never waits on the network in the foreground.
- Nothing personal: no host names, addresses, user names, home paths or keys.

## Checks to run before sending a diff

```bash
sh -n sys_stats.sh && bash -n trim_copy.sh && bash -n tmux_auto_attach.sh && zsh -n tmux_auto_attach.sh
shellcheck -S warning sys_stats.sh trim_copy.sh tmux_auto_attach.sh
tmux -L cfgcheck -f /dev/null new-session -d \; source-file "$PWD/tmux.conf"; echo "exit $?"
tmux -L cfgcheck kill-server
```

- `shellcheck` reports SC3067 for `test -O` in `sys_stats.sh`. It is known: `dash` and `bash` both support `-O`.
- The config check needs TPM at `~/.tmux/plugins/tpm`; without it the check exits with 127.

## Versions

Every published change gets a new release. A major version changes install paths or the file layout, a minor version changes behaviour or adds files, a patch fixes mistakes.
