# Colab tooling — teacher notes

## Sources of truth

- **New TP1:** `R_TP1/src/TP1.ipynb` is a native R notebook exported from the
  private, manually edited instructor notebook. Do not regenerate it with the
  old Rmd converter. The public file contains ten scaffolds, no correction cells,
  no execution outputs and no private validation artifacts. Kaggle is integrated.
- **Retained TP2 and R beginner:** their Rmd files remain the sources for the
  existing `rmd2colab.py` conversion. Their lesson files are otherwise unchanged.
- **Galaxy:** the existing PDF/instructions are unchanged.

## New TP1 distribution

The notebook's complete first cell can download
`TPs/R_TP1/TP1_colab_bundle.zip` from GitHub after publication, or use a manually
uploaded zip before publication. It unpacks `TP1_colab/` in its working directory,
sources `utils.R`, installs missing glmnet/ranger/jsonlite and loads the aligned
teaching data. A local clone opened from `src/` finds the zip in its parent folder.
No Drive mount, old full TPM matrix, cBioPortal setup or Bioconductor stack is
needed for TP1. R/IRkernel provides the notebook display infrastructure.

The shared `colab_setup("R_TP1")` entry point is retained for compatibility. It
clones the repo, unpacks the same local bundle into TP1's src directory and uses
the compact helper setup. It must not call the legacy Drive downloader or
Bioconductor installer for TP1. TP2 and R-beginner setup behavior is retained.

Never put the instructor notebook, generated predictions, hidden challenge
outcomes, private completed validation copy or rollback archive in this repository.
Generic helper documentation/examples are not an exercise answer key.

## Checks from TPs/

```sh
python3 colab/check_tp1_release.py
Rscript colab/test_colab_setup.R
bash -n colab/build_notebooks.sh
```

The release checker is Python-stdlib-only and verifies student tags, cleared
outputs, checksums and compact data manifests. The bootstrap test is offline,
using explicitly synthetic temporary fixtures: it checks compact TP1 READY and
INCOMPLETE states, avoids legacy download/install paths, and retains TP2/beginner
manifests. It does not claim that a real Colab VM was started.

A student notebook cannot execute every downstream cell until its exercises are
completed. Validate the public setup/initial exploration independently; to test
the full workflow, fill a separate **private** copy from the instructor answers
and execute it without ever copying it into the public repo.

## Colab acceptance test

Before pushing, upload the local student notebook and matching zip manually to a
fresh R runtime. After pushing, repeat through the GitHub Colab link and let setup
download the bundle automatically. Check `status: READY`, R kernel, matrix
1,526 × 3,999, initial exploration, then the completed exercises and a valid
790-row `Sample_Id,Cancer_Type` submission. Do not submit to Kaggle automatically.
Use a second/incognito Google account if testing public access; the owner's
account can hide sharing-policy failures. Cold-start installation time and live
Colab rendering remain unverified until this browser test is performed.

## Retained legacy builders

```sh
bash colab/build_notebooks.sh student
```

This validates that native TP1 exists and regenerates **only TP2 and R beginner**.
It must not overwrite native TP1 or recreate the removed separate Kaggle starter.
`solution` mode is legacy tooling for a separate private answer-key repository,
not a command to generate answers in this public checkout.

TP2 keeps its public-Drive data and larger CRAN/Bioconductor package requirements.
The converter still supports student/complete-mode chunk filtering, drops
`include=FALSE`, and turns `include_graphics` into raw-GitHub image references.
Changing shared tooling must not change the retained practicals' files or setup.

## Publication

Local files are not visible at the GitHub Colab URL until committed and pushed.
Review `git diff --stat` and the notebook/bundle audit before publishing. Repository
push, external uploads and Kaggle submissions require the instructor's approval;
none is performed by these preparation scripts.
