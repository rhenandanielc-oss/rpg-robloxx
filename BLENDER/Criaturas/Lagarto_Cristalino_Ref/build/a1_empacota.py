"""empacota as ilhas do corpo + pecas da boca/olho na area de cima do atlas (FFT) e guarda a faixa dos cristais. python build/a1_empacota.py -> assado/uv1.npz
Atlas 1024: faixa v 0..FX = cristais ; o resto = corpo."""
import numpy as np, math; from PIL import Image, ImageDraw
g=np.load('assado/uv0.npz'); t,L=g['t'],g['L']; FX=150/1024; G=512; ALT=int(G*(1-FX)); MG=1.6
EXTRA={'carne':(1.9,1.9),'dente':(.75,1.3),'olho':(1.15,1.15),'palp':(1.2,1.0),'ling':(.9,1.9)}                            # tamanho em studs equivalentes
IL=[]                                                                                                       # (nome, triangulos)
for i in range(L.max()+1): IL.append((i,t[L==i]))
for n,(w,h) in EXTRA.items(): IL.append((n,np.array([[[0,0],[w,0],[w,h]],[[0,0],[w,h],[0,h]]],float)))
DEN={i:1.0 for i in range(L.max()+1)}
cen=g['cen']; 
for i in range(L.max()+1):
    c=cen[L==i].mean(0); 
    if c[1]<-8: DEN[i]=1.30                                                                                   # cabeca com mais detalhe
    if c[2]<1.4 and abs(c[1])<9 : DEN[i]=1.05
def raster(T,s,a):
    c,q=math.cos(a),math.sin(a); R=np.stack([T[...,0]*c-T[...,1]*q,T[...,0]*q+T[...,1]*c],-1)*s; mn=R.reshape(-1,2).min(0); R=R-mn+MG+1; mx=R.reshape(-1,2).max(0); w,h=int(math.ceil(mx[0]+MG+1)),int(math.ceil(mx[1]+MG+1)); im=Image.new('L',(w,h),0); d=ImageDraw.Draw(im)
    for x in R: d.polygon([tuple(p) for p in x],fill=255,outline=255)
    b=np.asarray(im)>0; k=int(round(MG)); o=b.copy()
    for _ in range(k): o=o|np.pad(o,1)[2:,1:-1]|np.pad(o,1)[:-2,1:-1]|np.pad(o,1)[1:-1,2:]|np.pad(o,1)[1:-1,:-2]
    return b,o,mn
def tenta(s,rot=12):
    oc=np.zeros((ALT,G),bool); P={}; ordem=sorted(IL,key=lambda x:-(lambda T:abs((T[:,1,0]-T[:,0,0])*(T[:,2,1]-T[:,0,1])-(T[:,1,1]-T[:,0,1])*(T[:,2,0]-T[:,0,0])).sum())(x[1])*DEN.get(x[0],1))
    for n,T in ordem:
        best=None; F=np.fft.rfft2(oc.astype('f4'),(ALT*2,G*2)); k=s*DEN.get(n,1.0)
        for r in range(rot if not isinstance(n,str) else 1):
            a=2*math.pi*r/rot; b,o,mn=raster(T,k,a); h,w=o.shape
            if h>ALT or w>G: continue
            C=np.fft.irfft2(F*np.conj(np.fft.rfft2(o.astype('f4'),(ALT*2,G*2))),(ALT*2,G*2))[:ALT-h+1,:G-w+1]; ok=C<.5
            if not ok.any(): continue
            Y,X=np.where(ok); i=np.argmin((Y+h)*1.0+X*.02) if True else 0; cu=Y[i]+h+X[i]*.02
            if best is None or cu<best[0]: best=(cu,Y[i],X[i],a,k,mn,b,o)
        if best is None: return None
        _,y,x,a,k,mn,b,o=best; oc[y:y+o.shape[0],x:x+o.shape[1]]|=b; P[n]=(x,y,a,k,mn)
    return P,oc
lo,hi=6.,40.; bom=None
for _ in range(8):
    m=(lo+hi)/2; r=tenta(m,6)
    if r: lo=m; bom=(m,r)
    else: hi=m
for f in (1.03,1.015):
    r=tenta(lo*f,16)
    if r: bom=(lo*f,r); break
s,(P,oc)=bom; print('pixels por stud (1024):',round(s*2,1),'ocupacao',oc.mean().round(3))
U=np.empty_like(t); EX={}
for n,T in IL:
    x,y,a,k,mn=P[n]; c,q=math.cos(a),math.sin(a); R=np.stack([T[...,0]*c-T[...,1]*q,T[...,0]*q+T[...,1]*c],-1)*k; R=R-mn+MG+1+np.array([x,y]); R=R/G; R[...,1]+=FX
    if isinstance(n,str): EX[n]=np.array([R.reshape(-1,2).min(0),R.reshape(-1,2).max(0)]).ravel()
    else: U[L==n]=R
# sobreposicao dentro das ilhas
cnt=np.zeros((1024,1024),'i2')
for x in U*1024:
    im=Image.new('1',(1,1)); x0=np.floor(x.min(0)).astype(int); x1=np.ceil(x.max(0)).astype(int)+1; X,Y=np.meshgrid(np.arange(x0[0],x1[0])+.5,np.arange(x0[1],x1[1])+.5); d=(x[1,0]-x[0,0])*(x[2,1]-x[0,1])-(x[2,0]-x[0,0])*(x[1,1]-x[0,1])
    if abs(d)<1e-9: continue
    u=((X-x[0,0])*(x[2,1]-x[0,1])-(x[2,0]-x[0,0])*(Y-x[0,1]))/d; v=((x[1,0]-x[0,0])*(Y-x[0,1])-(X-x[0,0])*(x[1,1]-x[0,1]))/d; cnt[x0[1]:x1[1],x0[0]:x1[0]]+=((u>1e-3)&(v>1e-3)&(u+v<1-1e-3))
print('texels sobrepostos',int((cnt>1).sum()),'de',int((cnt>0).sum())); np.savez('assado/uv1.npz',U=U.astype('f4'),FX=FX,**{'ex_'+k:v for k,v in EX.items()}); print({k:v.round(3).tolist() for k,v in EX.items()})
Image.fromarray((np.clip(cnt[::-1],0,2)*120).astype('u1')).save('review/q/uv.png')
