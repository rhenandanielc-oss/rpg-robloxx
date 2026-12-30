"""Texturas dos poderes do Basilisco (26/12): brilho verde entre as escamas (mascara), olho, pegada, sulco da cauda e veias do veneno. python build/m9_tex_poderes.py"""
import numpy as np, os
from PIL import Image, ImageFilter
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); S=os.path.join(B,"export","tex"); N=1024; z=np.load(os.path.join(B,"build","uv.npz")); uv,co,no=z["uv"],z["co"],z["no"]
P=np.zeros((N,N,3),'f'); R=np.zeros((N,N,3),'f'); ok=np.zeros((N,N),bool)
for t in range(len(uv)):
    a,b,c=[(u[0]*N,(1-u[1])*N) for u in uv[t]]; x0,x1=int(min(a[0],b[0],c[0]))-1,int(max(a[0],b[0],c[0]))+2; y0,y1=int(min(a[1],b[1],c[1]))-1,int(max(a[1],b[1],c[1]))+2; x0=max(x0,0);y0=max(y0,0);x1=min(x1,N);y1=min(y1,N)
    if x1<=x0 or y1<=y0: continue
    X,Y=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5); d=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
    if abs(d)<1e-9: continue
    u=((b[1]-c[1])*(X-c[0])+(c[0]-b[0])*(Y-c[1]))/d; v=((c[1]-a[1])*(X-c[0])+(a[0]-c[0])*(Y-c[1]))/d; w=1-u-v; m=(u>-.02)&(v>-.02)&(w>-.02)
    if not m.any(): continue
    q=np.stack([u,v,w],-1)[m]; P[y0:y1,x0:x1][m]=q@co[t]; R[y0:y1,x0:x1][m]=q@no[t]; ok[y0:y1,x0:x1][m]=True
# linhas: seguem o corpo da cabeca a cauda, uma alta e uma baixa de cada lado; a altura acompanha a secao do corpo
y=P[...,1]; zc=np.interp(y,[-16,-12,-9,-5,0,2,6,10,14,16],[6.6,6.2,5.4,4.9,5.0,5.0,4.4,3.95,3.55,3.4]); rz=np.interp(y,[-16,-12,-9,-5,0,2,6,10,14,16],[.9,1.3,1.9,2.2,2.0,1.8,1.05,.6,.3,.16])
h=(P[...,2]-zc)/rz; lado=np.abs(P[...,0])
def linha(alt,larg,am,fr,fa): return np.exp(-((h-(alt+am*np.sin(y*fr+fa)))/larg)**2)
banda=np.maximum(linha(.44,.085,.13,1.15,0),.9*linha(-.14,.075,.15,.95,1.7)); banda=np.maximum(banda,.42*np.exp(-((h-.15)/.34)**2))
perna=(lado>1.9)&(P[...,2]<4.6)&(((y>-10.8)&(y<-6.6))|((y>-1.2)&(y<2.2))); banda=np.where(perna,.34*np.clip((P[...,2]-1.2)/1.6,0,1),banda)
banda*=np.clip((-13.2-y)/-1.6,0,1)                                                # some antes do focinho
cor=Image.open(os.path.join(B,"tex","T_Basilisco_cor_jogo.png")).convert("L").resize((N,N),Image.LANCZOS); c=np.asarray(cor,'f')/255; med=np.asarray(cor.filter(ImageFilter.GaussianBlur(7)),'f')/255
vao=np.clip((med*1.0-c)/(med*.55+.02),0,1)                                         # o vao entre as escamas e mais escuro que a volta
vao=np.clip(vao*1.7-.12,0,1)
nor=np.asarray(Image.open(os.path.join(B,"tex","T_Basilisco_normal_2048.png")).convert("RGB").resize((N,N),Image.LANCZOS),'f')/255; incl=np.clip((.97-nor[...,2])*2.2,0,1)
fen=np.clip((np.maximum(vao,incl*.5)-.30)/.5,0,1); k=np.clip(banda*fen*1.15,0,1); k[~ok]=0
im=Image.fromarray((k*255).astype('u1')); hal=np.asarray(im.filter(ImageFilter.GaussianBlur(3.2)),'f')/255; k=np.clip(k+.16*hal,0,1)
for _ in range(6):                                                                 # estica a borda para nao falhar na costura
    g=np.asarray(Image.fromarray((k*255).astype('u1')).filter(ImageFilter.MaxFilter(3)),'f')/255; k=np.where(ok,k,g)
v=(k*255).astype('u1'); Image.fromarray(np.stack([v]*3,-1)).save(os.path.join(S,"T_brilho_corpo.png"),optimize=True)
Image.new("RGB",(64,64),(255,255,255)).save(os.path.join(S,"T_branco.png"))
# ruido
rng=np.random.default_rng(7)
def ruido(n,oit,p=.55,tile=True):
    o=np.zeros((n,n),'f'); a=1; tot=0
    for f in oit:
        g=rng.random((f,f)).astype('f'); g=np.pad(g,(0,1),mode="wrap"); xs=np.linspace(0,f,n,endpoint=False); i=xs.astype(int); t=xs-i; t=t*t*(3-2*t)
        q=(g[i][:,i]*(1-t)[None,:]+g[i][:,i+1]*t[None,:])*(1-t)[:,None]+(g[i+1][:,i]*(1-t)[None,:]+g[i+1][:,i+1]*t[None,:])*t[:,None]; o+=a*q; tot+=a; a*=p
    return o/tot
