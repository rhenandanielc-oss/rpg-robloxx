"""pinta as texturas do escorpiao no atlas. python build/t1_pinta.py [nomes]  -> tex/T_*.png (1024)"""
import numpy as np, sys, os
from PIL import Image, ImageFilter
R=2048; f=np.load('assado/campos.npz'); ID,P,N,W=f['ID'],f['P'],f['N'],f['W']; pc=list(f['pecas']); NM=np.load('assado/normal.npy').astype('f4'); MK=np.load('assado/mascara.npy').astype('f4'); ME=np.load('assado/meshy.npy').astype('f4'); D=ID>=0
is_=lambda *n:np.isin(ID,[pc.index(x) for x in n]); ss=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1)); lum=lambda c:c@np.array([.30,.59,.11],'f4'); mix=lambda a,b,t:a+(b-a)*t[...,None]
def cx(a,r):                                                                  # caixa por soma acumulada
    r=max(1,int(round(r)))
    for ax in(0,1):
        p=np.pad(a.astype('f8'),[(r+1,r) if k==ax else (0,0) for k in(0,1)],mode='edge'); s=np.cumsum(p,ax); n=a.shape[ax]; a=(np.take(s,np.arange(2*r+1,2*r+1+n),ax)-np.take(s,np.arange(0,n),ax))/(2*r+1)
    return a.astype('f4')
def bl(a,r,w=None):                                                         # borrao so dentro das ilhas
    w=D.astype('f4') if w is None else w*D
    g=lambda x:cx(cx(x,r),r*.7)
    return g(a*w)/(g(w)+1e-4)
T={n:(np.asarray(Image.open('tex/fonte/%s.png'%n).convert('RGB').resize((1024,1024),Image.LANCZOS)).astype('f4')/255) for n in('placa_a','placa_b','ferrugem_a')}
def tri(im,esc,off=0.):
    """projecao pelos 3 lados, no eixo do osso (Y = ao longo do osso = vertical da imagem)"""
    s=im.shape[0]; w=abs(N)**5; w/=w.sum(-1,keepdims=True)+1e-9; o=0
    pid=ID.astype('f4')*.37+off
    for k,(a,b) in enumerate(((2,1),(0,2),(0,1))):
        u=(P[...,a]/esc+pid)*s; v=(-P[...,b]/esc+pid*1.7+k*.31)*s; x0=np.floor(u).astype(int); y0=np.floor(v).astype(int); fx=(u-x0)[...,None]; fy=(v-y0)[...,None]; g=lambda y,x:im[y%s,x%s] if im.ndim==3 else im[y%s,x%s][...,None]
        o=o+w[...,k:k+1]*((g(y0,x0)*(1-fx)+g(y0,x0+1)*fx)*(1-fy)+(g(y0+1,x0)*(1-fx)+g(y0+1,x0+1)*fx)*fy)
    return o if im.ndim==3 else o[...,0]
