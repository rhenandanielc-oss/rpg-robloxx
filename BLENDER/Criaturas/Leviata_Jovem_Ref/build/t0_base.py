"""campos e mascaras comuns das texturas. usado por t1_pinta.py e t2_lendaria.py"""
import numpy as np, os, json
from PIL import Image, ImageFilter
AQ=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); os.chdir(AQ); N=2048
su=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1)).astype('f4')
mix=lambda a,b,k:a+(b-a)*(k[...,None] if np.ndim(b)>np.ndim(k) or np.ndim(a)>np.ndim(k) else k)
def bl(a,s):
    """desfoque de um canal (qualquer faixa)"""
    lo,hi=float(a.min()),float(a.max()); e=max(hi-lo,1e-6); im=Image.fromarray(((a-lo)/e).astype('f4')); k=max(1,int(round(s))); 
    for _ in range(2): im=im.filter(ImageFilter.BoxBlur(k)) if False else Image.fromarray(caixa(np.asarray(im),k))
    return np.asarray(im)*e+lo
def caixa(a,k):
    for ax in(0,1):
        c=np.cumsum(np.concatenate([np.repeat(np.take(a,[0],ax),k+1,ax),a,np.repeat(np.take(a,[-1],ax),k,ax)],ax),ax,dtype='f8'); n=a.shape[ax]; a=((np.take(c,np.arange(2*k+1,2*k+1+n),ax)-np.take(c,np.arange(0,n),ax))/(2*k+1)).astype('f4')
    return a
def raster(uv,co,no,reg,n=N):
    P=np.zeros((n,n,3),'f4'); R=np.zeros((n,n,3),'f4'); G=-np.ones((n,n),'i2')
    for t in range(len(uv)):
        a,b,c=[(u[0]*n,(1-u[1])*n) for u in uv[t]]; x0,x1=max(int(min(a[0],b[0],c[0]))-1,0),min(int(max(a[0],b[0],c[0]))+2,n); y0,y1=max(int(min(a[1],b[1],c[1]))-1,0),min(int(max(a[1],b[1],c[1]))+2,n); d=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
        if abs(d)<1e-9 or x1<=x0 or y1<=y0: continue
        X,Y=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5); u=((b[1]-c[1])*(X-c[0])+(c[0]-b[0])*(Y-c[1]))/d; v=((c[1]-a[1])*(X-c[0])+(a[0]-c[0])*(Y-c[1]))/d; w=1-u-v; e=.6*max(abs(b[1]-c[1])+abs(c[0]-b[0]),1)/abs(d)*0+.012; m=(u>-e)&(v>-e)&(w>-e)
        if not m.any(): continue
        q=np.stack([u,v,w],-1)[m]; P[y0:y1,x0:x1][m]=q@co[t]; R[y0:y1,x0:x1][m]=q@no[t]; G[y0:y1,x0:x1][m]=reg[t]
    return P,R/np.maximum(np.linalg.norm(R,axis=2,keepdims=True),1e-6),G
def borda(im,ok,n=14):
    """estica para fora da ilha e enche o resto com a media (sem risco na costura)"""
    im=im.copy(); o=ok.copy(); um=im.ndim==2
    if um: im=im[...,None]
    for _ in range(n):
        s=np.zeros_like(im); k=np.zeros(o.shape,'f4')
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0),(1,1),(-1,-1),(1,-1),(-1,1)): so=np.roll(o,(dy,dx),(0,1)); s+=np.roll(im,(dy,dx),(0,1))*so[...,None]; k+=so
        f=(k>0)&~o; im[f]=s[f]/k[f][:,None]; o|=f
    im[~o]=im[ok].mean(0); return im[...,0] if um else im
_g=np.random.default_rng(5).random((64,64,64)).astype('f4')
def ruido(P,e,off=0.):
    """ruido 3D suave (0..1) com celula de e studs"""
    q=P/e+off; i=np.floor(q).astype(int); f=(q-i).astype('f4'); f=f*f*(3-2*f); i&=63; j=(i+1)&63; g=lambda a,b,c:_g[a,b,c]; x,y,z=f[...,0],f[...,1],f[...,2]
    c0=g(i[...,0],i[...,1],i[...,2])*(1-x)+g(j[...,0],i[...,1],i[...,2])*x; c1=g(i[...,0],j[...,1],i[...,2])*(1-x)+g(j[...,0],j[...,1],i[...,2])*x; c2=g(i[...,0],i[...,1],j[...,2])*(1-x)+g(j[...,0],i[...,1],j[...,2])*x; c3=g(i[...,0],j[...,1],j[...,2])*(1-x)+g(j[...,0],j[...,1],j[...,2])*x
    return (c0*(1-y)+c1*y)*(1-z)+(c2*(1-y)+c3*y)*z
