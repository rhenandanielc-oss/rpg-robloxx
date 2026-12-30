"""Texturas dos poderes do Leao: T_meialua (onda da garra, frente para cima), T_raios (clarao do pouso visto de cima), T_pata (pegada, frente para cima). python build/k4_efeitos.py"""
import numpy as np, os
from PIL import Image, ImageFilter
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); S=B+"/export/tex"; rng=np.random.default_rng(11)
su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1)); f=lambda c:np.array(c,'f')[None,None]
def ruido(nx,ny,oit,p=.55):
    """ruido liso que repete em x; oit = (celulas em x, celulas em y)"""
    o=np.zeros((ny,nx),'f'); a=1; tot=0
    for fx,fy in oit:
        g=np.pad(rng.random((fy+1,fx)).astype('f'),((0,1),(0,1)),mode="wrap"); xs=np.linspace(0,fx,nx,endpoint=False); ys=np.linspace(0,fy,ny,endpoint=False); i,j=xs.astype(int),ys.astype(int); t,u=xs-i,ys-j; t=t*t*(3-2*t); u=(u*u*(3-2*u))[:,None]
        o+=a*((g[j][:,i]*(1-t)+g[j][:,i+1]*t)*(1-u)+(g[j+1][:,i]*(1-t)+g[j+1][:,i+1]*t)*u); tot+=a; a*=p
    return o/tot
def pega(T,u,v):
    """le a imagem T em (u,v) de 0 a 1, com meio-termo entre pontos; u repete"""
    h,w=T.shape; x=(u%1)*w; y=np.clip(v,0,.9999)*(h-1); i,j=np.floor(x).astype(int),np.floor(y).astype(int); a,b=x-i,y-j; i2=(i+1)%w; i%=w; j2=np.minimum(j+1,h-1); return (T[j,i]*(1-a)+T[j,i2]*a)*(1-b)+(T[j2,i]*(1-a)+T[j2,i2]*a)*b
