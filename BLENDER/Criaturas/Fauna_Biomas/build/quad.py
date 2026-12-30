"""Clipes dos quadrupedes. blender -b rig/x.blend -P build/quad.py -- [Clipe,...]"""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from base import *
# passo_a/passo_c = passada (fracao da perna) andar/correr; ta/tc = periodo; gal = galope, trote ou salto; cab = pescoco que balanca; came = pernas abrem para comer
P0=dict(ta=1.0,pa=.75,tc=.5,pc=1.15,bc=.32,marcha='galope',baixa_a=.03,baixa_c=.07,ergue=.22,ergue_c=.34,pit=34,flex=9,orelha=1,cau=6,bal=1.0,alerta=1.0,sprawl=0)
PA={'tatu':dict(ta=.8,pa=.6,tc=0.40,pc=1.05,bc=0.25,marcha='salto',flex=7,cau=4,pit=26,orelha=.5),
 'lebre':dict(ta=.5,pa=.9,tc=0.40,pc=1.45,bc=0.145,marcha='salto',flex=19,cau=6,orelha=1.3),
 'raposa':dict(ta=.8,pa=.75,tc=0.44,pc=1.4,bc=0.165,flex=13,cau=5,orelha=1.2),
 'cabra_neves':dict(ta=1.15,pa=.6,tc=.55,pc=.95,bc=.34,flex=6,cau=8,pit=26,ergue_c=.26),
 'lagarto':dict(ta=.95,pa=.95,tc=0.46,pc=1.35,bc=0.38,marcha='trote',flex=0,cau=7,pit=22,ond=9,ergue=.24,sprawl=.35),
 'rato_espinhoso':dict(ta=.75,pa=.75,tc=0.4,pc=1.25,bc=0.31,marcha='trote',flex=0,cau=6,pit=24,ond=3),
 'ibex':dict(ta=1.05,pa=.68,tc=0.5,pc=1.05,bc=0.27,flex=8,cau=9,pit=28),
 'antilope':dict(ta=1.0,pa=.72,tc=0.46,pc=1.35,bc=0.15,flex=10,cau=12,pit=34,ergue_c=.3)}
p={**P0,**PA[NOME]}
patas({'FE':('BracoE','AntebracoE','MaoE','DedosE'),'FD':('BracoD','AntebracoD','MaoD','DedosD'),'TE':('CoxaE','CanelaE','PeE','DedosPeE'),'TD':('CoxaD','CanelaD','PeD','DedosPeD')})
LF=(HD['BracoE'].z+HD['BracoD'].z)/2; LT=(HD['CoxaE'].z+HD['CoxaD'].z)/2; L=(LF+LT)/2; TX=[b for b in OS if b.startswith('Cauda')]; ORE=[b for b in OS if b.startswith('Orelha')]; ESP=[b for b in OS if b.startswith('Espinho')]
tr=reg('Pelve','Coluna','Peito'); mt=tr&(CO[:,1]>HD['BracoE'].y+.1*L)&(CO[:,1]<HD['CoxaE'].y); BAR=np.percentile(CO[mt,2],1); cabm=reg('Cabeca'); COMP=HD['CoxaE'].y-HD['BracoE'].y
print('L %.2f barriga %.2f'%(L,BAR)); RETA=p.get('reta',0)
# o corpo pode estar com uma perna mais a frente no modelo: a marcha centra as duas no meio
MEIO={k:(LEG[k]['B'].y+LEG[k[0]+('D' if k[1]=='E' else 'E')]['B'].y)/2-LEG[k]['B'].y for k in LEG}
def cauda(f,amp,at=.6,cresce=.3,rx=0,base=0): return {b:(rx if i==0 else rx*.15,0,(RETA if i==0 else RETA*.35)+base+amp*(.7+cresce*i)*math.sin(f-at*i)) for i,b in enumerate(TX)}
def cabeca(rx=0,rz=0,ry=0): return {'Pescoco1':(rx*.35,ry*.2,rz*.3),'Pescoco2':(rx*.33,ry*.3,rz*.33),'Cabeca':(rx*.32,ry*.5,rz*.37)}
def orelhas(rx=0,abre=0,e=0,d=0):
    k=p['orelha']; return {b:((rx+(e if b[-1]=='E' else d))*k,(abre*(1 if b[-1]=='E' else -1))*k,0) for b in ORE}
