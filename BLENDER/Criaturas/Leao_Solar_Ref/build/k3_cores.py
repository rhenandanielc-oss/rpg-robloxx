"""Cores do Leao Solar (Dourado Solar = a aprovada; Bronze Selvagem; Areia Clara) e a pele lendaria de LUZ, mais as versoes do filhote (sem juba).
python build/k3_cores.py [so nome] -> export/tex/T_{dourado,bronze,areia,lend}[_filhote]_cor.png, T_lend[_filhote]_brilho.png, T_filhote_normal.png, T_filhote_rug.png. Tudo por script, na mesma UV."""
import numpy as np, os, sys
from PIL import Image, ImageFilter
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); S=B+'/export/tex/'; os.makedirs(S,exist_ok=True); N=2048; TX=B+'/e4b/tex/Leao_Solar_E4b_%s_2048.png'
im_=lambda k:np.asarray(Image.open(TX%k).convert('RGB'),'f')/255
A=im_('cor'); Ma=np.load(B+'/export/clipes/mapa_adulto.npz'); Pr=np.load(B+'/export/clipes/idade_PreAdulto.npz'); Fi=np.load(B+'/export/clipes/filhote_base.npz'); n=len(Ma['co'])
su=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def bl(a,s):
    """borrado em numero real (3 medias seguidas)"""
    r=max(int(round(s*.98)),1); w=2*r+1; o=a.astype('f8')
    for ax in(0,1):
        for _ in range(3):
            q=np.concatenate([np.repeat(np.take(o,[0],ax),r+1,ax),o,np.repeat(np.take(o,[-1],ax),r,ax)],ax).cumsum(ax); o=(np.take(q,np.arange(w,q.shape[ax]),ax)-np.take(q,np.arange(0,q.shape[ax]-w),ax))/w
    return o.astype('f')
def raster(uv,v,campos):
    """leva valores dos vertices para a textura"""
    F=np.concatenate([c.reshape(len(c),-1) for c in campos],1).astype('f'); O=np.zeros((N,N,F.shape[1]),'f'); ok=np.zeros((N,N),bool)
    for u3,t in zip(uv,v):
        a,b,c=[(u[0]*N,(1-u[1])*N) for u in u3]; x0,x1=max(int(min(a[0],b[0],c[0]))-1,0),min(int(max(a[0],b[0],c[0]))+2,N); y0,y1=max(int(min(a[1],b[1],c[1]))-1,0),min(int(max(a[1],b[1],c[1]))+2,N)
        if x1<=x0 or y1<=y0: continue
        d=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
        if abs(d)<1e-9: continue
        X,Y=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5); p=((b[1]-c[1])*(X-c[0])+(c[0]-b[0])*(Y-c[1]))/d; q=((c[1]-a[1])*(X-c[0])+(a[0]-c[0])*(Y-c[1]))/d; r=1-p-q; m=(p>-.04)&(q>-.04)&(r>-.04)
        if m.any(): O[y0:y1,x0:x1][m]=np.stack([p,q,r],-1)[m]@F[t]; ok[y0:y1,x0:x1][m]=True
    return O,ok
cache=B+'/export/clipes/raster.npz'
if os.path.exists(cache) and os.path.getmtime(cache)>max(os.path.getmtime(B+'/export/clipes/'+f) for f in('mapa_adulto.npz','idade_PreAdulto.npz','filhote_base.npz')): z=np.load(cache); O,ok=z['O'],z['ok']
else:
    alt=Pr['alt']/np.maximum(np.percentile(Pr['alt'][Pr['M']>.8],90),1e-3)
    O,ok=raster(Ma['uv'],Ma['v'],[Ma['co'],Ma['no'],Ma['ao'][:,None],Pr['M'][:n,None],Pr['rosto'][:n,None],Pr['rab'][:n,None],Fi['co'][:n],Fi['no'][:n],Fi['M'][:n,None],Pr['vis'][:n,None].astype('f'),alt[:,None]]); np.savez(cache,O=O,ok=ok)
