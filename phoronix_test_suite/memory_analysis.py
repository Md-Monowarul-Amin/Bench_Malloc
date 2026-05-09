#!/usr/bin/env python3
"""
Phoronix Memory Usage Analysis
Compares per-test and global RSS between baseline and modified glibc runs.
Values in the XML <Value> field are comma-separated Megabytes samples.
"""

import xml.etree.ElementTree as ET
import os
import statistics

RESULTS_DIR = os.path.expanduser("~/.phoronix-test-suite/test-results")

PAIRS = [
    ("redisbaselinerss",     "redismodifiedrss",     "Redis"),
    ("apachebaselinerss",    "apachemodifiedrss",    "Apache"),
    ("nginxbaselinerss",     "nginxmodifiedrss",     "Nginx"),
    ("hackbenchbaselinerss", "hackbenchmodifiedrss",  "Hackbench"),
]

def parse_samples(value_str):
    """Parse comma-separated float samples from a <Value> field."""
    if not value_str or not value_str.strip():
        return []
    try:
        return [float(v) for v in value_str.split(",") if v.strip()]
    except ValueError:
        return []

def parse_result(xml_path):
    """
    Returns two dicts:
      per_test: { arguments_string -> [mb_samples] }
      global_mb: [mb_samples]   (the final memory.usage block)
    """
    tree = ET.parse(xml_path)
    root = tree.getroot()

    per_test = {}
    global_mb = []

    for result in root.findall("Result"):
        args  = (result.findtext("Arguments") or "").strip()
        scale = (result.findtext("Scale")     or "").strip()
        desc  = (result.findtext("Description") or "").strip()

        # Only care about Megabyte entries
        if scale != "Megabytes":
            continue

        entry = result.find("Data/Entry")
        if entry is None:
            continue

        value_str = entry.findtext("Value") or ""
        samples   = parse_samples(value_str)
        if not samples:
            continue

        # Global system monitor block (bottom of file)
        if args == "memory.usage":
            global_mb = samples
        # Per-test memory blocks have args like "Memory Usage -t set -c 50"
        elif args.startswith("Memory Usage"):
            # Clean up key: "Memory Usage -t set -c 50" -> "SET c=50"
            key = args.replace("Memory Usage ", "").strip()
            per_test[key] = samples

    return per_test, global_mb

def stats(samples):
    if not samples:
        return None
    return {
        "peak":   max(samples),
        "mean":   statistics.mean(samples),
        "median": statistics.median(samples),
        "min":    min(samples),
    }

def print_comparison(label, base_s, mod_s, indent="  "):
    b, m = stats(base_s), stats(mod_s)
    if not b or not m:
        print(f"{indent}  [no data]")
        return
    for metric in ["peak", "mean", "median"]:
        bv, mv = b[metric], m[metric]
        delta  = mv - bv
        pct    = (delta / bv * 100) if bv else 0
        arrow  = "▲" if delta > 0 else ("▼" if delta < 0 else "=")
        print(f"{indent}  {metric:<8} baseline={bv:>8.1f} MB   modified={mv:>8.1f} MB   "
              f"delta={delta:>+7.1f} MB  ({pct:>+6.2f}%) {arrow}")

# ── Main ──────────────────────────────────────────────────────────────────────

print("=" * 80)
print("  MEMORY OVERHEAD ANALYSIS: baseline glibc vs modified glibc")
print("=" * 80)

for base_name, mod_name, bench_label in PAIRS:
    base_xml = os.path.join(RESULTS_DIR, base_name, "composite.xml")
    mod_xml  = os.path.join(RESULTS_DIR, mod_name,  "composite.xml")

    print(f"\n{'─'*80}")
    print(f"  BENCHMARK: {bench_label}")
    print(f"{'─'*80}")

    if not os.path.exists(base_xml):
        print(f"  [!] Missing: {base_xml}")
        continue
    if not os.path.exists(mod_xml):
        print(f"  [!] Missing: {mod_xml}")
        continue

    base_per, base_global = parse_result(base_xml)
    mod_per,  mod_global  = parse_result(mod_xml)

    # ── Per-test breakdown ────────────────────────────────────────────────────
    all_keys = sorted(set(list(base_per.keys()) + list(mod_per.keys())))

    if all_keys:
        print(f"\n  Per-test Memory Usage:")
        print(f"  {'Config':<35} {'Metric':<8} {'Baseline':>10} {'Modified':>10} "
              f"{'Delta':>10} {'%':>8}")
        print(f"  {'-'*35} {'-'*8} {'-'*10} {'-'*10} {'-'*10} {'-'*8}")

        for key in all_keys:
            bs = base_per.get(key, [])
            ms = mod_per.get(key, [])
            b, m = stats(bs), stats(ms)
            if not b or not m:
                continue
            # Show peak and mean per row
            for metric in ["peak", "mean"]:
                bv, mv = b[metric], m[metric]
                delta  = mv - bv
                pct    = (delta / bv * 100) if bv else 0
                arrow  = "▲" if delta > 1 else ("▼" if delta < -1 else "≈")
                label_col = key if metric == "peak" else ""
                print(f"  {label_col:<35} {metric:<8} {bv:>10.1f} {mv:>10.1f} "
                      f"{delta:>+10.1f} {pct:>+7.2f}% {arrow}")

    # ── Global memory trace ───────────────────────────────────────────────────
    print(f"\n  Global System Memory (memory.usage monitor):")
    if base_global and mod_global:
        print_comparison(bench_label, base_global, mod_global)

        # Extra: overlay summary
        b_peak = max(base_global)
        m_peak = max(mod_global)
        print(f"\n  ► Peak RSS:  baseline={b_peak:.1f} MB   modified={m_peak:.1f} MB   "
              f"overhead={m_peak - b_peak:+.1f} MB ({(m_peak-b_peak)/b_peak*100:+.2f}%)")
    else:
        print("  [!] Global memory.usage data missing from one or both results.")

print(f"\n{'='*80}")
print("  SUMMARY TABLE (Peak RSS — global memory.usage monitor)")
print(f"{'='*80}")
print(f"  {'Benchmark':<12} {'Baseline Peak':>15} {'Modified Peak':>15} "
      f"{'Delta':>10} {'Overhead':>10}")
print(f"  {'-'*12} {'-'*15} {'-'*15} {'-'*10} {'-'*10}")

for base_name, mod_name, bench_label in PAIRS:
    base_xml = os.path.join(RESULTS_DIR, base_name, "composite.xml")
    mod_xml  = os.path.join(RESULTS_DIR, mod_name,  "composite.xml")
    if not os.path.exists(base_xml) or not os.path.exists(mod_xml):
        continue
    _, base_g = parse_result(base_xml)
    _, mod_g  = parse_result(mod_xml)
    if not base_g or not mod_g:
        print(f"  {bench_label:<12} [no global data]")
        continue
    bp, mp = max(base_g), max(mod_g)
    delta  = mp - bp
    pct    = (delta / bp * 100) if bp else 0
    arrow  = "▲ MORE" if delta > 5 else ("▼ LESS" if delta < -5 else "≈ SAME")
    print(f"  {bench_label:<12} {bp:>13.1f}MB {mp:>13.1f}MB {delta:>+9.1f}MB "
          f"{pct:>+8.2f}%  {arrow}")

print()
