# Attribution and rights

Mythos original code, original palette designs and editorial prose: licensed under the MIT licence. See LICENSE and LICENSE.md in the repository. Historical quotations retain their historical provenance and are not relicensed by Mythos.

* Machado, Oliveira & Fernandes (2009), doi:10.1109/TVCG.2009.113: 31 numerical simulation matrices (identity plus 30 nonzero severities). Source: https://www.inf.ufrgs.br/~oliveira/pubs_files/CVD_Simulation/CVD_Simulation.html . Cross-reference: MIT-licensed Colorspacious, https://github.com/njsmith/colorspacious/blob/master/colorspacious/cvd.py . The upstream MIT notice is included conservatively in inst/COPYRIGHTS/colorspacious-MIT.txt; no Python implementation is bundled. The upstream notice covers Colorspacious's distribution, not an independent grant by the original paper authors. Numerical coefficients are factual model outputs.
* Sharma, Wu & Dalal (2005), doi:10.1002/col.20070: CIEDE2000 mathematical formula and published numerical test pair. R implementation is original to this project.
* `tests/fixtures/parity.R` includes four external reference palettes named BottleRocket1, Darjeeling1, IsleofDogs1, FrenchDispatch, from the MIT-licensed `wesanderson` package (Karthik Ram et al., v0.3.7; https://github.com/karthik/wesanderson). Included only for reproducibility; the MIT notice is in inst/COPYRIGHTS/wesanderson-MIT.txt. No film artwork is included.
* Classical source records and quotation rights screening: `extdata/classical_sources.csv`; see the repository's HISTORICAL_AUDIT.md. All displayed excerpts are short historical English texts; no modern translation is knowingly reproduced. Original editorial paraphrases are labelled. This is UK/US screening, not blanket legal advice. Linked websites retain their own terms; no digitised pages or artwork bundled.
* Benchmark summary CSVs contain calculated metrics, not third-party palette tables. Raw comparator archives are not distributed with Mythos. 

The upstream table was re-inspected on 15 December 2026, including the previously corrected deutan 80% coefficient row. The release preserves the validated 31 matrices and their index order.
