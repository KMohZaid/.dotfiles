export ZDOTDIR="$HOME/.config/zsh"

# ============================================================================
# Auto-bootstrap check - ensures all dependencies are installed
# ============================================================================
# On first interactive shell start (or if Oh My Zsh is missing), run bootstrap.
# Non-interactive shells and installer runs (ZSH_SKIP_AUTO_BOOTSTRAP=1) skip
# this so scripts and `install.sh --quick` never trigger a duplicate bootstrap.

if [[ -o interactive && -z "${ZSH_SKIP_AUTO_BOOTSTRAP:-}" ]]; then
    if [[ ! -d "$ZDOTDIR/ohmyzsh" ]] || [[ ! -f "$ZDOTDIR/ohmyzsh/oh-my-zsh.sh" ]]; then
        if [[ ! -f "$HOME/.state.zsh-setup.completed" ]]; then
            if [[ -f "$ZDOTDIR/setup.zsh" ]]; then
                echo "First-time setup detected. Running bootstrap..."
                source "$ZDOTDIR/setup.zsh"
                _run_bootstrap

                if [[ $? -eq 0 ]]; then
                    cat > "$HOME/.state.zsh-setup.completed" <<STATE_EOF
# Zsh setup completed at: $(date -u +"%Y-%m-%dT%H:%M:%SZ")
# This file indicates that zsh-setup has been run successfully.
# Delete this file to trigger setup warnings again.
SETUP_COMPLETED=1
SETUP_DATE="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
STATE_EOF
                fi
            fi
        fi
    fi
fi