P,No,AO,Mj,Ro,Rb,Pf,Nf,Mf,Vi,Al=O[...,0:3],O[...,3:6],O[...,6],O[...,7],O[...,8],O[...,9],O[...,10:13],O[...,13:16],O[...,16],O[...,17],O[...,18]
x,y,h=P[...,0],P[...,1],P[...,2]; f=-y                                         # f cresce para a cabeca
L_=np.array([.299,.587,.114],'f')
SO=np.asarray(Image.open(B+'/export/clipes/ao_adulto.png').convert('L').resize((N,N),Image.BICUBIC),'f')/255          # sombra real entre as mechas
def ramp(l,pts,co): co=np.array(co,'f')/255; return np.stack([np.interp(l,pts,co[:,i]) for i in range(3)],-1)
def grava(cor,nome,lado=1024,cinza=False):
    im=cor.astype('f').copy(); o=ok.copy()
    if im.ndim==2: im=np.repeat(im[...,None],3,-1)
    im[~o]=0
    for _ in range(12):
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)): s=np.roll(im,(dy,dx),(0,1)); so=np.roll(o,(dy,dx),(0,1)); k=so&~o; im[k]=s[k]; o=o|k
    if not cinza: im[~o]=im[ok].mean(0)
    Image.fromarray((np.clip(im,0,1)*255+.5).astype('u1')).resize((lado,lado),Image.LANCZOS).save(S+nome,optimize=True); print(nome,os.path.getsize(S+nome)//1024,'KB')
# ------------------------------------------------------------------ zonas
sat=(A.max(-1)-A.min(-1))/np.maximum(A.max(-1),.02); Lu=A@L_; R,G,Bz=A[...,0],A[...,1],A[...,2]
satb=bl(sat*ok,3)/np.maximum(bl(ok.astype('f'),3),.05)
juba=su(satb,.66,.80)*np.maximum(su(Mj,.05,.45),su(Rb,.4,.8)*su(-f,13.6,15.0)); juba=np.maximum(juba,su(Mj,.8,1)*su(satb,.52,.68))
olho=np.zeros((N,N),'f')
for ex_ in(.65,-1.11): olho=np.maximum(olho,(1-su(np.sqrt(((x-ex_)/.42)**2+((h-14.28)/.27)**2),.8,1.15))*su(f,13.4,13.8))
nariz=su(f,15.0,15.3)*su(h,12.85,13.0)*(1-su(np.abs(x+.18),.55,.75))*(1-su(Lu,.36,.5))
boca=np.maximum(1-Vi,su(R-G,.14,.22)*su(Bz-R*.45,0,.06)*(1-su(Lu,.42,.55))*(f>11.5)*(h<13.0)); boca[~ok]=0; boca=bl(boca,1.5)
garra=su(Lu,.60,.72)*(1-su(sat,.24,.36))*(1-su(h,.45,.9))
fixo=np.clip(np.maximum.reduce([olho,nariz,boca,garra*.8]),0,1); fixo=np.clip(bl(fixo,1.2),0,1)
def _esc(q,ny):
    r=lambda k,s,fa:np.sin(q[...,0]*k+fa)*np.sin(q[...,1]*k*1.13+s)*np.sin(q[...,2]*k*.93+fa*2); return np.clip(.52+.46*ny+.10*(r(1.1,.3,.7)+r(2.3,1.9,2.2)),0,1),r
# o tom do pelo novo vem do proprio corpo aprovado (medido por altura/inclinacao)
_m=ok&(Mf<.02)&(Ro<.05)&(Rb<.05)&(y>0)&(y<6.5)&(h>6.0)&(sat<.72); _e=_esc(Pf,Nf[...,2])[0][_m]; _c=A[_m]; TOM=[]
for a_,b_ in((.0,.16),(.16,.34),(.34,.52),(.52,.70),(.70,.86),(.86,1.01)):
    k_=(_e>=a_)&(_e<b_); TOM.append(np.median(_c[k_],0)*255 if k_.sum()>300 else None)
print("TOM",[None if t is None else t.round().tolist() for t in TOM]); _pd=[(236,206,158),(228,190,138),(210,165,108),(196,144,88),(178,126,74),(160,110,62)]; TOM=[_pd[i] if t is None else tuple(.8*np.array(t)+.2*np.array(_pd[i])) for i,t in enumerate(TOM)]
def pelagem(q,ny):
    """cor do pelo do filhote pela posicao no corpo: dorso castanho, lados areia, barriga e garganta creme, pintas leves"""
    esc,r=_esc(q,ny); c=ramp(esc,[.08,.25,.43,.61,.78,.93],TOM); pin=np.clip(r(5.2,.9,1.7)*2.2-.75,0,1); return c*(1-.10*pin)[...,None]
def cor_filhote():
    """a pele do corpo no lugar da juba (e o tufo da cauda menor continua escuro)"""
    c=pelagem(Pf,Nf[...,2])
    li=Lu/np.maximum(bl(Lu*ok,7)/np.maximum(bl(ok.astype('f'),7),.05),.04); pelo=np.clip(li,.6,1.45)**.32
    c=c*pelo[...,None]; k=np.clip(su(Mf,.10,.75),0,1)*(1-olho); k=np.maximum(k,su(satb,.62,.76)*su(Mf,.02,.12)); k=np.maximum(k,su(satb,.66,.8)*(1-su(-f,10,12))*(1-Ro)*(1-boca)*(f>2)); k=bl(k,2.5)*ok; k=k[...,None]
    am=A*(1-k)+c*k
    # nariz alaranjado do adulto fica mais claro e o rosto mais limpo
    n_=(su(satb,.55,.7)*Ro*(1-fixo))[...,None]*.55; g_=(am@L_)[...,None]*np.array([1.32,1.0,.62],'f'); am=am*(1-n_)+np.clip(g_,0,1)*n_; t_=(su(-f,13.0,14.6)*su(Rb,.4,.8))[...,None]; return am*(1-t_)+np.clip((am@L_)[...,None]*np.array([1.25,.80,.46],'f'),0,1)*t_
Af=cor_filhote()
def zonas(X,filhote):
    l=X@L_; j=juba*((1-su(Mf,.02,.3)) if filhote else 1); return l,j
def pinta(X,filhote,corpo,crina,barriga=None):
    l,j=zonas(X,filhote); c=ramp(l,*corpo); m=ramp(l,*crina); k=j[...,None]; r=c*(1-k)+m*k; ir=olho*np.maximum(su(sat,.62,.78)*su(l,.22,.34),0); ir=np.maximum(ir*(1-su(np.minimum(np.sqrt(((x-.65)/.24)**2+((h-14.28)/.24)**2),np.sqrt(((x+1.11)/.24)**2+((h-14.28)/.24)**2)),.85,1.2)),np.maximum.reduce([nariz,boca,garra*.8])); fx=bl(np.clip(ir,0,1),1.0)[...,None]; return r*(1-fx)+X*fx
# ------------------------------------------------------------------ Bronze Selvagem: corpo de bronze escuro, juba quase preta com pontas de mogno
def bronze(X,fi):
    c=pinta(X,fi,([0,.18,.36,.52,.66,.80,1],[(14,8,5),(44,25,14),(84,50,27),(122,76,42),(158,106,62),(190,140,92),(222,184,140)]),([0,.16,.30,.42,.55,.70,1],[(6,4,4),(20,11,9),(40,20,13),(66,31,17),(100,48,24),(140,74,36),(176,110,60)]))
    return c
# ------------------------------------------------------------------ Areia Clara: corpo de areia, juba palha com base castanho-acinzentada
def areia(X,fi):
    return pinta(X,fi,([0,.18,.36,.52,.66,.80,1],[(40,29,20),(100,76,50),(158,126,88),(196,164,120),(217,188,145),(232,209,172),(246,232,206)]),([0,.16,.30,.42,.55,.70,1],[(34,22,15),(72,49,32),(112,80,52),(150,113,74),(190,151,101),(218,184,132),(240,217,172)]))
# ------------------------------------------------------------------ Lendaria (Luz): pelo escuro de brasa apagada, linhas finas de ouro do rosto a cauda, juba acesa por dentro
def cr(pts,k=26):
    p=np.array(pts,float); p=np.vstack([2*p[0]-p[1],p,2*p[-1]-p[-2]]); o=[]
    for i in range(1,len(p)-2):
        t=np.linspace(0,1,k,endpoint=False)[:,None]; a,b,c,d=p[i-1:i+3]; o.append(.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3))
    return np.vstack(o+[p[-2][None]])
