# =============================================================================
# R/<Analysis>/003-Data-paths.R
# Reads this project's data locations from a paths file kept outside the
# project, and provides data_path() for building file paths inside them.
#
# Two files describe the data locations:
#
#   RULES_AND_LOGS/DATA_KEYS.md, in the project, names each key, its role,
#   whether it points to a folder or a single file, and what it holds. It
#   never holds a path. Agents read it.
#
#   ~/.agentkit/data_paths/<Project>.txt, outside the project, holds the paths
#   themselves, one KEY=path line each. <Project> is the name of the project
#   root folder. Set the environment variable AGENTKIT_DATA_PATHS to use a
#   different folder. Lines starting with # are comments. Agents never read
#   this file.
#
#   SOURCE=/path/to/data/as/received
#   SOURCE_HRS=/path/to/one/provider/file.dta
#   DERIVED=/path/to/kept/datasets
#   WORK=/path/to/interim/files
#   SHARE_DATA=/path/to/data/approved/for/sharing
#   MPLUS=/path/to/mplus/runs
#
# Source keys. SOURCE and any key named SOURCE_<NAME> hold data as received,
# and code never writes to them. A project with several providers can give
# each one its own key. At least one source key must be filled in; SOURCE
# itself may then be left empty or left out. A SOURCE_<NAME> key may name a
# single file rather than a folder, when DATA_KEYS.md says so.
#
# DERIVED, WORK, and MPLUS must be filled in. SHARE_DATA must be present and
# may be left empty when the project shares no data.
#
# If the paths file does not exist yet, or holds only comments, this file
# still loads, and data_path() stops with a template on first use. If the
# file exists, it is checked when this file loads: required keys present, no
# unknown keys, every source key reachable, and every key declared in
# DATA_KEYS.md with the kind (folder or file) it declares there.
#
# No project file ever holds a data location. Messages from this file name the
# key that failed, never the location itself.
#
# Prereq: source 000-Libraries.R first.
# =============================================================================

.agentkit_core_keys <- c("SOURCE", "DERIVED", "WORK", "SHARE_DATA", "MPLUS")

.agentkit_is_source_key <- function(k) grepl("^SOURCE(_[A-Z0-9_]+)?$", k)

.agentkit_paths_file <- function() {
  dir <- Sys.getenv("AGENTKIT_DATA_PATHS", file.path("~", ".agentkit", "data_paths"))
  file.path(path.expand(dir), paste0(basename(here::here()), ".txt"))
}

.agentkit_keys_file <- function() here::here("RULES_AND_LOGS", "DATA_KEYS.md")

.agentkit_template <- function() {
  paste0(
    "Create it with these lines, filled in for this machine:\n\n",
    paste0("  ", .agentkit_core_keys, "=", collapse = "\n"),
    "\n\nAdd a SOURCE_<NAME>= line for each further source. SHARE_DATA may be ",
    "left empty. Declare every key in RULES_AND_LOGS/DATA_KEYS.md. See ",
    "AGENTS.md, Project invariants."
  )
}

# Reads the key table in DATA_KEYS.md: a markdown table whose first three
# columns are Key, Role, and Kind. Returns a data frame with columns key and
# kind, or NULL when the file does not exist.
.agentkit_read_keys <- function() {
  kf <- .agentkit_keys_file()
  if (!file.exists(kf)) return(NULL)
  lines <- trimws(readLines(kf, warn = FALSE))
  rows  <- lines[startsWith(lines, "|")]
  cells <- lapply(strsplit(rows, "|", fixed = TRUE), function(x) trimws(x[-1]))
  cells <- Filter(function(x) length(x) >= 3, cells)
  # Drop the header row and the |---| separator row.
  cells <- Filter(function(x) !grepl("^:?-+:?$", x[1]) && tolower(x[1]) != "key", cells)
  if (!length(cells)) return(data.frame(key = character(0), kind = character(0)))
  data.frame(
    key  = toupper(gsub("`", "", vapply(cells, `[`, "", 1))),
    kind = tolower(vapply(cells, `[`, "", 3)),
    stringsAsFactors = FALSE
  )
}

