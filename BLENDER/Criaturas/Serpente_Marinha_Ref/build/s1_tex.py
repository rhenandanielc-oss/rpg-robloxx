"""textura da sela: a do Meshy + correias, corda azul e bronze pintados no avesso da manta (nao aparece). python build/s1_tex.py -> tex/sela_*.png (1024)"""
import numpy as np, sys; sys.path.insert(0,'build'); from util import *; from PIL import Image
r=lambda n:np.asarray(Image.open('sela/m/T_%s.png'%n).convert('RGB').resize((2048,2048)),'f4')/255
c,nm,ro,me=r('base_color'),r('normal'),r('roughness'),r('metallic'); rng=np.random.default_rng(4)
X0,Y0,W=236,1560,440                                                        # canto (px de 2048) e largura do trecho que repete
c=np.clip((c-.0)*1.08,0,1)
def poe(y,h,cor,alt,rug,met):
    c[y:y+h,X0-12:X0+W+12]=np.concatenate([cor[:,-12:],cor,cor[:,:12]],1); gx=(np.roll(alt,-1,1)-np.roll(alt,1,1))/2; gy=np.gradient(alt,axis=0); n=np.stack([-gx,gy,np.ones_like(gx)],-1); n/=np.linalg.norm(n,axis=-1,keepdims=True); n=n*.5+.5; nm[y:y+h,X0-12:X0+W+12]=np.concatenate([n[:,-12:],n,n[:,:12]],1); ro[y:y+h,X0-12:X0+W+12]=rug; me[y:y+h,X0-12:X0+W+12]=met
# couro com costura
h=110; s=c[1180:1180+h,820:820+W//2]; s=np.concatenate([s,s[:,::-1]],1); Y,X=np.mgrid[0:h,0:W]; e=np.minimum(Y,h-1-Y); bd=su(e/9.); alt=bd*4+borra(rng.normal(size=(h,W)),1.5)*1.2; cor=s*1.12*(.45+.55*bd)[...,None]
for yy in (17,h-18):
    fa=((X%22)/22); d=np.exp(-((Y-yy-(fa-.5)*4)/3.0)**2)*(su(fa/.16)*(1-su((fa-.70)/.16))); cor=cor*(1-d[...,None])+np.array([.62,.52,.36])*d[...,None]*(.8+.3*rng.random((h,W)))[...,None]; alt+=d*2.2; cor*=1-.45*(np.exp(-((Y-yy)/6.)**2)*(1-d))[...,None]*.6
poe(Y0,h,cor,alt,.66,0)
def corda(cor0,h,per):
    Y,X=np.mgrid[0:h,0:W]; ph=((X/per+Y/h*.75)%1); st=np.sin(np.pi*ph); fio=np.sin(2*np.pi*(X/per*6+Y/h*9)); t=.35+.65*st**.8; k=np.array(cor0)*(t*(1+.13*fio)*(1+.10*borra(rng.normal(size=(h,W)),1.2)*2))[...,None]; return np.clip(k,0,1),st*5+fio*.6
k,a=corda([.25,.38,.46],70,W/10); poe(Y0+122,70,k,a,.8,0); k,a=corda([.62,.53,.39],70,W/10); poe(Y0+204,70,k,a,.8,0)
b=np.array([.40,.30,.16])*(1+.25*borra(rng.normal(size=(60,W)),4)*3)[...,None]; poe(Y0+286,60,np.clip(b,0,1),borra(rng.normal(size=(60,W)),3)*4,.42,.85)
sv=lambda a,n:Image.fromarray((np.clip(a,0,1)*255+.5).astype('u1')).resize((1024,1024),Image.LANCZOS).save('tex/sela_%s.png'%n)
rg=np.stack([np.ones_like(ro[...,0]),np.clip(ro[...,0],.25,1),me[...,0]],-1); sv(c,'cor'); sv(nm,'normal'); sv(rg,'rug'); print('ok')
