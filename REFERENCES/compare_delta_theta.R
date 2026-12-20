## compare_delta_theta.R
## One-factor CFA of binary u1-u4 (WLSMV), four runs:
##   raw data / delta, summary data / delta, raw data / theta, summary data / theta
## The summary-data refit follows the recipe posted by Rosseel (2019) and
## Jorgensen (2020) on the lavaan Google Group. Simulated data; replace with yours.

suppressPackageStartupMessages(library(lavaan))
cat("lavaan version:", as.character(packageVersion("lavaan")), "\n\n")

## ---- 1. Data --------------------------------------------------------------
set.seed(20261219)
dat <- simulateData('f =~ .7*u1 + .7*u2 + .6*u3 + .5*u4', sample.nobs = 500)
cuts <- c(0, .3, -.2, .5)
for (j in 1:4) dat[[j]] <- as.integer(dat[[j]] > cuts[j])
write.table(dat, "u1u4.dat", row.names = FALSE, col.names = FALSE)  # for Mplus

## std.lv = TRUE: factor variance fixed at 1, all four loadings free.
## This makes the delta-to-theta conversion in step 5 simple.
model <- 'f =~ u1 + u2 + u3 + u4'
uvars <- paste0("u", 1:4)

## ---- 2. Raw-data fits -----------------------------------------------------
fit_raw <- list(
  delta = cfa(model, data = dat, ordered = uvars, std.lv = TRUE),
  theta = cfa(model, data = dat, ordered = uvars, std.lv = TRUE,
              parameterization = "theta")
)

## ---- 3. Save summary statistics -------------------------------------------
save_ss <- function(fit, file) {
  ss <- lavInspect(fit, "sampstat")
  th <- ss$th
  attr(th, "th.idx") <- lavInspect(fit, "th.idx")
  out <- list(sample.cov  = ss$cov,                       # tetrachorics
              sample.mean = ss$mean,
              sample.th   = th,
              sample.nobs = lavInspect(fit, "nobs"),
              WLS.V       = lavInspect(fit, "wls.v"),
              NACOV       = lavInspect(fit, "gamma"))     # ACOV of sample stats
  saveRDS(out, file)
  invisible(out)
}
ss_d <- save_ss(fit_raw$delta, "u1u4_summary.rds")
ss_t <- save_ss(fit_raw$theta, "u1u4_summary_theta.rds")

## The saturated-model statistics should not depend on the parameterization.
cat("Summary statistics identical across parameterizations?\n")
print(mapply(function(a, b) isTRUE(all.equal(a, b, check.attributes = FALSE)),
             ss_d, ss_t))

## ---- 4. Refit from the saved summary statistics only ----------------------
s <- readRDS("u1u4_summary.rds")
refit <- function(param) {
  cfa(model,
      sample.cov = s$sample.cov, sample.mean = s$sample.mean,
      sample.th  = s$sample.th,  sample.nobs = s$sample.nobs,
      WLS.V      = s$WLS.V,      NACOV       = s$NACOV,
      estimator  = "WLSMV", std.lv = TRUE, parameterization = param)
}
fit_ss <- list(delta = refit("delta"), theta = refit("theta"))

runs <- list(raw_delta = fit_raw$delta, ss_delta = fit_ss$delta,
             raw_theta = fit_raw$theta, ss_theta = fit_ss$theta)

## ---- 5. Compare loadings and thresholds -----------------------------------
get_pe <- function(fit) {
  p <- parameterEstimates(fit)
  p <- p[p$op %in% c("=~", "|"), ]
  data.frame(par = paste(p$lhs, p$op, p$rhs), est = p$est, se = p$se)
}
pe <- lapply(runs, get_pe)
stopifnot(all(sapply(pe, function(x) identical(x$par, pe[[1]]$par))))

est_tab <- data.frame(par = pe[[1]]$par, sapply(pe, `[[`, "est"))
se_tab  <- data.frame(par = pe[[1]]$par, sapply(pe, `[[`, "se"))

## Delta-to-theta check (my synthesis, not from the lavaan authors):
## with the factor variance at 1, the delta residual variance of y*_j is
## 1 - lambda_j^2, so theta values = delta values / sqrt(1 - lambda_j^2).
lam_d <- setNames(est_tab$raw_delta[grepl("=~", est_tab$par)], uvars)
item  <- sub(".*(u[0-9]+).*", "\\1", est_tab$par)
est_tab$delta_to_theta <- est_tab$raw_delta / sqrt(1 - lam_d[item]^2)

cat("\nEstimates\n");      print(est_tab, digits = 4, row.names = FALSE)
cat("\nStandard errors\n"); print(se_tab,  digits = 4, row.names = FALSE)

## ---- 6. Scale factors and residual variances of y* ------------------------
scale_rows <- function(fit) {
  p <- parameterEstimates(fit)
  p <- p[p$lhs %in% uvars & p$lhs == p$rhs & p$op %in% c("~~", "~*~"), ]
  setNames(p$est, paste(p$lhs, p$op, p$rhs))
}
cat("\nResidual variances (~~) and scale factors (~*~) of y*\n")
print(sapply(runs, scale_rows), digits = 4)

## ---- 7. Compare fit statistics --------------------------------------------
fm <- c("npar", "chisq.scaled", "df.scaled", "pvalue.scaled",
        "cfi.scaled", "tli.scaled", "rmsea.scaled", "srmr")
fit_tab <- sapply(runs, function(f) fitMeasures(f, fm))
cat("\nFit statistics\n"); print(round(fit_tab, 4))

## ---- 8. Save tables -------------------------------------------------------
write.csv(est_tab, "compare_estimates.csv", row.names = FALSE)
write.csv(se_tab,  "compare_se.csv",        row.names = FALSE)
write.csv(data.frame(measure = rownames(fit_tab), fit_tab),
          "compare_fit.csv", row.names = FALSE)
