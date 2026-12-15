# Validation record

## v0.8.0 (15 December 2026)

Author-supplied macOS arm64 R 4.5.1 `R CMD check --as-cran` log: 0 errors, 0 warnings, 4 notes. Catalogue, parity and scale tests, all vignette builds, documentation and PDF manual passed. Notes: new submission, stray Rplots.pdf, local palette function names, old HTML Tidy. Author subsequently reports only one note after applying the fixes. The latest one-note log was not supplied; its contents are not inferred. Earlier 18 native R parity checks and 168 comparator exports passed. Original logs and frozen benchmark archives remain in the private development record.

## v0.8.1

Static comparison confirms that solver and all palette/matrix data files are byte-identical to v0.8.0, as are all numerical parity fixtures. Metadata and historical catalogue, gallery, minor ggplot callback renaming, ignore patterns, release documentation and CI changed. This environment has no R runtime. A fresh R CMD build/check and CI run are required for this version; previous runtime checks do not certify new changes. This release is not a CRAN submission or a published GitHub release.