bl=lambda a,s:np.asarray(Image.fromarray((np.clip(a,0,1)*255).astype('u1')).filter(ImageFilter.GaussianBlur(s)),'f')/255
def salva(rgb,al,nome,lado=None):
    im=Image.fromarray((np.dstack([np.clip(rgb,0,1),np.clip(al,0,1)])*255+.5).astype('u1')); im=im.resize((lado,lado),Image.LANCZOS) if lado else im; im.save(S+"/"+nome,optimize=True); print(nome,im.size,os.path.getsize(S+"/"+nome)//1024,"KB")
def fogo(q):
    """0..1 -> vermelho escuro, laranja, ouro, quase branco"""
    p=[0,.25,.5,.75,1]; c=np.array([(150,32,4),(232,86,10),(255,158,34),(255,216,104),(255,248,214)],'f')/255; return np.stack([np.interp(q,p,c[:,i]) for i in range(3)],-1)
# ------------------------------------------------------------------ meia-lua: a borda da frente e fina e quase branca; atras saem quatro rasgos de garra que se desfazem em fogo
N=1024; Y,X=(np.mgrid[0:N,0:N]+.5)/N*2-1; CY,RF=.56,1.10; cx,cy=0,CY; dx,dy=X-cx,Y-cy; r=np.hypot(dx,dy); a=np.arctan2(dx,-dy)            # a=0 em cima
AM=1.04; s=np.clip(np.abs(a)/AM,0,1); u=a/(2*np.pi)+.5
w1=ruido(1024,512,((10,2),(22,4),(46,8),(90,16))); w2=ruido(1024,1024,((8,14),(18,34),(30,80),(50,170)),.72)                    # w2: riscos que correm ao longo da curva
R0=RF*(1-.05*s**2); larg=.56*np.clip(1-s**1.6,0,1)**.9+.0015; d=R0-r; d2=d+.030*(pega(w1,u*2,np.clip(d/.7,0,1))-.5)*np.clip(d*7,0,1); t=np.clip(d2/larg,-1,3); tp=np.clip(t,0,1)
risco=pega(w2,u*2.0+tp*.05,np.clip(tp*.92+.03*np.sin(a*4),0,1)); fio=su((risco-.40)/.24); rasga=pega(w1,u*5+.3,tp*.8)                                # fundo se desfaz
dentro=su((d2+.004)/.010)*su((1.0-t+(rasga-.5)*.55)/.42)*(np.abs(a)<AM)*(t<1.3)
frente=np.exp(-(np.clip(d2,0,9)/(.013+.026*(1-s)))**1.25)*su((d2+.004)/.008)*su((1-s)/.10)
rasgo=np.zeros_like(t)
for k,(q0,wd) in enumerate(((.20,.040),(.37,.034),(.54,.028),(.70,.022))):                                                       # quatro garras
    qq=q0+.022*np.sin(a*3.1+k*1.3)+.03*(pega(w1,u*3+k*.21,np.full_like(u,.3+k*.1))-.5); comp=.86-.13*k; rasgo=np.maximum(rasgo,np.exp(-(np.abs(t-qq)/(wd*np.clip(1-(s/comp)**2,.05,1)))**1.5)*su((comp-s)/.30)*(1-.13*k))
chama=(1-tp)**1.15; en=np.clip(frente*1.25+dentro*(chama*(.26+.62*fio)+rasgo*.80),0,1.3)
al=np.clip(frente*1.25+dentro*((1-tp)**.8*(.12+.62*fio)+rasgo*.86),0,1)*su((1-s)/.06)
# faiscas soltas atras
fa=np.zeros((N,N),'f')
for _ in range(150):
    aa=rng.normal(0,.40); rr=RF-rng.uniform(.26,.80); px,py=(cx+np.sin(aa)*rr+1)/2*N,(cy-np.cos(aa)*rr+1)/2*N; sz=rng.uniform(1.2,3.6); L=rng.uniform(1.5,4.5); x0,x1,y0,y1=int(px-26),int(px+27),int(py-26),int(py+27)
    if x0<0 or y0<0 or x1>N or y1>N: continue
    yy,xx=np.mgrid[y0:y1,x0:x1]; xx=xx-px; yy=yy-py; uu=xx*np.sin(aa)-yy*np.cos(aa); vv=xx*np.cos(aa)+yy*np.sin(aa); fa[y0:y1,x0:x1]=np.maximum(fa[y0:y1,x0:x1],np.exp(-(uu/(sz*L))**2-(vv/sz)**2)*rng.uniform(.45,1))
hal=bl(np.clip(frente*1.0+dentro*rasgo*.6,0,1),14)*.75; al=np.clip(np.maximum(al,fa*.9)+hal*.38*(1-al),0,1); q=np.clip(np.maximum(en,fa*.72),.14,1); bd=np.minimum.reduce([X+1,1-X,Y+1,1-Y]); al*=su(bd/.05); salva(fogo(q),al,"T_meialua.png")
# ------------------------------------------------------------------ clarao do pouso: miolo aceso, raios de comprimentos diferentes, dois aneis finos quebrados
r=np.hypot(X,Y); a=np.arctan2(Y,X); u=a/(2*np.pi)+.5; ra=np.zeros((N,N),'f')
for i in range(74):
    c=(i+rng.uniform(-.38,.38))/74*2*np.pi; gr=rng.random()**2.0; comp=.34+.62*gr+rng.uniform(-.04,.08); lg=(.010+.030*gr)*rng.uniform(.7,1.3); da=np.abs((a-c+np.pi)%(2*np.pi)-np.pi); k=np.clip(r/comp,0,1); lw=lg*(1-k)**.75*np.clip(r/.12,.35,1)+.0006; ra=np.maximum(ra,np.exp(-(da*np.maximum(r,.05)/lw)**2)*(1-k)**.55*(.45+.55*gr)*(r<comp))
w=ruido(2048,512,((24,3),(60,6),(130,12),(260,24)),.65); st=pega(w,u,np.clip(r,0,1)); miolo=np.exp(-(r/.20)**1.5); poe=np.exp(-(r/.46)**2.2)*(.25+.75*su((st-.35)/.35))*.62
anel=lambda R,l,q:np.exp(-((r-R-.016*(pega(w,u*1,np.full_like(u,q))-.5))/l)**2)*su((pega(w,u*.5,np.full_like(u,q+.2))-.36)/.22)
an=anel(.55,.010,.2)*.85+anel(.80,.007,.5)*.55; en=np.clip(miolo*1.15+ra*.86+poe*.40+an*.70,0,1.2); al=np.clip(miolo*1.1+ra*1.0+poe*.55+an*.8,0,1)*su((1-r)/.10); hal=bl(al,16); al=np.clip(al+hal*.30*(1-al),0,1)*su((1-r)/.12); salva(fogo(np.clip(en,.16,1)),al,"T_raios.png")
# ------------------------------------------------------------------ pegada: almofada de tres lobos e quatro dedos, sem unha
n=512; Y,X=(np.mgrid[0:n,0:n]+.5)/n*2-1; g=ruido(n,n,((6,6),(12,12),(26,26),(52,52),(110,110)))
def ov(cx,cy,rx,ry,gi=0,p=2.0): x,y=X-cx,Y-cy; c,s_=np.cos(gi),np.sin(gi); x,y=x*c+y*s_,-x*s_+y*c; return (np.abs(x/rx)**p+np.abs(y/ry)**p)**(1/p)-1
def une(L,k):
    o=L[0]
    for b in L[1:]: h=np.clip(.5+.5*(b-o)/k,0,1); o=b+(o-b)*h-k*h*(1-h)
    return o
alm=une([ov(0,.20,.34,.27),ov(-.27,.40,.20,.19,.35),ov(.27,.40,.20,.19,-.35),ov(0,.45,.20,.17)],.55); alm=np.maximum(alm,-(ov(0,-.20,.20,.115)))
ded=np.minimum.reduce([ov(-.56,-.05,.150,.215,-.42,2.2),ov(-.225,-.42,.155,.235,-.13,2.2),ov(.225,-.42,.155,.235,.13,2.2),ov(.56,-.05,.150,.215,.42,2.2)])
d=np.minimum(alm*.36,ded*.18)+(g-.5)*.045; fun=su((.006-d)/.045); bor=su((.105-d)/.075)*(1-fun); racho=su((g-.60)/.10)*fun*.35; al=np.clip(fun*(.86-racho*.4)+bor*.44*(.55+g),0,1); rgb=(f((.115,.078,.045))*fun[...,None]+f((.42,.31,.18))*bor[...,None])/np.maximum(fun+bor,.01)[...,None]*(.74+.55*g[...,None]); luz=np.clip((np.roll(fun,-5,0)-fun)*.35,0,.3); salva(rgb+luz[...,None]*f((.5,.4,.26)),al,"T_pata.png",256)
o=Image.new("RGB",(1500,1000),(168,146,88)); o.paste((26,22,18),(0,500,1500,1000))
for l in(0,1):
    for i,k in enumerate(("meialua","raios","pata")): q=Image.open(S+"/T_%s.png"%k).resize((490,490) if k!="pata" else (300,300),Image.LANCZOS); o.paste(q,(5+i*500+(0 if k!="pata" else 95),5+l*500+(0 if k!="pata" else 95)),q)
o.save(B+"/review/jogo/efeitos.jpg",quality=90)
