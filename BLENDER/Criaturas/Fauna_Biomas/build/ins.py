"""Clipes dos besouros. blender -b rig/x.blend -P build/ins.py -- [Clipe,...]"""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from base import *
import esq
q=esq.IN[NOME]; K6=[a+b for a in 'FMH' for b in 'ED']; patas({k:('Femur'+k,'Tibia'+k,'Tarso'+k) for k in K6},'Torax')
P0=dict(Ta=.72,Tc=.40,Aa=.17,Ac=.27,alt=.13); PA={'besouro_rochoso':dict(Ta=.95,Tc=.52,Aa=.15,Ac=.22),'besouro_luminoso':dict(Ta=.62,Tc=.32,Aa=.15,Ac=.20),'besouro_cinzas':dict(Ta=.66,Tc=.34,Aa=.19,Ac=.32),'escaravelho':dict(Ta=.85,Tc=.46,Aa=.16,Ac=.24)}
p={**P0,**PA[NOME]}; L=CO[:,1].max()-CO[:,1].min(); todo=np.ones(len(CO),bool); MD='MandE' in OS
CHAO={k:-CO[reg('Tarso'+k),2].min() for k in K6}                                            # leva cada pe ao chao
TRI={'FE':0,'MD':0,'HE':0,'FD':.5,'ME':.5,'HD':.5}; COR=reg('Torax'); BZ=CO[COR,2].min()
def pe(d=None): d=d or {}; return {k:tuple(a+b for a,b in zip((0,0,CHAO[k],0,0,0),tuple(d.get(k,()))+(0,)*(6-len(d.get(k,()))))) for k in K6}
def ant(e=(0,0,0),d=(0,0,0),e2=(0,0,0),d2=(0,0,0)): return {'AntenaAE':e,'AntenaAD':(d[0],-d[1],-d[2]),'AntenaBE':e2,'AntenaBD':(d2[0],-d2[1],-d2[2])}
def mand(a): return {'MandE':(0,0,a),'MandD':(0,0,-a)} if MD else {}
def antv(t,T,f=1,a=1):                                                                    # antenas vivas: cada uma no seu tempo
    w=2*pi*t/T; return ant((-6*a*math.sin(w*f),0,9*a*math.sin(w*f+.8)),(-6*a*math.sin(w*f+2.2),0,9*a*math.sin(w*f+3.3)),(-8*a*math.sin(w*f-.7),0,6*a*math.sin(w*f+.1)),(-8*a*math.sin(w*f+1.5),0,6*a*math.sin(w*f+2.5)))
def marcha(T,Am,beta,alt,baixa,bal):
    def f(t):
        u=t/T; d={}
        for k in K6:
            v=(u+TRI[k])%1
            if v<beta: s=v/beta; y=-Am+2*Am*s; z=0; r=0                                   # pe no chao vai para tras (+Y)
            else: s=(v-beta)/(1-beta); y=Am-2*Am*su(s); z=alt*math.sin(pi*s)**1.0; r=18*math.sin(pi*s)
            y+={'F':.35,'M':0,'H':-.45}[k[0]]*Am; d[k]=(.12*z,y,z,r,0,0)
        w=2*pi*u; return dict(corpo=(.012*L*math.sin(w)*bal,0,-baixa+.008*L*math.cos(2*w)),rot=junta({'Torax':(.8*bal*math.sin(2*w),1.6*bal*math.sin(w),1.5*bal*math.cos(w)),'Pronoto':(0,0,-1.5*bal*math.cos(w)),'Cabeca':(1.5*math.sin(2*w+.6),0,0)},antv(t,T,1,.7)),pes=pe(d))
    return f
def vel(T,Am,beta): return 2*Am/(beta*T)
def parado(t,T=4.0):
    w=2*pi*t/T; k=ch(t,[(1.5,0),(1.85,1),(2.5,1),(2.85,0)]); esf=math.sin(2*pi*(t-1.85)/.32)*k
    return dict(corpo=(.006*L*math.sin(w),0,.006*L*math.sin(2*w)),rot=junta({'Torax':(.5*math.sin(2*w),0,0),'Pronoto':(1.0*math.sin(w),0,2*math.sin(w+.5)),'Cabeca':(1.5*math.sin(w+1)+4*k,0,5*math.sin(w)*(1-k)-3*k)},antv(t,T,2),mand(4*(.5-.5*math.cos(w*2)))),pes=pe({'FE':(-.05*L*k,-.03*L*k+.02*L*esf,(.12+.02*esf)*L*k,18*k)}))
