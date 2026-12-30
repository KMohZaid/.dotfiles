# Zsh Configuration

A fully automated, cross-platform zsh configuration that works on Arch Linux, Debian/Ubuntu, and Termux (Android).

## Features

- **Automatic bootstrap**: Detects your OS and installs all dependencies automatically
- **Oh My Zsh**: Pre-configured with useful plugins
- **Starship prompt**: Modern, fast, and customizable prompt
- **Enhanced plugins**:
  - `zsh-syntax-highlighting` - Fish-like syntax highlighting
  - `zsh-autosuggestions` - Fish-like autosuggestions
  - `fzf-tab` - Replace tab completion with fzf
  - `zsh-abbr` - Fish-like abbreviations (imports OMZ git aliases)
  - `zsh-history-substring-search` - Fish-like history search
- **Standard portable configs**: links `zsh`, `starship.toml`, `fastfetch`, `btop`, and `ruff`
- **Modern tools**: `eza` (`ls` replacement), `fzf`, `jq`, `fastfetch`, `btop`, `trashy` (safer `rm` alias), `pokemon-colorscripts`
- **Git abbreviations**: All Oh My Zsh git aliases as expandable abbreviations

## Install Types

### 0. Setup User `waifu` in New System (Linux VPS / Laptop — Not Android)

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/setup_user.sh | bash
```

Creates `waifu` via `sudo` with password-protected sudo, `docker` group membership, copied SSH `authorized_keys`, and logs in as `waifu`.

### 1. Standard Install (Recommended — Desktop, VPS & Termux)

Ensures `waifu` user on Linux, installs system/dev tools (Docker + Compose, Tailscale, `gh`, Node.js/npm, Bun), links all portable configs (`zsh`, `starship.toml`, `fastfetch`, `btop`, `ruff`), and installs the full zsh toolchain including `trashy` (`rm` alias), `fastfetch`, `btop`, and `pokemon-colorscripts`:

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash
```

### 2. Quick Install (`--quick`)

Same standard configs and system tools, skipping `pokemon-colorscripts` and `cargo install trashy`:

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --quick
```

### 3. Shell-Only Install (`--shell-only`)

Links portable configs and installs shell/CLI tools only (skips Docker, Tailscale, `gh`, Node.js, Bun):

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --shell-only
```

### 3. Full Desktop Install (`--all` — Arch Linux / Hyprland)

Links every config under `Configs/.config/*` via `setup-config-symlinks.sh` and runs the standard zsh setup:

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --all
```

### 4. Non-Interactive (`--yes`)

Combine `--yes` with any mode to accept defaults without prompts:

```bash
curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash -s -- --yes
```

### 5. From an Existing Clone

```bash
~/.dotfiles/Configs/.config/zsh/install.sh          # Standard
~/.dotfiles/Configs/.config/zsh/install.sh --quick  # Quick
```

The installer will:
1. Link `zsh`, `.zshenv`, `.zshrc`, `starship.toml`, `fastfetch`, `btop`, and `ruff`
2. Detect your OS (Arch/Debian/Termux) and architecture (`amd64`/`arm64`)
3. Install dependencies (`zsh`, Oh My Zsh, `starship`, `eza`, `fzf`, `jq`, `fastfetch`, `btop`, `trashy`, `pokemon-colorscripts`)
4. Set up all custom zsh plugins
5. Optionally set `zsh` as your default shell

### Manual steps (if installer doesn't work)

1. **Link the config**:
   ```bash
   ln -sfn ~/.dotfiles/Configs/.config/zsh ~/.config/zsh
   ln -sf ~/.config/zsh/.zshenv ~/.zshenv
   ```

2. **Run bootstrap manually**:
   ```bash
   zsh -c "source ~/.config/zsh/setup.zsh && _run_bootstrap"
   ```

3. **Set zsh as default shell**:
   ```bash
   chsh -s $(which zsh)
   ```

## User Commands

Once the config is loaded, these commands are available:

| Command | Purpose |
|---------|---------|
| `dotfiles-update` | Pull latest dotfiles (`ff-only`), refresh standard symlinks, update OMZ/plugins, and verify |
| `zsh-setup` | Install/verify all dependencies (can be run anytime) |
| `zsh-setup-verify` | Quick check of what's installed vs missing |
| `zsh-setup-doctor` | Detailed health check with recommendations |
| `zsh-setup-update` | Update Oh My Zsh and all plugins |
| `zsh-setup-clean` | Remove all components (for clean reinstall) |

### Examples

```bash
# Quick status check
zsh-setup-verify

# Full diagnostic
zsh-setup-doctor

# Install missing components
zsh-setup

