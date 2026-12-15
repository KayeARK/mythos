library(mythos)
if (requireNamespace('ggplot2',quietly=TRUE)) {
  d <- data.frame(x=1:3,y=3:1,g=letters[1:3],z=c(0,.5,1))
  a <- ggplot2::ggplot(d,ggplot2::aes(x,y,colour=g))+ggplot2::geom_point()+scale_colour_mythos('Athena',background='white')
  b <- ggplot2::ggplot(d,ggplot2::aes(x,y,fill=z))+ggplot2::geom_tile()+scale_fill_mythos('Poseidon',limits=c(0,1))
  c <- ggplot2::ggplot(d,ggplot2::aes(x,y,colour=z))+ggplot2::geom_point()+scale_color_mythos('Helios_cyclic',limits=c(0,1))
  x <- ggplot2::ggplot_build(a)$data[[1]]$colour; y <- ggplot2::ggplot_build(b)$data[[1]]$fill; z <- ggplot2::ggplot_build(c)$data[[1]]$colour
  stopifnot(all(x%in%mythos('Athena',background='white')),all(y%in%mythos('Poseidon')),z[1]==z[3])
  invisible(ggplot2::ggplotGrob(b))
  cat('ggplot2 integration passed\n')
}
print(utils::sessionInfo())
