#!/usr/bin/env bash
set -euo pipefail

# Caminhos e defaults
ASSETS_DIR="${ASSETS_DIR:-/var/local/assets}"
MODEL_NAME="${MODEL_NAME:-deployment.eim}"

PY_BIN="/opt/venv/bin/python3"
APP_PY="/classify.py"

DEFAULT_MODEL="/${MODEL_NAME}"                  # Ex.: /deployment.eim
ASSET_MODEL="${ASSETS_DIR}/${MODEL_NAME}"       # Ex.: /var/local/assets/deployment.eim

# Escolha do modelo:
# 1) Se existir em /var/local/assets -> usa esse
# 2) Senão, usa o default do container (/MODEL_NAME)
MODEL_PATH="$DEFAULT_MODEL"
if [[ -f "$ASSET_MODEL" && -r "$ASSET_MODEL" ]]; then
  MODEL_PATH="$ASSET_MODEL"
elif [[ ! -f "$DEFAULT_MODEL" || ! -r "$DEFAULT_MODEL" ]]; then
  echo "ERRO: modelo não encontrado nem em '$ASSET_MODEL' nem em '$DEFAULT_MODEL'." >&2
  exit 1
fi

echo "Usando modelo: $MODEL_PATH"

chmod +x "$MODEL_PATH"

"$PY_BIN" "$APP_PY" "$MODEL_PATH"
