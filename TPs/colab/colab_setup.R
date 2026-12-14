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
##   2. installs the R/Bioconductor packages the TP needs (once per session),
##   3. downloads the TP datasets from the public Google Drive folder,
##   4. setwd() into the TP src/ directory so that the relative paths used
##      throughout the TPs ("../data", "../../lib", "../../img") work,
##   5. prints a status table you can use as a smoke test.
##
## Author: Yoann Pradat
## ---------------------------------------------------------------------------

.colab_repo <- "https://github.com/gustaveroussy/IFSBM-bigdata"
.colab_root <- "/content/IFSBM-bigdata"

## Files hosted in the public Google Drive folder
## https://drive.google.com/drive/folders/1vfL_a9Bk4rkp0tmnA3aK-ZLsBwqY65W8
.colab_drive <- c(
  "CancerGeneCensusCOSMIC_20240117.csv"              = "11tzk105ApVdubU7aDHX2Ul9dLqwTiThE",
  "colors_cancer_type.csv"                           = "1j9KhxBkWZK1UlYh2YebbOOouw8-YLeJy",
  "colors_oncoplot.csv"                              = "1aJtV8qnpYLOBaSmZYQ6gLHlsHbzAxWq-",
  "lihc_mut_exp.RDS"                                 = "1MqJzQXDiuPe8QyNkSvaPtM-WrM6VvQH1",
  "X_train_metadata.csv.gz"                          = "1swKIhuIHEWIGewmDdClYzp_CYyUAfPol",
  "signatures_cosmic_sbs_96_v3.4_grch38.tsv"         = "17nYPlpB6z_Ly211kk38dYTdBtF6Xgnqy",
  "aetiologies_and_colors_cosmic_sbs_96_v3.4.tsv"    = "1k79eswi5tdhKGsFzZ8mBDDhbi_m-HxjK",
  "summary_activity_cancer_type.tsv"                 = "18-p6xFxdLI85gKwTgDY_rS86UOJeasUm"
)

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

## Datasets each TP needs, downloaded into <TP>/data/ (legacy TPs) or checked
## relative to <TP>/src/ (R_TP1 compact bundle).
.colab_tp_data <- list(
  R_TP1 = .colab_tp1_files,
  R_TP2 = c("CancerGeneCensusCOSMIC_20240117.csv", "colors_cancer_type.csv",
            "colors_oncoplot.csv", "lihc_mut_exp.RDS",
            "X_train_metadata.csv.gz", "summary_activity_cancer_type.tsv",
            "signatures_cosmic_sbs_96_v3.4_grch38.tsv",
            "aetiologies_and_colors_cosmic_sbs_96_v3.4.tsv"),
  R_beginner = character(0)
)

## Legacy TP2 packages (superset of TPs/envs_cloud/packages_install.R)
.colab_cran <- c("rmarkdown", "RColorBrewer", "glmnet", "dplyr", "tidyr", "tibble",
                 "yarrr", "knitr", "randomForest", "ICAMS", "googledrive", "gtools",
                 "patchwork", "DT", "kableExtra", "ggplot2", "survival", "htmltools")
.colab_bioc <- c("maftools", "BSgenome", "BSgenome.Hsapiens.UCSC.hg19",
                 "MutationalPatterns", "GenomicDataCommons")

## Per-TP package requirements: R_TP1 only needs the compact CRAN stack,
## R_beginner needs 5 packages, R_TP2 keeps the legacy superset.
.colab_tp_pkgs <- list(
  R_TP1 = c("glmnet", "ranger", "jsonlite"),
  R_TP2 = c(.colab_cran, .colab_bioc),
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
    ## Posit Package Manager serves precompiled binaries for these Ubuntu
    ## releases: installing maftools / MutationalPatterns from source takes
    ## 15-30 min, from binaries a few minutes.
    cran <- sprintf("https://packagemanager.posit.co/cran/__linux__/%s/latest", codename)
    bioc <- sprintf("https://packagemanager.posit.co/bioconductor/__linux__/%s/latest", codename)
    c(CRAN = cran, BioCsoft = bioc, BioCann = bioc, BioCexp = bioc)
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
  dir.create(dest, showWarnings = FALSE, recursive = TRUE)
  for (f in files) {
    id <- .colab_drive[[f]]
    if (is.null(id)) stop("Unknown data file: ", f)
    target <- file.path(dest, f)
    if (file.exists(target) && file.size(target) > 1000) {
      .colab_msg("[ok]      %-45s (already there)", f)
      next
    }
    url <- sprintf("https://drive.usercontent.google.com/download?id=%s&export=download&confirm=t", id)
    tmp <- paste0(target, ".part")
    .colab_msg("[get]     %-45s ...", f)
    ok <- tryCatch({
      utils::download.file(url, tmp, mode = "wb", quiet = TRUE)
      TRUE
    }, error = function(e) FALSE, warning = function(w) FALSE)
    ## Google returns an HTML page instead of the file when the quota is hit
    head_bytes <- if (file.exists(tmp)) readBin(tmp, "raw", n = 15) else raw(0)
    if (!ok || length(head_bytes) == 0 ||
        identical(rawToChar(head_bytes[1:9]), "<!DOCTYPE")) {
      unlink(tmp)
      stop("Download failed for '", f, "'. Open the Drive folder ",
           "https://drive.google.com/drive/folders/1vfL_a9Bk4rkp0tmnA3aK-ZLsBwqY65W8 ",
           "in a browser, download the file manually and upload it to ", dest,
           " with the Files panel.")
    }
    file.rename(tmp, target)
    .colab_msg("[ok]      %-45s (%s)", f, format(structure(file.size(target), class = "object_size"),
                                                 units = "auto"))
  }
  invisible(TRUE)
}

