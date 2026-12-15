# Public catalogue interface. Data and numerical methods retained from v0.7.
.mt_name <- function(name) {
  stopifnot(is.character(name), length(name) == 1L, !is.na(name))
  keys <- unique(c(names(mythos_palettes), names(mythos_continuous_luts)))
  normalise <- function(s) gsub('[ -]+', '_', tolower(trimws(s)))
  i <- match(normalise(name), normalise(keys))
  if (is.na(i)) stop('Unknown palette: ', name, '. See mythos_names().', call. = FALSE)
  keys[i]
}
.mt_type <- function(name) {
  if (name %in% names(mythos_continuous_types)) unname(mythos_continuous_types[[name]]) else 'categorical'
}
.mt_n <- function(n) {
  if (length(n) != 1L || !is.numeric(n) || !is.finite(n) || n < 1 || n != floor(n) || n > .Machine$integer.max) stop('n must be a positive integer.', call. = FALSE)
  as.integer(n)
}
mythos_names <- function(type = c('all','categorical','sequential','diverging','cyclic'), original_only = FALSE) {
  type <- match.arg(type)
  keys <- if (original_only) names(mythos_palettes) else unique(c(names(mythos_palettes), names(mythos_continuous_luts)))
  if (type != 'all') keys <- keys[vapply(keys, .mt_type, character(1)) == type]
  keys
}
mythos_info <- function(name = NULL) {
  out <- mythos_sources
  out$collection <- mythos_metadata$collection[match(out$name, mythos_metadata$name)]
  out$collection[is.na(out$collection)] <- 'Derived continuous designs'
  out$type <- vapply(out$name, .mt_type, character(1))
  out$original <- out$name %in% names(mythos_palettes)
  out$white_variant <- out$name %in% names(mythos_minimum_change)
  if (!is.null(name)) out <- out[out$name == .mt_name(name), , drop = FALSE]
  rownames(out) <- NULL
  out
}
# Discrete selection preserves order of selected anchors. Maximise worst-view
# separation when asked for fewer categories; break ties by first combination.
.mt_subset <- function(cols, n) {
  if (n == 1L || n == length(cols)) return(cols[seq_len(n)])
  vs <- .mt_views(.mt_rgb(cols))
  d <- Reduce(pmin, lapply(vs, function(x) .mt_pair(x, x)))
  idx <- utils::combn(length(cols), n)
  scores <- apply(idx, 2L, function(i) { z <- d[i,i,drop=FALSE]; min(z[upper.tri(z)]) })
  cols[idx[,which.max(scores)]]
}
# Nearest LUT index avoids introducing interpolated colours. Exact original
# cyclic table contains no repeated endpoint; x=1 returns phase zero.
.mt_lookup <- function(cols, x, cyclic = FALSE) {
  out <- rep(NA_character_, length(x)); ok <- is.finite(x)
  if (cyclic) idx <- (floor((x[ok] %% 1) * length(cols) + .5) %% length(cols)) + 1L
  else idx <- floor(pmax(0,pmin(1,x[ok])) * (length(cols)-1L) + .5) + 1L
  out[ok] <- cols[idx]; out
}
mythos <- function(name, n = NULL, variant = c('minimum_change','original','optimised','reference'),
                   background = c('standard','white'), reverse = FALSE,
                   interpolate = FALSE, subset = c('best','first')) {
  name <- .mt_name(name); variant <- match.arg(variant); background <- match.arg(background); subset <- match.arg(subset)
  stopifnot(is.logical(reverse), length(reverse)==1L, !is.na(reverse), is.logical(interpolate), length(interpolate)==1L, !is.na(interpolate))
  type <- .mt_type(name); cyclic <- type == 'cyclic'
  if (background == 'white' && (type != 'categorical' || variant != 'minimum_change')) stop('White-background variants are available only for minimum-change categorical palettes.', call. = FALSE)
  if (type == 'categorical') {
    if (variant == 'minimum_change') cols <- mythos_minimum_change[[name]][[background]]
    else if (variant == 'optimised') cols <- mythos_previous_categorical[[name]]
    else cols <- mythos_palettes[[name]]
  } else if (variant == 'original' && name %in% names(mythos_palettes)) cols <- mythos_palettes[[name]]
  else if (variant == 'reference' || variant == 'original') cols <- mythos_reference_luts[[name]]
  else if (variant == 'optimised') cols <- mythos_previous_luts[[name]]
  else cols <- mythos_continuous_luts[[name]]
  if (is.null(cols)) stop('Requested variant is unavailable.', call. = FALSE)
  if (reverse) cols <- if (cyclic) c(cols[1L], rev(cols[-1L])) else rev(cols)
  if (is.null(n)) return(cols)
  n <- .mt_n(n)
  if (type == 'categorical') {
    if (interpolate) { warning('Interpolating categorical colours removes their numerical guarantees.', call.=FALSE); return(grDevices::colorRampPalette(cols)(n)) }
    if (n > length(cols)) stop('Requested more categories than the stored palette supports. Supply another palette or optimise user colours.', call. = FALSE)
    if (subset == 'best') return(.mt_subset(cols,n))
    return(cols[seq_len(n)])
  }
  if (n == length(cols)) return(cols)
  if (interpolate && n > 1L) { warning('Interpolated colours are not the validated lookup table.',call.=FALSE); return(.mt_sample(cols,n,cyclic)) }
  if (n > length(cols)) warning('More samples than stored colours; repeated RGB entries are possible.', call.=FALSE)
  x <- if (cyclic) (seq_len(n)-1)/n else if (n==1L) .5 else seq(0,1,length.out=n)
  .mt_lookup(cols,x,cyclic)
}
mythos_continuous <- function(name, n = NULL, variant = c('minimum_change','reference','optimised','original'), reverse = FALSE) {
  name <- .mt_name(name)
  if (.mt_type(name) == 'categorical') stop('Not a continuous palette.', call.=FALSE)
  mythos(name,n,variant=match.arg(variant),reverse=reverse)
}
mythos_minimum <- function(name, background = c('standard','white')) {
  name <- .mt_name(name)
  if (.mt_type(name) != 'categorical') stop('Not a categorical palette.', call.=FALSE)
  mythos(name, variant='minimum_change', background=match.arg(background))
}
# Simulation matrices remain in their validated v0.7 order.
simulate_palette <- function(colours, vision = c('normal','protan','deutan','tritan','greyscale'), severity = 1) {
  vision <- match.arg(vision); x <- .mt_rgb(colours)
  if (length(severity)!=1L || !is.numeric(severity) || !is.finite(severity) || severity<0 || severity>1) stop('severity must be between zero and one.', call.=FALSE)
  if (vision=='normal' || (severity==0 && vision!='greyscale')) return(toupper(colours))
  if (vision=='greyscale') { y <- .mt_lin(x) %*% c(.2126,.7152,.0722); return(.mt_hex(.mt_srgb(cbind(y,y,y)))) }
  # Published discrete levels. No claim for interpolated severity matrices.
  k <- round(severity*10); if (k==0L) return(toupper(colours))
  idx <- list(protan=c(14,8,15,16,5,17,18,9,19,2),
              deutan=c(20,10,21,22,6,23,24,11,25,3),
              tritan=c(26,12,27,28,7,29,30,13,31,4))
  z <- .mt_lin(x) %*% t(mythos_matrices[[idx[[vision]][k]]])
  z[z<0]<-0;z[z>1]<-1; .mt_hex(.mt_srgb(z))
}
compare_palettes <- function(original, modified, background = '#FFFFFF') {
  list(original=assess_palette(original,background=background),
       modified=assess_palette(modified,reference=original,background=background))
}
show_palette <- function(colours, vision = 'normal', severity = 1, labels = length(colours)<=12L, main = NULL) {
  x <- simulate_palette(colours,vision,severity); n <- length(x)
  graphics::plot.new(); graphics::plot.window(xlim=c(0,n),ylim=c(0,1))
  graphics::rect(seq_len(n)-1,0,seq_len(n),1,col=x,border=NA)
  if (labels) graphics::text(seq_len(n)-.5,.5,x,cex=.7,col=ifelse(.mt_contrast(.mt_rgb(x))>=4.5,'white','black'),srt=90)
  if (!is.null(main)) graphics::title(main=main)
  invisible(x)
}
