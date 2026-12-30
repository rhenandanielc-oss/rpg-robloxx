"""campos por pixel do atlas (2048): posicao, normal e garra (0..1) da metade do corpo -> assado/campos.npz"""
import numpy as np
R=2048; SUL=-.002; g=np.load('assado/baixa.npz'); A=np.load('assado/alta_curv.npz'); print({k:A[k].shape for k in A.files}); M=np.load('meshy/m2_geo.npz'); co,tri=M['co'],M['tri']
uv,c3,n3=(g[k].astype(float) for k in('uv','co','no')); px=np.stack([uv[...,0]*R-.5,(1-uv[...,1])*R-.5],-1); D=np.zeros((R,R),bool); P=np.zeros((R,R,3),'f4'); N=np.zeros((R,R,3),'f4'); F=np.full((R,R),-1,'i4')
for i,(t,c,n) in enumerate(zip(px,c3,n3)):
    x0,y0=np.floor(t.min(0)-5).astype(int).clip(0,R-1); x1,y1=np.ceil(t.max(0)+5).astype(int).clip(0,R-1); d=(t[1,0]-t[0,0])*(t[2,1]-t[0,1])-(t[2,0]-t[0,0])*(t[1,1]-t[0,1])
    if abs(d)<1e-6: continue
    X,Y=np.meshgrid(np.arange(x0,x1+1),np.arange(y0,y1+1)); u=((X-t[0,0])*(t[2,1]-t[0,1])-(t[2,0]-t[0,0])*(Y-t[0,1]))/d; v=((t[1,0]-t[0,0])*(Y-t[0,1])-(X-t[0,0])*(t[1,1]-t[0,1]))/d; k=np.stack([1-u-v,u,v],-1); mi=k.min(-1); de=mi*max(1.,np.sqrt(abs(d))); s=D[y0:y1+1,x0:x1+1]; f=F[y0:y1+1,x0:x1+1]; m=(mi>-1e-4)|((de>-5)&(f<0)); ks=k.clip(-.3,1.3)
    P[y0:y1+1,x0:x1+1][m]=(ks@c)[m]; N[y0:y1+1,x0:x1+1][m]=(ks@n)[m]; f[m]=i; s[m]=True
N/=np.linalg.norm(N,axis=-1,keepdims=True)+1e-9
# garras: ponta de cada dedo + comprimento visto de cima; o plano do anel e inclinado (em cima vai mais longe). valor = 0 na base .. 1 na ponta
G=np.full((R,R),-1.,'f4'); G[...]=-1
PONTAS=[((1.30,-6.96,.13),.40,0),((2.14,-7.69,.18),.42,0),((3.0,-7.84,.16),.52,0),((3.59,-7.47,.18),.46,0),((3.82,-6.75,.16),.39,0),((3.66,-5.96,.18),.30,0),((1.44,.29,.22),.40,1),((2.45,-.48,.19),.46,1),((3.37,-.37,.17),.50,1),((3.9,.03,.19),.46,1),((4.07,.72,.20),.39,1),((3.85,1.32,.21),.31,1)]
CE=((2.6,-6.35),(2.55,.85))
for t,l,q in PONTAS:
    t=np.array(t); o=t[:2]-CE[q]; o/=np.linalg.norm(o); v=P-t; d=-(v[...,0]*o[0]+v[...,1]*o[1]); w=abs(v[...,0]*-o[1]+v[...,1]*o[0]); lim=l*(.66+.34*np.clip(P[...,2]/.55,0,1.15)); m=D&(d<lim)&(d>-.1)&(w<.10+.36*np.clip(d,0,1)+.03)&(P[...,2]<.8); G=np.where(m,np.maximum(G,1-np.clip(d/lim,0,1)),G)
np.savez('assado/campos.npz',D=D,P=P,N=N,G=G); print(D.mean(),(G>=0).sum())
