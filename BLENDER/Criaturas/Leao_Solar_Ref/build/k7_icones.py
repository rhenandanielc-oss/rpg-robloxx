"""Icones dos poderes (512, 2x2: mordida, salto / rugido, garra) montados com as fotos do proprio leao + luz por script. python build/k7_icones.py -> export/tex/T_leao_poderes.png"""
import numpy as np, os
from PIL import Image, ImageFilter, ImageEnhance
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); rng=np.random.default_rng(8); N=768; FU=np.array([15,8,5],'f')/255
Y,X=(np.mgrid[0:N,0:N]+.5)/N; su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1))
bl=lambda a,s:np.asarray(Image.fromarray((np.clip(a,0,1)*255).astype('u1')).filter(ImageFilter.GaussianBlur(s)),'f')/255
def fogo(q):
    p=[0,.25,.5,.75,1]; c=np.array([(70,14,2),(206,74,8),(255,150,30),(255,212,100),(255,248,216)],'f')/255; return np.stack([np.interp(q,p,c[:,i]) for i in range(3)],-1)
def leao(k,mascara):
    im=Image.open(B+'/export/clipes/ico_%s.png'%k); al=np.asarray(im.split()[3],'f')/255; rgb=im.convert('RGB').filter(ImageFilter.MedianFilter(3)).filter(ImageFilter.UnsharpMask(2.2,130,2)); rgb=ImageEnhance.Color(ImageEnhance.Contrast(rgb).enhance(1.15)).enhance(.88); a=np.asarray(rgb,'f')/255; a=np.clip(a*1.22,0,1)**1.12; al=al*mascara; return a,al
def soma(c,g):                                                                 # luz por cima, sem estourar
    q=np.clip(g,0,1.4); return 1-(1-c)*(1-fogo(np.clip(q,0,1))*np.clip(q*1.5,0,1)[...,None])
def brilho(g): return np.clip(g+.55*bl(g,10)+.40*bl(g,30),0,1.4)
def arco(cx,cy,r,l,a0,a1,p=1.0):
    d=np.hypot(X-cx,Y-cy); a=np.degrees(np.arctan2(Y-cy,X-cx)); a=(a-a0)%360; k=np.clip(a/(a1-a0),0,1.2); lw=l*np.clip(np.sin(np.pi*np.clip(k,0,1)),0,1)**.7+1e-4; return np.exp(-np.abs((d-r)/lw)**1.8)*(k<1)*np.clip(np.sin(np.pi*np.clip(k,0,1)),0,1)**.4*p
def faiscas(n,fx,fy,vx=0,vy=-1,tam=(1.2,3.2),comp=(1,3)):
    o=np.zeros((N,N),'f')
    for _ in range(n):
        px,py=fx()*N,fy()*N; s=rng.uniform(*tam); L=rng.uniform(*comp); x0,x1,y0,y1=int(px-24),int(px+25),int(py-24),int(py+25)
        if x0<0 or y0<0 or x1>N or y1>N: continue
        yy,xx=np.mgrid[y0:y1,x0:x1]; xx=xx-px; yy=yy-py; u=xx*vx+yy*vy; v=xx*-vy+yy*vx; o[y0:y1,x0:x1]=np.maximum(o[y0:y1,x0:x1],np.exp(-(u/(s*L))**2-(v/s)**2)*rng.uniform(.5,1))
    return o
def efeito(nome,cx,cy,tam,gira=0,ach=1.0):
    """poe uma textura de poder (meia-lua, clarao) no quadro"""
    im=Image.open(B+'/export/tex/T_%s.png'%nome).convert('RGBA'); w=int(tam*N); im=im.resize((w,int(w*ach)),Image.LANCZOS).rotate(gira,expand=True,resample=Image.BICUBIC); t=Image.new('RGBA',(N,N)); t.paste(im,(int(cx*N-im.size[0]/2),int(cy*N-im.size[1]/2))); a=np.asarray(t,'f')/255; return (a[...,:3]*a[...,3:]).max(-1)
def monta(k,mascara,atras,frente,luzes=()):
    c=np.zeros((N,N,3),'f')+FU; c=soma(c,brilho(atras)); a,al=leao(k,mascara)
    for cx,cy,r,f in luzes: a=a*(1+f*np.exp(-(((X-cx)**2+(Y-cy)**2)/r**2))[...,None]*np.array([1.0,.62,.25]))                                      # a luz do poder bate no pelo
    c=c*(1-al[...,None])+np.clip(a,0,1)*al[...,None]; c=soma(c,brilho(frente)); bd=np.minimum.reduce([X,1-X,Y,1-Y]); v=su(bd/.085)[...,None]; return c*v+FU*(1-v)
U=rng.uniform; Q={}
# mordida: cabeca de perfil, dois riscos de luz fecham na boca
m=su((X-.03)/.16)*su((.97-Y)/.20)
Q['mordida']=monta('mordida',m,np.zeros((N,N)),arco(.62,.52,.235,.017,-78,38)+arco(.66,.50,.285,.010,-60,30,.8)+arco(.60,.60,.20,.013,8,96,.9)+faiscas(26,lambda:U(.74,.95),lambda:U(.30,.80),.5,.6),[(.80,.55,.16,1.1)])
# salto: leao no ar, clarao no chao
raio=efeito('raios',.72,.86,.86,0,.30)
Q['salto']=monta('salto',np.ones((N,N)),raio*.95+arco(.62,1.12,.62,.010,196,262,.7)+arco(.60,1.16,.72,.006,200,256,.5),efeito('raios',.72,.875,.62,20,.22)*.55+faiscas(46,lambda:U(.40,.98),lambda:U(.55,.88),.35,-.9),[(.72,.82,.24,1.2)])
# rugido: ondas de som douradas saem da boca
m=su((.99-Y)/.24)*su((X-.01)/.10)*su((.99-X)/.10)
on=sum(arco(.60,.50,r,l,-58,62,p) for r,l,p in((.23,.013,1),(.30,.010,.8),(.365,.007,.55)))+sum(arco(.56,.50,r,l,118,238,p) for r,l,p in((.33,.008,.6),(.40,.006,.4)))
Q['rugido']=monta('rugido',m,on*.9,faiscas(34,lambda:U(.55,.96),lambda:U(.25,.85),.9,-.2),[(.60,.52,.12,.9),(.86,.45,.22,.6)])
# garra: a pata rasga e a meia-lua sai na frente
m=su((.96-Y)/.22)
lua=efeito('meialua',.46,.60,1.02,118)
Q['garra']=monta('garra',m,lua*.25,lua*.95+faiscas(30,lambda:U(.08,.60),lambda:U(.45,.92),-.6,.8),[(.38,.55,.24,1.3)])
o=Image.new('RGB',(1024,1024)); 
for i,k in enumerate(('mordida','salto','rugido','garra')): o.paste(Image.fromarray((np.clip(Q[k],0,1)*255+.5).astype('u1')).resize((512,512),Image.LANCZOS),((i%2)*512,(i//2)*512))
o.save(B+'/review/jogo/icones_grande.png'); f=o.resize((512,512),Image.LANCZOS).filter(ImageFilter.UnsharpMask(.8,60,1)); f.save(B+'/export/tex/T_leao_poderes.png',optimize=True); print('T_leao_poderes',os.path.getsize(B+'/export/tex/T_leao_poderes.png')//1024,'KB')