def respira(t,T,a=1.0): s=math.sin(2*pi*t/T); return {'Coluna1':(-.45*a*s,0,0),'Coluna2':(-.45*a*s,0,0),'Peito':(-.5*a*s,0,0),'Pescoco1':(.9*a*s,0,0),'Pescoco2':(.5*a*s,0,0)}
def passo(u,beta,Am,alt,pit,fora,k):
    h=LEG[k]['B'].z
    if u<beta: s=u/beta; q=su((s-.66)/.34); return (0,Am*(s-.5),.5*h*q,pit*q,0,0)
    s=(u-beta)/(1-beta); vs=Am/beta*(1-beta); h00=2*s**3-3*s*s+1; h10=s**3-2*s*s+s; h01=-2*s**3+3*s*s; h11=s**3-s*s; y=h00*Am/2+h10*vs+h01*(-Am/2)+h11*vs
    pk=pit*(1.9 if k[0]=='F' else 1.3); an=ch(s,[(0,pit),(.34,pk),(.82,-10),(1,0)]); m_=(LEG[k]['N']-LEG[k]['B']).length; so=.9*m_*(1-math.cos(math.radians(an)))*min(1,4*s); return (fora*math.sin(pi*s),y,.5*h*(1-su(s*1.1))+alt*math.sin(pi*s)**.9*(1-.25*s)+so,an,0,ch(s,[(0,0),(.3,pk*.75),(.75,-8),(1,0)]))
def marcha(T,Am,beta,fases,alt,baixa,modo,cab=0,flex=0,bob=.02,pit=34):
    ond=p.get('ond',0)
    def f(t):
        w=2*pi*t/T; pes={}
        for k,fa in fases.items(): q=list(passo((t/T+fa)%1,beta,Am,alt,pit,.02*L,k)); q[1]+=MEIO[k]; pes[k]=tuple(q)
        if modo in('andar','trote'):
            rz=(2.2+ond)*math.cos(w+2*pi*fases['TE']); r=dict(corpo=(.012*L*math.sin(w+2*pi*fases['FE']),0,-baixa*L+bob*L*math.sin(2*w+(.6 if modo=='andar' else 1.6))),pes=pes,rot=junta({'Pelve':(0,1.6*math.sin(w+2*pi*fases['TE']),-rz),'Coluna1':(0,0,rz*.6),'Coluna2':(0,0,rz*.6),'Peito':(0,-1.4*math.sin(w+2*pi*fases['FE']),rz*.5)},cabeca(cab+p['bal']*2.6*math.sin(2*w+1.2),-rz*.7),cauda(w+.4,p['cau']*(.5 if modo=='andar' else .9),base=rz*.3),orelhas(2*math.sin(2*w),0)))
        else:
            a=2*pi*(t/T+fases['TE']); fx=flex*math.cos(a+.2)                                 # patas de tras tocando o chao = coluna dobrada
            r=dict(corpo=(0,.03*L*math.sin(a),-baixa*L+bob*L*2.2*math.cos(a+2.2)),pes=pes,rot=junta({'Pelve':(-fx*.9+3.5*math.sin(a),0,0),'Coluna1':(fx*.75,0,0),'Coluna2':(fx*.75,0,0),'Peito':(fx*.2-2*math.sin(a),0,0)},cabeca(cab-fx*.8-1.5*math.sin(a)),cauda(w,p['cau']*.35,rx=-3+5*math.sin(a+.8)),orelhas(-16+4*math.sin(a),0)))
        return r
    return f
