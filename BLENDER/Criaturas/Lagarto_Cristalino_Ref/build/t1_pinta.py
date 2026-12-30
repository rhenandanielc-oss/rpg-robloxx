"""pinta as texturas do lagarto no atlas (metade do corpo + faixa dos cristais + boca/olho). python build/t1_pinta.py [nomes] -> tex/T_*.png (1024)"""
import numpy as np, sys, os
from PIL import Image
R=2048; f=np.load('assado/campos.npz'); D,P,N,G=f['D'],f['P'],f['N'],f['G']; ld=lambda n:np.load('assado/%s.npy'%n).astype('f4'); NM=ld('normal'); CV=ld('curva'); AO2=ld('sombra'); ME=ld('meshy'); X1=np.load('assado/uv1.npz'); EX={k[3:]:X1[k] for k in X1.files if k.startswith('ex_')}
ss=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1)); lum=lambda c:c@np.array([.30,.59,.11],'f4'); mix=lambda a,b,t:a+(b-a)*(t[...,None] if np.ndim(t)==2 else t); C=lambda *v:np.array(v,'f4')/255
def cx(a,r):
    r=max(1,int(round(r)))
    for ax in(0,1):
        p=np.pad(a.astype('f8'),[(r+1,r) if k==ax else (0,0) for k in(0,1)],mode='edge'); s=np.cumsum(p,ax); n=a.shape[ax]; a=(np.take(s,np.arange(2*r+1,2*r+1+n),ax)-np.take(s,np.arange(0,n),ax))/(2*r+1)
    return a.astype('f4')
def bl(a,r):
    w=D.astype('f4'); g=lambda x:cx(cx(x,r),r*.7); return g(a*w)/(g(w)+1e-4)
im_=lambda p,n=1024:np.asarray(Image.open(p).convert('RGB').resize((n,n),Image.LANCZOS)).astype('f4')/255
ROC=im_('ref/t_rocha.png'); QUA=im_('ref/t_quartzo.png')
def tri(im,esc,off=0.):
    s=im.shape[0]; w=abs(N)**5; w/=w.sum(-1,keepdims=True)+1e-9; o=0
    for k,(a,b) in enumerate(((1,2),(0,2),(0,1))):
        u=(P[...,a]/esc+off)*s; v=(-P[...,b]/esc+off*1.7+k*.31)*s; x0=np.floor(u).astype(int); y0=np.floor(v).astype(int); fx=(u-x0)[...,None]; fy=(v-y0)[...,None]; g=lambda y,x:im[y%s,x%s] if im.ndim==3 else im[y%s,x%s][...,None]
        o=o+w[...,k:k+1]*((g(y0,x0)*(1-fx)+g(y0,x0+1)*fx)*(1-fy)+(g(y0+1,x0)*(1-fx)+g(y0+1,x0+1)*fx)*fy)
    return o if im.ndim==3 else o[...,0]
