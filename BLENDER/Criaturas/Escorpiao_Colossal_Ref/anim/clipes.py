"""Todos os movimentos do Escorpiao Colossal. python anim/clipes.py [nomes] -> anim/json/*.json"""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from motor import *
from math import pi, sin, cos
S2=lambda x:sin(2*pi*x); C2=lambda x:cos(2*pi*x); L=lambda a,b,k:np.asarray(a,float)+(np.asarray(b,float)-np.asarray(a,float))*k; qs=set(sys.argv[1:]); quer=lambda n:not qs or n in qs
# pes parados: um pouco mais abertos que o modelo (planta larga e firme)
PE={}
for k in PERNAS:
    s=1 if k[1]=='E' else -1; PE[k]=ar(*{'1':(8.3*s,-4.3,0),'2':(9.35*s,-.75,0),'3':(9.45*s,3.55,0),'4':(8.25*s,7.7,0)}[k[0]])
CB=[45,78,106,135,166,211]                                                  # cauda em repouso
CALTA=[56,86,110,136,166,212]; CLONGA=[30,58,88,122,160,210]
def braco(d=(0,0,0),yaw=0,pit=0,rol=0,ded=0,polo=None): r=dict(d=d,yaw=yaw,pit=pit,rol=rol,ded=ded); r.update({'polo':polo} if polo else {}); return r
def mistura(a,b,k): return {x:(L(a[x],b.get(x,a[x]),k) if x!='polo' else L(a[x],b.get(x,a[x]),k)) for x in a}
B0=braco((0,0,.15),0,2,0,0); BALTO=braco((.6,.4,1.5),10,18,0,14); 
def onda(base,t,T,amp=(1,1.5,2,2.5,3,4),f0=0.,atr=.09): return [b+a*S2(t/T-f0-atr*i) for i,(b,a) in enumerate(zip(base,amp))]
def ondal(t,T,amp=(1,1.6,2.4,3.2,4,5),f0=0.,atr=.09): return [a*S2(t/T-f0-atr*i) for i,a in enumerate(amp)]
# ------------------------------------------------------------------ parados
if quer('Repouso'):
    T=4.0
    def f(t):
        r=S2(t/T); m=S2(2*t/T); return dict(corpo=(.05*S2(t/T+.2),0,-.10+.09*r),rot=(.5*S2(t/T+.1),.4*S2(t/T+.3),0),pes=PE,cauda=onda(CB,t,T),lado=ondal(t,T),bE=braco((0,.05*r,.10+.12*S2(t/T-.1)),1.5*S2(t/T),1.5*S2(t/T-.15),0,3+3*S2(t/T-.2)),bD=braco((0,.05*r,.10+.12*S2(t/T-.3)),1.5*S2(t/T-.25),1.5*S2(t/T-.4),0,3+3*S2(t/T-.55)),quel=(3*m,4*S2(2*t/T-.2)))
    grava('Repouso',T,f,True)
if quer('RepousoAlerta'):
    T=2.4
    def f(t): r=S2(t/T); return dict(corpo=(0,.15,.42+.07*r),rot=(-3+.5*S2(t/T+.1),.5*S2(t/T+.3),0),pes=PE,cauda=onda(CALTA,t,T,(.8,1.2,1.8,2.4,3,5)),lado=ondal(t,T,(1,2,3,3.5,4,4)),bE=braco((.5,.2,.95+.12*S2(t/T-.1)),9+2*r,12+2*S2(t/T-.15),0,15+4*S2(2*t/T)),bD=braco((.5,.2,.95+.12*S2(t/T-.45)),9+2*S2(t/T-.4),12+2*S2(t/T-.5),0,15+4*S2(2*t/T-.3)),quel=(6+5*S2(2*t/T),6*S2(2*t/T-.2)))
    grava('RepousoAlerta',T,f,True)
