"""faixa do corpo (metade do contorno: em cima = linha do dorso, embaixo = linha da barriga; a esquerda = frente, a direita = cauda; repete na horizontal).
Escamas = os 12 desenhos de ref/esc_a.png carimbados em fileiras que se cobrem; barriga = placas largas de ref/ventre_a.png. -> assado/faixa.npz (cor, altura, mascaras)"""
import numpy as np, sys; sys.path.insert(0,'build'); from util import *; from PIL import Image
W,H=4096,1392; rng=np.random.default_rng(5); PS=W/16.2                         # pixels por stud (raio 1,72)
A=np.asarray(Image.open('ref/esc_a.png').convert('RGB'),float); mag=np.minimum(A[...,0],A[...,2])-A[...,1]; al=1-np.clip((mag-22)/150,0,1); hh,ww=al.shape; cx=[209,549,893,1237]; cy=[198,541,888]; SP=[]
for j in cy:
    for i in cx:
        x0,x1,y0,y1=i-134,i+134,j-156,j+156; a=al[y0:y1,x0:x1].copy(); c=A[y0:y1,x0:x1].copy(); m=np.clip(mag[y0:y1,x0:x1],0,None)[...,None]*np.array([1,0,1.]); c=np.clip(c-m,0,255); ok=(a>.95).astype(float); C=c*ok[...,None]; w=ok.copy()
        for s in(1,2,4,8): bw=borra(w,s); bc=borra(C,s)/np.maximum(bw,1e-4)[...,None]; q=(w<.5)&(bw>.03); C[q]=bc[q]; w[q]=1
        # tira o cinza da ferradura branca de cima (fica coberta mesmo)
        SP.append((np.rot90(C,1),np.rot90(a,1)))                              # agora a ponta aponta para a direita (cauda)
