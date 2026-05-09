#!/usr/bin/env python3
"""
Run this on your LOCAL machine (where Phoronix results live).
Outputs: benchmark_data.json  — upload this to Colab.

NORMALIZATION:
  Command used: compare-results-to-baseline <baseline=STOCK> <result=MODIFIED>
  Relative = modified / stock
    > 1.0 → modified glibc is FASTER than stock
    < 1.0 → modified glibc is SLOWER than stock
  No inversion needed — values are used directly.

Usage:
    python3 1_extract_data.py
"""

import xml.etree.ElementTree as ET
import os, json, statistics

RESULTS_DIR = os.path.expanduser("~/.phoronix-test-suite/test-results")

PAIRS = [
    # (stock/baseline_name,    modified_name,         label)
    ("apachebaselinerss",    "apachemodifiedrss",    "Apache"),
    ("nginxbaselinerss",     "nginxmodifiedrss",     "Nginx"),
    ("hackbenchbaselinerss", "hackbenchmodifiedrss", "Hackbench"),
    ("redisbaselinerss",     "redismodifiedrss",     "Redis"),
]

# Directly from: compare-results-to-baseline <stock> <modified>
# relative = modified/stock  →  >1.0 modified faster, <1.0 modified slower
PERF_DATA = {
    "Apache": {
        "configs":  ["c=4",   "c=20",  "c=100", "c=200", "c=500", "c=1000"],
        "relative": [0.984,    1.001,   1.003,   1.014,   1.009,   0.975],
    },
    "Nginx": {
        "configs":  ["c=20",  "c=100", "c=200", "c=500", "c=1000", "c=4000"],
        "relative": [1.029,    1.031,   1.019,   1.013,   1.015,    1.009],
    },
    "Hackbench": {
        "configs":  ["1p",   "1t",   "2p",   "2t",   "4p",   "4t",
                     "8p",   "8t",   "16p",  "16t",  "32p"],
        "relative": [0.788,  0.906,  0.884,  0.917,  0.939,  0.917,
                     0.929,  0.926,  0.880,  0.931,  0.931],
    },
    "Redis": {
        "configs":  ["SET-50", "SET-500", "SET-1000",
                     "GET-50", "GET-500", "GET-1000",
                     "LPOP-50","LPOP-500","LPOP-1000",
                     "SADD-50","SADD-500","SADD-1000"],
        "relative": [1.081, 1.075, 1.082,
                     1.084, 1.076, 1.062,
                     1.112, 1.103, 1.250,
                     1.132, 1.115, 1.112],
    },
}


def parse_samples(value_str):
    if not value_str or not value_str.strip():
        return []
    try:
        sep = "," if "," in value_str else ":"
        return [float(v) for v in value_str.split(sep) if v.strip()]
    except ValueError:
        return []


def mem_stats(samples):
    if not samples:
        return {}
    return {
        "peak":   max(samples),
        "mean":   round(statistics.mean(samples), 2),
        "median": round(statistics.median(samples), 2),
        "min":    min(samples),
    }


def parse_xml(xml_path):
    tree = ET.parse(xml_path)
    root = tree.getroot()
    per_test   = {}
    global_mem = []

    for result in root.findall("Result"):
        args  = (result.findtext("Arguments") or "").strip()
        scale = (result.findtext("Scale")     or "").strip()
        if scale != "Megabytes":
            continue
        entry = result.find("Data/Entry")
        if entry is None:
            continue
        samples = parse_samples(entry.findtext("Value") or "")
        if not samples:
            continue

        if args == "memory.usage":
            global_mem = samples
        elif args.startswith("Memory Usage"):
            key = args.replace("Memory Usage ", "").strip()
            per_test[key] = {**mem_stats(samples), "samples": samples}

    return per_test, global_mem


# ── Build output ───────────────────────────────────────────────────────────────

output = {
    "meta": {
        "normalization": (
            "relative = modified/stock  (baseline=stock in phoronix command). "
            ">1.0 → modified glibc is faster. <1.0 → modified glibc is slower. "
            "pct_vs_stock = (relative - 1) * 100."
        )
    },
    "performance": {},
    "memory":      {},
}

print("── Performance ──────────────────────────────────────────")
for bench, data in PERF_DATA.items():
    relative = data["relative"]
    pct      = [round((r - 1.0) * 100, 2) for r in relative]
    avg_pct  = round(sum(pct) / len(pct), 2)
    output["performance"][bench] = {
        "configs":    data["configs"],
        "relative":   relative,   # modified/stock, direct from phoronix
        "pct_vs_stock": pct,      # % change vs stock (+= faster, -= slower)
    }
    print(f"  {bench:12s}: {len(relative)} configs | avg vs stock: {avg_pct:+.2f}%")

print("\n── Memory ───────────────────────────────────────────────")
for base_name, mod_name, label in PAIRS:
    base_xml = os.path.join(RESULTS_DIR, base_name, "composite.xml")
    mod_xml  = os.path.join(RESULTS_DIR, mod_name,  "composite.xml")

    missing = [p for p in [base_xml, mod_xml] if not os.path.exists(p)]
    if missing:
        print(f"  [!] {label}: missing → {missing}")
        continue

    base_per, base_global = parse_xml(base_xml)
    mod_per,  mod_global  = parse_xml(mod_xml)

    all_keys = sorted(set(list(base_per.keys()) + list(mod_per.keys())))

    per_test_out = {}
    for key in all_keys:
        b  = {k: v for k, v in base_per.get(key, {}).items() if k != "samples"}
        m  = {k: v for k, v in mod_per.get(key,  {}).items() if k != "samples"}
        dp = round(m.get("peak", 0) - b.get("peak", 0), 2)
        dm = round(m.get("mean", 0) - b.get("mean", 0), 2)
        per_test_out[key] = {
            "baseline":   b,
            "modified":   m,
            "delta_peak": dp,
            "delta_mean": dm,
            "pct_peak":   round(dp / b["peak"] * 100, 2) if b.get("peak") else None,
            "pct_mean":   round(dm / b["mean"] * 100, 2) if b.get("mean") else None,
        }

    gb  = mem_stats(base_global)
    gm  = mem_stats(mod_global)
    gdp = round(gm.get("peak", 0) - gb.get("peak", 0), 2)
    gdm = round(gm.get("mean", 0) - gb.get("mean", 0), 2)

    output["memory"][label] = {
        "global": {
            "baseline":         gb,
            "modified":         gm,
            "delta_peak_mb":    gdp,
            "delta_mean_mb":    gdm,
            "pct_peak":   round(gdp / gb["peak"] * 100, 2) if gb.get("peak") else None,
            "pct_mean":   round(gdm / gb["mean"] * 100, 2) if gb.get("mean") else None,
            "baseline_samples": base_global,
            "modified_samples": mod_global,
        },
        "per_test": per_test_out,
    }
    pct_peak = output["memory"][label]["global"]["pct_peak"]
    print(f"  {label:12s}: {len(all_keys)} per-test configs | "
          f"global samples base={len(base_global)} mod={len(mod_global)} | "
          f"peak delta={gdp:+.0f} MB ({pct_peak:+.1f}%)")

out_path = "benchmark_data.json"
with open(out_path, "w") as f:
    json.dump(output, f, indent=2)

print(f"\n[✓] Saved: {out_path}  ({os.path.getsize(out_path) // 1024} KB)")
print("     Upload benchmark_data.json to Colab → run 2_visualize_colab.py")