fbm=lambda P,e,o=0.:(ruido(P,e,o)+.5*ruido(P,e/2,o+7)+.25*ruido(P,e/4,o+13))/1.75
def ladrilho(arq,lado): return np.asarray(Image.open(arq).convert('RGB').resize((lado,lado),Image.LANCZOS),'f4')/255
def tri(T,P,R,e):
    """projeta o ladrilho nos 3 eixos; e = studs por ladrilho"""
    n=T.shape[0]; w=np.abs(R)**5; w/=w.sum(-1,keepdims=True)+1e-9; s=0
    for k,(a,b) in enumerate(((1,2),(1,0),(0,2))):                                                   # normal X -> (y,z) ; Z -> (y,x) ; Y -> (x,z)
        kk=(0,2,1)[k]; u=P[...,a]/e*n+k*137; v=-P[...,b]/e*n+k*71; i=np.floor(u).astype(int); j=np.floor(v).astype(int); fu=(u-i)[...,None]; fv=(v-j)[...,None]; i%=n; j%=n; i1=(i+1)%n; j1=(j+1)%n; s=s+w[...,kk:kk+1]*((T[j,i]*(1-fu)+T[j,i1]*fu)*(1-fv)+(T[j1,i]*(1-fu)+T[j1,i1]*fu)*fv)
    return s.astype('f4')
EYE=(np.array([2.47,-22.99,8.24]),.54); DI=np.array([.90,-.42,.03]); DI/=np.linalg.norm(DI); RR=np.cross([0,0,1],DI); RR/=np.linalg.norm(RR); UU=np.cross(DI,RR)
def enche(v,bom,falta,n=8):
    """completa os pixels sem dado com a media dos vizinhos bons"""
    v=v.copy(); o=bom.copy(); um=v.ndim==2; v=v[...,None] if um else v
    for _ in range(n):
        s=np.zeros_like(v); k=np.zeros(o.shape,'f4')
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)): so=np.roll(o,(dy,dx),(0,1)); s+=np.roll(v,(dy,dx),(0,1))*so[...,None]; k+=so
        f=(k>0)&~o&falta
        if not f.any(): break
        v[f]=s[f]/k[f][:,None]; o|=f
    r=falta&~o; v[r]=v[bom].mean(0) if r.any() else 0; return v[...,0] if um else v
class C: pass
def campos(nm):
    c=C(); z=np.load('assado/%s_uv.npz'%nm); c.Pl,c.Rl,c.G=raster(z['uv'],z['co'],z['no'],z['reg']); c.ok=c.G>=0; L=lambda k:np.load('assado/%s_%s.npy'%(nm,k))[...,:3].astype('f4'); c.P=L('pos'); c.R=L('nor'); r=L('rel'); c.r1,c.r2,c.r3=r[...,0],r[...,1],r[...,2]; m=L('mas'); c.dente,c.ventre=m[...,0],m[...,1]; c.ao=L('ao')[...,0]; c.tan=L('tan')
    cov=np.load('assado/%s_pos.npy'%nm)[...,3]>.99; dist=np.linalg.norm(c.P-c.Pl,axis=2); bom=cov&(dist<.9)&c.ok&(c.G<6); falta=c.ok&~bom&(c.G<6); print(nm,'pixels sem dado',int(falta.sum()),'de',int(c.ok.sum()))
    for k in('r1','r2','r3','dente','ventre','ao','tan','R'): v=getattr(c,k); w=enche(v,bom,falta); setattr(c,k,w)
    longe=(~bom)|(c.G>=6); c.longe=longe&c.ok; c.P=np.where(longe[...,None],c.Pl,c.P); c.R=np.where((c.G>=6)[...,None],c.Rl,c.R)
    for k in('r1','r2','r3','dente','ventre'): v=getattr(c,k); v[c.G>=6]=0
    c.ao[c.G>=6]=.75; c.tan[c.G>=6]=(.5,.5,1.)
    x,y,h=c.P[...,0],c.P[...,1],c.P[...,2]
    # carne: dentro da fileira de dentes
    xt=np.interp(y,[-29.6,-29.2,-28.5,-27.4,-26,-24.5,-23.5,-22.6],[.05,.55,1.05,1.62,2.02,2.36,2.55,2.75]).astype('f4'); cima=c.R[...,2]<-.05; baixo=c.R[...,2]>.05
    dentro=su(xt-x,-.10,.10)*su(-22.05-y,0,.35)*((cima&(h>5.6)&(h<7.5))|(baixo&(h>3.0)&(h<5.9))|((y>-24.4)&(c.R[...,1]<-.25)&(h>4.2)&(h<6.9))); c.carne=dentro*(1-np.clip(c.dente,0,1)); c.carne[c.G>=6]=0
    c.lingua=c.carne*su(1.45-x,0,.35)*baixo*su(h,4.0,4.3)*su(y,-28.7,-28.2); c.dente=np.clip(c.dente,0,1)
    c.olho=c.G==7; q=(c.Pl-EYE[0]); q=q/np.maximum(np.linalg.norm(q,axis=2,keepdims=True),1e-6); c.ea=np.arccos(np.clip(q@DI,-1,1)); c.eu=(q@RR); c.ev=(q@UU); c.palp=(c.G==6)|(c.G==8)
    c.pele=(1-c.carne)*(1-c.dente)*(~c.olho); return c
def salva(a,arq,lado=1024):
    a=np.clip(a,0,1); im=Image.fromarray((a*255+.5).astype('u1')); im=im.resize((lado,lado),Image.LANCZOS) if lado!=a.shape[0] else im; im.save(arq,optimize=True)