print('desenhos',len(SP),SP[0][0].shape)
NL=6; ESP=.647*PS; COL=28; PASSO=W/COL; LARG=.88*PS; COMP=1.13*PS               # fileiras por lado, espaco, colunas, largura e comprimento da escama
CORB=NL*ESP                                                                   # fim da regiao de escamas
M_=512; W0=W; W=W0+2*M_                                                  # margem para a emenda ficar perfeita
cor=np.zeros((H,W,3),'f4'); alt=np.zeros((H,W),'f4'); ids=np.zeros((H,W),'f4'); borda=np.zeros((H,W),'f4'); tipo=np.zeros((H,W),'f4')
# ---- barriga primeiro
import os
NB=20; PB=W0/NB; y0=int(CORB-ESP*.6); hb=H-y0; X=np.arange(W); 
if os.path.exists('ref/ventre_a.png'): B=np.asarray(Image.open('ref/ventre_a.png').convert('RGB'),float)
else: B=np.full((1254,1254,3),(190,180,160),float)+ruido(1254,1254,[(40,8),(80,16),(160,32)],rng)[...,None]*50-25
yy=np.arange(y0,H); f=(yy-y0)/hb                                               # 0 beira das escamas, 1 meio da barriga
curva_=(-(1-f)**1.6*.62+.0)*PB                                                 # a placa recua para o lado (arco)
def patch(k):
    """uma placa do desenho (altura = comprimento da placa) girada: comprimento na horizontal"""
    n=6; hp=B.shape[0]/n; i=k%n; a=B[int(i*hp+hp*.06):int((i+1)*hp-hp*.10)]; x0=[.04,.30,.50][k//n%3]; a=a[:,int(B.shape[1]*x0):int(B.shape[1]*(x0+.44))]; a=np.rot90(a,1) if k%2 else np.rot90(a,1)[::-1]; return a
EB=np.random.default_rng(3).uniform(.90,1.06,NB)
for k in range(NB+3,-5,-1):
    a=patch(((k%NB)*7+3)%18); a=np.asarray(Image.fromarray(a.astype('u1')).resize((int(PB*1.9),hb),Image.LANCZOS),float); esc=EB[k%NB]; a=a*esc
    for r in range(hb):
        xs=np.arange(int(PB*1.9)); e=M_+(k+1)*PB+curva_[r]; x=(e-PB*1.45+xs).astype(int); d=e-x; m=(d>=0)&(x>=0)&(x<W); xm=x[m]; s=1-d[m]/(PB*1.45); q=np.clip(d[m]/(.10*PB),0,1); 
        cor[y0+r,xm]=a[r][m]*(.62+.38*su(q))[:,None]; alt[y0+r,xm]=(.10+.20*np.clip(s,0,1)**1.2-.10*(1-su(q)))*PS*.40; ids[y0+r,xm]=k%NB+500; borda[y0+r,xm]=(1-q)*.8; tipo[y0+r,xm]=1
# a placa da frente cobre a de tras: refaz a ordem certa na emenda (a 1a volta ja cobre tudo pela repeticao)
# ---- escamas: de tras para a frente, para a da frente ficar por cima
lst=[]
for c in range(COL+6,-7,-1):
    of=0. if c%2==0 else .5
    for l in range(NL,-2,-1):
        v=(l+of)*ESP
        if v>CORB+ESP*.05 or v<-ESP*.6: continue
        lst.append((c,l,v))
rj=np.random.default_rng(9); J={(c%COL,l):(rj.integers(0,12),rj.normal(0,.045),rj.normal(0,5.0),rj.uniform(.95,1.07),rj.uniform(.84,1.13),rj.normal(0,.035)) for c in range(COL) for l in range(-1,NL+1)}
SPR={}
for c,l,v in lst:
    s,dx,rot,tm,br,al_=J[(c%COL,l)]; simet=abs(v)<1
    if simet: rot=0.
    fim=np.clip((v-CORB*.80)/(CORB*.2),0,1); tm=tm*(1-.12*fim)*(1.12 if simet else 1); lw,lc=int(LARG*tm),int(COMP*tm); key=(s,lw,lc,round(rot,1))
    if key not in SPR:
        C,a=SP[s]; im=Image.fromarray(C.astype('u1')).resize((lc,lw),Image.LANCZOS); ma=Image.fromarray((a*255).astype('u1')).resize((lc,lw),Image.LANCZOS)
        if rot: im=im.rotate(rot,Image.BICUBIC,expand=False,fillcolor=tuple(int(x) for x in C.mean((0,1)))); ma=ma.rotate(rot,Image.BICUBIC,expand=False)
        SPR[key]=(np.asarray(im,float),np.asarray(ma,float)/255)
    C,a=SPR[key]; tip=(c+1)*PASSO+dx*PS+COMP*.02; X0=int(round(M_+tip-lc)); Y0=int(round(v-lw/2+(0 if simet else al_*PS))); ys=np.arange(lw)+Y0; my=(ys>=0)&(ys<H); xs=np.arange(lc)+X0
    if X0<0 or X0+lc>=W: continue
    C,a,ys=C[my],a[my],ys[my]; sx=np.linspace(0,1,lc)[None]; sy=(np.arange(lw)[my][:,None]/(lw-1)-.5)*2; dome=1-np.abs(sy)**2.2; quilha=np.exp(-(sy/.13)**2); L=C.mean(-1); fino=(L-borra(L,6))/255
    h=(.16+.62*sx**1.1*(1-.25*sx**6)+.22*dome+.10*quilha*(sx>.1))*PS*.17*(1-.35*fim)+fino*PS*.16; dst=borra(a,5); h-=np.clip(.98-dst,0,1)*PS*.055
    g=np.ix_(ys,xs); m=a>.5; mm=np.clip((a-.35)/.3,0,1)[...,None]; tom=br*(1-.10*np.exp(-(v/ESP/1.4)**2)); cor[g]=cor[g]*(1-mm)+np.clip(C*tom,0,255)*mm; H_=alt[g]; H_[m]=h[m]; alt[g]=H_; I_=ids[g]; I_[m]=(c%COL)*20+l+1; ids[g]=I_; b=borda[g]; b[m]=np.clip((.97-dst)*2.6,0,1)[m]; borda[g]=b; t=tipo[g]; t[m]=0; tipo[g]=t
cor,alt,ids,borda,tipo=[a[:,M_:M_+W0] for a in (cor,alt,ids,borda,tipo)]; W=W0
# sombra nas dobras (altura media em volta menos a altura)
vt=(False,True); ao=np.clip(1-np.clip(borra(alt,10,vt)-alt,0,None)/(PS*.050),.0,1)*.55+.45*np.clip(1-np.clip(borra(alt,30,vt)-alt,0,None)/(PS*.085),0,1); ao=np.clip(ao,.25,1)
np.savez_compressed('assado/faixa.npz',cor=cor.astype('f2'),alt=alt.astype('f4'),ids=ids.astype('i2'),borda=borda.astype('f2'),tipo=tipo.astype('u1'),ao=ao.astype('f2'),corb=CORB,ps=PS); 
# previa: cor + luz da altura
gx=(np.roll(alt,-1,1)-np.roll(alt,1,1))/2; gy=np.gradient(alt,axis=0); n=np.stack([-gx,-gy,np.ones_like(gx)*1.0],-1); n/=np.linalg.norm(n,axis=-1,keepdims=True); luz=np.clip(n@np.array([-.35,-.55,.76]),0,1); p=cor*(ao*(.35+.85*luz))[...,None]; p=np.concatenate([p,np.flipud(p)],0) if False else p; Image.fromarray(np.clip(p,0,255).astype('u1')).resize((W//2,H//2),Image.LANCZOS).save('review/q/faixa.png'); print('ok')
