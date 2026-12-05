#!/usr/bin/env python3
import argparse
import json
from pathlib import Path

from azure.ai.ml import MLClient
from azure.ai.ml.constants import AssetTypes
from azure.ai.ml.entities import Model
from azure.identity import DefaultAzureCredential
from huggingface_hub import snapshot_download


def parse_args():
    parser = argparse.ArgumentParser()
    parser.add_argument("--subscription-id", required=True)
    parser.add_argument("--resource-group", required=True)
    parser.add_argument("--workspace", required=True)
    parser.add_argument("--repo-id", required=True)
    parser.add_argument("--revision", required=True)
    parser.add_argument("--model-name", required=True)
    parser.add_argument("--model-version", required=True)
    parser.add_argument(
        "--local-dir",
        required=True,
        help="Directory used only for this model download.",
    )
    return parser.parse_args()


def main():
    args = parse_args()
    model_path = Path(
        snapshot_download(
            repo_id=args.repo_id,
            revision=args.revision,
            local_dir=args.local_dir,
            ignore_patterns=["tf_model.h5", "onnx/*", "rust_model.ot", "flax_model.msgpack"],
        )
    )

    config = json.loads((model_path / "config.json").read_text())
    labels = {str(value).lower() for value in config.get("id2label", {}).values()}
    expected = {"negative", "neutral", "positive"}
    if labels != expected:
        raise ValueError(f"Expected labels {sorted(expected)}, got {sorted(labels)}")

    client = MLClient(
        DefaultAzureCredential(),
        args.subscription_id,
        args.resource_group,
        args.workspace,
    )
    model = client.models.create_or_update(
        Model(
            name=args.model_name,
            version=args.model_version,
            path=str(model_path),
            type=AssetTypes.CUSTOM_MODEL,
            description=f"{args.repo_id} at immutable revision {args.revision}",
            tags={"repo_id": args.repo_id, "revision": args.revision},
        )
    )
    print(f"Registered {model.name}:{model.version}")


if __name__ == "__main__":
    main()