# linhas do lado esquerdo e direito (x, y, z no Blender; z livre: cada ponto cola na pele). (pontos, largura no meio)
def linhas(fi=False):
    LN=[]
    if fi:
        for s in(1,-1): LN+=[([(s*.55,-12.9,15.75),(s*1.0,-11.6,15.0),(s*1.5,-9.6,13.4),(s*1.9,-7.2,12.5),(s*1.5,-4.4,12.2)],.068),([(s*1.75,-12.4,14.3),(s*1.95,-11.2,12.9),(s*2.4,-9.0,11.3),(s*2.8,-6.6,10.7),(s*2.95,-4.3,10.4)],.07),([(s*1.2,-10.9,11.4),(s*1.9,-9.4,9.6),(s*2.6,-7.4,8.6),(s*2.9,-4.8,8.5),(s*3.0,-3.6,8.4)],.055)]
    for s in(1,-1):
        X=lambda v:s*v
        LN+=[([(X(1.3),-4.6,12.3),(X(1.5),-2.2,11.6),(X(1.35),.5,11.3),(X(1.45),3.2,11.4),(X(1.1),5.6,11.2),(X(.5),7.0,10.2)],.068),            # dorso
             ([(X(2.9),-4.4,10.4),(X(3.0),-2.2,9.6),(X(2.9),.2,10.0),(X(2.6),2.6,9.5),(X(2.9),4.6,9.9),(X(2.8),6.6,9.0),(X(2.2),7.9,7.6)],.078),     # flanco principal
             ([(X(3.0),-3.6,8.4),(X(3.0),-1.6,7.7),(X(2.7),.8,8.2),(X(2.2),2.6,7.7)],.045),                                                       # flanco de baixo
             ([(X(2.9),-1.0,9.7),(X(2.9),.2,8.9),(X(2.8),1.6,8.8),(X(2.6),2.4,9.2)],.045),                                                       # ramo
             ([(X(1.4),1.2,11.2),(X(1.9),2.6,10.6),(X(2.3),3.6,10.7)],.045),
             # rosto (centro em x -0.18): testa -> juba; canto de dentro do olho -> focinho; canto de fora do olho -> juba
             ([(-.18+s*.10,-14.4,14.55),(-.18+s*.13,-14.0,15.0),(-.18+s*.24,-13.6,15.45),(-.18+s*.42,-13.2,15.85)],.040),
             ([(-.18+s*.42,-14.4,14.05),(-.18+s*.46,-14.7,13.72),(-.18+s*.58,-14.85,13.35),(-.18+s*.66,-14.95,13.05)],.038),
             ([(-.18+s*1.22,-13.95,14.22),(-.18+s*1.45,-13.5,14.12),(-.18+s*1.62,-13.0,14.2),(-.18+s*1.8,-12.6,14.4)],.040),
             ([(-.18+s*1.16,-13.95,13.7),(-.18+s*1.36,-13.6,13.35),(-.18+s*1.52,-13.2,13.05)],.032)]
    # pernas da frente
    for s,a in((1,((1.95,-8.6,6.6),(2.35,-7.9,5.2),(2.2,-8.3,3.6),(2.3,-8.6,2.2),(2.2,-9.6,1.4))),(-1,((-1.95,-8.6,6.6),(-2.3,-7.9,5.2),(-2.1,-8.2,3.6),(-2.2,-8.6,2.2),(-2.2,-9.6,1.4)))): LN+=[(list(a),.062)]
    LN+=[([(2.6,5.8,9.0),(2.9,4.6,7.6),(3.0,4.3,6.0),(3.2,5.2,4.6),(3.1,5.1,3.2),(3.0,4.3,1.8),(3.0,3.4,1.1)],.066),([(-2.4,6.6,8.8),(-2.2,6.6,7.0),(-1.8,7.4,5.6),(-1.5,9.0,4.4),(-1.7,8.9,2.8),(-1.8,8.2,1.4)],.066),
         ([(2.9,3.4,8.6),(2.9,3.2,7.4),(2.7,3.3,6.4)],.045),([(-2.6,4.4,8.8),(-2.4,4.6,7.4),(-2.0,5.4,6.0)],.045),
         ([(.3,7.2,9.6),(.95,8.4,8.2),(1.2,10.0,6.3),(1.3,12.2,5.2),(1.35,14.2,4.8),(1.4,15.4,4.6)],.066)]
    return LN
