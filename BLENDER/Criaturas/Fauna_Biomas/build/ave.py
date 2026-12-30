"""Clipes das aves pousadas/andando. blender -b rig/x.blend -P build/ave.py -- [Clipe,...]"""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from base import *
# pa/pc passada (fracao da perna util), ta/tc periodo, arf = quanto o corpo deita para a frente ao morrer, com = divisao da descida para comer (Pelve, Peito, pescoco, cabeca), vira = giro da cabeca no alerta
P0=dict(ta=.8,pa=.75,tc=.42,pc=1.3,bc=.38,ergue=.25,ergue_c=.32,pit=30,arf=25,com=(22,12,40,20),vira=35,bate=8,agacha=.10,cabm=15,alto=8,asaM=9)
PA={'garca':dict(ta=1.3,pa=.95,tc=.62,pc=1.45,bc=.42,arf=34,abre=.03,com=(30,14,0,0),pes_com=(30,62,72,68),vira=28,agacha=.22,cabm=4,alto=10,pit=34,asaM=7),
 'avestruz':dict(ta=1.15,pa=.85,tc=.5,pc=1.9,bc=.34,arf=0,abre=.04,com=(14,8,0,0),pes_com=(22,55,80,66),vira=30,agacha=.20,cabm=10,alto=6,pit=36,asaM=8,ergue_c=.34),
 'aguia':dict(sobe=13,arf=30,com=(30,12,22,14),vira=42,agacha=.12),'coruja':dict(sobe=18,arf=62,com=(46,14,0,0),pes_com=(2,58),vira=78,agacha=.12,ta=.7,pa=.6,cabm=0,mb=.10),
 'abutre':dict(sobe=14,arf=44,com=(34,12,0,0),pes_com=(30,58,64),vira=38,agacha=.12),'gaivota':dict(cabm=22,arf=30,com=(24,8,0,0),pes_com=(38,70),vira=36,agacha=.10,ta=.6,pa=.8,tc=.34),'corvo':dict(sobe=5,arf=28,com=(26,12,26,16),vira=40,agacha=.10,ta=.6,pa=.8,tc=.34)}
p={**P0,**PA[NOME]}
patas({l:('Coxa'+l,'Canela'+l,'Pe'+l,'DedosPe'+l) for l in 'ED'})
g=LEG['E']; m_=(g['N']-g['B']).length; L=min(HD['CoxaE'].z,g['L1']+g['L2']+m_); PZ=[b for b in OS if b.startswith('Pescoco')]; NP=len(PZ); TX=[b for b in OS if b.startswith('Cauda')]
tr=reg('Pelve','Peito'); cabm=reg('Cabeca'); MEIO={k:(LEG['E']['B'].y+LEG['D']['B'].y)/2-LEG[k]['B'].y for k in LEG}; _todo=np.ones(len(CO),bool); naop=~reg('Dedos','Pe','Canela','Coxa')|reg('Pelve','Peito')
print('L %.2f tarso %.2f'%(L,m_))
_c=TL['Cabeca']-HD['Cabeca']; ARF=math.degrees(math.atan2(-_c.z,-_c.y))
def cab(rx=0,rz=0,ry=0,c=0):
    """rx dividido pelo pescoco e cabeca; c = so a cabeca"""
    r={b:(rx/(NP+1),ry/(NP+1),rz*.5/NP) for b in PZ}; r['Cabeca']=(rx/(NP+1)+c,ry/(NP+1)+ry*.3,rz*.5); return r
def asas(a,e=1,d=1): return {'AsaE':(0,-a*e,-a*.7*e),'AsaD':(0,a*d,a*.7*d)}
def cauda(rx=0,rz=0): return {b:(rx,0,rz) for b in TX}
def respira(t,T,a=1.): s=math.sin(2*pi*t/T); return {'Peito':(-1.1*a*s,0,0),PZ[0]:(1.0*a*s,0,0)}
def salto(t,pts):
    """giro em saltinhos (as aves viram a cabeca de repente e param)"""
    v=pts[0][1]
    for (a,x),(b,y) in zip(pts,pts[1:]):
        if t>=b: v=y
        elif t>b-.14: return v+(y-v)*su((t-b+.14)/.14)
        elif t>=a: v=x
    return v