# ------------------------------------------------------------------ marchas (tetrapode alternado: E1 E3 D2 D4 | D1 D3 E2 E4)
FASE={'1E':0.,'3E':.06,'2D':.03,'4D':.09,'1D':.5,'3D':.56,'2E':.53,'4E':.59}
def marcha(nome,T,vel,duty,alt,corpo,giro=0.,pe=PE,encolhe=0.,cav=True):
    """vel=(vx,vy) do escorpiao; giro graus/s (+ = para o lado E)"""
    T=round(T*FPS)/FPS; vx,vy=vel; w=rad(giro)
    def chao(t,p): return ar(-vx-(-w*p[1]),-vy-(w*p[0]),0)                    # velocidade do chao vista da raiz
    def dep(p,dt):                                                          # onde o ponto do chao p vai estar daqui a dt
        a=-giro*dt; q=Rz(a)@(p-0); return q+ar(-vx*dt,-vy*dt,0)
    def ap(k,t): return (t/T-FASE[k])%1.<duty
    def f(t):
        pes={}
        for k in PERNAS:
            p=(t/T-FASE[k])%1.; c=pe[k]; 
            if p<duty: q=dep(c,(p-duty/2)*T)
            else:
                s=(p-duty)/(1-duty); a,b=dep(c,duty*T/2),dep(c,-duty*T/2); h=(1-duty)*T; va=(dep(c,duty*T/2+.001)-a)/.001; e=s*s*s*(s*(6*s-15)+10); m=(s*(1-s)**2)*h*.55; m2=(s*s*(s-1))*h*.55; q=a+(b-a)*e+va*m+va*m2; q[2]=alt*(sin(pi*s)**1.15)*(1.15-.3*s)
            pes[k]=q
        c=corpo(t/T); c['pes']=pes; return c
    grava(nome,T,f,True,round(float(np.hypot(vx,vy)) if vel!=(0,0) else 0.,2),None,ap,chao,cav=cav); REL[-1]['giro']=giro
def corpo_andar(alt=.10,bz=.09,sw=.07,yaw=1.6,rx=0.,cauda=CB,ab=1.,br=B0,qa=3,am=1.):
    def c(p):
        E=mistura(br,br,0); D=mistura(br,br,0); E['d']=E['d']+ar(.05*S2(p),.30*am*S2(p+.05),.16*am*S2(2*p)); D['d']=D['d']+ar(.05*S2(p+.5),.30*am*S2(p+.55),.16*am*S2(2*p+.5)); E['pit']=E['pit']+2*am*S2(2*p-.1); D['pit']=D['pit']+2*am*S2(2*p-.1); E['yaw']=E['yaw']+1.5*S2(p); D['yaw']=D['yaw']+1.5*S2(p+.5); E['ded']=E['ded']+2*S2(p); D['ded']=D['ded']+2*S2(p+.5)
        return dict(corpo=(sw*S2(p+.1),0,alt+bz*S2(2*p+.15)),rot=(rx+.7*am*S2(2*p+.3),.9*am*S2(p+.2),yaw*S2(p)),cauda=[b+a*S2(2*p-.12*i) for i,(b,a) in enumerate(zip(cauda,(.8,1.2,1.6,2.1,2.6,3.4)))],lado=[-a*am*S2(p-.07*i) for i,a in enumerate((1.6,2.6,3.6,4.6,5.4,6.2))],bE=E,bD=D,quel=(qa*S2(p),qa*S2(p+.3)))
    return c
BAND=braco((-.15,-.1,.65),-2,8,0,2); BCOR=braco((-.45,.35,1.0),-7,14,0,-3)
def aberto(y,x): return {k:ar(x[int(k[0])-1]*(1 if k[1]=='E' else -1),y[int(k[0])-1],0) for k in PERNAS}
PEC=aberto((-5.2,-1.3,3.7,8.4),(8.2,9.5,9.6,8.2)); PER=aberto((-5.6,-1.5,3.9,9.0),(7.9,9.6,9.7,7.9))   # leque aberto: pernas vizinhas nao se encostam
if quer('Andar'): marcha('Andar',.64,(0,-8.5),.60,1.25,corpo_andar(br=BAND),pe=PEC)
if quer('Corrida'): marcha('Corrida',.34,(0,-19.),.48,1.55,corpo_andar(.28,.13,.08,2.2,2.5,CLONGA,br=BCOR,am=1.5),pe=PER)
if quer('AndarTras'): marcha('AndarTras',.76,(0,6.),.62,1.15,corpo_andar(.15,br=BALTO,cauda=CALTA),pe=PEC)
if quer('AndarDeLadoE'): marcha('AndarDeLadoE',.66,(7.5,0),.58,1.25,corpo_andar(.12,.08,.10,.8,br=BAND),pe=PEC)
if quer('AndarDeLadoD'): marcha('AndarDeLadoD',.66,(-7.5,0),.58,1.25,corpo_andar(.12,.08,.10,.8,br=BAND),pe=PEC)
if quer('VirarE'): marcha('VirarE',.52,(0,0),.60,1.1,corpo_andar(.10,br=BAND),50.,PER)
if quer('VirarD'): marcha('VirarD',.52,(0,0),.60,1.1,corpo_andar(.10,br=BAND),-50.,PER)
if quer('Vadear'):
    c0=corpo_andar(1.05,.12,.12,1.4,-2.,CALTA,br=braco((.25,.45,2.2),4,20,0,6),am=1.); marcha('Vadear',.88,(0,-5.6),.62,2.2,c0,pe=PER)
