#!/bin/sh
#
# Checks what install.sh leaves behind, then runs it again to prove a rerun
# changes nothing. Run as the user who ran the installer, with the same
# SERVERPOD_BOOTSTRAP_BUNDLE override.
#
#   tools/serverpod_cli/install/test/verify_install.sh <install.sh> <startup-file>...

set -eu

script="${1:?path to install.sh}"
shift
env_file="$HOME/.serverpod/env.sh"

fail() { printf 'verify: %s\n' "$*" >&2; exit 1; }

[ $# -gt 0 ] || fail "pass the startup files the installer should have edited"

[ -f "$env_file" ] || fail "$env_file was not written"

# Before this shell sources the env file, as a user who runs the installer
# twice from the same terminal does. Setup must find nothing to change and
# still exit 0.
echo "verify: a rerun from a shell that has not sourced the env file changes nothing"
env_before="$(cat "$env_file")"
startup_before="$(cat "$@")"
sh "$script" --yes
[ "$env_before" = "$(cat "$env_file")" ] || fail "the rerun rewrote $env_file differently"
[ "$startup_before" = "$(cat "$@")" ] || fail "the rerun changed a startup file: $*"
for startup in "$@"; do
  # shellcheck disable=SC2016 # the literal $HOME is what the installer writes
  lines="$(grep -c '\. "\$HOME/.serverpod/env.sh"' "$startup" || true)"
  [ "$lines" = "1" ] || fail "expected one source line in $startup, found $lines"
done

# shellcheck source=/dev/null
. "$env_file"

serverpod_on_path="$(command -v serverpod || true)"
case "$serverpod_on_path" in
  */install/bin/*) ;;
  *) fail "serverpod on PATH is not the dart install one: '$serverpod_on_path'" ;;
esac

# `dart install` fetches the latest stable CLI, which may predate `doctor`,
# so the check uses a command every version has.
echo "verify: the installed CLI runs with the new PATH"
serverpod version --no-analytics

echo "verify: a project can be created"
project_dir="$(mktemp -d)"
(cd "$project_dir" && serverpod create ci_project --template server --no-interactive --no-analytics)
[ -f "$project_dir/ci_project/ci_project_server/pubspec.yaml" ] || fail "serverpod create left no server package"

echo "verify: ok"
