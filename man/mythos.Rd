\name{mythos}
\alias{mythos}
\alias{mythos_continuous}
\alias{mythos_minimum}
\title{Retrieve Mythos colour palettes}
\description{Retrieve stored colours from the original collection or its optimised variants.}
\usage{
mythos(name, n = NULL,
  variant = c("minimum_change", "original", "optimised", "reference"),
  background = c("standard", "white"), reverse = FALSE,
  interpolate = FALSE, subset = c("best", "first"))
mythos_continuous(name, n = NULL,
  variant = c("minimum_change", "reference", "optimised", "original"),
  reverse = FALSE)
mythos_minimum(name, background = c("standard", "white"))
}
\arguments{
  \item{name}{Palette name, case insensitive. Spaces or hyphens may replace underscores.}
  \item{n}{Number of colours; NULL returns the stored vector without resampling.}
  \item{variant}{Minimum-change, original artistic swatches, earlier optimised variant, or declared reference trajectory. Original and reference are the same for categorical palettes. Derived continuous designs have reference trajectories instead of original swatches.}
  \item{background}{Standard or white. White variants exist only for minimum-change categorical palettes.}
  \item{reverse}{Reverse order; cyclic reversal retains phase zero.}
  \item{interpolate}{Interpolate rather than selecting stored colours; may invalidate numerical properties. Default FALSE.}
  \item{subset}{Select categorical subset with maximum worst-view minimum distance or the first n colours. Selected colours retain their original order.}
}
\value{A character vector of opaque sRGB hexadecimal colours.}
\details{There are 50 original designs and ten derived continuous designs: 32 categorical, 17 sequential, seven diverging and four cyclic. The 64 minimum-change categorical variants pass a separation threshold of 10 across 31 simulated viewing conditions; white variants additionally pass contrast 3:1 against white. These are numerical screens, not certifications. Full continuous tables contain 256 entries (257 for diverging). Resampling, interpolation, device rendering and alpha blending can change assessed properties. Cyclic tables omit the repeated endpoint.}
\examples{
mythos("Dionysus")
mythos("Athena", n = 4, background = "white")
mythos("Eos", n = 12)
}
