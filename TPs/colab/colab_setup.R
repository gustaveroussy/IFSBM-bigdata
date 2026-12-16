## ---------------------------------------------------------------------------
## IFSBM-bigdata -- Google Colab bootstrap (R kernel)
##
## Usage, in the FIRST cell of a TP notebook:
##
##   source("https://raw.githubusercontent.com/gustaveroussy/IFSBM-bigdata/master/TPs/colab/colab_setup.R")
##   colab_setup("R_TP1")     # or "R_TP2" / "R_beginner"
##
## What it does:
##   1. clones the course repository into /content (once per session),
##   2. installs the CRAN packages the TP needs (once per session),
##   3. unpacks the local compact bundle for TP1 or TP2,
##   4. setwd() into the practical's notebook directory so relative compact
##      bundle paths and R-beginner example data resolve correctly,
##   5. prints a status table you can use as a smoke test.
##
## Author: Yoann Pradat
## ---------------------------------------------------------------------------

.colab_repo <- "https://github.com/gustaveroussy/IFSBM-bigdata"
.colab_root <- "/content/IFSBM-bigdata"

## R_TP1 now ships a compact, self-contained bundle instead of the old Drive
## datasets. It unpacks into <TP>/src/TP1_colab/ and is checked relative to
## the TP src/ directory.
.colab_tp1_dir <- "TP1_colab"
.colab_tp1_files <- c(
  "TP1_colab/utils.R",
  "TP1_colab/data/expression.csv.gz",
  "TP1_colab/data/metadata.csv",
  "TP1_colab/data/genes.csv",
  "TP1_colab/data/split.csv",
  "TP1_colab/kaggle/expression_train.csv.gz",
  "TP1_colab/kaggle/expression_test.csv.gz",
  "TP1_colab/kaggle/labels.csv",
  "TP1_colab/kaggle/sample_submission.csv"
)

.colab_tp2_dir <- "TP2_colab"
.colab_tp2_files <- paste0("TP2_colab/", c(
  "utils.R", "data/tp2_data.rds", "data/DATA_MANIFEST.json",
  "data/SHA256SUMS", "README.md", "SHA256SUMS"
))

## Required files, relative to each compact practical's src/ directory.
.colab_tp_data <- list(
  R_TP1 = .colab_tp1_files,
  R_TP2 = .colab_tp2_files,
  R_beginner = character(0)
)

## Per-practical CRAN package requirements.
.colab_tp_pkgs <- list(
  R_TP1 = c("glmnet", "ranger", "jsonlite"),
  R_TP2 = c("jsonlite", "glmnet", "survival", "ggplot2", "ggsurvfit", "patchwork", "nnls"),
  R_beginner = c("dplyr", "knitr", "rmarkdown", "tidyr", "tibble")
)

## ---------------------------------------------------------------------------
## Internals
## ---------------------------------------------------------------------------

.colab_msg <- function(...) cat(sprintf(...), "\n", sep = "")

.colab_os_codename <- function() {
  os <- suppressWarnings(tryCatch(readLines("/etc/os-release", warn = FALSE),
                                  error = function(e) character()))
  line <- grep("^VERSION_CODENAME=", os, value = TRUE)
  if (length(line) != 1L) return(NA_character_)
  gsub('"', "", sub("^VERSION_CODENAME=", "", line))
}

.colab_repos <- function() {
  codename <- .colab_os_codename()
  if (!is.na(codename) && codename %in% c("focal", "jammy", "noble")) {
    ## Prefer precompiled CRAN packages on supported Ubuntu releases.
    cran <- sprintf("https://packagemanager.posit.co/cran/__linux__/%s/latest", codename)
    c(CRAN = cran)
  } else {
    c(CRAN = "https://cloud.r-project.org")
  }
}

.colab_ensure_lib <- function() {
  ## The site library is writable in Colab, but do not assume it.
  lib <- .libPaths()[1]
  if (file.access(lib, 2) != 0) {
    user_lib <- file.path(Sys.getenv("HOME"), "Rlib")
    dir.create(user_lib, showWarnings = FALSE, recursive = TRUE)
    .libPaths(c(user_lib, .libPaths()))
    .colab_msg("Note: site library not writable, using %s", user_lib)
  }
  invisible(.libPaths())
}

## ---------------------------------------------------------------------------
## Steps
## ---------------------------------------------------------------------------

colab_clone_repo <- function(refresh = FALSE) {
  if (dir.exists(file.path(.colab_root, ".git"))) {
    if (refresh) {
      .colab_msg("Updating %s ...", .colab_root)
      system2("git", c("-C", .colab_root, "pull", "--ff-only"), stdout = FALSE, stderr = FALSE)
    } else {
      .colab_msg("Repository already present in %s", .colab_root)
    }
  } else {
    .colab_msg("Cloning %s ...", .colab_repo)
    status <- system2("git", c("clone", "--depth", "1", .colab_repo, .colab_root),
                      stdout = FALSE, stderr = FALSE)
    if (!dir.exists(.colab_root)) {
      stop("Could not clone ", .colab_repo, " (git returned ", status, "). ",
           "Check your internet connection and retry.")
    }
  }
  invisible(.colab_root)
}

