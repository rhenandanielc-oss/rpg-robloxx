"""todos os movimentos do lagarto. python anim/clipes.py [nomes]  -> anim/json/*.json + anim/relatorio.json"""
import sys, os, json; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import motor as M; from motor import *
CD=['Cauda%d'%i for i in range(1,9)]; sin,cos=np.sin,np.cos; PK=('FE','FD','TE','TD')
def junta(*ds):
    r={}
    for d in ds:
        for k,v in d.items(): a=r.get(k,(0,0,0)); r[k]=tuple(x+y for x,y in zip(a,v))
    return r
def cauda(f,amp,at=.55,cresce=.22,rx=0,base=0): return {b:(rx*(.6 if i<2 else 1),0,base*(1 if i<3 else .5)+amp*(.6+cresce*i)*sin(f-at*i)) for i,b in enumerate(CD)}
def cabeca(rx=0,rz=0,ry=0): return {'Pescoco1':(rx*.35,ry*.2,rz*.32),'Pescoco2':(rx*.33,ry*.3,rz*.33),'Cabeca':(rx*.32,ry*.5,rz*.35)}
def boca(a): return {'Mandibula':(a,0,0)}
def crista(a,t=0,tr=0): return {'CristaPescoco':(-a+tr*sin(71*t),tr*.8*sin(83*t),0),'CristaPeito':(-a*.9+tr*sin(67*t+1),tr*.8*sin(79*t+2),0),'CristaQuadril':(a+tr*sin(73*t+2),tr*.8*sin(61*t),0)}
def pisca(t,ts,l=.24): return max([0]+[sin(pi*(t-x)/l) for x in ts if 0<t-x<l])
def respira(t,T,a=1.0): s=sin(2*pi*t/T); return {'Coluna1':(-.45*a*s,0,0),'Coluna2':(-.45*a*s,0,0),'Peito':(-.6*a*s,0,0),'Pescoco1':(1.0*a*s,0,0),'Pescoco2':(.5*a*s,0,0)}
z3=(0,0,0); z6=(0,)*6
def mix(a,b,k):
    m=lambda x,y:tuple(p+(q-p)*k for p,q in zip(x,y)); r={}; ks=set(a.get('rot',{}))|set(b.get('rot',{})); f=lambda c,x:tuple(c.get('pes',{}).get(x,()))+z6[len(c.get('pes',{}).get(x,())):]
    r['rot']={x:m(a.get('rot',{}).get(x,z3),b.get('rot',{}).get(x,z3)) for x in ks}; r['corpo']=m(a.get('corpo',z3),b.get('corpo',z3)); r['pes']={x:m(f(a,x),f(b,x)) for x in PATA}
    for q in('olho','fora','segue','ergue'): r[q]=a.get(q,0)*(1-k)+b.get(q,0)*k
    return r
def passada(a,b,f,alt=.5):
    """pe troca de lugar entre duas poses levantando do chao, uma pata de cada vez. f[k]=(ini,fim) em 0..1"""
    def g(k_):
        r=mix(a,b,k_)
        for k,(i,e) in f.items():
            u=min(1,max(0,(k_-i)/(e-i))); p=mix(a,b,su(u))['pes'][k]; r['pes'][k]=(p[0],p[1],p[2]+alt*sin(pi*u),p[3]+14*sin(pi*u),p[4],p[5]-8*sin(pi*u))
        return r
    return g
# ------------------------------------------------------------ parado
def repouso(t,T=4.4):
    w=2*pi*t/T; return dict(corpo=(.09*sin(w),0,.045*sin(2*w)),rot=junta(respira(t,T/2),cabeca(1.3*sin(w+.6),4*sin(w)),cauda(w,2.0,at=.5,cresce=.12),{'Pelve':(0,.5*sin(w),.5*sin(w))},boca(1.2+.9*sin(2*w))),olho=pisca(t,(1.1,3.2)))
