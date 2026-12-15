#!/usr/bin/env python3
"""Build a self-contained public gallery directly from package data (stdlib only)."""
from pathlib import Path
import re,csv,json,collections,argparse,math,itertools,statistics
root=Path(__file__).resolve().parents[1]
R=root/'R'; ext=root/'inst/extdata'
def text(name): return (R/name).read_text()
def block(s,key): return s.split(key+' <- list(',1)[1].split('\n)',1)[0]
def colours(s): return re.findall(r'"(#[0-9A-Fa-f]{6})"',s)
def parse(s,key):
    return {n:colours(c) for n,c in re.findall(r'"([^"]+)"\s*=\s*c\(([^)]*)\)',block(s,key))}
original=parse(text('02-original.R'),'mythos_palettes')
final=parse(text('04-continuous.R'),'mythos_continuous_luts')
types=dict(re.findall(r'"([^"]+)"="(sequential|diverging|cyclic)"',text('04-continuous.R').split('mythos_continuous_types <-')[1]))
# Keep the unadjusted continuous reference trajectories, not the retired optimised designs.
ref=parse(text('05-previous.R'),'mythos_reference_luts')
cat={n:{'minimum_change':colours(a),'white':colours(b)} for n,a,b in re.findall(r'(\w+)\s*=\s*list\(standard\s*=\s*c\(([^)]*)\),\s*white\s*=\s*c\(([^)]*)\)',text('03-categorical.R'))}
mat=[[float(x) for x in m.split(',')] for m in re.findall(r'matrix\(c\(([^)]*)\)',text('00-matrices.R'))]
def read_csv(n):
    with (ext/n).open(newline='') as f: return list(csv.DictReader(f))
# Reproduce the native R assessment formulae for the website, without external dependencies.
# The colour-vision matrices act on linear RGB; no 8-bit rounding during assessment.
def linear(c):
    return tuple(x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in (int(c[i:i+2],16)/255 for i in (1,3,5)))
def lab(x):
    z=[sum(a*b for a,b in zip(row,x))/white for row,white in zip(((.412453,.357580,.180423),(.212671,.715160,.072169),(.019334,.119193,.950227)),(.95047,1,1.08883))]
    X,Y,Z=[v**(1/3) if v>.008856 else 7.787*v+16/116 for v in z]
    return (116*Y-16,500*(X-Y),200*(Y-Z))
def de(x,y):
    L,a,b=x; M,A,B=y; C=(math.hypot(a,b)+math.hypot(A,B))/2
    G=.5*(1-math.sqrt(C**7/(C**7+25**7))); a*=1+G; A*=1+G
    c1=math.hypot(a,b); c2=math.hypot(A,B); h1=math.degrees(math.atan2(b,a))%360 if c1 else 0; h2=math.degrees(math.atan2(B,A))%360 if c2 else 0
    dh=h2-h1; dh=dh-360 if dh>180 else dh+360 if dh< -180 else dh
    if not c1*c2: dh=0
    dH=2*math.sqrt(c1*c2)*math.sin(math.radians(dh/2)); l=(L+M)/2; c=(c1+c2)/2; h=(h1+h2)/2
    if not c1*c2: h=h1+h2
    elif abs(h1-h2)>180: h+=180 if h1+h2<360 else -180
    cos=lambda v:math.cos(math.radians(v))
    T=1-.17*cos(h-30)+.24*cos(2*h)+.32*cos(3*h+6)-.20*cos(4*h-63)
    Sl=1+.015*(l-50)**2/math.sqrt(20+(l-50)**2); Sc=1+.045*c; Sh=1+.015*c*T
    Rt=-2*math.sqrt(c**7/(c**7+25**7))*math.sin(math.radians(60*math.exp(-((h-275)/25)**2)))
    u=(M-L)/Sl; v=(c2-c1)/Sc; w=dH/Sh
    return math.sqrt(max(0,u*u+v*v+w*w+Rt*v*w))
def views(cols):
    xs=[linear(c) for c in cols]
    for m in mat:
        yield [lab(tuple(max(0,min(1,sum(m[3*i+j]*x[j] for j in range(3)))) for i in range(3))) for x in xs]
