library(mythos)
source("fixtures/parity.R")
stopifnot(length(mythos:::mythos_matrices)==31L,abs(mythos_delta_e(matrix(c(50,2.6772,-79.7751),1),matrix(c(50,0,-82.7485),1))-2.0425)<.0001)
stopifnot(abs(mythos:::.mt_contrast(mythos:::.mt_rgb('#000000'),'white')-21)<1e-9)
for(f in mythos_fixtures){
 q<-if(f$type=='categorical')optimise_palette(f$reference,candidate_sets=f$pools) else optimise_continuous(f$reference,type=f$type,n=length(f$reference),candidate_sets=f$pools)
 stopifnot(q$status=='ok',q$primary_cert,q$secondary_cert,abs(q$metrics$max_departure-f$max_drift)<1e-5,abs(q$metrics$mean_departure-f$mean_drift)<1e-5)
 cat('parity',f$name,'OK\n')
}
for(name in mythos_names()[mythos_info()$type[match(mythos_names(),mythos_info()$name)] != "categorical"]){x<-mythos_continuous(name);t<-mythos_info(name)$type;q<-assess_continuous(x,t);stopifnot(q$unique==length(x),is.na(q$light_violations)||q$light_violations==0,is.na(q$opposite_margin)||q$opposite_margin>=-1e-6)}
# identity, infeasible anchor, combined constraints, and seeded generation smoke tests
p<-c('#000000','#FFFFFF');q<-optimise_palette(p,candidate_sets=as.list(p));stopifnot(q$status=='ok',identical(q$colours,p),q$metrics$max_departure==0)
q<-optimise_palette(p,background='white',fixed_colours=2,candidate_sets=as.list(p));stopifnot(q$status=='pool_empty')
q<-optimise_palette(c('#292332','#552D50','#873E63'),min_separation=5,seed=10L);stopifnot(q$status=='ok',q$metrics$separation>=5-1e-6)
q<-refine_display(c('#101010','#101010','#202020','#303030'));stopifnot(q$status=='ok',assess_continuous(q$colours,'sequential')$light_violations==0)
cat('Native R tests passed\n')
