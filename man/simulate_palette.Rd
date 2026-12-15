\name{simulate_palette}
\alias{simulate_palette}
\alias{show_palette}
\title{Simulate and display colour swatches}
\description{Preview colours under published discrete colour vision simulation matrices or greyscale.}
\usage{
simulate_palette(colours, vision = c("normal", "protan", "deutan", "tritan", "greyscale"),
  severity = 1)
show_palette(colours, vision = "normal", severity = 1,
  labels = length(colours) <= 12L, main = NULL)
}
\arguments{
  \item{colours}{Opaque six-digit RGB hex colours.}
  \item{vision}{Viewing condition or luminance-matched greyscale.}
  \item{severity}{Severity between 0 and 1 rounded to the nearest published tenth; ignored for greyscale or normal.}
  \item{labels}{Add hex labels to swatches.}
  \item{main}{Optional plot title.}
}
\value{simulate_palette returns a hex vector. show_palette draws a base graphics swatch strip and invisibly returns the simulated vector.}
\details{Simulation is a model of colour vision, not a representation of every observer.}
\examples{
simulate_palette(mythos("Athena"), "deutan")
show_palette(mythos("Athena"))
}