def assess(cols,base,typ):
    n=len(cols); drift=[de(lab(linear(a)),lab(linear(b))) for a,b in zip(cols,base)]
    out={'max_drift':max(drift),'changed':sum(a.upper()!=b.upper() for a,b in zip(cols,base)),'unique':len(set(c.upper() for c in cols))}
    if typ=='categorical':
        out['separation']=min(de(a,b) for z in views(cols) for a,b in itertools.combinations(z,2))
        out['contrast']=min(1.05/(.05+sum(a*b for a,b in zip(linear(c),(.2126,.7152,.0722)))) for c in cols)
    else:
        cyclic=typ=='cyclic'; pairs=[(i,(i+1)%n) for i in range(n if cyclic else n-1)]
        cv=[]; viol=0; margins=[]; direction=None
        for z in views(cols):
            if direction is None: direction=1 if z[-1][0]>z[0][0] else -1
            ds=[de(z[i],z[j]) for i,j in pairs]; cv.append(statistics.pstdev(ds)/max(statistics.mean(ds),1e-12))
            if typ=='sequential': viol+=sum((z[j][0]-z[i][0])*direction<=0 for i,j in pairs)
            if typ=='diverging':
                k=n//2; viol+=sum((z[j][0]-z[i][0])*(1 if i<k else -1)<=0 for i,j in pairs)
                margins.extend(de(z[k-h],z[k+h])-(20 if h==k else 10*h/k) for h in range(1,k+1))
            if cyclic: margins.extend(de(z[i],z[i+n//2])-20 for i in range(n//2))
        out.update(cv=max(cv),light_viol=None if cyclic else viol,opposite_margin=min(margins) if margins else None)
    return out
# These labels describe the textual basis of the colours, not when the designs were made.
# For the ten combined/periodic scales, use their existing source descriptions to classify the motif.
combined={'Persephone_alt':'symbolic and interpretive','Scylla_Charybdis':'symbolic and interpretive','Apollo_Artemis':'symbolic and interpretive','Prometheus_Olympus':'symbolic and interpretive','Aegean_Underworld':'symbolic and interpretive','Eos_Nyx':'direct and interpretive','Helios_cyclic':'direct and interpretive','Selene_cycle':'symbolic and interpretive','Seasons':'direct and interpretive','Oceanus_cycle':'symbolic and interpretive'}
rows=[]
for r in read_csv('classical_sources.csv'):
    n=r['name']; typ=types.get(n,'categorical')
    base=original[n] if typ=='categorical' else ref[n]
    variants={'unadjusted':base, **cat[n]} if typ=='categorical' else {'unadjusted':base,'minimum_change':final[n]}
    source={k:r[k] for k in ('quote','work','location','translator','url','explanation','text_kind','audit_note')}
    source['evidence']=combined.get(n,r['evidence'])
    if n=='Persephone_alt': source['explanation']='The contrast between the underworld and the return of spring inspires the two sides of this diverging scale.'
    source['audit_note']=re.sub(r'^Derived design; source inherited from [^.]+\. ', '',source['audit_note'])
    rows.append({'name':n,'type':typ,'variants':variants,'source':source,'metrics':{k:assess(v,base,typ) for k,v in variants.items()}})
assert len(rows)==60 and len(original)==50 and len(mat)==31
assert collections.Counter(r['type'] for r in rows)=={'categorical':32,'sequential':17,'diverging':7,'cyclic':4}
for r in rows:
    assert all(v and all(re.fullmatch(r'#[0-9A-Fa-f]{6}',c) for c in v) for v in r['variants'].values())
    assert len(r['variants']['minimum_change']) == (257 if r['type']=='diverging' else 256) if r['type']!='categorical' else True
    assert set(r['variants'])==({'minimum_change','unadjusted','white'} if r['type']=='categorical' else {'minimum_change','unadjusted'})
    if r['type']=='categorical':
        assert r['metrics']['minimum_change']['separation']>=10-1e-8
        assert r['metrics']['white']['separation']>=10-1e-8 and r['metrics']['white']['contrast']>=3-1e-8
    else:
        m=r['metrics']['minimum_change']; assert m['unique']==len(r['variants']['minimum_change']) and (m['light_viol'] is None or m['light_viol']==0) and (m['opposite_margin'] is None or m['opposite_margin']>=-1e-8)
assert abs(de((50,2.6772,-79.7751),(50,0,-82.7485))-2.0425)<.0001
payload={'palettes':rows,'matrices':mat,'benchmarks':read_csv('benchmark_continuous_summary.csv'),'matrix_notice':(root/'inst/COPYRIGHTS/colorspacious-MIT.txt').read_text()}
# JSON script payload is data, not executable code. Escape < for HTML safety.
js=json.dumps(payload,ensure_ascii=False,separators=(',',':')).replace('<','\\u003c')
tpl=(root/'website/template.html').read_text()
parser=argparse.ArgumentParser(); parser.add_argument('--repository',default=''); parser.add_argument('--docs',action='store_true'); parser.add_argument('--output',type=Path,default=root/'website/index.html'); args=parser.parse_args()
if args.repository and not re.fullmatch(r'https://github\.com/[\w.-]+/[\w.-]+',args.repository): parser.error('repository must be a GitHub repository URL')
config=json.dumps({'repository':args.repository,'docs':args.docs},separators=(',',':'))
html=tpl.replace('/*__DATA__*/',js).replace('{"repository":"","docs":false}',config)
assert html!=tpl
args.output.parent.mkdir(parents=True,exist_ok=True); args.output.write_text(html)
print('Exported',len(rows),'designs,',sum(len(v) for r in rows for v in r['variants'].values()),'stored RGB samples,',len(mat),'view matrices')