# ------------------------------------------------------------------ passos de apoio nos golpes
def passo(t,k,t0,t1,de,pa,alt=.9):
    if t<=t0: return ar(*de)
    if t>=t1: return ar(*pa)
    s=(t-t0)/(t1-t0); q=L(de,pa,su(s)); q[2]+=alt*sin(pi*s); return q
def pes_passos(t,ev,ini=PE):
    """ev: lista (perna, t0, t1, deslocamento final)"""
    r={k:v.copy() for k,v in ini.items()}; apo={k:True for k in PERNAS}
    for k,t0,t1,d in ev:
        r[k]=passo(t,k,t0,t1,r[k],r[k]+ar(*d)); 
        if t0<t<t1: apo[k]=False
    return r,apo
def golpe(nome,dur,fn,ev=(),eventos=None,ini=PE,loop=False,cav=True):
    def f(t): c=fn(t); c.setdefault('pes',pes_passos(t,ev,ini)[0]); return c
    grava(nome,dur,f,loop,0.,eventos,lambda k,t:pes_passos(t,ev,ini)[1][k],cav=cav)
# pinca: abre, puxa para tras, estica e FECHA no alvo
def braco_pinca(t,imp,parte=False):
    """quadros do braco que ataca"""
    a=imp-.17; z=((0,0,0,.15,0,2,0),(.14,.9,1.3,1.1,22,14,30),(a,1.0,1.5,1.2,26,14,38),(imp,-.75,-2.35,.65,-9,9,14),(imp+.05,-.85,-2.45,.55,-12,7,-9),(imp+.17,-.7,-2.1,.6,-9,8,-9),(imp+.44,0,0,.15,0,2,0))
    v=spl(t,[(x[0],x[1:]) for x in z]) ; return braco(tuple(v[:3]),v[3],v[4],0,v[5]) 
def bpk(pts,t,ease=spl):
    v=ease(t,[(p[0],p[1:]) for p in pts]); return braco(tuple(v[:3]),v[3],v[4],v[5],v[6],None)
PIN=lambda i:[(0,0,0,.15,0,2,0,0),(i-.22,1.05,1.35,1.15,22,15,0,36),(i-.12,1.05,1.45,1.15,24,15,0,40),(i,-.75,-2.5,.55,-10,8,0,16),(i+.05,-.9,-2.6,.45,-13,6,0,-10),(i+.18,-.8,-2.2,.5,-11,7,0,-10),(i+.50,0,0,.15,0,2,0,0)]
OUT=lambda i:[(0,0,0,.15,0,2,0,0),(i-.15,.15,.5,.7,4,8,0,8),(i+.05,.35,.9,.8,8,10,0,12),(i+.45,0,0,.15,0,2,0,0)]
def corpo_pinca(t,i,s):
    v=spl(t,[(0,(0,0,0,0,0,0)),(i-.14,(0,.75,.05,-2.5,0,-9*s)),(i,(.35*s,-1.55,-.10,3.5,-1.5*s,11*s)),(i+.10,(.35*s,-1.7,-.12,3.5,-1.5*s,12*s)),(i+.52,(0,0,0,0,0,0))]); return tuple(v[:3]),(v[3],v[4],v[5])
for n,s in (('PincaE',1),('PincaD',-1)):
    if quer(n):
        i=.36
        def f(t,s=s):
            cp,rt=corpo_pinca(t,i,s); a,b=bpk(PIN(i),t),bpk(OUT(i),t); k=spl(t,[(0,(0,)),(i-.1,(-8,)),(i+.06,(4,)),(i+.5,(0,))])[0]; return dict(corpo=cp,rot=rt,cauda=[x+k*g for x,g in zip(CB,(.3,.5,.8,1,1.1,1.2))],lado=[-rt[2]*g for g in(.2,.4,.6,.8,.9,1.)],bE=a if s>0 else b,bD=b if s>0 else a,quel=(8*su(t/i)*(1-su((t-i)/.4)),0))
        l,o=('E','D') if s>0 else ('D','E'); golpe(n,.93,f,[('1'+l,.10,.34,(0,-1.7,0)),('2'+o,.14,.36,(0,-1.5,0)),('1'+l,.52,.74,(0,1.7,0)),('2'+o,.58,.82,(0,1.5,0))],{'dano':i})
PARADO=lambda t:dict(pes=PE,cauda=CB,bE=B0,bD=B0)
for n,s in (('PincaMov',-1),('PincaMovE',1)):
    if quer(n):
        i=.30
        def f(t,s=s): a,b=bpk(PIN(i),t),bpk(OUT(i),t); c=PARADO(t); c.update(bE=a if s>0 else b,bD=b if s>0 else a); return c
        golpe(n,.80,f,(),{'dano':i})
