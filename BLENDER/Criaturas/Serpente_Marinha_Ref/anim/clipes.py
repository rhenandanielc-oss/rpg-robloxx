"""Todos os movimentos da Serpente. python anim/clipes.py [nome ...]"""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from motor import *
z0=np.zeros(len(US)); sn=lambda x:np.sin(x); AG=2.40                          # linha d'agua acima da Raiz quando nada na superficie
FR=US<-1.; TR=US>1.
# ---------- pedacos comuns
def pescoco(top,mid,cab,u1=-1.2,u2=-4.6,u3=-7.0):
    """pit do pescoco: sobe ate 'top', passa por 'mid' e a cabeca fica em 'cab'"""
    return np.where(US<u1,perfil((-12.2,cab),(-9.2,cab),(u3,mid),(u2,top),(u1,0.)),0.)
def onda(t,T,A,lam,fase=0.): return A*sn(2*np.pi*(US/lam-t/T)+fase)           # corre da cabeca para a cauda
# lev/16*sobe: em terra a crista da nuca abre para a frente, longe do cavaleiro
def leques(t,T,abre=0.,forca=1.,boca=0.,ling=0.,n=1,nadE=(0,0),nadD=None,cauda=0.,sway=1.,nv=1.,lev=0.):
    """giros locais: abre (0 descanso, 1 aberto, -1 colado), vida = balanco com harmonicos inteiros do laco T"""
    w=2*np.pi*n*t/T; s=lambda f,k=1:np.sin(k*w-f)*forca; nD=nadE if nadD is None else nadD; co_=lambda n:tuple(n) if len(n)>2 else (n[0],n[1],.55*n[1]*(n[0]<-20)); nadE,nD=co_(nadE),co_(nD)
    g={'LequeNucaA':(25*lev+13*abre+1.6*s(.4),2.4*s(.6)*sway,0),'LequeNucaB':(23*lev-6*abre*(abre>0)*(1-.7*lev)+4*min(abre,0)+1.8*s(1.1),2.8*s(1.2)*sway,0),'CristaCabeca':(12*abre+1.2*s(.2),1.6*s(.5)*sway,0),
       'Crista1':(6*abre+1.2*s(1.5),2.2*s(1.7)*sway,0),'Crista2':(6*abre+1.2*s(2.3),2.4*s(2.5)*sway,0),'Crista3':(5*abre+1.2*s(3.0),2.4*s(3.2)*sway,0),
       'LequeCaudaC':(-9*abre*(-1)+9*cauda+2.0*s(3.6),2.5*s(3.8)*sway,0),'LequeCaudaB':(-(9*abre+9*cauda)-2.0*s(3.6),2.5*s(3.8)*sway,0),
       'BochechaE':(0,0,-20*abre-2.0*s(.8)),'BochechaD':(0,0,20*abre+2.0*s(.8)),'Mandibula':(boca,0,0),'Lingua':(ling+.0,0,0),
       'BarbilhaoE':(3*s(.9),0,3*s(1.3)),'BarbilhaoD':(3*s(1.2),0,-3*s(1.0)),'BarbilhaoPontaE':(6*s(1.7),0,4*s(2.0)),'BarbilhaoPontaD':(6*s(2.0),0,-4*s(1.8)),
       'NadadeiraE':(nadE[2],nadE[0]+3*s(1.0)*nv,nadE[1]),'NadadeiraPontaE':(0,nadE[0]*.30+5*s(1.7)*nv,nadE[1]*.3),'NadadeiraD':(nD[2],-nD[0]-3*s(1.0)*nv,-nD[1]),'NadadeiraPontaD':(0,-nD[0]*.30-5*s(1.7)*nv,-nD[1]*.3)}
    return g
def soma(g,**k):
    for b,x in k.items(): a=g.get(b,(0,0,0)); g[b]=tuple(p+q for p,q in zip(a,x))
    return g
def mist(a,b,k):
    """mistura duas poses (campos), k 0..1"""
    r=dict(yaw=a['yaw']+(b['yaw']-a['yaw'])*k,pit=a['pit']+(b['pit']-a['pit'])*k,rol=a.get('rol',z0)+(b.get('rol',z0)-a.get('rol',z0))*k,corpo=ar(*a['corpo'])+(ar(*b['corpo'])-ar(*a['corpo']))*k,giros={})
    for x in set(a.get('giros',{}))|set(b.get('giros',{})): p,q=a['giros'].get(x,(0,0,0)),b['giros'].get(x,(0,0,0)); r['giros'][x]=tuple(i+(j-i)*k for i,j in zip(p,q))
    return r
