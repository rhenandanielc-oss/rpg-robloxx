import sys; sys.path.insert(0,'anim'); import clipes as C; from motor import *
m=PC=='Nadadeira'; mE=m&(VV[:,0]>0); mD=m&(VV[:,0]<0); P0_=E.ossos()['NadadeiraE'][0]
def teste(cs,lado,ops):
    r=[]
    for op in ops:
        a,b,g=op; mn=9; al=9; co=9
        for c in cs:
            G=c['giros']; s=1 if lado=='E' else -1; G['Nadadeira'+lado]=(g,s*a,s*b); G['NadadeiraPonta'+lado]=(0,s*a*.2,s*b*.2); X=pose(c); q=pele(X)[mE if lado=='E' else mD]; mn=min(mn,q[:,2].min()); al=min(al,(np.hypot(q[:,0]-C.ALVO[0],q[:,1]-C.ALVO[1])-1.5).min()); Q=X['_P'][::3]; d=np.linalg.norm(q[::3,None]-Q[None],axis=-1)-RA[::3]; co=min(co,np.where(abs(VV[mE if lado=='E' else mD][::3,1][:,None]-US[::3][None])>4,d,9).min())
        r.append((round(mn,2),round(co,2),round(al,2),op))
    return r
cs=[C.espiral_entra(t) for t in (.35,.5,.65,.8,.95)]+[C.espiral_pose(0.)]
import itertools
ops=list(itertools.product((-80,-60,-40,-20,0),(20,40,60,75),(-40,0,40)))
for l in 'ED':
    r=teste(cs,l,ops); r.sort(key=lambda x:-min(x[0]+.1,x[1]*.6,.3 if l=='E' else x[2])); print(l,r[:6])