# ferrao: recua a cauda, passa POR CIMA do cavaleiro e crava la na frente
FP=[34,66,104,140,165,196]; FA=[80,128,140,160,200,222]; FG=[80,136,141,178,220,232]
if quer('Ferrao'):
    i=.56
    def f(t):
        a=spl(t,[(0,CB+[0]),(.26,FP+[0]),(.40,[33,64,103,141,164,190]+[0]),(.49,[66,112,136,152,178,205]+[.35]),(i,FG+[.58]),(i+.08,[80,135,140,177,221,234]+[.55]),(i+.24,[72,118,132,154,186,216]+[.25]),(i+.62,CB+[0])]); v=spl(t,[(0,(0,0,0,0)),(.26,(0,1.5,-.25,-6)),(.40,(0,1.7,-.30,-7)),(i,(0,-5.7,.80,19)),(i+.12,(0,-5.9,1.05,19)),(i+.30,(0,-3.4,0,8)),(i+.66,(0,0,0,0))]); b=spl(t,[(0,(0,0,.15,0,2,0,0)),(.40,(1.0,.1,1.7,20,18,0,26)),(i,(1.3,.4,1.9,30,20,0,30)),(i+.12,(1.3,.4,1.9,30,20,0,30)),(i+.66,(0,0,.15,0,2,0,0))])
        q=braco(tuple(b[:3]),*b[3:]); return dict(corpo=tuple(v[:3]),rot=(v[3],0,0),cauda=list(a[:6]),estica=a[6],bE=q,bD=q,quel=(10*su(t/.4)*(1-su((t-.42)/.12)),-4*su((t-.42)/.12)*(1-su((t-.9)/.3))))
    ev=[('1E',.36,.54,(0,-3.6,0)),('1D',.38,.56,(0,-3.6,0)),('2E',.40,.56,(0,-3.6,0)),('2D',.38,.55,(0,-3.6,0)),('3E',.41,.57,(0,-3.4,0)),('3D',.43,.58,(0,-3.4,0)),('4E',.42,.57,(-.5,-3.2,0)),('4D',.40,.56,(.5,-3.2,0)),('4D',.76,.94,(-.5,3.2,0)),('4E',.80,.98,(.5,3.2,0)),('3E',.84,1.02,(0,3.4,0)),('3D',.88,1.06,(0,3.4,0)),('2D',.92,1.10,(0,3.6,0)),('2E',.96,1.14,(0,3.6,0)),('1E',1.0,1.18,(0,3.6,0)),('1D',1.04,1.22,(0,3.6,0))]
    golpe('Ferrao',1.26,f,ev,{'preparo':.40,'dano':i})
if quer('FerraoMov'):
    i=.50
    def f(t):
        a=spl(t,[(0,CB+[0]),(.24,FP+[0]),(.34,[33,64,103,141,164,190]+[0]),(.43,[64,108,136,150,176,206]+[.3]),(i,[72,126,146,150,202,246]+[.58]),(i+.07,[72,125,145,150,203,248]+[.55]),(i+.22,[66,110,132,150,184,220]+[.25]),(i+.52,CB+[0])]); c=PARADO(t); c.update(cauda=list(a[:6]),estica=a[6]); return c
    golpe('FerraoMov',1.05,f,(),{'preparo':.34,'dano':i})
# pincas esmagadoras
GA=[0,-1.35,-2.35,.75,-13,9,0,-2]; 
PEA={k:v+ar(0,{'1':-1.2,'2':-.9,'3':0,'4':0}[k[0]],0) for k,v in PE.items()}
if quer('PincasAgarra'):
    i=.38
    def f(t): b=bpk([(0,0,0,.15,0,2,0,0),(.20,1.2,.5,1.75,24,20,0,38),(.26,1.2,.5,1.8,25,20,0,42),(i,-.75,-2.3,.85,-6,9,0,10),(i+.05,-.85,-2.4,.8,-8,8,0,-4),(.62,-.8,-2.35,.8,-7.5,9,0,-2)],t); v=spl(t,[(0,(0,0,0,0)),(.24,(0,.9,.1,-4)),(i,(0,-1.7,-.15,4)),(.62,(0,-1.5,.05,2))]); k=su(t/.62); return dict(corpo=tuple(v[:3]),rot=(v[3],0,0),cauda=[x+y for x,y in zip(L(CB,CALTA,k),(0,0,-3*sin(pi*k),-5*sin(pi*k),0,0))],bE=b,bD=b,quel=(14*k,0))
    golpe('PincasAgarra',.62,f,[('1E',.12,.34,(0,-1.2,0)),('1D',.16,.37,(0,-1.2,0)),('2E',.20,.40,(0,-.9,0)),('2D',.24,.44,(0,-.9,0))],{'agarra':i})
