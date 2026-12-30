import sys; A=sys.argv[1:]; sys.argv=['x','nada']; sys.path.insert(0,'anim'); import io,contextlib
from clipes import *; import choques as Q
from choques import forma,dentro,quadro,carrega,F
for k in PERNAS:
    for b in('Coxa','Canela','Pe'): F[b+k]=forma(b+k,6)
def pen(n):
    d=carrega(n); m={}
    for f in range(0,d['quadros']):
        X=quadro(d,f)
        for i in '123':
            for l in 'E':
                j=str(int(i)+1); 
                for a in('Coxa','Canela','Pe'):
                    for b in('Coxa','Canela','Pe'):
                        p,q=a+i+l,b+j+l; v=max(dentro(VV[WW==IX[p]]@X[p][0].T+X[p][1],q,X),dentro(VV[WW==IX[q]]@X[q][0].T+X[q][1],p,X)); m[i+j]=max(m.get(i+j,0),round(v,2))
    return m
def pec(y,x): return {k:ar(x[int(k[0])-1]*(1 if k[1]=='E' else -1),y[int(k[0])-1],0) for k in PERNAS}
Y={'a':((-4.3,-.75,3.55,7.7),(8.3,9.35,9.45,8.25)),'b':((-5.2,-1.3,3.7,8.4),(8.2,9.5,9.6,8.2)),'c':((-5.6,-1.5,3.9,9.0),(7.9,9.6,9.7,7.9)),'d':((-6.0,-1.6,4.2,9.6),(7.6,9.8,9.9,7.6))}
for T,v,du in ((.60,8.5,.6),(.5,8.5,.6),(.34,19,.48),(.30,19,.48)):
    for y in Y:
        with contextlib.redirect_stdout(io.StringIO()): marcha('_t',T,(0,-v),du,1.25,corpo_andar(br=BAND),pe=pec(*Y[y])); 
        print(T,v,'exc %.2f'%(v*T*du/2),y,pen('_t'),'falta',REL[-1]['falta'],flush=True)
os.remove('anim/json/_t.json')
