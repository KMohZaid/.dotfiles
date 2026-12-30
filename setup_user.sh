#!/usr/bin/env bash
# ============================================================================
# Setup User 'waifu' on a New Linux System (VPS / Laptop — NOT Android/Termux)
# ============================================================================
#
# Run on a fresh Linux machine (e.g. Oracle Cloud `ubuntu` user or `root`):
#   curl -fsSL https://raw.githubusercontent.com/KMohZaid/.dotfiles/refs/heads/new_journey_arch/setup_user.sh | bash
#
# What this does:
#   1. Skips cleanly on Android/Termux (single-user environment)
#   2. Creates user `waifu` (or --user <name>) via sudo if it doesn't exist yet
#   3. Prompts for the user's password (password-protected sudo, no NOPASSWD)
#   4. Adds user to sudo/wheel (+ docker group if present)
#   5. Copies SSH authorized_keys from the current user (or root) so SSH works immediately
#   6. Sets default user where applicable (e.g. WSL) and logs in as `waifu`
#
# Options:
#   --user <name>   Override username (default: waifu, or $DOTFILES_USER)
#   --no-login      Do not exec into a login shell as the target user at the end

set -euo pipefail

TARGET_USER="${DOTFILES_USER:-waifu}"
AUTO_LOGIN=true

while [[ $# -gt 0 ]]; do
    case "$1" in
        --user)
            TARGET_USER="${2:?Missing username after --user}"
            shift 2
            ;;
        --no-login)
            AUTO_LOGIN=false
            shift
            ;;
        -h|--help)
            sed -n '2,20p' "$0"
            exit 0
            ;;
        *)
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
        echo "linux"
    fi
}

