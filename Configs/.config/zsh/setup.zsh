#!/usr/bin/env zsh
# ============================================================================
# Zsh Setup - User-facing installation and verification commands
# ============================================================================
#
# This file provides user-callable functions for managing the zsh setup:
#   - zsh-setup          : Install/verify all dependencies
#   - zsh-setup-verify   : Check what's installed vs missing
#   - zsh-setup-doctor   : Detailed health check with recommendations
#
# Usage:
#   source ~/.config/zsh/setup.zsh  # Load functions
#   zsh-setup                       # Install everything
#   zsh-setup-verify                # Check status
#   zsh-setup-doctor                # Full diagnostic

# ============================================================================
# State File - Track completion status
# ============================================================================
_SETUP_STATE_FILE="${HOME}/.state.zsh-setup.completed"

_setup_mark_complete() {
    local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    cat > "$_SETUP_STATE_FILE" <<EOF
# Zsh setup completed at: $timestamp
# This file indicates that zsh-setup has been run successfully.
# Delete this file to trigger setup warnings again.
SETUP_COMPLETED=1
SETUP_DATE="$timestamp"
EOF
    chmod 644 "$_SETUP_STATE_FILE"
}

_setup_is_complete() {
    [[ -f "$_SETUP_STATE_FILE" ]]
}

_setup_mark_incomplete() {
    rm -f "$_SETUP_STATE_FILE"
}

# ============================================================================
# Colors for output
# ============================================================================
_setup_red() { echo "\033[0;31m$*\033[0m" }
_setup_green() { echo "\033[0;32m$*\033[0m" }
_setup_yellow() { echo "\033[1;33m$*\033[0m" }
_setup_blue() { echo "\033[0;34m$*\033[0m" }
_setup_bold() { echo "\033[1m$*\033[0m" }

# ============================================================================
# OS Detection
# ============================================================================

_detect_os() {
    # Check for Termux first (Android)
    if [[ -d /data/data/com.termux ]] && ls /data/data/com.termux &>/dev/null; then
        echo "termux"
        return
    fi

    # Check /etc/os-release for Linux distributions
    if [[ -f /etc/os-release ]]; then
        source /etc/os-release
        case "$ID" in
            arch|endeavour|manjaro|garuda)
                echo "arch"
                return
                ;;
            ubuntu|debian|pop|linuxmint|elementary)
                echo "debian"
                return
                ;;
        esac
    fi

    # Fallback - check package managers
    if command -v pacman &>/dev/null; then
        echo "arch"
    elif command -v apt &>/dev/null; then
        echo "debian"
    elif command -v pkg &>/dev/null && [[ "$PREFIX" == *"com.termux"* ]]; then
        echo "termux"
    else
        echo "unknown"
    fi
}

# ============================================================================
# Package Installation Functions
# ============================================================================

_run_sudo() {
    if [[ "$(id -u)" -eq 0 ]]; then
        "$@"
    elif sudo -n true 2>/dev/null; then
        sudo "$@"
    elif [[ -r /dev/tty ]]; then
        sudo "$@" </dev/tty
    else
        sudo "$@"
    fi
}

_install_arch() {
    local packages=("$@")
    echo "Installing packages on Arch: ${packages[*]}"

    # Check if any package is missing
    local missing=()
    for pkg in "${packages[@]}"; do
        if ! pacman -Q "$pkg" &>/dev/null; then
            missing+=("$pkg")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        _run_sudo pacman -S --needed --noconfirm "${missing[@]}"
    fi
}

_install_debian() {
    local packages=("$@")
    echo "Installing packages on Debian/Ubuntu: ${packages[*]}"

    # Update package list if not done recently (check if cache is older than 1 day)
    if [[ ! -f /var/cache/apt/pkgcache.bin ]] || \
       [[ $(find /var/cache/apt/pkgcache.bin -mtime +1 2>/dev/null) ]]; then
        _run_sudo apt-get update
    fi

    # Check if any package is missing
    local missing=()
    for pkg in "${packages[@]}"; do
        if ! dpkg -l "$pkg" 2>/dev/null | grep -q '^ii'; then
            missing+=("$pkg")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        _run_sudo apt-get install -y "${missing[@]}"
    fi
}

