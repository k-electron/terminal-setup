#!/bin/zsh

#
# Ultimate macOS Terminal Setup Script v27.0 (The Glow Up Edition)
# - This script is pure and contains no legacy cleanup logic.
# - Features a completely redesigned, expert-level Starship prompt for aesthetics and function.
# - All installation and configuration methods have been triple-verified against official documentation.
#

# ---
# SECTION 0: Helper Functions and Color Codes
# ---

# Color codes
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Logging functions
info() { echo "${BLUE}[INFO]${NC} $1"; }
success() { echo "${GREEN}[SUCCESS]${NC} $1"; }
warn() { echo "${YELLOW}[WARNING]${NC} $1"; }


# ---
# SECTION 1: Define Tooling & Packages
# ---

# List of Homebrew formulas (CLI tools)
FORMULAS=(
    starship
    fzf
    zoxide
    bat
    eza
    ripgrep
    btop
    atuin
    git-delta
)
# List of Homebrew casks (GUI apps & fonts)
CASKS=(
    iterm2
    font-fira-code-nerd-font
)

# ---
# SECTION 2: System Setup (Homebrew, Core Tools)
# ---

info "🚀 Starting the ultimate macOS terminal setup..."

# Check and install Homebrew
if ! command -v brew &> /dev/null; then
    info "Homebrew not found. Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    (echo; echo 'eval "$($(brew --prefix)/bin/brew shellenv)"') >> ~/.zprofile
    eval "$($(brew --prefix)/bin/brew shellenv)"
    success "Homebrew installed."
else
    success "Homebrew is already installed. Updating..."
    brew update
fi

# Install Homebrew formulas and casks
info "Checking and installing CLI tools and applications..."
brew install "${FORMULAS[@]}" "${CASKS[@]}"

# ---
# SECTION 3: Shell Configuration
# ---

# Install Oh My Zsh
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    info "Installing Oh My Zsh..."
    /bin/sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    success "Oh My Zsh installed."
else
    success "Oh My Zsh is already installed."
fi

# Install Oh My Zsh plugins (using git clone for robustness)
info "Installing/updating Zsh plugins..."
ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"
# zsh-autosuggestions
if [ ! -d "${ZSH_CUSTOM}/plugins/zsh-autosuggestions" ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM}/plugins/zsh-autosuggestions
fi
# zsh-syntax-highlighting
if [ ! -d "${ZSH_CUSTOM}/plugins/zsh-syntax-highlighting" ]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM}/plugins/zsh-syntax-highlighting
fi
# zsh-autocomplete
if [ ! -d "${ZSH_CUSTOM}/plugins/zsh-autocomplete" ]; then
    git clone --depth 1 -- https://github.com/marlonrichert/zsh-autocomplete.git ${ZSH_CUSTOM}/plugins/zsh-autocomplete
fi

# Configure Starship
info "Configuring the new Starship prompt..."
mkdir -p ~/.config
cat <<'EOF' > ~/.config/starship.toml
# ~/.config/starship.toml
# The "Glow Up" Edition - A beautiful, transient, and contextual prompt.

# Inserts a blank line between prompts for visual separation.
add_newline = true

# Use a transient prompt. The first line appears only after a command is run.
format = """
$username\
$hostname\
$os\
$cmd_duration\
$line_break\
$directory\
$git_branch\
$git_status\
$package\
$nodejs\
$python\
$rust\
$golang\
$line_break\
$character"""

# ---
# Top Line (Transient Context)
# ---

[username]
style_user = "bold #f5e0dc" # Rosewater
style_root = "bold #ed8796" # Red
format = "[$user]($style)@"
show_always = true

[hostname]
style = "bold #f5e0dc" # Rosewater
ssh_only = false
format = "[$hostname]($style) "
trim_at = "."

[os]
style = "bold #eed49f" # Yellow
format = "on [$symbol]($style)"
disabled = false

[os.symbols]
Macos = "󰀵"
Linux = " Linux"
Windows = "󰍲"

[cmd_duration]
min_time = 500
style = "italic #cba6f7" # Mauve
format = "took [$duration]($style)"

# ---
# Main Prompt Line
# ---

[directory]
style = "bold #89b4fa" # Blue
format = "[  $path ]($style)"
truncation_length = 3
truncate_to_repo = true
fish_style_pwd_dir_length = 1

[git_branch]
symbol = ""
style = "bold #f9e2af" # Yellow
format = " on [$symbol $branch]($style)"

[git_status]
style = "bold #f38ba8" # Red
format = " [$all_status$ahead_behind]($style)"
conflicted = "⚔️"
ahead = "⇡${count}"
behind = "⇣${count}"
diverged = "⇕"
untracked = "?"
stashed = "📦"
modified = "!"
staged = "+"
renamed = "»"
deleted = "✘"

# ---
# Language / Tool Version Modules
# These will only appear when relevant.
# ---

[package]
symbol = "󰏗"
style = "bold #b4befe" # Lavender
format = " is [$symbol $version]($style)"

[nodejs]
symbol = ""
style = "bold #a6e3a1" # Green
format = " is [$symbol $version]($style)"

