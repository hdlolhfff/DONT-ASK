#!/usr/bin/env bash
set -euo pipefail

# Ultimate Bloatware Mega Deluxe (macOS Edition) v1.2
# Installs a large app set using Homebrew, with optional Chaos Mode launch.
# Designed to work with macOS default Bash 3.2 (Monterey included).

all=false
chaos=false
dry_run=false

while (($#)); do
  case "$1" in
    --all) all=true ;;
    --chaos) chaos=true ;;
    --dry-run) dry_run=true ;;
    -h|--help)
      cat <<'USAGE'
Usage: ./install-bloatware-macos.sh [--all] [--chaos] [--dry-run]
  --all      Install everything without interactive menu
  --chaos    Launch GUI apps after install
  --dry-run  Print actions without installing
USAGE
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
  shift
done

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is required. Install from https://brew.sh and rerun."
  exit 1
fi

macos_version="$(sw_vers -productVersion 2>/dev/null || echo unknown)"
echo "Welcome to Ultimate Bloatware Mega Deluxe (macOS $macos_version)!"

streaming_casks=(spotify vlc iina plexamp kodi handbrake audacity obs)
streaming_formulae=(yt-dlp ffmpeg mpv)

social_casks=(discord slack telegram signal zoom whatsapp)
social_formulae=(weechat)

productivity_casks=(google-chrome firefox brave-browser visual-studio-code sublime-text notion rectangle postman libreoffice)
productivity_formulae=(git python node ripgrep wget tmux htop)

security_casks=(malwarebytes bitwarden little-snitch lulu)
security_formulae=(gnupg openssl)

utilities_casks=(iterm2 alfred raycast stats appcleaner monitorcontrol bartender keepingyouawake)
utilities_formulae=(tree fzf)

fun_casks=(steam epic-games minecraft)
fun_formulae=(cowsay cmatrix)

selected_casks=()
selected_formulae=()

if [[ "$all" == true ]]; then
  choice=7
else
  echo "Choose installation mode:"
  echo "1) Streaming & Media"
  echo "2) Social & Communication"
  echo "3) Productivity & Developer"
  echo "4) Security & Privacy"
  echo "5) Utilities & Customization"
  echo "6) Fun / Chaos Apps"
  echo "7) Install Everything"
  read -r -p "Enter the number of your choice: " choice
fi

case "$choice" in
  1)
    selected_casks=("${streaming_casks[@]}")
    selected_formulae=("${streaming_formulae[@]}")
    ;;
  2)
    selected_casks=("${social_casks[@]}")
    selected_formulae=("${social_formulae[@]}")
    ;;
  3)
    selected_casks=("${productivity_casks[@]}")
    selected_formulae=("${productivity_formulae[@]}")
    ;;
  4)
    selected_casks=("${security_casks[@]}")
    selected_formulae=("${security_formulae[@]}")
    ;;
  5)
    selected_casks=("${utilities_casks[@]}")
    selected_formulae=("${utilities_formulae[@]}")
    ;;
  6)
    selected_casks=("${fun_casks[@]}")
    selected_formulae=("${fun_formulae[@]}")
    ;;
  7)
    selected_casks=(
      "${streaming_casks[@]}" "${social_casks[@]}" "${productivity_casks[@]}"
      "${security_casks[@]}" "${utilities_casks[@]}" "${fun_casks[@]}"
    )
    selected_formulae=(
      "${streaming_formulae[@]}" "${social_formulae[@]}" "${productivity_formulae[@]}"
      "${security_formulae[@]}" "${utilities_formulae[@]}" "${fun_formulae[@]}"
    )
    ;;
  *)
    echo "Invalid choice."
    exit 1
    ;;
esac

# Bash 3.2-compatible de-duplication (avoid mapfile/readarray).
_dedup_casks=()
while IFS= read -r item; do
  [[ -n "$item" ]] && _dedup_casks+=("$item")
done < <(printf '%s\n' "${selected_casks[@]}" | awk '!seen[$0]++')
selected_casks=("${_dedup_casks[@]}")

_dedup_formulae=()
while IFS= read -r item; do
  [[ -n "$item" ]] && _dedup_formulae+=("$item")
done < <(printf '%s\n' "${selected_formulae[@]}" | awk '!seen[$0]++')
selected_formulae=("${_dedup_formulae[@]}")

failures=()

echo "Will install ${#selected_formulae[@]} formulae and ${#selected_casks[@]} casks."
if [[ "$dry_run" == true ]]; then
  echo "Dry-run enabled: no installs will be executed."
else
  echo "Updating Homebrew..."
  brew update
fi

for app in "${selected_formulae[@]}"; do
  echo "[formula] $app"
  if [[ "$dry_run" == false ]]; then
    brew install "$app" || failures+=("formula:$app")
  fi
done

for app in "${selected_casks[@]}"; do
  echo "[cask] $app"
  if [[ "$dry_run" == false ]]; then
    brew install --cask "$app" || failures+=("cask:$app")
  fi
done

if [[ "$chaos" == false && "$dry_run" == false ]]; then
  read -r -p "Enable Chaos Mode and try opening installed GUI apps now? (y/N): " chaos_answer
  [[ "$chaos_answer" =~ ^[Yy]$ ]] && chaos=true
fi

if [[ "$chaos" == true ]]; then
  echo "Launching installed apps where possible..."
  for app in "${selected_casks[@]}"; do
    app_name="${app//-/ }"
    open -a "$app_name" >/dev/null 2>&1 || true
  done
fi

echo "Failures: ${#failures[@]}"
if [[ ${#failures[@]} -gt 0 ]]; then
  for failure in "${failures[@]}"; do
    echo "  - $failure"
  done
fi

echo "Done. Your macOS setup is now gloriously bloated."
