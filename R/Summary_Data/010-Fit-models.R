# =============================================================================
# R/Summary_Data/010-Fit-models.R
#
# One-factor model for the 4 binary spelling items (Thissen et al., 1993),
# WLSMV, factor variance fixed at 1 and all loadings free. For each
# parameterization (delta, theta):
#   a. fit the model in Mplus from the raw data
#   b. fit the model in lavaan from the raw data
#   c. save the lavaan summary statistics and NACOV (a lavMoments object
#      from lavH1()) to RESULTS/
#   d. refit the model in lavaan from the saved summary statistics only
# then
#   e. compare loadings, thresholds, standard errors, and fit statistics.
#
# The ## ---- labels mark chunks that blog_Control.qmd displays with
# knitr::read_chunk(), so the post shows the code that actually ran.
#
# Prereq: set `analysis`, then source 000-Libraries.R and
# 001-Environment-settings.R (which provides data_path() and save_result()).
# Requirements: lavaan 0.7-3 or later (for lavH1 lavMoments), MplusAutomation, mplush5 (GitHub dougtommet/mplush5),
# and Mplus on the PATH.
# =============================================================================

for (pkg in c("lavaan", "MplusAutomation", "mplush5")) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop("Package '", pkg, "' is required. See 000-Libraries.R.", call. = FALSE)
  }
}
suppressPackageStartupMessages(library(lavaan))
if (packageVersion("lavaan") < "0.7.3") {
  stop("lavH1(output = \"lavMoments\") needs lavaan 0.7-3 or later.", call. = FALSE)
}

## ---- settings
items  <- c("infidelity", "panoramic", "succumb", "girder")
uvars  <- paste0("u", 1:4)                 # Mplus truncates names to 8 chars
params <- c("delta", "theta")
model  <- "f =~ u1 + u2 + u3 + u4"
run_id <- paste0(analysis, "_spelling")    # Mplus run folder inside MPLUS
mplus_dir <- data_path("MPLUS", run_id)
dir.create(mplus_dir, showWarnings = FALSE, recursive = TRUE)

## ---- read-data
spelling <- read.csv(data_path("SOURCE_SPELLING"))
sp <- spelling[, items]
names(sp) <- uvars
sp[] <- lapply(sp, as.integer)

## ---- mplus-fit
fit_mplus <- function(param) {
  stem <- paste0("spelling_", param)
  m <- MplusAutomation::mplusObject(
    TITLE    = paste0("Spelling, one factor, WLSMV, ", toupper(param), "\n",
                      "  ! u1=infidelity u2=panoramic u3=succumb u4=girder"),
    VARIABLE = "CATEGORICAL = u1-u4;",
    ANALYSIS = paste0("ESTIMATOR = WLSMV;\n",
                      "  PARAMETERIZATION = ", toupper(param), ";"),
    MODEL    = "f BY u1* u2 u3 u4;\n  f@1;",
    OUTPUT   = "SAMPSTAT TECH1;",
    SAVEDATA = paste0("H5RESULTS = ", stem, ".h5;"),
    rdata    = sp
  )
  inp <- file.path(mplus_dir, paste0(stem, ".inp"))
  MplusAutomation::mplusModeler(
    m,
    dataout      = file.path(mplus_dir, paste0(stem, ".dat")),
    modelout     = inp,
    run          = FALSE,
    writeData    = "always",
    hashfilename = FALSE
  )
  MplusAutomation::runModels(target = inp, logFile = NULL)
  h5 <- file.path(mplus_dir, paste0(stem, ".h5"))
  list(par = mplush5::mplus.print.model.results(h5),
       fit = mplush5::mplus.print.model.fit.information(h5))
}

## ---- lavaan-raw
# information_bread = "expected" gives the classic WLSMV standard errors
# (lavaan 0.7-2 and earlier, and Mplus). From 0.7-3 the default bread of the
# sandwich for categorical data is the observed information.
fit_raw <- function(param) {
  cfa(model, data = sp, ordered = uvars, std.lv = TRUE,
      estimator = "WLSMV", parameterization = param,
      information_bread = "expected")
}

## ---- save-summary
# lavH1() computes the unrestricted (H1) summary statistics that a fit of
# this model uses. output = "lavMoments" packages them as one object whose
# components are named after the lavaan arguments they feed: the tetrachoric
# correlations (sample_cov), the latent-response means (sample_mean, all 0),
# the thresholds with the th.idx attribute that maps each threshold to its
# item (sample_th), N (sample_nobs), the diagonal weight matrix used for
# estimation (wls_v), and N times the asymptotic covariance matrix of the
# sample statistics (nacov, also called Gamma), which drives the robust
# standard errors and the scaled-and-shifted test statistic. For categorical
# data wls_v and nacov are included by default.
moments <- function(fit) lavH1(fit, output = "lavMoments")