if quer('PincasAperta'):
    T=1.0
    def f(t):
        a=max(0,S2(t/T-.05))**.6 if S2(t/T-.05)>0 else 0.; b=braco((-.8-.12*a,-2.35+.35*a,.8+.05*a),-7.5-1.2*a,9,0,-2-6*a); tr=.05*S2(6*t/T)*a; return dict(corpo=(tr,-1.5+.25*a,.05-.12*a),rot=(2+1.5*a,.5*S2(2*t/T)*a,0),cauda=[x+y*a for x,y in zip(CALTA,(1,2,3,4,5,8))],lado=ondal(t,T,(.5,1,1.5,2,2.5,3)),bE=b,bD=b,quel=(14+6*S2(2*t/T),8*S2(2*t/T-.2)))
    golpe('PincasAperta',T,f,(),{'aperto':.30},PEA,True)
if quer('PincasSolta'):
    def f(t): b=bpk([(0,-.8,-2.35,.8,-7.5,9,0,-2),(.10,-.9,-1.9,.75,-8.5,8,0,-7),(.24,1.1,-1.0,1.7,22,20,0,34),(.36,1.2,-.7,1.4,24,18,0,30),(.66,0,0,.15,0,2,0,0)],t); v=spl(t,[(0,(0,-1.5,.05,2)),(.10,(0,-1.0,-.15,4)),(.24,(0,-1.7,.35,-6)),(.66,(0,0,0,0))]); k=su(t/.66); return dict(corpo=tuple(v[:3]),rot=(v[3],0,0),cauda=list(L(CALTA,CB,k)),bE=b,bD=b,quel=(14*(1-k),0))
    golpe('PincasSolta',.66,f,[('1E',.30,.48,(0,1.2,0)),('1D',.38,.56,(0,1.2,0)),('2E',.34,.52,(0,.9,0)),('2D',.42,.60,(0,.9,0))],{'solta':.22},PEA)
# ------------------------------------------------------------------ areia
FUNDO=dict(corpo=(0,.6,-5.45),rot=(-20,0,0)); CFUN=[-59,-24,41,96,121,146]
BFUN=braco((-.6,.8,-4.3),-10,-27,0,-6,(.5,-.6,-.9))
PEF={k:v*(1.10,1.0,1)+ar(0,.3,-7.6) for k,v in PE.items()}
def tremor(t,a=1.): return ar(.09*S2(9*t),.05*S2(7*t+.3),.07*S2(11*t))*a
if quer('Enterrar'):
    D_e=1.7
    def f(t):
        k=su((t-.45)/1.15); cv=sin(pi*min(1,t/1.5)); tr=tremor(t,su(t/.2)*(1-su((t-1.35)/.3))); cp=L((0,0,0),FUNDO['corpo'],k)+tr+ar(0,0,-.35*su(t/.3)*(1-k)); r=(-20*k+3*S2(3*t)*(1-k)*su(t/.2),2.5*S2(2.5*t)*(1-k)*su(t/.2),4*S2(1.8*t)*(1-k)*su(t/.2)); pes={}
        for j,p in enumerate(PERNAS):
            fa=(3.2*t+j*.29)%1.; am=su(t/.15)*(1-su((t-1.15)/.3)); s=1 if p[1]=='E' else -1; base=L(PE[p],PEF[p],su((t-.35)/1.1)); pes[p]=base+ar(s*.35*S2(fa),1.05*C2(fa),max(0,.85*S2(fa)))*am
        a=S2(1.6*t); b=S2(1.6*t+.5); am=su(t/.2)*(1-su((t-1.0)/.4)); PO=(.55,.35,.75); BP={**B0,'polo':PO}; BE=mistura(BP,BFUN,k); BD=mistura(BP,BFUN,k); BE['d']=BE['d']+ar(.3*a,.9*b,-.35-.3*a)*am; BD['d']=BD['d']+ar(-.3*a,-.9*b,-.35+.3*a)*am; BE['pit']-=8*am; BD['pit']-=8*am
        return dict(corpo=tuple(cp),rot=r,pes=pes,cauda=list(L(CB,CFUN,su((t-.5)/1.15))),lado=ondal(t,.6,(1,1.5,2,2.5,3,3)),bE=BE,bD=BD,enterra=True,quel=(6*S2(3*t),0))
    grava('Enterrar',D_e,f,False,0.,{'cava':.10,'sumiu':1.55},lambda k,t:False,cav=False)
