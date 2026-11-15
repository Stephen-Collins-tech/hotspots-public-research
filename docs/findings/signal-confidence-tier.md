# Signal confidence — a repo-level reliability label for the risk ranking

**Shipped as:** `signal_confidence` and `conventional_prefix_rate` in the JSON `summary`
output (hotspots 3.8.0) | **PR:** [hotspots#357](https://github.com/Stephen-Collins-tech/hotspots/pull/357)

## Claim

Some of the signal behind `file_risk_score` — specifically, the pattern that files touched
by a small, consistent set of people predict future fixes better than files with scattered,
rotating ownership — turns out to be more reliable on some repos than others. Repos with more
disciplined commit-message conventions (Conventional-Commits-style subject lines: `feat:`,
`fix(scope)!:`, and so on) tend to have a measurably more reliable version of that ownership
signal than repos without that habit. This is a real, population-level pattern on a sample of
general-purpose open-source repos, not a strong individual predictor — at least one repo in
the sample fell on the "less disciplined" side of the commit-convention split while still
having one of the most reliable ownership signals measured anywhere in the sample.

Rather than try to fold that pattern into the score itself — every attempt to do that, across
several related signals, failed to clear a noise floor on a fairly-designed sample — hotspots
3.8.0 ships it as a separate, descriptive label: `signal_confidence` (`"low"` or `"high"`),
plus the raw `conventional_prefix_rate` it was derived from, so a user can check the label
against their own repo's `git log` rather than take it on faith.

## Method

**What's publicly reproducible.** `conventional_prefix_rate` itself is a simple, fully public
computation: take the last 500 commits reachable from `HEAD` (`git log HEAD -n 500 --format=%s`),
count how many subject lines match a Conventional-Commits-style prefix
(`^(feat|fix|chore|docs|style|refactor|perf|test|build|ci|revert)(\([^)]*\))?!?:\s`,
case-insensitive), and divide by the total. Below 20 total commits, the computation returns
nothing rather than a noisy rate. The `"high"` label fires at `conventional_prefix_rate >= 0.1`;
anything else, including the under-20-commit case, is `"low"`. Anyone can run the same `git log`
command and regex by hand and reproduce the exact number hotspots reports.

**What isn't.** The claim that this rate predicts ownership-signal reliability was established
by joining each repo's `conventional_prefix_rate` against how strongly its ownership-concentration
signal actually correlated with later bug-fix commits, across roughly 100 general-purpose
open-source repos. That correlation measurement depends on a private bug-fix-commit labeling
pipeline (the same kind of commit-message-based fix heuristic used elsewhere in this research
line, applied at scale), which is not part of this public repo. So the calibration claim itself
— "higher commit-message hygiene goes with a more reliable ownership signal" — can't be
independently rerun from this repo alone; only the input half (`conventional_prefix_rate`) can.

Before shipping, the design went through several checks against this research program's own
rigor requirements for anything new being proposed as a ranking input, run before the brief was
written:

- **Stability under resampling.** A three-way Low/Medium/High split was tried first and failed
  a 50/50 split-half stability check (the middle bin was too small and noisy). Collapsing to a
  two-way Low/High split at the `0.1` threshold passed 20/20 random split-half trials.
- **Direction holds across time windows.** The same calibration was re-checked at 6-month,
  1-year, and 2-year trailing windows; the relationship held the same sign and stayed significant
  (after correcting for testing multiple windows) in every window.
- **Not just a proxy for language.** Splitting the sample into TypeScript/JavaScript repos versus
  everyone else, the pattern held in both halves — ruling out "this is secretly detecting a
  language, not a habit."
- **Not sensitive to the exact cut point.** Sweeping the threshold across a wide range of
  percentiles of the observed distribution, the direction of the effect never flipped.

## What this does and does not show

- **It's a hint, not a certification.** The calibration is real in aggregate — repos with the
  habit have a measurably more reliable signal on average — but it is not precise at the level
  of any one repo. At least one repo in the evaluation sample landed on the "low" side by commit
  convention while having one of the most reliable ownership signals measured in the whole set.
- **It doesn't touch the ranking.** `signal_confidence` and `conventional_prefix_rate` are pure
  additions to the JSON output. They don't change `file_risk_score`, any band, or the order files
  are ranked in.
- **It's recomputed every run, never cached.** Commit-message conventions are something a team
  adopts partway through a project's life, not a fixed trait — a stale value would be most wrong
  on exactly the repos where the habit is newest.
- **One field, by design.** Three other commit/process characteristics showed the same kind of
  calibration pattern in the underlying research (and one of them runs in the *opposite*
  direction — less of it means more reliable, not more), but only `conventional_prefix_rate`
  shipped. Combining several such characteristics into one composite label was found to plausibly
  help further, but not by a margin that cleared this program's own bar for "proven," so it
  stayed out of this release.

## Reproducibility: Partial

The field itself (`conventional_prefix_rate` → `signal_confidence`) is fully reproducible: run
`git log HEAD -n 500 --format=%s` on any repo, apply the regex above, and compare to the
`0.1` threshold. What is not independently reproducible from this public repo is the original
calibration claim — that the rate predicts ownership-signal reliability — since that measurement
depended on a private, large-sample bug-fix-commit labeling pipeline. Treat the shipped field as
a checkable number with a documented, externally-validated-but-not-independently-rerunnable
reason for existing, not as a black box.
