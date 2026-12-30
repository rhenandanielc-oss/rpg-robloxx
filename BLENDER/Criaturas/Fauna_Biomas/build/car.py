"""Clipes do caranguejo (anda de lado, para o lado E = +X). blender -b rig/caranguejo.blend -P build/car.py -- [Clipe,...]"""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from base import *
K8=[f'{i}{l}' for i in (1,2,3,4) for l in 'ED']; patas({k:('Coxa'+k,'Canela'+k) for k in K8},'Torax'); CHAO={k:-CO[reg('Canela'+k),2].min() for k in K8}; TR=reg('Torax'); BZ=CO[TR,2].min(); todo=np.ones(len(CO),bool); L=CO[:,0].max()*2
G={k:.5*((int(k[0])+(k[1]=='D'))%2) for k in K8}
def pe(d=None): d=d or {}; return {k:tuple(a+b for a,b in zip((0,0,CHAO[k]),tuple(d.get(k,()))+(0,)*(3-len(d.get(k,()))))) for k in K8}
def garra(l,sobe=0,dentro=0,frente=0,abre=0,pin=0,pd=0):
    """sobe = levanta o braco; dentro = traz a ponta para a boca; frente = estica; pin = levanta a mao; abre = dedo"""
    s=1 if l=='E' else -1; return {'Braco'+l:(-sobe*.6,-sobe*.8*s,(-dentro*.3+frente*.9)*s),'Pinca'+l:(-pin*.75,.65*pin*s,(-dentro-frente*.35)*s),'Dedo'+l:(-.73*abre,.68*abre*s,0)}
def olhos(t,w=1): return {'OlhoE':(8*math.sin(w*t*1.7),10*math.sin(w*t*1.1),0),'OlhoD':(8*math.sin(w*t*1.7+1.9),-10*math.sin(w*t*1.1+1.2),0)}
def parado(t,T=4.0):
    w=2*pi*t/T; a=.5-.5*math.cos(w); b=.5-.5*math.cos(w+2.2); c1=ch(t,[(1.0,0),(1.2,1),(1.35,0),(1.5,1),(1.65,0)]); p1=ch(t,[(2.5,0),(2.7,1),(2.95,0)])
    return dict(corpo=(.02*math.sin(w),0,.03*math.sin(2*w)),rot=junta({'Torax':(.8*math.sin(2*w),.8*math.sin(w),0)},garra('E',5*a,0,0,14*c1+3,4*a),garra('D',5*b,0,0,4+10*b,4*b),{'OlhoE':(8*math.sin(w*2),10*math.sin(w),0),'OlhoD':(8*math.sin(w*2+2),10*math.sin(w+1),0)}),pes=pe({'2D':(.12*p1,0,.18*p1),'3E':(.0,0,0)}))
def alerta(t,T=2.4):
    w=2*pi*t/T; return dict(corpo=(.05*math.sin(w),.05,.16+.02*math.sin(2*w)),rot=junta({'Torax':(-9,1.5*math.sin(w),0)},garra('E',30+3*math.sin(w),-22,10,26+4*math.sin(w*2),26),garra('D',30+3*math.sin(w+1.5),-22,10,26+4*math.sin(w*2+1),26),{'OlhoE':(-6,8*math.sin(w),0),'OlhoD':(-6,8*math.sin(w+.7),0)}),pes=pe())
def comer(t,T=2.4):
    # cada garra pega no chao e leva a boca, uma de cada vez
    r={}
    for l,f in (('E',0),('D',.5)):
        u=(t/T+f)%1; m=ch(u,[(.0,0),(.12,0),(.38,1),(.62,1),(.9,0),(1,0)]); ab=ch(u,[(0,1),(.10,1),(.16,0),(.42,0),(.52,1),(1,1)]); r=junta(r,garra(l,6*m,32*m,-4*m,15*ab,30*m+2*(1-m)))
    w=2*pi*t/T; return dict(corpo=(.02*math.sin(w),-.04,-.02+.01*math.sin(4*w)),rot=junta({'Torax':(3,1.2*math.sin(w),0)},r,{'OlhoE':(5*math.sin(w*2),0,0),'OlhoD':(5*math.sin(w*2+1),0,0)}),pes=pe())
