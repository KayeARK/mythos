# mythos <img src="https://raw.githubusercontent.com/KayeARK/mythos/main/website/assets/mythos-logo.png" align="right" alt="Mythos logo" width="125" />

Mythos is an R package containing 60 colour palettes inspired by Greek and Roman mythology. Each palette is accompanied by a quotation or a summary of a passage from classical literature, with a short explanation of the choice of colours.

The package also provides tools for assessing and adjusting colour palettes. The aim is to improve distinguishability under simulated colour vision deficiencies while changing the original colours as little as possible.

[Palette gallery and methods](https://kayeark.github.io/mythos/) · [Report an issue](https://github.com/KayeARK/mythos/issues)

## Installation

Mythos is not yet on CRAN. Install the development version from GitHub:

```r
# install.packages("remotes")
remotes::install_github("KayeARK/mythos")
library(mythos)
```

Alternatively, run `R CMD INSTALL .` from a local copy of the repository. R 4.1 or later is required. The palette and optimisation functions do not require Python or additional R packages. Install `ggplot2` separately to use the plotting scales.

## Palettes

The collection includes categorical (32), sequential (17), diverging (7) and cyclic (4) palettes.

```r
mythos_names()
mythos_names("sequential")
mythos_info("Athena")
show_palette(mythos("Athena"))
```

The default colours are the minimum-change versions. For categorical palettes, the original colours and a version with additional contrast against white are also available.

```r
mythos("Athena")
mythos("Athena", variant = "original")
mythos("Athena", background = "white")
mythos("Athena", n = 3, background = "white")
```

For continuous scales, `mythos("Eos")` returns the stored colour table and `mythos("Eos", variant = "reference")` returns the unadjusted reference gradient. Cyclic tables omit the repeated endpoint. Resampling and interpolation can change the measured properties of a palette.

## Using ggplot2

```r
library(ggplot2)

ggplot(iris, aes(Sepal.Length, Petal.Length,
                 colour = Species, shape = Species)) +
  geom_point(size = 2) +
  scale_colour_mythos("Athena", background = "white") +
  theme_classic()

ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
  geom_raster() +
  scale_fill_mythos("Poseidon") +
  theme_minimal()
```

For diverging data, choose limits symmetric about the intended midpoint (for example, `scale_fill_mythos("Scylla_Charybdis", limits = c(-2, 2))` for anomalies around zero). For cyclic data, specify a complete period (for example, `scale_colour_mythos("Helios_cyclic", limits = c(0, 24))` for hours of the day).

## Assessing and adjusting colours

Colour differences are measured using CIEDE2000. For categorical palettes, the optimiser chooses a replacement for each original colour from a finite candidate set. It minimises the largest perceptual change to any colour, then the total change among solutions tied on the first objective. Pairwise separation is checked under typical vision and ten severities each of protan, deutan and tritan colour vision deficiency (31 conditions in total).

```r
p <- mythos("Athena", variant = "original")
assess_palette(p)
compare_palettes(p, mythos("Athena"))

fit <- optimise_palette(p, min_separation = 10,
                        background = "#FFFFFF", min_contrast = 3,
                        max_departure = 40)
if (fit$status == "ok") {
  show_palette(fit$colours)
  print(fit$metrics)
}
```

The white-background option adds a luminance contrast requirement of 3:1 under typical vision; white is not added as a palette colour. The separation target of 10 and the contrast target of 3:1 are numerical screening criteria, not guarantees of accessibility. Use labels, shapes and line styles where appropriate.

Continuous optimisation works at sampled design points, with constraints on neighbouring colour differences and, where appropriate, lightness ordering and the separation of opposing colours. Sequential scales require consistent lightness ordering, diverging scales have a light midpoint and constraints between mirrored arms, and cyclic scales close the loop and separate opposite phases. A separate refinement stage can address problems caused by rounding to RGB values.

```r
assess_continuous(mythos("Eos"), type = "sequential")
fit <- optimise_continuous(mythos("Eos", variant = "reference"),
                           type = "sequential", dense = TRUE)
fit$status
fit$dense_status
```

Optimality certificates apply only to the finite candidate sets searched, up to numerical tolerance. An infeasible candidate set does not establish infeasibility over all RGB colours; a search limit leaves the result unresolved. Design-point certificates do not extend to the dense colour table. Check the returned status and measurements before using a newly optimised palette.

## Documentation and validation

The [website](https://kayeark.github.io/mythos/) contains the interactive gallery, source references, worked examples and a more detailed explanation of the methods. R help pages and vignettes are also included in the package:

```r
help(package = "mythos")
browseVignettes("mythos")
```

The repository includes tests for palette retrieval, colour measurements, independent solver parity and ggplot2 integration. See [VALIDATION.md](https://github.com/KayeARK/mythos/blob/main/VALIDATION.md) for the recorded checks and their scope. Comparative benchmark summaries are in `inst/extdata/`.

The colour vision simulations use the model of [Machado et al. (2009)](https://doi.org/10.1109/TVCG.2009.113). Perceptual differences use the CIEDE2000 formulation described by [Sharma et al. (2005)](https://doi.org/10.1002/col.20070).

## Citation and licence

Use `citation("mythos")` for the package citation. Mythos is distributed under the [MIT licence](https://github.com/KayeARK/mythos/blob/main/LICENSE.md). Classical quotations retain their historical provenance; see [THIRD_PARTY.md](https://github.com/KayeARK/mythos/blob/main/THIRD_PARTY.md) for attribution and rights information. The colours are modern interpretations, not historical reconstructions.
