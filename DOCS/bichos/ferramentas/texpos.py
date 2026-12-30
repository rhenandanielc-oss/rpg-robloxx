"""texpos: posicao 3D de cada texel de uma malha (para achar e pintar olhos)"""
import numpy as np
def texpos(P,uv,tri,N):
    X=np.full((N,N,3),np.nan); U=uv.astype(float)%1.0001*N-.5
    for t in tri:
        a,b,c=U[t]; x0,y0=np.floor(np.minimum(np.minimum(a,b),c)-1).astype(int); x1,y1=np.ceil(np.maximum(np.maximum(a,b),c)+1).astype(int); x0=max(x0,0); y0=max(y0,0); x1=min(x1,N-1); y1=min(y1,N-1)
        if x1<x0 or y1<y0 or x1-x0>N/2: continue
        d=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
        if abs(d)<1e-9: continue
        yy,xx=np.mgrid[y0:y1+1,x0:x1+1]; w1=((xx-a[0])*(c[1]-a[1])-(c[0]-a[0])*(yy-a[1]))/d; w2=((b[0]-a[0])*(yy-a[1])-(xx-a[0])*(b[1]-a[1]))/d; w0=1-w1-w2; m=(w0>-.12)&(w1>-.12)&(w2>-.12)
        q=w0[...,None]*P[t[0]]+w1[...,None]*P[t[1]]+w2[...,None]*P[t[2]]; s=X[y0:y1+1,x0:x1+1]; s[m]=q[m]
    return X