## ---- save-summary-manual
# The same pieces assembled by hand, for lavaan versions before 0.7-3.
# Pass these as sample.cov, sample.mean, sample.th, sample.nobs, WLS.V, and
# NACOV to cfa(). Used here only to check that both routes agree.
summary_stats_manual <- function(fit) {
  ss <- lavInspect(fit, "sampstat")
  th <- setNames(as.numeric(ss$th), names(ss$th))
  attr(th, "th.idx") <- lavInspect(fit, "th.idx")
  list(sample_cov  = unclass(ss$cov),
       sample_mean = setNames(as.numeric(ss$mean), names(ss$mean)),
       sample_th   = th,
       sample_nobs = lavInspect(fit, "nobs"),
       wls_v       = unclass(lavInspect(fit, "wls.v")),
       nacov       = unclass(lavInspect(fit, "gamma")))
}

## ---- lavaan-summary
fit_summary <- function(mom, param) {
  cfa(model, data = mom, std.lv = TRUE,
      estimator = "WLSMV", parameterization = param,
      information_bread = "expected")
}

## ---- loop
res <- list()
for (param in params) {
  mp  <- fit_mplus(param)                                     # a
  raw <- fit_raw(param)                                       # b
  ss_name <- paste0(analysis, "_spelling_summary_", param)    # c
  save_result(unclass(moments(raw)), ss_name)
  mom <- readRDS(here::here("RESULTS", paste0(ss_name, ".rds")))
  class(mom) <- c("lavMoments", "list")
  smr <- fit_summary(mom, param)                              # d
  res[[param]] <- list(mplus = mp, raw = raw, summary = smr, ss = mom,
                       manual = summary_stats_manual(raw))
}
mplus_return_out(run_id)

## ---- tidy-and-save

# ---- Tidy parameters into one long table ---------------------------------
item_of <- setNames(items, uvars)

lav_pars <- function(fit) {
  p <- parameterEstimates(fit)
  p <- p[p$op %in% c("=~", "|"), ]
  data.frame(type = ifelse(p$op == "=~", "Loading", "Threshold"),
             item = item_of[ifelse(p$op == "=~", p$rhs, p$lhs)],
             est = p$est, se = p$se, row.names = NULL)
}

mplus_pars <- function(E) {
  st <- tolower(trimws(E$Statement))
  is_load <- grepl("^f by u[0-9]+$", st)
  is_th   <- grepl("^u[0-9]+\\$1$", st)
  u <- sub("^f by ", "", sub("\\$1$", "", st))
  data.frame(type = ifelse(is_load, "Loading", "Threshold"),
             item = item_of[u],
             est = E$Estimate, se = E[["S.E."]],
             row.names = NULL)[is_load | is_th, ]
}

par_long <- do.call(rbind, lapply(params, function(param) {
  r <- res[[param]]
  rbind(
    cbind(parameterization = param, source = "Mplus",
          mplus_pars(r$mplus$par)),
    cbind(parameterization = param, source = "lavaan raw",
          lav_pars(r$raw)),
    cbind(parameterization = param, source = "lavaan summary",
          lav_pars(r$summary))
  )
}))
rownames(par_long) <- NULL

# ---- Tidy fit statistics into one long table ------------------------------
fit_labels <- c(npar = "Free parameters", chisq = "Chi-square", df = "df",
                pvalue = "p", cfi = "CFI", tli = "TLI", rmsea = "RMSEA",
                srmr = "SRMR")

lav_fit <- function(fit) {
  fm <- fitMeasures(fit, c("npar", "chisq.scaled", "df.scaled",
                           "pvalue.scaled", "cfi.scaled", "tli.scaled",
                           "rmsea.scaled", "srmr"))
  setNames(as.numeric(fm), names(fit_labels))
}

mplus_fit <- function(F) {
  get <- function(d) {
    v <- F$value[trimws(F$description) == d]
    if (length(v)) v[1] else NA_real_
  }
  c(npar   = get("Number of Free Parameters"),
    chisq  = get("Chi-square : Value"),
    df     = get("Chi-square : Degrees of Freedom"),
    pvalue = get("Chi-square : P-Value"),
    cfi    = get("CFI"),
    tli    = get("TLI"),
    rmsea  = get("RMSEA : Estimate"),
    srmr   = get("SRMR"))
}