def campo_linhas(PP,OK,fi=False):
    q=PP[OK]; amos=q[::9]; out=np.zeros(len(q),'f'); ce=np.floor(q/.6).astype('i4'); ch=(ce[:,0]+64)*65536+(ce[:,1]+64)*256+(ce[:,2]+64); ordem=np.argsort(ch,kind='stable'); chs=ch[ordem]
    for pts,larg in linhas(fi):
        c=cr(pts)
        def cola(c): return np.vstack([amos[((c[i:i+40,None,:]-amos[None])**2).sum(-1).argmin(1)] for i in range(0,len(c),40)])
        def lisa(c,v):
            for _ in range(v): c=np.vstack([c[:1],(c[:-2]+2*c[1:-1]+c[2:])/4,c[-1:]])
            return c
        c=lisa(cola(lisa(cola(c),14)),7)
        # reamostra e afina as pontas
        sg=np.linalg.norm(np.diff(c,axis=0),axis=1); ac=np.r_[0,np.cumsum(sg)]; m=max(int(ac[-1]/.05),8); t=np.linspace(0,ac[-1],m); c=np.stack([np.interp(t,ac,c[:,i]) for i in range(3)],1); u=t/ac[-1]; pt_=su(u,0,.12)*(1-su(u,.80,1.0))*.9+.1; lg=larg*(.25+.75*np.sin(np.pi*np.clip(u*.96+.02,0,1))**.6)*(1+.15*np.sin(u*17)); 
        for cel in {tuple(k) for k in (np.floor(c/.6).astype('i4')[:,None]+np.array([(i,j,k) for i in(-1,0,1) for j in(-1,0,1) for k in(-1,0,1)])[None]).reshape(-1,3)}:
            key=(cel[0]+64)*65536+(cel[1]+64)*256+(cel[2]+64); a,b=np.searchsorted(chs,key),np.searchsorted(chs,key+1)
            if a==b: continue
            ii=ordem[a:b]; ctr=(np.array(cel)+.5)*.6; per=np.linalg.norm(c-ctr,axis=1)<1.0
            if not per.any(): continue
            pf=pt_[per]; d=np.sqrt(((q[ii][:,None]-c[per][None])**2).sum(-1)); k=(d/lg[per][None]).min(1); out[ii]=np.maximum(out[ii],(np.exp(-(k**2.6))+.12*np.exp(-(k/3.2)**2))*pf[(d/lg[per][None]).argmin(1)])
    r=np.zeros((N,N),'f'); r[OK]=out; return r
