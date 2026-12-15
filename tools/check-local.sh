#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
Rscript --vanilla -e 'print(sessionInfo()); stopifnot(requireNamespace("ggplot2",quietly=TRUE),requireNamespace("knitr",quietly=TRUE),requireNamespace("rmarkdown",quietly=TRUE),rmarkdown::pandoc_available(),nzchar(Sys.which("pdflatex")))'
R CMD build .
_R_CHECK_SYSTEM_CLOCK_=false R CMD check --as-cran mythos_0.8.1.tar.gz
