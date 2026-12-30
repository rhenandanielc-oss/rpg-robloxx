"""Movimentos de mar da Serpente (28/12, segundo lote). python anim/mar2.py [nome ...] -> anim/json_mar2/*.json e anim/relatorio_mar2.json
Raiz no nivel do nado (agua 2,40 acima dela). Saltos = o corpo escorrega por um caminho fixo no mundo: cada ponto passa onde a cabeca passou, atrasado pela distancia ate ela."""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from clipes import *; import motor
UC=-12.0                                                                       # focinho
lisa=lambda a,s=3.,n=10:(lambda k:np.convolve(np.pad(a,n,'edge'),k/k.sum(),'valid'))(np.exp(-.5*(np.arange(-n,n+1)/s)**2))
def rmp(a,b): return suv((US-a)/(b-a))                                          # 0 antes de a, 1 depois de b (ao longo do corpo)
def ancora(c,u,y=None,z=None,k=1.):
    """desloca o corpo para o ponto u ficar em (y,z)"""
    P,_,_=curva(c['yaw'],c['pit'],z0,c['corpo']); p=np.array([np.interp(u,US,P[:,j]) for j in range(3)]); c['corpo']=ar(*c['corpo'])+k*ar(0,0 if y is None else y-p[1],0 if z is None else z-p[2]); return c
def mistu(a,b,k):
    """mistura com peso por ponto do corpo (k = campo em US); o assento usa k no assento"""
    k=np.asarray(k,float)+z0; ks=float(k[I0]); r=dict(yaw=a['yaw']+(b['yaw']-a['yaw'])*k,pit=a['pit']+(b['pit']-a['pit'])*k,rol=a.get('rol',z0)+(b.get('rol',z0)-a.get('rol',z0))*k,corpo=ar(*a['corpo'])+(ar(*b['corpo'])-ar(*a['corpo']))*ks,giros={})
    ub=lambda b:float(np.interp(CAB[IX[b]][1],US,k))
    for x in set(a['giros'])|set(b['giros']): p,q=a['giros'].get(x,(0,0,0)),b['giros'].get(x,(0,0,0)); w=ub(x); r['giros'][x]=tuple(i+(j-i)*w for i,j in zip(p,q))
    return r
# ---------- caminho no mundo (f = para a frente, z) feito de inclinacoes ao longo do comprimento
class Caminho:
    def __init__(s,pts,f0=-60.,zi=Z0,ds=.05):
        """pts=[(comprimento, inclinacao em graus)]"""
        s.s=np.arange(pts[0][0]-60,pts[-1][0]+60,ds); th=np.array([float(spl(x,pts)) for x in s.s]); s.th=th; f=np.concatenate([[0],np.cumsum(np.cos(rad(th[:-1]))*ds)]); z=np.concatenate([[0],np.cumsum(np.sin(rad(th[:-1]))*ds)]); i=int(np.argmin(abs(s.s-pts[0][0]))); s.f=f-f[i]+pts[0][1]*0; s.z=z-z[i]+zi
    def em(s,x): return np.interp(x,s.s,s.f),np.interp(x,s.s,s.z),np.interp(x,s.s,s.th)
    def s_de_f(s,f): return np.interp(f,s.f,s.s)
def no_caminho(C,sa,fr):
    """corpo no caminho: assento no comprimento sa; fr = onde a raiz esta (f no mundo)"""
    f,z,th=C.em(sa-US); return dict(yaw=z0.copy(),pit=th,rol=z0.copy(),corpo=ar(0,-(np.interp(sa,C.s,C.f)-fr),np.interp(sa,C.s,C.z)))
