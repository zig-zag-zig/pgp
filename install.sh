#!/usr/bin/env bash
set -euo pipefail

PREFIX="${PREFIX:-$HOME/.local}"
BIN_DIR="$PREFIX/bin"
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
MISSING_PACKAGES=()

usage() {
  cat <<EOF
Usage:
  ./install.sh [--prefix DIR]

Environment:
  PREFIX    Install prefix. Defaults to $HOME/.local
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --prefix)
      [ "$#" -ge 2 ] || { echo "Missing value for --prefix" >&2; exit 1; }
      PREFIX="$2"
      BIN_DIR="$PREFIX/bin"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

run_as_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  else
    command -v sudo >/dev/null 2>&1 || { echo "sudo is required to install dependencies." >&2; exit 1; }
    sudo "$@"
  fi
}

find_missing_dependencies() {
  MISSING_PACKAGES=()
  command -v gpg >/dev/null 2>&1 || MISSING_PACKAGES+=(gnupg)
}

ensure_dependencies() {
  local answer

  find_missing_dependencies
  [ "${#MISSING_PACKAGES[@]}" -eq 0 ] && return

  command -v apt-get >/dev/null 2>&1 || {
    echo "Missing packages: ${MISSING_PACKAGES[*]}" >&2
    echo "Automatic dependency installation currently supports apt-get." >&2
    exit 1
  }

  printf 'Install missing packages now: %s? [y/N] ' "${MISSING_PACKAGES[*]}"
  [ -t 0 ] || { echo; echo "Cannot prompt in non-interactive mode." >&2; exit 1; }
  read -r answer
  case "$answer" in
    y|Y|yes|YES) ;;
    *) echo "Install cancelled. pgp was not installed." >&2; exit 1 ;;
  esac

  run_as_root apt-get update
  run_as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "${MISSING_PACKAGES[@]}"
}

ensure_dependencies
mkdir -p "$BIN_DIR"
install -m 0755 "$REPO_DIR/bin/pgp" "$BIN_DIR/pgp"

cat <<EOF
pgp installed to $BIN_DIR/pgp

Make sure $BIN_DIR is on your PATH, then run:
  pgp
EOF