TROL=80*suv((US-10.5)/9.5)                                                    # em terra a ponta da cauda deita de lado: o leque fica aberto no chao
RB0=float(E.alt_baixo(0.)); PC_=np.where(US>-1.6,PCH,0.)
# ---------- terra
YS=perfil((-12.2,-3),(-8,-9),(-4.5,1),(-1.5,13),(1.5,-6),(5,-52),(8.5,-20),(12,50),(15.5,46),(19,-26),(22,-52),(25.8,-50))
def terra(t=0.,T=4.,sobe=1.,abre=0.,boca=0.,cabyaw=0.,cabpit=0.,vida=1.):
    w=2*np.pi*t/T; r=1.3*np.sin(w)*vida; pit=pescoco(50*sobe+r,24*sobe,-9+cabpit-r*.8)+PC_; yaw=YS*(1+.012*np.sin(w)*vida)+np.where(US<-5,suv((-5-US)/3.5),0)*(cabyaw+3.5*np.sin(w)*vida)
    return dict(yaw=yaw,pit=pit,rol=TROL,corpo=(0,0,RB0+.02*np.sin(w)*vida),giros=soma(leques(t,T,abre,vida,boca,nadE=(-50,18),n=1,nv=.5),LequeNucaA=(25*sobe,0,0),LequeNucaB=(23*sobe,0,0)))
def p_terra(t): 
    c=terra(t); c['giros']['Lingua']=(0,0,0); return c
def desliza(T,lam,A0,A1,top,cab,abre,nad,boca=0.):
    A=perfil((-12.2,3),(-7,4),(-2,A0*.8),(0,A0),(5,A1*.86),(12,A1),(21,A1*1.08),(25.8,A1*1.25))
    def f(t):
        y=onda(t,T,A,lam); w=2*np.pi*t/T; pit=pescoco(top+1.5*np.sin(2*w),top*.5,cab-1.*np.sin(2*w))+PC_
        yc=float(np.interp(0,US,y)); x=-np.sin(rad(A0))*lam/(2*np.pi)*np.cos(-w)*.75                 # o assento acompanha a propria curva
        c=dict(yaw=y,pit=pit,rol=-y*.10*suv((US+6)/3)+TROL,corpo=(-x*(-1),0,RB0),giros=leques(t,T,abre,1.,boca,nadE=nad,nv=.5,lev=.6)); 
        P,_,_=curva(c['yaw'],c['pit'],c['rol'],c['corpo']); return c
    return f
# ---------- agua
def nado(T,lam,A,top,mid,cab,abre,nad,cauda_pit=0.,boca=0.,vert=1.5,fnad=0.,z=0.,rolo=.12):
    A=perfil(*A); cp=perfil((-1,0),(5,.35),(12,1),(18,.8),(25.8,.2))*cauda_pit
    def f(t):
        w=2*np.pi*t/T; y=onda(t,T,A,lam); pit=pescoco(top+1.2*np.sin(w),mid,cab-1.0*np.sin(w))+cp+vert*np.sin(2*np.pi*(US/lam-t/T)*1.+1.1)*suv((US+1)/6)
        g=leques(t,T,abre,1.,boca,nadE=(nad[0]+fnad*np.sin(w),nad[1]+fnad*.5*np.cos(w)))
        # leque da cauda atrasa em relacao a ponta do corpo
        yl=float(A[-1]*np.sin(2*np.pi*(24.5/lam-t/T)-.7))*.35; soma(g,LequeCauda=(0,0,yl))
        # a cabeca fica firme: o deslocamento lateral do assento compensa
        x=float(np.interp(0,US,A))*np.pi/180*lam/(2*np.pi)*np.cos(w)*.8
        return dict(yaw=y,pit=pit,rol=y*rolo*suv((US+2)/5),corpo=(x,0,Z0+z+.10*np.sin(w+.6)),giros=g)
    return f
