"""Todos os movimentos do Leviata Jovem. python anim/clipes.py [nomes] -> anim/json/*.json"""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from motor import *
S2=lambda x:np.sin(2*pi*x); C2=lambda x:np.cos(2*pi*x); qs=set(sys.argv[1:]); quer=lambda n:not qs or n in qs
SN=(YM-YM[0])/(YM[-1]-YM[0]); SH=SN[IE['Corpo']]; Z=np.zeros(NE)
#            Cab  P2   P1   Cor  D1   D2   Qua  C1   C2   C3   C4   C5
A_NADO =ar(  2.2, 1.6, 1.2, 1.2, 2.2, 3.8, 6.5, 10.5,14.5,18.5,22.,24.)
A_MANSO=A_NADO*.42
def ondinha(ph,A,lag=.95,extra=0.):
    """onda que corre da cabeca para a cauda (ph em voltas)"""
    l=lag*(SN-SH); l=l+extra*np.maximum(0,SN-.9); return A*S2(ph-l)
def arco(k,centro=None):
    """curva do corpo inteiro para o lado E (k = graus da cabeca a cauda somados)"""
    c=.45 if centro is None else centro; return k*(c-SN)
def remo(ph,amp=8,base=0.,var=0.,tor=6.,flex=5.,tor0=0.,atr=.12):
    """uma remada: desce empurrando com a borda da frente baixa, sobe de lado; ponta atrasada"""
    return dict(bate=base+amp*S2(ph),tor=tor0-tor*C2(ph),var=var+1.5*C2(ph),d2=flex*S2(ph-atr),d3=1.5*flex*S2(ph-2*atr),t2=-.35*tor*C2(ph-atr),t3=-.5*tor*C2(ph-2*atr))
def som(*d):
    r={}
    for x in d:
        for k,v in x.items(): r[k]=r.get(k,0)+v
    return r
def mult(d,k): return {a:b*k for a,b in d.items()}
def mix(a,b,k): return {x:a.get(x,0)*(1-k)+b.get(x,0)*k for x in set(a)|set(b)}
def seg(**k):
    """lista de angulos da coluna por nome: seg(Cabeca=-10,Pescoco1=-4)"""
    v=Z.copy()
    for b,x in k.items(): v[IE[b]]=x
    return v
CAU=[IE['Cauda%d'%i] for i in range(1,6)]
def rampa(a,b,n0,n1):
    """vai de a (cabeca) a b (cauda) suavemente entre as posicoes n0 e n1 do corpo"""
    return a+(b-a)*su((SN-n0)/(n1-n0))
FAG=dict(bate=6.,var=8.,tor=0.,d2=3.,d3=4.)                                    # nadadeira da frente aberta, na agua
TAG=dict(bate=4.,var=6.,tor=0.,d2=2.,d3=3.)
# =============================================================== laços na agua
def nado(T,vel,A,remF,remT,nome,meio,inc0=0.,lag=.95,boca=0.,bob=.25,rol=.6,corpo_extra=None):
    T=round(T*FPS)/FPS
    def f(t):
        p=t/T; c=dict(inc=ondinha(p,A,lag,.6)+inc0,rola=rol*S2(p+.1)*np.ones(NE),vira=ondinha(p+.2,A*0+ar(.5,.4,.3,.2,.3,.5,.7,.9,1.1,1.3,1.5,1.6)),pos=(0,.25*S2(2*p),bob*S2(p+.18)),F=remF(p),T=remT(p),boca=boca+.8*S2(p),ling=(1*S2(p),1.5*S2(p-.1)),leque=(6*C2(p-lag*(1-SH)-.08),6*C2(p-lag*(1-SH)-.08)))
        if corpo_extra: corpo_extra(p,c)
        return c
    grava(nome,T,f,True,vel,meio=meio)
