# Colab tooling — teacher notes

## Sources of truth

- **TP1 Colab:** `R_TP1/src/TP1.ipynb`, a native solution-free R notebook with
  ten scaffolds and the integrated Kaggle exercise.
- **TP2 Colab:** `R_TP2/src/TP2.ipynb`, a native solution-free R notebook with
  ten scaffolds for mutation patterns, factorisation and survival.
- Export both from the current private instructor notebook, preserving manual
  edits and intentional worked examples. Remove correction/instructor-only cells,
  saved outputs/counts, private execution metadata and measured answer prose.
  Do not regenerate either native notebook from old Rmd sources.
- **R beginner:** its retained Rmd remains the converter's source of truth.
- **Galaxy:** the existing PDF/instructions are unchanged.
- **TP1/TP2 corrections (published with the release):** `R_TPx/src/TPx_solution.ipynb`
  and `R_TPx/TPx_solution.html` are derived from the private instructor notebooks:
  cover cell rewritten for students, first code cell replaced by the student
  notebook's robust setup cell (so Colab can fetch the bundle from GitHub), the
  ten `solution` cells kept with their executed outputs. The private instructor
  notebooks, validation copies and sweep scratch files stay outside the repository.

## Compact distribution

Each native notebook has a complete setup cell that accepts its matching zip in
the current directory or its parent, otherwise downloading the published bundle:

- `TPs/R_TP1/TP1_colab_bundle.zip` → `TP1_colab/`
- `TPs/R_TP2/TP2_colab_bundle.zip` → `TP2_colab/`

Setup validates archive paths/contents, installs only missing packages and loads
compact teaching data. No Drive mount, old large data cache, cBioPortal setup or
Bioconductor/reference-genome install is needed. R/IRkernel supplies the notebook
frontend. Runtime-unpacked folders and generated plots are gitignored.

The compatibility entries `colab_setup("R_TP1")` and `colab_setup("R_TP2")` clone
the repository and use the same local compact bundles. `colab_status()` checks
required files and per-practical packages. They must not call legacy Drive or
Bioconductor paths. R-beginner setup retains its five-package CRAN manifest and
bundled example data. Neither native notebook requires this compatibility clone.

The intentionally published corrections are the only answer-bearing files in the
public repository. Never put private instructor notebooks, completed validation
copies, fitted results, hidden challenge outcomes, generated predictions or rollback
archives in it. Generic supplied helper implementations are not exercise keys.

## Checks from TPs/

```sh
python3 colab/check_tp1_release.py
python3 colab/check_tp2_release.py
Rscript colab/test_colab_setup.R
bash -n colab/build_notebooks.sh
```

Release checks are Python-stdlib-only and verify scaffold tags, absence of answer
cells/saved outputs/private metadata, archive members and nested data checksums.
They also verify the published corrections: ten scaffold/solution pairs, the
solution setup cell identical to the student setup cell, no private prose or local
paths, figures retained in the HTML, and full SHA256SUMS coverage. The TP2 check
also matches setup's runtime-file integrity identifiers to the zip.
The bootstrap tests are offline and explicitly synthetic: compact TP1/TP2 READY
and INCOMPLETE states, package-helper delegation, missing/corrupt/unsafe bundles,
and R-beginner compatibility. No real Colab VM or package cold install is implied.

Validate a release in layers: static audit; clean zip-only setup and pre-exercise
exploration; then a separate **private** completed student copy filled from the
instructor corrections. Compare its numerical outputs with the verified source
instructor run. An unfilled student notebook cannot execute every dependent cell.
Never copy the completed validation notebook or its outputs into the public tree.

## Retained converter

```sh
bash colab/build_notebooks.sh student
```

This verifies and keeps **both native TP1 and TP2** and regenerates **only
R beginner**. Test it on a scratch copy so checking the build cannot alter
retained lesson files. It must not recreate removed TP2 Rmd material or the old
separate Kaggle starter. `solution` mode is reserved for a separate private
legacy answer-key checkout and refuses this native student checkout.

## Colab acceptance and publication

Before publication, upload the local student notebook and matching zip manually
to a fresh R Colab runtime; run setup and initial exploration. Complete exercises
in a private copy for end-to-end testing. After an approved commit/push, repeat
through the GitHub Colab link and let setup download the archive automatically.
Use a second/incognito account to check public access: owner sessions can hide
sharing-policy failures. Check R kernel, `status: READY`, expected data dimensions
and nonblank plots. TP1 additionally requires a valid 790-row Kaggle prediction
CSV; do not submit it automatically.

GitHub/Colab links cannot serve local changes until publication. Local R execution
and offline tests do not establish live Colab rendering or cold-start timings.
Pushes, external uploads and Kaggle submissions require explicit approval; none
is performed by these preparation scripts.