def lendaria(X,fi):
    l,j=zonas(X,fi); OK=ok&(Vi>.5); lin=(campo_linhas(P,OK) if not fi else np.zeros((N,N),'f'))*(1-j)*(1-olho*.9)*(1-boca)*(1-nariz)
    if fi: lin*=1-su(Mf,.3,.8)*0
    lb=bl(l*ok,14)/np.maximum(bl(ok.astype('f'),14),.05); vao=np.clip((lb-l)/(lb*.55+.02),0,1)                                                         # riscos escuros entre os fios
    c=ramp(l,[0,.2,.4,.55,.7,.85,1],[(5,4,5),(15,12,13),(30,25,25),(47,40,38),(68,59,54),(98,88,80),(140,130,118)])                                       # carvao com reflexo morno
    m=ramp(l,[0,.2,.35,.5,.65,.8,1],[(5,3,3),(13,8,7),(26,16,12),(44,27,17),(70,43,22),(104,68,32),(150,108,54)])
    k=j[...,None]; r=c*(1-k)+m*k
    # brasa: acende no fundo, entre as mechas (sombra da malha) e nos riscos do pelo; as pontas ficam escuras
    sb=bl(SO,1.2); fundo=1-su(sb,.16,.66); fio=su(vao,.12,.55); bra=j*np.clip(fundo**1.7*(.40+.75*np.clip(l/np.maximum(lb,.05)-.40,0,1))*(1-.55*fio)+.26*fio*(1-su(sb,.40,.85)),0,1); bra=np.where(Rb>.4,j*np.clip(.55*fundo+.55*fio,0,1),bra)
    if fi: bra=j*(.15+.5*su(vao,.15,.5))
    OU=ramp(np.clip(bra+lin*.8,0,1),[0,.3,.6,1],[(96,24,4),(172,58,8),(226,118,18),(255,192,74)]); q=np.clip(np.maximum(bra*.95,lin),0,1)[...,None]; r=r*(1-q)+OU*q
    fx=np.maximum(boca,garra*.8)[...,None]; r=r*(1-fx)+X*fx; nz=nariz[...,None]; r=r*(1-nz)+X*.35*nz
    # olhos de ouro vivo
    re_=np.minimum(np.sqrt(((x-.65)/.24)**2+((h-14.28)/.24)**2),np.sqrt(((x+1.11)/.24)**2+((h-14.28)/.24)**2)); iris=olho*su(sat,.55,.75)*su(l,.24,.40)*(1-su(re_,.80,1.1)); eo=olho[...,None]; r=r*(1-eo)+(r*.55+X*.12)*eo; ii=iris[...,None]; r=r*(1-ii)+np.array([1,.80,.30],'f')*(.55+.6*l[...,None])*ii
    b=np.clip(bra**1.3*.70+lin*.90+iris*.85,0,1); b=np.clip(b+.10*bl(b,7),0,1); b[~ok]=0; return r,b