if quer('NadoParado'):
    T=5.
    def f(t):
        p=t/T; r=S2(p); return dict(inc=ondinha(p,A_NADO*.30,.7)+seg(Cabeca=-3,Pescoco2=-2.4,Pescoco1=-1.4)+rampa(0,-7,.45,1.)+seg(Cabeca=1)*S2(p+.3),rola=1.1*S2(p+.25)*np.ones(NE),vira=ondinha(p,ar(1.6,1.,.6,.4,.6,1.,1.5,2.2,3,3.8,4.6,5),.6),pos=(0,0,.35*r),F=dict(E=remo(p,7,5,10,8,4),D=remo(p+.06,7,5,10,8,4)),T=dict(E=remo(p+.42,6,3,8,7,4),D=remo(p+.48,6,3,8,7,4)),boca=1.6+1.4*S2(p-.1),ling=(1.5*r,2*S2(p-.1)),leque=(3*S2(p),3*S2(p)))
    grava('NadoParado',T,f,True,0.,meio='superficie')
if quer('Nado'): nado(3.0,15.,A_NADO,lambda p:remo(p,9,3,14,9,5),lambda p:remo(p+.35,7,2,12,7,4),'Nado','superficie',seg(Cabeca=-2,Pescoco2=-1.2))
if quer('NadoRapido'): nado(1.8,34.,A_NADO*1.12,lambda p:remo(p,5,-6,36,5,3),lambda p:remo(p+.35,5,-5,30,5,3),'NadoRapido','superficie',seg(Cabeca=-2.5,Pescoco2=-1.5,Pescoco1=-.6),bob=.30)
if quer('FundoParado'):
    T=5.6
    def f(t):
        p=t/T; r=S2(p); return dict(inc=ondinha(p,A_NADO*.45,.8)+seg(Cabeca=1.5,Pescoco2=.8)+rampa(0,-3,.5,1.),rola=1.8*S2(p+.25)*np.ones(NE),vira=ondinha(p+.1,ar(2.2,1.4,.8,.4,.7,1.2,2.,3.,4.,5.,6.,6.5),.7),pos=(.3*S2(p+.4),0,.55*r),F=dict(E=remo(p,12,0,6,13,7),D=remo(p+.08,12,0,6,13,7)),T=dict(E=remo(p+.45,10,0,5,11,6),D=remo(p+.53,10,0,5,11,6)),boca=1+.8*r,ling=(1*r,0),leque=(4*S2(p),4*S2(p)))
    grava('FundoParado',T,f,True,0.,meio='fundo')
if quer('Fundo'): nado(3.2,14.,A_NADO*1.08,lambda p:remo(p,15,0,12,14,8),lambda p:remo(p+.35,12,0,10,11,6),'Fundo','fundo',0.,bob=.4,rol=1.2)
if quer('FundoRapido'): nado(1.7,38.,A_NADO*1.2,lambda p:remo(p,5,-8,42,5,3),lambda p:remo(p+.35,5,-7,36,5,3),'FundoRapido','fundo',0.,bob=.32)
def virar(nome,s,giro=34.):
    T=2.4
    def f(t):
        p=t/T; q=remo(p,13,2,4,12,7); den=remo(p+.1,5,-14,26,6,3,8); foraT=remo(p+.35,10,2,4,10,6); denT=remo(p+.45,4,-10,20,5,3)
        o=dict(E=den,D=q) if s>0 else dict(E=q,D=den); oT=dict(E=denT,D=foraT) if s>0 else dict(E=foraT,D=denT)
        return dict(inc=ondinha(p,A_NADO*.75,.95,.6),vira=s*(arco(74)+ondinha(p+.15,A_NADO*.16)),rola=-s*(15+1.2*S2(p))*rampa(1.,.55,.5,1.),pos=(0,0,.2*S2(p+.2)),F=o,T=oT,boca=1.5+S2(p),leque=(5*C2(p-.6),5*C2(p-.6)))
    grava(nome,T,f,True,0.,meio='agua',giro=giro*s)
