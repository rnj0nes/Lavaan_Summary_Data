# blog_Driver.R
#
# Renders the blog post on lavaan summary data for categorical factor
# analysis. Lives in R/Summary_Data/ beside blog_Control.qmd. Run it from
# anywhere; every path resolves from the project root through here::here().
#
# The control file's setup chunk sources 010-Fit-models.R, which reads the
# spelling data (SOURCE_SPELLING), runs Mplus and lavaan, and writes the
# comparison tables and the saved summary statistics to RESULTS/.
#
# Requirements: Quarto; Mplus on the PATH; R packages here, quarto, lavaan (0.7-3+),
# MplusAutomation, knitr, kableExtra, and mplush5 (GitHub dougtommet/mplush5).
# The paths file needs SOURCE_SPELLING, DERIVED, WORK, SHARE_DATA, and MPLUS.

if (!requireNamespace("here",   quietly = TRUE)) install.packages("here")
if (!requireNamespace("quarto", quietly = TRUE)) install.packages("quarto")

analysis <- "Summary_Data"
stem     <- "blog"         # the control file is <stem>_Control.qmd
ext      <- "html"

src_dir <- here::here("R", analysis)
built   <- file.path(src_dir, paste0(stem, "_Control.", ext))

# Render in place, next to the control file. Never pass --output-dir: Quarto
# empties that directory first, and RENDER/ is shared by every analysis.
quarto::quarto_render(
  input         = file.path(src_dir, paste0(stem, "_Control.qmd")),
  output_format = "html",
  output_file   = basename(built)
)

render_dir <- here::here("RENDER")
if (!dir.exists(render_dir)) dir.create(render_dir)
flat <- file.path(render_dir, sprintf("%s_%s.%s", analysis, stem, ext))
invisible(file.rename(built, flat))

reports_dir <- here::here("REPORTS")
if (!dir.exists(reports_dir)) dir.create(reports_dir)
dated <- file.path(reports_dir,
                   sprintf("%s_%s_%s.%s", analysis, stem, format(Sys.Date()), ext))
invisible(file.copy(flat, dated, overwrite = TRUE))

cat("Built", basename(flat), "in RENDER/ and copied to REPORTS/ as",
    basename(dated), "\n")
