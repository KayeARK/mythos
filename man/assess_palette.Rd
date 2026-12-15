\name{assess_palette}
\alias{assess_palette}
\alias{compare_palettes}
\title{Assess categorical colour separation and fidelity}
\description{Evaluate pairwise colour separation and departure under simulated colour vision.}
\usage{
assess_palette(colours, reference = colours, background = "#FFFFFF")
compare_palettes(original, modified, background = "#FFFFFF")
}
\arguments{
  \item{colours}{At least two opaque six-digit RGB hex colours.}
  \item{reference}{Reference hex colours with identical length and position identities.}
  \item{background}{One R colour name or hex colour for typical-vision contrast.}
  \item{original}{Original reference vector.}
  \item{modified}{Modified vector of the same length and order.}
}
\value{assess_palette returns a list of minimum separation, per-view separation, maximum and mean CIEDE2000 departure, minimum background contrast, and number of changed colours. compare_palettes returns original and modified assessments.}
\details{The simulation grid uses typical vision and ten severities each of protanomaly, deuteranomaly and tritanomaly. Values are evaluated using CIEDE2000 in CIELAB after clipping transformed linear sRGB to gamut. Contrast is assessed in typical vision. Thresholds are design heuristics and not human perception guarantees.}
\examples{
p <- mythos("Athena", variant = "original")
compare_palettes(p, mythos("Athena"))
}
