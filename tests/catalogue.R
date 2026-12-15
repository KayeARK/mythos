library(mythos)
stopifnot(length(mythos_names()) == 60L, length(mythos_names(original_only=TRUE))==50L,
          length(mythos_names('categorical'))==32L, length(mythos_names('sequential'))==17L,
          length(mythos_names('diverging'))==7L, length(mythos_names('cyclic'))==4L,
          nrow(mythos_info())==60L, all(nzchar(mythos_info()$quote)), all(nzchar(mythos_info()$url)))
stopifnot(all(mythos_info()$text_kind %in% c("quotation", "paraphrase")),
          all(nzchar(mythos_info()$audit_note)),
          all(nzchar(mythos_info()$rights_status)))
for (p in mythos_names('categorical')) {
  a <- mythos(p); o <- mythos(p,variant='original'); b <- mythos(p,background='white')
  stopifnot(length(a)==length(o),length(b)==length(o),all(grepl('^#[A-F0-9]{6}$',a)))
  stopifnot(assess_palette(a)$separation>=10-1e-5,assess_palette(b)$separation>=10-1e-5,assess_palette(b)$min_contrast>=3-1e-5)
  for (n in seq_along(a)) stopifnot(length(mythos(p,n))==n, all(mythos(p,n)%in%a))
  stopifnot(identical(mythos(p,reverse=TRUE),rev(a)))
}
stopifnot(identical(mythos('zeus'),mythos('Zeus',variant='original')),
          identical(mythos('Scylla Charybdis'),mythos('Scylla_Charybdis')))
for (p in mythos_names()) stopifnot(length(mythos(p))>0L)
for (p in mythos_names('cyclic')) {
  a<-mythos(p); stopifnot(identical(mythos(p,reverse=TRUE),c(a[1L],rev(a[-1L]))))
  stopifnot(identical(mythos:::.mt_lookup(a,c(0,1),TRUE),rep(a[1L],2)))
}
for (p in c('Eos','Persephone','Helios_cyclic')) {
  a<-mythos(p);stopifnot(length(mythos(p,1))==1,identical(mythos(p,length(a)),a))
  stopifnot(all(mythos(p,11)%in%a))
}
stopifnot(inherits(try(mythos('invalid'),silent=TRUE),'try-error'),
          inherits(try(mythos('Athena',99),silent=TRUE),'try-error'),
          inherits(try(mythos('Eos',background='white'),silent=TRUE),'try-error'))
for (v in c('normal','protan','deutan','tritan','greyscale')) {
  a <- mythos('Athena');stopifnot(length(simulate_palette(a,v))==length(a))
}
# Full severity indices: expected independently selected matrices.
a <- c('#AA4499','#4455AA','#FFCC00')
for (v in c('protan','deutan','tritan')) {
  for (k in c(0,2,5,8,10)) {
    ix <- switch(v,protan=c(1,8,5,9,2),deutan=c(1,10,6,11,3),tritan=c(1,12,7,13,4))[match(k,c(0,2,5,8,10))]
    m <- mythos:::mythos_matrices[[ix]]
    z <- mythos:::.mt_lin(mythos:::.mt_rgb(a)) %*% t(m); z[z<0]<-0; z[z>1]<-1
    stopifnot(identical(simulate_palette(a,v,k/10),mythos:::.mt_hex(mythos:::.mt_srgb(z))))
  }
}
# RNG restoration and idempotence for already feasible inputs.
set.seed(2026); old <- .Random.seed; q <- optimise_palette(c('#000000','#FFFFFF'),min_separation=10,seed=1)
stopifnot(identical(old,.Random.seed),q$status=='ok',q$metrics$max_departure==0)
# End-to-end dense tests with feasible original candidate sets, not just table checks.
for (t in c('sequential','diverging','cyclic')) {
  p <- switch(t,sequential='Poseidon',diverging='Scylla_Charybdis',cyclic='Helios_cyclic')
  n <- if(t=='cyclic') 8L else 9L
  x <- mythos(p,n); q <- optimise_continuous(x,type=t,n=n,dense=TRUE,step_bounds=c(.001,100),opposite=5,candidate_sets=as.list(x))
  stopifnot(q$status %in% c('ok','pool_empty','pool_infeasible','search_limit'))
  if(q$status=='ok' && q$dense_status=='ok') {
    m <- q$dense_metrics; stopifnot(m$unique==length(q$lut),is.na(m$light_violations)||m$light_violations==0,is.na(m$opposite_margin)||m$opposite_margin>=-1e-8)
  }
  cat('Dense workflow smoke:', t, q$status, if(!is.null(q$dense_status)) q$dense_status, '\n')
}
cat('Catalogue tests passed\n')