if quer('VirarE'): virar('VirarE',1)
if quer('VirarD'): virar('VirarD',-1)
# =============================================================== mergulho, subida, respirar
FN=lambda p:remo(p,7,5,10,8,4)
F0=dict(E=remo(0.,7,5,10,8,4),D=remo(.06,7,5,10,8,4)); T0=dict(E=remo(.42,6,3,8,7,4),D=remo(.48,6,3,8,7,4))
INC0=ondinha(0,A_NADO*.30,.7)+seg(Cabeca=-3,Pescoco2=-2.4,Pescoco1=-1.4)+rampa(0,-7,.45,1.)+seg(Cabeca=1)*S2(.3); ROL0=1.1*S2(.25)*np.ones(NE); VIR0=ondinha(0,ar(1.6,1.,.6,.4,.6,1.,1.5,2.2,3,3.8,4.6,5),.6); BOC0=1.6+1.4*S2(-.1)   # = quadro 0 do NadoParado: tudo entra e sai por ele
def lados(d): return d if 'E' in d else dict(E=d,D=d)
def golpe(nome,dur,f,ev,volta=.55,entra=.18,meio='superficie',extra=None,fim0=True,parcial=None,**k):
    """mistura a acao com a pose do NadoParado no comeco e no fim"""
    def g(t):
        a=float(su(t/entra)) if entra>0 else 1.; b=float(su((dur-t)/volta)) if fim0 else 1.; w=a*b; c=f(t); r=dict(c)
        r['inc']=INC0*(1-w)+np.broadcast_to(np.asarray(c.get('inc',0.),float),(NE,))*w; r['vira']=VIR0*(1-w)+np.broadcast_to(np.asarray(c.get('vira',0.),float),(NE,))*w; r['rola']=ROL0*(1-w)+np.broadcast_to(np.asarray(c.get('rola',0.),float),(NE,))*w
        F=lados(c.get('F',F0)); T_=lados(c.get('T',T0)); r['F']={l:mix(F0[l],F[l],w) for l in 'ED'}; r['T']={l:mix(T0[l],T_[l],w) for l in 'ED'}; r['boca']=BOC0*(1-w)+float(c.get('boca',0.))*w; r['ling']=tuple(np.asarray(c.get('ling',(0,0)),float)*w); r['leque']=tuple(np.asarray(c.get('leque',(0,0)),float)*w); r['pos']=tuple(np.asarray(c.get('pos',(0,0,0)),float)*w); r['base']=tuple(np.asarray(c.get('base',(0,0,0)),float)*w); return r
    grava(nome,dur,g,False,0.,ev,meio=meio,extra=extra,parcial=parcial,**k)
if quer('Mergulhar'):
    D=3.0
    def f(t):
        i=ar(*[spl(t-.62*s,[(0,-2),(.30,-7),(.95,40),(1.45,46),(2.05,16),(2.45,0)]) for s in SN]); fl=spl(t,[(0,0),(.5,8),(1.0,-14),(1.8,-22),(2.6,-4),(3.,0)])
        return dict(inc=i,pos=(0,0,spl(t,[(0,0),(.4,.8),(1.2,0),(3,0)])),F=dict(bate=6+fl,var=spl(t,[(0,8),(.6,2),(1.3,34),(2.2,26),(3,10)]),tor=spl(t,[(0,0),(.7,16),(1.6,10),(2.6,0)]),d2=3+.3*fl,d3=4+.4*fl),T=dict(bate=4+.7*fl,var=spl(t,[(0,6),(.9,4),(1.6,26),(2.4,18),(3,8)]),tor=spl(t,[(0,0),(1.0,14),(2.0,6),(2.8,0)]),d2=2,d3=3),boca=spl(t,[(0,2),(.35,9),(.8,1),(3,1)]),leque=(spl(t,[(0,0),(1.2,-8),(1.9,-16),(2.5,8),(3,0)]),)*2)
    golpe('Mergulhar',D,f,dict(cabeca_na_agua=.62,cauda_fora=1.35,cauda_some=2.05),.35,.25,extra=dict(raiz_z=[[0,0],[.45,1.0],[1.0,-3.0],[2.0,-15.],[2.6,-20.],[3.0,-22.]],nota='o jogo desce a raiz junto (raiz_z em studs)'))