def alerta(t,T=2.4):
    w=2*pi*t/T; return dict(corpo=(0,.01*L,.035*L+.004*L*math.sin(2*w)),rot=junta({'Torax':(-5,0,1.5*math.sin(w)),'Pronoto':(-5,0,5*math.sin(w)),'Cabeca':(-4,0,7*math.sin(w-.4))},antv(t,T,3,.8),ant((-14,0,8),(-14,0,8),(-8,0,0),(-8,0,0)),mand(16)),pes=pe())
def comer(t,T=2.4):
    w=2*pi*t/T; m=.5-.5*math.cos(w*4); return dict(corpo=(.008*L*math.sin(w),-.03*L,-.02*L),rot=junta({'Torax':(4,0,0),'Pronoto':(7+1.2*math.sin(2*w),0,2.5*math.sin(w)),'Cabeca':(13+4*m,0,3*math.sin(w))},antv(t,T,2,.8),mand(-4+16*m)),pes=pe({'FE':(-.03*L,-.02*L,.05*L*max(0,math.sin(w))**2,10*max(0,math.sin(w))),'FD':(-.03*L,-.02*L,.05*L*max(0,-math.sin(w))**2,10*max(0,-math.sin(w)))}))
def dano(t):
    k=ch(t,[(0,0),(.09,1),(.2,.7),(.5,0)]); s=math.sin(t*40)*k*(1-t/.5); return dict(corpo=(.02*L*s,.05*L*k,-.045*L*k),rot=junta({'Torax':(-5*k,5*k+4*s,5*s),'Pronoto':(8*k,0,-4*s),'Cabeca':(10*k,0,-6*s)},ant((14*k,0,-10*k),(14*k,0,-10*k),(14*k,0,0),(14*k,0,0)),mand(-6*k)),pes=pe({x:(.03*L*k,0,0) for x in K6}))
# de costas, pernas encolhidas
def enrola(k,mexe=0):
    r={}
    for x in K6:
        B=LEG[x]['B']; s=LEG[x]['s']; N=LEG[x]['N']; ax,ay=abs(N.x),N.y; S=LEG[x]['S']; alvo=(abs(S.x)+.16*L*(.55 if x[0]!='F' else .45),S.y+(-.05 if x[0]=='F' else .02 if x[0]=='M' else .06)*L,BZ-.055*L); r[x]=((alvo[0]-ax)*k,(alvo[1]-ay)*k,(alvo[2]-N.z)*k+CHAO[x]*(1-k),(-28 if x[0]=='F' else 0 if x[0]=='M' else 28)*k+mexe*(5 if x[1]=='E' else -5),(-60)*k,0)
    return r
def tomba(ang,k,mexe=0,cab=1):
    c=dict(corpo=(0,0,0),preso=k,gira=k,rot=junta({'Torax':(0,ang,0),'Pronoto':(5*k*cab,0,3*k),'Cabeca':(10*k*cab,0,6*k)},ant((10*k,0,-14*k),(16*k,0,-8*k),(8*k,0,-6*k),(12*k,0,-10*k)),mand(8*k)),pes=enrola(k,mexe)); return c
def noChao(c,m=None): m=todo if m is None else m; return dict(c,corpo=(c['corpo'][0],c['corpo'][1],c['corpo'][2]-zmin(c,m)))
FIM=noChao(tomba(172,1))
def morte(t):
    if t<.30: k=ch(t,[(0,0),(.12,1),(.30,.5)]); s=math.sin(t*45)*k; return dict(corpo=(.02*L*s,.03*L*k,-.05*L*k),rot=junta({'Torax':(-4*k,6*s,4*s),'Pronoto':(6*k,0,0),'Cabeca':(8*k,0,0)},ant((10*k,0,0),(10*k,0,0))),pes=pe())
    a=ch(t,[(.30,0),(.85,190),(1.05,165),(1.22,175),(1.4,172)]); k=ch(t,[(.30,0),(.62,.25),(1.25,1)]); mx=math.sin(t*38)*ch(t,[(.7,0),(.85,1),(1.3,0)]); c=noChao(tomba(a,1,mx)); kp=ch(t,[(.30,0),(.48,1)]); cc=tomba(a,1,mx); cc['pes']=enrola(ch(t,[(.34,0),(.66,.92),(1.25,1)]),mx); hop=.03*L*ch(t,[(.30,0),(.55,1),(.85,0)]); cc=noChao(cc); cc['corpo']=(ch(t,[(.3,0),(.9,-.10*L)]),0,cc['corpo'][2]+hop)
    if t<.48: 
        a0=dict(corpo=(0,.015*L,-.025*L),rot=junta({'Torax':(-2,0,0),'Pronoto':(3,0,0),'Cabeca':(4,0,0)},ant((5,0,0),(5,0,0))),pes=pe()); r=mix(a0,cc,kp); return r
    return cc