# =============================================================== salto
VS=26.; TS=2.6
CS=Caminho([(0,0),(3.2,-14),(9,36),(16,64),(24.5,48),(31.5,0),(38.5,-50),(47,-64),(55,-34),(63,4),(70,10),(78,0)])
def salto(t,C=CS,T=TS,v=VS,s0=-9.5,entra=.26,sai=.62,boca=((0,0),(.25,4),(.55,30),(.95,24),(1.35,6),(1.6,0)),f0=None):
    a=nado_sup(t); b=nado_sup(t-T); fr=v*t; se=C.s_de_f(np.interp(s0,C.s,C.f)+fr); c=no_caminho(C,se,np.interp(s0,C.s,C.f)+fr); w=2*np.pi*t/.9
    ar_=float(ch(t,[(.2,0),(.6,1),(1.7,1),(2.3,0)])); sair=C.em(se-US)[1]>AG
    c['yaw']=onda(t,1.1,perfil((-12.2,2),(-6,4),(0,5),(8,9),(16,16),(25.8,26)),24)*(1-.35*ar_); c['rol']=c['yaw']*.25; ab=float(ch(t,[(.15,0),(.55,1),(1.5,.8),(2.1,0)]))
    c['giros']=leques(t,.9,1.0*ab,1.+.6*ab,float(spl(t,boca)),nadE=(8-34*ab,28+6*ab),cauda=.6*ab,lev=.25*ab)
    x=float(np.interp(0,US,c['yaw']))*0; k0=suv(t/entra-.55*(US-UC)/38.*1.0); c=mistu(a,c,np.clip(k0+suv(t/entra-1),0,1)); q=(t-(T-sai))/sai; k1=suv(np.clip(q*1.9-.9*(US-UC)/38.,0,1)); return mistu(c,b,k1)
# =============================================================== arcos
def arcos(t,T=1.4,N=2):
    L=perfil((-12.2,16.5),(0,16.5),(8,15.5),(16,12.8),(25.8,11.2)); g=np.concatenate([[0],np.cumsum((2*np.pi/L)[:-1]*DU)]); g=g-g[I0]; f=g-2*np.pi*N*t/T
    sen=perfil((-12.2,0),(-6,0),(-1.8,.10),(2.5,.50),(7.5,.95),(18,.90),(25.8,.75))   # inclinacao maxima (seno)
    A=sen*L/(2*np.pi); meio=perfil((-12.2,1.9),(0,1.9),(8,2.35),(16,2.65),(25.8,2.5)); z=meio+A*np.cos(f); pit=-np.degrees(np.arcsin(np.clip(np.gradient(z,DU),-.95,.95)))   # u cresce para tras: z cai para tras = nariz para cima
    w=2*np.pi*t/T; fa=f[I0]; bal=np.sin(w*N-.6); pn=pescoco(64+3*bal,30,-9-3*bal); k=1-rmp(-3.2,.5); pit=pit*(1-k*.8)+pn*np.where(US<-1.2,1,0); pit=lisa(pit,4.,12)
    y=onda(t,T,perfil((-12.2,2),(-6,4),(0,5),(8,8),(16,12),(25.8,20)),24); g_=leques(t,T/N,.55,1.2,3+3*bal,nadE=(6,30),cauda=.35)
    return dict(yaw=y,pit=pit,rol=y*.3,corpo=(0,0,float(z[I0])),giros=g_)
# =============================================================== parafuso
def rodopio(t,T=1.1):
    w=2*np.pi*t/T; f=2*np.pi*(US/27.)-w; A=perfil((-12.2,6),(-7,10),(0,15),(8,21),(16,26),(25.8,34)); y=A*np.sin(f); p=A*np.cos(f); r=-360*t/T+perfil((-12.2,45),(0,0),(25.8,-95)); r=r+0*US
    a0=float(np.interp(0,US,A)); R=np.radians(a0)*27/(2*np.pi); g=leques(t,T,-.15,1.,6,nadE=(-6,40)); return dict(yaw=y,pit=p,rol=r,corpo=(-R*np.cos(f[I0])*-1.*.9,0,Z0+R*np.sin(f[I0])*.9*-1.),giros=g)
# =============================================================== erguer
def coluna(alt,cab=-8.,b0=9.,b1=2.,incl=0.):
    """corpo da frente na vertical: alt 0..1; b0..b1 = trecho que dobra para cima"""
    p=perfil((-12.2,cab),(-9.6,cab+6),(-7.4,40),(-5.0,78+incl),(-2,86+incl),(b1,84),((b0+b1)/2,48),(b0,6),(b0+5,-10),(b0+11,-6),(25.8,0)); return p*alt
