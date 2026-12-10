#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_TMP=""
trap 'if [[ -n "$INSTALL_TMP" ]]; then rm -rf -- "$INSTALL_TMP"; fi' EXIT
trap 'printf "Setup failed at line %s. Fix the error above and rerun setup.\n" "$LINENO" >&2' ERR

# Install missing prerequisites before downloading or changing configuration.
missing=()
for command_name in curl git vim tmux zsh; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        missing+=("$command_name")
    fi
done
if [[ ${#missing[@]} -gt 0 ]]; then
    case "$(uname -s)" in
        Darwin)
            # Homebrew may be installed but not yet present in this shell's PATH.
            if ! command -v brew >/dev/null 2>&1; then
                for brew_path in /opt/homebrew/bin/brew /usr/local/bin/brew; do
                    if [[ -x "$brew_path" ]]; then
                        eval "$("$brew_path" shellenv)"
                        break
                    fi
                done
            fi
            if ! command -v brew >/dev/null 2>&1; then
                printf 'Missing tools: %s\nInstall Homebrew from https://brew.sh, then rerun setup.\n' "${missing[*]}" >&2
                exit 1
            fi
            brew install "${missing[@]}"
            ;;
        Linux)
            if ! command -v apt-get >/dev/null 2>&1; then
                printf 'Install these tools with your package manager, then rerun: %s\n' "${missing[*]}" >&2
                exit 1
            fi
            privilege=()
            if [[ "$EUID" -ne 0 ]]; then
                if ! command -v sudo >/dev/null 2>&1; then
                    printf 'sudo is required to install missing tools: %s\n' "${missing[*]}" >&2
                    exit 1
                fi
                privilege=(sudo)
            fi
            "${privilege[@]}" apt-get update
            "${privilege[@]}" apt-get install -y "${missing[@]}"
            ;;
        *)
            printf 'Unsupported OS. Install these prerequisites first: %s\n' "${missing[*]}" >&2
            exit 1
            ;;
    esac
fi
for command_name in curl git vim tmux zsh; do
    command -v "$command_name" >/dev/null 2>&1 || {
        printf 'Required command is still unavailable: %s\n' "$command_name" >&2
        exit 1
    }
done

# Download completely before executing; a failed transfer must never run a partial script.
INSTALL_TMP="$(mktemp -d "${TMPDIR:-/tmp}/config-setup.XXXXXX")"
run_installer() {
    local interpreter="$1" url="$2"
    printf 'Installing from %s\n' "$url"
    curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL "$url" -o "$INSTALL_TMP/install.sh"
    "$interpreter" "$INSTALL_TMP/install.sh"
}
run_installer sh https://yamafaktory.github.io/whetuu/install.sh
run_installer sh https://releases.herdr.dev/app/install.sh
run_installer sh https://releases.herdr.dev/core/install.sh
run_installer bash https://opencode.ai/v2/install
run_installer bash https://claude.ai/install.sh
run_installer sh https://chatgpt.com/codex/install.sh
run_installer bash https://antigravity.google/cli/install.sh

install_config() {
    local source="$1" destination="$2" backup
    if [[ -f "$destination" ]] && cmp -s "$source" "$destination"; then
        return
    fi
    if [[ -e "$destination" || -L "$destination" ]]; then
        if [[ -d "$destination" ]]; then
            printf 'Refusing to replace directory: %s\n' "$destination" >&2
            return 1
        fi
        backup="$(mktemp "${destination}.backup.XXXXXX")"
        mv -- "$destination" "$backup"
        printf 'Saved existing configuration to %s\n' "$backup"
    fi
    cp -- "$source" "$destination"
}

clone_if_missing() {
    local url="$1" destination="$2"
    if [[ -d "$destination/.git" ]]; then
        return
    fi
    if [[ -e "$destination" || -L "$destination" ]]; then
        printf 'Expected a Git checkout at %s; move it aside and rerun.\n' "$destination" >&2
        return 1
    fi
    mkdir -p -- "$(dirname -- "$destination")"
    git clone "$url" "$destination"
}

clone_if_missing https://github.com/VundleVim/Vundle.vim.git "$HOME/.vim/bundle/Vundle.vim"
install_config "$SCRIPT_DIR/.vimrc" "$HOME/.vimrc"
vim -u "$HOME/.vimrc" +PluginInstall +qall

clone_if_missing https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
install_config "$SCRIPT_DIR/.tmux.conf" "$HOME/.tmux.conf"
# New servers load the config automatically; only reload if a server already exists.
if tmux list-sessions >/dev/null 2>&1; then
    tmux source-file "$HOME/.tmux.conf"
fi

printf '\nSetup complete. Open a new terminal to load PATH changes.\n'
printf 'In tmux, press Ctrl-a then Shift-i to install the configured TPM plugins.\n'