if quer('Emergir'):
    D=3.2; IM=1.72
    def f(t):
        i=ar(*[spl(t-.22*s,[(0,-30),(.45,-46),(.95,-50),(1.35,-34),(1.72,3),(1.95,7),(2.35,-3),(2.8,0)]) for s in SN]); i=i+rampa(0,1,.55,1.)*spl(t,[(0,14),(.6,-14),(1.2,-24),(1.75,-10),(2.1,10),(2.6,0)])
        return dict(inc=i,rola=spl(t,[(0,0),(.8,-7),(1.4,-4),(1.75,2),(2.3,0)])*np.ones(NE),pos=(0,spl(t,[(0,5),(.9,-1),(1.72,-3),(2.6,0)]),spl(t,[(0,-6),(.55,3),(1.0,10.5),(1.3,9),(1.72,-1.),(2.0,-2.6),(2.5,.7),(2.9,0)])),
          F=dict(bate=spl(t,[(0,-22),(.5,-10),(1.0,30),(1.45,38),(1.74,-6),(2.0,-12),(2.6,5)]),var=spl(t,[(0,34),(.6,18),(1.1,4),(1.7,4),(2.6,10)]),tor=spl(t,[(0,0),(1.0,-14),(1.55,-4),(1.8,8),(2.5,0)]),d2=spl(t,[(0,-6),(1.0,-6),(1.5,8),(1.76,14),(2.1,-3),(2.6,3)]),d3=spl(t,[(0,-8),(1.0,-10),(1.55,8),(1.78,20),(2.15,-5),(2.7,4)])),
          T=dict(bate=spl(t,[(0,-18),(.8,-4),(1.4,18),(1.78,-6),(2.6,3)]),var=spl(t,[(0,28),(1.0,14),(2.4,8)]),tor=spl(t,[(0,0),(1.2,-8),(1.8,5),(2.6,0)]),d2=spl(t,[(0,-4),(1.5,5),(1.8,9),(2.5,2)]),d3=spl(t,[(0,-6),(1.5,6),(1.84,12),(2.6,3)])),
          boca=spl(t,[(0,4),(.45,22),(.85,36),(1.45,33),(1.72,20),(1.95,5),(3.2,2)]),ling=(spl(t,[(0,0),(.9,10),(1.6,6),(2,0)]),spl(t,[(0,0),(1.,12),(1.7,2),(2.1,0)])),leque=(spl(t,[(0,8),(.8,-10),(1.5,6),(1.9,-8),(2.6,0)]),)*2)
    golpe('Emergir',D,f,dict(rompe=.42,dano=IM,impacto=IM),.6,.0,extra=dict(raiz_z=[[0,-14],[.45,-3.],[.75,0],[3.2,0]],nota='o salto ja esta no clipe; o jogo so traz a raiz do fundo ate a superficie nos primeiros 0,75 s'))
if quer('Respirar'):
    D=2.8
    def f(t):
        r=spl(t,[(0,0),(.7,1),(1.5,1),(2.8,0)]); s=spl(t,[(.55,0),(.8,1),(1.2,0),(1.9,-1),(2.6,0)]); return dict(inc=INC0+seg(Cabeca=-11,Pescoco2=-8,Pescoco1=-5,Corpo=-3,Dorso1=-1)*r+rampa(0,-4,.5,1)*r,vira=VIR0,rola=ROL0,pos=(0,0,1.1*r+.35*s),F=dict(bate=5-7*r,var=10,tor=5*r,d2=3-3*r,d3=4-3*r),T=T0,boca=2+spl(t,[(0,0),(.55,2),(.8,12),(1.25,9),(1.9,13),(2.5,1)]),ling=(3*r,2*r))
    golpe('Respirar',D,f,dict(esguicho=.72,inspira=1.7),.6,.2)
