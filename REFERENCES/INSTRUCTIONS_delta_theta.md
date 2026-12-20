# Task brief: lavaan vs. Mplus, raw vs. summary data, delta vs. theta

## Purpose

Compare parameter estimates and fit statistics for one model across three routes: Mplus, lavaan with raw data, and lavaan with summary data only. Run each route under the delta and the theta parameterization. The aim is a clean comparison table, not a new analysis. This work supports a manuscript that argues synthetic data are more general than summary-data sharing.

## Rules for Claude

1. Do not open, read, upload, or query data files (`u1u4.dat`, `*.rds`, `*.csv` holding data). You may read code, Mplus `.inp` and `.out` files, R console output that Rich pastes, and the comparison tables.
2. Rich runs all R and Mplus code. Write or edit code, then stop and let him run it.
3. Ask before changing the model, the estimator, or the identification. The comparison only works if all runs fit the same model.
4. Write plainly. No em dashes. Explain any technical term the first time you use it.
5. When you state a fact about lavaan or Mplus behavior, say where it comes from (documentation, an author post, or your own reasoning). Flag your own reasoning as yours.

## The model

- Four binary items, `u1` to `u4`, one factor `f`.
- Estimator: WLSMV (diagonally weighted least squares with robust standard errors and a scaled-and-shifted chi-square).
- Identification: factor variance fixed at 1, all four loadings free (`std.lv = TRUE` in lavaan).
- N = 500, complete data. Simulated in the R script with seed 20261219.
- Degrees of freedom: 10 sample statistics (6 tetrachoric correlations + 4 thresholds) minus 8 free parameters (4 loadings + 4 thresholds) = 2. Every run must report df = 2. If not, the runs fit different models.

## Files

- `compare_delta_theta.R`: simulates the data, writes `u1u4.dat` for Mplus, fits lavaan raw and summary-data models under both parameterizations, and writes `compare_estimates.csv`, `compare_se.csv`, and `compare_fit.csv`.
- `u1u4.dat`: space-delimited, no header, columns `u1 u2 u3 u4`, coded 0/1.
- `u1u4_summary.rds`: saved summary statistics (tetrachorics, thresholds with a `th.idx` attribute, N, WLS.V, NACOV).
- To create: `u1u4_delta.inp` and `u1u4_theta.inp` (Mplus).

## Mplus inputs to write

Draft both inputs to match the lavaan model. Check each command against the Mplus User's Guide before Rich runs it, since this brief was not written from Mplus sources.

- `DATA: FILE = u1u4.dat;`
- `VARIABLE: NAMES = u1-u4; CATEGORICAL = u1-u4;`
- `ANALYSIS: ESTIMATOR = WLSMV; PARAMETERIZATION = DELTA;` (or `THETA`)
- `MODEL: f BY u1* u2-u4; f@1;`
- `OUTPUT: TECH1;` (lists which parameters are free and fixed, for checking against lavaan)

## What lavaan does (from the lavaan authors)

- Summary-data refit for categorical data needs all of: the tetrachoric matrix (`sample.cov`), thresholds (`sample.th`) with the `th.idx` attribute set, N, `WLS.V`, and `NACOV` (Gamma). Without `sample.th`, lavaan treats `sample.cov` as continuous. (Rosseel, 2018 and 2019; Jorgensen, 2020 and 2024, lavaan Google Group.)
- lavaan 0.7-3 and later also offer `lavH1(..., output = "lavMoments")`, which packages these pieces into one object that can be passed as `data=`. (lavaan 0.7 release notes.)
- Delta (the default) fixes the total variance of each latent response at 1. Theta fixes each residual variance at 1. The two usually give the same fit but different scales for loadings and thresholds. (Jorgensen and Rosseel, lavaan Google Group.)
- lavaan's default WLSMV test (`scaled.shifted`) should reproduce the Mplus chi-square very closely, but not necessarily exactly. (Rosseel, lavaan Google Group.)
- For categorical data, use `cfi.scaled`, `tli.scaled`, and `rmsea.scaled`. The `.robust` versions are NA for WLSMV, with a warning in lavaan 0.7-4. (Jorgensen, lavaan Google Group; lavaan 0.7 release notes.)
- No author source checks whether `parameterization = "theta"` works with the summary-data refit. Treat that run as a test, not a given.

## Expected results

1. The saved summary statistics are identical whether taken from the delta or the theta raw-data fit.
2. Within each parameterization, raw-data and summary-data lavaan runs give the same estimates, standard errors, and fit statistics.
3. Fit statistics are the same under delta and theta.
4. Theta estimates equal delta estimates divided by sqrt(1 - lambda^2) for that item. This is Claude's own derivation, not an author statement; the R script checks it in the `delta_to_theta` column.
5. Mplus and lavaan agree closely on estimates and the chi-square. SRMR may differ; no author source addresses this.

## What to produce

- One combined table with rows for each loading, threshold, and fit statistic, and columns: Mplus delta, lavaan raw delta, lavaan summary delta, Mplus theta, lavaan raw theta, lavaan summary theta.
- A short note listing every cell that differs beyond the third decimal place, with a likely reason for each, marked as confirmed or as a guess.
- If Rich asks, an R helper that reads the Mplus `.out` files (for example with MplusAutomation) and merges them with the lavaan CSV files. Ask before adding a package dependency.

## If something does not match

- Check df first. Then compare Mplus TECH1 with `lavInspect(fit, "free")` to see which parameters are free or fixed. (Rosseel advises this when df differ across programs.)
- Then check the lavaan version (`packageVersion("lavaan")`) and whether the summary-data run printed thresholds and a scaled test.
- Report the mismatch and the evidence. Do not change settings to force agreement without asking.
