# python build/pose.py saida.npz clipe:quadro ... (bind = pose do modelo) -> malhas posadas
import sys; sys.path.insert(0,'build'); from esq import *; import json
z=np.load('tmp/corpo.npz'); P,W,N=z['P'],z['W'],z['N']; nm,pai,bind,rest,loc,BW,_=esqueleto(); S=[]
def RQ(q): q=np.array(q)/np.linalg.norm(q); return Rq(q)
for a in sys.argv[2:]:
    if a=='bind': S.append(P); continue
    c,f=(a.split(':')+['0'])[:2]
    if c=='descanso': S.append(pele(P,W,bind,rest)); continue
    d=json.load(open('../export/clipes/json/%s.json'%c)); f=int(float(f)*(d['quadros']-1)) if '.' in f else int(f); f=min(f,d['quadros']-1); M=[]
    for k,n in enumerate(nm):
        L=loc[k].copy(); q=d['ossos'].get(n)
        if q is not None: q=np.array(q).reshape(-1,7)[f]; D=np.eye(4); D[:3,:3]=RQ(q[:4]); D[:3,3]=q[4:]*(.88 if n in('Raiz','Quadril') else .75); L=L@D
        M.append(L if pai[k]<0 else M[pai[k]]@L)
    q=pele(P,W,bind,M); S.append(q); H=M; I={n:k for k,n in enumerate(nm)}; print(a,'chao',q[:,1].min().round(2),'patas',[q[W[:,I[b]]>.5][:,1].min().round(2) for b in('Dedos_DD','Dedos_DE','Dedos_TD','Dedos_TE')])
np.savez(sys.argv[1],S=np.array(S),T=z['T'],U=z['U'])
