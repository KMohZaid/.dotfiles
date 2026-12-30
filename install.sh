#!/usr/bin/env bash
# ============================================================================
# Dotfiles One-Command Bootstrapper
# ============================================================================
#
# Install on a fresh Arch Linux, Debian/Ubuntu (x86_64 & arm64), or Termux system:
#   curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/install.sh | bash
#
# On Linux (not Android/Termux):
#   - If not running as `waifu`, runs setup_user.sh via sudo (creating `waifu`
#     if missing, prompting for password, copying SSH keys) and re-runs as `waifu`.
#   - Installs system & dev tools: Docker + Compose (+ docker group), Tailscale,
#     GitHub CLI (gh), Node.js + npm, and Bun.
#   - Links standard portable configs: zsh, starship.toml, fastfetch, btop, ruff.
#   - Installs Oh My Zsh, 5 custom plugins, eza, fzf, jq, fastfetch, btop,
#     trashy (safe `rm` alias), and pokemon-colorscripts.
#
# Options (pass via `bash -s -- <flags>`):
#   --quick          Skip optional extras (pokemon-colorscripts, cargo trashy)
#   --shell-only     Skip Docker, Tailscale, gh, Node.js, and Bun; install shell/configs only
#   --all            Also link all desktop configs via setup-config-symlinks.sh (Arch desktop)
#   --yes, -y        Non-interactive defaults (e.g. auto-accept chsh to zsh)
#   --user <name>    Target Linux user (default: waifu, or $DOTFILES_USER)
#   --no-user-setup  Install for the current user without switching to `waifu`

set -euo pipefail

DOTFILES_REPO="${DOTFILES_REPO:-https://github.com/KMohZaid/.dotfiles.git}"
DOTFILES_BRANCH="${DOTFILES_BRANCH:-new_journey_arch}"
DOTFILES_RAW_BASE="${DOTFILES_RAW_BASE:-https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/${DOTFILES_BRANCH}}"
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
TARGET_USER="${DOTFILES_USER:-waifu}"

LINK_ALL=false
SHELL_ONLY=false
NO_USER_SETUP=false
ZSH_ARGS=()
ALL_ORIG_ARGS=("$@")

while [[ $# -gt 0 ]]; do
    case "$1" in
        --all)           LINK_ALL=true; shift ;;
        --shell-only)    SHELL_ONLY=true; shift ;;
        --no-user-setup) NO_USER_SETUP=true; shift ;;
        --user)
            TARGET_USER="${2:?Missing username after --user}"
            shift 2
            ;;
        -h|--help)
            sed -n '2,25p' "$0"
            exit 0
            ;;
        *)
            ZSH_ARGS+=("$1")
            shift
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

