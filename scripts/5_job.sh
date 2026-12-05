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

# Azure ML rejects a job that uses the same model asset in two inputs
# ("The request is invalid"), so a version compared against itself runs alone.
if [[ "$CANDIDATE_VERSION" == "$BASELINE_VERSION" ]]; then
  job_args=(--file jobs/evaluar-solo.yml)
else
  job_args=(--file jobs/evaluar.yml
    --set inputs.baseline.path="azureml:$MODEL_NAME:$BASELINE_VERSION")
fi

job_name="$(
  az ml job create "${job_args[@]}" \
    --set inputs.candidate.path="azureml:$MODEL_NAME:$CANDIDATE_VERSION" \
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

# Poll instead of "az ml job stream": streaming reads the logs straight from
# storage and fails with "Signature did not match" in this workspace.
JOB_TIMEOUT_MIN="${JOB_TIMEOUT_MIN:-60}"
deadline=$(( $(date +%s) + JOB_TIMEOUT_MIN * 60 ))
status=""
while true; do
  new_status="$(az ml job show --name "$job_name" \
    --resource-group "$RESOURCE_GROUP" --workspace-name "$WORKSPACE" \
    --query status -o tsv 2>/dev/null)"
  if [[ "$new_status" != "$status" ]]; then
    status="$new_status"
    echo "$(date -u +%H:%M:%S) $job_name: $status"
  fi
  case "$status" in
    Completed | Failed | Canceled | NotResponding) break ;;
  esac
  if (( $(date +%s) > deadline )); then
    echo "Timed out after $JOB_TIMEOUT_MIN minutes; the job keeps running in Azure ML." >&2
    exit 1
  fi
  sleep 30
done

# Print the gate verdict. A failed download does not change the result.
out_dir="$root/job-output/$job_name"
if az ml job download --name "$job_name" --output-name results \
  --download-path "$out_dir" \
  --resource-group "$RESOURCE_GROUP" --workspace-name "$WORKSPACE" >/dev/null 2>&1; then
  gate_file="$(find "$out_dir" -name gate.json 2>/dev/null | head -1 || true)"
  [[ -n "$gate_file" ]] && { echo "gate.json:"; cat "$gate_file"; echo; }
else
  echo "Could not download the job outputs; check them in Azure ML studio." >&2
fi

echo "Job $job_name finished with status $status"
[[ "$status" == "Completed" ]]