# =============================================================== golpes
if quer('Mordida'):
    D=1.5; IM=.62
    def f(t):
        re=spl(t,[(0,0),(.34,1),(.56,-.6),(.68,-1),(.95,-.45),(1.5,0)]); sac=spl(t,[(.62,0),(.74,1),(.90,-1),(1.06,.5),(1.25,0)])
        return dict(inc=seg(Cabeca=-20,Pescoco2=-13,Pescoco1=-8,Corpo=-4,Dorso1=-1)*max(re,0)+seg(Cabeca=5,Pescoco2=5,Pescoco1=4,Corpo=2)*max(-re,0)+rampa(0,1,.45,1.)*spl(t,[(0,-5),(.34,9),(.6,-14),(.85,-2),(1.2,2),(1.5,-6)]),vira=seg(Cabeca=9,Pescoco2=5,Pescoco1=2.5,Corpo=.8,Dorso1=-1,Dorso2=-1.5,Quadril=-2)*sac,rola=seg(Cabeca=-9,Pescoco2=-5,Pescoco1=-2)*sac,pos=(0,spl(t,[(0,0),(.34,2.6),(.62,-7.),(.85,-5.4),(1.5,0)]),spl(t,[(0,0),(.34,.9),(.62,.3),(1.0,0)])),
          F=dict(bate=spl(t,[(0,6),(.34,16),(.6,-10),(1.0,2),(1.5,6)]),var=spl(t,[(0,8),(.34,0),(.62,26),(1.1,12),(1.5,8)]),tor=spl(t,[(0,0),(.34,-6),(.55,10),(1.0,0)]),d2=spl(t,[(0,3),(.36,-4),(.64,8),(1.1,3)]),d3=spl(t,[(0,4),(.38,-6),(.68,11),(1.1,4)])),T=dict(bate=spl(t,[(0,4),(.36,9),(.62,-7),(1.2,4)]),var=spl(t,[(0,6),(.62,20),(1.3,6)]),d2=2,d3=3),
          boca=spl(t,[(0,2),(.20,12),(.42,38),(.52,38),(.62,-1),(.72,0),(1.0,3),(1.5,2)]),ling=(spl(t,[(0,0),(.45,8),(.62,0)]),spl(t,[(0,0),(.45,6),(.62,0)])),leque=(spl(t,[(0,0),(.4,8),(.65,-10),(1.1,0)]),)*2)
    golpe('Mordida',D,f,dict(preparo=.34,dano=IM),.5,.12)
CABO=['Cabeca','Pescoco2','Pescoco1','Mandibula','Lingua1','Lingua2']
if quer('MordidaMov'):
    D=1.1; IM=.50
    def f(t):
        re=spl(t,[(0,0),(.28,1),(.46,-.6),(.54,-1),(.75,-.4),(1.1,0)]); sac=spl(t,[(.5,0),(.62,1),(.76,-.8),(.95,0)])
        return dict(cm=False,inc=seg(Cabeca=-24,Pescoco2=-15,Pescoco1=-7)*max(re,0)+seg(Cabeca=8,Pescoco2=7,Pescoco1=3)*max(-re,0),vira=seg(Cabeca=8,Pescoco2=4,Pescoco1=1.5)*sac,rola=seg(Cabeca=-7,Pescoco2=-3)*sac,F=mult(F0['E'],0),T=mult(F0['E'],0),boca=spl(t,[(0,0),(.16,12),(.34,38),(.42,38),(.50,-1),(.60,0),(1.1,0)]),ling=(spl(t,[(0,0),(.36,8),(.5,0)]),spl(t,[(0,0),(.36,6),(.5,0)])))
    grava('MordidaMov',D,f,False,0.,dict(preparo=.28,dano=IM),meio='agua',parcial=CABO)
if quer('CaudaGolpe'):
    D=1.9; IM=.98
    def f(t):
        c=ar(*[spl(t-.10*max(0,(s-.45)/.55),[(0,0),(.55,1.),(.72,1.),(.96,-.62),(1.15,-.30),(1.6,.05),(1.9,0)]) for s in SN]); m=rampa(0,1,.40,.72)
        return dict(inc=c*m*ar(0,0,0,0,10,20,30,40,46,50,54,58)+seg(Cabeca=1,Pescoco2=1,Pescoco1=1,Corpo=1)*spl(t,[(0,0),(.55,7),(.98,-5),(1.5,1),(1.9,0)]),pos=(0,spl(t,[(0,0),(.55,-1.5),(1.,1.2),(1.9,0)]),spl(t,[(0,0),(.55,-1.0),(1.0,1.0),(1.4,0)])),F=dict(bate=spl(t,[(0,6),(.55,-10),(.95,12),(1.5,4)]),var=8,tor=spl(t,[(0,0),(.5,8),(1.0,-6),(1.6,0)]),d2=spl(t,[(0,3),(.55,4),(1.0,-4),(1.6,3)]),d3=spl(t,[(0,4),(.6,6),(1.05,-6),(1.6,4)])),T=dict(bate=spl(t,[(0,4),(.5,16),(.98,-8),(1.5,4)]),var=6,d2=3,d3=4),boca=spl(t,[(0,2),(.5,10),(1.0,16),(1.6,3)]),leque=(spl(t,[(0,0),(.45,-12),(.75,-10),(1.0,16),(1.3,-6),(1.7,0)]),)*2)
    golpe('CaudaGolpe',D,f,dict(preparo=.55,dano=IM,impacto=IM),.5,.12)