def parado(t,T=4.0):
    w=2*pi*t/T; k=max(0,math.sin(w-.4))**14; v=p['vira']*.45; z=salto(t,[(0,0),(.9,v),(2.1,-v*.7),(2.9,-v*.2),(3.9,0)]); return dict(corpo=(.008*L*math.sin(w),0,.004*L*math.sin(2*w)-.004*L),rot=junta(respira(t,T/2),cab(1.2*math.sin(w),z,0,4*k),cauda(0,3*math.sin(w*4)*k),asas(1.5*k)))
def alerta(t,T=3.0):
    v=p['vira']; z=salto(t,[(0,0),(.3,v),(1.15,-v),(2.0,v*.35),(2.9,0)]); a=p['alto']; e=ch(t,[(0,.6),(.25,1),(2.7,1),(3.0,.6)]); return dict(corpo=(0,0,-.005*L),rot=junta(respira(t,T/4,.6),{'Peito':(-3*e,0,0)},cab(-a*e,z,0,a*e*.8),cauda(3*e),asas(4*e)))
ELE=[math.degrees(math.atan2((TL[b]-HD[b]).z,-(TL[b]-HD[b]).y)) for b in PZ]              # elevacao de cada osso do pescoco em repouso
def pesc(alvos,cabeca,corpo,q=1.0):
    """pescoco e cabeca por angulo absoluto (graus abaixo do horizonte), descontando o que o corpo ja inclinou"""
    r={}; ac=corpo
    for b,e,t in zip(PZ,ELE,alvos): c=(e+t)*q+corpo*(1-q) if q<1 else e+t; r[b]=(c-ac,0,0); ac=c
    r['Cabeca']=((cabeca-ARF)*q+corpo*(1-q)*0-ac if q>=1 else (cabeca-ARF)*q-ac+corpo*(1-q),0,0); return r
def come(k):
    a=min(k,1.0); b=max(0,k-1); c=p['com']; q=a+.45*b; bp=(c[0]+c[1])*q
    if 'pes_com' in p: r={'Pelve':(c[0]*q,0,0),'Peito':(c[1]*q,0,0),**pesc(p['pes_com'][:-1],p['pes_com'][-1],bp,a)}
    else:
        r={'Pelve':(c[0]*q,0,0),'Peito':(c[1]*q,0,0)}; r.update({x:(c[2]*q/NP,0,0) for x in PZ}); r['Cabeca']=(c[3]*q,0,0)
    return dict(corpo=(0,.05*L*a,-p['agacha']*L*(a+b)),rot=junta(r,cauda(-c[0]*.3*q)))
KC=resolve(come,.02*L,0,2.6,cabm); print('  comer k %.2f'%KC)
def comer(t,T=3.0):
    # bica, levanta um pouco para engolir, bica de novo
    k=ch(t,[(0,1),(.12,.93),(.24,1),(.36,.93),(.48,1),(.7,1),(1.15,.62),(1.6,.62),(1.95,1),(2.07,.93),(2.2,1),(2.32,.93),(2.45,1),(3.0,1)]); v=ch(t,[(0,0),(.7,0),(1.1,1),(1.6,1),(2.0,0),(3,0)]); r=come(KC*k); return soma(r,dict(rot=junta({'Cabeca':(-10*v,0,9*math.sin(2*pi*t/T*2)*v)},cauda(0,2*math.sin(2*pi*t/T*2)))))
def dano(t):
    k=ch(t,[(0,0),(.08,1),(.5,0)]); f=k*math.sin(t*34); return dict(corpo=(-.05*L*k,.07*L*k,-.07*L*k),rot=junta({'Pelve':(-6*k,5*k,-5*k)},cab(-14*k,-16*k,8*k,8*k),asas(16*k+8*f,1.1,.8),cauda(8*k,6*k)))
