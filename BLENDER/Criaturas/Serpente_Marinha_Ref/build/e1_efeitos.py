"""texturas de efeito e folha de poderes. python build/e1_efeitos.py -> tex/T_raio, T_espuma, T_corrente, T_rastro, T_serpente_poderes"""
import numpy as np, sys; sys.path.insert(0,'build'); from util import *; from PIL import Image, ImageDraw
rng=np.random.default_rng(21); sv=lambda c,a,n:Image.fromarray((np.clip(np.concatenate([c,a[...,None]],-1),0,1)*255+.5).astype('u1'),'RGBA').save('tex/%s.png'%n)
def ruidoT(h,w,sy,sx,voltaY=False,oit=4):
    """ruido em oitavas que repete na horizontal (e na vertical se voltaY)"""
    r=np.zeros((h,w),'f4'); amp=1.
    for o in range(oit):
        f=np.fft.rfft2(rng.normal(size=(h,w))); ky=np.fft.fftfreq(h)[:,None]*sy/2**o; kx=np.fft.rfftfreq(w)[None]*sx/2**o; g=np.fft.irfft2(f*np.exp(-(ky**2+kx**2)*18),(h,w)); r+=amp*(g/g.std()).astype('f4'); amp*=.55
    return r/r.std()
# ---- raios curtos 2x2 (cada um inteiro dentro do seu quadro)
S=1024; q=S//2
def linha(d,p0,p1,rug,larg,prof,cx,R):
    pts=[np.array(p0,float),np.array(p1,float)]
    while np.linalg.norm(pts[1]-pts[0])>16:
        n=[pts[0]]
        for a,b in zip(pts[:-1],pts[1:]): v=b-a; n+=[(a+b)/2+np.array([-v[1],v[0]])*R.normal(0,rug),b]
        pts=n
    fora=[i for i,p in enumerate(pts) if not(cx[0]+75<p[0]<cx[0]+S-75 and cx[1]+75<p[1]<cx[1]+S-75)]
    if fora:
        if prof==0: return False
        pts=pts[:fora[0]]
    N_=len(pts)-1
    for i in range(N_): w=larg*(1-.75*i/N_) if prof else larg*(.35+.65*np.sin(np.pi*(i+.5)/N_)**.5); d.line([tuple(pts[i]),tuple(pts[i+1])],fill=255,width=max(1,int(round(w))))
    if prof<3:
        for i in range(4,N_-3):
            if R.random()<(.15 if prof==0 else .09): v=pts[min(i+3,N_)]-pts[i]; a=R.choice([-1,1])*R.uniform(.4,.95); v=np.array([v[0]*np.cos(a)-v[1]*np.sin(a),v[0]*np.sin(a)+v[1]*np.cos(a)]); v/=np.linalg.norm(v)+1e-6; linha(d,pts[i],pts[i]+v*R.uniform(90,240)/(1+prof*.7),.20,larg*.50,prof+1,cx,R)
    return True
I=Image.new('L',(S*2,S*2),0); d=ImageDraw.Draw(I)
for k,((x,y),(a,b)) in enumerate(zip(((0,0),(S,0),(0,S),(S,S)),(((.50,.09),(.46,.90)),((.10,.24),(.90,.78)),((.12,.82),(.88,.18)),((.54,.90),(.42,.10))))):
    for t in range(60):
        if linha(d,(x+a[0]*S,y+a[1]*S),(x+b[0]*S,y+b[1]*S),.15,15,0,(x,y),np.random.default_rng(100*k+t+7)): break
n_=np.asarray(I.resize((S,S),Image.LANCZOS),'f4')/255; g1=borra(n_,3)*2.2; g2=borra(n_,14)*3.6; al=np.clip(n_+g1*.75+g2*.55,0,1); k=np.clip(n_*1.1+g1*.35,0,1)[...,None]; X=np.arange(S)[None]
for c in (0,q,S): al*=1-np.exp(-((X-c)/9.)**2); al*=1-np.exp(-((X.T-c)/9.)**2)
sv(np.array([.36,.62,1.])*(1-k)+k,al,'T_raio')
le=lambda n,s:np.asarray(Image.open('ref/%s.png'%n).convert('RGB').resize(s,Image.LANCZOS),'f4')/255
def solta(c,g=1.0):
    """fundo preto vira transparente: alfa = brilho, cor desfeita do preto"""
    a=np.clip((c.max(-1)-.03)/.72,0,1)**g; return np.clip(c/np.maximum(a,.12)[...,None],0,1),a