run_root() {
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

ensure_admin_group() {
    local os_type="$1"
    local user="$2"
    local admin_group="sudo"

    if [[ "$os_type" == "arch" ]] || { ! getent group sudo &>/dev/null && getent group wheel &>/dev/null; }; then
        admin_group="wheel"
    fi

    if getent group "$admin_group" &>/dev/null; then
        run_root usermod -aG "$admin_group" "$user"
        success "Added '$user' to '$admin_group' group"
    else
        warn "Neither 'sudo' nor 'wheel' group found; configure sudoers manually."
    fi

    # On Arch, ensure %wheel has password-protected sudo privileges
    if [[ "$admin_group" == "wheel" ]] && [[ -d /etc/sudoers.d ]]; then
        if ! run_root grep -Eq '^[[:space:]]*%wheel[[:space:]]+ALL=\(ALL(:ALL)?\)[[:space:]]+ALL' /etc/sudoers /etc/sudoers.d/* 2>/dev/null; then
            info "Enabling password-protected sudo for %wheel in /etc/sudoers.d/10-wheel..."
            printf '%%wheel ALL=(ALL:ALL) ALL\n' | run_root tee /etc/sudoers.d/10-wheel >/dev/null
            run_root chmod 440 /etc/sudoers.d/10-wheel
        fi
    fi

    # Ensure users + docker groups if present on the system
    for extra_group in users docker; do
        if getent group "$extra_group" &>/dev/null; then
            run_root usermod -aG "$extra_group" "$user"
            info "Added '$user' to '$extra_group' group"
        fi
    done
}

copy_ssh_keys() {
    local user="$1"
    local target_home
    target_home="$(getent passwd "$user" | cut -d: -f6)"
    local target_ssh="$target_home/.ssh"
    local target_keys="$target_ssh/authorized_keys"

    local src_keys=""
    if [[ -f "$HOME/.ssh/authorized_keys" && -s "$HOME/.ssh/authorized_keys" ]]; then
        src_keys="$HOME/.ssh/authorized_keys"
    elif run_root test -s /root/.ssh/authorized_keys 2>/dev/null; then
        src_keys="/root/.ssh/authorized_keys"
    fi

    if [[ -z "$src_keys" ]]; then
        warn "No existing authorized_keys found to copy to $target_keys."
        return 0
    fi

    run_root mkdir -p "$target_ssh"
    run_root touch "$target_keys"

    # Merge unique keys so we never clobber existing keys on re-runs
    local added=0
    while IFS= read -r key_line; do
        [[ -z "$key_line" || "$key_line" == \#* ]] && continue
        if ! run_root grep -Fxq "$key_line" "$target_keys" 2>/dev/null; then
            printf '%s\n' "$key_line" | run_root tee -a "$target_keys" >/dev/null
            added=$((added + 1))
        fi
    done < <(run_root cat "$src_keys")

    run_root chown -R "$user:$user" "$target_ssh"
    run_root chmod 700 "$target_ssh"
    run_root chmod 600 "$target_keys"

    if [[ "$added" -gt 0 ]]; then
        success "Copied $added SSH key(s) from $src_keys to $target_keys"
    else
        info "SSH authorized_keys already up to date for '$user'"
    fi
}

set_user_password() {
    local user="$1"
    if [[ -r /dev/tty ]]; then
        echo ""
        info "Set a password for '$user' (used for sudo, matching password-protected sudo):"
        until run_root passwd "$user" </dev/tty; do
            warn "Password setup did not succeed; please try again."
        done
        success "Password set for '$user'"
    else
        warn "No interactive TTY available to set password for '$user'."
        warn "Run 'sudo passwd $user' manually after logging in."
    fi
}

configure_default_user() {
    local user="$1"

    # On WSL, configure [user] default=<user> in /etc/wsl.conf
    if grep -qi microsoft /proc/version 2>/dev/null; then
        if ! run_root grep -Eq "^default[[:space:]]*=[[:space:]]*${user}$" /etc/wsl.conf 2>/dev/null; then
            info "Setting default WSL user to '$user' in /etc/wsl.conf..."
            printf '\n[user]\ndefault=%s\n' "$user" | run_root tee -a /etc/wsl.conf >/dev/null
        fi
    fi

    # Set zsh as login shell if already installed
    if command -v zsh &>/dev/null; then
        local zsh_path
        zsh_path="$(command -v zsh)"
        if grep -qx "$zsh_path" /etc/shells 2>/dev/null; then
            run_root chsh -s "$zsh_path" "$user" || true
        fi
    fi
}

main() {
    if is_termux; then
        info "Android/Termux detected — skipping Linux user setup."
        exit 0
    fi

    local os_type current_user
    os_type="$(detect_os)"
    current_user="$(id -un)"

    echo ""
    echo "=========================================="
    echo "  Linux User Setup (target: $TARGET_USER)"
    echo "=========================================="
    echo ""

    if [[ "$current_user" == "$TARGET_USER" ]]; then
        info "Already logged in as '$TARGET_USER'."
        if getent group docker &>/dev/null && ! id -nG "$TARGET_USER" | grep -qw docker; then
            info "Ensuring '$TARGET_USER' is in the 'docker' group..."
            run_root usermod -aG docker "$TARGET_USER" || true
        fi
        exit 0
    fi

    if id "$TARGET_USER" &>/dev/null; then
        info "User '$TARGET_USER' already exists."
        ensure_admin_group "$os_type" "$TARGET_USER"
        copy_ssh_keys "$TARGET_USER"
    else
        info "Creating user '$TARGET_USER' (OS: $os_type)..."
        local default_shell="/bin/bash"
        command -v zsh &>/dev/null && default_shell="$(command -v zsh)"

        run_root useradd -m -s "$default_shell" "$TARGET_USER"
        success "Created user '$TARGET_USER' with home /home/$TARGET_USER"

        ensure_admin_group "$os_type" "$TARGET_USER"
        set_user_password "$TARGET_USER"
        copy_ssh_keys "$TARGET_USER"
        configure_default_user "$TARGET_USER"
    fi

    echo ""
    success "User '$TARGET_USER' is ready!"
    echo "  - Sudo: password-protected (member of sudo/wheel)"
    echo "  - SSH:  ssh ${TARGET_USER}@<host>  (set 'User ${TARGET_USER}' in your ~/.ssh/config)"
    echo ""

    if $AUTO_LOGIN && [[ -r /dev/tty && -t 1 ]]; then
        info "Switching to '$TARGET_USER' login shell..."
        if [[ "$(id -u)" -eq 0 ]]; then
            exec su - "$TARGET_USER" </dev/tty
        else
            exec sudo -iu "$TARGET_USER" </dev/tty
        fi
    fi
}

main "$@"
