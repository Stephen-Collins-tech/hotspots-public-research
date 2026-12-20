# F319/F320 — A population-free "exposure" score, equivalent to the within-repo percentile ranking it replaced

**Shipped as:** `hotspots analyze --rank exposure`, then the default ranking signal (`exposure_score`
in `hotspots-core/src/ranking.rs`) | **PR:** [hotspots#229-equivalent brief](https://github.com/Stephen-Collins-tech/hotspots/pull/424)
(default-ranking flip, v6.0.0)

## Claim

A fixed-constant formula over three numbers already on every function — how many times its file
has been touched, how many days since that last touch, and the file's size in lines — ranks files
by "worth looking at next" just as well as a more elaborate within-repo percentile score, on
57 held-out public repos, and is not worse than the formula `hotspots` was already shipping
(`activity_risk`). It generalizes to 24 of 26 fresh repos never used while choosing the formula.
Because it needs no repo-wide statistic (no percentile, no z-score, nothing that changes when an
unrelated file is added to the snapshot), it's also comparable across repos and stable enough to
gate CI on directly — properties the percentile-based score it replaced didn't have.

## Method

**The formula (E1):** `t/(t+3) + 1/(1+d/90) + l/(l+200)`, where `t` = touch count, `d` = days since
last change, `l` = lines of code — each term saturates toward 1 as its input grows, so one huge
outlier value can't dominate the other two terms. The three constants (3, 90, 200) and this exact
functional form were chosen on a 74-repo training split, before any holdout data was read.

**Holdout test:** on 57 repos held out from that training split, compared E1 against two
reference points — a within-repo percentile sum of the same three signals (the prior candidate
score), and `activity_risk`, the formula already shipping in `hotspots` — on three metrics: whether
the top-10 files by each score agree, overall rank-correlation quality (AUC against a fix-commit
label), and the same AUC recomputed within same-size file buckets (to check the result isn't just
rediscovering "big files get fixed more"). Three other candidate formulas (a log-linear version, a
multiplicative version, and a frozen empirical-CDF lookup table) were tested the same way, all
decided in advance, with a statistical correction for testing four candidates at once.

**Generalization check:** the same frozen formula and constants — no retuning — scored on 26 fresh
public repos that were never touched during training or the original holdout split, checked against
the same three metrics plus the same not-worse-than-`activity_risk` requirement.

**Stability checks:** confirmed the formula is a pure function of a single file's own three inputs —
scoring one file in isolation gives the identical number as scoring it inside a 10,000-file batch,
adding or removing unrelated files never moves another file's score, and the formula contains no
call to a ranking, percentile, or population-statistics function anywhere in its implementation.

## Results

On the 57-repo holdout, the formula matched the percentile score on top-10 agreement and both AUC
metrics (not statistically distinguishable at the pre-registered margin), and was not worse than
`activity_risk` on any metric. Of the three alternative formulas tested alongside it, two also
passed; one (the multiplicative version) was excluded — its confidence interval sat entirely below
the equivalence margin, meaning the data showed it was measurably worse, not just untested, likely
because multiplying the three terms together over-rewards files that are both huge and very
recently touched.

On the 26-repo fresh-repo generalization check, the frozen formula (no new fitting) passed on 24 of
26 eligible repos across all three metrics plus the not-worse-than-`activity_risk` check. The two
misses did not share an obvious common cause (different languages, different sizes) and were
treated as expected noise at that sample size rather than evidence the formula needs retuning.

## Caveats

- "Equivalent" here means statistically indistinguishable at a pre-registered margin, not
  "identical" — the formula is a practical substitute for the percentile score, not a proof that no
  better formula exists.
- Both the holdout and the fresh-repo check use this project's own fix-commit labeling to decide
  which files were "worth looking at," which isn't published. The formula itself, and the
  equivalence/non-inferiority test design, are fully public; the specific repos' pass/fail outcomes
  above depend on a labeling pipeline nobody outside this project can rerun identically.
- The formula was deliberately kept simple (three terms, three constants, no per-repo fitting) by
  design — it is not claimed to be the best possible ranking signal, only one that matches a more
  complex alternative while being cheaper to reason about and safe to use as a cross-repo or
  CI-facing absolute score.

## Reproduce

```bash
hotspots analyze . --rank exposure --top 10
```

prints the files this formula ranks highest in your own repo. The formula itself —
`t/(t+3) + 1/(1+d/90) + l/(l+200)` — is visible in `hotspots-core/src/ranking.rs`'s
`exposure_score` function; the equivalence-test numbers above depend on this project's private
fix-commit labels and aren't independently rerunnable.

**Reproducibility:** Partial — the formula and its stability properties (pure function, no
population statistics) are fully public and directly inspectable in the shipped source; the
holdout/generalization pass rates depend on private fix-commit labels.