def ajusta(T,Am,beta,fases,alt,baixa,modo,**k):
    """abaixa o corpo ate todas as patas alcancarem (erro de IK < 1% da perna)"""
    mb={'andar':.075,'trote':.17}.get(modo,.2); mb=p.get('mb',mb)
    for i in range(60):
        f=marcha(T,Am,beta,fases,alt,baixa,modo,**k); ERR[0]=0; [pose(f(T*j/24)) for j in range(24)]
        if ERR[0]<.012*L: break
        if baixa<mb: baixa+=.012
        else: Am*=.97
    print('  ajuste',modo,'baixa %.3f passada %.2f erro %.3f'%(baixa,Am,ERR[0])); return f,Am
LAT=dict(TE=0,FE=.75,TD=.5,FD=.25); DIA=dict(TE=0,FD=0.03,TD=.5,FE=.53); GAL=dict(TD=0,TE=.90,FD=.55,FE=.42); SAL=dict(TD=0,TE=.96,FD=.50,FE=.40)
def parado(t,T=4.0):
    w=2*pi*t/T; pk=max(0,math.sin(w*1.0-.8))**8; return dict(corpo=(.012*L*math.sin(w),0,.006*L*math.sin(2*w)-.004*L),rot=junta(respira(t,T/2),cabeca(1.5*math.sin(w+.6),4*math.sin(w)),cauda(w,p['cau']*.5),orelhas(0,0,14*pk,14*max(0,math.sin(w+1.6))**10)))
def alerta(t,T=3.2):
    w=2*pi*t/T; yz=ch(t,[(0,0),(.35,24),(1.35,22),(1.75,-24),(2.75,-20),(3.2,0)]); a=-13*p['alerta']
    return dict(corpo=(0,0,0),rot=junta(respira(t,T/4,.6),cabeca(a,yz,0),{'Peito':(-2,0,yz*.06)},cauda(w*2,p['cau']*.3,rx=5),orelhas(7,0,6*math.sin(w*3),6*math.sin(w*2+1))))
# comer: o pescoco desce, a cabeca fica apontada para baixo; se ainda faltar, a frente do corpo abaixa
_cb=TL['Cabeca']-HD['Cabeca']; ARF=math.degrees(math.atan2(-_cb.z,-_cb.y))                    # arfagem da cabeca em repouso (positivo = para baixo)
def come(k):
    a=min(k,1); ab=max(0,k-1); pv=6*ab; pt=6*a+6*ab; p1=30*a+7*ab; p2=22*a+5*ab; alvo=p.get('come_cab',64)*a
    return dict(corpo=(0,-.03*L*ab,-.05*L*ab),pes={'FE':(.10*L*ab,-.14*L*ab,0,0,0,0),'FD':(.10*L*ab,.02*L*ab,0,0,0,0)},rot=junta({'Pelve':(pv,0,0),'Coluna2':(2*ab,0,0),'Peito':(pt,0,0),'Pescoco1':(p1,0,0),'Pescoco2':(p2,0,0),'Cabeca':(alvo-ARF*a-pv-2*ab-pt-p1-p2,0,0)},cauda(0,0)))
KC=resolve(come,.04*L,0,4.5,cabm); print('  comer k %.2f'%KC)
def comer(t,T=3.0):
    w=2*pi*t/T; b=come(KC); return soma(b,dict(corpo=(0,0,0),rot=junta({'Cabeca':(2.2*math.sin(w*6),0,3*math.sin(w)),'Pescoco2':(-2-2*math.sin(w*2),0,4*math.sin(w)),'Pescoco1':(0,0,3*math.sin(w))},respira(t,T/2,.5),cauda(w*2,p['cau']),{b:(0,0,0) for b in ()},orelhas(3*math.sin(w*2),0,8*max(0,math.sin(w*2))**6,8*max(0,math.sin(w*2+2))**6))))
def dano(t):
    k=ch(t,[(0,0),(.08,1),(.5,0)]); return dict(corpo=(-.05*L*k,.08*L*k,-.07*L*k),rot=junta({'Peito':(-3*k,3*k,-6*k),'Coluna2':(0,0,-4*k)},cabeca(-9*k,-18*k,8*k),cauda(6*t,3*k,base=6*k),orelhas(-24*k,0)))
