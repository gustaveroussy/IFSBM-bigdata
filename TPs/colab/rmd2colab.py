#!/usr/bin/env python3
"""
rmd2colab.py -- convert an IFSBM R Markdown notebook into a Google Colab
notebook (.ipynb, R kernel).

The Rmd files remain the canonical source (they are still knitted to HTML
with RStudio/knitr). This script produces the Colab mirror, which:

  * keeps the markdown narrative verbatim,
  * keeps only the chunks that the target audience should see
    (student vs. solution), honouring the `eval=student_mode` /
    `eval=complete_mode` / `include=FALSE` conventions of the TPs,
  * prepends a bootstrap cell that clones the repository, installs the
    packages and downloads the data (TPs/colab/colab_setup.R),
  * writes nbformat 4 metadata so that Colab opens it with the R runtime.

Usage
-----
    python3 rmd2colab.py ../../R_TP1/src/TP1.Rmd  -o ../../R_TP1/src/TP1.ipynb \
            --mode student --tp R_TP1 --title "TP I -- Supervised classification"

Regenerate all notebooks from the TPs/ directory:

    bash ../colab/build_notebooks.sh
"""

import argparse
import json
import re
import sys

BOOTSTRAP_URL = (
    "https://raw.githubusercontent.com/gustaveroussy/IFSBM-bigdata/master/"
    "TPs/colab/colab_setup.R"
)

CHUNK_START = re.compile(r"^```\{r(.*)\}\s*$")
CHUNK_END = re.compile(r"^```\s*$")
OPT = re.compile(r"""([A-Za-z_][\w.]*)\s*=\s*("(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'|[^,]+)""")
INLINE_R = re.compile(r"`r ([^`]+)`")
INCLUDE_GRAPHICS = re.compile(r"knitr::include_graphics\(\s*['\"]([^'\"]+)['\"]\s*\)")


def parse_options(header):
    """'fig.cap="a, b", eval=student_mode' -> {'fig.cap': '"a, b"', ...}"""
    opts = {}
    for key, value in OPT.findall(header):
        opts[key.strip()] = value.strip()
    # chunk label: leading token without '='
    label = None
    first = header.split(",")[0].strip()
    if first and "=" not in first:
        label = first
    return label, opts, bool(first and "=" not in first)


def truthy(value):
    return str(value).strip().strip('"').strip("'").upper() in {"TRUE", "T"}


def falsy(value):
    return str(value).strip().strip('"').strip("'").upper() in {"FALSE", "F", "FALSE."}


def convert(text, mode, default_include):
    """Split an Rmd document into (kind, payload) blocks."""
    lines = text.split("\n")
    blocks, buf = [], []
    i = 0

    while i < len(lines):
        line = lines[i]
        m = CHUNK_START.match(line)
        if not m:
            buf.append(line)
            i += 1
            continue

        if buf:
            blocks.append(("md", "\n".join(buf)))
            buf = []

        _, opts, _ = parse_options(m.group(1))
        code = []
        i += 1
        while i < len(lines) and not CHUNK_END.match(lines[i]):
            code.append(lines[i])
            i += 1
        i += 1  # skip closing fence

        include = opts.get("include")
        if include is None:
            included = default_include
        else:
            included = not falsy(include)

        ev = opts.get("eval")
        if include is not None and falsy(include):
            included = False
        if ev is not None and not truthy(ev) and not falsy(ev) and mode == "student":
            if str(ev).strip() == "complete_mode":
                included = False
            elif str(ev).strip() == "student_mode":
                included = included
        if ev is not None and falsy(ev) and mode != "solution":
            included = False

        if included:
            code_txt = "\n".join(code)
            if mode == "solution" and "YOUR WORK HERE" in code_txt:
                # scaffolding for the students; the answer lives in the
                # corresponding eval=complete_mode chunk of the solution file
                continue
            graphics = INCLUDE_GRAPHICS.findall(code_txt)
            if graphics and len(code_txt.strip().splitlines()) <= 2 * len(graphics):
                # display-only chunk: render as a real image in the notebook
                for path in graphics:
                    path = path.strip("'\"")
                    path = re.sub(r"^(\.\./)+", "", path)
                    blocks.append(("md", f"![](https://raw.githubusercontent.com/"
                                         f"gustaveroussy/IFSBM-bigdata/master/TPs/{path})"))
            else:
                blocks.append(("code", code_txt))

    if buf:
        blocks.append(("md", "\n".join(buf)))
    return blocks


