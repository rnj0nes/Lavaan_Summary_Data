# Reproducibility duplicaducibility

Refitting a lavaan WLSMV model from its own summary statistics.

This repository holds the code and text for a blog post. The rendered post is `REPORTS/Summary_Data_blog_2026-12-20.html`, a self-contained HTML file (download it to view it, since GitHub shows HTML as source).

## What the post is about

lavaan [(Rosseel, 2012)](https://doi.org/10.18637/jss.v048.i02) and Mplus fit limited-information least squares factor models for binary and ordinal items (WLSMV, the default estimator for categorical items in both programs) in 2 steps. Step one computes summary statistics from the raw data: the thresholds, the tetrachoric or polychoric correlations, and their sampling covariance matrix (which lavaan calls `NACOV`). Step two fits the model to those summary statistics, and the raw data are no longer needed. Mplus does not let a user split the 2 steps for categorical outcomes, because it accepts only a correlation matrix as summary data and needs the raw data to build the weight matrix behind the standard errors and the test statistic. lavaan does, and since version 0.7-3 1 call, `lavH1(fit, output = "lavMoments")`, returns everything step two needs in an object that can be passed back to `cfa()` as `data =`.

The example is a one-factor model (factor variance fixed at 1, all loadings free, 2 degrees of freedom) for 4 binary spelling items (*infidelity*, *panoramic*, *succumb*, and *girder*) answered by 659 undergraduates, from Thissen, Steinberg, and Wainer (1993, Table 4.1). The model is fit 3 ways (in Mplus; in lavaan from the raw data; in lavaan from the saved summary statistics alone) under both the delta and the theta parameterizations, and the estimates, standard errors, and fit statistics are compared.

The lavaan refit from summary statistics reproduced the raw-data fit exactly under both parameterizations (the largest absolute difference in estimates, standard errors, and fit statistics was 0). That result is expected, because step two never sees anything but the summary statistics, so the method and not the result is the subject of the post. Mplus and lavaan agreed to within 1.0e-4 on the estimates and 1.2e-4 on the standard errors, once every lavaan fit was given `information_bread = "expected"` (lavaan 0.7-3 changed the default for categorical data to the observed information, which moves its standard errors away from those of Mplus and of earlier lavaan versions). The TLI and SRMR differ between the programs by definition: current Mplus bounds the TLI at 1, and the 2 programs divide the same sum of squared correlation residuals by different counts (10 in lavaan, 14 in Mplus 8.1 and later). The post works through both differences with the numbers.

Splitting the steps has at least 2 uses. A person who holds the raw data can pass a model's inputs to a collaborator who cannot receive the records, and an analyst who fits a sequence of models to the same items (as in tests for differential item functioning or measurement invariance) can compute step one once and reuse it. The post makes no privacy claim for the saved statistics, since disclosure from them was not tested. A postscript notes that for a few binary items a table of response-pattern counts holds everything the raw file holds, which is how Thissen and colleagues published the spelling data.

## Running it

The driver is `R/Summary_Data/blog_Driver.R`. It renders `R/Summary_Data/blog_Control.qmd`, whose setup chunk sources `R/Summary_Data/010-Fit-models.R` to read the data, run Mplus and lavaan, and write the comparison tables to `RESULTS/`. It needs Quarto, Mplus on the PATH, and the R packages here, quarto, lavaan (0.7-3 or later), MplusAutomation, knitr, kableExtra, and mplush5 (GitHub `dougtommet/mplush5`). The post was rendered with R 4.6.1, lavaan 0.7.4, MplusAutomation 1.3, and Mplus 9.

```r
source(here::here("R", "Summary_Data", "blog_Driver.R"))
```

The data are not in this repository. The code reaches them through a key, `SOURCE_SPELLING`, which `R/Summary_Data/003-Data-paths.R` looks up in a paths file kept outside the project (`~/.agentkit/data_paths/Lavaan_Summary_Data.txt`, 1 `KEY=path` line per key, with `DERIVED`, `WORK`, `SHARE_DATA`, and `MPLUS` also required). The file it expects is a CSV with columns `infidelity`, `panoramic`, `succumb`, `girder`, and `women`; it can be rebuilt from the pattern counts in Thissen et al. (1993, Table 4.1) with the 1-line expansion in the postscript, after naming the item columns as above and adding `women` (1 for the counts in the women's column, 0 for the men's).

Some files used by the post are not in the repository. `FIGURES/` holds 2 images under copyright (a modified Norman Rockwell painting and Thissen et al.'s Table 4.1), and `REFERENCES/` lacks the PDF of Muthén (1983) and its extracted text. The control file references the Rockwell image directly, so remove or replace that block before rendering. In the Mplus output files under `R/MPLUS_OUTPUT/`, the local data path has been replaced with `<MPLUS>/`.

## Project layout

The project follows [AgentKit](https://github.com/rnj0nes/AgentKit), the layout and set of instructions I use when working with AI coding agents; the post was written with Claude Opus 5.5. `AGENTS.md`, `CLAUDE.md`, and `.github/` hold the agent instructions, and `RULES_AND_LOGS/` holds the coding rules, the session log, and a list of analytic decisions with their reasons. The rest:

- `R/Summary_Data/`: the driver, the control file, `010-Fit-models.R`, and the numbered helper scripts.
- `RESULTS/`: the comparison tables and the saved summary statistics (aggregate only).
- `R/MPLUS_OUTPUT/`: Mplus output for the delta and theta runs.
- `DATA_DICTIONARY/`: a description of the spelling data file, built without copying any values.
- `REPORTS/`: rendered posts, dated.
- `TEMPLATES/`: the letter.css stylesheet, the APA citation style, and Word reference documents.
- `bibliography.bib`: the references cited in the post.

## References

Muthén, B. (1983). Latent variable structural equation modeling with categorical data. *Journal of Econometrics, 22*(1-2), 43-65.

Rosseel, Y. (2012). lavaan: An R package for structural equation modeling. *Journal of Statistical Software, 48*(2), 1-36. https://doi.org/10.18637/jss.v048.i02

Thissen, D., Steinberg, L., & Wainer, H. (1993). Detection of differential item functioning using the parameters of item response models. In P. W. Holland & H. Wainer (Eds.), *Differential item functioning* (pp. 67-113). Lawrence Erlbaum Associates.