_install_termux() {
    local packages=("$@")
    echo "Installing packages on Termux: ${packages[*]}"

    # Update package list if not done recently
    if [[ ! -f "$PREFIX/var/cache/apt/pkgcache.bin" ]] || \
       [[ $(find "$PREFIX/var/cache/apt/pkgcache.bin" -mtime +1 2>/dev/null) ]]; then
        pkg update -y
    fi

    # Check if any package is missing
    local missing=()
    for pkg in "${packages[@]}"; do
        if ! pkg list-installed 2>/dev/null | grep -q "^$pkg/"; then
            missing+=("$pkg")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        pkg install -y "${missing[@]}"
    fi
}

# ============================================================================
# Binary Installation (Cargo-based tools)
# ============================================================================

_install_cargo_binary() {
    local binary="$1"
    local crate="${2:-$binary}"

    if ! command -v "$binary" &>/dev/null; then
        echo "Installing $binary via cargo..."

        # Ensure cargo is available
        if ! command -v cargo &>/dev/null; then
            echo "ERROR: cargo not found. Please install Rust first."
            return 1
        fi

        cargo install "$crate"
    fi
}

# ============================================================================
# Starship Installation
# ============================================================================

_install_starship() {
    if command -v starship &>/dev/null; then
        return 0
    fi

    echo "Installing starship prompt..."

    local os_type="$1"

    case "$os_type" in
        arch)
            _install_arch starship
            ;;
        debian)
            mkdir -p "$HOME/.local/bin"
            if sudo -n true 2>/dev/null; then
                curl -sS https://starship.rs/install.sh | sh -s -- -y
            else
                curl -sS https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
            fi
            ;;
        termux)
            pkg install -y starship 2>/dev/null || _install_cargo_binary starship
            ;;
    esac
}

# ============================================================================
# Oh My Zsh Installation
# ============================================================================

_install_ohmyzsh() {
    local zsh_dir="${ZDOTDIR:-$HOME/.config/zsh}"
    local omz_dir="$zsh_dir/ohmyzsh"

    if [[ -d "$omz_dir" ]]; then
        return 0
    fi

    echo "Installing Oh My Zsh..."

    # Clone OMZ to custom location
    git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$omz_dir"

    echo "Oh My Zsh installed to $omz_dir"
}

# ============================================================================
# Custom Zsh Plugins Installation
# ============================================================================

_install_zsh_plugins() {
    local zsh_dir="${ZDOTDIR:-$HOME/.config/zsh}"
    local omz_dir="$zsh_dir/ohmyzsh"
    local custom_dir="$omz_dir/custom/plugins"

    mkdir -p "$custom_dir"

    typeset -A plugins=(
        zsh-syntax-highlighting      "https://github.com/zsh-users/zsh-syntax-highlighting"
        zsh-autosuggestions          "https://github.com/zsh-users/zsh-autosuggestions"
        fzf-tab                      "https://github.com/Aloxaf/fzf-tab"
        zsh-abbr                     "https://github.com/olets/zsh-abbr"
        zsh-history-substring-search "https://github.com/zsh-users/zsh-history-substring-search"
    )

    for plugin_name plugin_url in ${(kv)plugins}; do
        if [[ ! -d "$custom_dir/$plugin_name" ]]; then
            echo "Installing zsh plugin: $plugin_name..."

            if [[ "$plugin_name" == "zsh-abbr" ]]; then
                git clone --quiet --depth=1 --recurse-submodules "$plugin_url" "$custom_dir/$plugin_name"
            else
                git clone --quiet --depth=1 "$plugin_url" "$custom_dir/$plugin_name"
            fi
        fi
    done
}

# ============================================================================
# Pokemon Colorscripts Installation
# ============================================================================