# morte: cai de barriga, patas dobradas, cabeca no chao
def caido(z,kc=0,q=1):
    hF=LEG['FE']['B'].z; r=.35*hF; sp=p['sprawl']
    comp=lambda k:(LEG[k]['L1']+LEG[k]['L2'])
    pes={}
    for k,s in (('FE',1),('FD',1),('TE',1),('TD',1)):
        g=LEG[k]; m=(g['N']-g['B']).length; ass=.06*L*(1 if k[1]=='E' else -1)
        if k[0]=='F': pes[k]=(.10*L+.05*L*(k[1]=='E'),MEIO[k]+.16*L+m*.55+ass,-hF+r,84,12,122)              # canela da frente dobrada para tras, casco atras
        else: pes[k]=(.14*L,MEIO[k]-.10*L-m*.35+ass,-g['B'].z+r,-72,14,-52)
    if p['marcha']=='trote':                                                     # patas curtas: abrem para os lados
        pes={'FE':(.30*L,-.10*L,-hF*.4,8,28,0),'FD':(.26*L,.10*L,-hF*.4,8,10,0),'TE':(.28*L,-.05*L,-hF*.4,8,30,0),'TD':(.32*L,.10*L,-hF*.4,8,22,0)}
    return dict(corpo=(0,0,z),pes=pes,fora={'FE':.55,'FD':.55,'TE':.7,'TD':.7},rot=junta({'Pelve':(1,3*q,0),'Peito':(2,2*q,3),'Pescoco1':(26*kc,0,7),'Pescoco2':(20*kc,0,9),'Cabeca':((10-ARF)*q-46*kc,10*q,8)},{b:(-6 if i==0 else 0,0,(RETA if i==0 else RETA*.35)+(8 if i<2 else 4)) for i,b in enumerate(TX)},orelhas(-14,12)))
ZC=resolve(lambda x:caido(-x),.02*L,0,LT,tr); KM=resolve(lambda k:caido(-ZC,k),.015*L,-1.5,3,cabm)
FIM=caido(-ZC,KM)
for i,b in enumerate(TX):                                                                # cauda deita no chao, osso por osso
    Pf=pose(FIM); a_=Pf[b].translation; b_=(Pf[b]@RM[b].inverted())@TL[b]; ln=(b_-a_).length; m=DOM==b; e=(CO[m]-np.array(TL[b])) if m.any() else np.zeros((1,3)); rz=min(.09*L,.5*np.ptp(CO[m][:,0])) if m.any() else .02*L
    at=math.degrees(math.asin(max(-1,min(1,(a_.z-b_.z)/ln)))); de=math.degrees(math.asin(max(-1,min(1,(a_.z-(rz if i<len(TX)-1 else .5*rz))/ln)))); de=max(-25,min(48 if len(TX)>2 else 70,de))
    FIM['rot']={**FIM['rot'],b:(-(de-at),0,FIM['rot'].get(b,(0,0,0))[2])}
print('  caido z %.2f cabeca k %.2f cauda'%(-ZC,KM),[round(FIM['rot'][b][0]) for b in TX])
_z=pele(pose(FIM))[:,2]; print('  fundo',{b:round(float(_z[DOM==b].min()),2) for b in OS if (DOM==b).any() and _z[DOM==b].min()<-.02*L})
def morte(t):
    c0=dict(corpo=(.05*L,.06*L,.02*L),rot=junta(cabeca(-20,-10,8),{'Peito':(-5,0,-4)},cauda(1,3),orelhas(-20,0))); a=mix(dict(rot=cauda(0,0)),c0,ch(t,[(0,0),(.25,1)])); r=mix(a,FIM,ch(t,[(.25,0),(.85,1)]))
    b=math.exp(-6*max(0,t-.85))*math.sin(15*max(0,t-.85)); 
    if b>0: r['corpo']=tuple(x+y for x,y in zip(r['corpo'],(0,0,.03*L*b)))
    return r
