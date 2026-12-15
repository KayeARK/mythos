\name{optimise_palette}
\alias{optimise_palette}
\alias{palette_frontier}
\title{Minimum-change categorical optimisation}
\description{Choose one candidate colour per original colour to satisfy separation and optional constraints while minimising maximum then total perceptual departure.}
\usage{
optimise_palette(colours, min_separation = 10, background = NULL,
  min_contrast = 3, max_departure = 40, fixed_colours = integer(),
  preserve_hue = FALSE, preserve_order = FALSE, seed = 621L,
  candidate_sets = NULL, node_limit = 20000L)
palette_frontier(colours, targets = c(5, 8, 10, 15, 20), ...)
}
\arguments{
  \item{colours}{At least two opaque six-digit RGB hex colours.}
  \item{min_separation}{Required minimum CIEDE2000 separation across the full 31-condition simulation grid.}
  \item{background}{NULL to omit contrast constraints; otherwise a single opaque background colour.}
  \item{min_contrast}{Minimum contrast ratio in typical vision against background.}
  \item{max_departure}{Maximum CIEDE2000 distance from each original colour.}
  \item{fixed_colours}{Integer positions whose original colours must remain unchanged.}
  \item{preserve_hue}{Constrain sufficiently chromatic reference colours to hue displacement at most 15 degrees and candidate chroma at least 5.}
  \item{preserve_order}{Preserve weak typical-vision relative lightness ordering for unequal original pairs.}
  \item{seed}{Candidate generation seed. The caller RNG state is restored.}
  \item{candidate_sets}{Optional list of candidate hex vectors, one per original colour. Original colours are automatically included.}
  \item{node_limit}{Maximum recursion nodes per search call; not a wall time or global limit.}
  \item{targets}{Separation targets for the frontier.}
  \item{...}{Additional arguments passed to optimise_palette.}
}
\value{A list with status, certificate flags, node count and, on success, colours and metrics. palette_frontier returns one such list per target, in target order.}
\details{Status ok is feasible; pool_empty and pool_infeasible refer only to the finite candidate domain; search_limit denotes an unresolved search. primary_cert and secondary_cert concern finite-domain optima up to numerical tolerance, never global RGB-space optimality. Check status before using colours. A false certificate does not invalidate a returned feasible solution. The default separation is a provisional heuristic.}
\examples{
p <- c("#000000", "#FFFFFF")
q <- optimise_palette(p, candidate_sets = as.list(p))
q$colours
q$primary_cert
}
