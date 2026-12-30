"""pernas vizinhas se atravessam? python anim/pernas.py [clipes]"""
from choques import *
for k in PERNAS:
    for b in('Coxa','Canela','Pe'): F[b+k]=forma(b+k,6)
for n in sys.argv[1:] or [os.path.basename(a)[:-5] for a in sorted(glob.glob(AQ+'/anim/json/*.json'))]:
    d=carrega(n); R_={}
    for f in range(0,d['quadros']):
        X=quadro(d,f)
        for l in 'ED':
            for i in '123':
                j=str(int(i)+1)
                for a in('Coxa','Canela','Pe'):
                    for b in('Coxa','Canela','Pe'):
                        p,q=a+i+l,b+j+l; v=max(dentro(VV[WW==IX[p]]@X[p][0].T+X[p][1],q,X),dentro(VV[WW==IX[q]]@X[q][0].T+X[q][1],p,X)); k=p+'x'+q
                        if v>R_.get(k,(.1,))[0]: R_[k]=(round(v,2),round(f/30,2))
    if R_: print(n,dict(sorted(R_.items(),key=lambda x:-x[1][0])[:6]))
