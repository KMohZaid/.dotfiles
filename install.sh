#!/usr/bin/env bash
# ============================================================================
# Dotfiles One-Command Bootstrapper
# ============================================================================
#
# Install on a fresh Arch Linux, Debian/Ubuntu, or Termux system:
#   curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash
#
# Standard install links: zsh, starship.toml, fastfetch, btop, ruff
#
# Options (pass via `bash -s -- <flags>`):
#   --quick   Skip optional extras (pokemon-colorscripts, cargo trashy)
#   --yes     Non-interactive defaults
#   --all     Also link all desktop configs via setup-config-symlinks.sh (Arch desktop)

set -euo pipefail

DOTFILES_REPO="${DOTFILES_REPO:-https://github.com/KMohZaid/.dotfiles.git}"
DOTFILES_BRANCH="${DOTFILES_BRANCH:-new_journey_arch}"
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"

LINK_ALL=false
PASSTHROUGH_ARGS=()
for arg in "$@"; do
    case "$arg" in
        --all) LINK_ALL=true ;;
        *)     PASSTHROUGH_ARGS+=("$arg") ;;
    esac
done

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC} $*"; }
success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; }

ensure_git() {
    if command -v git &>/dev/null; then
        return 0
    fi

    info "git not found; installing..."
    if [[ -d /data/data/com.termux ]] && command -v pkg &>/dev/null; then
        pkg update -y && pkg install -y git
    elif command -v pacman &>/dev/null; then
        sudo pacman -S --needed --noconfirm git
    elif command -v apt &>/dev/null; then
        sudo apt update && sudo apt install -y git
    else
        error "Could not install git automatically. Please install git and re-run."
        exit 1
    fi
}

sync_repo() {
    if [[ -d "$DOTFILES_DIR/.git" ]]; then
        info "Found existing dotfiles repo at $DOTFILES_DIR"
        if [[ -z "$(git -C "$DOTFILES_DIR" status --porcelain)" ]]; then
            info "Updating $DOTFILES_DIR ($DOTFILES_BRANCH)..."
            git -C "$DOTFILES_DIR" fetch origin "$DOTFILES_BRANCH" --quiet || true
            git -C "$DOTFILES_DIR" checkout "$DOTFILES_BRANCH" --quiet 2>/dev/null || true
            git -C "$DOTFILES_DIR" pull --ff-only origin "$DOTFILES_BRANCH" || warn "Could not fast-forward; using current local state."
        else
            warn "$DOTFILES_DIR has uncommitted changes; skipping git pull."
        fi
    else
        if [[ -e "$DOTFILES_DIR" ]]; then
            local bkp="${DOTFILES_DIR}.backup.$(date +%s)"
            warn "Backing up existing $DOTFILES_DIR to $bkp"
            mv "$DOTFILES_DIR" "$bkp"
        fi
        info "Cloning $DOTFILES_REPO (branch: $DOTFILES_BRANCH) -> $DOTFILES_DIR"
        if $LINK_ALL; then
            git clone --branch "$DOTFILES_BRANCH" --recurse-submodules "$DOTFILES_REPO" "$DOTFILES_DIR"
        else
            git clone --branch "$DOTFILES_BRANCH" "$DOTFILES_REPO" "$DOTFILES_DIR"
        fi
    fi
    success "Dotfiles ready at $DOTFILES_DIR"
}

main() {
    ensure_git
    sync_repo

    if $LINK_ALL && [[ -x "$DOTFILES_DIR/setup-config-symlinks.sh" ]]; then
        info "Linking all desktop configs via setup-config-symlinks.sh..."
        "$DOTFILES_DIR/setup-config-symlinks.sh"
    fi

    info "Running zsh + starship setup..."
    bash "$DOTFILES_DIR/Configs/.config/zsh/install.sh" "${PASSTHROUGH_ARGS[@]}"
}

main "$@"
