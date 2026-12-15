.mt_scale <- function(aesthetic, palette, variant, background, reverse, discrete, guide, ...) {
  if (!requireNamespace('ggplot2', quietly = TRUE)) stop('Install ggplot2 (>= 3.5.0) to use Mythos scales.',call.=FALSE)
  name <- .mt_name(palette); type <- .mt_type(name)
  if (is.null(discrete)) discrete <- type == 'categorical'
  if (!is.logical(discrete) || length(discrete)!=1L || is.na(discrete)) stop('discrete must be TRUE, FALSE or NULL.', call.=FALSE)
  if (discrete) {
    if (type!='categorical') stop('Use a categorical Mythos palette for discrete data.',call.=FALSE)
    # Validate arguments at construction, not only when the plot is drawn.
    mythos(name,variant=variant,background=background,reverse=reverse)
    discrete_palette <- function(n) if (n==0L) character() else mythos(name,n,variant=variant,background=background,reverse=reverse)
    return(ggplot2::discrete_scale(aesthetics=aesthetic,palette=discrete_palette,guide=if(is.null(guide)) 'legend' else guide,...))
  }
  if (type=='categorical') stop('Use a continuous Mythos palette for continuous data.',call.=FALSE)
  cols <- mythos(name,variant=variant,background=background,reverse=reverse)
  continuous_palette <- function(x) .mt_lookup(cols,x,type=='cyclic')
  # ggplot2 rescales the data to [0,1]. Use symmetric limits for a meaningful
  # diverging midpoint and a full-period limit for a meaningful cyclic origin.
  ggplot2::continuous_scale(aesthetics=aesthetic,palette=continuous_palette,guide=if(is.null(guide)) 'colourbar' else guide,...)
}
scale_colour_mythos <- function(palette='Athena', variant='minimum_change',background='standard',reverse=FALSE,discrete=NULL,guide=NULL,...) .mt_scale('colour',palette,variant,background,reverse,discrete,guide,...)
scale_color_mythos <- scale_colour_mythos
scale_fill_mythos <- function(palette='Poseidon', variant='minimum_change',background='standard',reverse=FALSE,discrete=NULL,guide=NULL,...) .mt_scale('fill',palette,variant,background,reverse,discrete,guide,...)
