#!/bin/sh
# Install packages.txt with whatever package manager the machine has
# (pacman / apt / dnf / zypper / apk). Best-effort: batch install, then
# per-package retry. Use --dry-run to preview. Packages a distro only
# ships via official install scripts are skipped with a notice, never fatal.

set -u
set -f  # package names must never glob-expand

DRY=0
[ "${1:-}" = "--dry-run" ] && DRY=1

# Locate packages.txt. chezmoi runs run_once scripts from a copied temp file
# with cwd=$HOME, so neither $0's directory nor cwd is trustworthy. Try, in
# order: chezmoi's source-dir hint, `chezmoi source-path`, the canonical
# location `chezmoi init` clones into, then cwd (manual dry runs from a clone).
list=""
for cand in "${CHEZMOI_SOURCE_DIR:-}" "$(chezmoi source-path 2>/dev/null)" "$HOME/.local/share/chezmoi" "$(pwd)"; do
  if [ -n "$cand" ] && [ -f "$cand/packages.txt" ]; then
    list="$cand/packages.txt"
    break
  fi
done
[ -n "$list" ] || { echo "install-packages: packages.txt not found — skipping"; exit 0; }

pkgs=$(grep -Ev '^[[:space:]]*(#|$)' "$list" | tr '\n' ' ')
[ -n "$pkgs" ] || exit 0

if   command -v pacman  >/dev/null 2>&1; then PM=pacman
elif command -v apt-get >/dev/null 2>&1; then PM=apt
elif command -v dnf     >/dev/null 2>&1; then PM=dnf
elif command -v zypper  >/dev/null 2>&1; then PM=zypper
elif command -v apk     >/dev/null 2>&1; then PM=apk
else echo "install-packages: no known package manager found — skipping"; exit 0
fi

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  if command -v sudo >/dev/null 2>&1; then SUDO=sudo
  else echo "install-packages: not root and no sudo — skipping"; exit 0
  fi
fi

# Canonical name -> distro package name. Empty = install-script-only here.
translate() {
  case "$PM:$1" in
    apt:uv|apt:zed|apt:chezmoi) echo "" ;;
    apt:github-cli)  echo "gh" ;;
    apt:starship)    echo "starship" ;;
    apt:rustup)      echo "rustup" ;;
    apt:base-devel)  echo "build-essential" ;;
    apt:python-pip)  echo "python3-pip" ;;
    apt:python)      echo "python-is-python3" ;;
    apt:openssh)     echo "openssh-client" ;;
    apt:fd)          echo "fd-find" ;;
    apt:docker)      echo "docker.io" ;;
    apt:delta)       echo "git-delta" ;;
    apt:docker-compose) echo "docker-compose-plugin" ;;
    dnf:base-devel)  echo "gcc gcc-c++ make" ;;
    dnf:python-pip)  echo "python3-pip" ;;
    dnf:openssh)     echo "openssh-clients" ;;
    dnf:fd)          echo "fd-find" ;;
    dnf:github-cli)  echo "gh" ;;
    dnf:docker)      echo "podman-docker" ;;
    dnf:gnupg)       echo "gnupg2" ;;
    dnf:zed|dnf:chezmoi|dnf:rustup|dnf:uv) echo "" ;;
    *)               echo "$1" ;;  # pacman native; zypper/apk pass through
  esac
}

resolved=""
skipped=""
for p in $pkgs; do
  r=$(translate "$p")
  if [ -n "$r" ]; then resolved="$resolved $r"; else skipped="$skipped $p"; fi
done

install_one() {
  case "$PM" in
    pacman) $SUDO pacman -S --needed --noconfirm "$@" ;;
    apt)    $SUDO apt-get install -y "$@" ;;
    dnf)    $SUDO dnf install -y "$@" ;;
    zypper) $SUDO zypper --non-interactive install "$@" ;;
    apk)    $SUDO apk add "$@" ;;
  esac
}

echo "install-packages: pm=$PM"
[ -n "$skipped" ] && echo "install-packages: skipped (official install scripts only):$skipped"

if [ "$DRY" -eq 1 ]; then
  echo "DRY RUN — would install:$resolved"
  exit 0
fi

if [ -n "$resolved" ]; then
  echo "install-packages: installing:$resolved"
  # shellcheck disable=SC2086
  install_one $resolved || {
    echo "install-packages: batch install failed — retrying one by one"
    failed=""
    for p in $resolved; do
      # shellcheck disable=SC2086
      install_one "$p" || failed="$failed $p"
    done
    [ -n "$failed" ] && echo "WARNING: could not install:$failed"
  }
fi
exit 0