if quer('OndaTitanica'):
    D=2.9; IM=1.42
    def f(t):
        e=spl(t,[(0,0),(.75,.92),(1.12,1.),(1.42,-.20),(1.62,-.26),(2.1,.06),(2.9,0)])
        return dict(inc=e*ar(-46,-40,-34,-28,-22,-15,-8,-3,0,2,3,3)+rampa(0,1,.6,1.)*spl(t,[(0,0),(.8,-9),(1.42,10),(1.9,-6),(2.6,0)]),pos=(0,spl(t,[(0,0),(.9,2.5),(1.42,-2.5),(2.2,0)]),spl(t,[(0,0),(.35,-.8),(1.05,5.),(1.42,-.8),(1.65,-1.6),(2.2,.4),(2.9,0)])),
          F=dict(bate=spl(t,[(0,6),(.4,-8),(1.0,50),(1.18,54),(1.42,-20),(1.62,-26),(2.2,8)]),var=spl(t,[(0,8),(1.0,-4),(1.42,-10),(2.2,8)]),tor=spl(t,[(0,0),(.6,-10),(1.1,-16),(1.42,6),(2.2,0)]),d2=spl(t,[(0,3),(.6,-8),(1.1,4),(1.40,14),(1.66,-10),(2.2,3)]),d3=spl(t,[(0,4),(.6,-12),(1.14,6),(1.42,22),(1.70,-14),(2.3,4)])),
          T=dict(bate=spl(t,[(0,4),(.9,-10),(1.42,10),(2.2,4)]),var=spl(t,[(0,6),(1.0,0),(2.2,6)]),tor=spl(t,[(0,0),(.9,10),(1.6,0)]),d2=2,d3=3),boca=spl(t,[(0,2),(.8,20),(1.2,34),(1.45,30),(1.9,12),(2.5,2)]),ling=(spl(t,[(0,0),(1.1,8),(1.8,0)]),spl(t,[(0,0),(1.1,8),(1.8,0)])),leque=(spl(t,[(0,0),(.8,10),(1.45,-14),(2.0,0)]),)*2)
    golpe('OndaTitanica',D,f,dict(preparo=.75,dano=IM,impacto=IM),.65,.15)
if quer('Rugido'):
    D=3.4
    def f(t):
        g=spl(t,[(0,0),(.35,-.35),(.75,1),(2.35,1),(3.0,0)]); tr=spl(t,[(.6,0),(.85,1),(2.2,1),(2.6,0)]); v=(S2(t*6.3)*.6+S2(t*9.1)*.4)*tr; l=S2(t/1.7)*tr
        return dict(inc=g*ar(-31,-27,-21,-14,-8,-3,1,3,4,2,0,-2)+seg(Cabeca=.9,Pescoco2=.5,Mandibula=0) *v if False else g*ar(-31,-27,-21,-14,-8,-3,1,3,4,2,0,-2)+seg(Cabeca=.9,Pescoco2=.5)*v+rampa(0,1,.5,1.)*4*S2(t/1.7)*tr,vira=seg(Cabeca=8,Pescoco2=6,Pescoco1=4,Corpo=1.5)*l,rola=.25*v*np.ones(NE),pos=(0,-1.2*g,2.0*g+.05*v),F=dict(bate=6+16*g+1.2*v,var=8-12*g,tor=-8*g,d2=3+2*g+.8*v,d3=4+3*g+1.2*v),T=dict(bate=4+6*g,var=6-4*g,d2=2+.6*v,d3=3+.9*v),boca=spl(t,[(0,2),(.35,4),(.8,38),(2.2,40),(2.7,12),(3.1,2)])+1.1*v,ling=(9*g+1.5*v,8*g+3*v),leque=(4*g+2*v,)*2)
    golpe('Rugido',D,f,dict(ruge=.75,fim_ruge=2.35),.6,.15)
