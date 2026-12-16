#!/usr/bin/env bash
# Keep native student TP notebooks and regenerate retained R Markdown sources.
#
#   bash build_notebooks.sh student     # in IFSBM-bigdata
#   bash build_notebooks.sh solution    # in IFSBM-bigdata-solutions
#
# Solution mode is only for the separate private legacy answer repository.
set -euo pipefail

mode="${1:-student}"
here="$(cd "$(dirname "$0")" && pwd)"
tps="$(cd "$here/.." && pwd)"
py="${PYTHON:-python3}"

mk() { # rmd, out, tp
  "$py" "$here/rmd2colab.py" "$tps/$1" -o "$tps/$2" --mode "$mode" --tp "$3"
}

if [ "$mode" = "student" ]; then
  for tp in TP1 TP2; do
    native="$tps/R_$tp/src/$tp.ipynb"
    if [ ! -f "$native" ]; then
      echo "ERROR: native student notebook not found: $native" >&2
      echo "Restore R_$tp/src/$tp.ipynb; it is manually authored and cannot be regenerated from Rmd." >&2
      exit 1
    fi
    echo "Keeping native student notebook: $native"
  done
  mk "R_beginner/Rbeginner-exercices-1-3.Rmd" "R_beginner/Rbeginner-exercices-1-3.ipynb" "R_beginner"
elif [ "$mode" = "solution" ]; then
  if [ -f "$tps/R_TP1/src/TP1.ipynb" ] || [ -f "$tps/R_TP2/src/TP2.ipynb" ]; then
    echo "ERROR: refusing to generate answers in a checkout containing native student notebooks." >&2
    echo "Use solution mode only in the separate private legacy answer repository." >&2
    exit 1
  fi
  mk "R_TP1/src/TP1_Solution.Rmd"           "R_TP1/src/TP1_solution.ipynb"           "R_TP1"
  mk "R_TP2/src/TP2_solution.Rmd"           "R_TP2/src/TP2_solution.ipynb"           "R_TP2"
  mk "R_beginner/Rbeginner-exercices-1-3.corr.Rmd" "R_beginner/Rbeginner-exercices-1-3_solution.ipynb" "R_beginner"
  if [ -f "$tps/R_TP2/src/TP_NN_Solution.Rmd" ]; then
    mk "R_TP2/src/TP_NN_Solution.Rmd"       "R_TP2/src/TP_NN_solution.ipynb"         "R_TP2"
  fi
else
  echo "usage: $0 [student|solution]" >&2
  exit 2
fi