# ---- anel de espuma visto de cima
c=le('espuma_a',(1024,1024)); co,a=solta(c,.85); Y,X=np.mgrid[0:1024,0:1024]; r=np.hypot(X-512,Y-512)/512; sv(np.clip(co*.25+np.array([.93,.985,.975])*.75*(.55+.45*c.max(-1,keepdims=True)),0,1),a*(1-su((r-.95)/.05)),'T_espuma')
# ---- corrente: repete na horizontal (emenda desfeita em 160 px)
def emenda(a,n,eixo):
    a=np.moveaxis(a,eixo,0); L=len(a)-n; t=su(np.arange(n)/(n-1)).reshape((-1,)+(1,)*(a.ndim-1)); o=a[:L].copy(); o[:n]=a[:n]*t+a[L:]*(1-t); return np.moveaxis(o,0,eixo)
c=le('corrente_a',(1024+160,592)); c=emenda(c,160,1); lin=c.max(-1).mean(1); ys=np.where(lin>.05)[0]; m=(ys[0]+ys[-1])//2; c=np.roll(c,296-m,0)[40:552]; co,a=solta(c,.75); sv(co,a,'T_corrente')
# ---- rastro do corpo na areia: repete no comprimento (vertical)
c=le('rastro_a',(512,512+90)); c=emenda(c,90,0); lado=np.concatenate([c[:,:30],c[:,-30:]],1).mean((0,1)); xa=np.abs((np.arange(512)+.5)/256-1)[None]; cz=c.mean(-1); base=cz[:,:30].mean(); sul=su((.60-xa)/.10); d_=cz-base; al=np.clip(.80*sul+np.abs(d_)*3.0*(1-sul)+.55*np.exp(-((xa-.60)/.07)**2),0,.95)*(1-su((xa-.70)/.14)); c=np.clip(lado+(c-lado)*1.7,0,1)*np.array([1.,.985,.96])*(1-.10*sul[...,None]); sv(c,np.broadcast_to(al,cz.shape),'T_rastro')
# ---- folha de poderes 512
I=Image.open('ref/icones_a.png').convert('RGB'); w=I.width; O=Image.new('RGB',(512,512)); m=w//2
for k,(i,j) in enumerate(((0,0),(1,0),(0,1),(1,1))): O.paste(I.crop((i*m,j*m,(i+1)*m,(j+1)*m)).resize((256,256),Image.LANCZOS),(i*256,j*256))
a=np.asarray(O,'f4')/255; b=np.array([6,16,24])/255.; a=a+b*(1-np.clip(a.max(-1,keepdims=True)*2.2,0,1)); Image.fromarray((np.clip(a,0,1)*255).astype('u1')).save('tex/T_serpente_poderes.png')
F=Image.new('RGB',(1536,1024),(70,96,110))
for k,(n,s) in enumerate((('T_raio',(512,512)),('T_espuma',(512,512)),('T_serpente_poderes',(512,512)),('T_corrente',(1024,512)),('T_rastro',(256,256)))):
    p=Image.open('tex/%s.png'%n).convert('RGBA').resize(s); x,y=((0,0),(512,0),(1024,0),(0,512),(1024,512))[k]
    if n=='T_rastro': F.paste((196,172,128),(1024,512,1536,1024)); [F.paste(p,(x+128,y+i*256),p) for i in range(2)]
    elif n=='T_corrente': p=p.resize((512,256)); [F.paste(p,(i*512,640),p) for i in range(2)]
    else: F.paste(p,(x,y),p)
F.save('review/q/efeitos.png'); print('ok')
