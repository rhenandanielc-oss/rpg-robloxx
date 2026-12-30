"""Pele lendaria do Basilisco (27/12): escama de obsidiana esverdeada, veneno aceso correndo entre as escamas e nas velas da crista. python build/m10_lendaria.py
Gera export/tex/T_lend_cor.png, T_lend_brilho.png (mascara) e T_lend_olho.png. Regra do usuario: lendaria = aura do elemento (veneno), so visual; verde doentio, sem roxo."""
import numpy as np, os
from PIL import Image, ImageFilter
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); S=os.path.join(B,"export","tex"); N=2048; z=np.load(os.path.join(B,"build","uv.npz")); uv,co,no=z["uv"],z["co"],z["no"]
M=1024; P=np.zeros((M,M,3),'f'); R=np.zeros((M,M,3),'f'); ok=np.zeros((M,M),bool)
for t in range(len(uv)):
    a,b,c=[(u[0]*M,(1-u[1])*M) for u in uv[t]]; x0,x1=int(min(a[0],b[0],c[0]))-1,int(max(a[0],b[0],c[0]))+2; y0,y1=int(min(a[1],b[1],c[1]))-1,int(max(a[1],b[1],c[1]))+2; x0=max(x0,0);y0=max(y0,0);x1=min(x1,M);y1=min(y1,M)
    if x1<=x0 or y1<=y0: continue
    X,Y=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5); d=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
    if abs(d)<1e-9: continue
    u=((b[1]-c[1])*(X-c[0])+(c[0]-b[0])*(Y-c[1]))/d; v=((c[1]-a[1])*(X-c[0])+(a[0]-c[0])*(Y-c[1]))/d; w=1-u-v; m=(u>-.05)&(v>-.05)&(w>-.05)
    if not m.any(): continue
    q=np.stack([u,v,w],-1)[m]; P[y0:y1,x0:x1][m]=q@co[t]; R[y0:y1,x0:x1][m]=q@no[t]; ok[y0:y1,x0:x1][m]=True
