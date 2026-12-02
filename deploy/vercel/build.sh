#!/bin/sh
# Assemble the Vercel deploy folder: the code, the built interface and the
# staged plan sets. The plan sets are licence-restricted, so they go into the
# deployment (visible only to the Vercel account owner), never into git.
#
#   deploy/stage_data.py && deploy/prebuild.py   # once, fills deploy/data/
#   deploy/vercel/build.sh [out-dir]
#   cd <out-dir> && vercel link --yes --project ecarbon && vercel deploy --prod --yes
set -e
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
OUT=${1:-/tmp/ecarbon-vercel}
[ -d "$ROOT/deploy/data/_prebuilt" ] || { echo "deploy/data is not staged; run deploy/stage_data.py and deploy/prebuild.py"; exit 1; }
rm -rf "$OUT"
mkdir -p "$OUT/web"
git -C "$ROOT" archive HEAD ecarbon | tar -x -C "$OUT"
(cd "$ROOT/web" && npx vite build --logLevel error)
cp -R "$ROOT/web/dist" "$OUT/web/dist"
cp -R "$ROOT/deploy/data" "$OUT/data"
for f in main.py requirements.txt vercel.json .python-version .vercelignore; do
  cp "$ROOT/deploy/vercel/$f" "$OUT/"
done
echo "Ready: cd $OUT && vercel link --yes --project ecarbon && vercel deploy --prod --yes"
