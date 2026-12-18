#!/bin/sh
#
# Serverpod installer: Flutter if needed, the Serverpod CLI, and a PATH setup.
#
#   curl -fsSL https://serverpod.dev/install.sh | sh
#   curl -fsSL https://serverpod.dev/install.sh | sh -s -- --yes
#
# Supports macOS on Apple silicon and Intel, and Linux on x86_64 (Ubuntu LTS
# is what we test). Nothing outside ~/.serverpod is written except one line in
# your shell startup files, and that is asked about first.
#
# Environment overrides, mainly for CI:
#   SERVERPOD_INSTALL_YES=1          same as --yes
#   SERVERPOD_BOOTSTRAP_BUNDLE=<tar> a local bootstrap bundle to use instead
#                                    of downloading the released one

set -eu

# The bootstrap release this script downloads. The release workflow checks
# that the tag it publishes matches.
BOOTSTRAP_TAG="install-v2"
BOOTSTRAP_RELEASE="https://github.com/serverpod/serverpod/releases/download/$BOOTSTRAP_TAG"

INSTALL_DIR="$HOME/.serverpod"
ASSUME_YES="${SERVERPOD_INSTALL_YES:-0}"

info() { printf '%s\n' "$*" >&2; }
fail() { printf 'error: %s\n' "$*" >&2; exit 1; }

for arg in "$@"; do
  case "$arg" in
    -y|--yes) ASSUME_YES=1 ;;
    -h|--help) sed -n '3,16p' "$0" 2>/dev/null | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) fail "unknown option: $arg" ;;
  esac
done

# --- Platform -----------------------------------------------------------------

os="$(uname -s)"
arch="$(uname -m)"
# Under Rosetta, uname reports x86_64 on Apple silicon.
if [ "$os" = "Darwin" ] && [ "$(sysctl -n sysctl.proc_translated 2>/dev/null)" = "1" ]; then
  arch="arm64"
fi

case "$os/$arch" in
  Linux/x86_64) PLATFORM="linux-x64" ;;
  Darwin/arm64) PLATFORM="macos-arm64" ;;
  Darwin/x86_64) PLATFORM="macos-x64" ;;
  *) fail "$os on $arch is not supported yet. See https://docs.serverpod.dev/installation for manual setup." ;;
esac

# --- Host prerequisites -------------------------------------------------------

# tar and xz or unzip are what `serverpod setup` unpacks Flutter with.
missing=""
for tool in curl git tar; do
  command -v "$tool" >/dev/null 2>&1 || missing="$missing $tool"
done
case "$PLATFORM" in
  linux-*) command -v xz >/dev/null 2>&1 || missing="$missing xz" ;;
  macos-*) command -v unzip >/dev/null 2>&1 || missing="$missing unzip" ;;
esac
if [ -n "$missing" ]; then
  info "Missing:$missing"
  case "$PLATFORM" in
    linux-*) info "Install them first, for example:"; info "  sudo apt-get install -y curl git tar xz-utils" ;;
    macos-*) info "Install the Xcode command line tools first:"; info "  xcode-select --install" ;;
  esac
  exit 1
fi

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | cut -d' ' -f1
  else
    shasum -a 256 "$1" | cut -d' ' -f1
  fi
}

# --- Approval -----------------------------------------------------------------

info "Serverpod installer"
info ""
info "This will:"
info "  - download the Serverpod bootstrap tool to a temporary directory"
info "  - install Flutter to $INSTALL_DIR/flutter if none is found"
info "  - install the Serverpod CLI with \`dart install serverpod_cli\`"
info "  - write $INSTALL_DIR/env.sh and source it from your shell startup files"
info ""
if [ "$ASSUME_YES" != "1" ]; then
  if [ -r /dev/tty ]; then
    printf 'Continue? [y/N] ' >&2
    read -r answer < /dev/tty
  else
    fail "no terminal to ask on. Re-run with --yes to approve."
  fi
  case "$answer" in
    y|Y|yes|YES) ;;
    *) info "Nothing changed."; exit 1 ;;
  esac
fi

# --- Bootstrap bundle ---------------------------------------------------------

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

bootstrap_dir="$tmp/bootstrap"
mkdir -p "$bootstrap_dir"
bundle="${SERVERPOD_BOOTSTRAP_BUNDLE:-}"
if [ -z "$bundle" ]; then
  bundle="$tmp/serverpod-bootstrap-$PLATFORM.tar.gz"
  info "Downloading the Serverpod bootstrap tool..."
  curl -fsSL "$BOOTSTRAP_RELEASE/serverpod-bootstrap-$PLATFORM.tar.gz" -o "$bundle"
  curl -fsSL "$BOOTSTRAP_RELEASE/serverpod-bootstrap-$PLATFORM.tar.gz.sha256" -o "$bundle.sha256"
  expected="$(tr -d ' \n' < "$bundle.sha256")"
  actual="$(sha256_of "$bundle")"
  [ "$actual" = "$expected" ] || fail "checksum mismatch for the bootstrap bundle: expected $expected, got $actual"
fi
tar -xzf "$bundle" -C "$bootstrap_dir"
bootstrap="$bootstrap_dir/bin/serverpod_cli"
[ -x "$bootstrap" ] || fail "the bootstrap bundle has no bin/serverpod_cli"

# --- Setup --------------------------------------------------------------------

# The bootstrap is a throwaway copy of the CLI; setup installs the one that
# stays, with `dart install`, and puts everything on PATH.
"$bootstrap" setup --yes --no-analytics
info ""
info "Open a new terminal, then create your first project with:"
info "  serverpod create my_project"
