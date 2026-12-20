# Findings index

Every row here corresponds to a `promoted` row in the private research repo's promotion
tracker. See [`../promotion-policy.md`](../promotion-policy.md) for what makes a finding
eligible to appear here at all.

| ID | Title | Shipped as | hotspots PR | Reproducible |
|---|---|---|---|---|
| [F05](F05-independence-hypothesis.md) | Independence hypothesis | `hotspots analyze --axes` | [#162](https://github.com/Stephen-Collins-tech/hotspots/pull/162) | Yes |
| [F37-F39](F37-F39-directed-coupling.md) | Directed, recency-windowed coupling | `directed_coupling` trainer feature | [#85](https://github.com/Stephen-Collins-tech/hotspots/pull/85) | Yes |
| [F41](F41-c-language-support.md) | C language validation | tree-sitter-c parser | [#86](https://github.com/Stephen-Collins-tech/hotspots/pull/86) | Yes |
| [F54](F54-bug-commits-temporal-holdout.md) | Bug-commits temporal holdout | shipped at model_version 3, **removed** at model_version 6 (F168, ratchet effect) | REQ-002 / [#182](https://github.com/Stephen-Collins-tech/hotspots/pull/182) | No — feature no longer exists |
| [F55-explain](F55-explain-ranker.md) | Ranker score + explanation layer | `hotspots analyze --explain` | [#115](https://github.com/Stephen-Collins-tech/hotspots/pull/115) | Yes |
| [F07-F19-F22-F28](F07-F19-F22-F28-trained-ranker.md) | Trained tabular ranker (RandomForest) | shipped as `hotspots train`, **removed in v6.0.0** (F305/F310/F311/F313) | [#79](https://github.com/Stephen-Collins-tech/hotspots/pull/79) / [#428](https://github.com/Stephen-Collins-tech/hotspots/pull/428) | No — feature no longer exists |
| [F93](F93-osv-formula-refit.md) | OSV/CVE ground-truth formula refit | burst term weighting in `scoring.rs` | — | No |
| [F98](F98-cold-start-anomaly-score.md) | Low-label-density cold-start screener | IsolationForest screener | — | No |
| [F170](F170-risk-score-calibration.md) | File/module risk score calibration | `aggregates.rs` weights | [#213](https://github.com/Stephen-Collins-tech/hotspots/pull/213) | No |
| [F194](F194-risk-score-candidate-recall.md) | Risk-score ranking as a candidate filter | `file_risk_score` ranking, `aggregates.rs` | [#213](https://github.com/Stephen-Collins-tech/hotspots/pull/213) | Yes |
| [F206-F208-F209](F206-F208-F209-churn-blend.md) | Blending `file_risk_score` with true churn | opt-in `hotspots analyze --blend-churn` (**removed in 3.0**), 180-day churn window | [#295](https://github.com/Stephen-Collins-tech/hotspots/pull/295), [#323](https://github.com/Stephen-Collins-tech/hotspots/pull/323) | Yes (for the original result; the later re-check is Partial) |
| [F160 / F241](activity-risk-formula.md) | What the activity risk score is built from | `activity_risk` formula version 3 | [#323](https://github.com/Stephen-Collins-tech/hotspots/pull/323) | Partial |
| [Quadrant → tier](quadrant-replaced-by-activity-tier.md) | Quadrant replaced by an activity tier | `tier` in snapshot schema 6 | [#323](https://github.com/Stephen-Collins-tech/hotspots/pull/323) | Partial |
| [F159 / F161](pr-risk-score-removed.md) | PR risk score removed; changed lines in touched functions instead | `fn_changed_lines` in `hotspots diff` | [#323](https://github.com/Stephen-Collins-tech/hotspots/pull/323) | Partial |
| [F105](rapid-growth-removed.md) | `rapid-growth` policy removed (redundant) | policy engine | [#323](https://github.com/Stephen-Collins-tech/hotspots/pull/323) | Partial |
| [F183](ownership-risk-bands.md) | `ownership_risk` and its low/medium/high band | `hotspots coordinate` | [#323](https://github.com/Stephen-Collins-tech/hotspots/pull/323) | Partial |
| [F244](F244-cpp-score-validation.md) | Does the activity risk score work on C++? | C++ support; score checked and caveat removed | [#335](https://github.com/Stephen-Collins-tech/hotspots/pull/335), [#340](https://github.com/Stephen-Collins-tech/hotspots/pull/340) | Partial |
| [F257-F262](F257-F262-top-decile-flag.md) | `file_risk_score`'s top decile within a diff is a real, cutoff-robust, out-of-sample-replicated signal | `file_risk_top_decile` flag on `hotspots diff` | [#353](https://github.com/Stephen-Collins-tech/hotspots/pull/353) | Yes |
| [F167-F168](F167-F168-live-score-honesty.md) | Two terms removed from the live score: one dead weight, one hidden ratchet bug | `depth_score` zeroed in `scoring.rs`; `convention_bug_fix_count` dropped from the trained ranker | — (commits `be7d5f2`, `43dd62c` on `main`) | Partial |
| [F146-F155](F146-F155-ownership-concentration.md) | Ownership concentration directly predicts coordination friction; `concentrated` ships, `diffuse` is blocked on an identity bug | `knowledge_mode` field + `serialize`→`parallel_safe` downgrade, `hotspots coordinate` | [#195](https://github.com/Stephen-Collins-tech/hotspots/pull/195), [#200](https://github.com/Stephen-Collins-tech/hotspots/pull/200) | Yes |
| [F08-F13-F24-F27-F38](F08-F13-F24-F27-F38-ranker-reliability.md) | Making the trained ranker fail safely instead of failing silently | `hotspots train --screen`/`--eval`; suppression gate in `hotspots analyze`; directed-coupling reliability screener | [#91](https://github.com/Stephen-Collins-tech/hotspots/pull/91), [#79](https://github.com/Stephen-Collins-tech/hotspots/pull/79), [#85](https://github.com/Stephen-Collins-tech/hotspots/pull/85) | Partial |
| [F61-F62-F63](F61-F62-F63-cold-start.md) | Picking the right model class, and a fallback ranker, for low-history repos | `hotspots train` model-class selection; Gini-gated cold-start ranking | [#114](https://github.com/Stephen-Collins-tech/hotspots/pull/114), [#123](https://github.com/Stephen-Collins-tech/hotspots/pull/123) | Partial |
| [Signal confidence](signal-confidence-tier.md) | A repo-level reliability label for the risk ranking | `signal_confidence` / `conventional_prefix_rate` in `summary` | [#357](https://github.com/Stephen-Collins-tech/hotspots/pull/357) | Partial |
| [F319-F320](F319-F320-exposure-score.md) | A population-free "exposure" score, equivalent to the percentile ranking it replaced | `hotspots analyze --rank exposure`, then the default ranking signal | [#424](https://github.com/Stephen-Collins-tech/hotspots/pull/424) | Partial |
| [F305-F310-F311-F313](F305-F310-F311-F313-trained-ranker-removed.md) | `hotspots train` removed: no trained model beat ranking by file size | removal of `hotspots train` and its RandomForest/Ridge machinery | [#428](https://github.com/Stephen-Collins-tech/hotspots/pull/428) | No — this is a removal |

More promoted findings exist in the private tracker (F31, F122) and will be added here as
they're rewritten. This index only lists findings that have been written up so far — absence
from this table doesn't mean a finding was rejected, just that it hasn't been promoted to
this public repo yet.