FIMd=dict(FIM,corpo=(-.10*L,0,FIM['corpo'][2]))
def esc(k,ent,s=0):
    """k = encolhe, ent = quanto enterra (0..1)"""
    fundo=(q['borda']-.02*L); z=-(BZ-.004*L)*k*(1-ent)-(fundo)*ent
    e={x:tuple(a*k for a in v) for x,v in enrola(1).items()}; e={x:(v[0],v[1],enrola(1)[x][2]*k+CHAO[x]*(1-k)+.05*L*k,v[3],v[4],0) for x,v in e.items()}
    return dict(corpo=(.012*L*s,0,z),preso=k,gira=0,rot=junta({'Torax':(0,2*s,1.5*s),'Pronoto':(5*k,0,0),'Cabeca':(16*k,0,0)},ant((-20*k,0,70*k),(-20*k,0,70*k),(0,0,25*k),(0,0,25*k)) if NOME!='escaravelho' else ant((10*k,0,-30*k),(10*k,0,-30*k)),mand(-4*k)),pes=e)
def esconder(t): return esc(ch(t,[(0,0),(.45,1)]),ch(t,[(.40,0),(1.25,1)]),math.sin(t*26)*ch(t,[(.40,0),(.6,1),(1.0,1),(1.25,0)]))
def ataque(t):
    r=ch(t,[(0,0),(.22,1),(.34,0)]); b=ch(t,[(.22,0),(.36,1),(.48,.9),(.85,0)]); f=ch(t,[(0,0),(.24,1),(.33,1),(.38,0)]); s=math.sin(t*50)*ch(t,[(.36,0),(.40,1),(.6,0)])
    return dict(corpo=(0,.06*L*r-.17*L*b,.05*L*r+.01*L*b),rot=junta({'Torax':(-9*r+3*b,0,2.5*s),'Pronoto':(-8*r+4*b,0,4*s),'Cabeca':(-10*r+2*b,0,6*s)},ant((-20*(r+b),0,20*(r+b)),(-20*(r+b),0,20*(r+b))),mand(34*f-12*b*(1-f))),pes=pe({x:(0,(-.05*L*b-.02*L*r) if x[0]=='F' else 0,.11*L*r*(x[0]=='F')+.05*L*math.sin(pi*min(1,max(0,(t-.20)/.16))) if x[0]=='F' else 0) for x in K6}))
va=vel(p['Ta'],p['Aa']*L/2*1.0,.58); vc=vel(p['Tc'],p['Ac']*L/2,.5)
CL={'Parado':(4.0,1,parado,0),'Alerta':(2.4,1,alerta,0),'Comer':(2.4,1,comer,0),'Andar':(p['Ta'],1,marcha(p['Ta'],p['Aa']*L/2,.58,p['alt']*L*.45,.01*L,1),va),'Correr':(p['Tc'],1,marcha(p['Tc'],p['Ac']*L/2,.5,p['alt']*L*.55,.02*L,1.6),vc),
 'Dano':(.5,0,dano,0),'Morte':(1.4,0,morte,0),'Morto':(1.0,1,lambda t:FIMd,0),'Esconder':(1.25,0,esconder,0),'Escondido':(1.0,1,lambda t:esc(1,1),0)}
if NOME=='besouro_rochoso': CL['Ataque']=(.85,0,ataque,0)
so=sys.argv[-1].split(',') if sys.argv[-1]!='--' else None
for k,c in CL.items():
    if not so or k in so:
        n_=round(c[0]*FPS); T_=n_/FPS; f=c[2]
        if k in ('Andar','Correr') and abs(T_-c[0])>1e-6: f=marcha(T_,p['Aa' if k=='Andar' else 'Ac']*L/2,.58 if k=='Andar' else .5,p['alt']*L*(.45 if k=='Andar' else .55),(.01 if k=='Andar' else .02)*L,1 if k=='Andar' else 1.6); c=(T_,1,f,vel(T_,p['Aa' if k=='Andar' else 'Ac']*L/2,.58 if k=='Andar' else .5))
        grava(k,c[0],bool(c[1]),f,c[3],{'dano':.36} if k=='Ataque' else None)