def passo(u,beta,Am,alt,pit,k):
    h=LEG[k]['B'].z; so_=lambda an:.9*m_*(1-math.cos(math.radians(an)))
    if u<beta: s=u/beta; q=su((s-.62)/.38); return (0,Am*(s-.5),.6*h*q,pit*(2*s-1)*.35*(1-q)+pit*q-6*(1-s),0,0)
    s=(u-beta)/(1-beta); vs=Am/beta*(1-beta); h00=2*s**3-3*s*s+1; h10=s**3-2*s*s+s; h01=-2*s**3+3*s*s; h11=s**3-s*s; y=h00*Am/2+h10*vs+h01*(-Am/2)+h11*vs
    an=ch(s,[(0,pit),(.36,pit*2.0),(.85,-pit*.45),(1,-pit*.35-6)]); return (0,y+.55*m_*max(0,math.sin(math.radians(an)))*math.sin(pi*s),.6*h*(1-su(s*1.1))+alt*math.sin(pi*s)**.9*(1-.3*s)+so_(an)*.5*math.sin(pi*s),an,0,ch(s,[(0,0),(.3,38),(.62,26),(.92,-6),(1,0)]))
def marcha(T,Am,beta,alt,baixa,corre,pit):
    def f(t):
        w=2*pi*t/T; pes={}
        for k,fa in (('E',0),('D',.5)): q=list(passo((t/T+fa)%1,beta,Am,alt,pit,k)); q[1]+=MEIO[k]; q[0]=-.18*abs(LEG[k]['B'].x)*(1.6 if corre else 1); pes[k]=tuple(q)
        s=math.sin(w-2*pi*beta/2+pi/2)                                                    # apoio E no meio = corpo sobre E
        bal=math.sin(2*w+.5); inc=6 if corre else 2; cb=3.2 if not corre else 1.5
        return dict(corpo=(.045*L*s*(.5 if corre else 1),.0,-baixa*L+(.03 if corre else .014)*L*math.sin(2*w+(2.4 if corre else .4))),pes=pes,rot=junta({'Pelve':(inc+1.0*bal,2.6*s,3.0*math.cos(w-pi*beta+pi/2)),'Peito':(0,-1.6*s,-2.2*math.cos(w-pi*beta+pi/2))},cab(-inc*.8+cb*bal,0,-1.0*s,-cb*bal*1.0-inc*.3),cauda(1.5*bal+(p.get('sobe',0) if corre else .35*p.get('sobe',0)),-3*math.cos(w-pi*beta+pi/2)),asas((7 if corre else 0)+(2 if corre else 0)*math.sin(2*w))))
    return f
def ajusta(T,Am,beta,alt,baixa,corre,pit,mb):
    for i in range(70):
        f=marcha(T,Am,beta,alt,baixa,corre,pit); ERR[0]=0; [pose(f(T*j/24)) for j in range(24)]
        if ERR[0]<.01*L: break
        if baixa<mb: baixa+=.01
        else: Am*=.97
    print('  ajuste','corre' if corre else 'anda','baixa %.3f passada %.2f erro %.3f'%(baixa,Am,ERR[0])); return f,Am
# morte: corpo deita de barriga, tarsos dobrados no chao (como ave sentada), pescoco e cabeca no chao, asas um pouco caidas
CM=p['cabm']
def caido(z,kc=0,q=1):
    r={'Pelve':(p['arf'],4*q,0)}
    if NP>2: r.update({x:(v[0],0,8) for x,v in pesc((kc*32,kc*24,kc*12),CM,p['arf']).items()})
    else: r.update({x:(kc*30,0,8) for i,x in enumerate(PZ)}); tot=p['arf']+sum(r[x][0] for x in PZ); r['Cabeca']=(CM-ARF-tot,12*q,8)
    pes={}; T_=pose(dict(corpo=(0,0,z),rot=r))['Pelve']@RM['Pelve'].inverted()
    for k in LEG:
        g=LEG[k]; S=T_@g['S']; m=(g['N']-g['B']).length; pes[k]=(p.get('abre',.10)*L,S.y+.10*g['L2']-m*.97-g['B'].y+(.05*L if k=='E' else -.05*L),.02*L,-80,10,4)
    return dict(corpo=(0,0,z),rot=junta(r,asas(p['asaM'],1.2,.9),cauda(-p['arf']*.12,3)),pes=pes,fora=.25)
