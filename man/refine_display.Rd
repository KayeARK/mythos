\name{refine_display}
\alias{refine_display}
\alias{refine_opposite}
\title{Refine quantised display colours}
\description{Correct ordering or separation in discrete RGB lookup tables using finite neighbourhood search.}
\usage{
refine_display(colours, type = c("sequential", "diverging"), extra = NULL)
refine_opposite(colours, type = c("diverging", "cyclic"), opposite = 20,
  extra = NULL, step_cap = Inf)
}
\arguments{
  \item{colours}{Opaque hex lookup table, at least three entries.}
  \item{type}{Type of colour scale.}
  \item{extra}{Optional same-length reference hex vector used to augment neighbourhood candidates.}
  \item{opposite}{Minimum opposing endpoint or antipodal separation.}
  \item{step_cap}{Optional upper multiple of mean adjacent step for paired diverging repair; not used for cyclic.}
}
\value{List containing status, colours and, on success, additional maximum departure and available metrics or finite-graph certificates.}
\details{The path solver is exact on its finite layered candidate graph. The cyclic repair uses local pair choices and has no global certificate. Reassess the returned table independently; dense repair can fail within the candidate neighbourhood.}
\examples{
q <- refine_display(c("#101010", "#101010", "#202020", "#303030"))
q$status
}