def alerta(t,T=3.0):
    w=2*pi*t/T; yz=spl(t,[(0,0),(.35,24),(1.1,22),(1.5,-26),(2.4,-24),(2.8,-3),(3.0,0)]); return dict(corpo=(.2*yz/26,.25,.10+.03*sin(2*w)),rot=junta({'Peito':(-6,0,yz*.10),'Coluna2':(-2,0,yz*.06),'Pelve':(3,0,0)},respira(t,T/3,1.2),cabeca(-6+1.5*sin(2*w),yz,-yz*.10),cauda(w*2,2.2,at=.45,cresce=.25,rx=.8),boca(2+1.5*max(0,sin(w*2))),crista(2.5+.8*sin(3*w))),olho=pisca(t,(1.25,)))
# ------------------------------------------------------------ marcha
AT_=.16
def passo(u,beta,A,alt,pit=30,fora=.5):
    """u 0..1 a partir do toque no chao: apoio vai de -A/2 (frente) a +A/2 (tras); na volta a pata faz um arco por fora, como lagarto"""
    if u<beta: s=u/beta; k=su((s-.70)/.30); return (0,A*(s-.5),0,pit*k,0,0)
    s=(u-beta)/(1-beta); vs=A/beta*(1-beta); y=(2*s**3-3*s*s+1)*A/2+(s**3-2*s*s+s)*vs+(-2*s**3+3*s*s)*(-A/2)+(s**3-s*s)*vs
    return (fora*sin(pi*s),y,alt*sin(pi*s)**.85*(1-.25*s),ch(s,[(0,pit),(.25,pit*1.35),(.8,-13),(1,0)]),-9*sin(pi*s),ch(s,[(0,0),(.25,24),(.7,-12),(1,0)]))
def marcha(T,A,beta,fases,alt,yp,yc,dz,cab,cau,bob,rcab=0,ab=0,pit=30,pd=0,rl=2.0,fora=.5,br=1.2,dy=0,joelho=0):
    def f(t):
        w=2*pi*t/T; pes={}
        for k,fa in fases.items(): p=list(passo((t/T+fa)%1,beta,A,alt,pit,fora)); p[0]+=ab; p[1]+=dy; pes[k]=p
        yP=-yp*cos(w+2*pi*fases['TE']-.35); yC=-yc*cos(w+2*pi*fases['FE']-.35); d=(yC-yP)/3; xc=sum(2.0*sin(rad(yP+d*i)) for i in(0,1,2)); r=rl*sin(w+2*pi*fases['FE']); hz=cab*yC-yC
        return dict(corpo=(-xc*.5,0,dz+bob*sin(2*w+.6)),fora=joelho,pes=pes,rot=junta({'Pelve':(pd,r*.5,yP),'Coluna1':(-pd*.5,0,d),'Coluna2':(-pd*.5,0,d),'Peito':(0,-r*.5,d)},cabeca(rcab-bob*6*sin(2*w+1.1),hz,-r*.4),cauda(w+cau[1],cau[0],at=.60,base=-yP*.35),boca(br+br*sin(w)),crista(0,t,.5 if T<.7 else .25)),olho=0)
    return f
LAT=dict(TE=0,FE=.75,TD=.5,FD=.25); DIA=dict(TE=0,FD=.94,TD=.5,FE=.44)
apo=lambda T,beta,fs:(lambda k,t:(t/T+fs[k])%1<beta-.001)
def virar(s,T=.8,ang=44,beta=.70):
    fs=dict(TE=0,FE=.25,TD=.5,FD=.75) if s>0 else dict(TD=0,FD=.25,TE=.5,FE=.75)
    def f(t):
        w=2*pi*t/T; pabs={}
        for k,fa in fs.items():
            u=(t/T+fa)%1; p=passo(u,beta,1.,.75,14,0); al=-ang*beta*p[1]*s; b=Rz(al)@LEG[k]['B']; b=b*(1+.05*sin(pi*max(0,(u-beta)/(1-beta)))); pabs[k]=(b[0],b[1],LEG[k]['B'][2]+p[2],p[3]*.6,al,p[5]*.5)
        return dict(corpo=(.15*s,0,-.12+.05*sin(2*w)),pabs=pabs,rot=junta({'Peito':(0,0,5*s),'Coluna2':(0,0,4*s),'Pelve':(0,1.4*sin(w),1.5*sin(w))},cabeca(1,20*s+2*sin(w)),cauda(w,1.6,base=-5*s),boca(1.2)))
    return f,(lambda k,t:(t/T+fs[k])%1<beta-.001),(lambda t,p:(rad(ang/T)*s*p[1],-rad(ang/T)*s*p[0]))