nado_parado=nado(4.0,21,[(-12.2,2),(-7,3),(-2,3.5),(0,4),(5,10),(12,22),(21,30),(25.8,36)],47,20,-8,0.,(10,8),cauda_pit=17,vert=3.5,fnad=13)
nado_sup=nado(.9,20,[(-12.2,1.2),(-7,2),(-2,4),(0,6),(5,14),(12,26),(21,37),(25.8,42)],38,14,-5,0.,(8,28),cauda_pit=8,vert=2.0)
nado_rap=nado(.5,22,[(-12.2,1),(-7,1.2),(-2,2.5),(0,4),(5,10),(12,19),(21,29),(25.8,34)],27,8,-3,-.55,(4,46),cauda_pit=5,vert=1.2)
fundo_parado=nado(4.0,21,[(-12.2,3),(-7,5),(-2,5),(0,5),(5,11),(12,20),(21,27),(25.8,33)],7,4,-2,0.,(6,6),cauda_pit=3,vert=5,fnad=16)
fundo=nado(1.0,20,[(-12.2,1.5),(-7,3),(-2,5),(0,7),(5,15),(12,26),(21,37),(25.8,42)],3,1,-1,-.2,(4,30),vert=2.2)
fundo_rap=nado(.48,24,[(-12.2,1),(-7,1.5),(-2,3),(0,4.5),(5,11),(12,20),(21,30),(25.8,35)],1,0,0,-.9,(0,52),vert=1.0)
def bossa(t,v,u0,larg,g):
    """curva vertical que corre da cabeca para a cauda"""
    return g*np.exp(-((US-(u0+v*t))/larg)**2)
def mergulhar(t,T=1.5):
    k=suv(t/T/.8); a=nado_sup(t); b=fundo(t); c=mist(a,b,suv(t/.7)); env=np.sin(np.pi*min(1,t/T))**.7; c['pit']=c['pit']+env*(bossa(t,24,-12,5.5,-50)+bossa(t,24,-20,6.5,9)); c['corpo']=c['corpo']+ar(0,0,1.0*np.sin(np.pi*min(1,t/.9))*(t<.9)); soma(c['giros'],LequeCaudaC=(8*env,0,0),LequeCaudaB=(-8*env,0,0)); return c
def emergir(t,T=1.4):
    a=fundo(t); b=nado_sup(t+(.9*2-T)%.9); c=mist(a,b,suv((t-.35)/(T-.4))); env=np.sin(np.pi*min(1,t/T))**.7; c['pit']=c['pit']+env*(bossa(t,24,-12,5.5,42)+bossa(t,24,-21,6.5,-14)); k=np.sin(np.pi*np.clip((t-.2)/.9,0,1)); soma(c['giros'],LequeNucaA=(10*k,0,0),CristaCabeca=(8*k,0,0),BochechaE=(0,0,-12*k),BochechaD=(0,0,12*k),Mandibula=(16*k,0,0)); return c
# ---------- ataques
def bote(t,base,av=2.4,T=1.0):
    """bote do pescoco: recolhe em S, dispara, fecha a boca, volta"""
    r=spl(t,[(0,0),(.24,1),(.40,-.75),(.50,-.85),(.72,-.2),(T,0)]); c=base(0. if False else t); b=spl(t,[(0,0),(.18,10),(.31,44),(.39,40),(.445,3),(.55,0),(T,0)])
    rec=max(r,0); est=max(-r,0); c=dict(c); pn=pescoco(66,-14,-4) ; pe=pescoco(17,9,-6); k=1; c['pit']=np.where(US<-1.2,c['pit']+(pn-c['pit'])*rec*.85+(pe-c['pit'])*est,c['pit'])
    c['corpo']=ar(*c['corpo'])+ar(0,.9*rec-av*est,0); g=c['giros']; ab=max(rec,.8*np.sin(np.pi*np.clip((t-.2)/.5,0,1))); soma(g,Mandibula=(float(b),0,0),Lingua=(float(-b*.12),0,0),LequeNucaA=(11*ab,0,0),LequeNucaB=(-5*ab,0,0),CristaCabeca=(10*ab,0,0),BochechaE=(0,0,-18*ab),BochechaD=(0,0,18*ab)); sac=np.exp(-max(0,t-.45)*9)*np.sin((t-.45)*46)*(t>.45); c['yaw']=c['yaw']+np.where(US<-4,suv((-4-US)/4),0)*sac*8; return c
