#!/usr/bin/env bash
# ============================================================================
# System & Dev Tools Installer (Arch Linux, Debian/Ubuntu, Termux)
# ============================================================================
#
# Installs core system/runtime tools per OS:
#   - Docker & Docker Compose + docker group (Linux only, skipped on Termux)
#   - Tailscale                              (Linux only, skipped on Termux)
#   - GitHub CLI (gh)                        (Arch, Debian/Ubuntu, Termux)
#   - Node.js & npm                          (Arch, Debian/Ubuntu, Termux)
#   - Bun                                    (Arch via pacman/AUR, Debian/Ubuntu via bun.sh; skipped on Termux)
#
# Usage:
#   ./scripts/install-system-tools.sh

set -euo pipefail

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC} $*"; }
success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; }

is_termux() {
    [[ -d /data/data/com.termux ]] || [[ "${PREFIX:-}" == *"com.termux"* ]]
}

detect_os() {
    if is_termux; then
        echo "termux"
        return
    fi
    if [[ -f /etc/os-release ]]; then
        # shellcheck disable=SC1091
        source /etc/os-release
        case "${ID:-}" in
            arch|endeavour|endeavouros|manjaro|garuda|cachyos) echo "arch"; return ;;
            ubuntu|debian|pop|linuxmint|elementary|raspbian)   echo "debian"; return ;;
        esac
    fi
    if command -v pacman &>/dev/null; then
        echo "arch"
    elif command -v apt &>/dev/null; then
        echo "debian"
    else
        echo "unknown"
    fi
}

run_sudo() {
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

has_systemd() {
    [[ -d /run/systemd/system ]] && command -v systemctl &>/dev/null
}

# ============================================================================
# Docker & Docker Compose (Linux only)
# ============================================================================

install_docker() {
    local os_type="$1"

    if [[ "$os_type" == "termux" ]]; then
        info "Termux detected — skipping Docker."
        return 0
    fi

    if command -v docker &>/dev/null && docker compose version &>/dev/null; then
        info "Docker & Docker Compose already installed: $(docker --version)"
    else
        info "Installing Docker & Docker Compose ($os_type)..."
        case "$os_type" in
            arch)
                run_sudo pacman -S --needed --noconfirm docker docker-compose
                ;;
            debian)
                # Official Docker convenience script installs docker-ce + docker-compose-plugin
                curl -fsSL https://get.docker.com | run_sudo sh
                ;;
            *)
                warn "Unsupported OS for automatic Docker install ($os_type); skipping."
                return 0
                ;;
        esac
        success "Docker installed"
    fi

    if has_systemd; then
        if ! systemctl is-active --quiet docker || ! systemctl is-enabled --quiet docker 2>/dev/null; then
            run_sudo systemctl enable --now docker || warn "Could not enable/start docker service."
        fi
    fi

    # Ensure current user is in the docker group
    local cur_user
    cur_user="$(id -un)"
    if [[ "$cur_user" != "root" ]] && getent group docker &>/dev/null; then
        if ! id -nG "$cur_user" | grep -qw docker; then
            run_sudo usermod -aG docker "$cur_user"
            success "Added '$cur_user' to 'docker' group (re-login or run 'newgrp docker' to apply)"
        else
            info "'$cur_user' is already in the 'docker' group"
        fi
    fi
}

# ============================================================================
# Tailscale (Linux only)
# ============================================================================

install_tailscale() {
    local os_type="$1"

    if [[ "$os_type" == "termux" ]]; then
        info "Termux detected — skipping Tailscale (use the Android Tailscale app)."
        return 0
    fi

    if command -v tailscale &>/dev/null; then
        info "Tailscale already installed: $(tailscale version 2>/dev/null | head -n 1)"
    else
        info "Installing Tailscale ($os_type)..."
        case "$os_type" in
            arch)
                run_sudo pacman -S --needed --noconfirm tailscale
                ;;
            debian)
                curl -fsSL https://tailscale.com/install.sh | run_sudo sh
                ;;
            *)
                warn "Unsupported OS for automatic Tailscale install ($os_type); skipping."
                return 0
                ;;
        esac
        success "Tailscale installed (run 'sudo tailscale up' or 'sudo tailscale up --ssh' to connect)"
    fi

    if has_systemd; then
        if ! systemctl is-active --quiet tailscaled || ! systemctl is-enabled --quiet tailscaled 2>/dev/null; then
            run_sudo systemctl enable --now tailscaled || warn "Could not enable/start tailscaled."
        fi
    fi
}

# ============================================================================
# GitHub CLI (gh)
# ============================================================================

