#!/usr/bin/env bash
# Creates the evaluation environment defined in env/eval.yml.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

RESOURCE_GROUP="${RESOURCE_GROUP:-rg-mlops-taller}"
WORKSPACE="${WORKSPACE:-mlw-mlops-taller}"
ENV_VERSION="$(awk '/^version:/ {print $2}' env/eval.yml)"

az ml environment create --file env/eval.yml \
  --resource-group "$RESOURCE_GROUP" \
  --workspace-name "$WORKSPACE"

az ml environment show --name sentiment-eval --version "$ENV_VERSION" \
  --resource-group "$RESOURCE_GROUP" \
  --workspace-name "$WORKSPACE" \
  --output table