def erguer(t,T=5.0):
    e=float(spl(t,[(0,0),(.35,-.10),(1.25,1.06),(1.6,1.),(3.4,1.),(3.7,1.03),(4.6,.05),(T,0)])); a=mist(nado_parado(t),nado_parado(t-T),float(suv((t-3.4)/(T-3.4)))); w=float(ch(t,[(0,0),(.3,1),(4.45,1),(T,0)])); o=float(spl(t,[(0,0),(1.25,0),(1.85,1),(2.2,1),(2.95,-1),(3.3,-1),(3.8,0),(T,0)])); bal=np.sin(2*np.pi*t/2.5)
    S_=perfil((-12.2,2),(-9.6,8),(-7.4,14),(-4.6,24),(-1.4,10),(2,-16),(5,-6),(9,0),(25.8,0)); pit=(coluna(max(e,0))+S_*max(e,0))+min(e,0)*np.where(US<-1,suv((-1-US)/5)*70,0); pit=pit+e*perfil((-12.2,-3),(-8,4),(-3,8),(2,-7),(8,0),(25.8,0))*bal; yaw=o*(1-rmp(-9.8,-2.0))*62-o*bossa(0,0,4,6,14)+e*6*np.sin(2*np.pi*t/2.5+.9)*(1-rmp(-8,4))+onda(t,2.5,perfil((-12.2,2),(-4,4),(4,5),(12,16),(25.8,34)),26)*(.5+.5*(US>2)*rmp(2,8))
    ab=max(0,e); c=dict(yaw=yaw,pit=pit,rol=o*10*(1-rmp(-9,-4)),corpo=(0,0,Z0),giros=leques(t,2.5,.75*ab,1.,float(spl(t,[(0,0),(.8,4),(1.3,20),(1.7,6),(2.3,14),(2.9,5),(3.3,12),(3.8,2),(T,0)])),nadE=(10-14*ab,8+10*ab),lev=.35*ab)); c=mist(a,c,w)
    # a cauda fica onde esta; a coluna sobe em cima da raiz
    return ancora(c,11.,y=10.2,z=float(a['corpo'][2])-1.7*ab,k=w*suv(ab*1.4))
# =============================================================== correnteza: ergue, arma e chicoteia para a frente
def lombada(x,A,l1,l2):
    """inclinacao de uma lombada: nariz para cima atras da crista (x>0), para baixo na frente; a soma da zero"""
    return A*np.where(x>0,np.sin(np.pi*np.clip(x/l2,0,1)),-(l2/l1)*np.sin(np.pi*np.clip(-x/l1,0,1)))
def correnteza2(t,T=1.8):
    a=mist(nado_parado(t),nado_parado(t-T),float(suv((t-.5)/(T-.5)))); ab=float(ch(t,[(.05,0),(.4,1),(.88,1),(1.04,-.1),(1.6,0)])); e=float(spl(t,[(0,0),(.40,.95),(.62,1.),(.9,.97)])); arma=float(spl(t,[(0,0),(.30,.25),(.62,1),(.70,1.08),(.9,1)]))
    S_=perfil((-12.2,-22),(-9.5,-4),(-7,34),(-4.5,36),(-1,14),(3,-4),(25.8,0)); p1=coluna(1.,cab=4,b0=9.5,b1=2.5)*e+S_*arma
    u0=-5.4+float(spl(t,[(.80,0),(.98,4.0),(1.12,12.5),(1.32,24.),(1.55,34.)])); A=float(spl(t,[(0,52),(.93,51),(1.1,42),(1.5,36)])); p2=lombada(US-u0,A,7.6+1.8*float(ch(t,[(.92,0),(1.06,1)])),9.6)+(perfil((-12.2,10),(-9.5,8),(-7,0),(25.8,0)) if t<1.0 else 0)*float(ch(t,[(.8,1),(1.0,0)])); 
    k=suv(np.clip((t-.59-.11*(1-np.clip((US-UC)/15.,0,1)))/.21,0,1)); pit=p1*(1-k)+p2*k; w=float(ch(t,[(0,0),(.20,1),(1.32,1),(T,0)]))
    yaw=onda(t,1.2,perfil((-12.2,0),(2,2),(12,12),(25.8,22)),24); c=dict(yaw=yaw,pit=pit,rol=z0.copy(),corpo=(0,0,Z0),giros=leques(t,.9,1.1*ab,1.2,float(spl(t,[(0,0),(.35,12),(.62,24),(.78,46),(.94,42),(1.15,6),(T,0)])),nadE=(10-46*ab,8+22*ab),cauda=ab,lev=.5*ab))
    y=float(spl(t,[(0,10.9),(.62,12.6),(.90,8.0),(1.1,8.4),(1.5,10.9),(T,10.9)])); c=ancora(c,11.,y=y,z=float(a['corpo'][2])-1.3)
    # depois do bote quem manda e o corpo inteiro na linha da agua, nao a cauda
    k2=float(ch(t,[(.70,0),(.9,1)])); P,_,_=curva(c['yaw'],c['pit'],z0,c['corpo']); alvo=1.35; m=np.minimum(P[:,2].min(),9); c['corpo']=ar(*c['corpo'])+ar(0,0,(alvo-m)*k2); return mist(a,c,w)
