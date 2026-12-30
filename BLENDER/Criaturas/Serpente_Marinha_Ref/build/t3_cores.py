"""cores a partir de assado/atlas.npz: Azul Oceanico, Verde Profundo, Prateado Marinho, Lendaria Raio (cor+brilho) e as versoes de filhote. python build/t3_cores.py [previa] -> tex/T_*.png 1024"""
import numpy as np, sys, json; sys.path.insert(0,'build'); from util import *; from PIL import Image; import monta as M, esq as E
A=np.load('assado/atlas.npz'); rgb=A['rgb'].astype('f4'); alt=A['alt'].astype('f4'); nrm=A['nrm'].astype('f4'); reg=A['reg']; ids=A['ids']; ver=A['ver'].astype('f4'); raio=A['raio'].astype('f4'); wb=A['wb'].astype('f4'); N=2048; rng=np.random.default_rng(11)
def sv(a,n): Image.fromarray((np.clip(a,0,1)*255+.5).astype('u1')).resize((1024,1024),Image.LANCZOS).save('tex/%s.png'%n)
L=rgb.mean(-1); azul=np.clip((rgb[...,2]-rgb[...,0]-.012)/.07,0,1)*(ver<.3); mem=(reg==4); olho=reg==5; boca=ver>.3; dente=(~olho)&(~boca)&(~mem)&(rgb[...,0]-rgb[...,2]>.10)&(L>.35)&(reg==3)
def rampa(x,P):
    xs=[p[0] for p in P]; return np.stack([np.interp(x,xs,[p[1][i] for p in P]) for i in range(3)],-1)
def olhos(im,cor,forte=1.):
    """troca a cor da iris (guarda pupila e brilho)"""
    x0,y0,s=M.OLHO; p=rgb[y0:y0+s,x0:x0+s]; i=np.clip((p[...,0]-p[...,1])/.55,0,1.4)[...,None]; b=np.clip(p.min(-1)-.05,0,1)[...,None]; im[y0:y0+s,x0:x0+s]=np.clip(np.array(cor)*i*forte+b+.02,0,1)
def pinta(rampa_,claro,iris,mleque=None,liso=0.):
    o=rgb.copy(); a=azul[...,None]; r=rampa(L*(1-liso)+borra(L,2.2)*liso,rampa_); fino=(L-borra(L,3)); r=r*(1+fino*(1.0-1.4*liso))[...,None]; o=o*(1-a)+r*a; c=(1-a)*(~boca)[...,None]*(~olho)[...,None]*(~dente)[...,None]; o=o*(1-c)+o*np.array(claro)*c
    if mleque is not None: o=np.where(mem[...,None],o*np.array(mleque),o)
    olhos(o,iris); return np.clip(o,0,1)
verde=pinta([(0,(.006,.020,.016)),(.10,(.022,.078,.058)),(.22,(.055,.165,.115)),(.36,(.135,.300,.195)),(.55,(.33,.50,.32)),(1,(.74,.82,.60))],(.95,.97,.85),(1.0,.62,.10),(.88,.96,.86),.25)
prata=pinta([(0,(.03,.035,.045)),(.10,(.17,.19,.215)),(.22,(.37,.405,.45)),(.36,(.63,.665,.70)),(.55,(.80,.83,.86)),(1,(.97,.98,1))],(.98,1.02,1.08),(.75,.10,.06),(.90,.98,1.07),.62)
# ---- lendaria do Raio: mar em tempestade, quase noite, raios por baixo das escamas
T=np.asarray(Image.open('ref/tempestade_a.png').convert('RGB'),'f4')/255; hT,wT=T.shape[:2]; tl=T.mean(-1); mT=T.min(-1); raioT=np.clip((mT-.42)/.30,0,1)*np.clip((mT-borra(mT,9)-.10)/.16,0,1)
def soltos(m,k=4,comp=260):
    """manchas claras que nao fazem parte de um raio comprido (grupos ligados, em tamanho reduzido; a imagem da a volta na horizontal)"""
    h,w=m.shape; h_,w1=h//k,w//k; q=m[:h_*k,:w1*k].reshape(h_,k,w1,k).max((1,3)); vis=np.zeros_like(q); sai=np.zeros_like(q)
    for y0,x0 in zip(*np.where(q)):
        if vis[y0,x0]: continue
        pil=[(y0,x0)]; vis[y0,x0]=True; G=[]; 
        while pil:
            y,x=pil.pop(); G.append((y,x))
            for dy in(-1,0,1):
                for dx in(-1,0,1):
                    yy,xx=y+dy,(x+dx)%w1
                    if 0<=yy<h_ and q[yy,xx] and not vis[yy,xx]: vis[yy,xx]=True; pil.append((yy,xx))
        G=np.array(G); 
        if len(np.unique(G[:,1]))*k<comp: sai[G[:,0],G[:,1]]=True
    o=np.zeros(m.shape,'f4'); o[:h_*k,:w1*k]=np.kron(sai,np.ones((k,k))); return o
