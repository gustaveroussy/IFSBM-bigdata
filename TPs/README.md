# TPs — UE 11: cancer genomics and predictive modelling

## Choose the practical

| Practical | Notebook or instructions | Open in Colab |
|---|---|---|
| R prerequisites | `R_beginner/Rbeginner-exercices-1-3.ipynb` | [R beginner](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_beginner/Rbeginner-exercices-1-3.ipynb) |
| **TP1: transcriptomics, regression and classification** | `R_TP1/src/TP1.ipynb` — includes the Kaggle starter exercise | [New TP1](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP1/src/TP1.ipynb) |
| TP2: NMF, mutational signatures and survival | `R_TP2/src/TP2.ipynb` | [TP2](https://colab.research.google.com/github/gustaveroussy/IFSBM-bigdata/blob/master/TPs/R_TP2/src/TP2.ipynb) |
| Galaxy variant practical | `TP1_Galaxy/README.txt` and `TP1_Galaxy/IFSBM-TP-variants.pdf` | Use [Galaxy Europe](https://usegalaxy.eu/) |

The R-beginner, TP2 and Galaxy materials remain available. The old TP1 R Markdown,
old large TP1 data cache and separate `kaggle/kaggle_starter` were superseded by
the compact TP1 student edition; their workflow should no longer be followed.

## New TP1: start here

Read [R_TP1/README.md](R_TP1/README.md) for the full instructions.

1. Open TP1 in Colab with an **R runtime**; no GPU is needed.
2. Select **File > Save a copy in Drive** and include your name in the filename.
3. Run the first code cell and wait for **`status: READY`**. It downloads the
   compact bundle and installs missing `glmnet`, `ranger` and `jsonlite` packages.
4. Work through the ten exercises in order. Fill the marked arguments before
   running later cells that depend on your models. The notebook has no exercise
   corrections and no saved results. Do not use Run all on an unfinished copy.

For an **unpublished local edition**, upload `R_TP1/src/TP1.ipynb` to Colab,
then upload the matching `R_TP1/TP1_colab_bundle.zip` through the Files pane before
running setup. GitHub links cannot show local changes before they are pushed.
A live Colab cold-start installation time has not been measured.

### Kaggle / report

The challenge starts in TP1's final section. Generate a valid prediction CSV and
submit it manually using the competition information provided in class. Follow
the notebook's Homework and assessment section: submit a **rendered HTML or PDF
report**, name your exact Kaggle username, put an approach-summary table first,
and compare at least two model families and one feature-selection/engineering
strategy. Declare AI assistance and what you checked yourself. Code accompanies
the report; a bare notebook is not the assessed document. Kaggle participation is
50% of the module grade, mostly the report; rank contributes only a small fraction.

## R beginner and TP2

These retained notebooks use the shared `colab/colab_setup.R` bootstrap. Select an
R runtime, save a copy in Drive, run their preparation cell and wait for
**`status: READY`**. Their data are downloaded from the public course Drive folder;
you do not mount your personal Drive. TP2 still needs the larger
CRAN/Bioconductor environment, so its cold setup can take substantially longer
than the compact TP1 setup. Do not run dependent cells while installation is pending.

The runtime is temporary: after a restart, rerun setup and your code in order.
Your saved Drive notebook persists; downloaded data and R objects do not.
Use a personal Google account if institutional Workspace policy blocks Colab.

## Galaxy

Create an account at <https://usegalaxy.eu/> and follow the retained PDF. IGV is
available at <https://software.broadinstitute.org/software/igv/download>.

## Files and troubleshooting

- Your answers belong in your own saved notebook, not the read-only GitHub original.
- New TP1's data and helpers are in its compact zip; TP2 retains `lib/`, `img/`,
  local/cloud environment definitions and its existing data workflow.
- A missing-object error after a scaffold often means the exercise has not been
  completed. A missing-file or package error during setup must be resolved first.
- See [colab/README.md](colab/README.md) for teacher checks and build conventions.

For advanced local use, the retained environment definitions are under
`envs_local/`. The compact TP1 requires R with glmnet, ranger, jsonlite and an
IRkernel-compatible notebook frontend; its setup can use the zip in the parent
folder when opened from `R_TP1/src/`.