# =============================================================== investida: sai da agua em bote alto e cai
CI=Caminho([(0,0),(5,6),(10,52),(15,66),(21,50),(27,8),(33,-40),(39,-62),(46,-50),(54,-6),(61,8),(70,0)])
def investida2(t,T=1.2):
    a=investida(t%.5); b=nado_parado(t-T); C=CI; s=float(spl(t,[(0,-5.5),(.06,-1.5),(.34,13.5),(.56,27),(.76,38.5),(.96,52),(T,66)])); c=no_caminho(C,s,np.interp(s,C.s,C.f)); c['corpo'][1]=-float(spl(t,[(0,0),(.34,3.2),(.7,2.2),(T,0)])); q=float(ch(t,[(.02,0),(.18,1),(.62,1),(1.0,0)]))
    c['yaw']=onda(t,.6,perfil((-12.2,1),(0,3),(12,10),(25.8,20)),26); c['giros']=leques(t,.6,1.05*q,1.3,float(spl(t,[(0,9),(.10,34),(.26,46),(.36,40),(.44,6),(.6,2),(T,0)])),nadE=(-4-34*q,58-26*q),cauda=q,lev=.4*q)
    c['pit']=c['pit']*(1-.42*rmp(2,20)*suv((t-.42)/.28)); c=mistu(a,c,suv(t/.16-.25*(US-UC)/38.)); t0=perfil((-12.2,.79),(-6,.76),(3,.66),(12,.66),(25.8,.72)); return mistu(c,b,suv(np.clip((t-t0)/(T-t0),0,1)))
# =============================================================== espiral: pilha alta em volta do alvo, cabeca por cima
SE_=None
RVX=RALVO+.14
def trilha2(lomba=1.):
    """do rabo para a cabeca: reta atras da raiz, lomba fora da agua, entrada pelo lado E do alvo"""
    f=ar(RVX+1.75,ALVO[1],0); P0=ar(0,0,0); s=np.linspace(0,1,160)[:,None]; L=11.4; B=(1-s)**3*P0+3*(1-s)**2*s*(P0+ar(0,-L*.42,0))+3*(1-s)*s**2*(f+ar(0,L*.42,0))+s**3*f; tr=np.stack([0*np.arange(400),np.arange(400,0,-1)*.1,0*np.arange(400)],1); pts=np.concatenate([tr,B]); sc=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(pts,axis=0),axis=1))]); sc-=sc[400]; return pts,sc,float(sc[-1])
_T2=trilha2()
U0E=19.4; ZB=2.1                                                               # ponto da cauda na entrada da volta; altura do eixo no comeco da volta
def esp_campos(q,solta=0.,lomba=0.,gira=0.,puls=0.,tomba=(0.,0.)):
    pts,sc,se=_T2; Rr=RVX-.05-puls+solta+RA*1.02; s=q-US; on=np.clip(s-se,0,None); dphi=np.where(s>se,DU/Rr,0.); fi=np.cumsum(dphi[::-1])[::-1]
    pas=2*1.02*np.interp(US,US,RA)+.35; ze=np.where(s>se,0.,0.); inc=pas/(2*np.pi)*dphi; ze=np.cumsum(inc[::-1])[::-1]
    ra0=float(np.interp(np.interp(se,s[::-1],US[::-1]),US,RA)); X=np.where(s>se,ALVO[0]+Rr*np.cos(fi),np.interp(s,sc,pts[:,0])*(ra0+RVX)/(RVX+1.75)); Y=np.where(s>se,ALVO[1]-Rr*np.sin(fi),np.interp(s,sc,pts[:,1]))
    k=suv((s-(se-9))/9.); Z=Z0-.9+(ZB-Z0+.9)*k+ze; Z=np.where(s<se-9,Z0-.9,Z); Z=Z+lomba*np.exp(-((s-(se-5.5))/4.2)**2); P=np.stack([X,Y,Z],-1); P=np.stack([lisa(P[:,j],5.,16) for j in range(3)],-1)
    if gira: c_,s_=np.cos(rad(gira)),np.sin(rad(gira)); m=1.; Q=P-ALVO; P=np.stack([Q[:,0]*c_-Q[:,1]*s_,Q[:,0]*s_+Q[:,1]*c_,Q[:,2]],-1)+ALVO
    if tomba[0] or tomba[1]: ce=ALVO+ar(0,0,3.); P=(P-ce)@(Rx(tomba[0])@Ry(tomba[1])).T+ce
    T=-np.gradient(P,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); yaw=np.degrees(np.unwrap(np.arctan2(T[:,0],-T[:,1])[::-1])[::-1]); yaw-=360*round(yaw[-1]/360); pit=np.degrees(np.arcsin(np.clip(T[:,2],-1,1))); return lisa(yaw,3.,8),lisa(pit,3.,8),ROLF*suv((s-(se-7))/5.),P[I0].copy(),s