def ameaca(t,T=2.0):
    k=float(ch(t,[(0,0),(.4,1),(1.5,1),(T,0)])); c=terra(t,T); tr=np.sin(t*62)*k*(.35<t<1.45); pa=pescoco(70,8,-14); c['pit']=np.where(US<-1.2,c['pit']+(pa-c['pit'])*k*.9,c['pit']); c['yaw']=c['yaw']+np.where(US<-5,suv((-5-US)/4),0)*(tr*1.0+k*7*np.sin(2*np.pi*t/T*1.))+k*bossa(0,0,19,5,14)*np.sin(2*np.pi*t*3.0/T*2); g=leques(t,T,1.0*k,1.,42*k*float(ch(t,[(0,0),(.35,.35),(.6,1),(1.35,1),(1.6,0)])),nadE=(-50-14*k,18-34*k),cauda=k,lev=1.)
    soma(g,Lingua=(-6*k+tr*1.5,0,0),LequeNucaA=(tr*1.2,tr*1.0,0),LequeNucaB=(tr*1.0,-tr*1.0,0),BochechaE=(0,0,tr*2.0),BochechaD=(0,0,-tr*2.0)); c['giros']=g; return c
def reacao(t,base,T=.5):
    k=np.sin(np.pi*np.clip(t/T,0,1)**.55)*np.exp(-t*2.0)*1.6; c=dict(base(t)); w=np.where(US<-1,suv((-1-US)/5),0); c['yaw']=c['yaw']+w*26*k-bossa(0,0,7,5,10)*k; c['pit']=c['pit']+w*(7*k); c['corpo']=ar(*c['corpo'])+ar(-.35*k,.55*k,0); soma(c['giros'],Mandibula=(20*k,0,0),LequeNucaA=(3*k,6*k,0),LequeNucaB=(3*k,8*k,0),CristaCabeca=(-8*k,5*k,0),BochechaE=(0,0,8*k),BochechaD=(0,0,-8*k)); return c
def atordoado(t,T=2.4):
    w=2*np.pi*t/T; c=terra(t,T,sobe=.62,vida=.6); w1=np.where(US<-1,suv((-1-US)/6),0); c['yaw']=c['yaw']+w1*17*np.sin(w); c['pit']=c['pit']+w1*(5*np.cos(w)-14)+np.where(US<-8,-10,0)*suv((-8-US)/1.5); c['rol']=TROL+w1*15*np.cos(w-.5); g=leques(t,T,-.7,1.6,13+3*np.sin(w),nadE=(-46,12),nv=.4); soma(g,Lingua=(5,0,4*np.sin(w))); c['giros']=g; return c
def comer(t,T=2.4):
    w=2*np.pi*t/T; c=terra(t,T,sobe=.0,vida=.5); p2=perfil((-12.2,-30),(-9.0,-24),(-7,-16),(-5,10),(-3,26),(-1.2,0)); pux=max(0,np.sin(w*1))**2; morde=np.abs(np.sin(w*2)); c['pit']=np.where(US<-1.2,p2*(1+.0*pux)+pux*perfil((-12.2,12),(-8,12),(-5,7),(-1.2,0)),c['pit']); w1=np.where(US<-4,suv((-4-US)/5),0); c['yaw']=c['yaw']+w1*(9*np.sin(w)+4*np.sin(3*w)*pux); g=leques(t,T,-.35,1.2,4+15*morde*(1-.5*pux),nadE=(-50,16),nv=.4); soma(g,Lingua=(-4*morde,0,0)); c['giros']=g; return c
# correnteza: abre os leques e varre com a cauda
def correnteza(t,T=1.8):
    c=terra(t,T); k=float(ch(t,[(0,0),(.45,1),(1.3,1),(T,0)])); v=float(spl(t,[(0,0),(.5,-1),(.92,1.05),(1.25,.55),(T,0)])); vv=float(spl(max(0,t-.09),[(0,0),(.5,-1),(.92,1.05),(1.25,.55),(T,0)]))
    var=perfil((1,0),(6,18),(12,34),(18,40),(25.8,46)); c['yaw']=np.where(US>1,c['yaw']*(1-.75*k)-var*(v*.6+vv*.4)*1.25*suv((US-1)/4),c['yaw']); pa=pescoco(56,26,2); c['pit']=np.where(US<-1.2,c['pit']+(pa-c['pit'])*k,c['pit'])-k*perfil((4,0),(9,14),(15,30),(20,10),(25.8,-4)); c['rol']=TROL*(1-.92*k); g=leques(t,T,1.0*k,1.,30*float(ch(t,[(0,0),(.5,.2),(.8,1),(1.2,.8),(1.5,0)])),nadE=(-50-12*k,18-30*k),cauda=1.2*k,lev=1.); soma(g,LequeCauda=(0,0,16*(vv-v)*3)); c['giros']=g; return c