_install_pokemon_colorscripts() {
    if command -v pokemon-colorscripts &>/dev/null; then
        return 0
    fi

    echo "Installing pokemon-colorscripts..."

    local os_type="$1"
    local temp_dir="/tmp/pokemon-colorscripts-install"

    case "$os_type" in
        arch)
            # Try AUR helper first
            if command -v yay &>/dev/null; then
                yay -S --needed --noconfirm pokemon-colorscripts-git
            elif command -v paru &>/dev/null; then
                paru -S --needed --noconfirm pokemon-colorscripts-git
            else
                echo "No AUR helper found (yay/paru). Skipping pokemon-colorscripts."
                echo "Install manually with: yay -S pokemon-colorscripts-git"
            fi
            ;;
        debian)
            # Manual installation from source (falls back to ~/.local when sudo isn't passwordless)
            rm -rf "$temp_dir"
            git clone --depth=1 https://gitlab.com/phoneybadger/pokemon-colorscripts.git "$temp_dir"
            cd "$temp_dir"
            if sudo -n true 2>/dev/null; then
                sudo ./install.sh
            else
                mkdir -p "$HOME/.local/bin" "$HOME/.local/opt"
                sed -i "s|/usr/local/bin|$HOME/.local/bin|g" install.sh
                sed -i "s|/usr/local/opt|$HOME/.local/opt|g" install.sh
                ./install.sh
            fi
            cd - >/dev/null
            rm -rf "$temp_dir"
            ;;
        termux)
            # Manual installation with Termux paths
            rm -rf "$temp_dir"
            git clone https://gitlab.com/phoneybadger/pokemon-colorscripts.git "$temp_dir"
            cd "$temp_dir"

            # Patch install.sh for Termux paths
            sed -i 's|/usr/local/bin|/data/data/com.termux/files/usr/bin|g' install.sh
            sed -i 's|/usr/local/opt|/data/data/com.termux/files/usr/opt|g' install.sh

            ./install.sh
            cd - >/dev/null
            rm -rf "$temp_dir"
            ;;
    esac
}

# ============================================================================
# Main Bootstrap Function
# ============================================================================