CL={'Parado':(4.0,1,parado,0),'Alerta':(3.2,1,alerta,0),'Comer':(3.0,1,comer,0),'Dano':(.5,0,dano,0),'Morte':(1.5,0,morte,0),'Morto':(1.0,1,lambda t:FIM,0)}
so=sys.argv[-1].split(',') if sys.argv[-1]!='--' else None
if NOME=='lebre' and (not so or 'Andar' in so): p['mb']=.40; f,Am=ajusta(p['ta'],p['pa']*L,.42,SAL,.34*L*.7,.24,'salto',flex=17,bob=.05,pit=30); CL['Andar']=(p['ta'],1,f,Am/.42/p['ta']); p.pop('mb')
elif not so or 'Andar' in so: f,Am=ajusta(p['ta'],p['pa']*L,.64,LAT,p['ergue']*L*.6,p['baixa_a'],'andar',bob=.012,pit=p['pit']); CL['Andar']=(p['ta'],1,f,Am/.64/p['ta'])
if not so or 'Correr' in so:
    mc=p['marcha']; f,Am=ajusta(p['tc'],p['pc']*L,p['bc'],{'galope':GAL,'salto':SAL,'trote':DIA}[mc],p['ergue_c']*L*.7,p['baixa_c'],mc,cab=(4 if mc!='trote' else 0),flex=p['flex'],bob=.03 if mc=='trote' else .035,pit=p['pit']*1.25); CL['Correr']=(p['tc'],1,f,Am/p['bc']/p['tc'])
def ataque(t):                                                                          # cabecada: recua, abaixa a cabeca e bate para a frente e para cima
    a=ch(t,[(0,0),(.28,1),(.40,0)]); k=ch(t,[(.26,0),(.42,1),(.55,.8),(.9,0)]); d=ch(t,[(0,0),(.25,1),(.42,1),(.5,.1),(.9,0)])
    return dict(corpo=(0,.16*L*a-.30*L*k,-.08*L*a-.03*L*k),rot=junta({'Pelve':(3*a-2*k,0,0),'Peito':(-3*a+4*k,0,0)},{'Pescoco1':(20*d-10*k,0,0),'Pescoco2':(20*d-6*k,0,0),'Cabeca':(26*d-8*k,0,0)},cauda(4*t,4),orelhas(-22*max(a,k),0)))
if NOME in('cabra_neves','ibex'): CL['Ataque']=(.9,0,ataque,0)
if ESP:
    def ericar(t): k=ch(t,[(0,0),(.22,1),(1.5,1),(2.0,0)]); tr_=k*math.sin(2*pi*9*t); return dict(corpo=(.006*L*tr_,.04*L*k,-.10*L*k),rot=junta({'Coluna1':(5*k,0,0),'Coluna2':(5*k,0,0),'Pelve':(-6*k,0,0)},cabeca(10*k,6*k*math.sin(5*t)),cauda(5*t,5*k,rx=6*k),orelhas(-24*k,0),{b:(36*k+1.6*tr_,0,0) for b in ESP}))
    CL['Ericar']=(2.0,0,ericar,0)