if quer('RupturaMares'):
    D=5.0; VOLTAS=1
    def f(t):
        g=spl(t,[(0,0),(.8,1),(4.1,1),(5.0,0)]); a=360*VOLTAS*float(sv((t-.15)/4.6)); p=t/1.25; r=13.*g; an=rad(a)
        # nada em circulo com o corpo em arco: o centro do redemoinho fica na raiz
        return dict(base=(0,0,a),piv=(0,0,5),inc=ondinha(p,A_NADO*.8,.95,.6)*g,vira=arco(150)*g+ondinha(p+.1,A_NADO*.22)*g,rola=-24*g*rampa(1,.6,.5,1.),pos=(-r*np.cos(an)*1.,-r*np.sin(an),-1.2*g),F=dict(E=remo(p,6,-22,20,6,3,8),D=remo(p,14,12,-2,12,8)),T=dict(E=remo(p+.3,5,-16,18,5,3),D=remo(p+.3,11,8,2,10,6)),boca=spl(t,[(0,2),(.8,14),(1.6,6),(3.6,8),(4.2,18),(5,2)]),leque=(6*C2(p-.6)*g,)*2)
    def h(t):
        a=float(su(t/.35)); b=float(su((D-t)/.6)); w=a*b; c=f(t); r=dict(c); 
        for k,z0 in (('inc',INC0),('vira',VIR0),('rola',ROL0)): r[k]=z0*(1-w)+c[k]*w
        for k,z0 in (('F',F0),('T',T0)): r[k]={l:mix(z0[l],c[k][l],w) for l in 'ED'}
        r['boca']=BOC0*(1-w)+c['boca']*w; return r
    grava('RupturaMares',D,h,False,0.,dict(comeca=.6,dano_ini=.8,dano_fim=4.4),meio='superficie',extra=dict(voltas=VOLTAS,raio_do_circulo=13.,nota='a volta inteira ja esta no clipe; o centro do redemoinho e a raiz'))
if quer('Ameaca'):
    D=2.8
    def f(t):
        g=spl(t,[(0,0),(.55,1),(2.1,1),(2.8,0)]); w=S2((t-.5)/.85)*spl(t,[(.5,0),(.8,1),(1.9,1),(2.2,0)]); return dict(inc=g*ar(-20,-20,-18,-12,-6,-2,2,3,3,2,0,-3)+rampa(0,1,.5,1.)*5*S2(t/1.4)*g,vira=seg(Cabeca=15,Pescoco2=10,Pescoco1=5,Corpo=1.5)*w,rola=seg(Cabeca=6,Pescoco2=3)*w,pos=(0,.8*g,1.4*g),F=dict(bate=6+24*g+3*w,var=8-16*g,tor=-10*g,d2=3+5*g,d3=4+7*g),T=dict(bate=4+9*g,var=6-6*g,d2=3,d3=4),boca=spl(t,[(0,2),(.6,20),(1.1,14),(1.5,24),(2.1,16),(2.6,2)]),ling=(5*g,4*g),leque=(6*g,)*2)
    golpe('Ameaca',D,f,dict(aviso=.6),.6,.15)
if quer('ReacaoGolpe'):
    D=1.0
    def f(t):
        g=spl(t,[(0,0),(.14,1),(.36,-.35),(.62,.12),(1.,0)]); return dict(inc=INC0+g*ar(-13,-9,-6,-3,2,5,8,10,10,8,4,0),vira=VIR0+g*ar(17,11,6,2,-3,-6,-9,-11,-12,-12,-10,-8),rola=ROL0-g*12*rampa(1,.5,.4,1.),pos=(-1.5*g,2.2*g,.5*g),F=dict(E=dict(bate=5-16*g,var=10+8*g,tor=6*g,d2=3-6*g,d3=4-9*g),D=dict(bate=5+16*g,var=10+8*g,tor=6*g,d2=3-6*g,d3=4-9*g)),T=dict(bate=3+7*g,var=8,d2=2-4*g,d3=3-5*g),boca=2+20*max(g,0),ling=(5*max(g,0),0))
    golpe('ReacaoGolpe',D,f,{},.35,.04)
if quer('ReacaoGolpeMov'):
    D=.8
    def f(t): g=spl(t,[(0,0),(.12,1),(.32,-.35),(.55,.10),(.8,0)]); return dict(cm=False,inc=g*seg(Cabeca=-15,Pescoco2=-9,Pescoco1=-4),vira=g*seg(Cabeca=17,Pescoco2=9,Pescoco1=4),rola=-g*seg(Cabeca=12,Pescoco2=6),boca=20*max(g,0),ling=(4*max(g,0),0))
    grava('ReacaoGolpeMov',D,f,False,0.,{},meio='agua',parcial=CABO)
