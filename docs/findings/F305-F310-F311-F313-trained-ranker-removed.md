# F305/F310/F311/F313 — `hotspots train` removed: no trained model beat ranking by file size

**Removed in:** `hotspots` v6.0.0 | **PR:** [hotspots#428](https://github.com/Stephen-Collins-tech/hotspots/pull/428)
**Superseded:** [F07/F19/F22/F28](F07-F19-F22-F28-trained-ranker.md) (the original trained-ranker
finding this result retracts); the model-class-selection half of
[F61-F63](F61-F62-F63-cold-start.md) and the `train`-specific half of
[F08/F13/F24/F27/F38](F08-F13-F24-F27-F38-ranker-reliability.md)

## Claim

Across four separate tests — a per-repo RandomForest trained from scratch, a frozen model shared
across repos with no per-repo training, that same shared model fine-tuned on a repo's own history,
and a sweep of new candidate input signals — no trained model reliably ranked risky files or
functions better than the simplest possible baseline: how many lines a file or function holds.
Several configurations matched the baseline; none beat it by enough to justify the extra
complexity, the extra lines a user has to read to act on the ranking, or the training step itself.
`hotspots train` and the RandomForest/Ridge machinery behind it were removed rather than kept as
unproductive surface area.

## What was tested

**Per-repo training from scratch.** The original shipped feature: fit a RandomForest (or, when a
pre-flight linearity check said a plain model would do as well, a Ridge regression) on a single
repo's own structural metrics and fix-commit history, then rank by the fitted model's output. A
simple percentile-sum formula over the same inputs, with no training at all, matched or beat this
at the file level and read fewer lines per fix found.

**A frozen model, shared across repos, with no per-repo training.** Trained once on a pool of
repos, then applied unchanged to repos it had never seen. At the function level this measurably
beat the untrained activity-risk baseline, but the comparator it was beating had itself already
fallen below plain file size — so the win was against a weak baseline, not against the thing that
actually mattered. Measured directly against file size, the shared model showed only a marginal
edge and read more lines per fix found. At the file level, the shared model and file size tied.

**Fine-tuning the shared model on a repo's own history.** The natural next question: does letting
the frozen shared model specialize to one repo's own fix-commit history, rather than staying
generic, help? Tested on fresh repos with a pre-registered pass/fail bar in both directions
(does fine-tuning help, and separately, does it hurt): it did neither. The result landed inside the
pre-registered "no effect" zone on both checks, and the lines a user would need to read per fix
found were unchanged either way.

**New candidate signals.** A broader sweep asked whether features the shipped model didn't use yet
— commit-author identity, commit-message text, which files tend to change together, how old a
TODO comment is — would move the needle if added. Tested individually and all five together,
across 90 repos. None of the five passed the pre-registered improvement bar on its own; added
together, the combined gain was a small fraction of that bar. Feature engineering wasn't the
missing piece.

## Why removal, not a smaller model or a different feature set

The four results above span every axis that was still open after the original trained-ranker
finding shipped: per-repo vs. shared, trained-from-scratch vs. frozen vs. fine-tuned, and the
existing 9-feature set vs. five new candidate feature families. None of those axes produced a
model that beat plain file size while reading fewer lines per fix than the baseline it was
supposed to improve on. At that point the honest conclusion wasn't "try a sixth configuration" —
every configuration still open was a trained model of some kind, and the pattern held across all
of them — it was that a repo-specific trained ranker isn't earning the complexity it costs: a
separate training step, a persisted model file, a confirmation prompt on large repos, and a
feature-vector-versioning scheme to keep the model and the CLI's own metrics in sync. `hotspots
train`, the RandomForest/Ridge fitting code, the pre-flight regime screener that chose between
them, and the per-repo training-eligibility hint were all removed in the same change.

What stayed: the Gini-gated **cold-start** ranking (`hotspots analyze --cold-start`) is a
different, separately-validated feature — a label-free fallback for repos with too little history
to rank any other way — and was not affected by this removal; see [F61-F63](F61-F62-F63-cold-start.md).
The `--explain` risk-breakdown output also continues to work exactly as before: the feature
percentiles it reports never actually depended on a trained model being present, only on the same
structural metrics the ranker used to read.

## Caveats

- These are four separate, already-run tests, not one unified experiment — each had its own
  repo set, pre-registered pass bar, and margin, described individually in the private tracker.
  This page summarizes the conclusion they jointly support, not a single re-derivable number.
- All four tests measure against this project's own fix-commit labels, which aren't published.
  The removal itself — that the `train` subcommand, `RankerModel`, and their supporting code no
  longer exist in the shipped source — is directly verifiable by anyone; the specific pass/fail
  numbers behind the decision are not independently rerunnable without that labeling pipeline.
- "No trained model beat file size" is a claim about this project's specific inputs (a handful of
  structural and activity metrics, a modest per-repo RandomForest/Ridge, keyword-based fix-commit
  labels) — not a general claim that no model of any kind could ever improve on file-size ranking
  for this problem.

## Reproduce

Not reproducible as a live feature — `hotspots train` no longer exists. Confirm its removal
yourself against the public source:

```bash
grep -n "pub enum Commands" -A 20 hotspots-cli/src/main.rs   # only Analyze and Diff remain
```

**Reproducibility:** No — this is a removal; there is no feature left to exercise. The absence
itself is directly checkable against the public source.