bo=np.clip(borra(soltos((mT>.40)&(mT-borra(mT,9)>.02)),6)*3.5,0,1); bo=np.maximum(bo,np.clip(borra(soltos(mT>.50),6)*3.5,0,1)); raioT=raioT*(1-bo); print('manchas',bo.mean()); w_=(1-np.clip((tl-.42)/.2,0,1))*(1-bo); nuv=T*w_[...,None]
w_=(w_>.75)*1.; nuv=T*w_[...,None]
for s in(4,9,20,45): bw=borra(w_,s); f=(w_<.5)&(bw>.12); b3=np.stack([borra(nuv[...,i],s) for i in range(3)],-1)/np.maximum(bw,.05)[...,None]; nuv=np.where(f[...,None],b3,nuv); w_=np.where(f,1.,w_)
halo=borra(raioT,9)*2.2+borra(raioT,28)*2.4
def am(a,x,y):
    """amostra bilinear repetindo na horizontal"""
    x=x%wT; y=np.clip(y,0,hT-1.01); i=np.floor(x).astype(int); j=np.floor(y).astype(int); fx=x-i; fy=y-j
    if a.ndim==3: fx,fy=fx[...,None],fy[...,None]
    i1=(i+1)%wT; i=i%wT; return (a[j,i]*(1-fx)+a[j,i1]*fx)*(1-fy)+(a[j+1,i]*(1-fx)+a[j+1,i1]*fx)*fy
Y,X=np.mgrid[0:N,0:N].astype('f4'); TX=np.zeros((N,N),'f4'); TY=np.zeros((N,N),'f4')
TX[:696]=X[:696]/N*wT; TY[:696]=12+(Y[:696]-M.FAX[0])/(M.FAX[1]-M.FAX[0])*760                       # a faixa usa 4 raios: dorso, flanco (2) e beira da barriga
P=np.nan_to_num(np.load('assado/cab_pos.npy')); u,fi=P[...,1],np.arctan2(P[...,0],P[...,2]-E.Z0); U=np.where(u>-9.4,M.U_(np.maximum(u,-9.4)),M.U_(-9.4)+(u+9.4)/(9.42*.87)); v=np.clip(fi/np.pi+.097*np.sin(np.clip(fi,0,np.pi)),0,1); TX[696:,:1352]=U*wT; TY[696:,:1352]=12+v*760
for n,(x0,y0,s,g) in M.LUG.items():                                             # leques: relampago dentro da nuvem, cada um com um pedaco
    w,h=Image.open('tex/fonte/leque_%s.png'%n).size; w,h=(h,w) if g else (w,h); w,h=int(w*s),int(h*s); yy,xx=np.mgrid[0:h,0:w]; sl=(slice(y0,min(N,y0+h)),slice(x0,min(N,x0+w))); yy=yy[:sl[0].stop-y0,:sl[1].stop-x0]; xx=xx[:sl[0].stop-y0,:sl[1].stop-x0]; k={'nuca':(200,120),'cauda':(620,430),'dorso':(980,160),'bochecha':(60,560),'nadadeira':(300,700),'coroa':(1100,600)}[n]; TX[sl]=k[0]+xx*(1.15 if not g else 1.5); TY[sl]=k[1]+yy*(1.05 if not g else 1.4)*.95
