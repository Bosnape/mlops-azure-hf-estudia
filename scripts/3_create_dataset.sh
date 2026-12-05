#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

az ml data create --file data/definition.yml \
  --resource-group rg-mlops-taller \
  --workspace-name mlw-mlops-taller

az ml data show --name comentarios-eval --version 1 \
  --resource-group rg-mlops-taller \
  --workspace-name mlw-mlops-taller \
  --output table