_run_bootstrap() {
    local quick_mode=false
    for arg in "$@"; do
        [[ "$arg" == "--quick" ]] && quick_mode=true
    done

    local os_type=$(_detect_os)

    echo "=========================================="
    echo "Zsh Bootstrap - Detected OS: $os_type"
    echo "=========================================="

    if [[ "$os_type" == "unknown" ]]; then
        echo "ERROR: Could not detect OS type. Manual installation required."
        return 1
    fi

    # Core packages needed for zsh to function
    case "$os_type" in
        arch)
            echo "Installing core packages..."
            _install_arch zsh git curl fzf jq eza fastfetch btop

            # Trashy (from AUR or cargo — binary may be `trashy` or `trash`)
            if ! $quick_mode && ! command -v trashy &>/dev/null && ! command -v trash &>/dev/null; then
                if command -v yay &>/dev/null; then
                    yay -S --needed --noconfirm trashy
                elif command -v paru &>/dev/null; then
                    paru -S --needed --noconfirm trashy
                elif command -v cargo &>/dev/null; then
                    _install_cargo_binary trash trashy
                fi
            fi
            ;;

        debian)
            echo "Installing core packages..."
            _install_debian zsh git curl fzf jq btop

            # eza - prefer apt if available in repo, else cargo
            if ! command -v eza &>/dev/null; then
                if apt-cache show eza &>/dev/null; then
                    _install_debian eza
                elif command -v cargo &>/dev/null; then
                    _install_cargo_binary eza
                else
                    echo "Skipping eza (not in apt and cargo not installed)."
                fi
            fi

            # fastfetch - prefer apt, else arch-aware GitHub release .deb
            if ! command -v fastfetch &>/dev/null; then
                if apt-cache show fastfetch &>/dev/null; then
                    _install_debian fastfetch
                else
                    local arch_deb=""
                    case "$(uname -m)" in
                        x86_64)        arch_deb="amd64" ;;
                        aarch64|arm64) arch_deb="aarch64" ;;
                        armv7l)        arch_deb="armv7l" ;;
                    esac
                    if [[ -n "$arch_deb" ]]; then
                        echo "Installing fastfetch ($arch_deb)..."
                        local ff_url="https://github.com/fastfetch-cli/fastfetch/releases/latest/download/fastfetch-linux-${arch_deb}.deb"
                        local ff_deb="/tmp/fastfetch.deb"
                        if curl -fsSL "$ff_url" -o "$ff_deb"; then
                            _run_sudo dpkg -i "$ff_deb" || _run_sudo apt-get install -f -y
                        fi
                        rm -f "$ff_deb"
                    fi
                fi
            fi

            # Trashy (from cargo if present — installs `trash` binary)
            if ! $quick_mode && ! command -v trashy &>/dev/null && ! command -v trash &>/dev/null && command -v cargo &>/dev/null; then
                _install_cargo_binary trash trashy
            fi
            ;;

        termux)
            echo "Installing core packages..."
            _install_termux zsh git curl fzf jq btop

            # Prefer Termux packages over compiling via cargo
            if ! command -v eza &>/dev/null; then
                pkg install -y eza 2>/dev/null || _install_cargo_binary eza
            fi

            if ! command -v fastfetch &>/dev/null; then
                pkg install -y fastfetch 2>/dev/null || true
            fi

            if ! $quick_mode && ! command -v trashy &>/dev/null && ! command -v trash &>/dev/null && command -v cargo &>/dev/null; then
                _install_cargo_binary trash trashy
            fi
            ;;
    esac

    # Install starship
    echo ""
    _install_starship "$os_type"

    # Install Oh My Zsh
    echo ""
    _install_ohmyzsh

    # Install custom zsh plugins
    echo ""
    echo "Installing custom zsh plugins..."
    _install_zsh_plugins

    # Install pokemon-colorscripts (optional, skipped in --quick mode)
    if ! $quick_mode; then
        echo ""
        _install_pokemon_colorscripts "$os_type"
    fi

    echo ""
    echo "=========================================="
    echo "Bootstrap complete!"
    echo "=========================================="
    echo ""
}

# ============================================================================
# Check Functions - Return 0 if installed, 1 if missing
# ============================================================================

_check_command() {
    command -v "$1" &>/dev/null
}

_check_ohmyzsh() {
    [[ -d "${ZDOTDIR:-$HOME/.config/zsh}/ohmyzsh" ]] && \
    [[ -f "${ZDOTDIR:-$HOME/.config/zsh}/ohmyzsh/oh-my-zsh.sh" ]]
}

_check_plugin() {
    local plugin="$1"
    local zsh_custom="${ZSH_CUSTOM:-${ZDOTDIR:-$HOME/.config/zsh}/ohmyzsh/custom}"
    [[ -d "$zsh_custom/plugins/$plugin" ]]
}

_check_all_plugins() {
    local plugins=(
        zsh-syntax-highlighting
        zsh-autosuggestions
        fzf-tab
        zsh-abbr
        zsh-history-substring-search
    )

    for plugin in "${plugins[@]}"; do
        if ! _check_plugin "$plugin"; then
            return 1
        fi
    done
    return 0
}

# ============================================================================
# zsh-setup-verify - Check installation status
# ============================================================================