# ------------------------------------------------------------------ Lendaria v2 (27/12, pedido do usuario: "algo que retrate mais seu elemento"; a v1, preta com riscos de ouro, parecia estatua egipcia)
# leao de luz do sol: pelo de perola, sombras frias, a luz nasce no peito e corre em veus largos ate a anca; juba branca-quente na raiz e dourada na ponta, acesa por dentro; patas e tufo acesos. Sem riscos, sem preto.
_RG=np.random.default_rng(11); _LT=_RG.random((32,32,32)).astype('f')
def ruido(q):
    """ruido suave em 3D (valor em grade), 0 a 1"""
    a=np.floor(q).astype('i4'); w=(q-a).astype('f'); w=w*w*(3-2*w); r=0
    for i in(0,1):
        for j in(0,1):
            for k in(0,1): r=r+_LT[(a[:,0]+i)&31,(a[:,1]+j)&31,(a[:,2]+k)&31]*(w[:,0] if i else 1-w[:,0])*(w[:,1] if j else 1-w[:,1])*(w[:,2] if k else 1-w[:,2])
    return r
def veus(PP,OK):
    """veus de luz: faixas largas e macias que saem do peito e correm para tras; 0 a 1"""
    q=PP[OK].astype('f'); e=q*np.array([.36,.085,.46],'f'); d=np.stack([ruido(e*1.4+s) for s in(3.1,17.7,29.3)],1)-.5; e=e+d*np.array([.7,.9,.9],'f'); a=ruido(e*1.5+5.0); b=ruido(e*3.1+40.0); r=1-np.abs(2*(a*.72+b*.28)-1); r=su(r,.50,.98)**1.5*(.45+.55*su(ruido(q*.24+9.0),.28,.55))
    o=np.zeros((N,N),'f'); o[OK]=r; return o
CORPO_L=([0,.18,.34,.50,.66,.82,1],[(58,44,48),(102,84,84),(142,124,116),(174,156,142),(200,182,164),(218,202,182),(236,222,202)])
def ruido_t(PP,OK):
    """linguas de luz que sobem pelas pernas (finas na horizontal, compridas na altura)"""
    o=np.zeros((N,N),'f'); o[OK]=ruido(PP[OK].astype('f')*np.array([1.5,1.5,.42],'f')+13.0); return o
def corpo_luz(l,PP,OK,ny):
    """pelo de perola com a luz do peito, dos veus e das patas -> cor, brilho"""
    fz,hz=-PP[...,1],PP[...,2]; c=ramp(l,*CORPO_L); peito=np.exp(-(((fz-9.0)/4.6)**2+((hz-8.2)/3.6)**2)); pat=1-su(hz+3.0*(ruido_t(PP,OK)-.5),-.6,5.2); tras=su(-fz,-7.5,8.5); v=veus(PP,OK)*(1-.22*tras)*su(hz,5.4,8.2)*(1-su(fz,9.0,11.5)); pat=pat**1.35; ouro=np.clip(.60*pat+.50*peito*(1-su(hz,11.5,13.5))+.95*v,0,1)
    k=ouro[...,None]; q=ramp(np.clip(ouro*.9+.25*(l-.5),0,1),[0,.35,.7,1],[(214,180,128),(236,186,106),(250,196,96),(255,224,150)]); c=c*(1-.88*k)+q*(.80+.24*np.clip(l,0,1))[...,None]*.88*k
    b=np.clip(.95*v+.36*peito*(1-su(hz,11.5,13.5))*su(ny,-.6,.6)+.34*pat*(.25+1.0*np.clip(l,0,1))+.02,0,1); return c,b
def luz(X,fi):
    l,j=zonas(X,fi); lb=bl(l*ok,14)/np.maximum(bl(ok.astype('f'),14),.05); c,b=corpo_luz(l,P,ok&(Vi>.5),No[...,2]); fio=np.clip(l/np.maximum(lb,.05),.45,1.6)
    sb=bl(SO,1.2); fundo=1-su(sb,.14,.70); ponta=np.clip(.62*np.clip(Al,0,1)+.50*su(sb,.30,.85)-.05,0,1); rab_=Rb>.4; ponta=np.where(rab_,np.clip(su(-f,14.5,21.0)*.75+.25*su(sb,.3,.85),0,1),ponta)
    m=ramp(ponta,[0,.20,.40,.62,.82,1],[(255,240,206),(255,224,150),(246,196,96),(222,160,64),(190,122,46),(150,88,34)])*(np.clip(.34+.68*fio,.38,1.14))[...,None]; k=j[...,None]; r=c*(1-k)+m*k
    bm=np.clip(.80*fundo**1.25+.40*(1-ponta)**1.4+.03,0,1)*np.clip(.25+.8*fio,.3,1.2); bm=np.where(rab_,np.clip(.12+.40*fundo+.25*(1-ponta),0,1)*np.clip(.25+.8*fio,.3,1.2),bm); b=b*(1-j)+np.clip(bm,0,1)*j
    if fi: b=np.where(j>.3,b*.6,b)
    fx=np.maximum(boca,garra*.5)[...,None]; r=r*(1-fx)+X*fx; nz=nariz[...,None]; r=r*(1-nz)+np.clip(X*np.array([.95,.72,.62],'f'),0,1)*nz; b=b*(1-boca)*(1-nariz)
    # rosto: perola limpa, contorno do olho escuro como nos leoes, iris de ouro vivo
    re_=np.minimum(np.sqrt(((x-.65)/.24)**2+((h-14.28)/.24)**2),np.sqrt(((x+1.11)/.24)**2+((h-14.28)/.24)**2)); iris=olho*su(sat,.55,.75)*su(l,.24,.40)*(1-su(re_,.80,1.1)); eo=olho[...,None]; r=r*(1-eo)+(X*.62)*eo; ii=iris[...,None]; r=r*(1-ii)+np.array([1,.76,.20],'f')*(.6+.7*l[...,None])*ii
    b=np.clip(b*(1-olho)+iris*.9,0,1); b[~ok]=0; return r,b