.agentkit_read_paths <- function() {
  pf <- .agentkit_paths_file()
  if (!file.exists(pf)) {
    stop("Data paths file not found: ", pf, "\n", .agentkit_template(), call. = FALSE)
  }
  lines <- trimws(readLines(pf, warn = FALSE))
  lines <- lines[nzchar(lines) & !startsWith(lines, "#")]
  # The scaffold writes this file with every line commented out. Until a line
  # is filled in, the project counts as having no data locations yet.
  if (!length(lines)) return(NULL)
  eq    <- regexpr("=", lines, fixed = TRUE)
  bad   <- eq < 2
  if (any(bad)) {
    stop("Data paths file has a line without KEY=path: line(s) ",
         paste(which(bad), collapse = ", "), " of ", pf, call. = FALSE)
  }
  keys <- toupper(trimws(substr(lines, 1, eq - 1)))
  vals <- trimws(substr(lines, eq + 1, nchar(lines)))
  vals <- path.expand(vals)
  out  <- setNames(as.list(vals), keys)

  unknown <- keys[!(keys %in% .agentkit_core_keys | .agentkit_is_source_key(keys))]
  if (length(unknown)) {
    stop("Data paths file has unknown key(s): ", paste(unknown, collapse = ", "),
         ". Use the five core keys or SOURCE_<NAME>.", call. = FALSE)
  }
  missing <- setdiff(c("DERIVED", "WORK", "SHARE_DATA", "MPLUS"), keys)
  if (length(missing)) {
    stop("Data paths file lacks: ", paste(missing, collapse = ", "), "\n",
         .agentkit_template(), call. = FALSE)
  }
  empty <- c("DERIVED", "WORK", "MPLUS")[!nzchar(unlist(out[c("DERIVED", "WORK", "MPLUS")]))]
  if (length(empty)) {
    stop("Data paths file leaves these locations empty: ",
         paste(empty, collapse = ", "), call. = FALSE)
  }
  if (is.null(out[["SOURCE"]])) out[["SOURCE"]] <- ""
  src <- names(out)[.agentkit_is_source_key(names(out))]
  src <- src[nzchar(unlist(out[src]))]
  if (!length(src)) {
    stop("Data paths file fills in no source key. Fill in SOURCE or at least ",
         "one SOURCE_<NAME> line.", call. = FALSE)
  }

  # Check against DATA_KEYS.md: every key filled in must be declared there,
  # with the kind declared there.
  decl  <- .agentkit_read_keys()
  kinds <- setNames(rep("folder", length(out)), names(out))
  if (is.null(decl)) {
    message("No RULES_AND_LOGS/DATA_KEYS.md in this project. Add one that ",
            "declares each data key, so agents know what each holds.")
  } else {
    filled <- names(out)[nzchar(unlist(out))]
    undeclared <- setdiff(filled, decl$key)
    if (length(undeclared)) {
      stop("These keys are filled in the paths file but not declared in ",
           "RULES_AND_LOGS/DATA_KEYS.md: ", paste(undeclared, collapse = ", "),
           call. = FALSE)
    }
    hit <- decl$key %in% names(kinds)
    kinds[decl$key[hit]] <- ifelse(decl$kind[hit] == "file", "file", "folder")
    if (kinds[["SOURCE"]] == "file") {
      stop("SOURCE must be a folder. Give a single source file its own ",
           "SOURCE_<NAME> key.", call. = FALSE)
    }
    bad_file <- setdiff(names(kinds)[kinds == "file"], names(out)[.agentkit_is_source_key(names(out))])
    if (length(bad_file)) {
      stop("Only SOURCE_<NAME> keys may name a single file. DATA_KEYS.md ",
           "declares these as files: ", paste(bad_file, collapse = ", "), call. = FALSE)
    }
  }

  # Source locations must already exist, because code never creates them.
  # The others are created on first use.
  for (k in src) {
    ok <- if (kinds[[k]] == "file") file.exists(out[[k]]) && !dir.exists(out[[k]]) else dir.exists(out[[k]])
    if (!ok) {
      stop("The ", k, " location in ", basename(pf), " does not exist on this ",
           "machine as a ", kinds[[k]], ". Check that line, check its kind in ",
           "DATA_KEYS.md, and check that any drive or disk image holding the ",
           "data is mounted.", call. = FALSE)
    }
  }
  for (k in c("DERIVED", "WORK", "MPLUS")) {
    if (!dir.exists(out[[k]])) dir.create(out[[k]], recursive = TRUE)
  }
  if (nzchar(out[["SHARE_DATA"]]) && !dir.exists(out[["SHARE_DATA"]])) {
    stop("The SHARE_DATA location in ", basename(pf), " does not exist. ",
         "Create it by hand, or leave the line empty.", call. = FALSE)
  }
  attr(out, "kinds") <- kinds
  out
}

