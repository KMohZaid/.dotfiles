#!/usr/bin/env bash
# ============================================================================
# Zsh Configuration Installer
# ============================================================================
#
# Run this script to set up the zsh + starship configuration on a fresh system.
# Works on Arch Linux, Debian/Ubuntu (x86_64 & arm64), and Termux (Android).
#
# Usage:
#   ./install.sh          # Full installation
#   ./install.sh --quick  # Skip optional packages (pokemon-colorscripts, trashy)
#   ./install.sh --yes    # Non-interactive defaults

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_CONFIG_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
ZDOTDIR="${ZDOTDIR:-$HOME/.config/zsh}"

QUICK_MODE=false
AUTO_YES=false
for arg in "$@"; do
    case "$arg" in
        --quick) QUICK_MODE=true ;;
        --yes|-y) AUTO_YES=true ;;
    esac
done

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC} $*"; }
success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; }

link_item() {
    local src="$1"
    local dst="$2"
    local label="$3"

    mkdir -p "$(dirname "$dst")"

    if [[ -L "$dst" ]] && [[ "$(readlink -f "$dst" 2>/dev/null || true)" == "$(readlink -f "$src")" ]]; then
        info "$label already linked correctly"
        return 0
    fi

    if [[ -e "$dst" ]] || [[ -L "$dst" ]]; then
        local bkp="${dst}.backup.$(date +%s)"
        warn "Backing up existing $label to $bkp"
        mv "$dst" "$bkp"
    fi

    ln -sfn "$src" "$dst"
    success "Linked $dst -> $src"
}

link_config() {
    info "Linking standard portable configuration files (zsh, starship, fastfetch, btop, ruff)..."

    link_item "$SCRIPT_DIR" "$ZDOTDIR" "$ZDOTDIR"
    link_item "$ZDOTDIR/.zshenv" "$HOME/.zshenv" "~/.zshenv"
    link_item "$ZDOTDIR/.zshrc" "$HOME/.zshrc" "~/.zshrc"

    local std_configs=(starship.toml fastfetch btop ruff)
    for cfg in "${std_configs[@]}"; do
        if [[ -e "$DOTFILES_CONFIG_DIR/$cfg" ]]; then
            link_item "$DOTFILES_CONFIG_DIR/$cfg" "$HOME/.config/$cfg" "~/.config/$cfg"
        fi
    done
}

detect_os() {
    if [[ -d /data/data/com.termux ]] && ls /data/data/com.termux &>/dev/null; then
        echo "termux"
        return
    fi

    if [[ -f /etc/os-release ]]; then
        # shellcheck disable=SC1091
        source /etc/os-release
        case "${ID:-}" in
            arch|endeavour|endeavouros|manjaro|garuda|cachyos)
                echo "arch"
                return
                ;;
            ubuntu|debian|pop|linuxmint|elementary|raspbian)
                echo "debian"
                return
                ;;
        esac
    fi

    if command -v pacman &>/dev/null; then
        echo "arch"
    elif command -v apt &>/dev/null; then
        echo "debian"
    elif command -v pkg &>/dev/null && [[ "${PREFIX:-}" == *"com.termux"* ]]; then
        echo "termux"
    else
        echo "unknown"
    fi
}

ensure_zsh_installed() {
    if command -v zsh &>/dev/null; then
        info "zsh is already installed: $(zsh --version)"
        return 0
    fi

    local os_type="$1"
    warn "zsh is not installed. Installing..."

    case "$os_type" in
        arch)
            sudo pacman -S --needed --noconfirm zsh
            ;;
        debian)
            sudo apt update
            sudo apt install -y zsh
            ;;
        termux)
            pkg update -y
            pkg install -y zsh
            ;;
        *)
            error "Cannot auto-install zsh on unknown OS. Please install manually."
            return 1
            ;;
    esac

    success "zsh installed"
}

run_bootstrap() {
    info "Running bootstrap to install dependencies..."

    if [[ -f "$ZDOTDIR/setup.zsh" ]]; then
        local boot_args=""
        $QUICK_MODE && boot_args="--quick"
        ZSH_SKIP_AUTO_BOOTSTRAP=1 ZDOTDIR="$ZDOTDIR" zsh --no-rcs -c "source '$ZDOTDIR/setup.zsh' && _run_bootstrap $boot_args"
        success "Bootstrap completed"
    else
        error "setup.zsh not found at $ZDOTDIR/setup.zsh"
        return 1
    fi
}

set_default_shell() {
    local current_shell
    current_shell="$(basename "${SHELL:-}")"

    if [[ "$current_shell" == "zsh" ]]; then
        info "zsh is already the default shell"
        return 0
    fi

    info "Current default shell: ${SHELL:-unknown}"

    if [[ -d /data/data/com.termux ]]; then
        warn "Termux detected. Add 'exec zsh' to ~/.bashrc to auto-start zsh."
        return 0
    fi

    if ! command -v chsh &>/dev/null; then
        warn "chsh not available. Set zsh as default shell manually."
        return 0
    fi

    local response="n"
    if $AUTO_YES; then
        response="y"
    elif [[ -r /dev/tty ]]; then
        echo ""
        echo -e "${YELLOW}Would you like to set zsh as your default shell? (y/n)${NC}"
        read -r response </dev/tty || response="n"
    else
        info "Non-interactive session; skipping chsh. Run 'chsh -s \$(which zsh)' manually if desired."
        return 0
    fi

    if [[ "$response" =~ ^[Yy]$ ]]; then
        local zsh_path
        zsh_path="$(command -v zsh)"

        if ! grep -qx "$zsh_path" /etc/shells 2>/dev/null; then
            warn "Adding $zsh_path to /etc/shells..."
            echo "$zsh_path" | sudo tee -a /etc/shells >/dev/null
        fi

        chsh -s "$zsh_path"
        success "Default shell changed to zsh. Log out and back in for changes to take effect."
    else
        info "Skipping default shell change. Run 'chsh -s \$(which zsh)' later to change manually."
    fi
}

main() {
    echo ""
    echo "=========================================="
    echo "  Zsh Configuration Installer"
    echo "=========================================="
    echo ""

    OS_TYPE=$(detect_os)
    info "Detected OS: $OS_TYPE"
    echo ""

    if [[ "$OS_TYPE" == "unknown" ]]; then
        warn "Could not detect OS type. Symlinks and Oh My Zsh setup will still be attempted."
        echo ""
    fi

    link_config
    echo ""

    ensure_zsh_installed "$OS_TYPE"
    echo ""

    run_bootstrap
    echo ""

    set_default_shell
    echo ""

    local state_file="$HOME/.state.zsh-setup.completed"
    cat > "$state_file" <<STATE_EOF
# Zsh setup completed at: $(date -u +"%Y-%m-%dT%H:%M:%SZ")
# This file indicates that zsh-setup has been run successfully.
# Delete this file to trigger setup warnings again.
SETUP_COMPLETED=1
SETUP_DATE="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
STATE_EOF
    success "Setup state saved to: $state_file"
    echo ""
    echo "=========================================="
    echo "  Installation Complete!"
    echo "=========================================="
    echo ""
    echo "Next steps:"
    echo "  1. Restart your terminal (or run 'exec zsh')"
    echo "  2. Put machine-specific overrides in ~/.zshrc.local"
    echo ""
    echo "Available commands:"
    echo "  - zsh-setup         : Re-run setup to install missing components"
    echo "  - zsh-setup-verify  : Check what's installed"
    echo "  - zsh-setup-doctor  : Full diagnostic"
    echo ""
}

main "$@"
