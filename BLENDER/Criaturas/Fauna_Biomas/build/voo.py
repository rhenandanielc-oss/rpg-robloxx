"""Clipes dos modelos de asas abertas. blender -b rig/x_voo.blend -P build/voo.py -- [Clipe,...]"""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from base import *
P0=dict(T=.5,up=38,dn=30,plana=5,vira=22,dob=1.0)
PA={'garca_voo':dict(T=.72,up=34,dn=30,vira=8),'abutre_voo':dict(T=.76,up=34,dn=28,plana=8),'gaivota_voo':dict(T=.5,up=36,dn=28),'corvo_voo':dict(T=.4,up=42,dn=32),'aguia_voo':dict(T=.62,up=38,dn=30,plana=6),'coruja_voo':dict(T=.52,up=40,dn=32)}
p={**P0,**PA[NOME]}; ENV=CO[:,0].max(); PZ=[b for b in OS if b.startswith('Pescoco')]; NP=len(PZ); TX=[b for b in OS if b.startswith('Cauda')]; PR=[b for b in OS if b.startswith('Perna')]; todo=np.ones(len(CO),bool)
def asa(a1,a2=0,a3=0,g1=0,g2=0,g3=0,t1=0,l=None):
    """a = sobe (graus), g = ponta para tras, t = torcao (bordo de ataque desce)"""
    r={}
    for s,k in ((1,'E'),(-1,'D')):
        if l and k!=l: continue
        r['AsaA'+k]=(t1,-a1*s,g1*s); r['AsaB'+k]=(0,-a2*s,g2*s); r['AsaC'+k]=(0,-a3*s,g3*s)
    return r
def cab(rx=0,rz=0,c=0): r={b:(rx/(NP+1),0,rz*.5/max(NP,1)) for b in PZ}; r['Cabeca']=(rx/(NP+1)+c,0,rz*.5); return r
def pern(rx=0,rz=0): return {b:(rx,0,rz) for b in PR}
def bate(t,T,f=1.0,q=1.0):
    w=2*pi*t/T; u=(.5+.5*math.cos(w))**1.4; ul=(.5+.5*math.cos(w-.75))**1.4; d=(.5-.5*math.cos(w-.35))**1.3; m=(p['up']-p['dn'])/2; A_=(p['up']+p['dn'])/2
    return dict(corpo=(0,0,-.055*ENV*f*math.sin(w-.55)),rot=junta({'Pelve':(-3*f*math.cos(w+.2),0,0)},cab(3*f*math.cos(w+.2)),asa(m+A_*f*math.sin(w),-20*u*f+4*d,-30*ul*f+11*d*f,-9*u*f,-6*u*f*q,30*ul*f*p['dob'],8*f*(d-u)),{b:(5*f*math.sin(w-.9),0,0) for b in TX},pern(3*f*math.sin(w-1.3))))
def voar(t): return bate(t,p['T'])
def planar(t,T=4.0):
    w=2*pi*t/T; g=p['plana']; z=ch(t,[(0,0),(.7,p['vira']),(1.6,p['vira']*.8),(2.1,-p['vira']*.7),(3.1,-p['vira']*.6),(3.7,0),(4,0)]); return dict(corpo=(0,0,.012*ENV*math.sin(w)),rot=junta({'Pelve':(1.0*math.sin(w+.7),3.5*math.sin(w),0)},cab(2,z),asa(g+1.2*math.sin(w+.5),1.5*math.sin(w*2),4+2.0*math.sin(w*3+1),0,0,4+2*math.sin(w)),{b:(1.5*math.sin(w*2),4*math.sin(w+.6),3*math.sin(w+.6)) for b in TX},pern(1.5*math.sin(w))))
# morto: de barriga no chao, asas abertas caidas ate encostar, cabeca no chao
RM_=dict(corpo=(0,0,0),rot=junta({'Pelve':(0,5,0)},asa(0,0,0,12,6,20,0),pern(-4)))
def com(c,b,v): r=dict(c); r['rot']=junta(c['rot'],{b:v}); return r
def pousa(c,b,v,a,z,m,alvo=.01):
    x=resolve(lambda x:com(c,b,tuple(x*i for i in v)),alvo*ENV,a,z,m); return com(c,b,tuple(x*i for i in v)),x
tr=reg('Pelve','Peito'); c=RM_; c=dict(c,corpo=(0,0,.004*ENV-zmin(c,tr)))
for s,l in ((1,'E'),(-1,'D')):
    ms=reg('AsaA'+l,'AsaB'+l,'AsaC'+l)
    def cai(x,c=c):
        r=com(c,'AsaA'+l,(0,s*x,0)); r=com(r,'AsaB'+l,(0,-s*(x+5*s)+s*2,0)); return r
    x=resolve(cai,.004*ENV,-20,45,ms); c=cai(x); print('  asa',l,'%.0f'%x,end='')
mc=reg('Cabeca','Pescoco')
def baixa(x,c=c):
    r=c
    for b in PZ: r=com(r,b,(x/max(NP,1)*1.5,0,4))
    return com(r,'Cabeca',(-x*.9,0,6))
x=resolve(baixa,.006*ENV,-15,50,mc); c=baixa(x); print('  pescoco %.0f'%x,end='')
for b in TX: c,x=pousa(c,b,(-1,0,0),-30,30,DOM==b); print('  ',b,'%.0f'%x,end='')
for b in PR: 
    if (reg(b,'Pe'+b[-1])).any(): c,x=pousa(c,b,(-1,0,0),-40,25,reg(b,'Pe'+b[-1])&~reg('Pelve','Peito')); print('  ',b,'%.0f'%x,end='')
print(); FIM=c
CL={'Voar':(p['T'],1,voar,11*ENV/4/p['T']*.5),'Planar':(4.0,1,planar,0),'Morto':(1.0,1,lambda t:FIM,0)}
def garra(t):
    # freia abrindo as asas, joga as garras para a frente, agarra e volta a planar
    k=ch(t,[(0,0),(.32,1),(.58,1),(1.1,0)]); g=ch(t,[(.08,0),(.40,1),(.66,1),(1.08,0)]); b=ch(t,[(.36,0),(.48,1),(.62,.8),(1.0,0)]); f=math.sin(2*pi*t/.36)*ch(t,[(0,0),(.25,1),(.8,1),(1.1,0)])
    return dict(corpo=(0,-.16*ENV*b+.05*ENV*k*(1-b),.05*ENV*k-.05*ENV*b),rot=junta({'Pelve':(-38*k+14*b,0,0)},cab(30*k-10*b,0,6*k),asa(5+26*k+16*f-14*b,-6*k-5*f,6*k+6*f,16*k,-8*k,14*k-8*b,-10*k),{x:(-16*k,0,0) for x in TX},{'PernaE':(-118*g,0,-6*g),'PernaD':(-108*g,0,6*g),'PeE':(-62*g+30*b,0,0),'PeD':(-58*g+30*b,0,0)}))
if NOME=='aguia_voo': CL['Ataque']=(1.1,0,garra,0)
so=sys.argv[-1].split(',') if sys.argv[-1]!='--' else None
for k,c in CL.items():
    if not so or k in so: grava(k,c[0],bool(c[1]),c[2],0,{'dano':.48} if k=='Ataque' else None)