# ------------------------------------------------------------------ filhote: textura propria (a pele nova do pescoco e as orelhas ganham lugar na textura)
def filhote():
    F=np.load(B+'/export/clipes/idade_Filhote.npz'); cz=B+'/export/clipes/raster_filhote.npz'
    if os.path.exists(cz) and os.path.getmtime(cz)>os.path.getmtime(B+'/export/clipes/idade_Filhote.npz'): z=np.load(cz); Z,okn,U=z['Z'],z['ok'],z['U']
    else:
        T=len(F['uv']); vt=np.arange(T*3).reshape(-1,3); e=lambda a:np.repeat(a[:,None],3,0).reshape(-1,1).astype('f')
        Z,okn=raster(F['uv'],vt,[F['velha'].reshape(-1,2),e(F['nova']),e(F['orelha']),F['pele0'][F['v']].reshape(-1,3),F['no'][F['v']].reshape(-1,3),F['co'][F['v']].reshape(-1,3),F['mist'][F['v']].reshape(-1,1)]); U=np.zeros(1); np.savez(cz,Z=Z,ok=okn,U=U)
    vu,vv,nv,orl=Z[...,0]*N-.5,(1-Z[...,1])*N-.5,Z[...,2]>.5,Z[...,3]>.5; p0,nn,cf=Z[...,4:7],Z[...,7:10],Z[...,10:13]; mist=np.clip(Z[...,13],0,1); vai=okn&~nv&~orl
    def leva(I):
        """textura antiga -> lugar novo"""
        I=I if I.ndim==3 else I[...,None]; o=np.zeros((N,N,I.shape[2]),'f'); x_=np.clip(vu[vai],0,N-1.001); y_=np.clip(vv[vai],0,N-1.001); i,j_=x_.astype(int),y_.astype(int); a,b=(x_-i)[:,None],(y_-j_)[:,None]; o[vai]=(I[j_,i]*(1-a)+I[j_,i+1]*a)*(1-b)+(I[j_+1,i]*(1-a)+I[j_+1,i+1]*a)*b; return o
    rg=np.random.default_rng(4); g=rg.random((N,N)).astype('f'); fio=bl(g,1.0)                                                 # fios do pelo: riscos curtos na direcao do corpo
    for _ in range(3): fio=(fio+np.roll(fio,3,0)+np.roll(fio,-3,0)+np.roll(fio,7,0)+np.roll(fio,-7,0))/5
    fio=np.clip((fio-.5)*9,-1,1); mac=bl(rg.random((N,N)).astype('f'),26); mac=np.clip((mac-.5)*22,-1,1)
    lp=pelagem(cf,nn[...,2])*(1+.075*fio+.045*mac)[...,None]
    # orelhas: dentro castanho escuro com borda de pelo claro; costas com mancha escura
    ore=lp.copy(); dentro=np.zeros((N,N),'f'); aro=dentro.copy()
    for s_ in(1,-1):
        m=orl&(p0[...,0]*s_>0)
        if not m.any(): continue
        ce=p0[m].mean(0); fr=np.array([s_*.48,-1,.12]); fr/=np.linalg.norm(fr); d=p0[m]-ce; pr=d@fr; rr=np.linalg.norm(d-pr[:,None]*fr,axis=1); fr_=su(nn[m]@fr,-.05,.35); q=fr_*(1-su(rr,.34,.56)); dentro[m]=q; aro[m]=fr_*np.exp(-((rr-.47)/.055)**2)
        c0=np.array([214,164,108],'f')/255*(1+.09*fio[m])[:,None]; c1=np.array([92,54,36],'f')/255*(1+.14*fio[m])[:,None]; c2=np.array([96,62,38],'f')/255; co_=c0*(1-q[:,None])+c1*q[:,None]; tr=(1-fr_)*(1-su(rr,.25,.6)); ore[m]=co_*(1-.55*tr[:,None])+c2*.55*tr[:,None]
    D={}; pk=nv[...,None]; ok_=orl[...,None]
    mi=mist[...,None]
    def junta(old,pele,orelha): return np.where(ok_,orelha,np.where(pk,pele,leva(old)*(1-mi)+pele*mi))
    D['dourado']=junta(Af,lp,ore); L1=lp@L_; L2=ore@L_
    c_br=([0,.18,.36,.52,.66,.80,1],[(14,8,5),(44,25,14),(84,50,27),(122,76,42),(158,106,62),(190,140,92),(222,184,140)]); c_ar=([0,.18,.36,.52,.66,.80,1],[(40,29,20),(100,76,50),(158,126,88),(196,164,120),(217,188,145),(232,209,172),(246,232,206)]); c_le=([0,.2,.4,.55,.7,.85,1],[(5,4,5),(15,12,13),(30,25,25),(47,40,38),(68,59,54),(98,88,80),(140,130,118)])
    D['bronze']=junta(bronze(Af,True),ramp(L1,*c_br),ramp(L2,*c_br)); D['areia']=junta(areia(Af,True),ramp(L1,*c_ar),ramp(L2,*c_ar))
    old,bo=luz(Af,True); cn,bn=corpo_luz(L1,cf,okn,nn[...,2]); co_,bo_=corpo_luz(L2,cf,okn,nn[...,2]); co_=co_*(1-.35*dentro[...,None])+np.array([.82,.55,.36],'f')*.35*dentro[...,None]; D['lend']=junta(old,cn,co_); bv=leva(bo)[...,0]; br=np.where(orl,bo_*.4+aro*.25,np.where(nv,bn,bv*(1-mist)+bn*mist)); br=np.clip(br,0,1); br[~okn]=0
    k=bl(np.clip(su(Mf,.08,.5),0,1),3)[...,None]*ok[...,None]; nm=im_('normal'); nm=nm*(1-k)+(nm*.18+np.array([.5,.5,1],'f')*.82)*k; liso=np.zeros((N,N,3),'f')+np.array([.5,.5,1],'f'); liso[...,0]+=.035*(np.roll(fio,1,1)-np.roll(fio,-1,1)); D['normal']=junta(nm,liso,liso); rg_=im_('rugosidade'); rg_=rg_*(1-k)+(rg_*.2+.8*.86)*k; D['rug']=junta(rg_,np.full((N,N,3),.86,'f'),np.full((N,N,3),.88,'f'))
    global grava; ant=globals()['ok']; globals()['ok']=okn
    for n_ in('dourado','bronze','areia','lend'): grava(D[n_],'T_%s_filhote_cor.png'%n_)
    grava(br,'T_lend_filhote_brilho.png',cinza=True); grava(D['normal'],'T_filhote_normal.png'); grava(D['rug'],'T_filhote_rug.png'); globals()['ok']=ant
