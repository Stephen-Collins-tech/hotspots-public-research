# F07/F19/F22/F28 — Trained tabular ranker (shipped, then later removed)

**Shipped as:** `hotspots train` (RandomForest, Rust via `linfa`) | **PR:** [hotspots#79](https://github.com/Stephen-Collins-tech/hotspots/pull/79)
**Later removed:** `hotspots` v6.0.0, per [F305/F310/F311/F313](F305-F310-F311-F313-trained-ranker-removed.md)
([hotspots#428](https://github.com/Stephen-Collins-tech/hotspots/pull/428)) — see below

## What actually happened (read this before citing F07/F19/F22/F28 as current)

No trained model — per-repo from scratch, a frozen model shared across repos, or that shared
model fine-tuned per repo — reliably beat ranking by plain file size across four later tests, each
costing more lines read per fix found than the baseline it was supposed to improve on.
`hotspots train` and the RandomForest/Ridge code below were removed entirely in v6.0.0; see
[F305/F310/F311/F313](F305-F310-F311-F313-trained-ranker-removed.md) for the full retraction. The
original claim below is kept for the record, not as current behavior.

## Claim (original)

A trained tabular ranker (originally validated against XGBoost in Python) beats the
hand-written `hotspots_score` formula on 7 of 9 repos tested. A Rust reimplementation
using `linfa`'s RandomForest matches the Python/XGBoost prototype's ranking quality
(no fidelity loss from the production reimplementation).

## What shipped (and was later removed)

`hotspots train` fit a 9-feature RandomForest (200 trees, depth 6) per-repo on your own
git history and bug-fix-commit labels, producing `model_version=6` artifacts. Feature set:
`lrs, cc, nd, loc, fo, fan_in, total_churn, authors_90d, directed_coupling`
(`hotspots-core/src/trainer.rs::FEATURE_NAMES` — see [F54](F54-bug-commits-temporal-holdout.md)
for a feature that was in this list and later removed). The command, the RandomForest/Ridge
fitting code, and the persisted `ranker.json` model format no longer exist as of v6.0.0.

## Reproducibility: no (feature removed)

Not reproducible as a live feature — `hotspots train` no longer exists. The original "beats
`hotspots_score` on 7/9 repos" comparison was never independently reproducible either way: it
required labeled bug-commit ground truth across a specific 9+ repo corpus assembled and labeled
in the private research repo, which isn't published (labeling methodology itself has its own
findings — F31 and its sequence — about leakage and label quality that are not simple to redo
correctly).

## Reproduce

```bash
scripts/findings/F07-F19-F22-F28.sh /path/to/a/local/clone/of/hotspots
```

confirms the removal against the public `hotspots-cli` source rather than running anything, since
there's no live feature left to exercise.