def ruido(esc,seed,oit=4):
    rg=np.random.default_rng(seed); im=0; a=1; tot=0
    for i in range(oit): n=4*2**i; q=rg.random((n,n)).astype('f4'); q=np.pad(q,((0,1),(0,1)),mode='wrap'); im=im+a*np.asarray(Image.fromarray(q).resize((512+512//n,512+512//n),Image.BICUBIC))[:512,:512]; tot+=a; a*=.55
    return tri(im/tot,esc)
# ------------------------------------------------ mascaras
c1=(MK[...,0]-.5)/20; c2=(MK[...,1]-.5)/6; AO=np.clip(MK[...,2],0,1); ml=lum(ME[...,:3]); meio=is_('Corpo','Cauda1','Cauda2','Cauda3','Cauda4','Cauda5','Ferrao','Mao','Dedo','Antebraco','Braco','Quadril','Coxa','Canela','Pe','Quelicera')
n1,n2,n3=ruido(5,1),ruido(1.6,2),ruido(11,3)
sat=ME[...,:3].max(-1)-ME[...,:3].min(-1); dente=ss(bl(((ME[...,2]>ME[...,0]*.86)&(ml>.22)).astype('f4'),3),.45,.75)*is_('Mao','Dedo')
quina=ss(c1*60+c2*9+.12*(n2-.5)*2,.42,.95)                                  # quinas vivas
borda=ss(bl(ml,9),.23,.40)                                                    # perto das bordas das placas (lido da textura do Meshy)
sulco=ss(-c1*60-c2*8,.25,.95); fundo=ss(1-bl(AO,2),.25,.70)
sul=np.clip(sulco*.75+fundo*.65,0,1)*(1-.8*is_('Chifre'))
# membrana: junta, encaixes das pernas (lado de baixo do corpo)
wz=W[...,2]; wx=W[...,0]; wy=W[...,1]; corpo=is_('Corpo'); memb=(is_('Bola','BolaP')).astype('f4'); lado=corpo*ss(wx,1.75,2.25)*ss(-wz,-3.35,-2.95)*ss(wy,-4.2,-3.7); ventre=corpo*ss(-N[...,2],.35,.8)*ss(-wz,-2.4,-1.7); mb2=np.clip(memb+lado*.85+ventre*.55,0,1)
pt=is_('Pe')*ss(P[...,1],1.6,3.4); L_={'Ferrao':4.6}; ft=np.where(is_('Ferrao'),P[...,1]/4.6,0)
# olho: bola ambar embaixo da sobrancelha
_a,_e=np.radians(18),np.radians(8); oc=np.array([1.13,-4.57,3.86]); rgt=np.array([np.cos(_a),np.sin(_a),0]); dd=np.array([np.sin(_a)*np.cos(_e),-np.cos(_a)*np.cos(_e),np.sin(_e)]); up_=np.cross(dd,rgt); up_=up_ if up_[2]>0 else -up_
oa,ob_=(W-oc)@rgt,(W-oc)@up_; olho_d=np.where(corpo&(abs((W-oc)@dd)<.7)&(wy<-3.4),np.hypot(oa/1.12,ob_),9.)
if __name__=='__main__' and 'olho' in sys.argv:
    e=is_('Corpo')&(wy<-3.6)&(wz>2.5)&(wz<4.4)&(ME[...,0]>.55)&(ME[...,2]<.25); print(e.sum(),np.median(W[e],0),W[e].min(0),W[e].max(0)); sys.exit()
rt={n:tri(im,e,o) for n,im,e,o in(('a',T['placa_a'],4.2,0),('b',T['placa_b'],5.0,.4),('r',T['ferrugem_a'],3.6,.2))}
rt['f']=tri(T['placa_b'],2.3,.7); placa=mix(rt['a'],rt['b'],ss(n1,.40,.60)); placa=np.where(is_('Ferrao','Quelicera')[...,None],rt['f'],placa); pl=lum(placa); ph=pl-bl(pl,14); crista=ss((placa[...,0]-placa[...,2]),.12,.42)*(1-.7*is_('Chifre'))     # rachadura/ferrugem dentro da placa
C=lambda *v:np.array(v,'f4')/255
def rampa(x,pts):
    xs=[p[0] for p in pts]; return np.stack([np.interp(x,xs,[p[1][k]/255 for p in pts]) for k in range(3)],-1).astype('f4')
def pinta(v):
    base=placa/ (np.median(pl[D])+1e-6)                                      # textura de placa relativa
    gris=np.clip(pl/np.median(pl[D]),0,3); fer=rt['r']; fl=lum(fer); fr=fl/np.median(fl[D]); br=np.zeros((R,R),'f4')
    m=np.clip(quina*.85+borda*(.30+.9*ss(n2+.25*n1,.55,.85))+crista*.25,0,1); m=m*(1-sul*.7); m=np.where(is_('Pe','Quelicera'),np.clip(m*.45+crista*.35+quina*.2,0,1),m); hz=np.clip(P[...,2],0,1); ch=is_('Chifre'); m=np.where(ch,.10+.75*ss(hz,.35,.95),m)
    if v=='bronze':
        c=C(47,35,30)*(.38+.62*gris[...,None])*(1+.35*(n3[...,None]-.5)); c=mix(c,placa*C(300,285,275),crista*.75)
        f_=fer*C(262,232,205); f_=mix(f_,C(214,124,58)*fr[...,None],quina*.55); c=mix(c,f_,m); c=mix(c,C(20,13,10),sul*.80); po=ss(sul,.15,.5)*(1-ss(sul,.5,.9))*ss(N[...,2],-.2,.6)*.35; c=mix(c,C(150,105,62),po*ss(n2,.4,.65)); mem=(C(46,32,27),C(96,66,48)); den=(C(168,160,146),C(74,60,48)); ol=((255,176,40),(214,84,10)); fe=((66,17,13),(128,34,16),(226,96,26)); pe=C(178,128,78)
    elif v=='obsidiana':
        c=C(27,27,32)*(.45+.62*gris[...,None])*(1+.3*(n3[...,None]-.5)); c=mix(c,C(66,68,82)*gris[...,None],crista*.45); f_=rampa(fr,[(.4,(44,44,54)),(1,(92,94,110)),(1.7,(158,162,182))]); c=mix(c,f_,m*.88); c=mix(c,C(8,8,11),sul*.85); c=mix(c,C(58,44,70),ss(n1,.55,.72)[...]*.22*(1-m)); mem=(C(24,22,26),C(58,54,62)); den=(C(176,174,176),C(70,66,74)); ol=((255,150,60),(196,48,16)); fe=((26,18,34),(66,34,84),(150,92,190)); pe=C(120,112,112)
    elif v=='areia':
        est=ss(np.sin((P[...,1]*2.2+n1*9+n2*2)),-.6,.9); c=mix(C(112,76,46)*np.ones((R,R,1),'f4'),C(158,116,72)*np.ones((R,R,1),'f4'),np.clip(est*.6+.5*(n3-.3),0,1))*(.30+.72*gris[...,None]); c=mix(c,C(70,42,26),crista*.75); f_=rampa(fr,[(.4,(140,94,54)),(1,(206,160,102)),(1.7,(246,216,164))]); c=mix(c,f_,m*.92); c=mix(c,C(38,23,15),sul*.88); mem=(C(58,38,27),C(128,92,64)); den=(C(206,196,174),C(110,86,62)); ol=((255,186,60),(200,84,16)); fe=((92,44,24),(150,70,30),(224,130,50)); pe=C(216,176,118)
    elif v=='lend':
        c=C(17,17,23)*(.45+.62*gris[...,None])*(1+.3*(n3[...,None]-.5)); f_=rampa(fr,[(.4,(36,38,50)),(1,(84,92,112)),(1.7,(170,186,206))]); c=mix(c,f_,m*.80); c=mix(c,C(5,6,9),sul*.8); mem=(C(16,17,22),C(44,48,58)); den=(C(188,204,206),C(58,72,80)); ol=((196,255,120),(60,200,90)); fe=((14,18,26),(20,60,50),(70,170,110)); pe=C(96,110,120)
    elif v=='filhote':
        c=C(166,116,74)*(.60+.42*gris[...,None])*(1+.35*(n3[...,None]-.5))
        esc=np.clip(ss(N[...,2],.0,.75)*is_('Corpo','Cauda1','Cauda2','Cauda3','Cauda4','Cauda5')*.75+.55*is_('Mao','Dedo','Braco','Antebraco')*ss(n1,.42,.62)+.45*is_('Coxa','Canela')*ss(n1,.45,.62)+.35*ss(n2,.55,.75),0,1)*(1-quina*.8)*(1-borda*.75)   # manchas escuras no meio das placas
        esc=np.maximum(esc,np.where(is_('Mao'),ss(P[...,1],5.8,9.6),np.where(is_('Dedo'),ss(P[...,1],2.6,4.9),0))*.92); c=mix(c,C(70,43,30)*(.45+.60*gris[...,None]),esc*.86)
        c=mix(c,C(104,58,34),crista*.45); f_=fer*C(330,275,215); f_=mix(f_,C(226,176,116)*fr[...,None],.55*np.ones((R,R),'f4')); c=mix(c,f_,m*.72); c=mix(c,C(44,26,18),sul*.80); mem=(C(120,82,60),C(170,124,92)); den=(C(214,206,190),C(140,112,88)); ol=((255,186,50),(214,96,14)); fe=((120,44,24),(176,72,30),(232,128,48)); pe=C(210,164,112)
    # membranas (juntas e encaixes)
    mc=mix(np.broadcast_to(mem[0],c.shape),np.broadcast_to(mem[1],c.shape),np.clip(.25+.55*ss(c2,-.01,.06)+.5*(n2-.5),0,1))*(.75+.25*gris[...,None]); mc=mix(mc,mem[0]*.35,sul*.8); c=mix(c,mc,np.clip(mb2*(1-quina*.5*(1-memb)),0,1))
    # ferrao: vermelho-brasa por dentro, rachado, ponta escura
    if v!='x':
        F=is_('Ferrao'); g=ss(ft,.16,.42)*(1-ss(ft,.80,.97)); a=np.array(fe[0],'f4')/255; b=np.array(fe[1],'f4')/255; q=np.array(fe[2],'f4')/255; fc=mix(np.broadcast_to(a,c.shape),np.broadcast_to(b,c.shape),g)*(.55+.45*gris[...,None]); fc=fc*(.55+.5*ss(n2,.3,.7))[...,None]; vei=ss(crista*.9+.35*n2,.35,.75); fc=mix(fc,np.broadcast_to(q,c.shape)*1.05,vei*g*.95); fc=mix(fc,a*.45,ss(ft,.80,.99)*(1-vei*.4)); c=np.where(F[...,None],mix(c,fc,ss(ft,.06,.26)),c)
    # pontas dos pes com areia, dentes, olhos
    c=mix(c,pe*(.7+.3*gris[...,None]),pt*.55*ss(n2+.25*pt,.45,.7)); d1=mix(np.broadcast_to(den[1],c.shape),np.broadcast_to(den[0],c.shape),ss(c2+.03*(n2-.5),.0,.055))*(.8+.2*gris[...,None]); c=mix(c,d1,dente)
    rug=.46+.10*(1-np.clip(gris,0,1.4))+.26*m+.22*sul; rug=mix(rug[...,None],np.full_like(rug,.80)[...,None],mb2*.8)[...,0]; rug=rug*(1-dente)+.42*dente; rug=np.where(is_('Ferrao'),rug*.8,rug)
    if v in('obsidiana','lend'): rug=rug*.72
    if v=='lend':                                                          # veios de cristal/veneno correndo pelas placas ate o ferrao
        ris=lambda q,l:1-ss(abs(q-.5),l*.30,l)
        q1=ruido(7.5,31,4)+.05*(n2-.5); L1=ris(q1,.013); perto=np.clip(bl(L1,26)*4.5,0,1); L2=ris(ruido(3.0,17,3),.013)*ss(perto,.25,.7)*.8
        dorso=(is_('Corpo','Cauda1','Cauda2','Cauda3','Cauda4','Cauda5')*ss(N[...,2],.1,.5)).astype('f4'); q3=ruido(1.3,41,3); esp=ris(.5+(abs(wx)-np.clip(.9*(q3-.42),.03,.5))*.05,.0040)*dorso*ss(ruido(3.2,43,2),.30,.5)
        s=np.clip(np.maximum(np.maximum(L1,L2),esp),0,1)*(1-mb2)*(1-dente)*(1-ch)*(1-.0*sul); s=np.where(is_('Ferrao'),0,s)
        halo=np.clip(bl(s,7)*1.3,0,1); br=np.clip(s+.35*halo,0,1); hc=ss(hz,.05,.8)*ch; br=np.where(is_('Ferrao'),ss(ft,.22,.55)*(.45+.55*ss(n2+.4*crista,.40,.75))*(1-.6*ss(ft,.9,1.0)),br); br=np.maximum(br,hc*.55)
        crv=rampa(np.clip(s*.85+halo*.45,0,1),[(0,(14,84,74)),(.45,(60,214,150)),(1,(216,255,196))]); c=mix(c,crv,np.clip(s+halo*.40,0,1)); c=mix(c,rampa(hz,[(.0,(16,40,44)),(.45,(40,150,120)),(1,(190,255,214))]),ch*.92); rug=rug*(1-s*.6); rug=np.where(ch,.18,rug)
        if True: g=ss(ft,.25,.6)*(1-ss(ft,.9,1.0)); c=np.where(is_('Ferrao')[...,None],mix(c,rampa(n2,[(.3,(28,120,84)),(.55,(96,232,140)),(.75,(220,255,180))]),g*.75),c)
    e=(1-ss(olho_d,.30,.34))*ss((N*(BC@dd)).sum(-1),.35,.6) if OLHO is None else OLHO; k=np.array(ol[0],'f4')/255; k2=np.array(ol[1],'f4')/255; ec=mix(np.broadcast_to(k2,c.shape),np.broadcast_to(k,c.shape),EI); ec=ec*(1-EP[...,None]*.96); c=mix(c,ec,e); rug=rug*(1-e)+.3*e
    if v=='lend': br=np.maximum(br,e*(1-EP)*.9)
    # sombra de contato e acabamento
    c=c*(.62+.38*AO[...,None]); c=np.clip(c,0,1); return c,np.clip(rug,.1,.95),br
import json as _j; _q=[np.array(x) for x in _j.load(open('build/esqueleto.json'))['Corpo']]; _y=(_q[1]-_q[0])/np.linalg.norm(_q[1]-_q[0]); _z=_q[2]-_y*(_q[2]@_y); _z/=np.linalg.norm(_z); BC=np.stack([np.cross(_z,_y),_y,_z]); OLHO=None; _t=np.arctan2(ob_,oa); EI=np.clip(ss(-olho_d,-.27,-.10)*.9+.18*np.sin(_t*23)+.1*np.sin(_t*41+2),0,1); EP=np.maximum((1-ss(np.hypot(oa/.050,ob_/.20),.8,1.15)),ss(olho_d,.225,.275)).astype('f4')
def fecha(c,cor=(0,0,0)):                                                    # espalha a cor para fora das ilhas
    im=c.copy(); w=D.copy(); q=np.where(D[...,None],c,0); ww=D.astype('f4')
    for r in (4,12,40,160):
        g=lambda x:cx(x,r); a=np.stack([g(q[...,k]) for k in range(3)],-1); b=g(ww); m=~w&(b>1e-3); im[m]=(a/(b[...,None]+1e-6))[m]; w|=m
    im[~w]=np.median(c[D],0); return im
def salva(a,n,t=1024,modo='RGB'): Image.fromarray((np.clip(a,0,1)*255+.5).astype('u1')).resize((t,t),Image.LANCZOS if modo=='RGB' else Image.BOX).save(n,optimize=True); print(n,os.path.getsize(n)//1024,'KB',flush=True)
def normal(forca=1.0,det=1.0):
    n=NM[...,:3]*2-1; n[~D]=(0,0,1); n=np.where(is_('Chifre')[...,None],n*np.array([.3,.3,1.]),n); n=mix(n,np.broadcast_to(np.array([0,0,1.],'f4'),n.shape),(1-ss(olho_d,.26,.36))*.8); h=lum(rt['a'])*.5+pl*.5; h=np.where(is_('Bola','BolaP','Chifre'),h*.3,h)*36*.030*det; dx=(np.roll(h,-1,1)-np.roll(h,1,1))/2*(R/1024*1.0)/ (R/2048); dy=(np.roll(h,-1,0)-np.roll(h,1,0))/2*2; o=np.stack([n[...,0]*forca-dx*1.0,n[...,1]*forca+dy*1.0,np.maximum(n[...,2],.15)],-1); o=o*(1-dente[...,None])+n*dente[...,None]; 
    ex=~(np.roll(D,1,0)&np.roll(D,-1,0)&np.roll(D,1,1)&np.roll(D,-1,1)); o[ex]=n[ex]; o/=np.linalg.norm(o,axis=-1,keepdims=True); o=o.reshape(R//2,2,R//2,2,3).mean((1,3)); o/=np.linalg.norm(o,axis=-1,keepdims=True); return o*.5+.5
if __name__=='__main__':
    os.makedirs('tex',exist_ok=True); q=sys.argv[1:] or ['bronze','obsidiana','areia','lend','filhote','normal']
    for v in q:
        if v=='normal':
            for n,a,b in(('adulto',1.0,1.0),('filhote',.70,.45)): Image.fromarray((normal(a,b)*255+.5).astype('u1')).save('tex/T_%s_normal.png'%n,optimize=True)
            continue
        c,r,b=pinta(v); salva(fecha(c),'tex/T_%s_cor.png'%v)
        if v in('bronze','filhote','lend'): z=np.zeros((R,R,3),'f4'); z[...,0]=1; z[...,1]=np.where(D,r,.6); salva(z,'tex/T_%s_rug.png'%v,1024,'B')
        if v=='lend': salva(np.repeat((b*D)[...,None],3,-1),'tex/T_lend_brilho.png')
