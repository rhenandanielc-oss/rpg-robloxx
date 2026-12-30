"""junta tudo no atlas 2048: cor base (Azul Oceanico), altura, relevo, aspereza e mascaras. python build/t2_atlas.py -> assado/atlas.npz + tex/T_*.png"""
import numpy as np, sys, os, json; sys.path.insert(0,'build'); from util import *; from PIL import Image; import monta as M, esq as E
N=2048; os.makedirs('tex',exist_ok=True)
F=np.load('assado/faixa.npz'); fc=F['cor'].astype('f4')/255; fa=F['alt']; ft=F['tipo']; fo=F['ao'].astype('f4'); fb=F['borda'].astype('f4'); fi_=F['ids']; PS=float(F['ps']); HF,WF=fa.shape
# cor da faixa: escama mais clara e petroleo; barriga cinza-marfim
esc=ft==0; v=np.arange(HF)[:,None]/HF
k=fi_.max()+1; idp=np.where(fi_>=0,fi_,0).ravel(); ct=np.bincount(idp,minlength=k)+1e-6; md=np.stack([np.bincount(idp,fc[...,i].ravel(),k)/ct for i in range(3)],-1); mg=fc[esc].mean(0); fc=np.where(esc[...,None],np.clip(fc*(1+.42*(mg/np.maximum(md,.02)-1))[fi_],0,1),fc)
lum=fc.mean(-1,keepdims=True); c1=fc*.80+lum*.20*np.array([.92,1.02,1.04]); c1=c1*np.array([.93,1.05,1.07])+np.array([-.004,.006,.010]); c1=c1*(.70+.30*su(v/.22)[...,None]); c1=.12*np.array([.30,.62,.72])+.88*c1; c1=c1+(c1.mean(-1,keepdims=True)-.22)*.10; perto=np.clip((v-.52)/.2,0,1)[...,None]; c1=c1*(1-.0*perto)+perto*np.array([.030,.040,.030])
c2=fc*.62+fc.mean(-1,keepdims=True)*.38; c2=c2*np.array([.90,.905,.90]); topo=np.clip((v-.74)/.10,0,1)[...,None]; c2=c2*(.80+.20*topo)+(1-topo)*np.array([-.02,.005,.012])
fx=np.where(esc[...,None],c1,c2); ra=np.clip(borra(fo,26,(False,True)),0,1); hs=fa/PS; hloc=np.clip((hs-borra(hs,30,(False,True)))/.05,-1.5,1.5); fx=fx*(.22+.78*fo**1.25)[...,None]; fx=np.where(esc[...,None],fx*(.42+.62*su((hloc+1.15)/1.5)+.10*hloc)[...,None],fx*(1+.10*hloc)[...,None]); fx=fx+fb[...,None]*esc[...,None]*np.array([.10,.105,.085])
rgb=np.zeros((N,N,3),'f4'); alt=np.zeros((N,N),'f4'); nrm=np.zeros((N,N,3),'f4'); nrm[...,2]=1; reg=np.zeros((N,N),'u1'); rug=np.full((N,N),.6,'f4'); fid=np.zeros((N,N),'i2'); ptx=np.zeros((N,N),'f4')
y0,y1=M.FAX; hh=y1-y0
def red(a,h,w,nn=False): 
    if a.ndim==2 and nn: return a[(np.arange(h)+.5).astype(int)*a.shape[0]//h][:,((np.arange(w)+.5)*a.shape[1]/w).astype(int)]
    o=[np.asarray(Image.fromarray(a[...,i].astype('f4')).resize((w,h),Image.LANCZOS)) for i in range(a.shape[2])] if a.ndim==3 else np.asarray(Image.fromarray(a.astype('f4')).resize((w,h),Image.LANCZOS)); return np.stack(o,-1) if a.ndim==3 else o
def faixa_em(a,nn=False): r=red(a,hh,N,nn); return np.concatenate([np.repeat(r[:1],y0,0),r,np.repeat(r[-1:],696-y1,0)],0)
rgb[:696]=faixa_em(fx); alt[:696]=faixa_em(fa)*(N/WF)*1.7; reg[:696]=1+faixa_em(ft,True); fid[:696]=faixa_em(fi_,True)
# ---- cabeca
R=1352; hc=np.load('assado/cab_cor.npy'); hn=np.load('assado/cab_normal.npy')*2-1; hn/=np.linalg.norm(hn,axis=-1,keepdims=True)+1e-6; cm=M.C_; co=cm['co']; P=np.full((R,R,3),np.nan,'f4'); px=np.stack([cm['uv'][...,0]*R-.5,(1-cm['uv'][...,1])*R-.5],-1)
for t,tr in zip(px,cm['t']):
    x0,yy0=np.floor(t.min(0)-7).astype(int).clip(0,R-1); x1,yy1=np.ceil(t.max(0)+7).astype(int).clip(0,R-1); d=(t[1,0]-t[0,0])*(t[2,1]-t[0,1])-(t[2,0]-t[0,0])*(t[1,1]-t[0,1])
    if abs(d)<1e-6: continue
    X,Y=np.meshgrid(np.arange(x0,x1+1),np.arange(yy0,yy1+1)); u=((X-t[0,0])*(t[2,1]-t[0,1])-(t[2,0]-t[0,0])*(Y-t[0,1]))/d; v_=((t[1,0]-t[0,0])*(Y-t[0,1])-(X-t[0,0])*(t[1,1]-t[0,1]))/d; k=np.stack([1-u-v_,u,v_],-1); mi=k.min(-1); s=P[yy0:yy1+1,x0:x1+1]; m=(mi>-1e-4)|((mi*max(1.,abs(d)**.5)>-7)&np.isnan(s[...,0])); s[m]=(k.clip(-.5,1.5)@co[tr])[m]
dentro=~np.isnan(P[...,0]); np.save('assado/cab_pos.npy',P)
# preenche o fundo da cor
W_=(hc.sum(-1)>.02).astype('f4'); C=hc*W_[...,None]
for s in(2,4,8,16): bw=borra(W_,s); bc=borra(C,s)/np.maximum(bw,1e-4)[...,None]; q=(W_<.5)&(bw>.01); C[q]=bc[q]; W_[q]=1
h=C.copy(); L=h.mean(-1,keepdims=True); az=np.clip((h[...,2:]-h[...,:1]-.02)/.10,0,1); verm=np.clip((h[...,:1]-h[...,1:2]*1.35-.03)/.08,0,1)
h=h*(1-az)+az*(h*np.array([.84,1.02,1.05])+(L-.27)*.22+.004)                                    # azul: petroleo com mais contraste
h=np.where(verm>.3,h*np.array([1.05,.80,.82]),h); cl=(1-az)*(1-verm); h=h*(1-cl)+cl*(h*np.array([.93,.915,.87])-.02)
fino=borra(L[...,0],1.0)-borra(L[...,0],7); h=h*(1+np.clip(fino*1.3,-.3,.3))[...,None]
# emenda com o tubo: nos ultimos studs a pele vira a mesma faixa do corpo
u=P[...,1]; fi=np.arctan2(P[...,0],P[...,2]-E.Z0); ro=np.hypot(P[...,0],P[...,2]-E.Z0); rt=1/np.sqrt((np.sin(fi)/E.raio(np.nan_to_num(u)))**2+(np.cos(fi)/np.where(np.cos(fi)>0,E.alt_cima(np.nan_to_num(u)),E.alt_baixo(np.nan_to_num(u))))**2)
wb=np.nan_to_num(su((u+8.45)/.75)*(1-su((ro-rt-.13)/.12))); uvf=M.uv_faixa(np.nan_to_num(u).ravel(),np.nan_to_num(fi).ravel()).reshape(R,R,2); xs=(uvf[...,0]*N)%N; ys=(1-uvf[...,1])*N
def bil(a,x,y):
    x=x-.5; y=np.clip(y-.5,0,694); i=np.floor(x).astype(int); j=np.floor(y).astype(int); fx_=(x-i); fy=(y-j); 
    if a.ndim==3: fx_,fy=fx_[...,None],fy[...,None]
    i0,i1=i%N,(i+1)%N; return (a[j,i0]*(1-fx_)+a[j,i1]*fx_)*(1-fy)+(a[j+1,i0]*(1-fx_)+a[j+1,i1]*fx_)*fy
sc_=bil(rgb,xs,ys); sa=bil(alt,xs,ys); st=reg[np.clip(ys,0,695).astype(int),(xs%N).astype(int)]
h=h*(1-wb[...,None])+sc_*wb[...,None]
# relevo da faixa na cabeca: densidade local em relacao a faixa
gx=np.gradient(sa,axis=1); gy=np.gradient(sa,axis=0); pul=(abs(gx)>6)|(abs(gy)>6); gx[pul]=0; gy[pul]=0; g=np.sqrt(np.abs(np.gradient(uvf[...,0]*N,axis=1)*np.gradient(ys,axis=0)-np.gradient(uvf[...,0]*N,axis=0)*np.gradient(ys,axis=1)))+1e-3; g=np.clip(np.where(np.isfinite(g),g,1),.3,3)
n2=np.stack([-gx/g*1.0,gy/g*1.0,np.ones_like(gx)],-1); n2=np.nan_to_num(n2); n2/=np.linalg.norm(n2,axis=-1,keepdims=True); hn=np.nan_to_num(hn); hn[~dentro]=[0,0,1]; hx=hn*np.array([1.25,1.25,1]); hx=hx*(1-wb[...,None])+n2*wb[...,None]; hx/=np.linalg.norm(hx,axis=-1,keepdims=True)+1e-6
rgb[696:,:R]=h; nrm[696:,:R]=hx; reg[696:,:R]=3; bl_=wb>.6; reg[696:,:R][bl_]=st[bl_]; VER=np.zeros((N,N),'f4'); VER[696:,:R]=verm[...,0]*(1-wb); wbt=np.zeros((N,N),'f4'); wbt[696:,:R]=wb
# ---- leques
A=np.load('assado/leques_azul.npy'); raios=json.load(open('assado/raios.json'))
from PIL import ImageDraw
rmask=np.zeros((N,N),'f4')
for n,(x0,yy0,s,g_) in M.LUG.items():
    im=Image.open('tex/fonte/leque_%s.png'%n); w,hh_=im.size; cx,cy,_,_=M.CAX[n]
    # mapa de raio: distancia a linha do raio
    dr=np.full((hh_,w),99.,'f4'); wr=np.zeros((hh_,w),'f4'); Y,X=np.mgrid[0:hh_,0:w]
    for r in raios[n]:
        r=np.array(r)-[cx,cy]; tot=np.linalg.norm(np.diff(r,axis=0),axis=1).sum(); ac=0
        for a,b in zip(r[:-1],r[1:]):
            d=b-a; l=np.linalg.norm(d); t=np.clip(((X-a[0])*d[0]+(Y-a[1])*d[1])/l**2,0,1); q=np.hypot(X-a[0]-t*d[0],Y-a[1]-t*d[1]); sf=(ac+t*l)/tot; m=q<dr; dr[m]=q[m]; wr[m]=(2.2+7.5*sf**.7)[m]; ac+=l
    c=np.asarray(im,'f4')/255
    if n=='nadadeira': c=c*(.50+.50*su((np.hypot(X-(945-cx),Y-(655-cy))-25)/75))[...,None]
    al=np.clip(1-dr/np.maximum(wr,1),0,1); alv=np.sqrt(np.clip(1-(dr/np.maximum(wr,1))**2,0,1))*wr*.55; ml=c.mean(-1); alv=alv+(borra(ml,.8)-borra(ml,5))*7*(1-al)
    arr=[np.asarray(Image.fromarray(q).resize((round(w*s),round(hh_*s)),Image.LANCZOS)) if True else 0 for q in (c[...,0],c[...,1],c[...,2],alv*s,al)]
    if g_: arr=[np.ascontiguousarray(q.T) for q in arr]
    H_,W2=arr[0].shape; yb=min(N,yy0+H_); xb=min(N,x0+W2); sl=(slice(yy0,yb),slice(x0,xb)); arr=[q[:yb-yy0,:xb-x0] for q in arr]
    cc=np.stack(arr[:3],-1); L=cc.mean(-1,keepdims=True); cc=cc*np.array([.98,1.06,1.04])+(L-.4)*.10; al_=arr[4][...,None]; L=cc.mean(-1,keepdims=True); cc=cc*(1-.50*np.clip(al_*1.6,0,1)*su((L-.36)/.25)); cc=np.where(al_>.05,cc*np.array([.90,1.02,1.0]),cc); rgb[sl]=cc; alt[sl]=arr[3]; reg[sl]=4; rmask[sl]=arr[4]; print(n,sl)
# ---- olho: iris vermelho-escura com raios finos e pupila em fenda
x0,yy0,s=M.OLHO; Y,X=np.mgrid[0:s,0:s]; X=(X+.5)/s*2-1; Y=(Y+.5)/s*2-1; X/=.94; Y/=.94; r=np.hypot(X,Y); an=np.arctan2(Y,X); rng=np.random.default_rng(2); f1=sum(np.sin(an*k+rng.uniform(0,6.3))*a for k,a in((23,.5),(41,.35),(67,.3))); ir=su((.80-r)/.05)
base=np.array([.62,.085,.045])*(1.05-.55*np.clip(r/.8,0,1)[...,None]**2)*(1+.20*f1[...,None]); base=base+np.array([.55,.24,.05])*(np.exp(-((r-.30)/.13)**2)*(.6+.25*f1))[...,None]*.55; pup=su((.17*(1-np.clip(abs(Y)/.66,0,1)**2)**.5-abs(X))/.05)*(abs(Y)<.66); base*=1-pup[...,None]*.97
ol=base*ir[...,None]+np.array([.045,.03,.03])*(1-ir[...,None]); ol+=np.exp(-((X+.28)**2+(Y+.34)**2)/.012)[...,None]*np.array([.85,.85,.9])*.8; rgb[yy0:yy0+s,x0:x0+s]=ol; reg[yy0:yy0+s,x0:x0+s]=5
# ---- chifre liso: petroleo escuro com ponta marfim e estrias
x0,yy,w_,h_=M.CHI; Y,X=np.mgrid[0:h_,0:w_]; e=X/w_; rng=np.random.default_rng(5); es=borra(rng.normal(size=(h_,w_)),1.)+borra(rng.normal(size=(h_,w_)),3.)*2; es=es/es.std()
c=np.array([.055,.15,.215])*(1-su((e-.60)/.38))[...,None]+np.array([.56,.55,.47])*su((e-.60)/.38)[...,None]; c=c*(1+.10*es+.25*np.cos((Y/h_-.5)*np.pi*2))[...,None]; rgb[yy:yy+h_,x0:x0+w_]=c; reg[yy:yy+h_,x0:x0+w_]=6; alt[yy:yy+h_,x0:x0+w_]=es*.35
# ---- relevo final: das alturas na faixa e nos leques
gx=np.gradient(alt,axis=1); gx[:,0]=gx[:,-1]=0; gx[:696,0]=(alt[:696,1]-alt[:696,-1])/2; gx[:696,-1]=(alt[:696,0]-alt[:696,-2])/2; gy=np.gradient(alt,axis=0); n=np.stack([-gx,gy,np.ones_like(gx)],-1); n/=np.linalg.norm(n,axis=-1,keepdims=True); m=(reg!=3)&(wbt<=.0); m[696:,:R]=False; nrm[m]=n[m]; x0,yy0,s=M.OLHO; nrm[yy0:yy0+s,x0:x0+s]=[0,0,1]
nrm[694:697]=[0,0,1]; rgb=np.clip(rgb,0,1)
# ---- contraste do desenho: fresta mais escura, beira da escama mais clara; membranas e barriga um pouco mais fechadas
L=rgb.mean(-1,keepdims=True); bo=np.concatenate([np.tile(L[:696],(1,3,1))[...,0],],0); bm=borra(bo,16)[:,N:2*N][...,None]; k=np.clip((L[:696]+.02)/(bm+.02),.3,2.4); ei=(reg[:696]==1)[...,None]; rgb[:696]=np.where(ei,rgb[:696]*k**.55*1.02,rgb[:696]*.93)
az_=(reg==3)&(rgb[...,2]>rgb[...,0]*1.25); q=np.clip((L+.02)/(borra(L[...,0],14)[...,None]+.02),.3,2.2); rgb=np.where(az_[...,None],rgb*q**.30,rgb); dz=np.where(reg==1,1.,az_*1.)[...,None]; rgb=rgb*(1-dz)+rgb*np.array([1.08,.95,.90])*dz; rgb=np.where((reg==4)[...,None],np.clip(rgb,0,1)**1.12*np.array([.90,.96,.95]),rgb); rgb=np.clip(rgb,0,1)
L=rgb.mean(-1); rug[:]=.55; rug=np.where((reg==1),.42+.30*np.clip(.35-L,0,.35)/.35,rug); rug=np.where(reg==2,.62,rug); rug=np.where(reg==3,.50+.12*np.clip(L-.4,0,.4)/.4,rug); rug=np.where(reg==4,.55-.12*rmask,rug); rug=np.where(VER>.3,.32,rug); rug=np.where(reg==5,.12,rug); rug=np.clip(rug-(borra(L,1)-borra(L,6))*.6,.1,.95)
np.savez_compressed('assado/atlas.npz',rgb=rgb.astype('f2'),alt=alt.astype('f2'),nrm=nrm.astype('f2'),rug=rug.astype('f2'),reg=reg,ids=fid,ver=VER.astype('f2'),raio=rmask.astype('f2'),wb=wbt.astype('f2'))
sv=lambda a,n:Image.fromarray((np.clip(a,0,1)*255+.5).astype('u1')).save('tex/%s.png'%n)
sv(rgb,'T_azul_cor'); sv(nrm*.5+.5,'T_adulto_normal'); sv(rug,'T_azul_rug'); Image.fromarray((rgb*255).astype('u1')).resize((1024,1024),Image.LANCZOS).save('review/q/atlas.png'); print('ok')
# onde esta o olho do Meshy (vermelho vivo fora da boca)
q=(verm[...,0]>.5)&dentro&(P[...,2]>E.Z0-.1)&(hc[...,0]>.35); 
if q.any(): p=P[q]; print('olho',len(p),np.median(p,0),p.min(0),p.max(0))