def strip_yaml(text):
    """Remove the YAML header and return (body, title, subtitle)."""
    title = subtitle = None
    m = re.match(r"^---\n(.*?)\n---\n?", text, re.S)
    if not m:
        return text, title, subtitle
    yaml = m.group(1)
    for line in yaml.split("\n"):
        if line.startswith("title:"):
            title = line.split(":", 1)[1].strip().strip('"')
        elif line.startswith("subtitle:"):
            subtitle = line.split(":", 1)[1].strip().strip('"')
    return text[m.end():], title, subtitle


def clean_markdown(md):
    md = INLINE_R.sub(lambda m: "# References {-}" if "References" in m.group(1) else "", md)
    return md.strip("\n")


def build(text, mode, tp, title, subtitle=None):
    body, yaml_title, yaml_subtitle = strip_yaml(text)
    default_include = mode == "solution" or "opts_chunk$set(include=FALSE)" not in body
    blocks = convert(body, mode, default_include)

    title = title or yaml_title or tp
    cells = []

    header = [f"# {title}", ""]
    if subtitle or yaml_subtitle:
        header += [f"*{subtitle or yaml_subtitle}*", ""]
    header += [
        "**Google Colab version.** Run the setup cell below once at the beginning of "
        "each session (it takes 5-20 minutes the first time, mostly to install "
        "Bioconductor packages), then work through the notebook and run the cells "
        "with `Shift+Enter`.",
        "",
        "> Your work is saved automatically in **your own Google Drive** once you have "
        "chosen *File > Save a copy in Drive*. Check the tab title: it must show your "
        "copy, not the read-only original.",
    ]
    if mode == "solution":
        header += ["", "> **Solution notebook -- not for distribution to students.**"]
    cells.append(("md", "\n".join(header)))
    cells.append((
        "code",
        f'source("{BOOTSTRAP_URL}")\ncolab_setup("{tp}")\ncolab_status()',
    ))
    cells.extend(blocks)

    nb_cells = []
    for kind, payload in cells:
        if kind == "md":
            payload = clean_markdown(payload)
            if not payload:
                continue
            nb_cells.append({
                "cell_type": "markdown",
                "metadata": {},
                "source": payload.splitlines(keepends=True),
            })
        else:
            nb_cells.append({
                "cell_type": "code",
                "execution_count": None,
                "metadata": {},
                "outputs": [],
                "source": payload.splitlines(keepends=True),
            })

    notebook = {
        "nbformat": 4,
        "nbformat_minor": 0,
        "metadata": {
            "colab": {"provenance": [], "toc_visible": True},
            "kernelspec": {"name": "ir", "display_name": "R", "language": "R"},
            "language_info": {"name": "R"},
        },
        "cells": nb_cells,
    }
    return notebook


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__,
                                formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("rmd")
    p.add_argument("-o", "--output", required=True)
    p.add_argument("--mode", choices=["student", "solution"], default="student")
    p.add_argument("--tp", default="R_TP1")
    p.add_argument("--title", default=None)
    p.add_argument("--subtitle", default=None)
    args = p.parse_args(argv)

    with open(args.rmd, encoding="utf-8") as fh:
        text = fh.read()

    nb = build(text, args.mode, args.tp, args.title, args.subtitle)
    with open(args.output, "w", encoding="utf-8") as fh:
        json.dump(nb, fh, ensure_ascii=False, indent=1)
        fh.write("\n")

    n_md = sum(c["cell_type"] == "markdown" for c in nb["cells"])
    n_code = len(nb["cells"]) - n_md
    print(f"{args.output}: {n_md} markdown + {n_code} code cells (mode={args.mode})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
