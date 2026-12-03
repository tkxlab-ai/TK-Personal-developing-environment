# Security Policy

## Supported Versions

| Version | Status |
|---|---|
| Latest release | Supported: security fixes ship in the next release |
| Older releases | Not patched: upgrade to the latest release |

## Reporting a Vulnerability

Please **do not** open a public issue for a security problem. Report it privately through GitHub's [private vulnerability reporting](https://github.com/tkxlab-ai/TK-Personal-developing-environment/security/advisories/new).

| Action | Within |
|---|---|
| Acknowledge receipt | 72 hours |
| Initial assessment | 7 days |
| Fix or mitigation in a release | 30 days, depending on severity |

Please include:

- the affected release (for example `v2.4.0`) and file;
- your OS, `tmux -V` and terminal;
- steps to reproduce, or a proof of concept;
- a suggested fix, if you have one;
- whether you would like to be credited in the changelog.

Remove IP addresses, host names and secrets from logs before you send them.

## Scope

In scope:

- `tmux.conf`, `sys_stats.sh`, `trim_copy.sh` and `tmux_auto_attach.sh`. Examples: another local user reading or redirecting the cache files, format or command injection through window names or paths, or escape-sequence abuse that this configuration makes possible beyond what tmux documents;
- `ghostty.conf` and `starship.toml` as published here.

Out of scope:

- vulnerabilities in tmux, TPM, Ghostty, Starship, your shell or your terminal: please report those to their maintainers;
- the public IP services `ifconfig.me` and `icanhazip.com`;
- the documented effects of `allow-passthrough on` and `set-clipboard on`, described in the [README](README.md#8-security).

## Coordinated Disclosure

We follow a 90-day disclosure window by default. If no fix has been released after 90 days, the reporter is free to publish the details. We may ask for more time for complex issues; you are not obliged to grant it.

## Credits

Reporters who follow this policy are credited in the changelog of the release that fixes the problem, with their permission.