KX=2.4 if NP>2 else 1.7
ZC=resolve(lambda x:caido(-x),.015*L,0,H*.8,tr); KM=resolve(lambda k:caido(-ZC,k),.012*L,-2,KX,cabm); FIM=caido(-ZC,KM)
for _ in range(3):
    ZC=resolve(lambda x:{**caido(-x,KM)},.01*L,0,H*.8,tr); KM=resolve(lambda k:caido(-ZC,k),.012*L,-2,KX,cabm)
if KM>KX-.02:                                                                           # pescoco curto: o bico encosta com a cabeca caida
    def _cm(x):
        global CM; CM=x; return caido(-ZC,KM)
    CM=resolve(_cm,.012*L,CM,82,cabm); print('  cabeca caida',round(CM))
FIM=caido(-ZC,KM)
for i,b in enumerate(TX):                                                                # cauda pousa no chao
    m=DOM==b
    if not m.any(): continue
    zz=pele(pose(FIM))[m,2].min(); print('  cauda',b,'%.2f'%zz)
    if abs(zz)>.03*L: x=resolve(lambda x:{**FIM,'rot':{**FIM['rot'],b:(-x,0,3)}},.01*L,-40,55,m); FIM['rot']={**FIM['rot'],b:(-x,0,3)}
_z=pele(pose(FIM))[:,2]; print('  caido z %.2f cabeca k %.2f fundo'%(-ZC,KM),{b:round(float(_z[DOM==b].min()),2) for b in OS if (DOM==b).any()})
def morte(t):
    c0=dict(corpo=(.04*L,.05*L,.0),rot=junta({'Pelve':(-6,4,0)},cab(-22,14,8,10),asas(20,1.1,.9))); a=mix(dict(rot={}),c0,ch(t,[(0,0),(.22,1)])); r=mix(a,FIM,ch(t,[(.22,0),(.85,1)])); f=(1-su((t-.5)/.35))*su(t/.15)*math.sin(t*30)*6; r['rot']=junta(r['rot'],asas(f)); b=math.exp(-6*max(0,t-.85))*math.sin(15*max(0,t-.85))
    if b>0: r['corpo']=tuple(x+y for x,y in zip(r['corpo'],(0,0,.025*L*b)))
    return r
CL={'Parado':(4.0,1,parado,0),'Alerta':(3.0,1,alerta,0),'Comer':(3.0,1,comer,0),'Dano':(.5,0,dano,0),'Morte':(1.5,0,morte,0),'Morto':(1.0,1,lambda t:FIM,0)}
so=sys.argv[-1].split(',') if sys.argv[-1]!='--' else None
if not so or 'Andar' in so: f,Am=ajusta(p['ta'],p['pa']*L,.62,p['ergue']*L*.5,.02,0,p['pit'],.13); CL['Andar']=(p['ta'],1,f,Am/.62/p['ta'])
if not so or 'Correr' in so: f,Am=ajusta(p['tc'],p['pc']*L,p['bc'],p['ergue_c']*L*.6,.05,1,p['pit']*1.35,p.get('mb',.20)); CL['Correr']=(p['tc'],1,f,Am/p['bc']/p['tc'])
def chute(t):                                                                           # avestruz: levanta a pata, chuta para a frente e para baixo, volta
    B_=LEG['E']['B']; y=ch(t,[(0,0),(.22,-.15),(.40,-.62),(.52,-.5),(.9,0)])*L; z=ch(t,[(0,0),(.22,.50),(.36,.52),(.50,.24),(.9,0)])*L; an=ch(t,[(0,0),(.2,62),(.38,-52),(.5,-40),(.9,0)]); d=ch(t,[(0,0),(.2,40),(.38,-38),(.5,-20),(.85,0)]); k=ch(t,[(0,0),(.22,1),(.5,.8),(.9,0)]); return dict(corpo=(-.11*L*k,.03*L*k,-.05*L*k),pes={'E':(-.1*abs(B_.x)*k,y,z,an,0,d)},rot=junta({'Pelve':(-9*k,-4*k,0)},cab(6*k,0,0,-4*k),asas(18*k),cauda(6*k)))
if NOME=='avestruz': CL['Ataque']=(.9,0,chute,0)
for k,c in CL.items():
    if not so or k in so: grava(k,c[0],bool(c[1]),c[2],c[3],{'dano':.40} if k=='Ataque' else None)
