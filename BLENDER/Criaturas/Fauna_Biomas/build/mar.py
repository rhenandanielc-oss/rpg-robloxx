"""Clipes da mariposa: Voar, Planar, Parado (pousada), Morto."""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from base import *
def asa(a1,a2=0,b1=None,b2=0,g=0,t=0):
    b1=a1 if b1 is None else b1; r={}
    for s,k in ((1,'E'),(-1,'D')): r['AsaA1'+k]=(t,-a1*s,g*s); r['AsaA2'+k]=(0,-a2*s,0); r['AsaB1'+k]=(t,-b1*s,g*.6*s); r['AsaB2'+k]=(0,-b2*s,0)
    return r
def ante(e,d=None): d=e if d is None else d; return {'AntenaE':(e,0,e*.4),'AntenaD':(d,0,-d*.4)}
def voar(t,T=.3):
    w=2*pi*t/T; A_=50; m=12; s=math.sin(w); return dict(corpo=(0,0,-.16*math.sin(w-.5)),rot=junta({'Torax':(-6-5*math.cos(w),0,0),'Abdome':(8*math.sin(w-1),0,0),'Cabeca':(4+4*math.cos(w),0,0)},asa(m+A_*s,-16*math.cos(w),m+A_*math.sin(w-.4)*.92,-14*math.cos(w-.4),5*math.cos(w),6*math.cos(w)),ante(5*math.sin(w-1))))
def planar(t,T=2.4):
    w=2*pi*t/T; return dict(corpo=(0,0,.05*math.sin(w)),rot=junta({'Torax':(1.5*math.sin(w+.7),5*math.sin(w),0),'Abdome':(3*math.sin(w-1),0,0)},asa(16+4*math.sin(w+.5),2*math.sin(2*w),13+4*math.sin(w+.1),2*math.sin(2*w+1)),ante(4*math.sin(2*w),4*math.sin(2*w+1.2))))
def parado(t,T=4.0):
    k=ch(t,[(0,0),(1.1,1),(1.5,1),(2.6,0),(2.9,0),(3.1,.35),(3.35,0),(4,0)]); w=2*pi*t/T; return dict(corpo=(0,0,0),rot=junta({'Abdome':(2*math.sin(2*w),0,0),'Cabeca':(2*math.sin(w),0,4*math.sin(w))},asa(3+56*k,6*k,1+50*k,5*k),ante(7*math.sin(2*w),7*math.sin(2*w+1.6))))
todo=np.ones(len(CO),bool)
def f(a): return dict(corpo=(0,0,0),rot=junta({'Torax':(0,7,0),'Abdome':(-6,0,5),'Cabeca':(-3,0,5)},asa(0,0,0,0,8)))
FIM=f(0); FIM['corpo']=(0,0,.008-zmin(FIM,reg('Torax','Cabeca')))
for s,l in ((1,'E'),(-1,'D')):
    for a in 'AB':
        for b in (f'Asa{a}1{l}',f'Asa{a}2{l}'): g=lambda x:dict(FIM,rot=junta(FIM['rot'],{b:(0,x*s,0)})); x=resolve(g,.012,-40,55,DOM==b); FIM=g(x); print('  ',b,'%.0f'%x,end='')
g=lambda x:dict(FIM,rot=junta(FIM['rot'],{'Abdome':(-x,0,0)})); x=resolve(g,.012,-20,30,DOM=='Abdome'); FIM=g(x); print('   abd %.0f'%x)
for l in 'ED':
    g=lambda x:dict(FIM,rot=junta(FIM['rot'],{'Antena'+l:(x,0,0)})); x=resolve(g,.012,-40,40,DOM=='Antena'+l); FIM=g(x); print('   ant %.0f'%x)
CL={'Voar':(.3,1,voar,0),'Planar':(2.4,1,planar,0),'Parado':(4.0,1,parado,0),'Morto':(1.0,1,lambda t:FIM,0)}
so=sys.argv[-1].split(',') if sys.argv[-1]!='--' else None
for k,c in CL.items():
    if not so or k in so: grava(k,c[0],bool(c[1]),c[2],0,None)
