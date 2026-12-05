#!/usr/bin/env python3
import argparse
import json
import time
from pathlib import Path

import numpy as np
import pandas as pd
import yaml
from sklearn.metrics import f1_score, recall_score
from transformers import AutoTokenizer, pipeline

CONFIG = yaml.safe_load((Path(__file__).with_name("evals.yml")).read_text())
THRESHOLDS = CONFIG["thresholds"]
F1_MIN = THRESHOLDS["f1_macro_min"]
RECALL_MIN = THRESHOLDS["recall_per_class_min"]
MAX_SUBGROUP_REGRESSION = THRESHOLDS["max_subgroup_regression"]
MAX_P95_MS = THRESHOLDS["latency_p95_ms_max"]


def gate(candidate, baseline, latency_p95_ms):
    reasons = []

    if candidate["f1_macro"] < F1_MIN:
        reasons.append(f"F1 macro is below {F1_MIN:.2f}.")

    for label, recall in candidate["recall_by_class"].items():
        if recall < RECALL_MIN:
            reasons.append(f"Recall for '{label}' is below {RECALL_MIN:.2f}.")

    baseline_subgroups = baseline.get("f1_by_subgroup", {})
    for subgroup, f1 in candidate.get("f1_by_subgroup", {}).items():
        if subgroup in baseline_subgroups:
            regression = baseline_subgroups[subgroup] - f1
            if regression > MAX_SUBGROUP_REGRESSION:
                reasons.append(
                    f"F1 for subgroup '{subgroup}' regressed by {regression:.3f}."
                )

    if latency_p95_ms > MAX_P95_MS:
        reasons.append(f"P95 latency exceeds {MAX_P95_MS} ms.")

    return {"approved": not reasons, "reasons": reasons}


def parse_args():
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", required=True)
    parser.add_argument("--baseline-model")
    parser.add_argument("--data", required=True)
    parser.add_argument("--output-dir", required=True)
    return parser.parse_args()


def normalize_label(label):
    return str(label).lower().replace("label_", "")


def evaluate(model, data):
    # XLM-RoBERTa ships sentencepiece.bpe.model. The fast tokenizer tries to
    # parse that binary file as tiktoken and fails.
    tokenizer = AutoTokenizer.from_pretrained(model, use_fast=False)
    classifier = pipeline("text-classification", model=model, tokenizer=tokenizer)
    predictions = []
    latencies = []
    for text in data["text"]:
        started = time.perf_counter()
        result = classifier(text)[0]
        latencies.append((time.perf_counter() - started) * 1000)
        predictions.append(normalize_label(result["label"]))

    labels = ["negative", "neutral", "positive"]
    metrics = {
        "f1_macro": f1_score(data["label"], predictions, labels=labels, average="macro"),
        "recall_by_class": dict(
            zip(
                labels,
                recall_score(
                    data["label"],
                    predictions,
                    labels=labels,
                    average=None,
                    zero_division=0,
                ),
            )
        ),
        "f1_by_subgroup": {
            subgroup: f1_score(
                group["label"],
                [predictions[index] for index in group.index],
                labels=labels,
                average="macro",
                zero_division=0,
            )
            for subgroup, group in data.groupby("subgroup")
        },
    }
    return metrics, float(np.percentile(latencies, 95))


def main():
    args = parse_args()
    data = pd.read_csv(args.data)
    candidate, latency_p95_ms = evaluate(args.model, data)
    baseline = candidate
    if args.baseline_model:
        baseline, _ = evaluate(args.baseline_model, data)

    decision = gate(candidate, baseline, latency_p95_ms)
    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)
    (output_dir / "metrics.json").write_text(
        json.dumps({**candidate, "latency_p95_ms": latency_p95_ms}, indent=2)
    )
    (output_dir / "gate.json").write_text(json.dumps(decision, indent=2))

    summary = {
        "approved": decision["approved"],
        "reasons": decision["reasons"],
        "f1_macro": candidate["f1_macro"],
        "recall_by_class": candidate["recall_by_class"],
        "latency_p95_ms": latency_p95_ms,
    }
    print(json.dumps(summary, indent=2), flush=True)

    if not decision["approved"]:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
