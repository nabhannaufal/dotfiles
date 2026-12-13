# dotfiles

Personal cross-platform dotfiles for **macOS (Apple Silicon)** and **Ubuntu/Linux** servers.

- **Shell**: Zsh (XDG-compliant, `starship`, `zoxide`, `fzf`, `eza`, `zsh-autosuggestions`, `zsh-syntax-highlighting`)
- **Runtimes**: Node.js via `fnm` (`XDG_DATA_HOME/fnm`), Python via `uv` (no global `pip`)
- **Terminals (macOS)**: Ghostty (`Maple Dark` + `Maple Mono NF` + underline cursor) & `Terminal.app` (`Maple Dark`)
- **Editor**: VS Code (GitHub Settings Sync, original `Maple Dark`, built-in Git Blame — no GitLens / Import Cost)
- **Utilities (macOS)**: `Stats` (minimal single-icon combined mode), `Keka`, `ripgrep`, `fd`, `bat`

---

## Quick Start (New macOS — Apple Silicon)

```zsh
# 1. Install Homebrew (if not installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# 2. Clone dotfiles & symlink configs
git clone git@github.com:nabhannaufal/dotfiles.git ~/Work/dotfiles
cd ~/Work/dotfiles
./install.sh

# 3. Install Homebrew formulae & casks
brew bundle --file=macos/Brewfile

# 4. Install Node LTS & default Python
FNM_DIR="$HOME/.local/share/fnm" fnm install --lts
FNM_DIR="$HOME/.local/share/fnm" fnm default lts-latest
uv python install --default

# 5. Apply macOS defaults, Stats minimal mode & Terminal.app Maple Dark profile
./macos/defaults.sh
./macos/terminal-profile.sh

# 6. Interactive security setup (requires admin password)
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on --setstealthmode on
sed -e 's/^#auth/auth/' /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local

# 7. Cleanup Homebrew cache
brew cleanup --prune=all -s
```

> **VS Code**: Sign in with GitHub Settings Sync to restore `settings.json` and extensions automatically.  
> **SSH**: Copy `ssh/config.example` to `~/.ssh/config` (`chmod 600 ~/.ssh/config`) and generate/copy your SSH keys (`~/.ssh/github`, `~/.ssh/homelab`). Private keys are never tracked in this repo.

---

## Quick Start (Ubuntu / Linux Server)

```zsh
# 1. Install packages (Ubuntu/Debian)
sudo apt update && sudo apt install -y \
  zsh zsh-autosuggestions zsh-syntax-highlighting \
  zoxide fzf eza ripgrep

# Optional: install Starship
curl -sS https://starship.rs/install.sh | sh

# 2. Clone dotfiles & symlink cross-platform configs (~/.zshrc, ~/.config/git/*)
git clone git@github.com:nabhannaufal/dotfiles.git ~/Work/dotfiles
cd ~/Work/dotfiles
./install.sh
```

---

## Instructions for Coding Agents

If a user hands you this repository on a fresh machine:
1. Detect the OS (`uname -s`) and run `./install.sh` (idempotent; automatically backs up differing files).
2. On **macOS**, run `brew bundle --file=macos/Brewfile`, set up `fnm` (LTS) and `uv python install --default`, then run `./macos/defaults.sh` and `./macos/terminal-profile.sh`.
3. Do **not** run `sudo` commands non-interactively — output step 6 for the user to run in their terminal.
4. Do **not** overwrite existing SSH private keys; check `~/.ssh` first and ask before generating keys.
5. Verify a fresh login shell (`TERM=xterm-256color zsh -lic 'node -v && python3 --version'`) and `ghostty +validate-config`.

---

## Repository Layout

```text
dotfiles/
├── install.sh                  # Cross-platform symlink installer (macOS & Linux)
├── shell/
│   ├── zshrc                   # Unified Zsh config (macOS Homebrew + Linux apt)
│   └── zprofile.macos          # Apple Silicon Homebrew shellenv + ~/.local/bin
├── git/
│   ├── config                  # ~/.config/git/config
│   └── ignore                  # ~/.config/git/ignore
├── ghostty/
│   ├── config                  # ~/.config/ghostty/config
│   └── themes/maple-dark       # ~/.config/ghostty/themes/maple-dark
├── terminal/
│   └── Maple Dark.terminal     # Exported macOS Terminal.app profile
├── ssh/
│   └── config.example          # Sanitized SSH config template (no secrets)
└── macos/
    ├── Brewfile                # All Homebrew formulae & casks
    ├── defaults.sh             # macOS defaults + Stats minimal single-icon mode
    └── terminal-profile.sh     # Registers Maple Dark as default Terminal.app profile
```
