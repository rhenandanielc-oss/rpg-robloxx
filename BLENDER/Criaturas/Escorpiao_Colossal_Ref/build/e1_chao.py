"""Texturas do chao do escorpiao: areia rachando vista de cima (T_racha_areia) e marca do pe pontudo (T_pe). python build/e1_chao.py"""
import numpy as np, os
from PIL import Image, ImageFilter
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); S=B+"/export/tex"; rng=np.random.default_rng(11); su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1)); f=lambda c:np.array(c,'f')[None,None]
def ruido(n,oit,p=.55):
    o=np.zeros((n,n),'f'); a=1; tot=0
    for q_ in oit:
        g=np.pad(rng.random((q_,q_)).astype('f'),(0,1),mode="wrap"); xs=np.linspace(0,q_,n,endpoint=False); i=xs.astype(int); t=xs-i; t=t*t*(3-2*t)
        q=(g[i][:,i]*(1-t)[None,:]+g[i][:,i+1]*t[None,:])*(1-t)[:,None]+(g[i+1][:,i]*(1-t)[None,:]+g[i+1][:,i+1]*t[None,:])*t[:,None]; o+=a*q; tot+=a; a*=p
    return o/tot
def salva(rgb,al,nome): Image.fromarray((np.dstack([np.clip(rgb,0,1),np.clip(al,0,1)])*255).astype('u1')).save(S+"/"+nome,optimize=True)
bl=lambda a,r:np.asarray(Image.fromarray((np.clip(a,0,1)*255).astype('u1')).filter(ImageFilter.GaussianBlur(r)),'f')/255
N=1024; P=[]
for r0,q in ((.10,5),(.25,8),(.42,10),(.62,13),(.84,15),(1.06,17)):
    g=rng.uniform(0,1)
    for i in range(q): t=(i+g+rng.uniform(-.38,.38))/q*2*np.pi; r_=r0*rng.uniform(.82,1.18); P.append((np.cos(t)*r_,np.sin(t)*r_))
P=np.array(P,'f'); Y,X=(np.mgrid[0:N,0:N]/N-.5)*2; w1,w2=ruido(N,(6,12,24,48,96),.6)-.5,ruido(N,(6,12,24,48,96),.6)-.5; X2,Y2=(X+w1*.16).astype('f'),(Y+w2*.16).astype('f')
d1=np.full((N,N),9.,'f'); d2=d1.copy(); i1=np.zeros((N,N),int); i2=i1.copy()
for i,(px,py) in enumerate(P):
    d_=np.hypot(X2-px,Y2-py); a_=d_<d1; b_=(~a_)&(d_<d2); d2=np.where(a_,d1,np.where(b_,d_,d2)); i2=np.where(a_,i1,np.where(b_,i,i2)); d1=np.where(a_,d_,d1); i1=np.where(a_,i,i1)
sep=np.hypot(P[i1,0]-P[i2,0],P[i1,1]-P[i2,1])+1e-3; e=(d2**2-d1**2)/(2*sep); dist=np.hypot(X,Y); h=rng.random((len(P),len(P))); h=(h+h.T)/2; forca=h[i1,i2]
larg=(.021*np.clip(1-dist,0,1)**.8+.0035)*(.5+1.0*forca); larg=np.where(forca<(.12+.50*np.clip(dist-.30,0,1)),0,larg)
m=bl(np.clip((larg-e)/.006+.5,0,1)*(larg>0),1.0); r=ruido(N,(8,16,32,64,128)); fino=rng.random((N,N)).astype('f'); fim=su((1.0-dist+(r-.5)*.3)/.22)
# relevo: placas levantadas na beira da fenda, cova no meio; luz de cima a esquerda
alt=su(e/.05)*.0+bl(m,7)*(1-m)*1.6-m*1.1-su((.34-dist+(r-.5)*.25)/.3)*.55+(r-.5)*.35; alt=bl(alt*.25+.5,1.2); gy,gx=np.gradient(alt); luz=np.clip((gx+gy)*-34,-1,1)
beira=np.clip(bl(m,9)*2.4,0,1)*(1-m); cova=su((.36-dist+(r-.5)*.25)/.28); po=su((.92-dist+(r-.5)*.55)/.5)
grao=(fino>.985)*su((1.02-dist+(r-.5)*.4)/.3); grao=np.clip(bl(grao,.7)*3,0,1)*(1-m)
al=np.clip(m*.96+beira*.80*(.55+.8*r)+cova*.55+po*.34*(.4+1.1*r)+grao*.6,0,1)*fim
base=f((.70,.52,.31))*(.80+.40*r[...,None])*(1+.42*luz[...,None])*(.92+.16*fino[...,None]); base=base*(1-.38*cova[...,None]); rgb=base*(1-m[...,None])+f((.20,.115,.05))*(.7+.6*r[...,None])*m[...,None]
rgb=rgb*(1-grao[...,None]*.5)+f((.93,.78,.54))*grao[...,None]*.5; salva(rgb,al,"T_racha_areia.png")
# marca do pe: furo em gota (ponta para cima = frente), beira de areia empurrada para tras e risquinho do arrasto
n=256; Y,X=np.mgrid[0:n,0:n]/n-.5; r=ruido(n,(6,12,24,48)); fino=rng.random((n,n)).astype('f'); t=np.clip((Y+.26)/.42,0,1); q=.018+.082*np.sin(np.pi*np.clip(t,0,1)**.8/1.55); dy=np.where(Y<-.26,(-.26-Y)/.05,np.where(Y>.16,(Y-.16)/.075,0)); d=np.hypot(X/np.maximum(q,.018),dy)+(r-.5)*.35
de=su((1.08-d)/.45); d3=np.hypot(X/(q+.075),np.maximum(0,np.abs(Y+.02)-.20)/.09)+(r-.5)*.5; bo=su((1.25-d3)/.6)*(1-de); ar=su((.028-np.abs(X+.01*np.sin(Y*22)))/.022)*su((Y-.16)/.06)*su((.44-Y)/.16)*.5*(1-de)
luz=np.clip(-X*5-Y*2,-1,1); rgb=(f((.24,.145,.07))*de[...,None]+f((.84,.66,.42))*bo[...,None]*(1+.32*luz[...,None])+f((.45,.30,.17))*ar[...,None])/np.maximum(de+bo+ar,.02)[...,None]*(.8+.4*r[...,None])*(.93+.14*fino[...,None]); salva(rgb,np.clip(de*.88+bo*.62+ar,0,1),"T_pe.png")
o=Image.new("RGB",(1110,560),(205,168,118)); i=Image.open(S+"/T_racha_areia.png").resize((540,540),Image.LANCZOS); o.paste(i,(10,10),i); i=Image.open(S+"/T_pe.png"); o.paste(i.resize((300,300)),(560,20),i.resize((300,300))); i=i.resize((90,90)); [o.paste(i,(880+40*(k%2),20+k*70),i) for k in range(6)]; o.save(B+"/review/chao.jpg",quality=88)