fit_long <- do.call(rbind, lapply(params, function(param) {
  r <- res[[param]]
  vals <- list("Mplus" = mplus_fit(r$mplus$fit),
               "lavaan raw" = lav_fit(r$raw),
               "lavaan summary" = lav_fit(r$summary))
  do.call(rbind, lapply(names(vals), function(src) {
    data.frame(parameterization = param, source = src,
               measure = names(fit_labels), label = unname(fit_labels),
               value = unname(vals[[src]][names(fit_labels)]))
  }))
}))

# Every run must fit the same model: 8 free parameters and df = 2.
chk <- fit_long[fit_long$measure %in% c("npar", "df"), ]
if (any(chk$value[chk$measure == "npar"] != 8) ||
    any(chk$value[chk$measure == "df"] != 2)) {
  warning("Not every run reports 8 free parameters and df = 2. ",
          "The runs may not fit the same model.", call. = FALSE)
}

# ---- Agreement checks ------------------------------------------------------
# Summary statistics do not depend on the parameterization.
ss_same <- mapply(function(a, b) isTRUE(all.equal(a, b)),
                  unclass(res$delta$ss), unclass(res$theta$ss))

# The lavMoments object and the hand-built pieces hold the same numbers.
manual_same <- unlist(lapply(params, function(param) {
  m <- res[[param]]$manual
  setNames(vapply(names(m), function(k) {
    isTRUE(all.equal(unclass(m[[k]]), unclass(res[[param]]$ss[[k]]),
                     check.attributes = FALSE))
  }, logical(1)), paste(param, names(m)))
}))

max_abs_diff <- function(a, b, what) {
  x <- par_long[par_long$source == a, ]
  y <- par_long[par_long$source == b, ]
  key_x <- paste(x$parameterization, x$type, x$item)
  key_y <- paste(y$parameterization, y$type, y$item)
  stopifnot(setequal(key_x, key_y))
  y <- y[match(key_x, key_y), ]
  max(abs(x[[what]] - y[[what]]))
}
max_abs_diff_fit <- function(a, b) {
  x <- fit_long[fit_long$source == a, ]
  y <- fit_long[fit_long$source == b, ]
  max(abs(x$value - y$value), na.rm = TRUE)
}

agreement <- data.frame(
  comparison = c("lavaan raw vs. lavaan summary",
                 "Mplus vs. lavaan raw"),
  estimates  = c(max_abs_diff("lavaan raw", "lavaan summary", "est"),
                 max_abs_diff("Mplus", "lavaan raw", "est")),
  std_errors = c(max_abs_diff("lavaan raw", "lavaan summary", "se"),
                 max_abs_diff("Mplus", "lavaan raw", "se")),
  fit        = c(max_abs_diff_fit("lavaan raw", "lavaan summary"),
                 max_abs_diff_fit("Mplus", "lavaan raw"))
)

# Delta-to-theta conversion. With the factor variance at 1, the residual
# variance of the latent response y*_j under delta is 1 - lambda_j^2, so
# theta-scale values equal delta-scale values divided by sqrt(1 - lambda_j^2).
# This is algebra, not a quoted lavaan or Mplus result; the check is empirical.
pd <- par_long[par_long$source == "lavaan raw" & par_long$parameterization == "delta", ]
pt <- par_long[par_long$source == "lavaan raw" & par_long$parameterization == "theta", ]
lam_d <- setNames(pd$est[pd$type == "Loading"], pd$item[pd$type == "Loading"])
conversion <- data.frame(
  type = pd$type, item = pd$item, delta = pd$est,
  delta_converted = pd$est / sqrt(1 - lam_d[pd$item]^2),
  theta = pt$est[match(paste(pd$type, pd$item), paste(pt$type, pt$item))],
  row.names = NULL
)