if quer('Enterrado'):
    T=3.0
    def f(t): r=S2(t/T); return dict(corpo=(0,.6,-5.45+.05*r),rot=(-20+.3*r,0,0),pes=PEF,cauda=[x+y*S2(t/T-.1*i) for i,(x,y) in enumerate(zip(CFUN,(0,0,.5,1,1.5,4)))],lado=[0,0,0,1*r,2*r,5*S2(t/T-.2)],bE=BFUN,bD=BFUN,enterra=True,quel=(2*r,0))
    grava('Enterrado',T,f,True,0.,None,lambda k,t:False,cav=False)
if quer('Emergir'):
    i=.26
    def f(t):
        v=spl(t,[(0,(0,.6,-5.45,-20)),(.12,(0,.8,-5.75,-18)),(i,(0,-.4,-.3,-27)),(.40,(0,-1.0,2.4,-16)),(.56,(0,-.9,.9,2)),(.68,(0,-.8,-.75,5)),(.86,(0,-.4,.25,-1)),(1.15,(0,0,0,0))]); c=spl(t,[(0,CFUN),(.12,[-62,-26,40,100,126,146]),(i,[30,50,80,110,140,170]),(.42,[62,96,118,136,160,200]),(.70,[52,80,100,128,166,214]),(1.15,CB)]); b=bpk([(0,*BFUN['d'],-10,-27,0,-6),(.12,-.7,.9,-4.5,-10,-28,0,-8),(i,.9,.3,1.0,22,30,0,30),(.40,1.3,.2,1.7,32,34,0,42),(.60,.9,-.6,.9,20,12,0,20),(1.15,0,0,.15,0,2,0,0)],t); pes={}
        for j,k in enumerate(PERNAS):
            g=.02*(j%4); s=1 if k[1]=='E' else -1; pes[k]=L(L(PEF[k],PE[k]*(.80,.9,1)+ar(0,-.5,1.3),su((t-.10)/.20)),PE[k],su((t-.34-g)/.24)); 
            if t<.62: pes[k][2]=max(pes[k][2],(-5 if t<.2 else 0.0)) if t>.3 else pes[k][2]
        b['polo']=L((.5,-.6,-.9),(.55,.35,.75),su((t-.1)/.2)); return dict(corpo=tuple(v[:3]),rot=(v[3],0,0),cauda=list(c),bE=b,bD=b,pes=pes,enterra=t<.3,quel=(14*su(t/.2)*(1-su((t-.6)/.4)),0))
    grava('Emergir',1.15,f,False,0.,{'explode':i,'dano':.30,'pousa':.64},lambda k,t:t>=.64,cav=False)
# ------------------------------------------------------------------ ameaca, reacoes
if quer('Ameaca'):
    def f(t):
        k=su(t/.38)*(1-su((t-1.45)/.40)); tr=S2(7*t)*k; b=braco(tuple(L((0,0,.15),(1.2,.75,2.4),k)+ar(0,.05*tr,.06*tr)),34*k+1.5*tr,2+34*k,0,(36+8*S2(3.2*t))*k); return dict(corpo=(0,.55*k,.75*k+.03*tr),rot=(-11*k,0,1.2*S2(1.2*t)*k),cauda=[x+y*S2(3*t-.1*i)*k for i,(x,y) in enumerate(zip(L(CB,[62,92,114,138,160,204],k),(0,.6,1,1.6,2.4,5)))],lado=[y*S2(1.5*t-.06*i)*k for i,y in enumerate((1,2,3,4,5,6))],bE=b,bD=b,quel=((18+10*S2(5*t))*k,10*S2(5*t+.3)*k))
    golpe('Ameaca',1.85,f,[('1E',.05,.25,(.35,.5,0)),('1D',.12,.32,(-.35,.5,0)),('1E',1.45,1.65,(-.35,-.5,0)),('1D',1.55,1.75,(.35,-.5,0))],{'chiado':.35})
def reac(t): return spl(t,[(0,(0,0,0,0)),(.09,(1.,1.,1.,1.)),(.20,(.55,.6,.5,.4)),(.50,(0,0,0,0))])
if quer('ReacaoGolpe'):
    def f(t): k=reac(t); b=braco((.7*k[0],.8*k[0],.15+1.5*k[0]),12*k[1],2+18*k[1],0,-8*k[0]); bb=braco((.4*k[1],.9*k[1],.15+.7*k[1]),8*k[0],2+10*k[0],0,-8*k[1]); return dict(corpo=(.25*k[1],1.25*k[0],-.40*k[2]),rot=(-7*k[0],3*k[1],5*k[1]),cauda=[x+y*k[j] for x,y,j in zip(CB,(-3,-6,-9,-11,-12,-14),(0,0,1,1,2,3))],lado=[-3*k[1]*g for g in (.5,1,1.5,2,2.5,3)],bE=b,bD=bb,quel=(16*k[0],0))
    golpe('ReacaoGolpe',.52,f)