def marcha(T,Am,beta,alt,baixa,bal):
    def f(t):
        u=t/T; d={}
        for k in K8:
            s=1 if k[1]=='E' else -1; v=(u+G[k]+.04*int(k[0]))%1
            if v<beta: x=Am-2*Am*v/beta; z=0
            else: q=(v-beta)/(1-beta); x=-Am+2*Am*su(q); z=alt*math.sin(pi*q)
            x+=-.12*Am*s; d[k]=(x*s,0,z)
        w=2*pi*u; return dict(corpo=(0,.02*math.sin(w)*bal,-baixa+.025*bal*math.cos(2*w)),rot=junta({'Torax':(.8*bal*math.sin(w),1.4*bal*math.sin(2*w),1.2*bal*math.cos(w))},garra('E',8+2*math.sin(w),4,0,6,6+2*math.sin(w+1)),garra('D',8+2*math.sin(w+2),4,0,6,6+2*math.sin(w+3)),{'OlhoE':(3*math.sin(w),4,0),'OlhoD':(3*math.sin(w+1),4,0)}),pes=pe(d))
    return f
def dano(t):
    k=ch(t,[(0,0),(.09,1),(.2,.7),(.5,0)]); s=math.sin(t*40)*k*(1-t/.5); return dict(corpo=(.06*s,.12*k,-.16*k),rot=junta({'Torax':(-5*k,4*k+3*s,4*s)},garra('E',-4*k,20*k,0,-3*k,10*k),garra('D',-4*k,20*k,0,-3*k,10*k),{'OlhoE':(40*k,0,0),'OlhoD':(40*k,0,0)}),pes=pe())
def ataque(t):
    r=ch(t,[(0,0),(.22,1),(.33,0)]); b=ch(t,[(.22,0),(.36,1),(.50,.9),(.9,0)]); ab=ch(t,[(0,0),(.22,1),(.33,1),(.38,0)]); 
    return dict(corpo=(-.10*b,.12*r-.30*b,.08*r-.03*b),rot=junta({'Torax':(-6*r+2*b,0,-8*r+13*b)},garra('E',24*r+8*b,-26*r+6*b,18*r+34*b,34*ab-4*b,20*r+12*b),garra('D',14*r+6*b,10*r,0,10*r,12*r),{'OlhoE':(-6*r,0,0),'OlhoD':(-6*r,0,0)}),pes=pe({'1E':(0,-.05*b,.10*math.sin(pi*min(1,max(0,(t-.2)/.16))))}))
def caido(k):
    c=dict(corpo=(0,0,-(BZ-.01)*k),rot=junta({'Torax':(1.5*k,3*k,3*k)},garra('E',-4*k,-14*k,0,9*k,0),garra('D',-4*k,-6*k,0,5*k,0),{'OlhoE':(45*k,10*k,0),'OlhoD':(38*k,-14*k,0)}),pes=pe({x:(.10*k*(1 if x[1]=='E' else .3),(.10*(int(x[0])-2.5))*k,0) for x in K8})); return c
FIM=caido(1); FIM['corpo']=(0,0,FIM['corpo'][2]-zmin(FIM,TR)+.01)
for l in 'ED':
    m=reg('Braco'+l,'Pinca'+l,'Dedo'+l); f=lambda x,l=l:dict(FIM,rot=junta(FIM['rot'],garra(l,-x*.5,0,0,0,-x))); x=resolve(f,.015,-45,25,m); FIM=f(x); print('  garra',l,'%.0f'%x)
def morte(t):
    a=ch(t,[(0,0),(.12,1),(.32,.4),(.45,0)]); s=math.sin(t*42)*ch(t,[(0,1),(.5,.6),(1.0,0)]); k=ch(t,[(.25,0),(.72,1.0),(.82,.95),(.92,1)]); e=dict(corpo=(.05*s,.10*a,-.12*a),rot=junta({'Torax':(-6*a,4*s,3*s)},garra('E',22*a,-10*a,0,22*a,18*a),garra('D',18*a,-10*a,0,18*a,16*a),olhos(t*6)),pes=pe()); r=mix(e,FIM,k); tr=ch(t,[(.85,0),(.95,1),(1.3,0)])*math.sin(t*45); r['rot']=junta(r['rot'],{'DedoE':(-5*tr,0,0),'DedoD':(-4*tr,0,0)}); return r
CL={'Parado':(4.0,1,parado,0),'Alerta':(2.4,1,alerta,0),'Comer':(2.4,1,comer,0),'Dano':(.5,0,dano,0),'Ataque':(.9,0,ataque,0),'Morte':(1.4,0,morte,0),'Morto':(1.0,1,lambda t:FIM,0)}
for k,T,A_,be,alt,bx,bl in (('Andar',.6,.30,.56,.20,.02,1),('Correr',.3333333,.46,.5,.26,.08,1.6)): CL[k]=(T,1,marcha(T,A_,be,alt,bx,bl),2*A_/(be*T))
so=sys.argv[-1].split(',') if sys.argv[-1]!='--' else None
for k,c in CL.items():
    if not so or k in so: grava(k,c[0],bool(c[1]),c[2],c[3],{'dano':.36} if k=='Ataque' else None)
