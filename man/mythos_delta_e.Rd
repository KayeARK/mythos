\name{mythos_delta_e}
\alias{mythos_delta_e}
\title{CIEDE2000 colour difference}
\description{Compute row-paired CIEDE2000 distances with unit parametric weights.}
\usage{
mythos_delta_e(x, y)
}
\arguments{
  \item{x}{Matrix with columns L*, a*, b*.}
  \item{y}{Matrix of matching dimensions.}
}
\value{Numeric vector of row-paired distances.}
\details{Input is CIELAB, not RGB. Formula follows Sharma, Wu and Dalal (2005), doi:10.1002/col.20070.}
\examples{
mythos_delta_e(matrix(c(50, 2.6772, -79.7751), 1),
  matrix(c(50, 0, -82.7485), 1))
}