# Update everything
zsh-setup-update
```

## OS-Specific Notes

### Arch Linux
- Installs packages via `pacman`
- Pokemon-colorscripts: `pokemon-colorscripts-git` (requires AUR helper: `yay` or `paru`)
- Trashy: installed from AUR or cargo

### Debian/Ubuntu
- Uses `apt` for packages
- Some tools (eza, starship, trashy) installed via cargo or external repos
- Fastfetch installed from GitHub releases
- Requires `sudo` for system packages

### Termux (Android)
- Uses `pkg` package manager (no `sudo` needed)
- Most tools installed via cargo (requires rust)
- Pokemon-colorscripts: installed from source with patched paths:
  - `BIN_DIR`: `/data/data/com.termux/files/usr/bin`
  - `INSTALL_DIR`: `/data/data/com.termux/files/usr/opt`

## Auto-Bootstrap

The configuration automatically handles missing dependencies with smart state tracking:

1. **First start**: 
   - If Oh My Zsh is missing and `~/.state.zsh-setup.completed` doesn't exist
   - Bootstrap runs automatically via `.zshenv` (uses `setup.zsh`)
   - State file created on successful completion

2. **Every start**: 
   - If state file exists: No checks (fast startup)
   - If state file missing: Checks for missing tools and shows warning
   - Custom plugins auto-clone if missing

3. **On-demand**: 
   - Run `zsh-setup` anytime to install/verify everything
   - Creates/updates state file on success

This means:
- **First clone**: Run `zsh` and everything installs automatically
- **After setup**: Shell starts fast (no repeated checks)
- **Missing tools**: Delete state file or run `zsh-setup` to fix
- **Partial install**: System detects and warns (e.g., have OMZ but not starship)

## Installed Dependencies

| Tool | Purpose | Install Method |
|------|---------|----------------|
| zsh | Shell itself | System package manager |
| oh-my-zsh | Plugin framework | Git clone |
| starship | Prompt | System package / install script |
| eza | Better `ls` | System package / cargo |
| fzf | Fuzzy finder | System package |
| jq | JSON processor | System package |
| fastfetch | System info (with custom config) | System package / GitHub |
| btop | System monitor (with custom config) | System package |
| trashy | Trash CLI (safer `rm` alias) | AUR / cargo |
| pokemon-colorscripts | Pokemon ASCII art | AUR / source |

## Configuration Files

```
.config/zsh/
├── .zshenv              # Sets ZDOTDIR (linked to ~/.zshenv)
├── .zshrc               # Main config (plugins, aliases, etc.)
├── setup.zsh            # All setup/bootstrap logic + user commands
├── install.sh           # One-time setup script
├── ohmyzsh/             # Oh My Zsh installation (auto-installed)
│   └── custom/plugins/  # Custom plugins (auto-cloned)
└── README.md            # This file

~/.state.zsh-setup.completed  # State file indicating setup is complete
```

## Setup State File

The configuration uses `~/.state.zsh-setup.completed` to track whether setup has been completed:

- **Created**: When `zsh-setup` or `install.sh` completes successfully
- **Purpose**: Prevents unnecessary checks on every shell start (faster startup)
- **Contents**: Timestamp and completion status
- **Effect**: 
  - If present: No warning messages on shell start
  - If missing: Checks for missing tools and shows warnings

### Managing the State File

```bash
# Force warnings to appear again (if you want to check)
rm ~/.state.zsh-setup.completed

# Manually mark setup as complete (after verifying everything works)
zsh-setup-verify  # Will auto-create if all tools are installed

# Or just run setup again
zsh-setup  # Always recreates the state file
```

## Customization

### Adding packages to bootstrap

Edit `setup.zsh` and add packages to the appropriate OS section:

```zsh
case "$os_type" in
    arch)
        _install_arch zsh git curl fzf jq eza fastfetch your-package
        ;;
    debian)
        _install_debian zsh git curl fzf jq your-package
        ;;
    termux)
        _install_termux zsh git curl fzf jq your-package
        ;;
esac
```

### Disabling optional features

To skip pokemon-colorscripts installation, comment out this line in `setup.zsh`:

```zsh
# _install_pokemon_colorscripts "$os_type"
```

### Adding custom plugins

Add to the `_custom_plugins` array in `.zshrc`:

```zsh
typeset -A _custom_plugins=(
    # ... existing plugins ...
    your-plugin "https://github.com/user/your-plugin"
)
```

The plugin will auto-install on next shell start.

## Troubleshooting

### Seeing "Warning: Some tools are not installed"

The warning appears when `~/.state.zsh-setup.completed` doesn't exist. Just run:
```bash
zsh-setup
```

This will detect your OS, install everything that's missing, and create the state file to suppress future warnings.

### Want to see the warning again?

```bash
# Delete state file to re-enable checks
rm ~/.state.zsh-setup.completed

# Next shell start will check and warn if anything is missing
```

### Check what's wrong

```bash
# Quick check
zsh-setup-verify

# Detailed diagnostic
zsh-setup-doctor
```

### Plugins not loading

```bash
zsh-setup  # Will reinstall missing plugins
```

### Starship/eza/other tool not found

```bash
zsh-setup  # Installs all tools based on your OS
```

### Permission denied on install.sh

```bash
chmod +x ~/.config/zsh/install.sh
```

### Termux: chsh not working

Termux doesn't use `chsh`. Add to `~/.bashrc`:
```bash
if command -v zsh &>/dev/null; then
    exec zsh
fi
```

### Want to start fresh?

```bash
zsh-setup-clean  # Removes everything
zsh-setup        # Reinstalls from scratch
```

## License

Your license here.

## Machine-Specific Overrides

Put host-specific PATH entries, aliases, or environment variables in `~/.zshrc.local` (untracked). It is automatically sourced at the end of `.zshrc`.