install_gh() {
    local os_type="$1"

    if command -v gh &>/dev/null; then
        info "GitHub CLI already installed: $(gh --version 2>/dev/null | head -n 1)"
        return 0
    fi

    info "Installing GitHub CLI (gh) ($os_type)..."
    case "$os_type" in
        arch)
            run_sudo pacman -S --needed --noconfirm github-cli
            ;;
        debian)
            if ! type -p wget >/dev/null; then
                run_sudo apt-get update
                run_sudo apt-get install -y wget
            fi
            run_sudo mkdir -p -m 755 /etc/apt/keyrings
            local out
            out="$(mktemp)"
            wget -nv -O"$out" https://cli.github.com/packages/githubcli-archive-keyring.gpg
            run_sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg < "$out" >/dev/null
            rm -f "$out"
            run_sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
            run_sudo mkdir -p -m 755 /etc/apt/sources.list.d
            echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
                | run_sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
            run_sudo apt-get update
            run_sudo apt-get install -y gh
            ;;
        termux)
            pkg install -y gh
            ;;
        *)
            warn "Unsupported OS for automatic GitHub CLI install ($os_type); skipping."
            return 0
            ;;
    esac
    success "GitHub CLI (gh) installed"
}

# ============================================================================
# Node.js & npm
# ============================================================================

install_node() {
    local os_type="$1"

    if command -v node &>/dev/null && command -v npm &>/dev/null; then
        info "Node.js & npm already installed: node $(node -v), npm $(npm -v)"
        return 0
    fi

    info "Installing Node.js & npm ($os_type)..."
    case "$os_type" in
        arch)
            run_sudo pacman -S --needed --noconfirm nodejs npm
            ;;
        debian)
            # Prefer NodeSource 24.x (bundles npm cleanly); fall back to distro apt packages
            if curl -fsSL https://deb.nodesource.com/setup_24.x | run_sudo bash -; then
                run_sudo apt-get install -y nodejs
            else
                warn "NodeSource setup failed; falling back to apt nodejs + npm"
                run_sudo apt-get update
                run_sudo apt-get install -y nodejs npm
            fi
            ;;
        termux)
            pkg install -y nodejs
            ;;
        *)
            warn "Unsupported OS for automatic Node.js install ($os_type); skipping."
            return 0
            ;;
    esac
    success "Node.js & npm installed"
}

# ============================================================================
# Bun (fast JS/TS runtime & user-local npm package manager)
# ============================================================================

install_bun() {
    local os_type="$1"

    if [[ "$os_type" == "termux" ]]; then
        info "Termux detected — skipping Bun (not natively supported on Android/bionic)."
        return 0
    fi

    if command -v bun &>/dev/null || [[ -x "$HOME/.bun/bin/bun" ]]; then
        local bun_bin
        bun_bin="$(command -v bun 2>/dev/null || echo "$HOME/.bun/bin/bun")"
        info "Bun already installed: $($bun_bin --version 2>/dev/null || echo "$bun_bin")"
        return 0
    fi

    info "Installing Bun ($os_type)..."
    case "$os_type" in
        arch)
            # Arch ships `bun` in official extra repos (with AUR / official script fallback)
            if pacman -Si bun &>/dev/null; then
                run_sudo pacman -S --needed --noconfirm bun
            elif command -v yay &>/dev/null; then
                yay -S --needed --noconfirm bun-bin
            elif command -v paru &>/dev/null; then
                paru -S --needed --noconfirm bun-bin
            else
                run_sudo pacman -S --needed --noconfirm unzip
                curl -fsSL https://bun.sh/install | bash
            fi
            ;;
        debian)
            # bun.sh installer requires unzip and installs into ~/.bun/bin
            if ! command -v unzip &>/dev/null; then
                run_sudo apt-get update
                run_sudo apt-get install -y unzip
            fi
            curl -fsSL https://bun.sh/install | bash
            ;;
        *)
            warn "Unsupported OS for automatic Bun install ($os_type); skipping."
            return 0
            ;;
    esac
    success "Bun installed"
}

main() {
    local os_type
    os_type="$(detect_os)"

    echo ""
    echo "=========================================="
    echo "  System & Dev Tools Installer ($os_type)"
    echo "=========================================="
    echo ""

    install_docker "$os_type"
    echo ""

    install_tailscale "$os_type"
    echo ""

    install_gh "$os_type"
    echo ""

    install_node "$os_type"
    echo ""

    install_bun "$os_type"
    echo ""

    success "System & dev tools check complete!"
}

main "$@"