# ---- SRMR: same residuals, different counts --------------------------------
# Both programs average squared correlation residuals; they differ in how many
# elements they divide by. lavaan's default srmr for categorical data is
# srmr_bentler_nomean (lavaan source, lav_fit_measures.R): the lower triangle of
# the correlation matrix, diagonal included, p(p + 1)/2 elements. Mplus 8.1+
# adds a category-probability residual for every category of every item and
# drops the categorical diagonal: p(p + 3)/2 + sum(categories) - 2p elements
# (Asparouhov & Muthen, 2018, SRMR in Mplus, eq. 18). With 1 free threshold per
# binary item the probability residuals are 0, so they add to the count only.
# The counts are Claude's reading of these sources; the check below tests them.
implied_cor <- function(src, param) {
  x <- par_long[par_long$source == src & par_long$parameterization == param &
                  par_long$type == "Loading", ]
  l <- x$est[match(items, x$item)]
  if (param == "theta") l <- l / sqrt(1 + l^2)   # theta: y* variance 1 + l^2
  r <- tcrossprod(l)
  diag(r) <- 1
  r
}
p_items <- length(items)
n_cat   <- rep(2, p_items)                       # binary items
srmr_check <- do.call(rbind, lapply(params, function(param) {
  R <- unclass(res[[param]]$ss$sample_cov)
  do.call(rbind, lapply(c("Mplus", "lavaan raw"), function(src) {
    e  <- R - implied_cor(src, param)
    ss <- sum(e[lower.tri(e, diag = TRUE)]^2)
    n  <- if (src == "Mplus") {
      p_items * (p_items + 3) / 2 + sum(n_cat) - 2 * p_items
    } else {
      p_items * (p_items + 1) / 2
    }
    data.frame(parameterization = param, source = src, ss_resid = ss,
               n_elements = n, srmr_formula = sqrt(ss / n),
               srmr_reported = fit_long$value[fit_long$source == src &
                                                fit_long$parameterization == param &
                                                fit_long$measure == "srmr"])
  }))
}))

# ---- TLI: Mplus bounds it at 1, lavaan does not -----------------------------
# Unbounded TLI from the Mplus model and baseline chi-squares. The baseline
# values are read from the .out files (printed to 3 decimals).
mplus_baseline <- function(param) {
  out <- here::here("R", "MPLUS_OUTPUT", run_id, paste0("spelling_", param, ".out"))
  if (!file.exists(out)) return(c(chisq = NA_real_, df = NA_real_))
  x <- readLines(out)
  i <- grep("Chi-Square Test of Model Fit for the Baseline Model", x, fixed = TRUE)[1]
  if (is.na(i)) return(c(chisq = NA_real_, df = NA_real_))
  blk <- x[i:min(length(x), i + 5)]
  num <- function(lab) {
    as.numeric(sub(".*\\s([-0-9.]+)\\s*$", "\\1", grep(lab, blk, value = TRUE)[1]))
  }
  c(chisq = num("Value"), df = num("Degrees of Freedom"))
}
tli_check <- do.call(rbind, lapply(params, function(param) {
  fv <- function(src, m) {
    fit_long$value[fit_long$source == src & fit_long$parameterization == param &
                     fit_long$measure == m]
  }
  b <- mplus_baseline(param)
  data.frame(parameterization = param,
             mplus_baseline_chisq = b[["chisq"]], mplus_baseline_df = b[["df"]],
             mplus_unbounded = (b[["chisq"]] / b[["df"]] - fv("Mplus", "chisq") / fv("Mplus", "df")) /
                               (b[["chisq"]] / b[["df"]] - 1),
             mplus_reported = fv("Mplus", "tli"),
             lavaan = fv("lavaan raw", "tli"))
}))

# ---- Versions --------------------------------------------------------------
mplus_out <- list.files(here::here("R", "MPLUS_OUTPUT", run_id),
                        pattern = "\\.out$", full.names = TRUE)
mplus_version <- if (length(mplus_out)) {
  sub("^\\s*", "", grep("^Mplus VERSION", readLines(mplus_out[1], n = 3),
                        value = TRUE)[1])
} else NA_character_
versions <- c(lavaan = as.character(packageVersion("lavaan")),
              MplusAutomation = as.character(packageVersion("MplusAutomation")),
              Mplus = mplus_version,
              R = R.version.string)

# ---- Save ------------------------------------------------------------------
save_result(par_long,   paste0(analysis, "_compare_parameters"))
save_result(fit_long,   paste0(analysis, "_compare_fit"))
save_result(agreement,  paste0(analysis, "_agreement"))
save_result(conversion, paste0(analysis, "_delta_to_theta"))
save_result(ss_same,    paste0(analysis, "_summary_same_across_param"))
save_result(manual_same, paste0(analysis, "_manual_vs_moments"))
save_result(versions,   paste0(analysis, "_versions"))
save_result(srmr_check, paste0(analysis, "_srmr_check"))
save_result(tli_check,  paste0(analysis, "_tli_check"))