if quer('ReacaoGolpeMov'):
    def f(t): k=reac(t); b=braco((.7*k[0],1.2*k[0],.15+.9*k[0]),12*k[1],2+15*k[1],0,-8*k[0]); bb=braco((.4*k[1],.8*k[1],.15+.6*k[1]),8*k[0],2+9*k[0],0,-8*k[1]); c=PARADO(t); c.update(cauda=[x+y*k[j] for x,y,j in zip(CB,(-3,-6,-9,-11,-12,-14),(0,0,1,1,2,3))],lado=[-3*k[1]*g for g in (.5,1,1.5,2,2.5,3)],bE=b,bD=bb,quel=(16*k[0],0)); return c
    golpe('ReacaoGolpeMov',.52,f)
if quer('Atordoado'):
    T=2.4
    def f(t):
        r=S2(t/T); q=S2(t/T-.25); b=lambda o:braco((.35,-.15,-.55+.12*S2(t/T-o)),8+3*S2(t/T-o),-3+2*S2(t/T-o-.1),0,10+5*S2(t/T-o)); return dict(corpo=(.38*r,.12*q,-.72+.10*S2(2*t/T)),rot=(2.5+1.2*q,3.2*r,3*q),pes=PE,cauda=[x+y*S2(2*t/T-.08*i) for i,(x,y) in enumerate(zip([24,50,84,124,168,222],(1,1.5,2,2.5,3,4)))],lado=[y*S2(t/T-.10-.06*i) for i,y in enumerate((3,6,9,12,14,16))],bE=b(0.),bD=b(.4),quel=(5+5*S2(2*t/T),5*r))
    golpe('Atordoado',T,f,loop=True)
# ------------------------------------------------------------------ comer, limpar
BOCA=(-2.35,-.35,-1.65)
if quer('Comer'):
    T=2.4
    def f(t):
        def b(o):
            p=(t/T+o)%1.; v=spl(p,[(0,(.35,-.3,-.7,4,-10,0,14)),(.12,(.3,-.5,-1.0,2,-14,0,2)),(.30,(-1.0,.7,-.25,-26,-4,0,0)),(.46,(-1.2,.9,-.2,-34,-3,0,3)),(.62,(.2,.2,.1,-4,2,0,16)),(.84,(.45,0,-.2,8,-4,0,18)),(1,(.35,-.3,-.7,4,-10,0,14))]); return braco(tuple(v[:3]),*v[3:])
        return dict(corpo=(.08*S2(t/T),-.35,-.40+.05*S2(4*t/T)),rot=(4.5+1*S2(2*t/T),0,2.5*S2(t/T)),pes=PE,cauda=onda(CB,t,T,(.6,1,1.4,1.8,2.2,3)),lado=ondal(t,T,(.8,1.4,2,2.6,3.2,4)),bE=b(0.),bD=b(.5),quel=(4+13*S2(5*t/T),9*S2(5*t/T+.25)))
    golpe('Comer',T,f,loop=True)
if quer('LimparPinca'):
    def f(t):
        k=su(t/.6)*(1-su((t-2.7)/.6)); e=S2(1.6*t); b=braco(tuple(L((0,0,.15),(-1.9,.9+.35*e,-.35+.12*S2(3.2*t)),k)),-52*k+3*e*k,2-6*k,14*k,10*k); o=braco((.3*k,.3*k,.15+.35*k),6*k,2+4*k,0,6*k); return dict(corpo=(.15*k,.1*k,-.15*k),rot=(2.5*k,1.5*k,5*k),pes=PE,cauda=onda(CB,t,3.3,(.6,1,1.4,1.8,2.2,3)),lado=ondal(t,3.3),bE=b,bD=o,quel=((6+11*S2(4*t))*k,10*S2(4*t+.25)*k))
    golpe('LimparPinca',3.3,f)
# ------------------------------------------------------------------ montar: abaixa, espera, levanta
BAIXO=-.98
def agacha(k,s,t):                                                         # k 0..1 abaixado ; s lado do cavaleiro (+1 E)
    b=lambda l:braco((.5*k,-.2*k,.15-.55*k),10*k,2-1*k,0,2*k); return dict(corpo=(0,0,(BAIXO+.03*S2(t/1.2))*k),rot=(.6*k,2.6*s*k,0),pes={p:v+ar((.45 if p[1]=='E' else -.45)*k,0,0) for p,v in PE.items()},cauda=list(L(CB,[34,60,90,128,172,222],k)),lado=[-2.2*s*k*g for g in(1,2,3,3.5,4,4)],bE=b(1),bD=b(-1),quel=(2*k,0))
