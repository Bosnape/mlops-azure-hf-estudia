#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

az ml environment create --file env/eval.yml \
  --resource-group rg-mlops-taller \
  --workspace-name mlw-mlops-taller

az ml environment show --name sentiment-eval --version 3 \
  --resource-group rg-mlops-taller \
  --workspace-name mlw-mlops-taller \
  --output table
