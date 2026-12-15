#!/usr/bin/env bash
set -Eeuo pipefail

# Ubuntu Desktop bootstrap for this dotfiles directory.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BREWFILE="$SCRIPT_DIR/Brewfile"

if [[ ! -r /etc/os-release ]]; then
  echo "Cannot identify this operating system." >&2
  exit 1
fi
. /etc/os-release
if [[ "${ID:-}" != "ubuntu" ]]; then
  echo "This bootstrap supports Ubuntu only (detected: ${ID:-unknown})." >&2
  exit 1
fi

case "$(uname -m)" in
  x86_64)
    QEMU_SYSTEM_PACKAGE=qemu-system-x86
    ANDROID_STUDIO_SUPPORTED=true
    ;;
  aarch64)
    QEMU_SYSTEM_PACKAGE=qemu-system-arm
    ANDROID_STUDIO_SUPPORTED=false
    ;;
  *)
    echo "Homebrew on Linux requires a 64-bit x86 or ARM system." >&2
    exit 1
    ;;
esac

if [[ "$EUID" -eq 0 ]]; then
  echo "Run this script as your regular user; it invokes sudo when needed." >&2
  exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
  echo "sudo is required to install Ubuntu packages and desktop apps." >&2
  exit 1
fi
sudo -v

# Homebrew's documented Linux build prerequisites plus Ubuntu desktop tools.
sudo apt-get update
sudo apt-get install -y \
  build-essential procps curl file git snapd \
  python3-tk tcl-dev tk-dev \
  wireshark \
  "$QEMU_SYSTEM_PACKAGE" qemu-utils libvirt-daemon-system libvirt-clients virt-manager

# Homebrew installs under /home/linuxbrew/.linuxbrew on Linux.
BREW_BIN=/home/linuxbrew/.linuxbrew/bin/brew
if [[ ! -x "$BREW_BIN" ]] && ! command -v brew >/dev/null 2>&1; then
  echo "Installing Homebrew ..."
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

if [[ -x "$BREW_BIN" ]]; then
  eval "$("$BREW_BIN" shellenv)"
elif command -v brew >/dev/null 2>&1; then
  eval "$(brew shellenv)"
else
  echo "Homebrew installation did not provide a brew command." >&2
  exit 1
fi

# Keep Homebrew and mise available in the user's interactive shell.
append_if_missing() {
  local file="$1"
  local line="$2"
  mkdir -p "$(dirname "$file")"
  touch "$file"
  if ! grep -Fqx -- "$line" "$file"; then
    printf '\n%s\n' "$line" >> "$file"
  fi
}

LOGIN_SHELL="${SHELL:-/bin/bash}"
case "${LOGIN_SHELL##*/}" in
  bash)
    append_if_missing "$HOME/.bashrc" 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"'
    append_if_missing "$HOME/.bashrc" 'eval "$(mise activate bash)"'
    ;;
  zsh)
    append_if_missing "$HOME/.zshrc" 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"'
    append_if_missing "$HOME/.zshrc" 'eval "$(mise activate zsh)"'
    ;;
  fish)
    FISH_CONF="$HOME/.config/fish/conf.d"
    append_if_missing "$FISH_CONF/codex-bootstrap.fish" '/home/linuxbrew/.linuxbrew/bin/brew shellenv fish | source'
    append_if_missing "$FISH_CONF/codex-bootstrap.fish" 'mise activate fish | source'
    ;;
  *)
    echo "Add Homebrew shellenv and mise activation to your shell startup file."
    ;;
esac

# Install Linux-compatible formulae from the adjacent Brewfile.
brew bundle --file="$BREWFILE" --verbose

# Ubuntu desktop apps that replace the macOS casks.
sudo systemctl start snapd.socket
install_snap() {
  local package="$1"
  shift
  if ! snap list "$package" >/dev/null 2>&1; then
    sudo snap install "$package" "$@"
  fi
}
install_snap code --classic
install_snap drawio
if [[ "$ANDROID_STUDIO_SUPPORTED" == true ]]; then
  install_snap android-studio --classic
else
  echo "Skipping Android Studio: its Linux version supports x86_64, not ARM64."
fi
install_snap ghostty --classic

# virt-manager uses KVM/libvirt. Log out and back in before launching it.
sudo usermod -aG libvirt,kvm "$USER"

# Set up language runtimes with mise.
PYTHON_VERSION=3.14.3
NODE_VERSION=25.9.0

mise use -g "python@$PYTHON_VERSION"
mise exec -- python3 -m pip install \
  pytest pytest-cov numpy pandas openpyxl matplotlib matplotlib-fontja

mise use -g "node@$NODE_VERSION"
mise exec -- npm install -g chokidar-cli

echo "Ubuntu bootstrap complete. Open a new terminal to load Homebrew and mise."
