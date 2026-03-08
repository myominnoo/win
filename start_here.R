# =============================================================================
# START HERE — Master Run Script
# =============================================================================
# Run this file to execute the full pipeline from top to bottom.
# Each sub-script is self-contained; comment out any step to skip it.
#
# Project layout assumed:
#
#   project/
#   ├── start_here.R        ← this file
#   ├── renv.lock
#   └── R/
#       ├── 00-setup.R      environment bootstrap (renv + packages)
#       ├── 01-load.R       load / import raw data
#       ├── 02-clean.R      clean & validate
#       ├── 03-transform.R  feature engineering / reshaping
#       ├── 04-analyse.R    modelling / statistics
#       ├── 05-visualise.R  plots & tables
#       └── 06-export.R     write outputs (CSV, RDS, reports …)
# =============================================================================

# -----------------------------------------------------------------------------
# 0. Ensure {here} is available before anything else
# -----------------------------------------------------------------------------

if (!requireNamespace("here", quietly = TRUE)) {
  utils::install.packages("here")
}

here::i_am("start_here.R") # anchors the project root


# -----------------------------------------------------------------------------
# Helper — timed source with error handling
# -----------------------------------------------------------------------------

run_script <- function(path, ...) {
  abs_path <- here::here(path)

  if (!file.exists(abs_path)) {
    warning("Script not found, skipping: ", abs_path, call. = FALSE)
    return(invisible(FALSE))
  }

  message(
    "\n",
    strrep("─", 60),
    "\n",
    "▶  ",
    path,
    "\n",
    strrep("─", 60)
  )

  t_start <- proc.time()

  tryCatch(
    source(abs_path, ...),
    error = function(e) {
      stop("Error in ", path, ":\n  ", conditionMessage(e), call. = FALSE)
    }
  )

  elapsed <- round((proc.time() - t_start)[["elapsed"]], 1)
  message("✔  Done in ", elapsed, "s — ", path)

  invisible(TRUE)
}


# =============================================================================
# Pipeline
# =============================================================================

run_script("R/00-setup.R") # renv restore + package installation
run_script("R/01-load.R") # import raw data
run_script("R/02-clean.R") # clean & validate
run_script("R/03-transform.R") # reshape / feature engineering
run_script("R/04-analyse.R") # models / statistics
run_script("R/05-visualise.R") # plots & tables
run_script("R/06-export.R") # write outputs

message(
  "\n",
  strrep("═", 60),
  "\n",
  "  Pipeline complete.\n",
  strrep("═", 60)
)