su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1))
# pegada (frente = para cima): palma, 5 dedos com garra; borda de lama levantada
n=256; Y,X=np.mgrid[0:n,0:n]/n-.5; r=ruido(n,(6,12,24,48)); al=np.zeros((n,n),'f'); fundo=np.zeros((n,n),'f')
def elipse(cx,cy,a,b,an): ca,sa=np.cos(an),np.sin(an); u=(X-cx)*ca+(Y-cy)*sa; w=-(X-cx)*sa+(Y-cy)*ca; return np.sqrt((u/a)**2+(w/b)**2)
d=elipse(0,.15,.15,.17,0)
for an,l in ((-58,.21),(-28,.27),(0,.30),(28,.27),(58,.21)):
    q=np.radians(an); cx,cy=np.sin(q)*l*.75,.10-np.cos(q)*l*.75; d=np.minimum(d,elipse(cx,cy,.047,l*.42,q)); gx,gy=np.sin(q)*(l*1.32),.10-np.cos(q)*(l*1.32); d=np.minimum(d,elipse(gx,gy,.018,.055,q))
d+= (r-.5)*.5; dentro=su((1.12-d)/.35); borda=su((1.55-d)/.3)*(1-dentro); al=np.clip(dentro*.86+borda*.42,0,1); cor=np.stack([.105*dentro+.27*borda,.085*dentro+.22*borda,.05*dentro+.13*borda],-1)/np.maximum(dentro+borda,.01)[...,None]*(.8+.5*r[...,None])
Image.fromarray((np.dstack([np.clip(cor,0,1),al])*255).astype('u1')).save(os.path.join(S,"T_pegada.png"),optimize=True)
# sulco da cauda (repete na vertical)
r=ruido(n,(4,8,16,32)); xw=X+.05*np.sin((Y+.5)*2*np.pi)+.05*(ruido(n,(4,8))-.5); d=np.abs(xw)/.17+(r-.5)*.7; dentro=su((1.05-d)/.6); borda=su((1.9-d)/.5)*(1-dentro); al=dentro*.8+borda*.38; cor=np.stack([.11*dentro+.28*borda,.088*dentro+.225*borda,.052*dentro+.135*borda],-1)/np.maximum(dentro+borda,.01)[...,None]*(.75+.6*r[...,None])
Image.fromarray((np.dstack([np.clip(cor,0,1),al])*255).astype('u1')).save(os.path.join(S,"T_sulco.png"),optimize=True)
# veias do veneno: arvores que se ramificam, repetidas nas bordas
n=512; ac=np.zeros((n,n),'f')
def ramo(x,y,an,l,w,niv):
    for i in range(int(l)):
        an+=rng.normal(0,.13); x+=np.cos(an)*1.0; y+=np.sin(an)*1.0; e=w*(1-.55*i/l); q=int(np.ceil(e))+1
        for dy in range(-q,q+1):
            for dx in range(-q,q+1):
                f=np.clip(e-np.hypot(dx,dy)+.6,0,1)
                if f>0: a,b=int(y+dy)%n,int(x+dx)%n; ac[a,b]=max(ac[a,b],f)
        if niv<4 and rng.random()<.022: ramo(x,y,an+rng.choice([-1,1])*rng.uniform(.5,1.0),l*rng.uniform(.4,.65),max(e*.7,.7),niv+1)
for i in range(9): ramo(rng.uniform(0,n),rng.uniform(0,n),rng.uniform(0,6.28),rng.uniform(200,320),3.4,0)
im=Image.fromarray((ac*255).astype('u1')); g=np.asarray(im.filter(ImageFilter.GaussianBlur(5)),'f')/255; al=np.clip(ac*.95+g*.75,0,1); t=np.clip(ac,0,1)[...,None]; cor=np.array([.05,.105,.03])*t+np.array([.17,.26,.055])*(1-t)
Image.fromarray((np.dstack([np.broadcast_to(cor,(n,n,3)),al])*255).astype('u1')).save(os.path.join(S,"T_veias.png"),optimize=True)
W=Image.new("RGB",(1540,520),(120,122,104)); W.paste(Image.open(S+"/T_brilho_corpo.png").resize((512,512)),(0,4)); a=Image.open(S+"/T_pegada.png"); W.paste(a,(520,4),a); a=Image.open(S+"/T_sulco.png"); W.paste(a,(780,4),a); a=Image.open(S+"/T_veias.png"); W.paste(Image.new("RGB",(512,512),(214,170,140)),(1028,4)); W.paste(a,(1028,4),a); W.save(os.path.join(B,"review","tex_poderes.jpg"),quality=88); print("OK",{f:os.path.getsize(S+"/"+f)//1024 for f in os.listdir(S)})
