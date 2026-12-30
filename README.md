# Dotfiles

Cross-platform dotfiles for **Arch Linux** (desktop/laptop), **Debian/Ubuntu** (x86_64 & ARM64 servers/VPS), and **Termux** (Android).

Active branch: `new_journey_arch`

---

## Setup User `waifu` in New System

Run this first on a fresh Linux VPS or laptop (e.g. Oracle Cloud's passwordless `ubuntu` user or `root`). Automatically skipped on Android/Termux.

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/setup_user.sh | bash
```

**What this does:**
1. Creates user `waifu` via `sudo` (if not already present) with home `/home/waifu`
2. Prompts you to set `waifu`'s password (password-protected `sudo`, no `NOPASSWD:ALL`)
3. Adds `waifu` to `sudo` (Debian/Ubuntu) or `wheel` (Arch), plus `users` and `docker` (if present)
4. Copies your existing SSH `authorized_keys` to `/home/waifu/.ssh/authorized_keys` so `ssh waifu@<host>` works immediately
5. Sets `waifu` as default user where applicable (e.g. WSL) and logs you straight into a `waifu` shell

> Note: If you run `install.sh` directly as `ubuntu` or `root` on Linux, it automatically invokes `setup_user.sh` and re-runs itself as `waifu` (pass `--no-user-setup` to stay on the current user, or `--user <name>` to pick another name).

---

## Install Types

### 1. Standard Install (Recommended — Desktop, VPS & Termux)

Full cross-platform setup. On Linux, ensures you're running as `waifu`, installs system/dev runtimes (Docker, Tailscale, GitHub CLI `gh`, Node.js/npm, Bun), links all portable configs, and installs the full zsh toolchain (`trashy`, `fastfetch`, `btop`, `pokemon-colorscripts`). On Android/Termux, installs `gh` and Node.js and skips user creation, Docker, Tailscale, and Bun cleanly.

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash
```

**Configs linked:**
- `~/.config/zsh`, `~/.zshenv`, `~/.zshrc` (Oh My Zsh + custom plugins + git abbreviations)
- `~/.config/starship.toml` (minimal Starship prompt)
- `~/.config/fastfetch` (custom Fastfetch layout & artwork)
- `~/.config/btop` (btop theme & keybinds)
- `~/.config/ruff` (preferred Python Ruff linter/formatter/LSP config)

**Packages & tools installed:**
- **System & runtimes** (Linux; Termux installs `gh` and Node.js):
  - **Docker & Docker Compose** (Arch: `pacman`, Debian/Ubuntu: `get.docker.com`), enables `docker` service, adds `waifu` to `docker` group
  - **Tailscale** (Arch: `pacman`, Debian/Ubuntu: `tailscale.com/install.sh`), enables `tailscaled`
  - **GitHub CLI (`gh`)** (Arch: `pacman -S github-cli`, Debian/Ubuntu: official `cli.github.com` apt repo, Termux: `pkg install gh`)
  - **Node.js & npm** (Arch: `pacman`, Debian/Ubuntu: NodeSource 24.x with `apt` fallback, Termux: `pkg`)
  - **Bun** (Arch: `pacman` / AUR fallback, Debian/Ubuntu: `bun.sh/install` into `~/.bun/bin`, auto-added to `PATH`)
- **Shell & plugins**: `zsh`, Oh My Zsh, `zsh-syntax-highlighting`, `zsh-autosuggestions`, `fzf-tab`, `zsh-abbr`, `zsh-history-substring-search`
- **CLI tools**: `git`, `curl`, `starship`, `eza`, `fzf`, `jq`, `fastfetch`, `btop`, `trashy` (aliased to `rm`), `pokemon-colorscripts`

---

### 2. Quick Install (`--quick`)

Same standard configs and system tools, but skips compiling `trashy` via Cargo and cloning `pokemon-colorscripts` for faster setup.

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --quick
```

---

### 3. Shell-Only Install (`--shell-only`)

Links standard portable configs (`zsh`, `starship.toml`, `fastfetch`, `btop`, `ruff`) and installs shell/CLI tools **without** installing Docker, Tailscale, `gh`, Node.js, or Bun.

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --shell-only
```

> Combine with `--quick` (`--shell-only --quick`) for the fastest minimal shell install.

---

### 4. Full Desktop Install (`--all` — Arch Linux / Hyprland)

For a full Arch Linux desktop/laptop. Links **every** config under `Configs/.config/` via `setup-config-symlinks.sh` (Hyprland, Waybar, Ghostty, Kitty, Neovim, Tmux, Zed, Walker, Caelestia, Fish, Git, plus all standard configs) alongside the standard setup.

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --all
```

---

### 5. Non-Interactive / Custom User Flags

Combine with any install type above:

```bash
# Auto-accept prompts like chsh to zsh
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --yes

# Keep current user instead of creating/switching to waifu
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --no-user-setup
```

---

### 6. From an Existing Clone

```bash
git clone --branch new_journey_arch --recurse-submodules https://github.com/KMohZaid/.dotfiles.git ~/.dotfiles

# System & dev tools (Docker, Tailscale, gh, Node.js/npm, Bun)
~/.dotfiles/scripts/install-system-tools.sh

# Standard shell & portable configs
~/.dotfiles/Configs/.config/zsh/install.sh

# Quick shell & portable configs
~/.dotfiles/Configs/.config/zsh/install.sh --quick

# Arch desktop: link all Configs/.config/*
~/.dotfiles/setup-config-symlinks.sh
```

---

## Updating Existing Machines

Updates are **manual** (no background systemd timer or cron) so host-specific or work-in-progress configs on your laptop never get clobbered.

```bash
# Sync repo (ff-only), refresh standard symlinks, update OMZ & plugins, verify
~/.dotfiles/update.sh
# (or from inside zsh:)
dotfiles-update

# Also install any newly added zsh dependencies
dotfiles-update --bootstrap
dotfiles-update --bootstrap --quick

# Arch desktop: also refresh all desktop symlinks
dotfiles-update --all
```

If a machine has uncommitted local changes, `update.sh` warns and skips `git pull` instead of overwriting anything.

## Machine-Specific Overrides

Keep host-specific `PATH` additions, tokens, or local aliases out of git by putting them in `~/.zshrc.local` (automatically sourced at the end of `.zshrc` if present).

## Zsh Management Commands

| Command | Description |
|---------|-------------|
| `dotfiles-update` | Sync dotfiles repo (`ff-only`), refresh symlinks, update OMZ/plugins, and verify |
| `zsh-setup` | Install/repair any missing standard tools & plugins (`zsh-setup --quick` skips extras) |
| `zsh-setup-verify` | Quick check of installed vs missing components |
| `zsh-setup-doctor` | Detailed diagnostic check |
| `zsh-setup-update` | Update Oh My Zsh and all custom plugins |
| `zsh-setup-clean` | Remove Oh My Zsh & plugins for a clean reinstall |

See [Configs/.config/zsh/README.md](Configs/.config/zsh/README.md) for detailed zsh documentation.