colab_download <- function(files, dest) {
  if (length(files)) stop("Unknown data file: ", paste(files, collapse = ", "))
  dir.create(dest, showWarnings = FALSE, recursive = TRUE)
  invisible(TRUE)
}

colab_install_packages <- function(packages = unique(unlist(.colab_tp_pkgs))) {
  .colab_ensure_lib()
  packages <- unique(packages)
  missing <- setdiff(packages, rownames(installed.packages()))
  if (!length(missing)) {
    .colab_msg("All %d R packages already installed.", length(packages))
    return(invisible(TRUE))
  }
  .colab_msg("%d of %d R packages missing: %s", length(missing), length(packages),
             paste(missing, collapse = ", "))
  .colab_msg("Installing packages; wait for setup to finish before running dependent cells...")

  repos <- .colab_repos()
  old <- options(repos = repos, timeout = 3600)
  on.exit(options(old), add = TRUE)

  tryCatch(
    utils::install.packages(missing, Ncpus = max(1L, parallel::detectCores() - 1L)),
    error = function(e) .colab_msg("Binary install failed (%s), falling back to source.", conditionMessage(e))
  )

  still <- setdiff(missing, rownames(installed.packages()))
  if (length(still)) {
    try(utils::install.packages(still, repos = "https://cloud.r-project.org",
                                type = "source"), silent = TRUE)
  }

  still <- setdiff(packages, rownames(installed.packages()))
  if (length(still)) {
    warning("These packages could not be installed: ", paste(still, collapse = ", "),
            call. = FALSE)
  } else {
    .colab_msg("All R packages installed.")
  }
  invisible(length(still) == 0L)
}

## ---------------------------------------------------------------------------
## R_TP1 compact bundle (no Drive downloads, no Bioconductor installs)
## ---------------------------------------------------------------------------

.colab_tp1_missing <- function(src_dir) {
  .colab_compact_missing("R_TP1", src_dir)
}

.colab_setup_tp1 <- function(tp_dir, src_dir, install, t0) {
  .colab_setup_compact("R_TP1", tp_dir, src_dir, install, t0)
}

.colab_compact_missing <- function(tp, src_dir) {
  files <- .colab_tp_data[[tp]]
  paths <- file.path(src_dir, files)
  files[!file.exists(paths) | dir.exists(paths)]
}

.colab_setup_compact <- function(tp, tp_dir, src_dir, install, t0) {
  label <- sub("R_", "", tp)
  root <- paste0(label, "_colab")
  bundle <- file.path(tp_dir, paste0(root, "_bundle.zip"))
  utils_file <- file.path(src_dir, root, "utils.R")

  setwd(src_dir)

  if (file.exists(bundle)) {
    .colab_msg("Unpacking %s compact bundle %s ...", label, bundle)
    ok <- tryCatch({
      members <- utils::unzip(bundle, list = TRUE)$Name
      ## Reject absolute paths, Windows paths, traversal, and unexpected roots
      ## before extracting anything (including otherwise harmless extras).
      unsafe <- !startsWith(members, paste0(root, "/")) & members != root
      unsafe <- unsafe | grepl("(^|/)\\.\\.?(/|$)|\\\\|:|^/", members)
      if (!length(members) || any(unsafe)) {
        stop("Unsafe or wrong-root zip members in ", bundle)
      }
      utils::unzip(bundle, exdir = src_dir)
      TRUE
    }, warning = function(w) {
      .colab_msg("Could not unpack %s: %s", bundle, conditionMessage(w))
      FALSE
    }, error = function(e) {
      .colab_msg("Could not unpack %s: %s", bundle, conditionMessage(e))
      FALSE
    })
    if (!ok) stop("Could not unpack ", label, " bundle: ", bundle)
  } else if (!file.exists(utils_file)) {
    stop("Missing ", label, " bundle (", bundle, ") and no unpacked ", root, "/utils.R in ", src_dir)
  } else {
    .colab_msg("%s compact bundle already unpacked in %s", label, file.path(src_dir, root))
  }

  if (!file.exists(utils_file) || dir.exists(utils_file)) {
    stop("Missing ", label, " helper file: ", utils_file)
  }
  missing <- .colab_compact_missing(tp, src_dir)
  if (length(missing)) {
    stop(label, " setup incomplete; missing required file(s): ", paste(missing, collapse = ", "))
  }
  source(utils_file)

  if (install) {
    helper <- if (tp == "R_TP1") "setup_teaching_packages" else "setup_tp2_packages"
    if (!exists(helper, envir = .GlobalEnv, mode = "function", inherits = FALSE)) {
      stop(label, " utils.R does not define ", helper, "(); cannot install packages")
    }
    get(helper, envir = .GlobalEnv)()
  }

  .colab_msg("%s compact bundle ready: %s", label, file.path(src_dir, root))
  .colab_msg("Working directory: %s", getwd())
  .colab_msg("Setup done in %.1f min.", as.numeric(difftime(Sys.time(), t0, units = "mins")))
  invisible(TRUE)
}

