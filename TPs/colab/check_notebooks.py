#!/usr/bin/env python3
"""
check_notebooks.py -- execute the code cells of the generated Colab notebooks
with a local R interpreter, to catch conversion mistakes before the class.

Cells are executed in order in a single R session (like in Colab) so that
objects created by one cell are visible to the next. Three kinds of cells are
skipped by design:

  * the bootstrap cell (it clones the repository into /content and installs
    packages, which only makes sense inside Colab),
  * cells containing the "YOUR WORK HERE" placeholder, which are syntactically
    incomplete on purpose,
  * cells after a skipped cell that depend on the objects it would have
    created (they are reported, not treated as failures -- check them by hand).

Usage
-----
    python3 check_notebooks.py ../../R_TP1/src/TP1.ipynb \
        --rscript /path/to/r_tp/bin/Rscript
"""

import argparse
import json
import os
import subprocess
import sys
import tempfile

DRIVER = r"""
args <- commandArgs(trailingOnly = TRUE)
cells <- readRDS(args[1])
options(warn = 1)
for (i in seq_along(cells)) {
  cat(sprintf("\n===== CELL %d =====\n", i))
  res <- tryCatch({
    withVisible(eval(parse(text = cells[[i]]), envir = globalenv()))
    "ok"
  }, error = function(e) paste("ERROR:", conditionMessage(e)))
  cat(sprintf("[%s]\n", res))
}
"""


def load(ipynb):
    with open(ipynb, encoding="utf-8") as fh:
        nb = json.load(fh)
    cells, skipped = [], []
    for i, cell in enumerate(nb["cells"]):
        if cell["cell_type"] != "code":
            continue
        src = "".join(cell["source"])
        if i == 1 or "raw.githubusercontent.com" in src.split("\n")[0]:
            skipped.append((i, "bootstrap"))
            continue
        if "YOUR WORK HERE" in src:
            skipped.append((i, "placeholder"))
            continue
        cells.append(src)
    return cells, skipped


def main(argv=None):
    p = argparse.ArgumentParser()
    p.add_argument("notebooks", nargs="+")
    p.add_argument("--rscript", default="Rscript")
    p.add_argument("--timeout", type=int, default=3600)
    p.add_argument("--cwd", default=None,
                   help="working directory (default: the notebook's directory); "
                        "use TPs/R_TPx/src for notebooks whose bootstrap does setwd()")
    args = p.parse_args(argv)

    rc = 0
    for ipynb in args.notebooks:
        cells, skipped = load(ipynb)
        workdir = os.path.abspath(args.cwd) if args.cwd else os.path.dirname(os.path.abspath(ipynb))
        print(f"\n########## {ipynb} ##########")
        print(f"{len(cells)} executable cells, {len(skipped)} skipped")
        with tempfile.TemporaryDirectory() as tmp:
            rds = os.path.join(tmp, "cells.rds")
            script = os.path.join(tmp, "driver.R")
            # write cells as an R character vector via dput to avoid escaping issues
            r_write = (
                "cells <- readLines('%s.cells', warn = FALSE)\n"
                "sep <- '<<<CELL>>>'\n"
                "txt <- paste(cells, collapse = '\\n')\n"
                "parts <- strsplit(txt, sep, fixed = TRUE)[[1]]\n"
                "saveRDS(parts, '%s')\n"
            )
            with open(rds + ".cells", "w", encoding="utf-8") as fh:
                fh.write("\n<<<CELL>>>\n".join(cells))
            with open(script, "w", encoding="utf-8") as fh:
                fh.write(DRIVER)
            subprocess.run([args.rscript, "--vanilla", "-e", r_write % (rds, rds)],
                           check=True, cwd=workdir)
            proc = subprocess.run([args.rscript, "--vanilla", script, rds],
                                  cwd=workdir, capture_output=True, text=True,
                                  timeout=args.timeout)
        out = proc.stdout + proc.stderr
        errors = [ln for ln in out.splitlines() if ln.startswith("[ERROR:")]
        print(out[-4000:] if len(out) > 4000 else out)
        if proc.returncode != 0 or errors:
            rc = 1
            print(f"--> {len(errors)} failing cell(s)")
    return rc


if __name__ == "__main__":
    sys.exit(main())