CAB2=dict(yaw=(0,-14,-40,-78,-108),pit=(None,66,64,14,-46))
def esp_geral(q,t,T,w=0.,e=0.,m=1.,hc=1.,tc=1.,boca=26.,abre=.9,lomba=0.,solta=0.,pe=0.):
    """q = quanto o corpo andou no caminho; m = contorcao do aperto; hc = pescoco na pose de quem olha o alvo de cima; tc = cauda dobrada para fora; pe = pescoco erguido no caminho"""
    y,p,r,co,s=esp_campos(q,solta,lomba,12.*np.sin(w)*m,(.06*e-.05*np.sin(w))*m,(4.5*np.sin(w)*m,4.5*np.cos(w)*m+1e-6)); p=p+pe*(np.exp(-((US+3.4)/3.2)**2)*62-np.exp(-((US+10.2)/2.4)**2)*34)
    f=US<-3.6; d=-3.6-US; i=int(np.argmin(abs(US+3.6))); X_=[0,1.7,3.7,5.6,8.4]; yy,pp=y.copy(),p.copy(); cab=(24*np.sin(w+.6),10*np.sin(w-.5)-16*e); yy[f]=y[i]+np.interp(d[f],X_,CAB2['yaw'])+cab[0]*suv(d[f]/7.); pp[f]=np.interp(d[f],X_,[p[i]]+list(CAB2['pit'][1:]))+cab[1]*suv(d[f]/6.); yy=y+(yy-y)*hc; pp=p+(pp-p)*hc
    L2=lambda a:np.where(US<-2.,lisa(a,4.,12),a); r=np.where(US<-2,r*suv((US+7)/5),r); caud=22*np.sin(w+1.2); pp=pp-rmp(20.6,25.0)*(74+caud)*tc; yy=yy-rmp(U0E-3.0,22.4)*(78+caud*.9)*tc; co[2]+=(.35*np.sin(w-.4)+.35*e)*m
    return dict(yaw=L2(yy),pit=L2(pp),rol=r*(1-.75*rmp(22.5,25.8)*tc),corpo=co,giros=leques(t,T,abre,1.2,boca,nadE=NEE,nadD=NED,nv=.15,lev=.35))
def armada(t,alt=1.,f=0.):
    """cobra armada: pescoco em S alto fora da agua"""
    a=nado_parado(t); c=dict(yaw=a['yaw'].copy(),pit=coluna(.9*alt,cab=-14,b0=6.5,b1=0.)+perfil((-12.2,-14),(-9,-6),(-6.5,20),(-4,26),(0,8),(5,0),(25.8,0))*alt+a['pit']*rmp(4,12),rol=z0.copy(),corpo=(0,0,Z0),giros=leques(t,1.1,1.*alt,1.2,34*alt,nadE=(-24,30),lev=.6*alt)); return ancora(c,9.,y=9.4-f,z=Z0-1.0)