zsh-setup-verify() {
    echo ""
    echo "$(_setup_bold "Zsh Setup Verification")"
    echo "======================================"
    echo ""

    local all_good=true

    # Core tools
    echo "$(_setup_bold "Core Tools:")"
    local core_tools=(zsh git curl)
    for tool in "${core_tools[@]}"; do
        if _check_command "$tool"; then
            echo "  $(_setup_green "✓") $tool"
        else
            echo "  $(_setup_red "✗") $tool (missing)"
            all_good=false
        fi
    done
    echo ""

    # Oh My Zsh
    echo "$(_setup_bold "Framework:")"
    if _check_ohmyzsh; then
        echo "  $(_setup_green "✓") oh-my-zsh"
    else
        echo "  $(_setup_red "✗") oh-my-zsh (missing)"
        all_good=false
    fi
    echo ""

    # Plugins
    echo "$(_setup_bold "Plugins:")"
    local plugins=(
        zsh-syntax-highlighting
        zsh-autosuggestions
        fzf-tab
        zsh-abbr
        zsh-history-substring-search
    )
    for plugin in "${plugins[@]}"; do
        if _check_plugin "$plugin"; then
            echo "  $(_setup_green "✓") $plugin"
        else
            echo "  $(_setup_red "✗") $plugin (missing)"
            all_good=false
        fi
    done
    echo ""

    # CLI tools
    echo "$(_setup_bold "CLI Tools:")"
    local cli_tools=(starship eza fzf jq fastfetch btop trashy pokemon-colorscripts docker tailscale gh node npm bun)
    for tool in "${cli_tools[@]}"; do
        if [[ "$tool" == "trashy" ]]; then
            if _check_command trashy || _check_command trash; then
                echo "  $(_setup_green "✓") trashy"
            else
                echo "  $(_setup_yellow "○") trashy (optional, not installed)"
            fi
        elif [[ "$tool" == "bun" ]]; then
            if _check_command bun || [[ -x "$HOME/.bun/bin/bun" ]]; then
                echo "  $(_setup_green "✓") bun"
            else
                echo "  $(_setup_yellow "○") bun (optional, not installed)"
            fi
        elif _check_command "$tool"; then
            echo "  $(_setup_green "✓") $tool"
        else
            echo "  $(_setup_yellow "○") $tool (optional, not installed)"
        fi
    done
    echo ""

    # Summary
    echo "======================================"
    if $all_good; then
        echo "$(_setup_green "All required components installed!")"

        # Check state file
        if _setup_is_complete; then
            local setup_date=""
            if [[ -f "$_SETUP_STATE_FILE" ]]; then
                source "$_SETUP_STATE_FILE" 2>/dev/null
                [[ -n "$SETUP_DATE" ]] && setup_date=" (setup completed: $SETUP_DATE)"
            fi
            echo "Setup state: $(_setup_green "✓ Complete")$setup_date"
        else
            echo "Setup state: $(_setup_yellow "Not marked complete")"
            echo "Run $(_setup_bold "zsh-setup") to mark as complete."
        fi
    else
        echo "$(_setup_red "Some components are missing.")"
        echo "Run $(_setup_bold "zsh-setup") to install missing components."

        # Mark as incomplete if there are missing components
        _setup_mark_incomplete
    fi
    echo ""

    return $([ "$all_good" = true ] && echo 0 || echo 1)
}

# ============================================================================
# zsh-setup-doctor - Detailed health check with recommendations
# ============================================================================