def sobe(a): return np.stack([np.asarray(Image.fromarray(a[...,i]).resize((N,N),Image.BILINEAR)) for i in range(a.shape[2])],-1) if a.ndim==3 else np.asarray(Image.fromarray(a.astype('f')).resize((N,N),Image.BILINEAR))
P=sobe(P); R=sobe(R); okN=sobe(ok.astype('f'))>.5
su=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
A=np.asarray(Image.open(os.path.join(B,"export","v2","T_cor_corpo_v2.png")).convert("RGB"),'f')/255; r,g,b=A[...,0],A[...,1],A[...,2]; L=A@np.array([.299,.587,.114],'f')
bl=lambda a,s:np.asarray(Image.fromarray((np.clip(a,0,1)*255).astype('u1')).filter(ImageFilter.GaussianBlur(s)),'f')/255
# velas (membrana laranja): saturadas e claras. dentes: claros e sem cor
sat=(A.max(-1)-A.min(-1))/np.maximum(A.max(-1),.02); vela=su(sat,.50,.66)*su(r,.36,.55)*su(r-b,.22,.40); vela=bl(vela,2.2)
y,h=P[...,1],P[...,2]
dente=su(L,.50,.62)*(1-su(sat,.30,.42))*(y<-11.5)
# vao entre as escamas: mais escuro que a volta
med=bl(L,13); vao=np.clip((med-L)/(med*.55+.02),0,1); vao=np.clip(vao*1.8-.10,0,1)
nor=np.asarray(Image.open(os.path.join(B,"tex","T_Basilisco_normal_2048.png")).convert("RGB").resize((N,N),Image.LANCZOS),'f')/255; incl=np.clip((.97-nor[...,2])*2.2,0,1); fen=su(np.maximum(vao,incl*.5),.52,.95)
# rios de veneno: tres faixas onduladas de cada lado que nascem na nuca e correm ate a ponta da cauda, mais o peito e as pernas
zc=np.interp(y,[-16,-12,-9,-5,0,2,6,10,14,16],[6.6,6.2,5.4,4.9,5.0,5.0,4.4,3.95,3.55,3.4]); rz=np.interp(y,[-16,-12,-9,-5,0,2,6,10,14,16],[.9,1.3,1.9,2.2,2.0,1.8,1.05,.6,.3,.16]); H=(h-zc)/rz; lado=np.abs(P[...,0])
def faixa(alt,larg,am,fr,fa): return np.exp(-((H-(alt+am*np.sin(y*fr+fa)+.05*np.sin(y*2.7+fa*2)))/larg)**2)
ban=np.maximum.reduce([faixa(.52,.10,.16,.95,.3),.95*faixa(.0,.10,.18,.80,1.9),.6*faixa(-.50,.09,.14,1.05,.9)]); trecho=.45+.55*su(np.sin(y*.62+1.1*np.sin(H*2.1))+.5*np.sin(y*1.45+2),-.7,.5); ban*=trecho
perna=(lado>1.9)&(h<4.6)&(((y>-10.8)&(y<-6.6))|((y>-1.2)&(y<2.2))); ban=np.where(perna,.62*su(h,1.6,3.6)*su(np.sin(h*1.9+y*1.3+lado),-.2,.8),ban)
rosto=su(-y,12.2,14.2); ban=ban*(1-rosto)+rosto*.30*np.exp(-((H-.30)/.30)**2)              # a cabeca so tem fios finos em volta do olho
barriga=su(R[...,2],-.75,-.35); ban*=barriga
linha=np.clip(ban*fen*1.45,0,1)
# as velas: nervuras escuras, pele translucida de veneno que clareia para a borda
vm=np.clip((L-.25)/.55,0,1); fio=su(np.abs(bl(L,2)-bl(L,9)),.03,.10)*vela; brv=vela*(.02+.12*vm**3)+.42*fio
k=np.clip(np.maximum(linha,brv)+.12*bl(linha,5),0,1)*(1-dente); k[~okN]=0
# cor
t=np.clip((L-.03)/.62,0,1); pts=[0,.18,.42,.70,1]; esc=np.array([(7,10,7),(25,34,25),(56,71,50),(102,120,80),(172,184,130)],'f')/255; cor=np.stack([np.interp(t,pts,esc[:,i]) for i in range(3)],-1)
dorso=su(R[...,2],.05,.75)*su(H,.35,.95); cor*=1-.30*dorso[...,None]                                       # costas quase pretas
creme=su(-R[...,2],.35,.85); cor=cor*(1-.35*creme[...,None])+np.stack([.30*t,.34*t,.20*t],-1)*.35*creme[...,None]*1.6
pv=[0,.25,.55,.8,1]; ev=np.array([(8,11,6),(22,32,13),(48,64,22),(84,104,36),(138,156,66)],'f')/255; cv=np.stack([np.interp(np.clip(L*1.05,0,1),pv,ev[:,i]) for i in range(3)],-1)
cor=cor*(1-vela[...,None])+cv*vela[...,None]; G=np.array([.36,.45,.09],'f'); q=np.clip(linha*.95,0,1)[...,None]; cor=cor*(1-q)+G*q
cor=cor*(1-dente[...,None])+(A*np.array([.86,.92,.74],'f'))*dente[...,None]; cor[~okN]=0
def borda(a,n=8):                                                               # estica para fora da ilha: sem risco na costura
    im=a.copy(); o=okN.copy()
    for _ in range(n):
        for dy,dx in ((0,1),(0,-1),(1,0),(-1,0)):
            s=np.roll(im,(dy,dx),(0,1)); so=np.roll(o,(dy,dx),(0,1)); f=so&~o; im[f]=s[f]; o=o|f
    return im
cor=borda(cor); k=borda(k)
Image.fromarray((np.clip(cor,0,1)*255).astype('u1')).save(os.path.join(S,"T_lend_cor.png"),optimize=True)
v=np.asarray(Image.fromarray((np.clip(k,0,1)*255).astype('u1')).resize((1024,1024),Image.LANCZOS)); Image.fromarray(np.stack([v]*3,-1)).save(os.path.join(S,"T_lend_brilho.png"),optimize=True)
print("area acesa",float((k[okN]>.5).mean()),"vela",float((vela[okN]>.5).mean()))
W=Image.new("RGB",(1800,900)); W.paste(Image.open(os.path.join(S,"T_lend_cor.png")).resize((900,900)),(0,0)); W.paste(Image.open(os.path.join(S,"T_lend_brilho.png")).resize((900,900)),(900,0)); W.save(os.path.join(B,"review","lendaria","tex.jpg"),quality=88)