QF=_T2[2]+U0E
def b_ap(w,e): return 26+18*np.sin(w-.3)*.6+14*e
def esp_entra2(t,T=1.1):
    a=nado_parado(t); h=armada(t,1.); k=float(spl(t,[(.08,0),(.22,.06),(.36,.26),(.50,.52),(.62,.72),(.84,.94),(1.0,.995),(T,1)])); bo=12+34*float(ch(t,[(.1,.5),(.3,1),(.5,1),(.62,0)])); z_=suv((t-.72)/(T-.72)); pe=.5*np.sin(np.pi*np.clip((t-.2)/.7,0,1))
    b=esp_geral(k*QF,t,T,0.,0.,z_,suv((t-.62)/(T-.64)),suv((t-.70)/(T-.72)),bo+(b_ap(0.,0.)-bo)*z_,.55+.35*z_,3.2*np.sin(np.pi*np.clip((t-.15)/.5,0,1)),0.,pe); return mistu(mist(a,h,suv(t/.22)),b,suv(np.clip((t-.12)/.40,0,1)))
def esp_aperta2(t,T=1.0):
    w=2*np.pi*t/T; e=np.exp(-((((t-.25+.5*T)%T-.5*T))/.13)**2)-np.exp(-(.25/.13)**2); return esp_geral(QF,t,T,w,e,1.,1.,1.,b_ap(w,e),.9+.25*e)
def esp_solta2(t,T=1.0):
    b=nado_parado(t-T); k=float(spl(t,[(0,1),(.10,.985),(.26,.74),(.46,.32),(.62,.08),(.76,0)])); ab=float(ch(t,[(0,0),(.16,.9),(.4,.5),(.7,0)])); pe=float(spl(t,[(.04,0),(.28,.75),(.52,1.),(.66,.8),(.92,0)])); m=1-suv(t/.30)
    c=esp_geral(k*QF,t,T,0.,0.,m,1-suv(t/.26),1-suv(t/.22),b_ap(0.,0.)*m+(1-m)*float(spl(t,[(0,26),(.12,44),(.5,34),(.8,3),(T,0)])),.9,3.4*np.sin(np.pi*np.clip((t-.1)/.7,0,1)),ab,pe); return mist(c,b,suv((t-.54)/(T-.54)))
# =============================================================== gravacao
PASTA=AQ+'/anim/json_mar2'; RELM={}
def mede(P,X,q):
    foc=X['Cabeca'][0]@ar(0,-12.0,Z0-.1)+X['Cabeca'][1]; return foc
