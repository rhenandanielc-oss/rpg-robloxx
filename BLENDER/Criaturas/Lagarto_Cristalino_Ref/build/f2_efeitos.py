"""texturas de efeito: feixe do prisma, casca de cristal, marca do pe, folha de poderes. python build/f2_efeitos.py"""
import numpy as np, os; from PIL import Image
ss=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1)); C=lambda *v:np.array(v,float)/255
def sv(rgb,a,n): Image.fromarray((np.clip(np.dstack([rgb,a]),0,1)*255+.5).astype('u1'),'RGBA').save('tex/'+n,optimize=True); print(n,rgb.shape[:2],os.path.getsize('tex/'+n)//1024,'KB')
def onda(x,s,n=5,k0=1):
    rg=np.random.default_rng(s); return sum(np.sin(2*np.pi*(k0+k)*x+rg.uniform(0,6.28))*rg.uniform(.4,1)/(1+k*.6) for k in range(n))/n
TQ,OU,VI=C(70,214,226),C(255,214,130),C(158,112,250)
# feixe: comprido na horizontal, emenda nas pontas esquerda/direita; miolo branco e as cores do prisma abrindo para as bordas
W,H=1024,256; X=np.arange(W)/W; Y=(np.arange(H)+.5)/H*2-1; xx,yy=np.meshgrid(X,Y); cor=np.zeros((H,W,3)); al=np.zeros((H,W))
def raio(c0,larg,cor_,f,duro=2.0):
    global cor,al
    d=np.abs(yy-c0)/larg; a=np.exp(-d**duro*1.6)*f; cor=cor+cor_*a[...,None]; al=al+a
pul=.78+.22*onda(xx,3,4,2)
for k in range(9):
    t=k/8*2-1; cc=np.where(t<0,1,0); m=abs(t); base=(TQ*(1-ss(t,-1,-.15))+OU*(ss(t,-1,-.15)-ss(t,.15,1))+VI*ss(t,.15,1)); raio(t*.50+.035*onda(xx,20+k,4,1),.075+.03*(1-m),base,.62*(.65+.5*onda(xx,40+k,5,2)).clip(.15,1.2))
raio(.02*onda(xx,7,3),.10,C(255,255,255),1.25*pul,2.0); raio(0,.42,(TQ+OU+VI)/3,.34,2.0)
rg=np.random.default_rng(4)
for _ in range(34):                                                         # riscos finos de luz, inclinados como lascas
    x0,y0,L,h=rg.uniform(0,1),rg.normal(0,.26),rg.uniform(.05,.20),rg.uniform(.010,.026); dx=(xx-x0+.5)%1-.5; inc=rg.uniform(-.35,.35); a=np.exp(-((yy-y0-dx*inc)/h)**2)*(1-ss(np.abs(dx),L*.5,L)); k=[TQ,OU,VI,C(255,255,255)][rg.integers(4)]; cor+=(k*.5+.5)*a[...,None]*.9; al+=a*.9
borda=1-ss(np.abs(yy),.72,.98); a=np.clip(al,0,1)*borda; rgb=cor/np.maximum(al,1e-3)[...,None]; rgb=rgb+(1-rgb)*ss(al,.85,1.7)[...,None]*.9; sv(rgb,a,'T_feixe.png')
# casca: placas de cristal de 5-7 lados que emendam nos 4 lados
N=512; rg=np.random.default_rng(9); g=6; pt=np.array([((i+.5+rg.uniform(-.33,.33)+(j%2)*.5)/g%1,(j+.5+rg.uniform(-.30,.30))/g) for i in range(g) for j in range(g)]); yy,xx=(np.mgrid[0:N,0:N]+.5)/N; d=[]; dd=[]
for p in pt: ax=(xx-p[0]+.5)%1-.5; ay=(yy-p[1]+.5)%1-.5; d.append(np.hypot(ax,ay)); dd.append((ax,ay))
d=np.array(d); o=np.argsort(d,0)[:2]; d1=np.take_along_axis(d,o[:1],0)[0]; d2=np.take_along_axis(d,o[1:2],0)[0]; ida=o[0]; AX=np.take_along_axis(np.array([q[0] for q in dd]),o[:1],0)[0]; AY=np.take_along_axis(np.array([q[1] for q in dd]),o[:1],0)[0]
e=d2-d1; th=rg.uniform(0,6.28,len(pt))[ida]; inc=(AX*np.cos(th)+AY*np.sin(th))*g; br=rg.uniform(.25,.75,len(pt))[ida]; hue=(xx*0+rg.uniform(0,1,len(pt))[ida]); cb=np.where((hue<.4)[...,None],TQ,np.where((hue<.62)[...,None],OU,np.where((hue<.85)[...,None],VI,C(255,255,255))))
sec=np.floor((np.arctan2(AY,AX)+th)/(2*np.pi/6)); f2=np.modf(np.abs(np.sin(sec*12.9+ida*3.7))*43.7)[0]                                   # facetas dentro de cada placa
lum_=np.clip(br+.35*inc+.28*(f2-.5),0,1); lin=1-ss(e,.002,.010); hal=1-ss(e,.0,.075); lf=(1-ss(np.abs(((np.arctan2(AY,AX)+th)/(2*np.pi/6)+.5)%1-.5)*d1*6,.004,.012))*ss(d1,.0,.02)*(1-lin)
rgb=(cb*.35+.55)*(.55+.55*lum_)[...,None]; rgb=rgb+(1-rgb)*np.clip(lin+.35*lf+.25*hal,0,1)[...,None]; a=np.clip(.16+.30*lum_+.26*hal+.62*lin+.22*lf,0,.95); sv(rgb,a,'T_casca.png')
# marca do pe: a sola de verdade (mao E), dedos para cima
D=np.load('assado/corpo.npz'); CO,T=D['CO'],D['T']; m=(CO[T][:,:,2].min(1)<.55)&(CO[T][:,:,0].min(1)>1.3)&(CO[T][:,:,1].max(1)<-4.9); S=1024; Z=np.full((S,S),9.); cx,cy,E=2.72,-6.60,3.1
for t in CO[T[m]]:
    p=np.stack([(.5-(t[:,0]-cx)/E)*S,(.5+(t[:,1]-cy)/E)*S],1); x0,y0=np.floor(p.min(0)).astype(int).clip(0,S-1); x1,y1=np.ceil(p.max(0)).astype(int).clip(0,S-1); q=(p[1,0]-p[0,0])*(p[2,1]-p[0,1])-(p[2,0]-p[0,0])*(p[1,1]-p[0,1])
    if abs(q)<1e-9: continue
    X_,Y_=np.meshgrid(np.arange(x0,x1+1),np.arange(y0,y1+1)); u=((X_-p[0,0])*(p[2,1]-p[0,1])-(p[2,0]-p[0,0])*(Y_-p[0,1]))/q; v=((p[1,0]-p[0,0])*(Y_-p[0,1])-(X_-p[0,0])*(p[1,1]-p[0,1]))/q; k=(u>=-1e-6)&(v>=-1e-6)&(u+v<=1+1e-6); z=t[0,2]*(1-u-v)+t[1,2]*u+t[2,2]*v; w=Z[y0:y1+1,x0:x1+1]; w[k]=np.minimum(w[k],z[k])
def bl(a,r):
    for ax in(0,1): p=np.pad(a,[(r+1,r) if k==ax else (0,0) for k in(0,1)],mode='edge'); s=np.cumsum(p,ax); n=a.shape[ax]; a=(np.take(s,np.arange(2*r+1,2*r+1+n),ax)-np.take(s,np.arange(n),ax))/(2*r+1)
    return a
fu=1-ss(Z,.06,.42); fu=bl(bl(fu,9),9); rb=bl(bl(ss(fu,.05,.5),16),12)*(1-ss(fu,.15,.6)); rg=np.random.default_rng(2); nz=bl(bl(np.asarray(Image.fromarray(rg.random((20,20)).astype('f4')).resize((S,S),Image.BICUBIC)).astype(float),16),16); a=np.clip(fu*(.80+.25*nz)*.86+rb*.42,0,1); rgb=np.ones((S,S,3))*C(48,32,20)+(C(196,158,112)-C(48,32,20))*(rb*(1-fu)*1.6).clip(0,1)[...,None]
im=Image.fromarray((np.clip(np.dstack([rgb,a]),0,1)*255).astype('u1'),'RGBA').resize((256,256),Image.LANCZOS); im.save('tex/T_pe.png',optimize=True); print('T_pe.png')
Image.open('ref/icones_a.png').convert('RGB').resize((512,512),Image.LANCZOS).save('tex/T_lagarto_poderes.png',optimize=True)
# folha para olhar
O=Image.new('RGB',(1560,1080),(70,74,84)); y=10
def cola(n,xy,t): i=Image.open('tex/'+n).convert('RGBA').resize(t,Image.LANCZOS); O.paste(i,xy,i)
cola('T_feixe.png',(10,10),(1024,256)); cola('T_casca.png',(10,280),(380,380)); cola('T_casca.png',(390,280),(380,380)); cola('T_estilhaco.png',(790,280),(380,380)); cola('T_lagarto_poderes.png',(1050,10),(500,260+0) if 0 else (260,260)); cola('T_lagarto_poderes.png',(10,680),(390,390)); O.paste(Image.new('RGB',(380,380),(214,178,128)),(420,680)); cola('T_pe.png',(420,680),(380,380)); O.save('review/q/ef.jpg',quality=92)