C=am(nuv,TX,TY); R=am(raioT,TX,TY); H=np.clip(am(halo,TX,TY),0,1.2); qx=np.zeros((N,N),'f4'); qx[696:,:1352]=su((-9.0-P[...,1])/.5)*su((1.72-P[...,2])/.15); R=R*(1-.80*qx); H=H*(1-.88*qx);  cl=am(tl,TX,TY)*(1-R)
# desenho das escamas (sombra e beira) por cima da nuvem
bs=borra(L,14); rel=np.clip(L/(bs+.04),.25,2.2); corpo=(~mem)&(~olho)&(~boca)
base=C*1.05+np.array([.012,.020,.045]); base=base*(.35+.65*rel[...,None]**1.1); clar=(1-azul)*(~boca)*(~olho); base=base*(1-.62*clar[...,None])+.62*clar[...,None]*(np.array([.30,.35,.47])*(L[...,None]*1.15)+C*.35)
sulco=np.clip((.80-rel)/.45,0,1)                                                # fresta entre as escamas: por onde a luz escapa
kh=np.where(reg==3,.45,1.)*(1-.92*clar*(reg==3)); R=np.where(reg==3,R*(1-.80*np.clip(clar*1.5,0,1)),R); luz=np.clip(R*(.50+.50*sulco)+kh*H*(.18+.75*sulco),0,1.3)
gel=np.array([.62,.80,1.0]); br=np.array([.93,.97,1.0]); lend=base*(1-.55*np.clip(luz,0,1)[...,None])+luz[...,None]*(gel*(1-np.clip(luz-.55,0,1)[...,None]*1.6)+br*np.clip(luz-.55,0,1)[...,None]*1.6)*.95; br_=luz*.95
# membranas acesas
mm=mem&True; q=np.clip(L*1.6-.15,0,1); nuv2=C*2.6+np.array([.05,.07,.15]); m1=nuv2*(.35+.75*q[...,None]); lz=np.clip(R*1.15+H*.40+np.clip(cl-.24,0,.45)*.72,0,1.25)*(1-.78*np.clip(raio*1.5,0,1)); bd=np.clip((borra(raio,5)-.10)*2.2,0,1)*(1-np.clip(raio*2.2,0,1)); lz=np.clip(lz+bd*.34,0,1.2); m1=m1*(1-.45*np.clip(lz,0,1)[...,None])+lz[...,None]*(np.array([.50,.66,1.0])*(1-np.clip(lz-.6,0,1)[...,None])+br*np.clip(lz-.6,0,1)[...,None]*1.5)*.85; ra_=np.clip(raio*1.5,0,1)[...,None]; m1=m1*(1-ra_)+ra_*(np.array([.035,.045,.085])+L[...,None]*np.array([.16,.20,.32])+(R*.6)[...,None]*gel); lend=np.where(mm[...,None],m1,lend); br_=np.where(mm,lz**1.25*.50,br_)
lend=np.where(boca[...,None],rgb*np.array([.30,.42,.95])+np.array([.01,.015,.05]),lend); br_=np.where(boca,.12+.25*np.clip(H,0,1),br_); lend=np.where(dente[...,None],rgb*np.array([.86,.93,1.10]),lend); br_=np.where(dente,0,br_)
chi=reg==6; lend=np.where(chi[...,None],rgb*np.array([.45,.52,.85]),lend); br_=np.where(chi,.0,br_)
x0,y0,s=M.OLHO; p=rgb[y0:y0+s,x0:x0+s]; i=np.clip((p[...,0]-p[...,1])/.5,0,1.3); lend[y0:y0+s,x0:x0+s]=np.array([.55,.82,1.0])*i[...,None]*1.05+.015+np.clip(i-.9,0,1)[...,None]; br_[y0:y0+s,x0:x0+s]=np.clip(i,0,1); lend=np.clip(lend,0,1); br_=np.clip(br_,0,1)
# fundo da cabeca: espalha a cor de dentro das ilhas (nada de borda clara)
dn=np.ones((N,N),bool); dn[696:,:1352]=~np.isnan(np.load('assado/cab_pos.npy')[...,0])
def espalha(a):
    a=a.copy(); w=dn.astype('f4'); b=a*(w[...,None] if a.ndim==3 else w)
    for s_ in(2,4,8,16,40):
        bw=borra(w,s_); bc=np.stack([borra(b[...,i],s_) for i in range(3)],-1)/np.maximum(bw,1e-3)[...,None] if a.ndim==3 else borra(b,s_)/np.maximum(bw,1e-3); q=(w<.5)&(bw>.02); b[q]=bc[q]; w[q]=1
    return b
lend=espalha(lend); br_=espalha(br_)
# ---- filhote: mais claro e liso
def filh(a,cl=.17,li=.45,bril=False):
    b=np.stack([borra(a[...,i],5) for i in range(3)],-1) if a.ndim==3 else borra(a,3); r=a*(1-li)+b*li
    if a.ndim==3: r=np.clip(r,0,1)**.80*(1-cl*.35)+cl*.45*np.array([.62,.86,.86]) if not bril else np.clip(r,0,1)**.92
    m=(boca|dente|olho); return np.where(m[...,None] if a.ndim==3 else m,a,r)
for n,a in(('azul',rgb),('verde',verde),('prata',prata),('lend',lend)): sv(a,'T_%s_cor'%n); sv(filh(a,.10 if n=='prata' else .17,bril=n=='lend'),'T_%s_filhote_cor'%n)
sv(filh(rgb),'T_filhote_cor'); g=lambda a,n:Image.fromarray((np.clip(a,0,1)*255+.5).astype('u1')).resize((1024,1024),Image.LANCZOS).save('tex/%s.png'%n); g(br_,'T_lend_brilho'); g(filh(br_,li=.3),'T_lend_filhote_brilho')
n=nrm*np.array([.45,.45,1.]); n/=np.linalg.norm(n,axis=-1,keepdims=True)+1e-6; n[boca|dente]=nrm[boca|dente]; sv(n*.5+.5,'T_filhote_normal'); sv(nrm*.5+.5,'T_adulto_normal')
rg=A['rug'].astype('f4'); sv(np.stack([np.ones_like(rg),rg,np.zeros_like(rg)],-1),'T_adulto_rug')
im=[Image.open('tex/T_%s.png'%k).convert('RGB').resize((700,700)) for k in('verde_cor','prata_cor','lend_cor','lend_brilho')]; O=Image.new('RGB',(1400,1400)); [O.paste(a,((i%2)*700,(i//2)*700)) for i,a in enumerate(im)]; O.save('review/q/cores.jpg'); print('ok')
