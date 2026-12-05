#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

python_bin=""
for candidate in python3.11 python3.13 python3.12 python3; do
  if command -v "$candidate" >/dev/null 2>&1 && "$candidate" -c "import xml.parsers.expat" >/dev/null 2>&1; then
    python_bin="$(command -v "$candidate")"
    break
  fi
done

if [[ -z "$python_bin" ]]; then
  echo "No working Python found. python3 is 3.15 and its expat library cannot create pip." >&2
  exit 1
fi

# Git commit that contains onnx/model.onnx
# sha256:68dcf96901fed497ce56259b3bd33e9659a3798cee5a9e7d49f5f042c7bd75b0.
# Hugging Face revisions are commit SHAs, not file hashes.
REVISION="${REVISION:-cf991100d706c13c0a080c097134c05b7f436c45}"

az configure --defaults group=rg-mlops-taller workspace=mlw-mlops-taller
az ml workspace show -o table
az ml compute show -n cpu-taller --query provisioning_state -o tsv

rm -rf "$root/scripts/.venv"
"$python_bin" -m venv "$root/scripts/.venv"
# shellcheck disable=SC1091
source "$root/scripts/.venv/bin/activate"
python -m pip install huggingface_hub azure-ai-ml azure-identity

python "$root/scripts/register_model.py" \
  --repo-id lxyuan/distilbert-base-multilingual-cased-sentiments-student \
  --revision "$REVISION" \
  --model-name sentimiento-local \
  --model-version 1 \
  --local-dir "$root/models/lxyuan" \
  --subscription-id "$(az account show --query id -o tsv)" \
  --resource-group rg-mlops-taller \
  --workspace mlw-mlops-taller
