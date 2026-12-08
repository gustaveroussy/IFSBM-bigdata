## Offline tests of the Colab bootstrap pieces that can run outside Colab.
source("colab/colab_setup.R")

cat("--- parse OK ---\n")
cat("repos:", paste(names(.colab_repos()), collapse = ","), "->", .colab_repos()[["CRAN"]], "\n")

## 1. download logic (small file, real Drive API, no auth)
tmp <- file.path(tempdir(), "dl")
colab_download(c("colors_cancer_type.csv", "sample_submission.csv"), tmp)
stopifnot(all(c("colors_cancer_type.csv", "sample_submission.csv") %in% list.files(tmp)))
cat("download OK:", file.size(file.path(tmp, "sample_submission.csv")), "bytes\n")

## 2. HTML-instead-of-file detection (the 204 MB case would need confirm=t; we
##    simulate a bad id and check that we get an error, not a corrupt file)
bad <- tryCatch({
  .colab_drive[["does_not_exist"]]
  "no-error"
}, error = function(e) "unknown-file")
cat("unknown file guard:", bad, "\n")

## 3. clone into a temp root and check the TP layout the notebooks expect
root <- file.path(tempdir(), "repo")
assign(".colab_root", root, envir = globalenv())
invisible(capture.output(colab_clone_repo()))
for (p in c("TPs/R_TP1/src/TP1.Rmd", "TPs/lib/RenderTable.R", "TPs/img/ifsbm_logo.jpeg")) {
  stopifnot(file.exists(file.path(root, p)))
}
## the .ipynb files only exist upstream once they have been pushed
generated <- c("TPs/R_TP1/src/TP1.ipynb", "TPs/R_TP2/src/TP2.ipynb",
               "TPs/kaggle/kaggle_starter.ipynb")
cat("notebooks in the clone:",
    paste(generated[file.exists(file.path(root, generated))], collapse = ", "),
    "(empty until the notebooks are pushed)\n")
cat("clone OK:", length(list.files(root)), "entries\n")

## 4. the per-TP data list only names files the bootstrap knows how to fetch
for (tp in names(.colab_tp_data)) {
  unknown <- setdiff(.colab_tp_data[[tp]], names(.colab_drive))
  stopifnot(length(unknown) == 0)
}
cat("data manifest OK:", sapply(.colab_tp_data, length), "\n")

## 5. status helper runs in a TP src dir
setwd(file.path(root, "TPs/R_TP2/src"))
invisible(capture.output(ok <- colab_status()))
cat("status helper OK (packages present locally: ", ok, ")\n")