## ---------------------------------------------------------------------------
## Public entry point
## ---------------------------------------------------------------------------

colab_setup <- function(tp = c("R_TP1", "R_TP2", "R_beginner"),
                        install = TRUE, refresh = FALSE) {
  tp <- match.arg(tp)
  t0 <- Sys.time()

  colab_clone_repo(refresh = refresh)

  tp_dir   <- file.path(.colab_root, "TPs", tp)
  ## TP1/TP2 keep their notebooks in <TP>/src, R_beginner directly in <TP>/
  src_dir  <- file.path(tp_dir, "src")
  if (!dir.exists(src_dir)) src_dir <- tp_dir
  data_dir <- file.path(tp_dir, "data")
  if (!dir.exists(tp_dir)) stop("Directory not found: ", tp_dir)

  if (identical(tp, "R_TP1")) {
    return(.colab_setup_tp1(tp_dir, src_dir, install = install, t0 = t0))
  }
  if (identical(tp, "R_TP2")) {
    return(.colab_setup_compact(tp, tp_dir, src_dir, install = install, t0 = t0))
  }

  if (install) colab_install_packages(.colab_tp_pkgs[[tp]])

  colab_download(.colab_tp_data[[tp]], data_dir)

  setwd(src_dir)
  .colab_msg("Working directory: %s", getwd())
  .colab_msg("Setup done in %.1f min.", as.numeric(difftime(Sys.time(), t0, units = "mins")))
  invisible(TRUE)
}

## Smoke test: prints what the TP needs and whether it is ready.
## Ends with "status: READY" (or lists what is missing) so that a Colab test
## has an objective pass/fail line.
colab_status <- function(tp = NULL) {
  ## cwd is <TP>/src for TP1/TP2 and <TP>/ for R_beginner
  tp_dir <- if (basename(getwd()) == "src") dirname(getwd()) else getwd()
  if (is.null(tp)) tp <- basename(tp_dir)
  .colab_msg("R %s | %s | %s", getRversion(), R.version$platform, R.version$nickname)
  .colab_msg("Working directory: %s", getwd())

  tp <- match.arg(tp, names(.colab_tp_pkgs))
  if (tp %in% c("R_TP1", "R_TP2")) {
    label <- sub("R_", "", tp)
    src_dir <- if (basename(getwd()) == "src") getwd() else file.path(tp_dir, "src")
    if (!dir.exists(src_dir)) src_dir <- tp_dir
    .colab_msg("%s compact bundle (%s):", label, normalizePath(file.path(src_dir, paste0(label, "_colab")),
                                                         mustWork = FALSE))
    missing <- .colab_compact_missing(tp, src_dir)
    for (f in setdiff(.colab_tp_data[[tp]], missing)) {
      .colab_msg("  %-55s %s", f,
                 format(file.size(file.path(src_dir, f)), big.mark = " "))
    }
    if (length(missing)) {
      for (f in missing) .colab_msg("  MISSING required file: %s", f)
      .colab_msg("Data missing for %s: %s", tp, paste(missing, collapse = ", "))
    }

    pkgs <- .colab_tp_pkgs[[tp]]
    have <- vapply(pkgs, function(p) requireNamespace(p, quietly = TRUE), logical(1))
    .colab_msg("Packages: %d/%d available%s", sum(have), length(have),
               if (all(have)) "" else paste0(" (missing: ", paste(pkgs[!have], collapse = ", "), ")"))

    ok <- all(have) && length(missing) == 0L
    if (ok) {
      .colab_msg("status: READY")
    } else {
      .colab_msg("status: INCOMPLETE -- re-run colab_setup(\"%s\")", tp)
    }
    return(invisible(ok))
  }

  data_dir <- normalizePath(file.path(tp_dir, "data"), mustWork = FALSE)
  data_ok <- dir.exists(data_dir)
  if (data_ok) {
    .colab_msg("Data (%s):", data_dir)
    for (f in list.files(data_dir)) {
      .colab_msg("  %-45s %s", f, format(file.size(file.path(data_dir, f)), big.mark = " "))
    }
  } else {
    .colab_msg("Data: directory %s not found", data_dir)
  }

  expected <- .colab_tp_data[[tp]]
  if (is.null(expected)) expected <- character(0)
  missing <- if (data_ok) setdiff(expected, list.files(data_dir)) else expected
  if (length(missing)) .colab_msg("Data missing for %s: %s", tp, paste(missing, collapse = ", "))

  pkgs <- .colab_tp_pkgs[[tp]]
  have <- vapply(pkgs, function(p) requireNamespace(p, quietly = TRUE), logical(1))
  .colab_msg("Packages: %d/%d available%s", sum(have), length(have),
             if (all(have)) "" else paste0(" (missing: ", paste(pkgs[!have], collapse = ", "), ")"))
  .colab_msg("CRAN repository: %s", .colab_repos()[["CRAN"]])

  ok <- all(have) && length(missing) == 0L
  if (ok) {
    .colab_msg("status: READY")
  } else {
    .colab_msg("status: INCOMPLETE -- re-run colab_setup(\"%s\")", tp)
  }
  invisible(ok)
}
