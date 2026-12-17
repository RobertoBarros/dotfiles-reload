#!/usr/bin/env zsh

# Fail fast and safely
set -euo pipefail

# ---------- UI / logs ----------
if [[ -t 1 ]]; then
  BOLD=$'\033[1m'; RESET=$'\033[0m'
  RED=$'\033[31m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; BLUE=$'\033[34m'
else
  BOLD=""; RESET=""; RED=""; GREEN=""; YELLOW=""; BLUE=""
fi

ICON_INFO="ℹ️ "
ICON_OK="✅ "
ICON_WARN="⚠️ "
ICON_ERR="❌ "
ICON_LINK="🔗 "
ICON_RUN="🚀 "
ICON_STEP="▶️ "

log()       { printf "%s%s%s\n"        "$ICON_INFO" "$*" "$RESET"; }
log_step()  { printf "%s%s%s%s\n"      "$BLUE$BOLD" "$ICON_STEP" "$*..." "$RESET"; }
log_ok()    { printf "%s%s%s\n"        "$GREEN$BOLD" "$ICON_OK$*" "$RESET"; }
log_warn()  { printf "%s%s%s\n"        "$YELLOW$BOLD" "$ICON_WARN$*" "$RESET"; }
log_err()   { printf "%s%s%s\n"        "$RED$BOLD" "$ICON_ERR$*" "$RESET"; }

die() { log_err "$*"; exit 1; }

# Section title
section() {
  local title="$1"
  printf "\n%s%s%s\n" "$BOLD" "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "$RESET"
  printf "%s%s %s%s\n" "$BOLD" "$ICON_RUN" "$title" "$RESET"
  printf "%s%s%s\n\n" "$BOLD" "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "$RESET"
}

TRAPERR() { log_err "Unexpected failure. Line ${LINENO}"; }

# ---------- helpers ----------
require() {
  local bin="$1"
  if command -v "$bin" >/dev/null 2>&1; then
    log_ok "dependency found: $bin"
  else
    die "missing dependency: $bin"
  fi
}

check_dependencies() {
  section "Checking dependencies"
  local bin
  for bin in "$@"; do
    require "$bin"
  done
}

usage() {
  printf "Usage: ./install.sh [target]\n\n"
  printf "Targets:\n"
  printf "  all      Install everything (default)\n"
  printf "  brew     Install Homebrew packages\n"
  printf "  mise     Configure Mise toolchains\n"
  printf "  macos    Apply macOS defaults\n"
  printf "  exclusions  Apply Time Machine exclusions and list folders for Spotlight\n"
  printf "  vscode   Install VS Code extensions\n"
  printf "  links    Create configuration symlinks and select the Herdr layout\n"
  printf "  help     Show this help\n"
}

link_one() {
  local src="$1" dest="$2"
  log_step "linking: $dest"
  [[ -e "$src" || -L "$src" ]] || die "source not found: $src"

  mkdir -p "$(dirname "$dest")"

  if [[ -e "$dest" || -L "$dest" ]]; then
    log_warn "removing existing: $dest"
    rm -rf "$dest"
  fi

  ln -s "$src" "$dest"
  printf "%s%s%s -> %s%s\n" "$GREEN$BOLD" "$ICON_LINK" "$dest" "$src" "$RESET"
}

install_brew_pkgs() {
  local macos_version mac_arch
  macos_version=$(sw_vers -productVersion)
  mac_arch=$(uname -m)
  autoload -Uz is-at-least

  section "Homebrew packages"
  brew install openssl libyaml pkg-config
  brew install atuin eza yazi fzf lazygit
  brew install zsh-syntax-highlighting zsh-autosuggestions
  brew install --cask font-fira-code-nerd-font
  brew install --cask font-jetbrains-mono-nerd-font
  brew install --cask wezterm
  brew install --cask cmux
  if command -v herdr-core >/dev/null 2>&1 || [[ -x "$HOME/.local/bin/herdr-core" ||
    -d "/Applications/Herdr.app" || -d "$HOME/Applications/Herdr.app" ]]; then
    log_ok "Herdr already installed, skipping Homebrew cask"
  else
    brew install --cask herdr-app
  fi
  brew install --cask hyperkey
  if [[ "$mac_arch" == arm64 ]] && is-at-least 26 "$macos_version"; then
    brew install --cask omniwm
  else
    log_warn "Skipping OmniWM on macOS $macos_version ($mac_arch; requires macOS 26 or later on Apple silicon)"
  fi
  if is-at-least 26 "$macos_version"; then
    brew install --cask thaw
  else
    log_warn "Skipping Thaw on macOS $macos_version (requires macOS 26 Tahoe or later)"
  fi
  if [[ "$mac_arch" == arm64 ]] && is-at-least 14 "$macos_version"; then
    brew install --cask vorssaint
  else
    log_warn "Skipping Vorssaint on macOS $macos_version ($mac_arch; requires macOS 14 or later on Apple silicon)"
  fi
  log_ok "brew packages installed"
}

configure_mise() {
  section "Mise toolchains"
  mise settings add idiomatic_version_file_enable_tools ruby
  mise use -g ruby
  mise use -g node
  mise use -g yarn
  mise use -g python
  log_ok "mise configured"
}

set_macos_defaults() {
  section "macOS defaults"
  defaults write NSGlobalDomain KeyRepeat -int 2
  defaults write NSGlobalDomain InitialKeyRepeat -int 15
  defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false
  defaults write NSGlobalDomain NSScrollAnimationEnabled -bool false
  defaults write NSGlobalDomain QLPanelAnimationDuration -float 0
  defaults write NSGlobalDomain NSScrollViewRubberbanding -bool false
  defaults write NSGlobalDomain NSDocumentRevisionsWindowTransformAnimation -bool false
  defaults write NSGlobalDomain NSToolbarFullScreenAnimationDuration -float 0
  defaults write NSGlobalDomain NSBrowserColumnAnimationSpeedMultiplier -float 0

  # Accessibility
  defaults write com.apple.Accessibility ReduceMotionEnabled -bool true

  # Dock
  defaults write com.apple.dock autohide-time-modifier -float 0
  defaults write com.apple.dock autohide-delay -float 0.5
  defaults write com.apple.dock springboard-show-duration -float 0
  defaults write com.apple.dock springboard-hide-duration -float 0
  defaults write com.apple.dock springboard-page-duration -float 0
  defaults write com.apple.dock launchanim -bool false
  defaults write com.apple.dock mineffect -string "scale"

  # Finder
  defaults write com.apple.finder DisableAllAnimations -bool true
  log_ok "macOS defaults applied"
}

configure_folder_exclusions() {
  section "Spotlight and Time Machine exclusions"
  local -a folders existing
  local folder
  folders=(
    "$HOME/Library/Caches"
    "$HOME/Library/pnpm"
    "$HOME/Library/Application Support/Claude"
    "$HOME/Library/Application Support/Codex"
    "$HOME/Library/Application Support/Cursor"
    "$HOME/Library/Application Support/Antigravity"
    "$HOME/.claude"
    "$HOME/.codex"
    "$HOME/.cursor"
    "$HOME/.gemini"
    "$HOME/.grok"
  )

  log "In System Settings > Spotlight > Search Privacy, add these folders:"
  for folder in "${folders[@]}"; do
    if [[ -d "$folder" ]]; then
      printf '  %s\n' "$folder"
      existing+=("$folder")
    else
      log_warn "Folder not found, apply exclusions once it exists: $folder"
    fi
  done

  if (( ${#existing[@]} )); then
    tmutil addexclusion "${existing[@]}"
    log_ok "Time Machine exclusions applied"
  fi
}

install_vscode_extensions() {
  section "VS Code extensions"
  local list="${DOTFILES_ROOT}/visual-studio-code/extensions.txt"
  local extension output
  [[ -f "$list" ]] || die "VSCode extensions.txt not found: $list"

  while IFS= read -r extension || [[ -n "$extension" ]]; do
    [[ -n "${extension// }" ]] || continue

    log_step "installing VS Code extension: $extension"

    if output=$(code --force --install-extension "$extension" 2>&1); then
      log_ok "VS Code extension installed: $extension"
      continue
    fi

    if [[ "$output" == *"is already installed"* ]]; then
      log_warn "VS Code extension already installed: $extension"
      continue
    fi

    printf "%s\n" "$output"
    die "failed to install VS Code extension: $extension"
  done < "$list"

  log_ok "VS Code extensions installed"
}

link_batch() {
  section "Symlinks"
  local total=${#SYMLINKS[@]}
  local i=1
  local spec src dest
  for spec in "${SYMLINKS[@]}"; do
    IFS=$':' read -r src dest <<< "$spec"
    printf "%s%s[%d/%d]%s %s\n" "$BOLD" "$ICON_STEP" "$i" "$total" "$RESET" "$dest"
    link_one "$src" "$dest"
    (( i++ ))
  done
  log_ok "symlink creation completed ($total)"

  configure_herdr_layout
}

configure_herdr_layout() {
  local app_dir="$HOME/.config/herdr-app"
  local layout="dotfiles-reload"
  local cli output

  [[ -f "$app_dir/layouts/$layout.json" ]] || die "Herdr layout not found: $layout"

  if [[ -S "$app_dir/herdr-app.sock" ]]; then
    cli=$(command -v herdr-app) || cli="$HOME/.local/bin/herdr-app"
    [[ -x "$cli" ]] || cli="$HOME/Applications/Herdr.app/Contents/MacOS/Herdr"
    [[ -x "$cli" ]] || cli="/Applications/Herdr.app/Contents/MacOS/Herdr"
    [[ -x "$cli" ]] || die "Herdr CLI not found for $app_dir/herdr-app.sock"

    if output=$(HERDR_APP_HOME="$app_dir" "$cli" do layout.switch --name "$layout" 2>&1); then
      log_ok "Herdr layout selected: $layout"
      return
    fi
    # Herdr can leave its socket file behind after closing.
    [[ "$output" == "herdr-app: no Herdr window at "* ]] || die "$output"
  fi

  /usr/bin/ruby -rjson -rtempfile - "$app_dir/shared.json" "$layout" <<'RUBY'
file, layout = ARGV
state = File.exist?(file) ? JSON.parse(File.read(file)) : {}
unless state["layout"] == layout
  state["layout"] = layout
  Tempfile.create(".shared", File.dirname(file)) do |temp|
    temp.write(JSON.generate(state))
    temp.close
    File.rename(temp.path, file)
  end
end
RUBY
  log_ok "Herdr layout selected for next launch: $layout"
}

configure_omniwm() {
  section "OmniWM"
  if ! open -b com.barut.OmniWM; then
    log_warn "Could not open OmniWM"
    return
  fi

  if osascript >/dev/null <<'APPLESCRIPT'
use framework "AppKit"
use scripting additions

set workspace to current application's NSWorkspace's sharedWorkspace()
set omniwmURL to workspace's URLForApplicationWithBundleIdentifier:"com.barut.OmniWM"
set omniwmPath to (omniwmURL's |path|()) as text
tell application "System Events"
  if not (exists login item "OmniWM") then
    make new login item at end with properties {path:omniwmPath, hidden:false}
  end if
end tell
APPLESCRIPT
  then
    log_ok "OmniWM configured to start at login"
  else
    log_warn "Enable Start at Login in OmniWM Settings > General > Startup"
  fi
}

# ---------- main ----------
DOTFILES_ROOT="${DOTFILES_ROOT:-$PWD}"
TARGET="${1:-all}"
(( $# <= 1 )) || die "only one target can be installed at a time"
log "DOTFILES_ROOT: $DOTFILES_ROOT"

# Declare symlinks here. Format: "SRC:DEST"
SYMLINKS=(
  "${DOTFILES_ROOT}/visual-studio-code/settings.json:$HOME/Library/Application Support/Code/User/settings.json"
  "${DOTFILES_ROOT}/oh-my-zsh/zshrc.sh:$HOME/.zshrc"
  "${DOTFILES_ROOT}/oh-my-zsh/aliases.sh:$HOME/.aliases"
  "${DOTFILES_ROOT}/wezterm/wezterm.lua:$HOME/.wezterm.lua"
  "${DOTFILES_ROOT}/cmux/cmux.json:$HOME/.config/cmux/cmux.json"
  "${DOTFILES_ROOT}/ghostty/config:$HOME/.config/ghostty/config"
  "${DOTFILES_ROOT}/herdr-app:$HOME/.config/herdr-app"
  "${DOTFILES_ROOT}/omniwm/settings.luau:$HOME/.config/omniwm/settings.luau"
  "${DOTFILES_ROOT}/omniwm/init.luau:$HOME/.config/omniwm/init.luau"
  "${DOTFILES_ROOT}/omniwm/shell/shell.luau:$HOME/.config/omniwm/shell/shell.luau"
  "${DOTFILES_ROOT}/open_chrome_in_tab.sh:$HOME/.local/bin/open_chrome_in_tab"
  "${DOTFILES_ROOT}/gitconfig:$HOME/.gitconfig"
  "${DOTFILES_ROOT}/irbrc:$HOME/.irbrc"
  "${DOTFILES_ROOT}/rspec:$HOME/.rspec"
  "${DOTFILES_ROOT}/ssh/config:$HOME/.ssh/config"
)

case "$TARGET" in
  all)
    check_dependencies defaults brew mise xargs code open osascript tmutil
    install_brew_pkgs
    configure_mise
    set_macos_defaults
    configure_folder_exclusions
    install_vscode_extensions
    link_batch
    configure_omniwm

    section "Restarting shell"
    log_step "exec zsh"
    exec zsh
    ;;
  brew)
    check_dependencies brew
    install_brew_pkgs
    ;;
  mise)
    check_dependencies mise
    configure_mise
    ;;
  macos)
    check_dependencies defaults tmutil
    set_macos_defaults
    configure_folder_exclusions
    ;;
  exclusions)
    check_dependencies tmutil
    configure_folder_exclusions
    ;;
  vscode)
    check_dependencies code
    install_vscode_extensions
    ;;
  links)
    link_batch
    ;;
  help|-h|--help)
    usage
    ;;
  *)
    usage
    die "unknown target: $TARGET"
    ;;
esac
