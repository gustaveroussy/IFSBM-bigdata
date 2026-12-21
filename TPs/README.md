# TPs — UE 11: cancer genomics and predictive modelling

## Choose the practical

| Practical | Notebook or instructions | Open in Colab | Corrections |
|---|---|---|---|
| R prerequisites | `R_beginner/Rbeginner-exercices-1-3.ipynb` | [R beginner Colab](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_beginner/Rbeginner-exercices-1-3.ipynb) | `R_beginner/Rbeginner-exercices-1-3.corr.Rmd` |
| **TP1: transcriptomics, regression and classification** | `R_TP1/src/TP1.ipynb` — includes the Kaggle starter exercise | [TP1 Colab](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP1/src/TP1.ipynb) | [TP1 solution HTML](R_TP1/TP1_solution.html) · [TP1 solution notebook](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP1/src/TP1_solution.ipynb) |
| **TP2: mutation patterns, NMF and survival** | `R_TP2/src/TP2.ipynb` | [TP2 Colab](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP2/src/TP2.ipynb) | [TP2 solution HTML](R_TP2/TP2_solution.html) · [TP2 solution notebook](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP2/src/TP2_solution.ipynb) |
| Galaxy variant practical | `TP1_Galaxy/README.txt` and `TP1_Galaxy/IFSBM-TP-variants.pdf` | Use [Galaxy Europe](https://usegalaxy.eu/) | |

**TP1 and TP2 corrections are provided.** The solution notebook contains the ten
exercises with their correction cells and the executed outputs; the HTML file is
a self-contained rendering of the same correction (use **Download** on the GitHub
page and open the file in a browser). The `scaffold` cells stay blank, exactly as
in the student notebook.

## TP1 Colab and TP2 Colab: start here

Read [R_TP1/README.md](R_TP1/README.md) or [R_TP2/README.md](R_TP2/README.md)
for the matching practical's full instructions.

1. Open the notebook in Colab with an **R runtime**; no GPU is needed.
2. Select **File > Save a copy in Drive** and include your name in the filename.
3. Run the complete first code cell and wait for **`status: READY`**. It downloads
   the compact matching bundle and installs only missing packages.
4. Work through the ten exercises in order. Complete/run each marked scaffold
   before dependent cells. Neither notebook contains exercise corrections or
   saved results. Do not use Run all on an unfinished copy.

TP1 uses glmnet, ranger and jsonlite. TP2 uses jsonlite, glmnet, survival,
ggplot2, ggsurvfit, patchwork and nnls. Neither needs Drive mounting, data
authentication, cBioPortal queries or the old Bioconductor/reference-genome stack.

For an **unpublished local edition**, upload the student notebook to an R Colab
runtime, then upload its matching `TP1_colab_bundle.zip` or `TP2_colab_bundle.zip`
through the Files pane before setup. GitHub links cannot show local changes before
they are pushed. Live Colab cold-start installation times have not been measured.

The runtime is temporary: after a restart, rerun setup and your code in order.
Your saved Drive notebook persists; downloaded data and R objects do not.
Use a personal Google account if institutional Workspace policy blocks Colab.

### TP1 Kaggle / report

The challenge starts in TP1's final section. Generate a valid prediction CSV and
submit it manually using the competition information provided in class. Follow
the notebook's Homework and assessment section: submit a **rendered HTML or PDF
report**, name your exact Kaggle username, put an approach-summary table first,
and compare at least two model families and one feature-selection/engineering
strategy. Declare AI assistance and what you checked yourself. Code accompanies
the report; a bare notebook is not the assessed document. Kaggle participation is
50% of the module grade, mostly the report; rank contributes only a small fraction.

## Solutions

The corrections of the TP1 and TP2 exercises are provided as a solution notebook
(Colab, executed outputs included) and as a self-contained HTML rendering next
to each practical's README: `R_TP1/TP1_solution.{ipynb,html}` and
`R_TP2/TP2_solution.{ipynb,html}`. Read the solutions after attempting the
exercises; `scaffold` cells remain blank in the correction notebook.

## R beginner

The retained R-beginner notebook uses the shared `colab/colab_setup.R` bootstrap.
Select R, save a copy in Drive, run its preparation cell and wait for
**`status: READY`**. Its five-package CRAN environment and bundled example data
remain separate from the compact TP1/TP2 bundles.

## Galaxy

Create an account at <https://usegalaxy.eu/> and follow the retained PDF. IGV is
available at <https://software.broadinstitute.org/software/igv/download>.

The Galaxy report is **two slides with a screenshot and a caption**:

- **Your workflow** (graphical view). The caption recalls in a few words the role
  of each main step.
- **IGV view of a somatic mutation.** The caption gives the method used to obtain
  it, the somatic P value and the gene name.

## Files and troubleshooting

- Your answers belong in your own saved notebook, not the read-only GitHub original.
- TP1/TP2 helpers, data and provenance are in their matching compact zip archives.
  The retired Rmd, old data caches, shared TP2 plotting/download helpers and heavy
  environment installers are not required and have been removed.
- For local use, open the native notebook with R/IRkernel; its setup finds the zip
  in the parent folder. Do not follow old Rmd/Drive/genome-install instructions.
- A missing-object error after a scaffold often means the exercise has not been
  completed. Resolve setup missing-file/package errors before continuing.
- See [colab/README.md](colab/README.md) for teacher checks and build conventions.