def agacha_fix(k,s,t):
    c=agacha(k,s,t); c['pes']=PE; return c
if quer('Agachar'): golpe('Agachar',.70,lambda t:agacha_fix(su(t/.60),0,t*0))
if quer('Agachado'): golpe('Agachado',2.4,lambda t:agacha_fix(1.,0,t),loop=True)
if quer('Levantar'): golpe('Levantar',.70,lambda t:agacha_fix(1-su((t-.06)/.60),0,0))
for n,s,sobe in (('Montar_E',1,1),('Montar_D',-1,1),('Desmontar_E',1,0),('Desmontar_D',-1,0)):
    if quer(n):
        d,a,b=(2.0,1.25,1.95) if sobe else (1.6,.95,1.55)
        def f(t,s=s,a=a,b=b,d=d,sobe=sobe):
            k=su(t/.55)*(1-su((t-a)/(b-a))); c=agacha_fix(k,s,0); pes=.14*sin(pi*min(1,max(0,(t-(.72 if sobe else .50))/.35))); c['corpo']=(0,0,c['corpo'][2]-(pes if sobe else pes*.4)); return c
        golpe(n,d,f,(),{'sobe':.72} if sobe else {'desce':.50})
# ------------------------------------------------------------------ morte: cambaleia, cai, a cauda desaba para o lado, pernas encolhem
def morte(t):
    v=spl(t,[(0,(0,0,0,0,0,0)),(.18,(.2,1.0,.55,-9,2,4)),(.50,(.3,.4,.15,-3,-3,-3)),(.86,(.1,-.1,-1.10,1.2,3.0,-5)),(1.0,(.1,-.1,-.88,1.0,2.6,-5)),(1.16,(.1,-.1,-1.08,1.2,3.1,-5)),(2.6,(.1,-.1,-1.10,1.2,3.2,-5))]); c=spl(t,[(0,CB),(.20,[60,90,112,136,160,200]),(.60,[50,78,98,122,146,180]),(1.05,[22,34,42,48,50,52]),(1.45,[6,1,-3,-4,-3,14]),(1.62,[9,5,2,0,2,22]),(1.80,[6,1,-3,-4,-3,14]),(2.6,[6,1,-3,-4,-3,14])]); la=spl(t,[(0,[0]*6),(.6,[2,5,9,14,20,26]),(1.45,[-6,-14,-26,-42,-60,-80]),(2.6,[-7,-15,-28,-45,-64,-85])])
    bE=bpk([(0,0,0,.15,0,2,0,0),(.20,.9,.7,1.5,18,24,0,26),(.60,.6,0,.9,12,10,0,18),(.98,.75,-.75,-.62,22,2,10,8),(1.12,.75,-.75,-.45,22,4,10,8),(1.3,.8,-.8,-.66,24,2,12,5),(2.6,.8,-.8,-.66,24,2,12,3)],t); bD=bpk([(0,0,0,.15,0,2,0,0),(.24,1.0,.7,1.6,20,26,0,30),(.64,.6,0,.8,10,8,0,20),(1.02,.3,-.9,-.62,2,2,-6,12),(1.16,.3,-.9,-.45,2,4,-6,12),(1.34,.3,-.95,-.66,1,2,-8,6),(2.6,.3,-.95,-.66,1,2,-8,3)],t); pes={}
    for j,k in enumerate(PERNAS):
        s=1 if k[1]=='E' else -1; a=su((t-1.15-.09*(j%4))/.85); enc=ar(PE[k][0]*(.70 if s>0 else .74),PE[k][1]*.80+.5,0); p=L(PE[k],enc,a); p[2]=.35*sin(pi*a); pes[k]=p
    return dict(corpo=tuple(v[:3]),rot=(v[3],v[4],v[5]),cauda=list(c),lado=list(la),bE=bE,bD=bD,pes=pes,quel=(12*su(t/.3)*(1-su((t-1.2)/.8)),6*su((t-1)/1)),caudachao=t>1.2)
if quer('Morte'):
    def ap(k,t): j=PERNAS.index(k); return t<1.15+.09*(j%4) or t>2.05+.09*(j%4)
    grava('Morte',2.6,morte,False,0.,{'cai':.86,'cauda_cai':1.45},ap,cav=False)
if quer('Morto'): grava('Morto',1.0,lambda t:morte(2.6),True,0.,cav=False)
json.dump({**({r['nome']:r for r in json.load(open(AQ+'/anim/relatorio.json')).values()} if os.path.exists(AQ+'/anim/relatorio.json') else {}),**{r['nome']:r for r in REL}},open(AQ+'/anim/relatorio.json','w'),indent=1)