# ------------------------------------------------------------ ataques
def mordida(t,desce=17,mov=False):
    k=spl(t,[(0,0),(.22,-1),(.36,1.2),(.48,1.05),(.90,0)]); an,at=max(0,-k),max(0,k); tr=spl(t,[(.38,0),(.45,1),(.56,-1),(.66,.55),(.78,0)]); m=ch(t,[(0,1.2),(.10,8),(.27,38),(.335,36),(.38,1),(.90,1.2)])
    r=dict(corpo=(0,.70*an-1.35*at,-.10*an-.40*at),rot=junta({'Peito':(-4*an+4*at,0,4*an-2*at),'Coluna2':(-3*an+2*at,0,2*an-1*at),'Pelve':(1*an,0,0)},cabeca(-19*an+desce*at,12*an-3*at+8*tr,-6*at+9*tr),boca(m),cauda(3*t,1.6,base=-4*k,rx=-.5*at),crista(3*an+1.5*at,t,1.2*at)),olho=.30*at)
    return r
def golpecauda(t):
    """agacha torcendo para o lado, gira 360 graus com a cauda esticada baixa, freia com os pes. O chicote fica na frente do corpo no meio do giro"""
    g=spl(t,[(0,0),(.34,-16),(.44,10),(.72,188),(.96,344),(1.08,366),(1.5,360)]); a=ch(t,[(0,0),(.32,1),(.44,.9),(.98,.75),(1.5,0)]); v=ch(t,[(.34,0),(.50,1),(.90,1),(1.08,0)]); fr=ch(t,[(.92,0),(1.06,1),(1.5,0)]); pre=ch(t,[(0,0),(.32,1),(.48,0)]); pabs={}
    for k in PK:
        fa=0. if k in('FE','TD') else .5; C=95.; ph=max(0,min(360,g))/C+fa; n=np.floor(ph); u=ph-n; be=.46; tot=360/C+fa
        dentro=lambda q:min(360.,max(0.,(q-fa)*C)); y0=dentro(n+be*.5); y1=dentro(n+1+be*.5)
        if ph>=tot-1e-6 or g>=360: ya,z=360.,0.
        elif u<be: ya,z=y0,0.
        else: s=(u-be)/(1-be); ya=y0+(y1-y0)*su(s); z=.75*sin(pi*s)
        if g<=0: ya,z=0.,0.
        b=ANCORA+Rz(ya)@(LEG[k]['B']*ar(1.06,1,1)-ANCORA); pabs[k]=(b[0],b[1],LEG[k]['B'][2]+z,10*z,ya,-10*z)
    lag=-8.5*v+7.5*fr+7*pre
    return dict(giro=g,corpo=(0,0,-.55*a),pabs=pabs,rot=junta({'Pelve':(-3*v,-5*v+2*fr,0),'Coluna1':(1*v,0,-3*v-4*pre),'Coluna2':(1*v,0,-4*v-5*pre),'Peito':(0,0,-4*v-5*pre)},cabeca(3*a,-10*pre+16*v-8*fr,0),{b:((-1.6 if i<4 else -3.2)*v-1.0*pre,0,-lag*(1.1 if 1<i<6 else .7)) for i,b in enumerate(CD)},boca(ch(t,[(.2,1),(.45,20),(.95,16),(1.4,1.2)])),crista(3*a,t,1.2*v)),olho=0),pabs
