"""Texturas do chao (27/12): racha radial do Pisoteio (terra aberta), a mesma so com o ouro que corre dentro (lendaria), casco e sulco da carga. python build/j4_chao.py"""
import numpy as np, os
from PIL import Image, ImageFilter
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); S=B+"/export/tex"; rng=np.random.default_rng(5)
su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1))
def ruido(n,oit,p=.55):
    o=np.zeros((n,n),'f'); a=1; tot=0
    for f in oit:
        g=np.pad(rng.random((f,f)).astype('f'),(0,1),mode="wrap"); xs=np.linspace(0,f,n,endpoint=False); i=xs.astype(int); t=xs-i; t=t*t*(3-2*t)
        q=(g[i][:,i]*(1-t)[None,:]+g[i][:,i+1]*t[None,:])*(1-t)[:,None]+(g[i+1][:,i]*(1-t)[None,:]+g[i+1][:,i+1]*t[None,:])*t[:,None]; o+=a*q; tot+=a; a*=p
    return o/tot
def salva(rgb,al,nome): Image.fromarray((np.dstack([np.clip(rgb,0,1),np.clip(al,0,1)])*255).astype('u1')).save(S+"/"+nome,optimize=True)
# ---------------- racha: ramos que saem do meio, engrossam perto dele e se dividem; aneis quebrados ligam os ramos
N=1024
# fratura de impacto: celulas de Voronoi com pontos em aneis (menores no meio, maiores na beira); a borda entre as celulas e a fenda
P=[]
for r0,q in ((.05,5),(.15,8),(.28,11),(.43,13),(.60,15),(.80,17),(1.02,19)):
    g=rng.uniform(0,1)
    for i in range(q): t=(i+g+rng.uniform(-.34,.34))/q*2*np.pi; r_=r0*rng.uniform(.84,1.16); P.append((np.cos(t)*r_,np.sin(t)*r_))
P=np.array(P,'f'); Y,X=(np.mgrid[0:N,0:N]/N-.5)*2; w1,w2=ruido(N,(10,20,40,80,160),.62)-.5,ruido(N,(10,20,40,80,160),.62)-.5; X2,Y2=(X+w1*.10).astype('f'),(Y+w2*.10).astype('f')
d1=np.full((N,N),9.,'f'); d2=d1.copy(); i1=np.zeros((N,N),int); i2=i1.copy()
for i,(px,py) in enumerate(P):
    d_=np.hypot(X2-px,Y2-py); a_=d_<d1; b_=(~a_)&(d_<d2); d2=np.where(a_,d1,np.where(b_,d_,d2)); i2=np.where(a_,i1,np.where(b_,i,i2)); d1=np.where(a_,d_,d1); i1=np.where(a_,i,i1)
sep=np.hypot(P[i1,0]-P[i2,0],P[i1,1]-P[i2,1])+1e-3; e=(d2**2-d1**2)/(2*sep); dist=np.hypot(X,Y)
h=rng.random((len(P),len(P))); h=(h+h.T)/2; forca=h[i1,i2]; rad=np.abs((P[i1,0]-P[i2,0])*X+(P[i1,1]-P[i2,1])*Y)/(sep*np.maximum(dist,.03)); radial=1-np.clip(rad,0,1)      # 1 = fenda que aponta para o meio
larg=(.021*np.clip(1-dist,0,1)**.9*(.55+.9*radial)+.0022)*(.5+1.0*forca); larg=np.where((forca+radial*.35)<(.16+.52*np.clip(dist-.25,0,1)),0,larg)
def fio(k): return np.clip((larg*k-e)/.0042+.5,0,1)*(larg>0)
im=Image.fromarray((fio(1.0)*255).astype('u1')); fin=Image.fromarray((fio(.5)*255).astype('u1'))
m=np.asarray(im.filter(ImageFilter.GaussianBlur(.8)),'f')/255
hal=np.asarray(im.filter(ImageFilter.GaussianBlur(8)),'f')/255; r=ruido(N,(8,16,32,64,128)); Y,X=np.mgrid[0:N,0:N]/N-.5; d=np.hypot(X,Y)*2; fim=su((1.0-d+(r-.5)*.25)/.22)
borda=np.clip(hal*2.3,0,1)*(1-m); poeira=su((.86-d+(r-.5)*.5)/.5)*(.30+.5*(r-.35))
al=np.clip(m*.97+borda*.62*(.5+r)+poeira*.42,0,1)*fim; f=lambda c:np.array(c,'f')[None,None]
rgb=(f((.045,.034,.024))*m[...,None]+f((.36,.27,.175))*(borda*.9)[...,None]*(.7+.6*r[...,None])+f((.30,.225,.15))*(poeira*.42)[...,None]*(.7+.6*r[...,None]))/np.maximum(m+borda*.9+poeira*.42,.02)[...,None]
salva(rgb,al,"T_racha.png")
nuc=np.asarray(fin.filter(ImageFilter.GaussianBlur(1.6)),'f')/255; g=np.clip(nuc*1.25+hal*.55,0,1)*fim
cor=f((1.0,.50,.10))*(1-nuc[...,None])+f((1.0,.86,.46))*nuc[...,None]; salva(cor,g,"T_racha_ouro.png")
# ---------------- casco (duas unhas), frente para cima
n=256; Y,X=np.mgrid[0:n,0:n]/n-.5; r=ruido(n,(6,12,24,48)); d=np.full((n,n),9.,'f')
for s in (-1,1):
    x=(X-s*.105)*1.0; q=.10*(1-.55*np.clip((-Y-.02)/.3,0,1)); d=np.minimum(d,np.sqrt((x/np.maximum(q,.02))**2*(1)+(Y/.29)**4)); 
    d=np.minimum(d,np.sqrt(((X-s*.12)/.045)**2+((Y-.36)/.035)**2))
d+=(r-.5)*.4; de=su((1.1-d)/.3); bo=su((1.7-d)/.45)*(1-de); al=np.clip(de*.85+bo*.42,0,1); rgb=(f((.10,.075,.05))*de[...,None]+f((.31,.24,.155))*bo[...,None])/np.maximum(de+bo,.01)[...,None]*(.8+.5*r[...,None]); salva(rgb,al,"T_casco.png")
# ---------------- sulco da carga (repete na vertical)
r=ruido(n,(4,8,16,32)); xw=np.abs(X+.04*np.sin((Y+.5)*2*np.pi)); de=su((.15-xw+(r-.5)*.17)/.12); bo=su((.34-xw+(r-.5)*.24)/.18)*(1-de); al=de*.78+bo*.5; rgb=(f((.12,.088,.058))*de[...,None]+f((.35,.265,.17))*bo[...,None])/np.maximum(de+bo,.01)[...,None]*(.8+.5*r[...,None]); salva(rgb,al,"T_sulco.png")
o=Image.new("RGB",(1400,500),(118,128,78)); 
for i,k in enumerate(("racha","racha_ouro")): q=Image.open(S+"/T_%s.png"%k).resize((490,490),Image.LANCZOS); o.paste(q,(5+i*495,5),q)
for i,k in enumerate(("casco","sulco")): q=Image.open(S+"/T_%s.png"%k); o.paste(q.resize((230,230)),(1010,5+i*245),q.resize((230,230)))
o.save(B+"/review/jogo/chao.jpg",quality=88)