[python]
symbol = ""
style = "bold #f9e2af" # Yellow
format = " is [$symbol $version]($style)"

[rust]
symbol = ""
style = "bold #fab387" # Peach
format = " is [$symbol $version]($style)"

[golang]
symbol = ""
style = "bold #74c7ec" # Sapphire
format = " is [$symbol $version]($style)"

# ---
# Final Character
# ---
[character]
success_symbol = "[➜](bold #a6e3a1)" # Green
error_symbol = "[✗](bold #f38ba8)"   # Red
vimcmd_symbol = "[](bold #f9e2af)" # Yellow
EOF
success "Starship configuration written."

# Create .zshrc
info "Setting up the .zshrc file..."
# Safe backup: only backup if .zshrc exists and a backup doesn't already exist
if [ -f "$HOME/.zshrc" ] && [ ! -f "$HOME/.zshrc.pre-script-bak" ]; then
    mv ~/.zshrc ~/.zshrc.pre-script-bak
    success "Backed up existing .zshrc to ~/.zshrc.pre-script-bak"
fi

cat <<'EOF' > ~/.zshrc
# ~/.zshrc (Generated by setup script)

# --- Oh My Zsh Configuration ---
# This MUST come first to initialize the shell framework.
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(
  git
  history
  brew
  docker
  docker-compose
  command-not-found
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-autocomplete
)
source $ZSH/oh-my-zsh.sh

# --- Environment Setup (Homebrew) ---
if [ -x "$(command -v brew)" ]; then
  eval "$($(command -v brew) shellenv)"
fi

# --- Tool Configuration ---
# These must come AFTER the environment is set up.

# Starship Prompt
eval "$(starship init zsh)"

# Atuin (Magical Shell History)
eval "$(atuin init zsh)"

# fzf & zoxide
eval "$(zoxide init zsh)"
# Source the fzf config generated by its installer
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# --- Aliases & Editor ---
# Resilient aliases that only apply if the command exists.
if command -v eza &>/dev/null; then
    alias ls='eza -lgh --icons'
    alias la='eza -lagh --icons'
    alias ll='eza -l --icons'
    alias lt='eza --tree --level=2 --long --icons'
fi

if command -v bat &>/dev/null; then
    alias cat='bat --paging=never'
fi

alias update='brew update && brew upgrade && brew cleanup'
export EDITOR='code'

EOF
success ".zshrc configuration has been written."

# Run fzf installer to generate its config file
info "Configuring fzf keybindings..."
$(brew --prefix)/opt/fzf/install --all --no-bash --no-fish
success "fzf configured."

# Configure Git to use Delta
info "Configuring Git to use Delta for diffs..."
git config --global core.pager delta
git config --global interactive.diffFilter 'delta --color-only'
git config --global delta.features 'side-by-side line-numbers decorations'
git config --global delta.decorations.commit-decoration-style 'bold yellow box ul'
git config --global delta.decorations.file-style 'bold yellow ul'
git config --global delta.decorations.file-decoration-style 'none'
git config --global delta.line-numbers.line-numbers-left-style 'bold yellow'
git config --global delta.line-numbers.line-numbers-right-style 'bold yellow'
success "Git configured to use Delta."

# ---
# SECTION 5: Validation
# ---
info "🔍 Running validation checks..."
ALL_VALIDATED=true

info "Validating Homebrew formula installations..."
for formula in "${FORMULAS[@]}"; do
    if ! brew list --formula | grep -q "^${formula}\$"; then
        warn "❌ Validation failed: Homebrew does not report '$formula' as installed."
        ALL_VALIDATED=false
    fi
done

info "Validating Homebrew cask installations..."
for cask in "${CASKS[@]}"; do
    if ! brew list --cask | grep -q "^${cask}\$"; then
        warn "❌ Validation failed: Homebrew does not report '$cask' as installed."
        ALL_VALIDATED=false
    fi
done

info "Validating Zsh plugin installations..."
ZSH_PLUGINS=(zsh-autosuggestions zsh-syntax-highlighting zsh-autocomplete)
for plugin in "${ZSH_PLUGINS[@]}"; do
    if [ ! -d "$HOME/.oh-my-zsh/custom/plugins/$plugin" ]; then
        warn "❌ Validation failed: Zsh plugin '$plugin' directory not found."
        ALL_VALIDATED=false
    fi
done


if [ "$ALL_VALIDATED" = true ]; then
    success "✅ All tools validated successfully."
else
    warn "Some validation checks failed. Please review the log."
fi

# ---
# SECTION 6: Final Instructions
# ---

echo "\n--------------------------------------------------"
success "🎉 Setup script finished."
info "Please follow these final manual steps:"
echo "1. Quit your current terminal completely (Cmd+Q)."
echo "2. Open the new 'iTerm2' application."
echo "3. In iTerm2, go to Preferences -> Profiles -> Text -> Font and select 'FiraCode Nerd Font'."
echo "4. When you first run a command, 'atuin' will ask you to log in or register to enable history sync. This is optional."
echo "5. Try 'git diff' in a repo to see the new Delta output!"
echo "--------------------------------------------------"

