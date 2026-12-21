# TP1 — cancer transcriptomics, regression and classification

[Open TP1 in Google Colab](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP1/src/TP1.ipynb)

This student edition contains ten exercises and no exercise corrections or saved
execution outputs. The Kaggle introduction is integrated into the final section;
there is no separate starter notebook to download. The exercise corrections are
published separately: [TP1 solution notebook in Colab](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP1/src/TP1_solution.ipynb)
and [TP1 solution HTML](TP1_solution.html).

## Run in Colab

1. Open the link above. Select an **R runtime** under `Runtime > Change runtime type` if necessary; no GPU is needed.
2. Select **File > Save a copy in Drive**, and put your name in the notebook filename.
3. Run the first code cell. It downloads `TP1_colab_bundle.zip` from this repository,
   unpacks the helpers/data, installs any missing `glmnet`, `ranger` and `jsonlite`,
   and ends with **`status: READY`**.
4. Run the inspection/exploration cells, then complete each exercise before
   running its dependent display cells. In scaffold cells, uncomment the prepared
   call lines and fill `# YOUR WORK HERE` or `__FILL__`. The LIHC extension supplies
   task comments only. **Run all is not a valid test of an unfinished practical.**
5. Save your answers in the notebook. Repeat setup after starting a fresh runtime.

Cold-start installation time in an actual Colab VM has not been measured. This
TP uses the compact CRAN setup, not the old TP1 Bioconductor/GDC workflow.

### Manual upload / testing an unpublished local revision

The GitHub/Colab link always shows the last **pushed** edition, not local changes.
To test a local edition before publication:

1. Open <https://colab.research.google.com/> and upload `src/TP1.ipynb` using
   **File > Upload notebook** (or the opening dialog's Upload tab).
2. Select an R runtime and save a copy in Drive.
3. Upload the matching **`TP1_colab_bundle.zip`** through Colab's **Files** pane
   before running the first cell. It will use that archive instead of downloading.
4. Run setup and check `status: READY`; the loaded matrix should have
   **1,526 patients and 3,999 genes**. Run the initial exploration through the
   first exercise. Complete the exercises to test the rest of the workflow.

Do not mount Google Drive for data access. If setup reports a missing/invalid
bundle, confirm that you uploaded the zip next to the notebook's working files
and restart with a fresh runtime if you had an older helper version loaded.

## Files

- `src/TP1.ipynb`: student R notebook; the authoritative student artifact.
- `TP1_colab_bundle.zip`: compact expression data, fixed split, Kaggle data,
  helper code, function reference and the supplied composition figure/PDF.
- `SHA256SUMS`, `RELEASE.json`: integrity checks and student-release inventory.

The bundle does not include full TPM matrices, hidden challenge outcomes,
completed exercise notebooks, benchmark reports or generated predictions.
Generic helper/API usage examples are documentation, not exercise corrections.

## Kaggle and the assessed report

The final section constructs the first prediction file after you complete the
fitting exercise. Submit `submission.csv` manually to the competition edition
provided in class. Expected schema: **`Sample_Id,Cancer_Type`**, one row for each
of the **790** challenge identifiers in template order. Never use hidden labels.

Follow the notebook's **Homework and assessment** section. The assessed document
is a **rendered HTML or PDF report**, not a bare notebook. Put the exact Kaggle
username in its header; start with an approach-summary table, compare at least
two model families and at least one feature-selection/engineering strategy, and
state what AI assistance you used and what you verified yourself. Kaggle
participation is 50% of the module grade; the report is most of that share and
leaderboard position only a small fraction. Code is an appendix or linked archive.

## Corrections

- [TP1 solution notebook](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP1/src/TP1_solution.ipynb):
  runnable in Colab, all cells executed with their outputs. Each `solution` cell
  immediately follows the corresponding blank `scaffold` cell.
- [TP1 solution HTML](TP1_solution.html): self-contained rendered correction;
  download the file from GitHub and open it in a browser.

## Local integrity check

From `TPs/`:

```sh
python3 colab/check_tp1_release.py
```

This checks the student-cell inventory, absence of saved outputs/corrections,
archive integrity and data hashes. It does not complete the exercises or claim a
live Colab test.
