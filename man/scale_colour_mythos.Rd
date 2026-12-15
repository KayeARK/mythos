\name{scale_colour_mythos}
\alias{scale_colour_mythos}
\alias{scale_color_mythos}
\alias{scale_fill_mythos}
\title{Use Mythos in ggplot2}
\description{Create discrete or continuous ggplot2 colour and fill scales.}
\usage{
scale_colour_mythos(palette = "Athena", variant = "minimum_change",
  background = "standard", reverse = FALSE, discrete = NULL, guide = NULL, ...)
scale_color_mythos(palette = "Athena", variant = "minimum_change",
  background = "standard", reverse = FALSE, discrete = NULL, guide = NULL, ...)
scale_fill_mythos(palette = "Poseidon", variant = "minimum_change",
  background = "standard", reverse = FALSE, discrete = NULL, guide = NULL, ...)
}
\arguments{
  \item{palette}{Mythos palette name.}
  \item{variant}{Stored variant as in mythos.}
  \item{background}{Standard or white for minimum-change categorical variants.}
  \item{reverse}{Reverse palette orientation.}
  \item{discrete}{NULL infers type; TRUE for categorical and FALSE for continuous. Incompatible palette types error.}
  \item{guide}{Optional ggplot2 guide; defaults to legend or colourbar.}
  \item{...}{Further arguments to ggplot2 discrete_scale or continuous_scale, such as limits, breaks and na.value.}
}
\value{A ggplot2 Scale object.}
\details{Continuous scales select nearest stored LUT colours rather than reinterpolating them. For a meaningful diverging centre specify symmetric data limits around zero or transform the data appropriately. For cyclic data provide limits spanning exactly one period and wrap values outside that period before plotting. Data limits control mapping; the colour scale cannot infer a physical period. Use additional visual encodings for critical distinctions.}
\examples{
if (requireNamespace("ggplot2", quietly = TRUE)) {
  ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Petal.Length, colour = Species)) +
    ggplot2::geom_point() + scale_colour_mythos("Athena", background = "white")
}
}
