#!/usr/bin/env bash
# Regenerate the Google Colab notebooks (.ipynb) from the R Markdown sources.
#
#   bash build_notebooks.sh student     # in IFSBM-bigdata
#   bash build_notebooks.sh solution    # in IFSBM-bigdata-solutions
#
# Run it after every change to the .Rmd files, then commit the .ipynb.
set -euo pipefail

mode="${1:-student}"
here="$(cd "$(dirname "$0")" && pwd)"
tps="$(cd "$here/.." && pwd)"
py="${PYTHON:-python3}"

mk() { # rmd, out, tp
  "$py" "$here/rmd2colab.py" "$tps/$1" -o "$tps/$2" --mode "$mode" --tp "$3"
}

if [ "$mode" = "student" ]; then
  mk "R_TP1/src/TP1.Rmd"                    "R_TP1/src/TP1.ipynb"                    "R_TP1"
  mk "R_TP2/src/TP2.Rmd"                    "R_TP2/src/TP2.ipynb"                    "R_TP2"
  mk "R_beginner/Rbeginner-exercices-1-3.Rmd" "R_beginner/Rbeginner-exercices-1-3.ipynb" "R_beginner"
  mk "kaggle/kaggle_starter.Rmd"             "kaggle/kaggle_starter.ipynb"             "R_TP1"
elif [ "$mode" = "solution" ]; then
  mk "R_TP1/src/TP1_Solution.Rmd"           "R_TP1/src/TP1_solution.ipynb"           "R_TP1"
  mk "R_TP2/src/TP2_solution.Rmd"           "R_TP2/src/TP2_solution.ipynb"           "R_TP2"
  mk "R_beginner/Rbeginner-exercices-1-3.corr.Rmd" "R_beginner/Rbeginner-exercices-1-3_solution.ipynb" "R_beginner"
  [ -f "$tps/R_TP2/src/TP_NN_Solution.Rmd" ] && \
    mk "R_TP2/src/TP_NN_Solution.Rmd"       "R_TP2/src/TP_NN_solution.ipynb"         "R_TP2"
else
  echo "usage: $0 [student|solution]" >&2
  exit 2
fi