def disparo(t,mov=False):
    """firma as patas, arrepia os cristais, mira com a cabeca e solta aos .55; o tranco joga o corpo para tras"""
    k=ch(t,[(0,0),(.34,1),(.53,1.05),(.60,.25),(1.25,0)]); s=ch(t,[(.53,0),(.59,1),(.74,.8),(1.25,0)]); tr=ch(t,[(.10,0),(.34,1),(.54,1.4),(.60,.7),(.95,0)]); r=ch(t,[(.55,0),(.62,1),(1.25,0)])
    return dict(corpo=(0,.35*k-.55*s+.40*r*0,-.50*k-.15*s),ergue=.17*k,pes={'FE':(.35*k,-.0,0,0,8*k,0),'FD':(.35*k,0,0,0,8*k,0),'TE':(.25*k,0,0,0,6*k,0),'TD':(.25*k,0,0,0,6*k,0)},fora=.25*k,rot=junta({'Pelve':(-1.5*k,0,0),'Coluna2':(-1*k+3*s,0,0),'Peito':(3*k+3*s,0,0),'Pescoco1':(8*k-3*s,0,0),'Pescoco2':(4*k-4*s,0,0),'Cabeca':(-9*k+4*s,0,0)},boca(6*k+26*s),{b:((1.6 if i<4 else 2.6)*k-1.5*s,0,.6*tr*sin(60*t+i)) for i,b in enumerate(CD)},crista(11*k-5*s,t,1.8*tr)),olho=.25*k)
def ameaca(t):
    k=ch(t,[(0,0),(.42,1),(1.55,1),(2.1,0)]); w=2*pi*t; b=ch(t,[(.12,0),(.55,1),(1.45,1),(1.85,0)])
    return dict(corpo=(.28*k*sin(w*.8),.40*k,.12*k),ergue=.13*k,rot=junta({'Pelve':(4*k,0,0),'Coluna2':(-3*k,0,0),'Peito':(-7*k,0,0)},cabeca(-3*k,9*k*sin(w*.8),4*k*sin(w*.8)),boca(1.2+34*b+1.3*b*sin(w*9)),cauda(w*1.1,6*k,cresce=.25,rx=1.6*k),crista(8*k,t,1.4*k)),olho=0)
def reacao(t):
    k=spl(t,[(0,0),(.08,1),(.22,.55),(.55,0)]); return dict(corpo=(-.35*k,.50*k,-.22*k),rot=junta({'Peito':(-4*k,4*k,-6*k),'Coluna2':(-2*k,0,-4*k)},cabeca(-11*k,-17*k,8*k),boca(1.2+17*k),cauda(6*t,1.6*k,base=6*k),crista(4*k,t,1.5*k)),olho=min(1,1.1*k))
def atordoado(t,T=2.6):
    w=2*pi*t/T; return dict(corpo=(.45*sin(w),.1,-.55+.12*sin(2*w+1)),fora=.2,pes={'FE':(.35,-.1,0,0,8,0),'FD':(.45,.25,0,0,6,0),'TE':(.3,.1,0,0,8,0),'TD':(.3,-.1,0,0,8,0)},rot=junta({'Pelve':(0,3*sin(w),0),'Peito':(4,3.5*sin(w+.4),3*sin(w)),'Coluna2':(2,0,2*sin(w))},cabeca(15+4*sin(2*w),13*sin(w-.5),9*sin(w-.2)),boca(9+3*sin(2*w)),{b:(-.5,0,0) for b in CD},cauda(w,3.0,at=.5)),olho=.55+.2*sin(2*w))
# ------------------------------------------------------------ deitar, dormir, sol
ZD=-2.20
DORSO={'Pelve':(-3.0,0,0),'Coluna1':(-2.6,0,0),'Coluna2':(-2.2,0,0)}                   # quadril desce mais que o peito: a barriga toda encosta
PD={'FE':(1.05,-.35,0,0,14,0),'FD':(1.0,.35,0,0,10,0),'TE':(1.15,-.35,0,0,18,0),'TD':(1.25,.35,0,0,24,0)}
def deitado(t,T=5.0):
    w=2*pi*t/T; return dict(corpo=(0,.05,ZD+.045*sin(w)),pes=PD,fora=.75,rot=junta(DORSO,{'Coluna2':(1.2,0,1.5),'Peito':(1.5,0,1.5)},respira(t,T,1.1),cabeca(3+1.2*sin(w),6+3*sin(w),0),{b:((-.6 if i<4 else -5.5),0,-(6 if i<5 else 4)) for i,b in enumerate(CD)},cauda(w,.8),boca(1)),olho=.18+pisca(t,(1.7,3.9),.4)*.8)
