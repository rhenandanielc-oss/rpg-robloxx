import numpy as np
def borra(a,s,volta=False):
    """gaussiana separavel em numpy (a: HxW ou HxWxC); volta=True repete na borda (textura que se repete)"""
    a=np.asarray(a,'f4'); n=max(1,int(np.ceil(s*3))); k=np.exp(-.5*(np.arange(-n,n+1)/s)**2).astype('f4'); k/=k.sum(); v=volta if isinstance(volta,(tuple,list)) else (volta,volta)
    for e in (0,1):
        p=[(0,0)]*a.ndim; p[e]=(n,n); b=np.pad(a,p,'wrap' if v[e] else 'edge'); m=a.shape[e]
        if 2*n+1>64:                                                          # janela grande: usa FFT
            L=b.shape[e]; f=np.fft.rfft(b,axis=e); K=np.zeros(L,'f4'); K[:2*n+1]=k; fk=np.fft.rfft(K); sh=[1]*a.ndim; sh[e]=-1; c=np.fft.irfft(f*fk.reshape(sh),L,axis=e); a=np.take(c,np.arange(2*n,2*n+m),axis=e).astype('f4')
        else:
            o=np.zeros_like(a)
            for i,w in enumerate(k): o+=w*np.take(b,np.arange(i,i+m),axis=e)
            a=o
    return a
def ruido(h,w,oit,rng,p=.55):
    """ruido suave que se repete nos dois lados; oit=lista de (celulas y, celulas x)"""
    o=np.zeros((h,w),'f4'); a=1.; tot=0
    for cy,cx in oit:
        g=np.pad(rng.random((cy,cx)).astype('f4'),(0,1),mode='wrap'); ys=np.linspace(0,cy,h,endpoint=False); xs=np.linspace(0,cx,w,endpoint=False); i=ys.astype(int); j=xs.astype(int); t=(ys-i)[:,None]; u=(xs-j)[None]; t=t*t*(3-2*t); u=u*u*(3-2*u)
        o+=a*((g[i][:,j]*(1-u)+g[i][:,j+1]*u)*(1-t)+(g[i+1][:,j]*(1-u)+g[i+1][:,j+1]*u)*t); tot+=a; a*=p
    return o/tot
su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1))
