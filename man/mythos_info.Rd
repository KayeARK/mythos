\name{mythos_info}
\alias{mythos_info}
\alias{mythos_names}
\title{Browse palettes and classical sources}
\description{Inspect the complete catalogue and source provenance.}
\usage{
mythos_names(type = c("all", "categorical", "sequential", "diverging", "cyclic"),
  original_only = FALSE)
mythos_info(name = NULL)
}
\arguments{
  \item{type}{Filter by intended scale type.}
  \item{original_only}{Return only the 50 original designs.}
  \item{name}{A palette name or NULL to return all source records.}
}
\value{mythos_names returns character names; mythos_info returns a data frame with source text (quotation or editorial paraphrase), author/work, locator, translator, evidence classification, source-check status, source URL, explanation, text kind, audit note, rights screening, audit date, collection, intended type and available variants.}
\details{The original hexadecimal colours are artistic interpretations, not measurements of ancient pigments. The text_kind field distinguishes verified short quotations from original editorial paraphrases. The quote field contains either kind for backwards compatibility. Refer to the specific digital witness for quotations; no exact historical colour values are claimed. Rights screening covers historical editions in the UK and US, not every jurisdiction.}
\examples{
mythos_names("diverging")
mythos_info("Dionysus")
}