def dormir(t,T=5.6):
    w=2*pi*t/T; return dict(corpo=(.1,.10,ZD-.03+.055*sin(w)),pes=PD,fora=.78,rot=junta(DORSO,{'Pelve':(0,1,-3),'Coluna1':(0,0,4),'Coluna2':(1.5,0,5),'Peito':(3,0,5)},respira(t,T,1.3),{'Pescoco1':(5,0,9),'Pescoco2':(5,2,11),'Cabeca':(-1,5,12)},{b:((-.6 if i<4 else -6.0),0,-(12 if i<6 else 9)) for i,b in enumerate(CD)},boca(.4)),olho=1.0)
def tomarsol(t,T=5.0):
    """em cima da pedra: barriga encostada, peito e cabeca erguidos para o sol, patas espalhadas, cristais abertos"""
    w=2*pi*t/T; return dict(corpo=(0,.1,-2.30+.04*sin(w)),ergue=.05,pes={'FE':(.60,-.55,0,0,16,0),'FD':(.65,-.15,0,0,12,0),'TE':(1.25,.5,0,0,30,0),'TD':(1.3,.1,0,0,34,0)},fora=.65,rot=junta({'Pelve':(-3.5,0,-2),'Coluna1':(-5,0,1),'Coluna2':(-6,0,2),'Peito':(-6,0,2)},respira(t,T/2,1.2),cabeca(-9+1.5*sin(w),7*sin(w),2*sin(w)),{b:((.5 if i<4 else -5.0),0,5 if i<5 else 3) for i,b in enumerate(CD)},cauda(w,1.0),boca(5+2*sin(w)),crista(4+1.0*sin(w))),olho=.72+.2*sin(2*w))
# ------------------------------------------------------------ manutencao, comer, beber
def lamber(t):
    """vira o pescoco para tras e lambe/raspa os cristais do ombro com o focinho"""
    k=ch(t,[(0,0),(.7,1),(2.9,1),(3.6,0)]); w=2*pi*(t-.7)/.72; l=k*(.5-.5*cos(w)) if .7<t<2.9 else 0.
    return dict(corpo=(-.35*k,.25*k,-.10*k),pes={'FE':(.2*k,-.2*k,0,0,4*k,0)},rot=junta({'Pelve':(0,-1.5*k,-4*k),'Coluna1':(0,0,6*k),'Coluna2':(0,0,9*k),'Peito':(-1*k,2*k,13*k),'Pescoco1':(-6*k,0,27*k),'Pescoco2':(-3*k,3*k,27*k),'Cabeca':((6-9*l)*k,(9+3*l)*k,(24+4*l)*k)},boca(1.2+(4+13*l)*k),cauda(2*pi*t/1.8,2.2*k,base=4*k)),olho=.55*k)
def cocar(t):
    """raspa o queixo e o pescoco no chao/pedra, para um lado e para o outro"""
    k=ch(t,[(0,0),(.6,1),(2.7,1),(3.3,0)]); w=2*pi*(t-.6)/.70; s=sin(w) if .6<t<2.7 else 0.
    return dict(corpo=(.25*s*k,-.35*k,-.85*k),fora=.35*k,pes={'FE':(.7*k,.0,0,0,12*k,0),'FD':(.7*k,.0,0,0,12*k,0)},rot=junta({'Pelve':(5*k,0,0),'Peito':(5*k,3*s*k,3*s*k),'Pescoco1':(5*k,0,9*s*k),'Pescoco2':(3*k,5*s*k,9*s*k),'Cabeca':(-9*k,13*s*k,9*s*k)},boca(1),cauda(w*.5,2.0*k,cresce=.2)),olho=.8*k)