# investida (laco) e fim
def investida(t,T=.5):
    c=nado(T,26,[(-12.2,.6),(-7,1),(-2,1.5),(0,2),(5,5),(12,10),(21,17),(25.8,22)],2,1,-1,-1.0,(-4,58),vert=.8,boca=9)(t); c['corpo']=ar(*c['corpo'])*ar(1,1,0)+ar(0,0,RB0); return c
def investida_fim(t,T=1.2):
    a=investida(t%.5); b=nado_parado(t-T); c=mist(a,b,suv((t-.45)/(T-.5))); e1=float(spl(t,[(0,0),(.16,1),(.42,.55),(.70,-.15),(T,0)])); alt=float(spl(t,[(0,0),(.34,5.0),(.78,-.35),(T,0)])); arco=perfil((-12.2,30),(-6,40),(0,46),(6,40),(13,24),(20,10),(25.8,0)); des=perfil((-12.2,-46),(-7,-30),(-1,-6),(5,16),(12,30),(20,26),(25.8,10)); k2=float(ch(t,[(.16,0),(.46,1),(.62,1),(.98,0)]))
    c['pit']=c['pit']*(1-.7*max(e1,k2) if max(e1,k2)>0 else 1)+arco*max(e1,0)*(1-k2)+des*k2; c['corpo']=ar(*c['corpo'])+ar(0,0,alt); g=c['giros']; q=float(ch(t,[(.04,0),(.2,1),(.6,1),(1.0,0)])); soma(g,LequeNucaA=(14*q,0,0),LequeNucaB=(-5*q,0,0),CristaCabeca=(12*q,0,0),BochechaE=(0,0,-22*q),BochechaD=(0,0,22*q),LequeCaudaC=(12*q,0,0),LequeCaudaB=(-12*q,0,0),Mandibula=(float(ch(t,[(0,0),(.12,34),(.30,38),(.36,2),(T,0)])),0,0),NadadeiraE=(0,-34*q,-28*q),NadadeiraD=(0,34*q,28*q)); return c
# ---------- espiral: o corpo anda por cima da propria trilha, entra pelo lado E do alvo e da as voltas (visto de cima: horario)
ALVO=ar(0,-11.0,0); RALVO=1.5; TE=1.1; U0F=20.4                             # U0F = ponto da cauda que fica na entrada da volta no fim
_P0=None; NEE,NED=(-10,68,40),(-20,75,40)
def trilha():
    """trilha no chao: para tras o S de quem esta parado; para a frente uma curva ate a entrada da volta (x=R, y do alvo)"""
    global _P0
    if _P0 is None:
        c=terra(0.); P,_,_=curva(c['yaw'],z0,z0,c['corpo']); tras=P[I0:][::-1,:2]; d=un(P[I0-1,:2]-P[I0+1,:2]); f=ar(RALVO+1.75,ALVO[1]); L=np.linalg.norm(f-P[I0,:2]); s=np.linspace(0,1,120)[1:,None]; B=(1-s)**3*P[I0,:2]+3*(1-s)**2*s*(P[I0,:2]+d*L*.38)+3*(1-s)*s**2*(f+ar(0,L*.38))+s**3*f; pts=np.concatenate([tras,B]); sc=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(pts,axis=0),axis=1))]); sc-=sc[len(tras)-1]; _P0=(pts,sc,float(sc[-1]))
    return _P0