is_termux() {
    [[ -d /data/data/com.termux ]] || [[ "${PREFIX:-}" == *"com.termux"* ]]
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

ensure_prereqs() {
    local missing=()
    command -v git  &>/dev/null || missing+=(git)
    command -v curl &>/dev/null || missing+=(curl)

    [[ ${#missing[@]} -eq 0 ]] && return 0

    info "Installing missing prerequisite(s): ${missing[*]}..."
    if is_termux && command -v pkg &>/dev/null; then
        pkg update -y && pkg install -y "${missing[@]}"
    elif command -v pacman &>/dev/null; then
        run_sudo pacman -S --needed --noconfirm "${missing[@]}"
    elif command -v apt &>/dev/null; then
        run_sudo apt-get update && run_sudo apt-get install -y "${missing[@]}"
    else
        error "Could not install ${missing[*]} automatically. Please install them and re-run."
        exit 1
    fi
}

maybe_handoff_to_target_user() {
    if is_termux || $NO_USER_SETUP; then
        return 0
    fi

    local current_user
    current_user="$(id -un)"
    if [[ "$current_user" == "$TARGET_USER" ]]; then
        return 0
    fi

    info "Current user is '$current_user' (target Linux user: '$TARGET_USER')."
    ensure_prereqs

    if ! id "$TARGET_USER" &>/dev/null; then
        info "User '$TARGET_USER' does not exist yet — running setup_user.sh via sudo..."
        local script_dir=""
        if [[ -f "${BASH_SOURCE[0]:-}" ]]; then
            script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        fi

        if [[ -n "$script_dir" && -f "$script_dir/setup_user.sh" ]]; then
            bash "$script_dir/setup_user.sh" --no-login --user "$TARGET_USER"
        else
            curl -fsSL "${DOTFILES_RAW_BASE}/setup_user.sh" | bash -s -- --no-login --user "$TARGET_USER"
        fi
    else
        info "User '$TARGET_USER' already exists — handing off installation to '$TARGET_USER'..."
    fi

    # Build safely escaped arg list for the re-exec as TARGET_USER
    local escaped_args=""
    if [[ ${#ALL_ORIG_ARGS[@]} -gt 0 ]]; then
        for a in "${ALL_ORIG_ARGS[@]}"; do
            escaped_args+=" $(printf '%q' "$a")"
        done
    fi

    local reexec_cmd="curl -fsSL $(printf '%q' "${DOTFILES_RAW_BASE}/install.sh") | env DOTFILES_REPO=$(printf '%q' "$DOTFILES_REPO") DOTFILES_BRANCH=$(printf '%q' "$DOTFILES_BRANCH") DOTFILES_USER=$(printf '%q' "$TARGET_USER") bash -s --${escaped_args}"

    echo ""
    info "Re-running installer as '$TARGET_USER'..."
    if [[ "$(id -u)" -eq 0 ]]; then
        if [[ -r /dev/tty ]]; then
            exec su - "$TARGET_USER" -c "$reexec_cmd" </dev/tty
        else
            exec su - "$TARGET_USER" -c "$reexec_cmd"
        fi
    else
        if [[ -r /dev/tty ]]; then
            exec sudo -iu "$TARGET_USER" bash -c "$reexec_cmd" </dev/tty
        else
            exec sudo -iu "$TARGET_USER" bash -c "$reexec_cmd"
        fi
    fi
}

cache_sudo_if_needed() {
    if is_termux || [[ "$(id -u)" -eq 0 ]]; then
        return 0
    fi
    if ! sudo -n true 2>/dev/null && [[ -r /dev/tty ]]; then
        echo ""
        info "Authenticate sudo for '$(id -un)' to install system packages:"
        sudo -v </dev/tty || warn "sudo authentication skipped; system package installs may prompt later."
    fi
}

sync_repo() {
    if [[ -d "$DOTFILES_DIR/.git" ]]; then
        info "Found existing dotfiles repo at $DOTFILES_DIR"
        if [[ -z "$(git -C "$DOTFILES_DIR" status --porcelain)" ]]; then
            info "Updating $DOTFILES_DIR ($DOTFILES_BRANCH)..."
            git -C "$DOTFILES_DIR" fetch origin "$DOTFILES_BRANCH" --quiet || true
            git -C "$DOTFILES_DIR" checkout "$DOTFILES_BRANCH" --quiet 2>/dev/null || true
            git -C "$DOTFILES_DIR" pull --no-rebase --ff-only origin "$DOTFILES_BRANCH" || warn "Could not fast-forward; using current local state."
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
    maybe_handoff_to_target_user
    cache_sudo_if_needed
    ensure_prereqs
    sync_repo

    if ! $SHELL_ONLY && [[ -f "$DOTFILES_DIR/scripts/install-system-tools.sh" ]]; then
        info "Installing system & dev tools (Docker, Tailscale, gh, Node.js/npm, Bun)..."
        bash "$DOTFILES_DIR/scripts/install-system-tools.sh"
    fi

    if $LINK_ALL && [[ -x "$DOTFILES_DIR/setup-config-symlinks.sh" ]]; then
        info "Linking all desktop configs via setup-config-symlinks.sh..."
        "$DOTFILES_DIR/setup-config-symlinks.sh"
    fi

    info "Running zsh + standard portable config setup..."
    bash "$DOTFILES_DIR/Configs/.config/zsh/install.sh" ${ZSH_ARGS[@]+"${ZSH_ARGS[@]}"}
}

main "$@"