def comer(t,T=2.2):
    w=2*pi*t/T; b=max(0,sin(w)); p=ch(t%T,[(.95,0),(1.15,1),(1.45,-.6),(1.7,.5),(2.0,0)])
    return dict(corpo=(.1*p,-.45,-.72+.05*sin(w)),fora=.25,pes={'FE':(.55,-.1,0,0,10,0),'FD':(.55,.1,0,0,10,0)},rot=junta({'Pelve':(4,0,0),'Coluna2':(3,0,0),'Peito':(7,0,2*p)},{'Pescoco1':(13-5*b,0,5*p),'Pescoco2':(9-3*b,3*p,6*p),'Cabeca':(1+4*b,9*p,7*p)},boca(3+17*b*(1-abs(p)*.6)),cauda(w,2.0)),olho=.25)
def beber(t,T=2.4):
    w=2*pi*t/T; l=.5+.5*sin(3*w); return dict(corpo=(0,-.45,-.80+.03*sin(w)),fora=.25,pes={'FE':(.6,-.15,0,0,10,0),'FD':(.6,.05,0,0,10,0)},rot=junta({'Pelve':(4,0,0),'Coluna2':(3,0,0),'Peito':(7,0,0)},{'Pescoco1':(12,0,1.5*sin(w)),'Pescoco2':(9,0,1.5*sin(w)),'Cabeca':(-4+1.5*l,0,0)},boca(3+5*l),cauda(w,1.6)),olho=.35)
# ------------------------------------------------------------ agua
def nado(T=1.1,amp=9.,vai=1.):
    def f(t):
        w=2*pi*t/T; pes={}; a=1.6 if vai else 1.0
        for k,fa in dict(FE=0,FD=.5,TE=.5,TD=0).items():
            q=2*pi*(t/T+fa); pes[k]=((.55+.35*sin(q)),(1.9+a*.45*cos(q)) if vai else (.4+.8*cos(q)),(1.55+.35*sin(q)) if vai else (.8+.4*sin(q)),52 if vai else 24,0,18)
        y=5*sin(w)*(1 if vai else .5)
        return dict(corpo=(-.35*sin(w)*vai,0,.05*sin(2*w)),pes=pes,fora=.15,rot=junta({'Pelve':(0,0,y*.6),'Coluna1':(0,0,-3*sin(w+.5)*(1 if vai else .5)),'Coluna2':(0,0,-3*sin(w+.7)*(1 if vai else .5)),'Peito':(0,0,-3*sin(w+.9)*(1 if vai else .5))},cabeca(-9,6*sin(w+1.1)),cauda(w,amp,at=.62,cresce=.10),{b:(-.8 if i<4 else -3.5,0,0) for i,b in enumerate(CD)},boca(.8)),olho=0)
    return f
# ------------------------------------------------------------ parede (o chao do clipe e a parede: o jogo gira o corpo todo)
ZP=-.78
def escalar(T=1.05): return marcha(T,3.0,.70,LAT,.85,8,8,ZP,.35,(2.6,.4),.04,rcab=-5,ab=.75,pit=26,fora=.35,joelho=.45,br=2.0)
def escalarparado(t,T=3.6):
    w=2*pi*t/T; p={k:(.75,(-.55 if k in('FE','TD') else .45),0,0,8,0) for k in PK}; return dict(corpo=(.08*sin(w),0,ZP-.05+.04*sin(2*w)),pes=p,fora=.45,rot=junta({'Pelve':(0,0,3),'Coluna1':(0,0,-2),'Coluna2':(0,0,-2),'Peito':(0,0,-2)},respira(t,T/2),cabeca(-6+1.5*sin(w),9*sin(w)),cauda(w,2.6,at=.5),boca(2+sin(2*w))),olho=pisca(t,(2.2,)))
