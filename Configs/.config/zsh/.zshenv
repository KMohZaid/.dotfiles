export ZDOTDIR="$HOME/.config/zsh"

# ============================================================================
# Auto-bootstrap check - ensures all dependencies are installed
# ============================================================================
# On first shell start (or if Oh My Zsh is missing), run bootstrap.
# This makes the dotfiles fully self-contained: clone the repo, start zsh,
# and everything auto-installs with no manual steps.
#
# Only runs if:
#   1. Oh My Zsh is not installed, AND
#   2. Setup state file doesn't exist (indicating first-time setup needed)

if [[ ! -d "$ZDOTDIR/ohmyzsh" ]] || [[ ! -f "$ZDOTDIR/ohmyzsh/oh-my-zsh.sh" ]]; then
    # Check if we've already run bootstrap (avoid repeated failed attempts)
    if [[ ! -f "$HOME/.state.zsh-setup.completed" ]]; then
        if [[ -f "$ZDOTDIR/setup.zsh" ]]; then
            echo "First-time setup detected. Running bootstrap..."
            source "$ZDOTDIR/setup.zsh"
            _run_bootstrap

            # If bootstrap succeeded, mark as complete
            if [[ $? -eq 0 ]]; then
                cat > "$HOME/.state.zsh-setup.completed" <<EOF
# Zsh setup completed at: $(date -u +"%Y-%m-%dT%H:%M:%SZ")
# This file indicates that zsh-setup has been run successfully.
# Delete this file to trigger setup warnings again.
SETUP_COMPLETED=1
SETUP_DATE="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
EOF
            fi
        fi
    fi
fi