def miolo_escuro():
    """o miolo da orelha do Jovem usa um pontinho da juba (k2: MIOLO); na lendaria ele acendia como um disco: fica escuro"""
    y_,x_=np.mgrid[0:1024,0:1024]; r=np.hypot(x_-.6599*1024,y_-(1-.9655)*1024)
    for n_,c_ in(('T_lend_cor.png',(30,17,12)),('T_lend_brilho.png',None)):
        im=Image.open(B+'/export/tex/'+n_); a=np.asarray(im,'f'); k=1-np.clip((r-16)/5,0,1); k=k[...,None] if a.ndim==3 else k; a=a*(1-k)+(np.array(c_,'f') if c_ else 0)*k; Image.fromarray(a.round().astype('u1')).save(B+'/export/tex/'+n_,optimize=True)
if __name__=="__main__":
    if sys.argv[1:]==['miolo']: miolo_escuro(); sys.exit()
    so=sys.argv[1:]; q=lambda k:not so or k in so
    if q('dourado'): grava(A,'T_dourado_cor.png')
    for nome,fn in(('bronze',bronze),('areia',areia)):
        if q(nome): grava(fn(A,False),'T_%s_cor.png'%nome)
    if q('lend'): c,b=luz(A,False); grava(c,'T_lend_cor.png'); grava(b,'T_lend_brilho.png',cinza=True)
    if q('filhote'): filhote()