# A project with no paths file yet, or one with every line still commented
# out, still loads, so a new project renders. The first call to data_path()
# then stops with the template.
.agentkit_paths <- if (file.exists(.agentkit_paths_file())) .agentkit_read_paths() else NULL

# The source keys filled in for this project: SOURCE and any SOURCE_<NAME>.
.agentkit_source_keys <- function() {
  if (is.null(.agentkit_paths)) return(character(0))
  k <- names(.agentkit_paths)[.agentkit_is_source_key(names(.agentkit_paths))]
  k[nzchar(unlist(.agentkit_paths[k]))]
}

# "file" or "folder" for a key.
.agentkit_kind <- function(key) {
  kinds <- attr(.agentkit_paths, "kinds")
  if (is.null(kinds) || !key %in% names(kinds)) "folder" else kinds[[key]]
}

# data_path("SOURCE", "hcap.dta") returns the full path to that file.
# data_path("WORK") returns the location itself.
# data_path("SOURCE_HRS") returns the file, when that key names a single file.
data_path <- function(key, ...) {
  if (is.null(.agentkit_paths)) {
    stop("No data locations set. Fill in the paths file: ",
         .agentkit_paths_file(), "\n", .agentkit_template(), call. = FALSE)
  }
  key <- toupper(key)
  if (!key %in% names(.agentkit_paths)) {
    stop("Unknown data location '", key, "'. This project has: ",
         paste(names(.agentkit_paths), collapse = ", "), call. = FALSE)
  }
  loc <- .agentkit_paths[[key]]
  if (!nzchar(loc)) {
    stop("This project has no ", key, " location. Its line in the paths file ",
         "is empty.", call. = FALSE)
  }
  if (length(list(...)) == 0) return(loc)
  if (.agentkit_kind(key) == "file") {
    stop(key, " names a single file, so data_path() takes no further path ",
         "parts. Use data_path(\"", key, "\").", call. = FALSE)
  }
  file.path(loc, ...)
}

# Copies the .out files from an Mplus run folder in MPLUS back into the project
# at R/MPLUS_OUTPUT/<run_id>/, where agents may read them. The .inp, .dat, and
# .h5 files stay outside. Extracted tables go to RESULTS/ through
# save_result(), not here.
mplus_return_out <- function(run_id) {
  run_dir <- data_path("MPLUS", run_id)
  dest    <- here::here("R", "MPLUS_OUTPUT", run_id)
  dir.create(dest, showWarnings = FALSE, recursive = TRUE)
  outs <- list.files(run_dir, pattern = "\\.out$", full.names = TRUE)
  file.copy(outs, dest, overwrite = TRUE)
  invisible(file.path(dest, basename(outs)))
}

if (is.null(.agentkit_paths)) {
  cat("No data locations set for project", basename(here::here()),
      "yet; data_path() will stop until the paths file is filled in\n")
} else {
  cat("Data locations loaded for project", basename(here::here()), "\n")
}