ROLF=perfil((-12.2,10),(-4,16),(1.0,30),(5,62),(9,76),(14,82),(25.8,84)); EXC=perfil((-12.2,.75),(-8.4,.75),(-6.2,0),(25.8,0)); JP=np.arange(0,len(US),2)
def espiral_campos(q,aperto=.05,folga=.14):
    """q = quanto o corpo ja andou na trilha. -> yaw,pit,rol,corpo e o mapa s(u)"""
    pts,sc,se=trilha(); cp=np.ones(len(US)); Rr=RALVO+folga-aperto+RA*1.02; z=None
    for it in range(3):
        du=np.concatenate([[0],np.cumsum((cp[1:]+cp[:-1])/2*DU)]); s=q-(du-du[I0]); on=s>se; dphi=np.where(on,cp*DU/Rr,0.); fi=np.cumsum(dphi[::-1])[::-1]; ie=int(np.argmin(abs(s-se))) if s[0]>se else 0; dx=(Rr[ie]-(RALVO+1.75))*suv((s-se*.25)/(se*.75)); X=np.where(on,ALVO[0]+Rr*np.cos(fi),np.interp(s,sc,pts[:,0])+dx); Y=np.where(on,ALVO[1]-Rr*np.sin(fi),np.interp(s,sc,pts[:,1]))
        rl=np.radians(ROLF*suv((s-(se-7))/5.)); mb=np.sqrt((RB*np.cos(rl))**2+(RA*np.sin(rl))**2); mc_=np.sqrt((RC*np.cos(rl))**2+(RA*np.sin(rl))**2); x_,y_,b_,c_=X[JP],Y[JP],mb[JP],mc_[JP]; ra=RA[JP]; b_=b_+EXC[JP]*.5; zz=b_.copy(); n=len(JP)
        for i in range(n-1,-1,-1):
            j=np.arange(i+int(4.0/DU/2),n)
            if len(j)==0: continue
            dh=np.hypot(x_[j]-x_[i],y_[j]-y_[i]); so_=ra[j]+ra[i]+.05; m=dh<so_
            if m.any(): zz[i]=max(zz[i],(zz[j][m]+np.sqrt(np.maximum(1-(dh[m]/so_[m])**2,0))*(c_[j][m]+b_[i]+.24+EXC[JP][i]*.5)).max())
        uu=US[JP]; env=np.max(zz[None,:]-.50*np.maximum(abs(uu[:,None]-uu[None])-.0,0),1); env=np.maximum(env,b_); k=np.exp(-.5*(np.arange(-12,13)/4.5)**2); k/=k.sum(); e2=np.convolve(np.pad(env,12,'edge'),k,'valid'); e2=np.maximum(e2,b_); z=np.interp(US,uu,e2)
        dz=np.gradient(z,DU)/np.maximum(cp,.3); cp=1/np.sqrt(1+dz**2)
    P=np.stack([X,Y,z],-1); T=-np.gradient(P,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); yaw=np.degrees(np.unwrap(np.arctan2(T[:,0],-T[:,1])[::-1])[::-1]); yaw-=360*round(yaw[-1]/360); pit=np.degrees(np.arcsin(np.clip(T[:,2],-1,1))); k=np.exp(-.5*(np.arange(-8,9)/3.)**2); k/=k.sum(); lis=lambda a:np.convolve(np.pad(a,8,'edge'),k,'valid'); return lis(yaw),lis(pit),np.degrees(rl)+TROL*(1-suv((s-(se-7))/5.)),P[I0],s
CAB_E=dict(yaw=(0,-18,-48,-82,-104),pit=(None,46,40,2,-40))                  # pescoco no fim: sobe da volta de cima, dobra para dentro e olha o alvo de cima
def espiral_pose(t,aperto=.05,T=1.0,boca=20.,abre=.6,w=0.):
    y,p,r,co,s=espiral_campos(trilha()[2]+U0F,aperto); f=US<-4.0; d=-4.0-US; i=int(np.argmin(abs(US+4.0))); X_=[0,1.6,3.4,5.0,8.2]; yy=y.copy(); pp=p.copy(); yy[f]=y[i]+np.interp(d[f],X_,CAB_E['yaw']); pp[f]=np.interp(d[f],X_,[p[i]]+list(CAB_E['pit'][1:]))+2.5*np.sin(w); k=np.exp(-.5*(np.arange(-10,11)/4.)**2); k/=k.sum(); lis=lambda a:np.where(US<-2.5,np.convolve(np.pad(a,10,'edge'),k,'valid'),a); r=np.where(US<-2,r*suv((US+7)/5),r)
    return dict(yaw=lis(yy),pit=lis(pp),rol=r,corpo=co,giros=leques(t,T,abre,1.,boca,nadE=NEE,nadD=NED,nv=.15))
def espiral_entra(t,T=TE):
    ini=terra(0.); se=trilha()[2]; k=float(spl(t,[(0,0),(.16,.015),(.40,.27),(.80,.86),(1.0,.99),(T,1)])); q=k*(se+U0F); y,p,r,co,s=espiral_campos(q); anda=np.sin(np.pi*np.clip(k,0,1)); p=p+anda*(np.exp(-((US+5.0)/2.0)**2)*25-np.exp(-((US+9.6)/2.2)**2)*9); r=np.where(US<-2,r*suv((US+7)/5),r); b=dict(yaw=y,pit=p,rol=r,corpo=co,giros=leques(t,TE,-.45,1.,10+34*np.sin(np.pi*np.clip((t-.1)/.6,0,1)),nadE=NEE,nadD=NED,nv=.15)); c=mist(ini,b,suv(t/.24)); return mist(c,espiral_pose(0.),suv((t-.72)/(T-.72)))