def grava2(nome,dur,fn,loop=False,vel=0.,eventos=None,onde='superficie',cavaleiro=True,obs=None):
    Q=int(round(dur*FPS))+(0 if loop else 1); OSS={b:[] for b in OS if b!='Raiz'}; H=[]; fc=fg=fn_=(9,''); mx=(-9,''); mn=(9,''); tr={'cabeca':[], 'corpo':[], 'cauda':[]}; pvs=[]
    for f in range(Q):
        t=f/FPS; X=pose(fn(t)); q=pele(X); a=folga_cav(X,q); fc=min(fc,(a[0],a[1]+' t%.2f'%t)); a=folga_nad(X['_P'],q); fn_=min(fn_,(a[0],str(a[1])+' t%.2f'%t)); a=folga_corpo(X['_P']); fg=min(fg,(a[0],str(a[1])+' t%.2f'%t)); P=X['_P']
        cp=~np.isin(PC,NAD); i=int(np.where(cp,q[:,2],-99).argmax()); mx=max(mx,(float(q[i,2]),'%s u%.0f t%.2f'%(PC[i],UV_[i],t))); i=int(q[:,2].argmin()); mn=min(mn,(float(q[i,2]),'%s u%.0f t%.2f'%(PC[i],UV_[i],t)))
        for k,u in(('cabeca',-11.),('corpo',3.),('cauda',22.)): tr[k].append([np.interp(u,US,P[:,j]) for j in range(3)])
        H.append(float(np.mean(P[(US>-12),2]+RC[US>-12]>AG))); o=base_osso(X); pvs.append(pele(X)[::25])
        for b in OSS: OSS[b]+=o[b]
    vm=(0,'')
    for b,a in OSS.items():
        for f in range(1,Q):
            if sum(a[f*7+k]*a[f*7-7+k] for k in range(4))<0:
                for k in range(4): a[f*7+k]*=-1
            d=min(1.,abs(sum(a[f*7+k]*a[f*7-7+k] for k in range(4)))); w=2*np.degrees(np.arccos(d))*FPS; vm=max(vm,(round(w),b+' t%.2f'%(f/FPS)))
        a[:]=[round(x,5) for x in a]
    ev_=eventos or {}; ti=ev_.get('dano',ev_.get('onda')); imp=None
    if ti is not None: foc=mede(None,pose(fn(ti)),None); imp=[round(float(foc[0]),1),round(float(foc[2]),1),round(float(-foc[1]),1)]
    if nome=='EspiralEntra': imp=[0,3.2,11.0]
    # batidas: cada parte cruzando a linha d'agua
    bat=[]
    for k,L in tr.items():
        L=np.array(L); r_=float(np.interp({'cabeca':-11.,'corpo':3.,'cauda':22.}[k],US,RA))*.6
        for f in range(1,Q):
            a,b=L[f-1,2]-AG,L[f,2]-AG
            if a*b<0 and abs(a)+abs(b)>.02: g=float((f-1+abs(a)/(abs(a)+abs(b)))/FPS); bat.append(dict(parte=k,tipo='sai' if b>0 else 'entra',t=round(g,2),frente=round(float(-L[f,1]),1),lado=round(float(L[f,0]),1),vel_vertical=round(float((L[f,2]-L[f-1,2])*FPS),1)))
    pv=np.array(pvs); dif=np.linalg.norm(np.diff(pv,axis=0),axis=2).max(1); ac=np.linalg.norm(np.diff(pv,2,axis=0),axis=2).max(1) if Q>2 else np.zeros(1); fecha=float(np.linalg.norm(pele(pose(fn(dur)))-pele(pose(fn(0.))),axis=1).max()) if loop else 0
    os.makedirs(PASTA,exist_ok=True); json.dump(dict(nome=nome,fps=FPS,loop=loop,duracao=round(dur,4),quadros=Q,velocidade=vel,ossos=OSS,sincronizacao=dict(eventos=eventos or {})),open(PASTA+'/%s.json'%nome,'w'))
    r=dict(nome=nome,dur=round(dur,3),loop=loop,vel=vel,ev=eventos or {},onde=onde,altura_max_acima_da_agua=round(mx[0]-AG,2),alto=mx[1],mais_baixo=(round(mn[0],2),mn[1]),fora_max=round(max(H),2),corpo=(round(fg[0],2),fg[1]),nad=(round(fn_[0],2),fn_[1]),cav=(round(fc[0],2),fc[1]),giro_max=vm,passo_max=(round(float(dif.max()),2),round(float((dif.argmax()+1)/FPS),2),'u%.0f'%UV_[::25][int(np.linalg.norm(np.diff(pv,axis=0),axis=2)[dif.argmax()].argmax())]),tranco=(round(float(ac.max()),2),round(float((ac.argmax()+1)/FPS),2)),fecha=round(fecha,3),batidas=sorted(bat,key=lambda x:x['t']),impacto_em=imp,cavaleiro=cavaleiro,obs=obs)
    RELM[nome]=r; print({k:v for k,v in r.items() if v not in(None,{},[])},flush=True)
CLIPES={
 'Arcos':dict(dur=1.4,fn=arcos,loop=True,vel=20.),
 'SaltoMar':dict(dur=TS,fn=salto,vel=VS),
 'Rodopio':dict(dur=1.1,fn=rodopio,loop=True,vel=26.,onde='submersa',cavaleiro=False),
 'Erguer':dict(dur=5.0,fn=erguer,cavaleiro=False),
 'EspiralEntra':dict(dur=1.1,fn=esp_entra2,eventos=dict(agarra=.62)),
 'EspiralAperta':dict(dur=1.0,fn=esp_aperta2,loop=True,eventos=dict(aperto=.25)),
 'EspiralSolta':dict(dur=1.0,fn=esp_solta2,eventos=dict(solta=.12)),
 'Correnteza':dict(dur=1.8,fn=correnteza2,eventos=dict(abre=.4,varre=.55,onda=.9)),
 'InvestidaFim':dict(dur=1.2,fn=investida2,eventos=dict(salta=.06,dano=.34,cai=.78)),
}
if __name__=='__main__':
    so=sys.argv[1:]
    for n,k in CLIPES.items():
        if not so or n in so: k=dict(k); grava2(n,k.pop('dur'),k.pop('fn'),k.pop('loop',False),**k)
    a=AQ+'/anim/relatorio_mar2.json'; R=json.load(open(a)) if os.path.exists(a) else {}; R.update(RELM); json.dump(R,open(a,'w'),indent=1,ensure_ascii=False)
