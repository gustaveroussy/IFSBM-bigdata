# TP2 — Mutation patterns, NMF and survival

[**TP2 Colab**](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP2/src/TP2.ipynb)

## Start in Colab

1. Open **TP2 Colab** and select an **R runtime** (no GPU required).
2. Choose **File > Save a copy in Drive**; put your name in the filename.
3. Run the complete first code cell. It downloads the compact matching bundle,
   verifies its contents, installs only missing packages and prints **`status: READY`**.
4. Run the exploration cells, then complete each marked exercise in order before
   running its dependent cells. The ten scaffolds are intentionally unfinished:
   uncomment the suggested calls and replace `# YOUR WORK HERE` where present.
   The final extension supplies task comments rather than a filled call template.
5. Save your notebook regularly. After a runtime restart, rerun setup and your code
   in order: R objects and downloaded files are temporary, your saved notebook is not.

The notebook contains supplied worked examples and **ten exercises, with no
correction cells or saved results**. Run all is not appropriate for an unfinished
copy. No Google Drive mount, data authentication, cBioPortal query or reference
genome installation is needed. A personal Google account may be needed if an
institutional Workspace policy blocks Colab.

## Test an unpublished/local edition

The GitHub/Colab link only serves changes that have been published to GitHub.
To test this local edition **before publication**:

1. In Colab, choose **File > Upload notebook** and select `src/TP2.ipynb`.
2. Select R and save a personal copy in Drive.
3. Upload the matching `TP2_colab_bundle.zip` through the left Files pane, keeping
   that exact filename in the runtime's current directory.
4. Run setup and check **`status: READY`**. Run the initial data overview, mutation
   landscape and consequence donut, stopping at Exercise 1.
5. Fill the exercises one at a time; missing-object errors downstream of an
   uncompleted exercise are expected, not evidence that setup failed.

Use a fresh runtime for a changed bundle. After publication, repeat with the
**TP2 Colab** link in a fresh runtime and let setup download the zip automatically.
Local R tests do not establish live Colab rendering or cold-install timing.

## Files

- `src/TP2.ipynb`: native R student notebook, including the complete setup cell.
- `TP2_colab_bundle.zip`: compact data, documented `utils.R` helpers, source notes
  and nested checksum inventories. Unpacks into `TP2_colab/`.
- `SHA256SUMS` and `RELEASE.json`: public release integrity and export inventory.

A local R/IRkernel notebook frontend can open `src/TP2.ipynb`; setup finds the zip
one folder above it. The seven runtime packages are **jsonlite, glmnet, survival,
ggplot2, ggsurvfit, patchwork and nnls**. Their dependencies are installed through
CRAN as needed; the retired Bioconductor/genome stack is not used.

The notebook is the source of truth for this student edition. Do not regenerate
it from an older Rmd or mix it with old `lihc_mut_exp.RDS`/Drive-download materials.

## Corrections

- [TP2 solution notebook](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP2/src/TP2_solution.ipynb):
  runnable in Colab, all cells executed with their outputs. Each `solution` cell
  immediately follows the corresponding blank `scaffold` cell.
- [TP2 solution HTML](TP2_solution.html): self-contained rendered correction;
  download the file from GitHub and open it in a browser.

## Scientific scope

The supplied data are public TCGA LIHC teaching data, with OncoKB candidate genes,
verified hg19 substitution contexts and COSMIC v3.4 GRCh37 SBS96 references.
The annotation-selected mutation export has no Silent records: signature
factorisation here is educational, **not** validated exposure/HRD diagnosis.
The notebook distinguishes fixed-reference NNLS from de-novo NMF, censoring from
events, training/CV/test performance, and association from causal effects.
Preprocessing and tuning are training-only. Read the data provenance and the
limitations next to each analysis before interpreting its plots.

## Troubleshooting

- **Python runtime:** switch to R; Python cannot run this notebook's R code.
- **Download unavailable:** upload the matching zip manually as described above.
- **Integrity/version mismatch:** start a fresh runtime and use the notebook and
  zip from the same release; do not combine an old zip with a changed notebook.
- **Package installation failed:** resolve the setup error before dependent cells.
- **Object not found after an exercise:** complete/run the preceding scaffold.
- **Lost objects after disconnect:** rerun setup and completed exercises in order.
