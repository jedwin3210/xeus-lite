#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
EXT="${PERSIST_EXT:-../jupyterlite-persist}"
PORT="${PORT:-8000}"

if [[ ! -d "$EXT" ]]; then
  echo "jupyterlite-persist not found at $EXT (set PERSIST_EXT to its path)" >&2
  exit 1
fi

LITE="$(jupyter lite --version 2>/dev/null || echo 0)"
if [[ "$(printf '%s\n' 0.9 "$LITE" | sort -V | head -n1)" != 0.9 ]] || ! command -v jupyter-builder >/dev/null; then
  echo "dev.sh needs JupyterLite 0.9 or newer and jupyter-builder; this environment has JupyterLite $LITE." >&2
  echo "Activate an environment built from .github/build-environment.yml." >&2
  exit 1
fi

(cd "$EXT" && npm run build)

rm -rf dist .jupyterlite.doit.db
jupyter lite build --contents content --output-dir dist \
  --FederatedExtensionAddon.extra_labextensions_path="$EXT/jupyterlite_persist"
cp -R landing/. dist/

if [[ "${1:-}" == "--serve" ]]; then
  echo "Serving on http://localhost:$PORT"
  python -m http.server "$PORT" --directory dist
fi
