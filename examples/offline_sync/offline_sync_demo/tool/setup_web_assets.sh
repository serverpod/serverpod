#!/usr/bin/env bash
set -euo pipefail

# Provisions the SQLite WASM module and database worker that the client-side
# database loads in the browser, matching the versions this app resolves.
#
# Usage: tool/setup_web_assets.sh [output directory]
#
# The output directory defaults to the app's web/ directory, so `flutter run`
# and `flutter build web` serve the files next to index.html. Run
# `flutter pub get` in the app first.

app_directory="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
output_directory="${1:-$app_directory/web}"

resolved_version() {
  awk -v dependency="  $1:" '
    $0 == dependency { found = 1 }
    found && /^    version:/ {
      gsub(/"/, "", $2)
      print $2
      exit
    }
  ' "$app_directory/pubspec.lock"
}

if [[ ! -f "$app_directory/pubspec.lock" || ! -f "$app_directory/.dart_tool/package_config.json" ]]; then
  echo 'Run flutter pub get in the app before provisioning its web assets.' >&2
  exit 1
fi

sqlite_version="$(resolved_version sqlite3)"
worker_version="$(resolved_version sqlite_async)"

if [[ -z "$sqlite_version" || -z "$worker_version" ]]; then
  echo 'The app does not resolve sqlite3 and sqlite_async.' >&2
  exit 1
fi

mkdir -p "$output_directory"

curl --fail --location --silent --show-error --retry 3 \
  "https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-$sqlite_version/sqlite3.wasm" \
  --output "$output_directory/sqlite3.wasm"

# Compile against the resolved dependencies so the worker's SQLite bindings
# match the downloaded WASM. Precompiled workers can embed older bindings.
echo "Compiling sqlite_async ($worker_version) web worker with sqlite3 ($sqlite_version)"
dart compile js --packages="$app_directory/.dart_tool/package_config.json" \
  -O4 -Dsqlite3.dartbigints=false --no-source-maps \
  -o "$output_directory/db_worker.js" \
  package:sqlite_async/src/web/worker/worker.dart
# dart2js also writes a deps file that the browser does not need.
rm -f "$output_directory/db_worker.js.deps"
