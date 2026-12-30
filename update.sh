#!/usr/bin/env bash
# ============================================================================
# Dotfiles Manual Update Script
# ============================================================================
#
# Safely syncs this dotfiles repo, refreshes standard config symlinks,
# updates Oh My Zsh + custom plugins, and verifies installed tools.
# Intentionally manual (no systemd timer/cron) to avoid clobbering host WIP.
#
# Usage:
#   ~/.dotfiles/update.sh                 # Pull (ff-only if clean), relink, update OMZ/plugins, verify
#   ~/.dotfiles/update.sh --bootstrap     # Also install any missing standard dependencies
#   ~/.dotfiles/update.sh --bootstrap --quick
#   ~/.dotfiles/update.sh --all           # Also re-link all desktop configs (Arch desktop)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$SCRIPT_DIR}"
DOTFILES_BRANCH="${DOTFILES_BRANCH:-new_journey_arch}"
ZDOTDIR="${ZDOTDIR:-$HOME/.config/zsh}"

RUN_BOOTSTRAP=false
QUICK_MODE=false
LINK_ALL=false

for arg in "$@"; do
    case "$arg" in
        --bootstrap) RUN_BOOTSTRAP=true ;;
        --quick)     QUICK_MODE=true ;;
        --all)       LINK_ALL=true ;;
        -h|--help)
            sed -n '2,14p' "$0"
            exit 0
            ;;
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

link_item() {
    local src="$1"
    local dst="$2"
    local label="$3"

    mkdir -p "$(dirname "$dst")"

    if [[ -L "$dst" ]] && [[ "$(readlink -f "$dst" 2>/dev/null || true)" == "$(readlink -f "$src")" ]]; then
        info "$label already linked"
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

sync_repo() {
    if [[ ! -d "$DOTFILES_DIR/.git" ]]; then
        error "$DOTFILES_DIR is not a git repository."
        return 1
    fi

    info "Checking $DOTFILES_DIR (branch: $DOTFILES_BRANCH)..."
    local current_branch
    current_branch="$(git -C "$DOTFILES_DIR" rev-parse --abbrev-ref HEAD)"
    if [[ "$current_branch" != "$DOTFILES_BRANCH" ]]; then
        warn "Currently on branch '$current_branch' (expected '$DOTFILES_BRANCH'); skipping git pull."
        return 0
    fi

    git -C "$DOTFILES_DIR" fetch origin "$DOTFILES_BRANCH" --quiet || {
        warn "git fetch failed (offline or auth issue); continuing with local files."
        return 0
    }

    local behind
    behind="$(git -C "$DOTFILES_DIR" rev-list --count "HEAD..origin/$DOTFILES_BRANCH" 2>/dev/null || echo 0)"
    if [[ "$behind" -eq 0 ]]; then
        success "Dotfiles repo is already up to date."
        return 0
    fi

    if git -C "$DOTFILES_DIR" pull --no-rebase --ff-only origin "$DOTFILES_BRANCH"; then
        success "Fast-forwarded dotfiles repo by $behind commit(s)."
    else
        warn "Could not fast-forward cleanly (local uncommitted changes or diverged history)."
        warn "Resolve manually (or with an agent) in $DOTFILES_DIR, then re-run update.sh."
    fi
}

refresh_symlinks() {
    info "Refreshing standard portable config symlinks..."
    local cfg_dir="$DOTFILES_DIR/Configs/.config"

    link_item "$cfg_dir/zsh" "$ZDOTDIR" "$ZDOTDIR"
    link_item "$ZDOTDIR/.zshenv" "$HOME/.zshenv" "~/.zshenv"
    link_item "$ZDOTDIR/.zshrc" "$HOME/.zshrc" "~/.zshrc"

    local std_configs=(starship.toml fastfetch btop ruff)
    for cfg in "${std_configs[@]}"; do
        if [[ -e "$cfg_dir/$cfg" ]]; then
            link_item "$cfg_dir/$cfg" "$HOME/.config/$cfg" "~/.config/$cfg"
        fi
    done

    if $LINK_ALL && [[ -x "$DOTFILES_DIR/setup-config-symlinks.sh" ]]; then
        info "Refreshing all desktop config symlinks via setup-config-symlinks.sh..."
        "$DOTFILES_DIR/setup-config-symlinks.sh"
    fi
}

update_zsh_components() {
    if ! command -v zsh &>/dev/null; then
        warn "zsh not installed; skipping Oh My Zsh / plugin updates."
        return 0
    fi

    if [[ ! -f "$ZDOTDIR/setup.zsh" ]]; then
        error "setup.zsh not found at $ZDOTDIR/setup.zsh"
        return 1
    fi

    if $RUN_BOOTSTRAP; then
        local boot_args=""
        $QUICK_MODE && boot_args="--quick"
        info "Running bootstrap ($boot_args)..."
        ZSH_SKIP_AUTO_BOOTSTRAP=1 ZDOTDIR="$ZDOTDIR" zsh --no-rcs -c "source '$ZDOTDIR/setup.zsh' && _run_bootstrap $boot_args && _setup_mark_complete"
    fi

    info "Updating Oh My Zsh and custom zsh plugins..."
    ZSH_SKIP_AUTO_BOOTSTRAP=1 ZDOTDIR="$ZDOTDIR" zsh --no-rcs -c "source '$ZDOTDIR/setup.zsh' && zsh-setup-update && zsh-setup-verify" || true
}

main() {
    echo ""
    echo "=========================================="
    echo "  Dotfiles Update"
    echo "=========================================="
    echo ""

    sync_repo
    echo ""

    refresh_symlinks
    echo ""

    update_zsh_components
    echo ""

    success "Update finished. Run 'exec zsh' to reload your shell if config changed."
}

main "$@"