# ------------------------------------------------------------ montar
def montar(s,sobe):
    """abaixa o corpo e inclina para o lado do cavaleiro; com o peso em cima, sente e se levanta (ou o contrario ao descer)"""
    def f(t):
        if sobe: k=ch(t,[(0,0),(.55,1),(1.05,1),(1.9,0)]); peso=ch(t,[(.72,0),(.86,1),(1.15,.35),(1.9,0)])
        else: k=ch(t,[(0,0),(.50,1),(.95,1),(1.6,0)]); peso=-.5*ch(t,[(.55,0),(.70,1),(1.1,0)])
        a=mix(repouso(0),dict(corpo=(.18*s,.05,-1.05),fora=.55,pes={'FE':(.60,-.1,0,0,10,0),'FD':(.60,-.1,0,0,10,0),'TE':(.55,0,0,0,10,0),'TD':(.55,0,0,0,10,0)},rot=junta({'Pelve':(0,3.5*s,0),'Coluna2':(1,0,2*s),'Peito':(2,0,3*s)},cabeca(3,24*s,-3*s),{b:(-.3 if i<4 else -3.0,0,2*s) for i,b in enumerate(CD)}),olho=0),k)
        a['corpo']=(a['corpo'][0],a['corpo'][1],a['corpo'][2]-.16*peso); a['rot']=junta(a['rot'],{'Coluna1':(-1.5*peso,0,0),'Peito':(1.5*peso,0,0),'Pescoco1':(-2.5*peso,0,0)}); a['olho']=max(.6*max(0,peso),pisca(t,(.3,))); return a
    return f
# ------------------------------------------------------------ morte
FIMM=dict(corpo=(.45,.15,-2.35),pes={'FE':(1.35,-1.0,0,0,34,0),'FD':(1.30,.85,0,0,-8,0),'TE':(1.35,.9,0,0,46,0),'TD':(1.45,-.6,0,0,14,0)},fora=.85,rot=junta(DORSO,{'Pelve':(0,10,-6),'Coluna1':(0,3,4),'Coluna2':(.5,3,5),'Peito':(1.5,3,6)},{'Pescoco1':(6,2,8),'Pescoco2':(5,5,9),'Cabeca':(1,14,8)},boca(13),{b:((-.6 if i<4 else -5.8),0,(7 if i<4 else -5)) for i,b in enumerate(CD)}),olho=1.0)
def morte(t):
    q=ch(t,[(0,0),(.30,1)]); c0=dict(corpo=(-.35,.45,.10),rot=junta(cabeca(-20,-12,9),boca(28),{'Peito':(-6,-3,-5),'Pelve':(0,-2,0)},cauda(1,3),crista(6)),olho=.4); a=mix(repouso(0),c0,q); joe=dict(corpo=(.15,-.15,-.75),fora=.4,pes={'FE':(.4,-.4,0,0,8,0),'FD':(.5,.3,0,0,6,0),'TE':(.2,.2,0,0,6,0),'TD':(.3,0,0,0,6,0)},rot=junta({'Pelve':(6,3,0),'Peito':(5,4,3)},cabeca(8,10,6),boca(16),{b:(.8,0,2) for b in CD}),olho=.6)
    r=mix(a,joe,ch(t,[(.34,0),(.80,1)])); r=mix(r,FIMM,ch(t,[(.80,0),(1.30,1)])); m=lambda t0,a_,f,d:a_*np.exp(-d*max(0,t-t0))*sin(f*max(0,t-t0)) if t>t0 else 0.
    r['corpo']=(r['corpo'][0],r['corpo'][1],r['corpo'][2]+max(0,m(1.30,.14,13,5))); r['rot']=junta(r['rot'],{'Cabeca':(-m(1.30,9,12,4.5),0,0),'Mandibula':(-m(1.32,8,14,4),0,0)},{b:(m(1.32,3.0,11,3.5),0,0) for b in CD[3:]},crista(-m(1.30,5,22,4))); return r
def entre(a,b,pts,passos=None):
    g=passada(a,b,passos) if passos else (lambda k:mix(a,b,k)); return lambda t:g(ch(t,pts))
