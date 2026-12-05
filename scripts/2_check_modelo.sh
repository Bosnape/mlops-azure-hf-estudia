#!/usr/bin/env bash
# Shows the registered models and the tags of one version.
set -euo pipefail

RESOURCE_GROUP="${RESOURCE_GROUP:-rg-mlops-taller}"
WORKSPACE="${WORKSPACE:-mlw-mlops-taller}"
MODEL_NAME="${MODEL_NAME:-sentimiento-local}"
MODEL_VERSION="${MODEL_VERSION:-1}"

az ml model list -g "$RESOURCE_GROUP" -w "$WORKSPACE" -o table

az ml model show -n "$MODEL_NAME" -v "$MODEL_VERSION" -g "$RESOURCE_GROUP" -w "$WORKSPACE" \
  --query "{nombre:name, version:version, etiquetas:tags}" -o json
