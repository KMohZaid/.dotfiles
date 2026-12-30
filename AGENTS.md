# Dotfiles Agent Guide

Public dotfiles repository for Arch Linux desktops, Debian/Ubuntu servers, and Termux (Android). Active branch: `new_journey_arch`.

## Layout & Pointers

- `Configs/.config/` — tracked configs symlinked into `~/.config/`.
- `install.sh` — portable `curl | bash` bootstrapper (clones repo, links standard configs: `zsh`, `starship.toml`, `fastfetch`, `btop`, `ruff`, and installs dependencies).
- `update.sh` — manual sync/update script (`ff-only` pull, symlink refresh, OMZ/plugin updates, verification); callable in zsh via `dotfiles-update`.
- `Configs/.config/zsh/README.md` — read when editing zsh bootstrap, plugins, or `zsh-setup*` commands.
- `setup-config-symlinks.sh` — links every config under `Configs/.config/`; run on Arch desktop hosts only, not headless servers or Termux.

## Cross-Platform Rules

- Keep standard portable configs (`Configs/.config/zsh/`, `Configs/.config/starship.toml`, `Configs/.config/fastfetch/`, `Configs/.config/btop/`, `Configs/.config/ruff/`) and `install.sh` portable across Arch, Debian/Ubuntu (`amd64` and `arm64`), and Termux.
- Use `$HOME` / `$XDG_CONFIG_HOME` / `$XDG_DATA_HOME` instead of hardcoded `/home/<user>` paths.
- Guard optional tools (`eza`, `nvim`, `starship`, `trashy`, `pokemon-colorscripts`) with `command -v` before aliasing or invoking them.
- Guard `SSH_AUTH_SOCK` so existing forwarded agents are preserved.
- Detect CPU architecture via `uname -m` for binary downloads; prefer system package managers before falling back to `cargo` or release tarballs.
- Put machine-specific or private shell config in untracked `~/.zshrc.local` (sourced at the end of `.zshrc`).

## Privacy & Git Hygiene

- This repository is **public**. Before staging or pushing, scan diffs for emails, usernames, hardcoded home paths, tokens, API keys, private/Tailscale IPs, hostnames, and personal notes.
- Stage only the files belonging to the task (`git add <paths>`). This working tree frequently contains unrelated local desktop WIP (Hyprland, systemd units, `environment.d/`) that must remain unstaged unless requested.

## Collaboration & Learning

- **Ask when unsure**: if you notice a potential improvement, ambiguity, tradeoff, or cross-machine side effect not explicitly requested, ask the user briefly before changing it.
- **Learn from corrections**: whenever the user states a preference, corrects a mistake, or requests a recurring convention in this repo, record it concisely under **Learned Preferences** below (without personal data or secrets) and prune any entry that becomes stale.

## Learned Preferences

- **Standard portable configs** (linked on Arch, Debian/Ubuntu VPS, and Termux): `zsh`, `starship.toml`, `fastfetch`, `btop`, and `ruff` (preferred Python LSP/linter/formatter config).
- **Standard CLI tools** (including on VPSes): `zsh`, `starship`, `eza`, `fzf`, `jq`, `fastfetch`, `btop`, `trashy` (as safer `rm` alias to prevent accidental deletes), and `pokemon-colorscripts`. Use `--quick` only when skipping extras (`trashy` cargo build and `pokemon-colorscripts`).
- **Zsh stack**: Oh My Zsh + Starship + `fzf` + `fzf-tab` + `zsh-syntax-highlighting` + `zsh-autosuggestions` + `zsh-history-substring-search` + `zsh-abbr` (import OMZ git aliases as abbreviations and clear non-git OMZ aliases).
- **Prompt**: keep `Configs/.config/starship.toml` minimal; omit noisy cloud/account segments (such as `gcloud`).
- **Bootstrap**: new machines should set up in one command via `curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash`.
- **README**: document each install type (`Standard`, `--quick`, `--all`, `--yes`, local clone) in its own section with what gets linked and installed.
- **Updates**: keep dotfiles updates manual via `update.sh` / `dotfiles-update` (or agent-assisted); avoid background systemd timers/cron that could conflict with laptop/custom local configs.
