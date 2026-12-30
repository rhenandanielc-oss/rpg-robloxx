"""campos por pixel do atlas (2048): peca, posicao no eixo do osso, normal -> assado/campos.npz"""
import numpy as np, json
from PIL import Image
R=2048; g=np.load('assado/baixa.npz'); E=json.load(open('build/esqueleto.json')); pcs=sorted({k[:-3] for k in g.files})
def b3(h,t,n): h,t,n=map(np.array,(h,t,n)); a=(t-h)/np.linalg.norm(t-h); n=n-a*(n@a); n/=np.linalg.norm(n); return np.stack([np.cross(n,a),a,n]),h,np.linalg.norm(t-h)
OSSO={'Corpo':'Corpo','Ferrao':'Ferrao','Quadril':'Quadril2E','Coxa':'Coxa2E','Canela':'Canela2E','Pe':'Pe2E',**{'Cauda%d'%i:'Cauda%d'%i for i in range(1,6)},**{k:k+'E' for k in('Braco','Antebraco','Mao','Dedo','Quelicera')}}
ID=np.full((R,R),-1,'i1'); P=np.zeros((R,R,3),'f4'); N=np.zeros((R,R,3),'f4'); W=np.zeros((R,R,3),'f4')
for i,p in enumerate(pcs):
    uv,co,no=(g[p+'_'+k].astype(float) for k in('uv','co','no')); B,h,L=b3(*E[OSSO[p]]) if p in OSSO else (np.eye(3),np.zeros(3),1); lc=(co-h)@B.T; ln=no@B.T; px=np.stack([uv[...,0]*R-.5,(1-uv[...,1])*R-.5],-1)
    for t,c,n,w in zip(px,lc,ln,co):
        x0,y0=np.floor(t.min(0)-5).astype(int).clip(0,R-1); x1,y1=np.ceil(t.max(0)+5).astype(int).clip(0,R-1); d=(t[1,0]-t[0,0])*(t[2,1]-t[0,1])-(t[2,0]-t[0,0])*(t[1,1]-t[0,1])
        if abs(d)<1e-6: continue
        X,Y=np.meshgrid(np.arange(x0,x1+1),np.arange(y0,y1+1)); u=((X-t[0,0])*(t[2,1]-t[0,1])-(t[2,0]-t[0,0])*(Y-t[0,1]))/d; v=((t[1,0]-t[0,0])*(Y-t[0,1])-(X-t[0,0])*(t[1,1]-t[0,1]))/d; k=np.stack([1-u-v,u,v],-1); mi=k.min(-1); hd=max(1.,np.sqrt(abs(d))); de=mi*hd                                                     # folga em pixels para a margem
        den=mi>-1e-4; fo=(de>-5)&(ID[y0:y1+1,x0:x1+1]<0); s=ID[y0:y1+1,x0:x1+1]; m=den|fo; ks=k.clip(-.3,1.3)
        P[y0:y1+1,x0:x1+1][m]=(ks@c)[m]; N[y0:y1+1,x0:x1+1][m]=(ks@n)[m]; W[y0:y1+1,x0:x1+1][m]=(ks@w)[m]; s[m]=i
N/=np.linalg.norm(N,axis=-1,keepdims=True)+1e-9; np.savez('assado/campos.npz',ID=ID,P=P,N=N,W=W,pecas=np.array(pcs)); print(pcs,(ID>=0).mean())