def espiral_aperta(t,T=1.0):
    w=2*np.pi*t/T; c=espiral_pose(t,.05+.045*np.sin(w),T,20+9*np.sin(w),.6+.25*np.sin(w),w); c['rol']=c['rol']+4*(np.sin(2*np.pi*(US/14-t/T))-np.sin(2*np.pi*US/14)*0)*suv((US-1)/3)*np.sin(np.pi*t/T)**2; return c
def espiral_solta(t,T=1.0): return espiral_entra(TE*(1-suv(t/T)*.35-.65*np.clip(t/T,0,1)))
# ---------- enrolada em volta do ninho (centro = Raiz)
RN=4.4                                                                        # raio livre no meio; o ninho fica do lado D: centro em (-(RN+RA0),0)
RR_=RN+RA*1.03+3.4*suv((US-13)/9); YN=np.degrees(np.cumsum(DU/RR_)); YN=YN-YN[I0]; NINHO=ar(-(RN+float(E.raio(0.))*1.03),0,0)
def enrolada(t,T=5.0):
    w=2*np.pi*t/T; b=np.sin(w); pit=PCH.copy(); sob=perfil((-12.2,-6),(-10.4,-3),(-9.0,3),(-7.2,13),(-4.8,7),(-2.6,0)); pit=np.where(US<-2.6,sob+PCH*suv((US+6)/3)+.8*b*suv((-3-US)/3),pit); return dict(yaw=YN*(1+.003*b),pit=pit,rol=TROL,corpo=(0,0,RB0+.03*b),giros=leques(t,T,-.75,.8,0,nadE=(-30,75,30),nadD=(-30,75,30),nv=.3))
def enrolar(t,T=2.6):
    k=float(np.clip(t/(T-.1),0,1)); a=terra(t,4.) if t<T*.5 else terra(t,4.); b=enrolada(t-T); kf=suv(np.clip(k*1.75-np.where(US>0,(25.8-US)/25.8*.35,.35+(US+12.2)/12.2*.40),0,1)); c=mist(a,b,suv(k)); c['yaw']=a['yaw']+(b['yaw']-a['yaw'])*kf; return c
def desenrolar(t,T=2.2): return enrolar(2.6*(1-suv(t/T)))
# ---------- montar / desmontar: baixa e inclina o dorso para o lado
def montar(s,T=2.0,desce=False):
    def f(t):
        c=terra(t,T); k=float(ch(t,[(0,0),(.45,1),(1.25,1),(T,0)])) if not desce else float(ch(t,[(0,0),(.40,1),(1.05,1),(T,0)])); p=float(np.exp(-((t-(.82 if not desce else .55))/.12)**2)); w=np.where(US<-1,suv((-1-US)/6),0); c['pit']=np.where(US<-1.2,c['pit']*(1-.42*k),c['pit']); c['yaw']=c['yaw']-s*w*13*k; c['rol']=s*17*k*janela(-9,-2,4,12)+s*2.5*p*janela(-9,-2,4,12); c['corpo']=ar(*c['corpo'])+ar(s*.25*k,0,-.0*k-.05*p); c['giros']=leques(t,T,-.5*k,1.,0,nadE=(-50,18+40*k*(s>0)),nadD=(-50,18+40*k*(s<0)),nv=.5,lev=1.); return c
    return f
# ---------- morte
def morte(t,T=2.8):
    c0=terra(t,4.); q=float(ch(t,[(0,0),(.35,1),(.8,.35),(1.4,0)])); d=np.clip((t-.45-(US+12.2)*.022)/.85,0,1); d=suv(d); rl=np.clip((t-.62-(US+12.2)*.020)/.95,0,1); rl=suv(rl); mole=YS*.72+perfil((-12.2,26),(-8,14),(-4,-6),(0,0),(8,6),(16,-10),(25.8,12))
    pit=np.where(US<-1.2,c0['pit']*(1-d)+q*(np.where(US<-1.2,14,0)*suv((-1.2-US)/4)),c0['pit']*(1-d)); y=c0['yaw']*(1-d)+mole*d; b=max(0,np.sin(np.clip((t-1.55)/.35,0,1)*np.pi))*.10
    r=TROL+(96-TROL)*rl; re=np.interp(US,US,RB)*(1-0)+0; c=dict(yaw=y,pit=pit,rol=r,corpo=(.3*float(rl[I0]),0,(RB0*abs(np.cos(rad(r[I0])))+float(E.raio(0))*abs(np.sin(rad(r[I0]))))+b)); lim=PCH*np.cos(rad(np.minimum(r,90)))+np.degrees(np.arcsin(np.clip(-np.gradient(RA,DU),-1,1)))*np.sin(rad(np.minimum(r,90))); c['pit']=np.where(US<-1.2,c['pit']+lim*d*(US>-9),lim); k=suv(t/1.6)
    g=leques(t,4.,-.55*k+.6*q*(1-k),1-k,30*q+(15)*k,nadE=(-50,18),nadD=(-50+40*k,18+20*k)); soma(g,Lingua=(6*k,0,9*k),NadadeiraE=(0,14*k,20*k),BochechaE=(0,0,26*k)); g['NadadeiraE']=tuple(ar(*g['NadadeiraE'])*(1-k)+ar(30,60,0)*k); c['giros']=g; return c
