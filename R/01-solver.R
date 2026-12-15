# Native R implementation. Source machado_matrices.R before this file.
# No external package dependency. All colour arguments are #RRGGBB (sRGB).
.mt_tol <- 1e-8
.mt_rgb <- function(x) {
  stopifnot(is.character(x), length(x)>0L, !anyNA(x), all(grepl('^#[0-9A-Fa-f]{6}$',x)))
  t(grDevices::col2rgb(x))/255
}
.mt_hex <- function(x) grDevices::rgb(round(x[,1]*255),round(x[,2]*255),round(x[,3]*255),maxColorValue=255)
.mt_quant <- function(x) { x[x<0]<-0; x[x>1]<-1; round(x*255)/255 }
.mt_lin <- function(x) { y<-x; k<-x>.04045; y[!k]<-x[!k]/12.92; y[k]<-((x[k]+.055)/1.055)^2.4; y }
.mt_srgb <- function(x) { y<-x; k<-x>.0031308; y[!k]<-12.92*x[!k]; y[k]<-1.055*x[k]^(1/2.4)-.055; y }
.mt_lab <- function(x) {
  M<-matrix(c(.412453,.357580,.180423,.212671,.715160,.072169,.019334,.119193,.950227),3,3,byrow=TRUE)
  z<-sweep(.mt_lin(x)%*%t(M),2,c(.95047,1,1.08883),'/'); k<-z>.008856; z[k]<-z[k]^(1/3); z[!k]<-7.787*z[!k]+16/116
  cbind(116*z[,2]-16,500*(z[,1]-z[,2]),200*(z[,2]-z[,3]))
}
.mt_views <- function(x) lapply(mythos_matrices,function(m){z<-.mt_lin(x)%*%t(m);z[z<0]<-0;z[z>1]<-1;.mt_lab(.mt_srgb(z))})
# CIEDE2000, kL=kC=kH=1; row-paired matrices.
mythos_delta_e <- function(x,y) {
  x<-as.matrix(x);y<-as.matrix(y);stopifnot(ncol(x)==3,ncol(y)==3,nrow(x)==nrow(y))
  L1<-x[,1];L2<-y[,1];a1<-x[,2];a2<-y[,2];b1<-x[,3];b2<-y[,3]
  C1<-sqrt(a1^2+b1^2);C2<-sqrt(a2^2+b2^2);Cbar<-(C1+C2)/2;G<-.5*(1-sqrt(Cbar^7/(Cbar^7+25^7)))
  A1<-(1+G)*a1;A2<-(1+G)*a2;C1<-sqrt(A1^2+b1^2);C2<-sqrt(A2^2+b2^2)
  h1<-(atan2(b1,A1)*180/pi)%%360;h2<-(atan2(b2,A2)*180/pi)%%360;h1[C1==0]<-0;h2[C2==0]<-0
  dl<-L2-L1;dc<-C2-C1;dh<-h2-h1;dh[dh>180]<-dh[dh>180]-360;dh[dh< -180]<-dh[dh< -180]+360;dh[C1*C2==0]<-0
  dH<-2*sqrt(C1*C2)*sin(dh*pi/360);l<-(L1+L2)/2;c<-(C1+C2)/2;h<-(h1+h2)/2
  k<-abs(h1-h2)>180 & C1*C2!=0;h[k & h1+h2<360]<-h[k & h1+h2<360]+180;h[k & h1+h2>=360]<-h[k & h1+h2>=360]-180;h[C1*C2==0]<-(h1+h2)[C1*C2==0]
  T<-1-.17*cos((h-30)*pi/180)+.24*cos(2*h*pi/180)+.32*cos((3*h+6)*pi/180)-.20*cos((4*h-63)*pi/180)
  Sl<-1+.015*(l-50)^2/sqrt(20+(l-50)^2);Sc<-1+.045*c;Sh<-1+.015*c*T
  Rt<- -2*sqrt(c^7/(c^7+25^7))*sin(60*exp(-((h-275)/25)^2)*pi/180)
  sqrt(pmax(0,(dl/Sl)^2+(dc/Sc)^2+(dH/Sh)^2+Rt*(dc/Sc)*(dH/Sh)))
}
.mt_drift <- function(x,r) mythos_delta_e(.mt_lab(x),.mt_lab(r[rep(1,nrow(x)),,drop=FALSE]))
.mt_pair <- function(a,b) { i<-rep(seq_len(nrow(a)),times=nrow(b));j<-rep(seq_len(nrow(b)),each=nrow(a));matrix(mythos_delta_e(a[i,,drop=FALSE],b[j,,drop=FALSE]),nrow(a),nrow(b)) }
.mt_contrast <- function(x,b='#FFFFFF') { Y<-.mt_lin(x)%*%c(.2126,.7152,.0722);B<-drop(.mt_lin(t(grDevices::col2rgb(b))/255)%*%c(.2126,.7152,.0722));stopifnot(length(B)==1L);drop((pmax(Y,B)+.05)/(pmin(Y,B)+.05)) }
.mt_hue <- function(x,r,tol=15) { a<-.mt_lab(x); b<-.mt_lab(r); c<-sqrt(rowSums(a[,2:3,drop=FALSE]^2)); if(sqrt(sum(b[1,2:3]^2))<10)return(rep(TRUE,nrow(x)));h<-atan2(a[,3],a[,2])*180/pi;h0<-atan2(b[1,3],b[1,2])*180/pi;abs((h-h0+180)%%360-180)<=tol & c>=5 }
assess_palette <- function(colours, reference=colours, background='#FFFFFF') {
  x<-.mt_rgb(colours);r<-.mt_rgb(reference);stopifnot(nrow(x)==nrow(r),nrow(x)>=2)
  vs<-.mt_views(x);ij<-utils::combn(nrow(x),2);d<-vapply(vs,function(z) min(mythos_delta_e(z[ij[1,],,drop=FALSE],z[ij[2,],,drop=FALSE])),numeric(1));f<-mythos_delta_e(.mt_lab(x),.mt_lab(r))
  list(separation=min(d), by_view=d,max_departure=max(f),mean_departure=mean(f),min_contrast=min(.mt_contrast(x,background)),changed=sum(toupper(colours)!=toupper(reference)))
}
.mt_pool <- function(r,extra=NULL) {
  noise<-function(s,n=400L) sweep(matrix(stats::rnorm(n*3,sd=s),n,3),2,r[1,],'+')
  grid<-as.matrix(expand.grid(-1:1,-1:1,-1:1))/255
  raw<-rbind(r,sweep(grid,2,r[1,],'+'),do.call(rbind,lapply(c(.025,.07,.15,.30),noise)),matrix(stats::runif(1500),500,3),outer(seq(0,1,length.out=129),r[1,]),.mt_srgb(outer(seq(0,1,length.out=129),.mt_lin(r)[1,])),extra)
  v<-unique(.mt_quant(raw));d<-.mt_drift(v,r);ct<-.mt_contrast(v)>=3;keep<-which(d<.mt_tol)
  cuts<-c(0,1,2,4,6,8,10,12,15,20,25,30,40.000001)
  for(k in seq_len(length(cuts)-1L)) for(w in c(FALSE,TRUE)) { ii<-which(d>=cuts[k]&d<cuts[k+1]&ct==w);if(length(ii)){good<-ii[.mt_hue(v[ii,,drop=FALSE],r)];keep<-c(keep,ii[which.min(d[ii])],ii[sample.int(length(ii),min(5,length(ii)))],if(length(good))good[which.min(d[good])] else integer())} }
  if(!is.null(extra))keep<-c(keep,which(.mt_hex(v)%in%.mt_hex(extra)))
  v<-v[unique(keep),,drop=FALSE];v[order(.mt_drift(v,r)),,drop=FALSE]
}
# General finite graph CSP. Every adjacency matrix is indexed by candidates of i,j.
.mt_solve <- function(d,dom,adj,node_limit=20000L) {
 n<-length(d);ng<-lapply(seq_len(n),function(i)which(vapply(adj[[i]],Negate(is.null),logical(1))))
 run<-function(radius,secondary=FALSE,initial=NULL){
  masks<-Map(function(x,m) which(m & x<=radius+.mt_tol),d,dom);best<-initial;bestcost<-if(is.null(initial)) Inf else sum(vapply(seq_len(n),function(i)d[[i]][initial[i]],numeric(1)));nodes<-0L;limited<-FALSE
  prop<-function(m){ repeat {changed<-FALSE;for(i in seq_len(n)) for(j in ng[[i]]){v<-m[[i]];m[[i]]<-v[rowSums(adj[[i]][[j]][v,m[[j]],drop=FALSE])>0];if(!length(m[[i]]))return(NULL);if(length(v)!=length(m[[i]]))changed<-TRUE};if(!changed)return(m)} }
  rec<-function(m){nodes<<-nodes+1L;if(nodes>node_limit){limited<<-TRUE;return(FALSE)};a<-vapply(seq_len(n),function(i)m[[i]][which.min(d[[i]][m[[i]]])],integer(1));cost<-sum(vapply(seq_len(n),function(i)d[[i]][a[i]],numeric(1)));if(secondary && cost>=bestcost-1e-10)return(FALSE);lens<-lengths(m);if(all(lens==1L)){best<<-a;bestcost<<-cost;return(!secondary)};i<-which(lens>1L);i<-i[which.min(lens[i])];for(k in m[[i]][order(d[[i]][m[[i]]])]){z<-m;z[[i]]<-k;z<-prop(z);if(!is.null(z)&&rec(z))return(TRUE);if(limited)return(FALSE)};FALSE }
  if(all(lengths(masks)>0L)){m<-prop(masks);if(!is.null(m))rec(m)};list(a=best,done=!limited,nodes=nodes)
 }
 vals<-sort(unique(unlist(Map(function(x,m)x[m],d,dom))));if(!length(vals)||any(!vapply(dom,any,logical(1))))return(list(status='pool_empty',primary_cert=FALSE,secondary_cert=FALSE,nodes=0L))
 q<-run(tail(vals,1));total<-q$nodes;if(is.null(q$a))return(list(status=if(q$done)'pool_infeasible' else 'search_limit',primary_cert=FALSE,secondary_cert=FALSE,nodes=total));best<-q$a;lo<-0L;hi<-length(vals);cert<-TRUE
 while(hi-lo>1L){mid<-(hi+lo)%/%2L;q<-run(vals[mid]);total<-total+q$nodes;if(!is.null(q$a)){best<-q$a;hi<-mid}else if(q$done)lo<-mid else {cert<-FALSE;break}}
 rad<-max(vapply(seq_len(n),function(i)d[[i]][best[i]],numeric(1)));q<-run(rad,TRUE,best);list(status='ok',a=q$a,primary_cert=cert,secondary_cert=cert&&q$done,nodes=total+q$nodes,pool_lower_bound=if(lo==0L)0 else vals[lo])
}
.mt_setup <- function(colours,candidate_sets=NULL,seed=621L,max_departure=40,fixed_colours=integer(),preserve_hue=FALSE,background=NULL,min_contrast=3) {
 r<-.mt_rgb(colours);n<-nrow(r);stopifnot(n>=2,all(fixed_colours%in%seq_len(n)),is.finite(max_departure),max_departure>=0,length(min_contrast)==1,is.finite(min_contrast),min_contrast>=1)
 # Preserve caller RNG state, including absence of .Random.seed.
 if(is.null(candidate_sets)){had<-exists('.Random.seed',envir=.GlobalEnv,inherits=FALSE);if(had)old<-get('.Random.seed',envir=.GlobalEnv);on.exit(if(had)assign('.Random.seed',old,envir=.GlobalEnv) else if(exists('.Random.seed',envir=.GlobalEnv,inherits=FALSE))rm('.Random.seed',envir=.GlobalEnv),add=TRUE);set.seed(seed);p<-lapply(seq_len(n),function(i).mt_pool(r[i,,drop=FALSE]))} else {stopifnot(length(candidate_sets)==n);p<-lapply(seq_len(n),function(i).mt_rgb(unique(c(colours[i],candidate_sets[[i]]))))}
 d<-lapply(seq_len(n),function(i).mt_drift(p[[i]],r[i,,drop=FALSE]));dom<-lapply(seq_len(n),function(i){x<-p[[i]];ok<-d[[i]]<=max_departure+.mt_tol;if(i%in%fixed_colours)ok<-ok&.mt_hex(x)==toupper(colours[i]);if(preserve_hue)ok<-ok&.mt_hue(x,r[i,,drop=FALSE]);if(!is.null(background))ok<-ok&.mt_contrast(x,background)>=min_contrast-.mt_tol;ok});list(r=r,p=p,d=d,dom=dom,v=lapply(p,.mt_views),adj=lapply(seq_len(n),function(i)vector('list',n)))
}
.mt_finish <- function(s,q,colours,background){if(q$status=='ok'){q$colours<-vapply(seq_along(s$p),function(i).mt_hex(s$p[[i]][q$a[i],,drop=FALSE]),character(1));q$metrics<-assess_palette(q$colours,colours,if(is.null(background))'#FFFFFF' else background)};q}
optimise_palette <- function(colours,min_separation=10,background=NULL,min_contrast=3,max_departure=40,fixed_colours=integer(),preserve_hue=FALSE,preserve_order=FALSE,seed=621L,candidate_sets=NULL,node_limit=20000L){
 stopifnot(length(min_separation)==1,is.finite(min_separation),min_separation>=0);s<-.mt_setup(colours,candidate_sets,seed,max_departure,fixed_colours,preserve_hue,background,min_contrast);n<-length(colours);L<-.mt_lab(s$r)[,1]
 for(i in seq_len(n-1L))for(j in (i+1L):n){a<-Reduce(pmin,Map(.mt_pair,s$v[[i]],s$v[[j]]))>=min_separation-.mt_tol;if(preserve_order&&abs(L[i]-L[j])>.mt_tol)a<-a & outer(s$v[[i]][[1]][,1],s$v[[j]][[1]][,1],'-')*sign(L[i]-L[j])>= -.mt_tol;s$adj[[i]][[j]]<-a;s$adj[[j]][[i]]<-t(a)}
 .mt_finish(s,.mt_solve(s$d,s$dom,s$adj,node_limit),colours,background)
}
palette_frontier <- function(colours,targets=c(5,8,10,15,20),...){lapply(targets,function(t)optimise_palette(colours,min_separation=t,...))}
.mt_sample <- function(colours,n,cyclic=FALSE){x<-.mt_rgb(colours);if(cyclic)x<-rbind(x,x[1,]);u<-if(cyclic)seq(0,1,length.out=n+1L)[seq_len(n)] else seq(0,1,length.out=n);.mt_hex(.mt_quant(vapply(1:3,function(j)stats::approx(seq(0,1,length.out=nrow(x)),x[,j],xout=u)$y,numeric(n))))}
optimise_continuous <- function(colours,type=c('sequential','diverging','cyclic'),n=if(type[1]=='cyclic')16L else 17L,step_bounds=c(.5,1.75),opposite=20,max_departure=40,seed=712L,candidate_sets=NULL,node_limit=20000L,dense=FALSE){
 type<-match.arg(type);cyc<-type=='cyclic';stopifnot(n>=3,if(cyc)n%%2==0 else if(type=='diverging')n%%2==1 else TRUE,length(step_bounds)==2,step_bounds[1]>0,step_bounds[2]>=step_bounds[1],is.finite(opposite),opposite>=0)
 ref<-.mt_sample(colours,n,cyc);s<-.mt_setup(ref,candidate_sets,seed,max_departure);z<-.mt_views(s$r);i<-seq_len(if(cyc)n else n-1L);j<-i%%n+1L;target<-vapply(z,function(x)mean(mythos_delta_e(x[i,,drop=FALSE],x[j,,drop=FALSE])),numeric(1));add<-function(i,j,a){if(!is.null(s$adj[[i]][[j]]))a<-a&s$adj[[i]][[j]];s$adj[[i]][[j]]<<-a;s$adj[[j]][[i]]<<-t(a)}
 for(k in seq_along(i)){a<-i[k];b<-j[k];ok<-matrix(TRUE,nrow(s$p[[a]]),nrow(s$p[[b]]));for(v in seq_along(z)){x<-s$v[[a]][[v]];y<-s$v[[b]][[v]];dd<-.mt_pair(x,y);ok<-ok & dd>=step_bounds[1]*target[v]-.mt_tol & dd<=step_bounds[2]*target[v]+.mt_tol;if(!cyc){sg<-if(type=='sequential')if(z[[1]][n,1]>z[[1]][1,1])1 else -1 else if(a<=n%/%2)1 else -1;ok<-ok & outer(x[,1],y[,1],function(u,w)(w-u)*sg)>1e-8}};add(a,b,ok)}
 if(type=='diverging'){k<-n%/%2+1L;for(h in seq_len(k-1L)){a<-k-h;b<-k+h;req<-max(10*h/(k-1L),if(h==k-1L)opposite else 0);add(a,b,Reduce(pmin,Map(.mt_pair,s$v[[a]],s$v[[b]]))>=req-.mt_tol)}}
 if(cyc)for(a in seq_len(n%/%2)){b<-a+n%/%2;add(a,b,Reduce(pmin,Map(.mt_pair,s$v[[a]],s$v[[b]]))>=opposite-.mt_tol)}
 q<-.mt_finish(s,.mt_solve(s$d,s$dom,s$adj,node_limit),ref,NULL);q$reference<-ref;q$type<-type;if(q$status=='ok'){q$lut<-.mt_sample(q$colours,if(type=='diverging')257L else 256L,cyc);q$dense_status<-'interpolation_only';if(dense){if(!cyc){u<-refine_display(q$lut,type);q$lut<-u$colours;q$dense_status<-u$status};if(type!='sequential'){u<-refine_opposite(q$lut,type,opposite=opposite);q$lut<-u$colours;q$dense_status<-u$status}};q$dense_metrics<-assess_continuous(q$lut,type,opposite=opposite);if(dense && ((!is.na(q$dense_metrics$light_violations)&&q$dense_metrics$light_violations>0)||(!is.na(q$dense_metrics$opposite_margin)&&q$dense_metrics$opposite_margin< -.mt_tol)||q$dense_metrics$unique!=length(q$lut)))q$dense_status<-'validation_failed'};q
}
# Dense display repair: finite neighbourhood, exact lexicographic path problem.
refine_display <- function(colours,type=c('sequential','diverging'),extra=NULL){
 type<-match.arg(type);r<-.mt_rgb(colours);n<-nrow(r);stopifnot(n>=3,if(type=='diverging')n%%2==1 else TRUE,is.null(extra)||length(extra)==n)
 off<-as.matrix(expand.grid(-3:3,-3:3,-3:3));off<-off[apply(abs(off),1,max)<=1|rowSums(abs(off))<=4,,drop=FALSE]/255
 p<-lapply(seq_len(n),function(i)unique(.mt_quant(rbind(sweep(off,2,r[i,],'+'),if(!is.null(extra)).mt_rgb(extra[i]) else NULL))))
 d<-lapply(seq_len(n),function(i).mt_drift(p[[i]],r[i,,drop=FALSE]));z<-lapply(p,.mt_views);L<-.mt_lab(r)[,1];sg<-if(L[n]>L[1])1 else -1
 e<-lapply(seq_len(n-1L),function(i){s<-if(type=='sequential')sg else if(i<=n%/%2)1 else -1;Reduce('&',Map(function(a,b)outer(a[,1],b[,1],function(u,v)(v-u)*s)>1e-9,z[[i]],z[[i+1L]]))})
 path<-function(rad,ret=FALSE){cost<-ifelse(d[[1]]<=rad+.mt_tol,d[[1]],Inf);trace<-vector('list',n-1L);for(i in seq_len(n-1L)){a<-e[[i]];v<-matrix(cost,nrow(a),ncol(a));v[!a]<-Inf;k<-apply(v,2,which.min);cost<-v[cbind(k,seq_len(ncol(a)))]+ifelse(d[[i+1L]]<=rad+.mt_tol,d[[i+1L]],Inf);trace[[i]]<-k;if(!any(is.finite(cost)))return(NULL)};if(!ret)return(TRUE);k<-which.min(cost);ix<-integer(n);ix[n]<-k;for(i in (n-1L):1L)ix[i]<-trace[[i]][ix[i+1L]];vapply(seq_len(n),function(i).mt_hex(p[[i]][ix[i],,drop=FALSE]),character(1))}
 vals<-sort(unique(unlist(d)));lo<-0L;hi<-length(vals);if(is.null(path(vals[hi])))return(list(status='pool_infeasible',colours=colours));while(hi-lo>1L){m<-(hi+lo)%/%2L;if(is.null(path(vals[m])))lo<-m else hi<-m};ans<-path(vals[hi],TRUE);list(status='ok',colours=ans,additional_max=max(mythos_delta_e(.mt_lab(.mt_rgb(ans)),.mt_lab(r))),primary_cert=TRUE,secondary_cert=TRUE)
}
assess_continuous <- function(colours,type=c('sequential','diverging','cyclic'),opposite=20){
 type<-match.arg(type);cyc<-type=='cyclic';x<-.mt_rgb(colours);n<-nrow(x);stopifnot(n>=3,if(cyc)n%%2==0 else if(type=='diverging')n%%2==1 else TRUE);z<-.mt_views(x);i<-seq_len(if(cyc)n else n-1L);j<-i%%n+1L;ds<-vapply(z,function(a)mythos_delta_e(a[i,,drop=FALSE],a[j,,drop=FALSE]),numeric(length(i)));L<-vapply(z,function(a)a[,1],numeric(n));viol<-NA_integer_;margin<-NA_real_
 if(type=='sequential'){sg<-if(L[n,1]>L[1,1])1 else -1;viol<-sum((L[j,,drop=FALSE]-L[i,,drop=FALSE])*sg<=0)}
 if(type=='diverging'){k<-n%/%2+1L;viol<-sum((L[j,,drop=FALSE]-L[i,,drop=FALSE])*ifelse(i<k,1,-1)<=0);h<-seq_len(k-1L);req<-10*h/(k-1L);req[k-1L]<-max(10,opposite);margin<-min(vapply(z,function(a)min(mythos_delta_e(a[k-h,,drop=FALSE],a[k+h,,drop=FALSE])-req),numeric(1)))}
 if(cyc){h<-seq_len(n%/%2);margin<-min(vapply(z,function(a)min(mythos_delta_e(a[h,,drop=FALSE],a[h+n%/%2,,drop=FALSE])-opposite),numeric(1)))}
 list(unique=length(unique(toupper(colours))),light_violations=viol,opposite_margin=margin,step_cv=max(apply(ds,2,function(v)sqrt(mean((v-mean(v))^2))/max(mean(v),1e-12))),max_step_ratio=max(sweep(ds,2,pmax(colMeans(ds),1e-12),'/')))
}
# Dense mirrored-arm/antipodal repair. Paired dynamic programming for diverging;
# sequential local lexicographic pair choices (not a global certificate) for cyclic.
refine_opposite <- function(colours,type=c('diverging','cyclic'),opposite=20,extra=NULL,step_cap=Inf){
 type<-match.arg(type);x<-.mt_rgb(colours);n<-nrow(x);cyc<-type=='cyclic';stopifnot(if(cyc)n%%2==0 else n%%2==1,is.null(extra)||length(extra)==n);old<-if(is.null(extra))x else .mt_rgb(extra);m<-assess_continuous(colours,type,opposite);if(m$opposite_margin>=-.mt_tol && (cyc || m$light_violations==0L) && m$unique==n)return(list(status='ok',colours=colours,additional_max=0))
 off<-as.matrix(expand.grid(-3:3,-3:3,-3:3));off<-off[apply(abs(off),1,max)<=1|rowSums(abs(off))<=3,,drop=FALSE]/255
 p<-lapply(seq_len(n),function(i){v<-unique(.mt_quant(rbind(x[i,],sweep(off,2,x[i,],'+'),sweep(outer(c(.1,.2,.4,.6,.8,1),old[i,]-x[i,]),2,x[i,],'+'))));v[order(.mt_drift(v,x[i,,drop=FALSE])),,drop=FALSE]});d<-lapply(seq_len(n),function(i).mt_drift(p[[i]],x[i,,drop=FALSE]));z<-lapply(p,.mt_views)
 pair<-function(a,b)Reduce(pmin,Map(.mt_pair,z[[a]],z[[b]]));out<-toupper(colours)
 if(cyc){for(i in seq_len(n%/%2)){j<-i+n%/%2;ok<-pair(i,j)>=opposite-.mt_tol;used<-out[-c(i,j)];ok<-ok & outer(!.mt_hex(p[[i]])%in%used,!.mt_hex(p[[j]])%in%used,'&');ij<-which(ok,arr.ind=TRUE);if(!nrow(ij))return(list(status='pool_infeasible',colours=colours));a<-d[[i]][ij[,1]];b<-d[[j]][ij[,2]];k<-order(pmax(a,b),a+b)[1];out[c(i,j)]<-c(.mt_hex(p[[i]][ij[k,1],,drop=FALSE]),.mt_hex(p[[j]][ij[k,2],,drop=FALSE]))}}
 else {
  k<-n%/%2+1L;N<-k-1L;E<-F<-valid<-vector('list',N);base<-.mt_views(x);targets<-vapply(base,function(a)mean(mythos_delta_e(a[-n,,drop=FALSE],a[-1,,drop=FALSE])),numeric(1));edge<-function(a,b){q<-Map(function(v,w)outer(v[,1],w[,1],function(u,t)u-t>1e-9),z[[a]],z[[b]]);if(is.finite(step_cap))for(v in seq_along(q))q[[v]]<-q[[v]] & .mt_pair(z[[a]][[v]],z[[b]][[v]])<=step_cap*targets[v];Reduce('&',q)}
  for(h in seq_len(N)){a<-k-h;b<-k+h;E[[h]]<-edge(a+1L,a);F[[h]]<-edge(b-1L,b);valid[[h]]<-pair(a,b)>=max(10*h/N,if(h==N)opposite else 0)-.mt_tol}
  dp<-function(secondary=FALSE,rad=Inf){cost<-matrix(Inf,length(d[[k]]),length(d[[k]]));diag(cost)<-d[[k]];cost[cost>rad+.mt_tol]<-Inf;trace<-vector('list',N)
   for(h in seq_len(N)){a<-k-h;b<-k+h;A<-E[[h]];B<-F[[h]];v<-matrix(Inf,ncol(A),ncol(cost));ii<-matrix(1L,nrow(v),ncol(v));for(i in seq_len(ncol(A))){q<-cost;q[!A[,i],]<-Inf;v[i,]<-apply(q,2,min);ii[i,]<-apply(q,2,which.min)};w<-matrix(Inf,nrow(v),ncol(B));jj<-matrix(1L,nrow(w),ncol(w));for(j in seq_len(ncol(B))){q<-v;q[,!B[,j]]<-Inf;w[,j]<-apply(q,1,min);jj[,j]<-apply(q,1,which.min)};base<-outer(d[[a]],d[[b]],if(secondary)'+' else pmax);cost<-if(secondary)w+base else pmax(w,base);cost[!valid[[h]] | outer(d[[a]]>rad+.mt_tol,d[[b]]>rad+.mt_tol,'|')]<-Inf;if(!any(is.finite(cost)))return(NULL);trace[[h]]<-list(ii=ii,jj=jj)}
   if(!secondary)return(min(cost));ij<-arrayInd(which.min(cost),dim(cost));a<-ij[1,1];b<-ij[1,2];ix<-integer(n);for(h in N:1L){ix[k-h]<-a;ix[k+h]<-b;v<-trace[[h]];b<-v$jj[a,b];a<-v$ii[a,b]};stopifnot(a==b);ix[k]<-a;vapply(seq_len(n),function(i).mt_hex(p[[i]][ix[i],,drop=FALSE]),character(1))}
  rad<-dp();if(is.null(rad))return(list(status='pool_infeasible',colours=colours));out<-dp(TRUE,rad)
 }
 list(status='ok',colours=out,additional_max=max(mythos_delta_e(.mt_lab(.mt_rgb(out)),.mt_lab(x))),metrics=assess_continuous(out,type,opposite))
}
