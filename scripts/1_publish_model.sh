#!/usr/bin/env bash
# Downloads a Hugging Face model at a fixed revision and registers it in Azure ML.
# Every value can be overridden with an environment variable.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

RESOURCE_GROUP="${RESOURCE_GROUP:-rg-mlops-taller}"
WORKSPACE="${WORKSPACE:-mlw-mlops-taller}"
REPO_ID="${REPO_ID:-lxyuan/distilbert-base-multilingual-cased-sentiments-student}"
# Hugging Face revisions are commit SHAs, not branches.
REVISION="${REVISION:-cf991100d706c13c0a080c097134c05b7f436c45}"
MODEL_NAME="${MODEL_NAME:-sentimiento-local}"
MODEL_VERSION="${MODEL_VERSION:-1}"

python_bin=""
for candidate in python3.11 python3.13 python3.12 python3; do
  if command -v "$candidate" >/dev/null 2>&1 && "$candidate" -c "import xml.parsers.expat" >/dev/null 2>&1; then
    python_bin="$(command -v "$candidate")"
    break
  fi
done

if [[ -z "$python_bin" ]]; then
  echo "No working Python found." >&2
  exit 1
fi

az ml workspace show -g "$RESOURCE_GROUP" -n "$WORKSPACE" -o table
az ml compute show -g "$RESOURCE_GROUP" -w "$WORKSPACE" -n cpu-taller --query provisioning_state -o tsv

rm -rf "$root/scripts/.venv"
"$python_bin" -m venv "$root/scripts/.venv"
# shellcheck disable=SC1091
source "$root/scripts/.venv/bin/activate"
python -m pip install -q huggingface_hub azure-ai-ml azure-identity

python "$root/scripts/register_model.py" \
  --repo-id "$REPO_ID" \
  --revision "$REVISION" \
  --model-name "$MODEL_NAME" \
  --model-version "$MODEL_VERSION" \
  --local-dir "$root/models/$MODEL_NAME-$MODEL_VERSION" \
  --subscription-id "$(az account show --query id -o tsv)" \
  --resource-group "$RESOURCE_GROUP" \
  --workspace "$WORKSPACE"