colab_install_packages <- function(packages = c(.colab_cran, .colab_bioc)) {
  .colab_ensure_lib()
  packages <- unique(packages)
  missing <- setdiff(packages, rownames(installed.packages()))
  if (!length(missing)) {
    .colab_msg("All %d R packages already installed.", length(packages))
    return(invisible(TRUE))
  }
  .colab_msg("%d of %d R packages missing: %s", length(missing), length(packages),
             paste(missing, collapse = ", "))
  .colab_msg("Installing (5-20 min the first time in a session; run the notebook later cells meanwhile)...")

  repos <- .colab_repos()
  old <- options(repos = repos, timeout = 3600)
  on.exit(options(old), add = TRUE)

  tryCatch(
    utils::install.packages(missing, Ncpus = max(1L, parallel::detectCores() - 1L)),
    error = function(e) .colab_msg("Binary install failed (%s), falling back to source.", conditionMessage(e))
  )

  still <- setdiff(missing, rownames(installed.packages()))
  if (length(still)) {
    if (!requireNamespace("BiocManager", quietly = TRUE)) {
      utils::install.packages("BiocManager")
    }
    try(BiocManager::install(still, update = FALSE, ask = FALSE), silent = TRUE)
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
  .colab_tp1_files[!file.exists(file.path(src_dir, .colab_tp1_files))]
}

.colab_setup_tp1 <- function(tp_dir, src_dir, install, t0) {
  bundle <- file.path(tp_dir, "TP1_colab_bundle.zip")
  utils_file <- file.path(src_dir, .colab_tp1_dir, "utils.R")

  setwd(src_dir)

  if (file.exists(bundle)) {
    .colab_msg("Unpacking TP1 compact bundle %s ...", bundle)
    ok <- tryCatch({
      utils::unzip(bundle, exdir = src_dir)
      TRUE
    }, error = function(e) {
      .colab_msg("Could not unpack %s: %s", bundle, conditionMessage(e))
      FALSE
    })
    if (!ok) stop("Could not unpack TP1 bundle: ", bundle)
  } else if (!file.exists(utils_file)) {
    stop("Missing TP1 bundle (", bundle, ") and no unpacked TP1_colab/utils.R in ", src_dir)
  } else {
    .colab_msg("TP1 compact bundle already unpacked in %s", file.path(src_dir, .colab_tp1_dir))
  }

  if (!file.exists(utils_file)) stop("Missing TP1 helper file: ", utils_file)
  source(utils_file)

  if (install) {
    if (!exists("setup_teaching_packages", mode = "function")) {
      stop("TP1 utils.R does not define setup_teaching_packages(); cannot install packages")
    }
    setup_teaching_packages()
  }

  missing <- .colab_tp1_missing(src_dir)
  if (length(missing)) {
    stop("TP1 setup incomplete; missing required file(s): ", paste(missing, collapse = ", "))
  }

  .colab_msg("TP1 compact bundle ready: %s", file.path(src_dir, .colab_tp1_dir))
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

  ## R_TP1 uses only its local compact bundle: never the legacy Bioconductor
  ## installer or the old Google Drive downloads.
  if (identical(tp, "R_TP1")) {
    return(.colab_setup_tp1(tp_dir, src_dir, install = install, t0 = t0))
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

  ## R_TP1 checks the compact bundle unpacked under <TP>/src, not ../data.
  if (identical(tp, "R_TP1")) {
    src_dir <- if (basename(getwd()) == "src") getwd() else file.path(tp_dir, "src")
    if (!dir.exists(src_dir)) src_dir <- tp_dir
    .colab_msg("TP1 compact bundle (%s):", normalizePath(file.path(src_dir, .colab_tp1_dir),
                                                         mustWork = FALSE))
    missing <- .colab_tp1_missing(src_dir)
    for (f in setdiff(.colab_tp1_files, missing)) {
      .colab_msg("  %-55s %s", f,
                 format(file.size(file.path(src_dir, f)), big.mark = " "))
    }
    if (length(missing)) {
      for (f in missing) .colab_msg("  MISSING required file: %s", f)
      .colab_msg("Data missing for R_TP1: %s", paste(missing, collapse = ", "))
    }

    pkgs <- .colab_tp_pkgs[["R_TP1"]]
    have <- vapply(pkgs, function(p) requireNamespace(p, quietly = TRUE), logical(1))
    .colab_msg("Packages: %d/%d available%s", sum(have), length(have),
               if (all(have)) "" else paste0(" (missing: ", paste(pkgs[!have], collapse = ", "), ")"))

    ok <- all(have) && length(missing) == 0L
    if (ok) {
      .colab_msg("status: READY")
    } else {
      .colab_msg("status: INCOMPLETE -- re-run colab_setup(\"R_TP1\")")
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
  if (is.null(pkgs)) pkgs <- .colab_cran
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
