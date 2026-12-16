## Offline regression tests. All bundles/data/helpers below are SYNTHETIC.
## No real teaching data, package installs, repository clones, or network calls.
args <- commandArgs(trailingOnly = FALSE)
file_arg <- grep("^--file=", args, value = TRUE)
script_dir <- if (length(file_arg)) {
  dirname(normalizePath(sub("^--file=", "", file_arg[1])))
} else getwd()

## Explicitly keep fixtures in the workdir, never in the default /tmp tempdir.
fixture_root <- tempfile("colab_synthetic_", tmpdir = script_dir)
dir.create(fixture_root)
original_wd <- getwd()

run_tests <- function() {
  on.exit({ setwd(original_wd); unlink(fixture_root, recursive = TRUE) }, add = TRUE)
  env <- new.env(parent = globalenv())
  sys.source(file.path(script_dir, "colab_setup.R"), envir = env)
  env$.colab_root <- fixture_root
  dir.create(file.path(fixture_root, ".git"))
  write_fixture <- function(path, text = "SYNTHETIC FIXTURE -- not teaching data") {
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
    writeLines(text, path)
  }
  expect_error <- function(expr, pattern) {
    err <- tryCatch({ force(expr); NULL }, error = identity)
    stopifnot(inherits(err, "error"), grepl(pattern, conditionMessage(err)))
  }
  quiet <- function(expr) invisible(capture.output(force(expr)))
  make_zip <- function(path, stage, members) {
    old <- getwd()
    on.exit(setwd(old), add = TRUE)
    setwd(stage)
    stopifnot(utils::zip(path, members, flags = "-q -r") == 0L)
  }
  calls <- new.env()
  calls$TP1 <- calls$TP2 <- 0L
  ## Fail immediately if compact setup falls through to generic installers/data.
  real_download <- env$colab_download
  env$colab_download <- function(...) stop("unexpected download")
  env$colab_install_packages <- function(...) stop("unexpected package install")
  ## Stub availability, independent of packages installed on the test machine.
  unavailable <- character()
  env$requireNamespace <- function(package, quietly = TRUE) !package %in% unavailable
  assign(".colab_fixture_calls", calls, envir = .GlobalEnv)
  on.exit(rm(".colab_fixture_calls", envir = .GlobalEnv), add = TRUE)

  for (tp in c("R_TP1", "R_TP2")) {
    label <- sub("R_", "", tp)
    root <- paste0(label, "_colab")
    helper <- if (tp == "R_TP1") "setup_teaching_packages" else "setup_tp2_packages"
    tp_dir <- file.path(fixture_root, "TPs", tp)
    src <- file.path(tp_dir, "src")
    dir.create(src, recursive = TRUE)
    bundle <- file.path(tp_dir, paste0(root, "_bundle.zip"))
    stage <- file.path(fixture_root, paste0(label, "_stage"))
    files <- env$.colab_tp_data[[tp]]
    for (f in files) write_fixture(file.path(stage, f))
    write_fixture(file.path(stage, root, "utils.R"), c(
      "## SYNTHETIC helper: counts calls, never installs packages.",
      sprintf("%s <- function() { .colab_fixture_calls$%s <- .colab_fixture_calls$%s + 1L; invisible(TRUE) }",
              helper, label, label),
      "load_tp2_data <- function(...) stop('shared setup must not load data')"
    ))
    make_zip(bundle, stage, root)
    quiet(stopifnot(isTRUE(env$colab_setup(tp, install = FALSE))))
    stopifnot(calls[[label]] == 0L, normalizePath(getwd()) == normalizePath(src))
    quiet(stopifnot(isTRUE(env$colab_setup(tp, install = TRUE))))
    stopifnot(calls[[label]] == 1L)
    output <- capture.output(ok <- env$colab_status(tp))
    stopifnot(ok, any(grepl("status: READY", output)))
    quiet(stopifnot(env$colab_status()))

    unavailable <- env$.colab_tp_pkgs[[tp]][1]
    output <- capture.output(ok <- env$colab_status(tp))
    stopifnot(!ok, any(grepl("status: INCOMPLETE", output)))
    unavailable <- character()

    ## Every required runtime/metadata file must affect readiness.
    for (f in files) {
      path <- file.path(src, f)
      stopifnot(file.remove(path))
      output <- capture.output(ok <- env$colab_status(tp))
      stopifnot(!ok, any(grepl("status: INCOMPLETE", output)))
      file.copy(file.path(stage, f), path)
    }
    stopifnot(file.remove(bundle))
    quiet(stopifnot(env$colab_setup(tp, install = FALSE))) # unpacked reuse
    data <- files[2]
    stopifnot(file.remove(file.path(src, data)))
    expect_error(quiet(env$colab_setup(tp, install = FALSE)), "missing required file")
    unlink(file.path(src, root), recursive = TRUE)
    expect_error(quiet(env$colab_setup(tp, install = FALSE)), "Missing .* bundle")

    write_fixture(bundle, "not a zip")
    expect_error(quiet(env$colab_setup(tp, install = FALSE)), "Could not unpack")
    unlink(bundle)
    ## Real traversal entry, created without writing outside the fixture root.
    write_fixture(file.path(stage, "escape.txt"))
    make_zip(bundle, file.path(stage, root), "../escape.txt")
    expect_error(quiet(env$colab_setup(tp, install = FALSE)), "Could not unpack")
    stopifnot(!file.exists(file.path(tp_dir, "escape.txt")))
    unlink(bundle)
    write_fixture(file.path(stage, "wrong_root", "utils.R"))
    make_zip(bundle, stage, "wrong_root")
    expect_error(quiet(env$colab_setup(tp, install = FALSE)), "Could not unpack")
    stopifnot(!dir.exists(file.path(src, "wrong_root")))
    unlink(bundle)

    ## Valid zip with missing helper/data is an error too.
    for (missing in files[1:2]) {
      saved <- file.path(fixture_root, "saved_fixture")
      stopifnot(file.copy(file.path(stage, missing), saved, overwrite = TRUE))
      stopifnot(file.remove(file.path(stage, missing)))
      make_zip(bundle, stage, root)
      pattern <- if (missing == files[1]) "Missing .* helper" else "missing required file"
      expect_error(quiet(env$colab_setup(tp, install = FALSE)), pattern)
      unlink(bundle)
      unlink(file.path(src, root), recursive = TRUE)
      stopifnot(file.copy(saved, file.path(stage, missing)))
    }
    cat(tp, "synthetic setup/status/archive checks passed\n")
  }

  stopifnot(identical(env$.colab_tp_pkgs$R_TP1, c("glmnet", "ranger", "jsonlite")),
            identical(env$.colab_tp_pkgs$R_TP2,
                      c("jsonlite", "glmnet", "survival", "ggplot2", "ggsurvfit", "patchwork", "nnls")),
            identical(env$.colab_tp_pkgs$R_beginner,
                      c("dplyr", "knitr", "rmarkdown", "tidyr", "tibble")),
            identical(env$.colab_tp_data$R_beginner, character(0)))
  beginner <- file.path(fixture_root, "TPs", "R_beginner")
  dir.create(beginner)
  env$colab_download <- real_download
  quiet(stopifnot(env$colab_setup("R_beginner", install = FALSE)))
  stopifnot(normalizePath(getwd()) == normalizePath(beginner))
  quiet(stopifnot(env$colab_status("R_beginner")))
  unlink(file.path(beginner, "data"), recursive = TRUE)
  quiet(stopifnot(env$colab_status("R_beginner")))
  installed <- NULL
  env$colab_install_packages <- function(packages) { installed <<- packages; TRUE }
  quiet(stopifnot(env$colab_setup("R_beginner", install = TRUE)))
  stopifnot(identical(installed, env$.colab_tp_pkgs$R_beginner))
  expect_error(real_download("unknown", beginner), "Unknown data file")
  cat("R_beginner manifests and generic setup passed\n")
}
run_tests()
cat("ALL OFFLINE TESTS PASSED (synthetic fixtures cleaned up)\n")