zsh-setup-doctor() {
    echo ""
    echo "$(_setup_bold "Zsh Setup Doctor - Full Diagnostic")"
    echo "======================================"
    echo ""

    local issues=()
    local warnings=()
    local info=()

    # Check ZDOTDIR
    if [[ -z "$ZDOTDIR" ]]; then
        issues+=("ZDOTDIR is not set - zsh won't find config files")
    elif [[ ! -d "$ZDOTDIR" ]]; then
        issues+=("ZDOTDIR points to non-existent directory: $ZDOTDIR")
    else
        info+=("ZDOTDIR: $ZDOTDIR")
    fi

    # Check .zshenv
    if [[ ! -f "$HOME/.zshenv" ]]; then
        issues+=("~/.zshenv missing - ZDOTDIR won't be set on shell start")
    elif [[ -L "$HOME/.zshenv" ]]; then
        info+=("~/.zshenv: symlink to $(readlink "$HOME/.zshenv")")
    else
        info+=("~/.zshenv: regular file")
    fi

    # Check Oh My Zsh
    if ! _check_ohmyzsh; then
        issues+=("Oh My Zsh not installed")
    else
        local omz_version=$(cd "${ZDOTDIR:-$HOME/.config/zsh}/ohmyzsh" && git describe --tags 2>/dev/null || echo "unknown")
        info+=("Oh My Zsh version: $omz_version")
    fi

    # Check plugins
    local missing_plugins=()
    local plugins=(
        zsh-syntax-highlighting
        zsh-autosuggestions
        fzf-tab
        zsh-abbr
        zsh-history-substring-search
    )
    for plugin in "${plugins[@]}"; do
        if ! _check_plugin "$plugin"; then
            missing_plugins+=("$plugin")
        fi
    done
    if [[ ${#missing_plugins[@]} -gt 0 ]]; then
        issues+=("Missing plugins: ${(j:, :)missing_plugins}")
    fi

    # Check core commands
    local missing_core=()
    for cmd in zsh git curl; do
        if ! _check_command "$cmd"; then
            missing_core+=("$cmd")
        fi
    done
    if [[ ${#missing_core[@]} -gt 0 ]]; then
        issues+=("Missing core tools: ${(j:, :)missing_core}")
    fi

    # Check optional tools
    local missing_optional=()
    for cmd in starship eza fzf jq fastfetch; do
        if ! _check_command "$cmd"; then
            missing_optional+=("$cmd")
        fi
    done
    if [[ ${#missing_optional[@]} -gt 0 ]]; then
        warnings+=("Missing optional tools: ${(j:, :)missing_optional}")
    fi

    # Check if zsh is default shell
    if [[ "$(basename "$SHELL")" != "zsh" ]]; then
        warnings+=("zsh is not your default shell (current: $SHELL)")
        info+=("Run: chsh -s \$(which zsh)")
    else
        info+=("Default shell: zsh")
    fi

    # Check OS
    local os_type="unknown"
    if [[ -d /data/data/com.termux ]] && ls /data/data/com.termux &>/dev/null; then
        os_type="termux"
    elif [[ -f /etc/os-release ]]; then
        source /etc/os-release
        os_type="$ID"
    fi
    info+=("Detected OS: $os_type")

    # Check cargo (needed for some tools)
    if _check_command cargo; then
        info+=("cargo: $(cargo --version 2>/dev/null | cut -d' ' -f2)")
    else
        warnings+=("cargo not installed - some tools may fail to install")
    fi

    # Print results
    echo "$(_setup_bold "Information:")"
    for msg in "${info[@]}"; do
        echo "  $(_setup_blue "ℹ") $msg"
    done
    echo ""

    if [[ ${#warnings[@]} -gt 0 ]]; then
        echo "$(_setup_bold "Warnings:")"
        for msg in "${warnings[@]}"; do
            echo "  $(_setup_yellow "⚠") $msg"
        done
        echo ""
    fi

    if [[ ${#issues[@]} -gt 0 ]]; then
        echo "$(_setup_bold "Issues Found:")"
        for msg in "${issues[@]}"; do
            echo "  $(_setup_red "✗") $msg"
        done
        echo ""
        echo "======================================"
        echo "$(_setup_red "Setup incomplete or broken.")"
        echo "Run $(_setup_bold "zsh-setup") to fix issues."
        echo ""
        return 1
    else
        echo "======================================"
        echo "$(_setup_green "No critical issues found!")"
        if [[ ${#warnings[@]} -gt 0 ]]; then
            echo "Run $(_setup_bold "zsh-setup") to install optional tools."
        fi
        echo ""
        return 0
    fi
}

# ============================================================================
# zsh-setup - Main setup function (installs everything)
# ============================================================================

zsh-setup() {
    echo ""
    echo "$(_setup_bold "Zsh Setup - Installing/Verifying Dependencies")"
    echo "======================================"
    echo ""

    # Run the bootstrap
    _run_bootstrap "$@"

    local bootstrap_result=$?

    echo ""
    echo "======================================"

    if [[ $bootstrap_result -eq 0 ]]; then
        echo "$(_setup_green "Setup complete!")"

        # Mark setup as complete
        _setup_mark_complete
        echo ""
        echo "Setup state saved to: $_SETUP_STATE_FILE"
    else
        echo "$(_setup_red "Setup encountered errors.")"
        _setup_mark_incomplete
        echo ""
        return 1
    fi

    echo ""
    echo "Run $(_setup_bold "zsh-setup-verify") to check status."
    echo "Run $(_setup_bold "exec zsh") to reload your shell."
    echo ""
}

# ============================================================================
# zsh-setup-update - Update Oh My Zsh and plugins
# ============================================================================

zsh-setup-update() {
    echo ""
    echo "$(_setup_bold "Zsh Setup - Updating Oh My Zsh and Plugins")"
    echo "======================================"
    echo ""

    local zdotdir="${ZDOTDIR:-$HOME/.config/zsh}"
    local updated=false

    # Update Oh My Zsh
    if _check_ohmyzsh; then
        echo "Updating Oh My Zsh..."
        (cd "$zdotdir/ohmyzsh" && git pull --quiet)
        echo "  $(_setup_green "✓") Oh My Zsh updated"
        updated=true
    fi

    # Update plugins
    local zsh_custom="${ZSH_CUSTOM:-$zdotdir/ohmyzsh/custom}"
    local plugins=(
        zsh-syntax-highlighting
        zsh-autosuggestions
        fzf-tab
        zsh-abbr
        zsh-history-substring-search
    )

    echo ""
    echo "Updating plugins..."
    for plugin in "${plugins[@]}"; do
        if _check_plugin "$plugin"; then
            (cd "$zsh_custom/plugins/$plugin" && git pull --quiet)
            echo "  $(_setup_green "✓") $plugin updated"
            updated=true
        fi
    done

    echo ""
    echo "======================================"
    if $updated; then
        echo "$(_setup_green "Updates complete!")"
        echo "Run $(_setup_bold "exec zsh") to reload your shell."
    else
        echo "Nothing to update (or components not installed)."
    fi
    echo ""
}

# ============================================================================
# zsh-setup-clean - Remove all installed components (for testing)
# ============================================================================

zsh-setup-clean() {
    echo ""
    echo "$(_setup_bold "Zsh Setup - Clean Installation")"
    echo "$(_setup_red "WARNING: This will remove Oh My Zsh and all plugins!")"
    echo "======================================"
    echo ""
    echo "This will delete:"
    echo "  - Oh My Zsh installation"
    echo "  - All custom plugins"
    echo "  - Plugin configuration data (abbr, etc.)"
    echo "  - Setup state file"
    echo ""
    echo -n "Are you sure? Type 'yes' to confirm: "
    read -r confirmation

    if [[ "$confirmation" != "yes" ]]; then
        echo "Cancelled."
        return 1
    fi

    local zdotdir="${ZDOTDIR:-$HOME/.config/zsh}"

    echo ""
    echo "Removing Oh My Zsh and plugins..."
    rm -rf "$zdotdir/ohmyzsh"
    rm -rf "$zdotdir/.zcompdump"*

    echo "Removing plugin data..."
    rm -rf "$HOME/.local/share/zsh-abbr"

    echo "Removing setup state..."
    _setup_mark_incomplete

    echo ""
    echo "$(_setup_green "Clean complete!")"
    echo "Run $(_setup_bold "zsh-setup") to reinstall."
    echo ""
}

# ============================================================================
# dotfiles-update - Run top-level manual dotfiles update script
# ============================================================================

dotfiles-update() {
    local dotfiles_dir="${DOTFILES_DIR:-$HOME/.dotfiles}"
    if [[ -x "$dotfiles_dir/update.sh" ]]; then
        "$dotfiles_dir/update.sh" "$@"
    else
        echo "$(_setup_red "update.sh not found at $dotfiles_dir/update.sh")"
        return 1
    fi
}

# ============================================================================
# Export functions for use in interactive shell
# ============================================================================

# Make functions available
typeset -gU path  # Ensure path is unique