def ruim(seed,oit=4,B=512):
    rg=np.random.default_rng(seed); im=0; a=1; tot=0
    for i in range(oit): n=4*2**i; q=rg.random((n,n)).astype('f4'); q=np.pad(q,((0,1),(0,1)),mode='wrap'); im=im+a*np.asarray(Image.fromarray(q).resize((B+B//n,B+B//n),Image.BICUBIC))[:B,:B]; tot+=a; a*=.55
    return im/tot
ruido=lambda esc,seed,oit=4:tri(ruim(seed,oit),esc)
def rampa(x,pts): xs=[p[0] for p in pts]; return np.stack([np.interp(x,xs,[p[1][k]/255 for p in pts]) for k in range(3)],-1).astype('f4')
# ---------------------------------------------------------------- mascaras do corpo
c1=(CV[...,0]-.5)/16; c2=(CV[...,1]-.5)/4; c3=(CV[...,2]-.5)/2; ao1,ao2=AO2[...,0],AO2[...,1]; n1,n2,n3=ruido(5,1),ruido(1.5,2),ruido(12,3); ml=lum(ME[...,:3]); md=ml/(bl(ml,10)+.02); mx=P[...,0]; my=P[...,1]; mz=P[...,2]
quina=ss(c1*38+c2*7+c3*1.2+.30*(n2-.5),.42,1.05); sulco=np.clip(ss(-c1*70-c2*9,.10,.85)*.85+ss(1-ao1,.22,.62)*.75,0,1); garra=ss(G,.02,.14)
focinho=ss(-my,8.9,9.6)*ss(mz,2.4,2.8); pata=ss(1.5-mz,.0,.5)*(abs(mx)>1.0)*(my<4); perna=ss(abs(mx),1.7,2.3)*ss(3.6-mz,0,.8); racha=np.clip(1-md,0,1)*np.clip(.12+.75*focinho+.45*pata+.25*perna,0,1); ventre=ss(-N[...,2],.35,.8)*(mz>1.2)
r1=tri(ROC,4.6); r2=tri(ROC,2.6,.4); rk=mix(r1,r2,ss(n1,.38,.62)); med=np.median(rk[D],0); L=lum(rk); rel=np.clip(L/np.median(L[D]),0,2.6); ocre=ss((rk[...,0]-rk[...,2])/(L+.05),.48,1.15)            # manchas alaranjadas da pedra
fina=L-bl(L,12)
def corpo(v):
    t={'quartzo':dict(a=(140,111,84),b=(90,72,58),oc=(212,130,56),kc=1.4,ed=(214,188,154),su=(26,19,15),me=(118,92,70),ga=((52,42,36),(150,140,128),(206,196,180))),
       'ambar':dict(a=(152,104,62),b=(98,66,44),oc=(222,132,44),kc=1.2,ed=(236,196,138),su=(32,19,11),me=(126,90,60),ga=((58,40,28),(156,132,100),(216,192,150))),
       'ametista':dict(a=(106,97,118),b=(64,58,78),oc=(160,112,150),kc=.9,ed=(196,184,212),su=(18,15,24),me=(88,74,96),ga=((40,34,46),(134,126,144),(196,188,206))),
       'lend':dict(a=(206,198,188),b=(150,144,144),oc=(222,196,150),kc=.55,ed=(250,244,232),su=(70,68,80),me=(166,156,150),ga=((96,92,98),(196,190,186),(244,240,232))),
       'filhote':dict(a=(196,172,144),b=(146,128,112),oc=(196,142,84),kc=.60,ed=(222,202,172),su=(56,42,34),me=(190,164,136),ga=((84,68,56),(170,156,136),(214,202,180)))}[v]
    g=rk/(L[...,None]+1e-3)*lum(med)/med; cz=mix(C(*t['b'])*np.ones((R,R,1),'f4'),C(*t['a'])*np.ones((R,R,1),'f4'),ss(n3*.6+n1*.4,.34,.66)); q=(.30+.72*rel)[...,None]; c=cz*q; c=c*(.85+.15*g)
    c=mix(c,C(*t['oc'])*q,ocre*t['kc']*(.35+.65*ss(n1,.35,.6)))                                                        # ferrugem/ocre em manchas
    c=mix(c,C(*t['me'])*q,np.clip(ventre*.45+.25*pata,0,1)); po=ss(N[...,2],.35,.9)*(1-sulco)*ss(n2,.35,.7)*.16; c=mix(c,C(*t['ed'])*q,po)
    c=mix(c,C(*t['ed'])*(.55+.45*rel[...,None]),np.clip(quina*(.40+.6*ss(n2+.35*n1,.42,.80)),0,1)*(.62 if v!='filhote' else .45)); c=c*(1-racha*.62)[...,None]; c=mix(c,C(*t['su']),np.clip(sulco*.82,0,1)*(1 if v!='filhote' else .72)); c=c*(1+np.clip(fina*1.1,-.25,.3))[...,None]
    gc=rampa(np.clip(G,0,1),[(0,t['ga'][0]),(.18,t['ga'][0]),(.62,t['ga'][1]),(1,t['ga'][2])])*(.80+.30*(ruido(.5,9)-.2))[...,None]; est=ss(np.sin(n2*60),.2,1)*.12; c=mix(c,gc*(1-est)[...,None],garra)
    c=c*(.50+.50*np.clip(ao1*.55+ao2*.45,0,1)**.9)[...,None]; rug=.80-.10*quina+.08*sulco-.06*np.clip(rel-1,0,.6); rug=mix(rug[...,None],np.full((R,R,1),.42,'f4'),garra*.9)[...,0]; br=np.zeros((R,R),'f4')
    if v=='lend':                                                          # luz nas frestas entre as placas: forte perto do dorso, some na barriga e nas patas
        fres=np.clip(ss(-c1*80-c2*11,.35,1.05)*.75+ss(1-ao1,.38,.70)*.5,0,1); alto=ss(mz,1.0,4.0)*(1-ventre)*(1-garra)*(1-focinho*.35); al=ss(ruido(3.4,21,3)+.10*alto,.40,.60); s=np.clip(fres*alto*al*1.25,0,1); halo=np.clip(bl(s,7)*1.2,0,1); hue=np.clip((my+10.9)/21.8+.10*(n1-.5),0,1); lz=luz(hue); br=np.clip(s*.95+halo*.30,0,1); c=mix(c,lz*.55+.45,s*.95); c=mix(c,lz,halo*.42); rug=rug-.15*s; rug*=.88
    return np.clip(c,0,1),np.clip(rug,.1,.95),br
luz=lambda h:rampa(h,[(0,(58,206,220)),(.20,(150,236,236)),(.36,(250,232,176)),(.50,(255,208,116)),(.64,(250,184,176)),(.82,(196,140,240)),(1,(134,98,244))])       # turquesa -> dourado palido -> violeta
# ---------------------------------------------------------------- cristais (12 colunas; ver build/cristais.py)
FXp=150/1024; HL=int(R*FXp); 
def cristais(v):
    H=np.zeros((HL,R,3),'f4'); rug=np.full((HL,R),.20,'f4'); br=np.zeros((HL,R),'f4'); yy=(np.arange(HL)[::-1]+.5)/R; X=np.arange(R)/R; q0=np.asarray(Image.fromarray((QUA*255).astype('u1')).resize((1100,1100),Image.LANCZOS)).astype('f4')/255; ql=lum(q0); ql=ql/ql.mean()
    vb,vo,vt=.004,FXp*.76,FXp-.004; rg=np.random.default_rng(5); no=np.zeros((HL,R,3),'f4'); no[...,2]=1
    PAL={'quartzo':[(0,(108,88,72)),(.22,(156,138,121)),(.50,(200,186,172)),(.78,(230,221,212)),(1,(250,246,241))],'ambar':[(0,(96,48,14)),(.22,(170,92,22)),(.55,(226,146,44)),(1,(255,222,142))],'ametista':[(0,(52,30,68)),(.22,(98,62,136)),(.55,(148,106,192)),(1,(222,200,246))],'filhote':[(0,(128,112,96)),(.22,(178,166,152)),(.55,(214,208,200)),(1,(246,244,240))]}
    for k in range(12):
        for m in range(3):
            u0=k/12+.004; du=(1/12-.008)/3; a=int((u0+m*du)*R); b=int((u0+(m+1)*du)*R)+1; w=b-a; ox,oy=rg.integers(0,1100-w),rg.integers(0,1100-HL); t=ql[oy:oy+HL,ox:ox+w]; h=((yy-vb)/(vt-vb))[:,None]*np.ones((1,w)); h=np.clip(h,0,1); xb=np.linspace(0,1,w)[None]*np.ones((HL,1)); tm=(vo-vb)/(vt-vb); face=(.86,1.05,.95)[m]*rg.uniform(.95,1.05); ponta=h>tm
            val=.06+.60*h**.8+(t-1)*2.0; val=val*face+.07*(xb-.5); nev=ss(ruim(40+k,4,512)[:HL,(m*170)%300:(m*170)%300+w],.50,.68)*(1-h)*.30; val=val+nev
            val=np.where(ponta,val*.90+.16*(1+.25*(xb-.5)),val); ed=np.minimum(xb,1-xb)*w; ar=(1-ss(ed,1.5,5))*.20; val=val+ar*np.where(ponta,.0,1); val=val+(1-ss(abs(h-tm)*HL,1.5,5))*.18
            for _ in range(2):                                             # fraturas internas claras
                y0=rg.uniform(.15,.6); sl=rg.uniform(-.25,.25); val=val+(1-ss(abs(h-(y0+sl*(xb-.5)))*HL,.8,3.0))*.12*ss(ruim(70+k)[:HL,:w],.42,.6)
            base=1-ss(h,.02,.20); val=np.clip(val-.10*base,0,1.08)
            if v=='lend':                                                  # branco de luz por dentro, cor do prisma mudando ao longo do corpo e um pouco dentro de cada cristal
                z=[.0,.13,.36,.46,.66,.95][k//2]; hh=np.clip(z+(h-.45)*.20+.05*(t-1)*3+(m-1)*.035,0,1); l_=luz(hh); x_=np.clip(val,0,1.05); c=mix(l_**1.6*.42,l_*.96,np.clip(x_/.52,0,1)); c=mix(c,l_*.18+.82,ss(x_,.50,1.0)); g=np.clip(.16+.84*np.clip(x_,0,1)**1.25,0,1)*(.45+.55*ss(h,.0,.35)); br[:,a:b]=g; c=mix(c,C(120,112,120),base*.40)
            else: c=rampa(np.clip(val,0,1),PAL[v]); c=mix(c,C(92,70,52) if v!='ametista' else C(48,40,56),base*.55)
            H[:,a:b]=c; rug[:,a:b]=.16+.20*(1-np.clip(val,0,1))+.25*base; bx=np.where(xb<.5,-1,1)*(1-ss(ed,1,6))*.30; no[:,a:b,0]=bx; dx=np.gradient(t,axis=1)*1.1; dy=np.gradient(t,axis=0)*1.1; no[:,a:b,0]-=dx; no[:,a:b,1]+=dy
    no/=np.linalg.norm(no,axis=-1,keepdims=True); return H,rug,br,no
# ---------------------------------------------------------------- boca, dentes, lingua, olho, palpebra
def extras(c,rug,br,nor,v):
    F={'filhote':1.10,'lend':1.08}.get(v,1.0)
    for n,(x0,y0,x1,y1) in EX.items():
        a,b=int(x0*R)-3,int(x1*R)+3; t,u=int((1-y1)*R)-3,int((1-y0)*R)+3; h,w=u-t,b-a; yy,xx=np.mgrid[0:h,0:w]; X=np.clip(((xx-3)/(w-6)-.04)/.92,0,1); Yv=np.clip(((h-3-yy)/(h-6)-.04)/.92,0,1); nz=ruim(60,5)[:h,:w]; r_=np.full((h,w),.5); b_=np.zeros((h,w)); nn=None
        if n=='carne': cc=rampa(np.clip(.75-Yv*.75+.25*(nz-.5),0,1),[(0,(26,10,10)),(.5,(84,32,30)),(1,(136,66,58))]); r_[:]=.34; cc=cc*(1-.18*ss(np.sin(Yv*52),.4,1))[...,None]
        elif n=='ling': cc=rampa(np.clip(Yv*.0+.45+.6*(nz-.5)+.2*(1-Yv),0,1),[(0,(78,34,36)),(1,(170,96,92))]); r_[:]=.36
        elif n=='dente': cc=rampa(np.clip(Yv+.25*(nz-.5),0,1),[(0,(110,84,58)),(.35,(186,164,130)),(1,(232,222,200))]); r_[:]=.35
        elif n=='palp':
            ro=lum(ROC[200:200+h,300:300+w]); ro=ro/ro.mean(); cel=np.abs(np.sin(X*15+2.2*nz))*np.abs(np.sin(Yv*11+1.6*nz)); g=np.clip(.40+.75*(ro-1)+.55*(ss(cel,.10,.55)-.5)-.35*(1-ss(np.minimum(Yv,1-Yv),0,.14)),0,1)     # escaminhas, com a dobra escura na beira
            k={'ambar':((52,36,26),(120,92,66)),'ametista':((38,34,46),(92,84,102)),'lend':((110,108,116),(196,190,184)),'filhote':((88,74,62),(158,138,116))}.get(v,((46,34,25),(126,99,74))); cc=rampa(g,[(0,k[0]),(1,k[1])]); r_[:]=.72
        else:
            dx,dy=(X-.5)*2,(Yv-.5)*2; r=np.hypot(dx,dy); an=np.arctan2(dy,dx); iris={'ambar':((92,40,8),(236,150,40)),'ametista':((54,20,72),(196,130,232)),'lend':((40,150,150),(214,255,246)),'filhote':((92,46,16),(214,140,58))}.get(v,((52,22,12),(150,74,32))); fi=.5+.5*np.sin(an*31+3*np.sin(an*7)); ir=rampa(np.clip(.25+.6*ss(r,.62,.15)+.28*(fi-.5)*ss(r,.1,.4),0,1),[(0,iris[0]),(1,iris[1])]); cc=mix(np.broadcast_to(C(58,40,32),(h,w,3)),ir,1-ss(r,.66,.74)); cc=cc*(1-.75*(ss(r,.52,.66)*(1-ss(r,.70,.80))))[...,None]; pu=1-ss(np.hypot(dx/.15,dy/.44),.82,1.08); cc=cc*(1-pu*.97)[...,None]; br_=(1-ss(np.hypot(dx+.20,dy-.26),.06,.13)); cc=mix(cc,np.ones(3,'f4'),br_*.9); r_[:]=.12
            if v=='lend': b_=(1-ss(r,.62,.72))*(1-pu)*.8
        c[t:u,a:b]=np.clip(cc*F,0,1); rug[t:u,a:b]=r_; br[t:u,a:b]=b_; nor[t:u,a:b]=(0,0,1)
    return c,rug,br,nor
OC=np.array([.86,-9.66,4.13])
def normal_corpo(forca,det):
    n=NM[...,:3]*2-1; n[~D]=(0,0,1); h=(L*.7+ml*.35*np.clip(.15+focinho+.5*pata,0,1))*(1-garra)*det*2.2; dx=(np.roll(h,-1,1)-np.roll(h,1,1)); dy=(np.roll(h,-1,0)-np.roll(h,1,0)); o=np.stack([n[...,0]*forca-dx,n[...,1]*forca+dy,np.maximum(n[...,2],.15)],-1); ex=~(np.roll(D,1,0)&np.roll(D,-1,0)&np.roll(D,1,1)&np.roll(D,-1,1)); o[ex]=n[ex]; o/=np.linalg.norm(o,axis=-1,keepdims=True); return o
def fecha(c):
    im=c.copy(); w=D.copy(); q=np.where(D[...,None],c,0); ww=D.astype('f4')
    for r in (4,12,40,160):
        g=lambda x:cx(x,r); a=np.stack([g(q[...,k]) for k in range(q.shape[-1])],-1); b=g(ww); m=~w&(b>1e-3); im[m]=(a/(b[...,None]+1e-6))[m]; w|=m
    im[~w]=np.median(c[D],0); return im
def salva(a,n,t=1024): a=np.clip(a,0,1); a=a.reshape(t,R//t,t,R//t,-1).mean((1,3)); Image.fromarray((a.squeeze()*255+.5).astype('u1')).save(n,optimize=True); print(n,os.path.getsize(n)//1024,'KB',flush=True)
if __name__=='__main__':
    os.makedirs('tex',exist_ok=True)
    for v in sys.argv[1:] or ['quartzo','ambar','ametista','lend','filhote','normal']:
        if v=='normal':
            for n,a,b in(('adulto',1.0,1.0),('filhote',.62,.45)):
                o=fecha(normal_corpo(a,b)); o[-HL:]=cristais('quartzo')[3]; o=extras(np.zeros((R,R,3),'f4'),np.zeros((R,R)),np.zeros((R,R)),o,'quartzo')[3]; o=o.reshape(1024,2,1024,2,3).mean((1,3)); o/=np.linalg.norm(o,axis=-1,keepdims=True); Image.fromarray(((o*.5+.5)*255+.5).astype('u1')).save('tex/T_%s_normal.png'%n,optimize=True); print('normal',n)
            continue
        c,r,b=corpo(v); c=fecha(c); r=np.where(D,r,.75); b=b*D; k=cristais(v); c[-HL:],r[-HL:],b[-HL:]=k[0],k[1],k[2]; c,r,b,_=extras(c,r,b,np.zeros((R,R,3),'f4'),v); salva(c,'tex/T_%s_cor.png'%v)
        if v in('quartzo','lend','filhote'): z=np.zeros((R,R,3),'f4'); z[...,0]=1; z[...,1]=np.clip(r,.08,.95); salva(z,'tex/T_%s_rug.png'%v)
        if v=='lend': salva(np.repeat(b[...,None],3,-1),'tex/T_lend_brilho.png')
