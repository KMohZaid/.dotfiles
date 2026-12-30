# Dotfiles

Cross-platform dotfiles for **Arch Linux** (desktop), **Debian/Ubuntu** (x86_64 & ARM64 servers/VPS), and **Termux** (Android).

Active branch: `new_journey_arch`

---

## Install Types

### 1. Standard Install (Recommended — Desktop, VPS & Termux)

Best default for any new machine (Arch, Ubuntu/Debian VPS, or Termux). Links all portable shell/CLI/LSP configs and installs the full standard toolchain — including `trashy` (safer `rm` alias), `fastfetch`, `btop`, and `pokemon-colorscripts`.

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash
```

**What gets linked:**
- `~/.config/zsh`, `~/.zshenv`, `~/.zshrc` (Oh My Zsh + custom plugins + git abbreviations)
- `~/.config/starship.toml` (minimal Starship prompt)
- `~/.config/fastfetch` (custom Fastfetch layout & artwork)
- `~/.config/btop` (btop theme & keybinds)
- `~/.config/ruff` (preferred Python Ruff linter/formatter/LSP config)

**What gets installed:**
- **Shell & plugins**: `zsh`, Oh My Zsh, `zsh-syntax-highlighting`, `zsh-autosuggestions`, `fzf-tab`, `zsh-abbr`, `zsh-history-substring-search`
- **CLI tools**: `git`, `curl`, `starship`, `eza`, `fzf`, `jq`, `fastfetch`, `btop`, `trashy` (aliased to `rm`), `pokemon-colorscripts`

---

### 2. Quick / Minimal Install (`--quick`)

Fast setup for lightweight or temporary servers where you don't want to compile Rust crates (`trashy`) or clone `pokemon-colorscripts`.

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --quick
```

**What gets linked:**
- Same standard portable configs (`zsh`, `starship.toml`, `fastfetch`, `btop`, `ruff`).

**What gets installed:**
- Same core shell, Oh My Zsh, all 5 zsh plugins, `starship`, `eza`, `fzf`, `jq`, `fastfetch`, and `btop`.
- **Skips**: `pokemon-colorscripts` and `cargo install trashy`.

---

### 3. Full Desktop Install (`--all` — Arch Linux / Hyprland)

For a full Arch Linux desktop machine. Links **every** config under `Configs/.config/` (Hyprland, Waybar, Ghostty, Kitty, Neovim, Tmux, Zed, Walker, Caelestia, Fish, Git, plus all standard configs) and runs the standard zsh bootstrap.

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --all
```

> Tip: combine `--all --quick` if you want all desktop symlinks while skipping optional extras.

---

### 4. Non-Interactive / Automated Install (`--yes`)

Pass `--yes` (or `-y`) with any install type to accept defaults (such as setting `zsh` as your default shell) without interactive prompts:

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --yes
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --quick --yes
```

---

### 5. From an Existing Clone

```bash
git clone --branch new_journey_arch --recurse-submodules https://github.com/KMohZaid/.dotfiles.git ~/.dotfiles

# Standard install
~/.dotfiles/Configs/.config/zsh/install.sh

# Quick install
~/.dotfiles/Configs/.config/zsh/install.sh --quick

# Desktop-only: link all Configs/.config/*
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

# Also install any newly added dependencies
dotfiles-update --bootstrap
dotfiles-update --bootstrap --quick

# Arch desktop: also refresh all desktop symlinks
dotfiles-update --all
```

If a machine has uncommitted local changes, `update.sh` warns and skips `git pull` instead of overwriting anything.

## Machine-Specific Overrides

Keep host-specific `PATH` additions, tokens, or local aliases out of git by putting them in `~/.zshrc.local` (automatically sourced at the end of `.zshrc` if present).

## Zsh Management Commands

Once in `zsh`, these helper commands are available:

| Command | Description |
|---------|-------------|
| `dotfiles-update` | Sync dotfiles repo (`ff-only`), refresh symlinks, update OMZ/plugins, and verify |
| `zsh-setup` | Install/repair any missing standard tools & plugins (`zsh-setup --quick` skips extras) |
| `zsh-setup-verify` | Quick check of installed vs missing components |
| `zsh-setup-doctor` | Detailed diagnostic check |
| `zsh-setup-update` | Update Oh My Zsh and all custom plugins |
| `zsh-setup-clean` | Remove Oh My Zsh & plugins for a clean reinstall |

See [Configs/.config/zsh/README.md](Configs/.config/zsh/README.md) for detailed zsh documentation.
