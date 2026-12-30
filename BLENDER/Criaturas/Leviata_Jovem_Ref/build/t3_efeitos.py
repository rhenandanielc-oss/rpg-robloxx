"""efeitos com fundo transparente e folha dos poderes. python build/t3_efeitos.py"""
import numpy as np, os, sys
from PIL import Image
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); S=lambda t,a,b:(lambda u:u*u*(3-2*u))(np.clip((t-a)/(b-a),0,1))
def alfa(p,ga=1.,piso=.035,cheio=.55,cru=False):
    """fundo preto -> transparente, cor sem borda preta"""
    a=np.asarray(Image.open(p).convert('RGB'),'f4')/255; m=a.max(2); al=np.clip((m-piso)/(cheio-piso),0,1)**ga; c=np.where(al[...,None]>.015,np.clip(a/np.maximum(al,.05)[...,None],0,1),.75); return np.dstack([c,al]) if not cru else (np.dstack([c,al]),a)
def png(q,arq,lado): im=Image.fromarray((np.clip(q,0,1)*255+.5).astype('u1'),'RGBA'); im=im.resize(lado,Image.LANCZOS); im.save(arq,optimize=True); print(arq,im.size,os.path.getsize(arq)//1024,'KB')
def corta(q,folga=.02):
    a=q[...,3]>.05; ys=np.where(a.any(1))[0]; xs=np.where(a.any(0))[0]; f=int(folga*q.shape[1]); return q[max(0,ys[0]-f):ys[-1]+f,max(0,xs[0]-f):xs[-1]+f]
def quadro(q,extra=1.02):
    h,w=q.shape[:2]; n=int(max(h,w)*extra); r=np.zeros((n,n,4),'f4'); y,x=(n-h)//2,(n-w)//2; r[y:y+h,x:x+w]=q; return r
o=corta(alfa('ref/onda_a.png',cheio=.40)); h,w=o.shape[:2]; X=np.linspace(-1,1,w); Y=np.linspace(0,1,h); o[...,3]*=S(1-np.abs(X),0,.05)[None]*S(1-Y,0,.03)[:,None]; png(o,'tex/T_onda.png',(1024,512))
r,a0=alfa('ref/redemoinho_a.png',cheio=.30,cru=True); r=np.dstack([r,a0]); q=r[...,3]>.05; ys=np.where(q.any(1))[0]; xs=np.where(q.any(0))[0]; r=r[ys[0]:ys[-1]+1,xs[0]:xs[-1]+1]; h,w=r.shape[:2]; n=int(max(h,w)*1.02); Q=np.zeros((n,n,7),'f4'); y,x=(n-h)//2,(n-w)//2; Q[y:y+h,x:x+w]=r; yy,xx=np.mgrid[0:n,0:n]; d=np.hypot(xx-n/2,yy-n/2)/(n/2); k=S(d,.68,.84)[...,None]; r=np.dstack([Q[...,4:7]*(1-k)+Q[...,:3]*k,Q[...,3]]); r[...,3]=np.maximum(r[...,3],S(.80-d,0,.35)*.92)*S(1.0-d,0,.06); png(r,'tex/T_redemoinho.png',(1024,1024))
e=quadro(corta(alfa('ref/espuma_a.png',cheio=.62))); n=e.shape[0]; yy,xx=np.mgrid[0:n,0:n]; d=np.hypot(xx-n/2,yy-n/2)/(n/2); e[...,3]*=S(1-d,0,.04); e[...,:3]=1-(1-e[...,:3])*.45; png(e,'tex/T_espuma.png',(1024,1024))
i=Image.open('ref/icones_a.png').convert('RGB'); print('icones',i.size); q=alfa('ref/icones_a.png',piso=.02,cheio=.16); n=q.shape[0]; png(q,'tex/T_leviata_poderes.png',(512,512))
