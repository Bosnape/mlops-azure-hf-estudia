#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
install_dir="${JUST_INSTALL_DIR:-$HOME/.local/bin}"

already_installed() {
  command -v just >/dev/null 2>&1
}

install_from_official_script() {
  mkdir -p "$install_dir"
  curl -fsSL https://just.systems/install.sh | bash -s -- --to "$install_dir"
  export PATH="$install_dir:$PATH"
}

install_macos() {
  if command -v brew >/dev/null 2>&1; then
    brew install just
    return
  fi
  echo "Homebrew not found; installing just with the official installer."
  install_from_official_script
}

install_linux() {
  if command -v apt-get >/dev/null 2>&1; then
    if apt-cache show just >/dev/null 2>&1; then
      sudo apt-get update
      sudo apt-get install -y just
      return
    fi
  fi

  if command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y just
    return
  fi

  if command -v pacman >/dev/null 2>&1; then
    sudo pacman -Sy --noconfirm just
    return
  fi

  echo "No supported package manager found; installing just with the official installer."
  install_from_official_script
}

install_windows() {
  if command -v winget >/dev/null 2>&1; then
    winget install --id Casey.Just -e --accept-source-agreements --accept-package-agreements
    return
  fi

  if command -v scoop >/dev/null 2>&1; then
    scoop install just
    return
  fi

  if command -v choco >/dev/null 2>&1; then
    choco install just -y
    return
  fi

  echo "winget, scoop, and choco not found; installing just with the official installer."
  install_from_official_script
}

if already_installed; then
  echo "just is already installed: $(command -v just)"
  just --version
else
  os="$(uname -s)"
  echo "Detected OS: $os"

  case "$os" in
    Darwin)
      install_macos
      ;;
    Linux)
      install_linux
      ;;
    MINGW*|MSYS*|CYGWIN*)
      install_windows
      ;;
    *)
      echo "Unsupported OS '$os'. Trying the official installer."
      install_from_official_script
      ;;
  esac

  if ! command -v just >/dev/null 2>&1; then
    echo "just was installed but is not on PATH yet. Open a new terminal or add $install_dir to PATH."
    exit 1
  fi

  echo "just installed: $(command -v just)"
  just --version
fi

echo "Running workshop setup (just install)..."
just --justfile "$root_dir/justfile" install
