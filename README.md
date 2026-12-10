# config
- zsh (preferred)
- vim+vundle
- tmux+tpm
- whetuu
- herdr (opencode/codex/claude/agy)

Run `bash /path/to/config/setup.sh` from any directory. macOS requires Homebrew
when prerequisite tools are missing; Debian/Ubuntu use apt-get (with sudo when
needed). Other Linux distributions should install curl, git, vim, tmux, and zsh
with their package manager first. The script does not change your login shell.

Existing Vim and tmux configs are saved as `*.backup.*` before replacement.
Existing plugin-manager checkouts are reused on reruns. Vendor installers run
again and setup stops on the first failure.

After setup, open a new terminal. Start tmux and press Ctrl-a then Shift-i to
install its plugins.
