# Staged render-profile comparison (not applied)

Use after #239 is verified and the render-profile diagnostic has been implemented and validated. Baseline: verified 0.6.10 ea3e25d75ec411d79327b87b1b9caf23cd3f955a. Candidate: verified 0.6.11 exact head once known. Compare with identical tests/render_profile.gd copied into two isolated worktrees, pinned Godot 4.3, same software adapter, viewport and command on the same runner. Keep separate HOME/XDG data directories and copy each JSON report immediately after completion; never overwrite saves or user preferences. Run baseline/candidate sequentially, ideally repeat in reverse order to expose runner variance. Do not claim a causal FPS improvement from one pair. This comparator validates all 12 unique scenario keys, 90 samples each, positive finite metrics, percentile ordering, FPS consistency and same adapter/renderer/resolution. No absolute FPS pass threshold and no gameplay changes. Save as tests/compare_render_profiles.py and run `python3 tests/compare_render_profiles.py baseline.json candidate.json --out render_comparison.json`. It has not yet been executed against real profiles.

```python
#!/usr/bin/env python3
"""Compare render profiles from identical benchmark matrices on the same host."""
import argparse
import json
import math
from pathlib import Path

METRICS = ("mean_ms", "p50_ms", "p95_ms", "mean_fps",
           "mean_draw_calls", "mean_primitives", "mean_objects")
EXPECTED = {(mode, view, quality)
            for mode in ("frozen", "live")
            for view in ("city_overview", "east_residential")
            for quality in range(3)}

def load_profile(path):
    data = json.loads(Path(path).read_text(encoding="utf-8"))
    rows = {}
    for row in data["samples"]:
        key = (row["mode"], row["view"], row["quality"])
        if key in rows or row["frames"] != 90:
            raise ValueError(f"{path}: duplicate or incomplete sample {key}")
        for metric in METRICS:
            value = row[metric]
            if not isinstance(value, (int, float)) or not math.isfinite(value) or value <= 0:
                raise ValueError(f"{path}: invalid {metric} in {key}")
        if row["p50_ms"] > row["p95_ms"]:
            raise ValueError(f"{path}: reversed percentiles in {key}")
        if not math.isclose(row["mean_fps"] * row["mean_ms"], 1000, rel_tol=0.001):
            raise ValueError(f"{path}: inconsistent FPS in {key}")
        rows[key] = row
    if set(rows) != EXPECTED:
        raise ValueError(f"{path}: incomplete or unexpected scenario matrix")
    return data, rows

def compare(before_path, after_path):
    before, base = load_profile(before_path)
    after, candidate = load_profile(after_path)
    for field in ("resolution", "renderer", "adapter", "adapter_api", "engine"):
        if not before.get(field) or before[field] != after.get(field):
            raise ValueError(f"Different or absent {field}; profiles are not comparable")
    comparisons = []
    for mode, view, quality in sorted(EXPECTED):
        key = (mode, view, quality)
        changes = {}
        for metric in METRICS:
            old, new = base[key][metric], candidate[key][metric]
            changes[metric] = {"before": old, "after": new,
                               "change_pct": round((new / old - 1) * 100, 3)}
        comparisons.append({"mode": mode, "view": view, "quality": quality,
                            "metrics": changes})
    return {"baseline_version": before["version"], "candidate_version": after["version"],
            "resolution": before["resolution"], "renderer": before["renderer"],
            "adapter": before["adapter"], "adapter_api": before["adapter_api"],
            "engine": before["engine"], "comparisons": comparisons,
            "note": "Descriptive comparison only; shared-runner FPS is not device FPS."}

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline")
    parser.add_argument("candidate")
    parser.add_argument("--out", default="render_comparison.json")
    args = parser.parse_args()
    result = compare(args.baseline, args.candidate)
    Path(args.out).write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print("mode / view / quality | FPS before -> after | p95 ms before -> after | draw calls before -> after")
    for row in result["comparisons"]:
        m = row["metrics"]
        print(f'{row["mode"]} / {row["view"]} / {row["quality"]} | '
              f'{m["mean_fps"]["before"]:.2f} -> {m["mean_fps"]["after"]:.2f} | '
              f'{m["p95_ms"]["before"]:.2f} -> {m["p95_ms"]["after"]:.2f} | '
              f'{m["mean_draw_calls"]["before"]:.1f} -> {m["mean_draw_calls"]["after"]:.1f}')
```