PS={'FE':(.10,.42),'TD':(.25,.57),'FD':(.42,.74),'TE':(.56,.88)}
Tn,Tc=.85,.52; An,bn=4.0,.62; Ac,bc=4.2,.40; Te,Ae,be_=1.05,3.0,.70
C={}
def reg(n,*a,**k): C[n]=(a,k)
reg('Repouso',4.4,True,repouso); reg('RepousoAlerta',3.0,True,alerta)
vn=An/(bn*Tn); vc=Ac/(bc*Tc); ve=Ae/(be_*Te)
reg('Andar',Tn,True,marcha(Tn,An,bn,LAT,.85,9,8,-.22,.25,(3.4,.4),.06),None,vn,apo(Tn,bn,LAT),lambda t,p:(0,vn))
reg('Corrida',Tc,True,marcha(Tc,Ac,bc,DIA,1.15,12,11,-.40,.2,(4.6,.4),.13,rcab=-3,pit=42,rl=2.6,br=5),None,vc,apo(Tc,bc,DIA),lambda t,p:(0,vc))
for n,s in(('VirarE',1),('VirarD',-1)): f,a,g=virar(s); reg(n,.8,True,f,None,0.,a,g,nota=dict(giro=55.*s))
reg('Mordida',.9333,False,mordida,dict(dano=.3667)); reg('MordidaMov',.9333,False,lambda t:mordida(t,12),dict(dano=.3667))
def _gc_apoio(k,t): return golpecauda(t)[1][k][2]<=LEG[k]['B'][2]+1e-6
reg('GolpeCauda',1.5,False,lambda t:golpecauda(t)[0],dict(preparo=.30,comeca=.4667,dano=.7333,termina=.9667),0.,_gc_apoio,nota=dict(varre=360))
reg('Disparo',1.2667,False,disparo,dict(arrepia=.20,dano=.5667)); reg('DisparoMov',1.2667,False,disparo,dict(arrepia=.20,dano=.5667))
reg('Escalar',Te,True,escalar(),None,ve,apo(Te,be_,LAT),lambda t,p:(0,ve),nota=dict(parede=True)); reg('EscalarParado',3.6,True,escalarparado,nota=dict(parede=True))
reg('Ameaca',2.1,False,ameaca,dict(som=.40)); reg('ReacaoGolpe',.5333,False,reacao); reg('ReacaoGolpeMov',.5333,False,reacao); reg('Atordoado',2.6,True,atordoado)
R0,D0,S0=repouso(0),deitado(0),dormir(0)
reg('Deitar',1.7,False,entre(R0,D0,[(.05,0),(1.6,1)],PS)); reg('Deitado',5.0,True,deitado); reg('Dormir',5.6,True,dormir); reg('Levantar',1.5,False,entre(D0,R0,[(.05,0),(1.42,1)],PS)); reg('TomarSol',5.0,True,tomarsol)
reg('LamberCristal',3.6,False,lamber); reg('CocarPedra',3.3,False,cocar); reg('Comer',2.2,True,comer); reg('Beber',2.4,True,beber)
reg('Nado',1.1,True,nado(),None,13.0,solto=True); reg('NadoParado',1.8,True,nado(1.8,5.,0.),None,0.,solto=True)
for n,s,b in(('Montar_E',1,1),('Montar_D',-1,1),('Desmontar_E',1,0),('Desmontar_D',-1,0)): reg(n,1.9 if b else 1.6,False,montar(s,b),dict(sobe=.7333) if b else dict(desce=.5667))
reg('Morte',2.4,False,morte,dict(ajoelha=.70,cai=1.30)); reg('Morto',1.0,True,lambda t:morte(2.4))
if __name__=='__main__':
    so=sys.argv[1:]; p=AQ+'/anim/relatorio.json'; old=json.load(open(p)) if os.path.exists(p) else {}
    for n,(a,k) in C.items():
        if not so or n in so: grava(n,*a,**k)
    old.update(REL); json.dump({n:old[n] for n in C if n in old},open(p,'w'),indent=1)
