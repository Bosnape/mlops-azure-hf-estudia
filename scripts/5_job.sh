#!/usr/bin/env bash
# Submits the evaluation job and waits for it. Exits non-zero if the gate fails.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

RESOURCE_GROUP="${RESOURCE_GROUP:-rg-mlops-taller}"
WORKSPACE="${WORKSPACE:-mlw-mlops-taller}"
MODEL_NAME="${MODEL_NAME:-sentimiento-local}"
CANDIDATE_VERSION="${CANDIDATE_VERSION:-2}"
BASELINE_VERSION="${BASELINE_VERSION:-1}"

job_name="$(
  az ml job create --file jobs/evaluar.yml \
    --set inputs.candidate.path="azureml:$MODEL_NAME:$CANDIDATE_VERSION" \
    --set inputs.baseline.path="azureml:$MODEL_NAME:$BASELINE_VERSION" \
    --resource-group "$RESOURCE_GROUP" \
    --workspace-name "$WORKSPACE" \
    --query name \
    --output tsv
)"

az ml job show --name "$job_name" \
  --resource-group "$RESOURCE_GROUP" \
  --workspace-name "$WORKSPACE" \
  --query "{name:name,status:status,studio:services.Studio.endpoint}" \
  --output json

az ml job stream --name "$job_name" \
  --resource-group "$RESOURCE_GROUP" \
  --workspace-name "$WORKSPACE"

status="$(az ml job show --name "$job_name" \
  --resource-group "$RESOURCE_GROUP" --workspace-name "$WORKSPACE" \
  --query status -o tsv)"
echo "Job $job_name finished with status $status"
[[ "$status" == "Completed" ]]