if NOME=='lebre':
    # lebre de verdade: sentada, ancas dobradas, pe de tras deitado no chao, dorso arqueado, maos juntas embaixo do peito
    def senta(k,sob=0): return dict(corpo=(0,(-.10-.04*sob)*k,(-.36-.05*sob)*k),pes={'FE':(-.03*k,(.10+.02*sob)*k,0,0,0,0),'FD':(-.03*k,(.10+.02*sob)*k,0,0,0,0),'TE':(.05*k,-.36*k,.04*k,-52*k,6*k,0),'TD':(.05*k,-.36*k,.04*k,-52*k,6*k,0)},rot={'Pelve':((-26-14*sob)*k,0,0),'Coluna1':((15+2*sob)*k,0,0),'Coluna2':((13+0*sob)*k,0,0),'Peito':((6-6*sob)*k,0,0),'Pescoco1':((-10+4*sob)*k,0,0),'Pescoco2':((-2+4*sob)*k,0,0),'Cabeca':((4+8*sob)*k,0,0),'Cauda1':(18*k,0,0)})
    def parado(t,T=4.0): a=junta_p(senta(1),_par(t,T)); return a
    def alerta(t,T=3.2):
        w=2*pi*t/T; yz=ch(t,[(0,0),(.35,16),(1.35,14),(1.75,-16),(2.75,-13),(3.2,0)]); return junta_p(senta(1,1),dict(rot=junta(respira(t,T/4,.6),cabeca(-3,yz,0),orelhas(5,0,6*math.sin(w*3),6*math.sin(w*2+1)))))
    def comer(t,T=3.0):
        w=2*pi*t/T; b=senta(1); return junta_p(b,dict(corpo=(0,-.05,-.07),rot=junta(cabeca(58+2*math.sin(w*2),4*math.sin(w)),{'Peito':(17,0,0),'Pescoco1':(16,0,0),'Coluna1':(4,0,0),'Cabeca':(1.8*math.sin(w*8),0,0)},respira(t,T/2,.5),orelhas(-14+3*math.sin(w*2),0,8*max(0,math.sin(w*2))**6,8*max(0,math.sin(w*2+2))**6))))
    def junta_p(a,b): return soma(a,b)
    def _par(t,T): w=2*pi*t/T; pk=max(0,math.sin(w-.8))**8; return dict(corpo=(0,0,.004*L*math.sin(2*w)),rot=junta(respira(t,T/2),cabeca(1.5*math.sin(w+.6)+1.2*math.sin(w*9)*max(0,math.sin(w*2)),4*math.sin(w)),orelhas(0,0,16*pk,16*max(0,math.sin(w+1.6))**10)))
    CL['Parado']=(4.0,1,parado,0); CL['Alerta']=(3.2,1,alerta,0); CL['Comer']=(3.0,1,comer,0)
if NOME=='tatu':
    # bola: coluna fecha para baixo, cabeca e cauda entram na barriga, patas recolhem; o corpo desce ate encostar no chao
    def bola(k,z=0): return dict(corpo=(0,-.10*k,z),preso=k,pes={'FE':(-.05*k,.12*k,.46*k,40*k,0,40*k),'FD':(-.05*k,.12*k,.46*k,40*k,0,40*k),'TE':(-.04*k,-.14*k,.46*k,-40*k,0,-40*k),'TD':(-.04*k,-.14*k,.46*k,-40*k,0,-40*k)},rot={'Pelve':(-46*k,0,0),'Coluna1':(32*k,0,0),'Coluna2':(34*k,0,0),'Peito':(36*k,0,0),'Pescoco1':(28*k,0,0),'Pescoco2':(24*k,0,0),'Cabeca':(34*k,0,0),'Cauda1':(-66*su((k-0.45)/0.55),0,0),'Cauda2':(-58*su((k-0.25)/0.6),0,0),'Cauda3':(-44*su((k-0)/0.6),0,0),'Cauda4':(-34*su((k-0)/0.5),0,0),'OrelhaE':(-20*k,0,0),'OrelhaD':(-20*k,0,0)})
    _t=np.ones(len(CO),bool); ZB=[(i/10,-resolve(lambda x:bola(i/10,-x),0,-1.2,1.2,_t) if i else 0) for i in range(11)]; print('  bola z',[round(z,2) for _,z in ZB])
    def fe(k):
        i=min(9,int(k*10)); f_=k*10-i; return bola(k,ZB[i][1]*(1-f_)+ZB[i+1][1]*f_)
    CL['Enrolar']=(.45,0,lambda t:fe(ch(t,[(0,0),(.45,1)])),0); CL['Desenrolar']=(.55,0,lambda t:fe(ch(t,[(0,1),(.55,0)])),0); CL['Enrolado']=(2.0,1,lambda t:soma(fe(1),dict(rot={'Coluna1':(.8*math.sin(pi*t),0,0)})),0)
for k,c in CL.items():
    if not so or k in so: grava(k,c[0],bool(c[1]),c[2],c[3],{'dano':.45} if k=='Ataque' else None)
