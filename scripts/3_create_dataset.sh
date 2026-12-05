#!/usr/bin/env bash
# Registers the visible evaluation set as a data asset. Skips it if it exists.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

RESOURCE_GROUP="${RESOURCE_GROUP:-rg-mlops-taller}"
WORKSPACE="${WORKSPACE:-mlw-mlops-taller}"

if az ml data show --name comentarios-eval --version 1 \
  --resource-group "$RESOURCE_GROUP" --workspace-name "$WORKSPACE" >/dev/null 2>&1; then
  echo "Data asset comentarios-eval:1 already exists."
else
  az ml data create --file data/definition.yml \
    --resource-group "$RESOURCE_GROUP" \
    --workspace-name "$WORKSPACE"
fi

az ml data show --name comentarios-eval --version 1 \
  --resource-group "$RESOURCE_GROUP" \
  --workspace-name "$WORKSPACE" \
  --output table