if quer('Atordoado'):
    T=3.6
    def f(t):
        p=t/T; return dict(inc=ondinha(p,A_NADO*.35,.6)+ar(13,9,5,1,-1,-3,-6,-10,-14,-18,-21,-24)+seg(Cabeca=3,Pescoco2=2)*S2(2*p),vira=ar(9,6,3,1,1,2,4,5,6,7,8,8)*S2(p-.35*SN),rola=(9+8*S2(p+.2))*rampa(1,.6,.4,1.),pos=(.5*S2(p),0,-.5+.35*S2(2*p)),F=dict(E=dict(bate=-6+4*S2(p-.1),var=16+3*S2(p),d2=-6+3*S2(p-.2),d3=-9+4*S2(p-.3)),D=dict(bate=2+5*S2(p-.2),var=14,d2=-5+3*S2(p-.3),d3=-8+4*S2(p-.4))),T=dict(bate=-7+3*S2(p-.4),var=12,d2=-5,d3=-7+2*S2(p-.5)),boca=14+4*S2(2*p-.2),ling=(-4+2*S2(p),-8+3*S2(p-.1)),palp=.55+.15*S2(p))
    grava('Atordoado',T,f,True,0.,meio='superficie')
if quer('Comer'):
    T=3.2
    def f(t):
        p=t/T; m=S2(4*p); b=max(0.,float(m)); g=float(spl(t,[(0,0),(.5,1),(1.0,.2),(1.7,1.),(2.2,.1),(2.8,0),(3.2,0)])); s=S2(2*p)*g; return dict(inc=ondinha(p,A_NADO*.25,.7)+ar(17,12,7,3,1,0,-1,-3,-5,-7,-8,-9)-seg(Cabeca=13,Pescoco2=8,Pescoco1=4)*g,vira=seg(Cabeca=9,Pescoco2=5,Pescoco1=2)*s,rola=seg(Cabeca=-7,Pescoco2=-3)*s,pos=(0,0,.3*S2(p)-.3),F=lados(remo(p,7,2,8,7,4)),T=lados(remo(p+.4,5,1,8,6,3)),boca=3+15*b**.8,ling=(3+4*b,3*b),leque=(3*S2(p),)*2)
    grava('Comer',T,f,True,0.,{'mastiga_1':.05,'mastiga_2':.85,'mastiga_3':1.65,'mastiga_4':2.45},meio='superficie')
if quer('Descanso'):
    T=7.
    def f(t):
        p=t/T; r=S2(p); return dict(inc=ondinha(p,A_NADO*.16,.6)+ar(4,3,1.6,0,-1,-3,-6,-10,-13,-16,-18,-20),vira=ondinha(p,ar(.6,.4,.3,.2,.4,.7,1,1.4,2,2.6,3,3.2),.6),rola=1.4*S2(p+.25)*np.ones(NE),pos=(0,0,-.6+.45*r),F=dict(E=dict(bate=-9+2.5*S2(p-.1),var=18,tor=3,d2=-4+1.5*S2(p-.2),d3=-6+2*S2(p-.3)),D=dict(bate=-9+2.5*S2(p-.14),var=18,tor=3,d2=-4+1.5*S2(p-.24),d3=-6+2*S2(p-.34))),T=dict(bate=-8+2*S2(p-.4),var=14,d2=-4+1.2*S2(p-.5),d3=-6+1.6*S2(p-.6)),boca=.8+.5*S2(p),ling=(0,0),palp=.93+.05*S2(2*p),leque=(-3+1.5*S2(p-.6),)*2)
    grava('Descanso',T,f,True,0.,meio='superficie')
# =============================================================== areia (barriga no chao)
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'clipes_terra.py'),encoding='utf-8').read())
json.dump({r['nome']:r for r in REL} if not qs else {**(json.load(open(AQ+'/anim/relatorio.json')) if os.path.exists(AQ+'/anim/relatorio.json') else {}),**{r['nome']:r for r in REL}},open(AQ+'/anim/relatorio.json','w'),indent=1)
