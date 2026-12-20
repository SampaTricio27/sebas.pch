#!/usr/bin/env bash
# Builds the web version into build/web, ready to publish.
#   BASE_HREF: folder where it is served (GitHub Pages: /<repo>/).
#   Local test: BASE_HREF=/ tool/build_web.sh && cd build/web && python3 -m http.server
set -euo pipefail
cd "$(dirname "$0")/.."

# --no-web-resources-cdn: CanvasKit comes with the app instead of from
# Google's servers, so it also works offline.
flutter build web --release --no-web-resources-cdn \
  --base-href "${BASE_HREF:-/sebas.pch/}"

out=build/web
engine=$(grep -o '"engineRevision":"[0-9a-f]*"' "$out/flutter_bootstrap.js" | cut -d'"' -f4)
build=$(git rev-parse --short HEAD 2>/dev/null || date +%s)
sed -i -e "s/__BUILD__/$build/" -e "s/__ENGINE__/${engine:-unknown}/" \
  "$out/offline_worker.js"
# Flutter still writes its old service worker; we don't use it.
rm -f "$out/flutter_service_worker.js"

# Debug files the browser never downloads: smaller upload.
find "$out" \( -name '*.symbols' -o -name '*.map' \) -delete
du -sh "$out"
