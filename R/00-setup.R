# =============================================================================
# R Environment Setup Script for Positron
# Usage: source("setup_env.R") at the start of any project
# =============================================================================

# -----------------------------------------------------------------------------
# 1. Bootstrap renv (if not already initialised)
# -----------------------------------------------------------------------------

setup_renv <- function(project_dir = getwd()) {
  if (!requireNamespace("renv", quietly = TRUE)) {
    message("Installing renv from CRAN...")
    utils::install.packages("renv")
  }

  lockfile <- file.path(project_dir, "renv.lock")

  if (file.exists(lockfile)) {
    message("renv lockfile found — restoring environment...")
    renv::restore(project = project_dir, prompt = FALSE)
  } else {
    message("Initialising renv for this project...")
    renv::init(project = project_dir, bare = TRUE, restart = FALSE)
  }

  invisible(TRUE)
}


# -----------------------------------------------------------------------------
# 2. Install pak (bootstrapped inside renv)
# -----------------------------------------------------------------------------

setup_pak <- function() {
  if (!requireNamespace("pak", quietly = TRUE)) {
    message("Installing pak...")
    utils::install.packages(
      "pak",
      repos = sprintf(
        "https://r-lib.github.io/p/pak/stable/%s/%s/%s",
        .Platform$pkgType,
        R.Version()$os,
        R.Version()$arch
      )
    )
  } else {
    message("pak is already installed.")
  }

  invisible(TRUE)
}


# -----------------------------------------------------------------------------
# 3. Install packages via pak
# -----------------------------------------------------------------------------

#' Install a vector of packages using pak
#'
#' Supports CRAN packages, GitHub refs ("user/repo"), Bioconductor ("bioc::pkg"),
#' and local paths. Skips packages that are already up-to-date.
#'
#' @param packages Character vector of package specs (see pak::pkg_install docs).
#' @param ask       Logical. Prompt before installing? Default FALSE.
#' @param upgrade   Logical. Upgrade outdated packages? Default FALSE.
#'
#' @examples
#' install_packages(c("dplyr", "tidyr", "r-lib/usethis"))
install_packages <- function(packages, ask = FALSE, upgrade = FALSE) {
  if (!requireNamespace("pak", quietly = TRUE)) {
    stop("pak is not installed. Run setup_pak() first.")
  }

  message("Installing / checking ", length(packages), " package(s) via pak...")
  pak::pkg_install(packages, ask = ask, upgrade = upgrade)

  invisible(TRUE)
}


# -----------------------------------------------------------------------------
# 4. Snapshot the lockfile after installation
# -----------------------------------------------------------------------------

snapshot_env <- function(project_dir = getwd()) {
  if (!requireNamespace("renv", quietly = TRUE)) {
    stop("renv is not installed. Run setup_renv() first.")
  }

  message("Snapshotting renv lockfile...")
  renv::snapshot(project = project_dir, prompt = FALSE)

  invisible(TRUE)
}


# -----------------------------------------------------------------------------
# 5. Package list — edit this to add / remove project dependencies
# -----------------------------------------------------------------------------

packages_core <- c(
  # Tidyverse meta-package (ggplot2, dplyr, tidyr, readr, purrr, tibble, etc.)
  "tidyverse",

  # Data wrangling extras
  "data.table",
  "janitor",
  "lubridate",
  "stringr", # already in tidyverse; listed explicitly for clarity
  "glue",

  # Modelling
  "broom",
  "modelr",

  # Reporting / output
  "rmarkdown",
  "knitr",
  "gt", # publication-quality tables
  "ggtext", # rich text in ggplot2

  # Workflow / project hygiene
  "here",
  "fs",
  "usethis",
  "devtools"
)

# Add GitHub-hosted or Bioconductor packages here if needed, e.g.:
# packages_extra <- c(
#   "tidymodels/workflows",          # GitHub
#   "bioc::GenomicRanges"            # Bioconductor
# )

# -----------------------------------------------------------------------------
# 6. Helper: check which packages from the list are loaded
# -----------------------------------------------------------------------------

check_loaded <- function(packages = packages_core) {
  loaded <- packages[packages %in% (.packages())]
  not_loaded <- packages[!packages %in% (.packages())]

  message("Loaded    : ", paste(loaded, collapse = ", "))
  message("Not loaded: ", paste(not_loaded, collapse = ", "))

  invisible(list(loaded = loaded, not_loaded = not_loaded))
}


# -----------------------------------------------------------------------------
# 7. One-shot full setup (call this once per new project / CI run)
# -----------------------------------------------------------------------------

#' Run the complete environment setup pipeline
#'
#' Steps: renv init/restore → pak install → pak install packages → snapshot
#'
#' @param packages   Character vector of packages to install. Defaults to
#'                   \code{packages_core} defined in this script.
#' @param snapshot   Logical. Save lockfile after install? Default TRUE.
full_setup <- function(packages = packages_core, snapshot = TRUE) {
  setup_renv()
  setup_pak()
  install_packages(packages)
  if (snapshot) {
    snapshot_env()
  }
  message("\n✔ Environment setup complete.")
  invisible(TRUE)
}

# =============================================================================
# Example usage (uncomment to run):
# =============================================================================
#
# Full first-time setup:
#   full_setup()
#
# Install only a subset:
#   install_packages(c("dplyr", "ggplot2", "here"))
#
# Add a GitHub package later:
#   install_packages("tidymodels/hardhat")
#   snapshot_env()
#
# Restore on a collaborator's machine (lockfile already present):
#   setup_renv()   # detects lockfile and calls renv::restore()
#
# Check what's loaded in the current session:
#   check_loaded()
#
# Use packages with explicit namespaces (recommended in scripts):
#   dplyr::mutate()
#   ggplot2::ggplot()
#   tidyr::pivot_longer()
#   purrr::map()
#   stringr::str_detect()
#   lubridate::ymd()
#   readr::read_csv()
#   here::here()

## Run the full setup at project init.
full_setup()
