\name{optimise_continuous}
\alias{optimise_continuous}
\alias{assess_continuous}
\title{Optimise and assess continuous colour scales}
\description{Adapt sequential, diverging or cyclic scales by solving a finite design-point graph problem.}
\usage{
optimise_continuous(colours, type = c("sequential", "diverging", "cyclic"),
  n = if (type[1] == "cyclic") 16L else 17L,
  step_bounds = c(0.5, 1.75), opposite = 20, max_departure = 40,
  seed = 712L, candidate_sets = NULL, node_limit = 20000L, dense = FALSE)
assess_continuous(colours, type = c("sequential", "diverging", "cyclic"),
  opposite = 20)
}
\arguments{
  \item{colours}{Opaque six-digit RGB hex anchors or lookup-table colours.}
  \item{type}{Sequential, diverging (light midpoint), or cyclic (no repeated endpoint).}
  \item{n}{Number of design points; odd for diverging and even for cyclic, at least three.}
  \item{step_bounds}{Lower and upper multiples of the original mean adjacent CIEDE2000 step within each viewing condition.}
  \item{opposite}{Minimum endpoint separation for diverging or antipodal separation for cyclic. Diverging mirrored-arm constraints also increase linearly with distance from centre.}
  \item{max_departure}{Maximum perceptual departure at design points, not a dense-table cap.}
  \item{seed}{Candidate-generation seed.}
  \item{candidate_sets}{Optional list of candidate colours per sampled design point, original sampled colour included.}
  \item{node_limit}{Node budget per search call.}
  \item{dense}{Attempt display-grid refinement after design-point optimisation.}
}
\value{optimise_continuous returns solver status and certificates, reference design points and on success colours, LUT, dense_status and dense_metrics. assess_continuous returns uniqueness, lightness violations, opposite margin, maximum step ratio and worst-view step coefficient of variation.}
\details{Sequential lightness may increase or decrease; diverging requires a light centre. A cyclic table contains unique phase samples on a half-open interval. The finite design-point certificates do not extend to dense interpolation or the complete RGB space. Dense refinement targets monotonicity and opposite separation; it need not preserve design-point step bounds or fidelity cap. Check dense_status and dense_metrics before use. A status of interpolation_only is not a display-level certificate.}
\examples{
assess_continuous(mythos_continuous("Eos"), "sequential")
assess_continuous(mythos_continuous("Helios_cyclic"), "cyclic")
}