def morto(t): return morte(2.8)
CHAO=set('TerraParada Deslizar DeslizarRapido Mordida EspiralEntra EspiralAperta EspiralSolta Correnteza Ameaca ReacaoGolpe Atordoado Comer Enrolada Enrolar Desenrolar Montar_E Montar_D Desmontar_E Desmontar_D Morte Morto'.split())
if __name__=='__main__':
    so=sys.argv[1:]; q=lambda n:not so or n in so
    def G(n,*a,**k):
        if q(n): grava(n,*a,chao=n in CHAO,**k)
    G('TerraParada',4.0,p_terra,True)
    G('Deslizar',1.5,desliza(1.5,14.5,15,38,42,-7,0.,(-48,26)),True,8.5)
    G('DeslizarRapido',.8,desliza(.8,16,11,30,30,-4,-.5,(-46,34)),True,18.0)
    G('NadoParado',4.0,nado_parado,True,agua=AG)
    G('Nado',.9,nado_sup,True,18.0,agua=AG)
    G('NadoRapido',.5,nado_rap,True,36.0,agua=AG)
    G('FundoParado',4.0,fundo_parado,True); G('Fundo',1.0,fundo,True,16.0); G('FundoRapido',.4667,fundo_rap,True,42.0)
    G('Mergulhar',1.5,mergulhar,eventos=dict(entra=.25,submerso=1.1),agua=AG); G('Emergir',1.4,emergir,eventos=dict(sai=.35),agua=AG)
    G('Mordida',1.0,lambda t:bote(t,terra),eventos=dict(preparo=.2,dano=.43)); G('MordidaMov',.9,lambda t:bote(t,nado_sup,av=0.,T=.9),eventos=dict(preparo=.2,dano=.43),agua=AG)
    G('EspiralEntra',TE,espiral_entra,eventos=dict(agarra=.62)); G('EspiralAperta',1.0,espiral_aperta,True,eventos=dict(aperto=.25)); G('EspiralSolta',1.0,espiral_solta,eventos=dict(solta=.12))
    G('Investida',.5,investida,True,40.0); G('InvestidaFim',1.2,investida_fim,eventos=dict(salta=.06,dano=.34,cai=.78),agua=AG)
    G('Correnteza',1.8,correnteza,eventos=dict(abre=.4,varre=.55,onda=.9)); G('Ameaca',2.0,ameaca,eventos=dict(rugido=.5))
    G('ReacaoGolpe',.5333,lambda t:reacao(t,terra,.5333)); G('ReacaoGolpeMov',.5333,lambda t:reacao(t,nado_sup,.5333))
    G('Atordoado',2.4,atordoado,True); G('Comer',2.4,comer,True)
    G('Enrolada',5.0,enrolada,True); G('Enrolar',2.6,enrolar); G('Desenrolar',2.2,desenrolar)
    G('Montar_E',2.0,montar(1),eventos=dict(sobe=.82)); G('Montar_D',2.0,montar(-1),eventos=dict(sobe=.82)); G('Desmontar_E',1.6,montar(1,1.6,True),eventos=dict(desce=.55)); G('Desmontar_D',1.6,montar(-1,1.6,True),eventos=dict(desce=.55))
    G('Morte',2.8,morte,eventos=dict(cai=1.15)); G('Morto',1.0,morto,True)
    ar_=AQ+'/anim/relatorio.json'; R=json.load(open(ar_)) if os.path.exists(ar_) else {}; R.update({r['nome']:r for r in REL}); json.dump(R,open(ar_,'w'),indent=1)
