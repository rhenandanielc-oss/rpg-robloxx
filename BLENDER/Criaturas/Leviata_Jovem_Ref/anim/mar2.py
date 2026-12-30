"""Movimentos de mar do Leviata (28/12, segundo lote). python anim/mar2.py [nome ...] -> anim/json_mar2/*.json e anim/relatorio_mar2.json (nao toca nos clipes antigos)
Raiz no nivel do nado (agua 5,20 acima dela). Saltos: o meio do corpo segue uma curva de voo (z no tempo) e cada parte aponta para onde a curva apontava quando a cabeca passou por ali."""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from motor import *; from motor import _dom,_am
AG=5.2; _tx=open(AQ+'/anim/clipes.py',encoding='utf-8').read(); _tx=_tx[_tx.index('S2=lambda'):_tx.index('# =============================================================== areia')].replace('qs=set(sys.argv[1:])','qs=_QS')
def _pega(n):
    r={}; ns=dict(globals()); ns['_QS']={n}; ns['grava']=lambda nome,dur,fn,*a,**k: r.__setitem__(nome,(dur,fn)); exec(_tx,ns); return ns,r[n]
_n1,(TNP,np_)=_pega('NadoParado'); _n2,(TN,na_)=_pega('Nado')
for _k in('S2','C2','SN','SH','A_NADO','ondinha','arco','remo','som','mult','mix','seg','rampa','lados'): globals()[_k]=_n1[_k]
YH=CAB[IX[HUB]][1]; U_=ones=np.ones(NE); DF=YH-YM                              # distancia de cada parte para a frente do meio
VZ=dict(bate=0.,var=0.,tor=0.,d2=0.,d3=0.,t2=0.,t3=0.,v2=0.,v3=0.)
def kf(t,**k): return {a:float(spl(t,p)) if isinstance(p,list) else float(p) for a,p in k.items()}
def norm(c):
    """pose com tudo por parte e o meio do corpo como referencia (sem travar o centro de massa)"""
    r=dict(c); 
    for k in('inc','vira','rola'): r[k]=np.broadcast_to(np.asarray(c.get(k,0.),float),(NE,)).copy()
    r['F']={l:{**VZ,**x} for l,x in lados(c.get('F',{})).items()}; r['T']={l:{**VZ,**x} for l,x in lados(c.get('T',{})).items()}; r['boca']=float(c.get('boca',0)); r['ling']=ar(*c.get('ling',(0,0))); r['leque']=ar(*c.get('leque',(0,0))); r['base']=ar(*c.get('base',(0,0,0))); r['pos']=ar(*c.get('pos',(0,0,0)))
    if c.get('cm',True):
        a=dict(r); a['cm']=True; b=dict(r); b['cm']=False; r['pos']=r['pos']+(pose(a)[HUB][1]-pose(b)[HUB][1]); r['cm']=False
    return r
nado=lambda t:norm(na_(t%TN)); parado=lambda t:norm(np_(t%TNP))
def mist(a,b,k):
    """mistura; k numero ou um peso por parte (cabeca -> cauda)"""
    k=np.broadcast_to(np.asarray(k,float),(NE,)); h=float(k[IE[HUB]]); q=float(k[IE['Quadril']]); r={x:a[x]+(b[x]-a[x])*k for x in('inc','vira','rola')}; r.update(cm=False,pos=a['pos']+(b['pos']-a['pos'])*h,base=a['base']+(b['base']-a['base'])*h,F={l:mix(a['F'][l],b['F'][l],h) for l in 'ED'},T={l:mix(a['T'][l],b['T'][l],q) for l in 'ED'},boca=a['boca']+(b['boca']-a['boca'])*float(k[0]),ling=a['ling']+(b['ling']-a['ling'])*float(k[0]),leque=a['leque']+(b['leque']-a['leque'])*float(k[-1])); return r
def onde(c,b,p=None): X=pose(c); return X[b][0]@(CAB[IX[b]] if p is None else ar(*p))+X[b][1]
def prende(c,b,x=None,y=None,z=None,k=1.,p=None):
    """desloca o corpo para a junta do osso b ficar em (x,y,z)"""
    q=onde(c,b,p); c['pos']=c['pos']+k*ar(0 if x is None else x-q[0],0 if y is None else y-q[1],0 if z is None else z-q[2]); return c
def por_parte(t,lag,pts):
    """pts=[(tempo, valor por parte)]; a cauda atrasa 'lag' segundos"""
    T=[p[0] for p in pts]; Y=np.stack([np.broadcast_to(np.asarray(p[1],float),(NE,)) for p in pts]); return ar(*[float(spl(t-lag*SN[i],[(a,Y[j,i]) for j,a in enumerate(T)])) for i in range(NE)])
gau=lambda a,s:(lambda k:np.convolve(np.pad(a,len(k)//2,'edge'),k/k.sum(),'valid'))(np.exp(-.5*(np.arange(-int(3*s),int(3*s)+1)/s)**2))
class Voo:
    """curva de voo do meio do corpo: z(t) com a raiz andando a v"""
    def __init__(s,z,v,T,suave=.06,liso=4.):
        s.t=np.arange(-3,T+3,.01); s.z=gau(np.array([float(z(x)) for x in s.t]),suave/.01); s.v=v; dz=np.gradient(s.z,.01); s.s=np.concatenate([[0],np.cumsum(np.hypot(v,(dz[1:]+dz[:-1])/2)*.01)]); s.th=np.degrees(np.arctan2(dz,v)); g=np.arange(s.s[0],s.s[-1],.2); s.g=g; s.tg=gau(np.interp(g,s.s,s.th),liso/.2)
    def em(s,t,adi=.62,atr=.85): so=np.interp(t,s.t,s.s); return float(np.interp(t,s.t,s.z)),np.interp(so+DF*np.where(DF>0,adi,atr),s.g,s.tg)      # altura do meio; inclinacao (+ nariz para cima) por parte
# =============================================================== salto de peito
VS=24.; TS=4.4
def _z1(t,t1=.30,ta=1.12,zf=-9.5,t0=1.58,z0=.4,v0=40.,g=52.):
    """altura do meio do corpo: nada, mergulha ate zf, arranca e voa (parabola)"""
    if t<t1: return 0.
    if t<ta: return zf*float(su((t-t1)/(ta-t1)))
    if t<t0: k=(t-ta)/(t0-ta); return zf+(z0-zf)*k*k
    x=t-t0; return z0+v0*x-.5*g*x*x
V1=Voo(lambda t:_z1(min(t,3.0))-max(0,t-3.0)*34,VS,TS); K1=2.90                # K1 = a barriga bate
def saltomar(t,T=TS):
    a=nado(t); b=nado(t-T); z,th=V1.em(t); k=t-K1; bt=float(su((k+.85)/.70))
    fl=por_parte(k,.08,[(-.95,ar(-24,-24,-22,-20,-22,-27,-32,-37,-41,-44,-46,-46)),(-.45,ar(-6,-4,-2,-1,-4,-9,-15,-20,-24,-27,-29,-30)),(-.04,ar(2,4,6,7,8,9,12,16,20,24,27,30)),(.18,ar(6,5,3,2,3,6,12,20,26,30,32,34)),(.40,ar(-3,-3,-2,0,2,2,0,-6,-12,-18,-22,-26)),(.72,ar(-9,-8,-6,-4,-2,1,4,6,8,9,9,8)),(1.1,ar(-3,-2,-1,0,1,1,1,0,-2,-3,-4,-5)),(1.8,0*U_)])
    inc=-th*.94*(1-bt)+fl*bt; zi=V1.em(K1)[0]; zz=z if k<0 else float(spl(k,[(-.08,V1.em(K1-.08)[0]),(0,zi),(.10,zi-2.8),(.24,-2.4),(.46,-5.6),(.92,-.8),(1.2,.7),(1.5,0)])); ro=por_parte(k,.14,[(-1.3,0*U_),(-.75,13*U_),(-.12,24*U_),(.12,17*U_),(.6,-5*U_),(1.1,2*U_),(1.6,0*U_)])
    ar_=float(ch(k,[(-1.2,0),(-.8,1),(-.05,1),(.3,0)]))
    F=kf(t,bate=[(0,4),(.55,18),(1.12,-22),(1.5,-14),(2.0,24),(2.5,40),(2.74,34),(2.94,-6),(3.18,-20),(3.6,12),(4.0,5)],var=[(0,14),(.55,6),(1.2,42),(1.6,32),(2.1,4),(2.6,-6),(2.94,2),(3.5,16),(4.2,14)],tor=[(0,0),(.55,-10),(1.1,12),(1.5,0),(2.1,-12),(2.7,-8),(2.98,8),(3.5,0)],d2=[(0,3),(.6,10),(1.15,-10),(1.6,-8),(2.1,-6),(2.6,6),(2.94,16),(3.24,-10),(3.7,5),(4.2,3)],d3=[(0,4),(.65,14),(1.2,-14),(1.7,-12),(2.2,-10),(2.65,8),(2.96,22),(3.28,-14),(3.8,7),(4.2,4)])
    E=dict(F); D=dict(F); E['bate']+=16*ar_; D['bate']-=16*ar_; D['var']+=8*ar_
    Tt=kf(t,bate=[(0,2),(.7,10),(1.3,-14),(1.9,8),(2.6,20),(3.0,-4),(3.28,-14),(3.7,7),(4.2,2)],var=[(0,12),(1.3,28),(2.0,8),(3.0,4),(3.8,12)],d2=[(0,2),(1.4,-6),(2.1,-4),(3.03,9),(3.38,-6),(4.,2)],d3=[(0,3),(1.45,-8),(2.2,-6),(3.06,12),(3.43,-8),(4.1,3)])
    c=norm(dict(cm=False,inc=inc,rola=ro,vira=-5*ar_*(SN-.4)+ondinha(t/1.4,A_NADO*.15),pos=(0,0,zz),F=dict(E=E,D=D),T=Tt,boca=float(spl(t,[(0,2),(.9,1),(1.25,8),(1.7,30),(2.4,26),(2.88,10),(3.08,3),(4.4,2)])),ling=(float(spl(t,[(1.3,0),(1.9,7),(2.8,0)])),)*2,leque=(float(spl(t,[(0,0),(.95,-12),(1.4,12),(2.0,-6),(2.8,-12),(3.15,14),(3.38,-14),(3.9,0)])),)*2))
    c=mist(a,c,su(t/.5-.25*SN)); return mist(c,b,su((k-.72)/.78-.12*SN) if t<T else 1.)
# =============================================================== salto com giro (selvagem)
VG=18.; TG=4.7
V2=Voo(lambda t:_z1(min(t,3.0),.26,1.06,-11.5,1.52,.6,45.,56.)-max(0,t-3.0)*36,VG,TG)
def saltogiro(t,T=TG):
    a=nado(t); b=nado(t-T); b=dict(b); b['rola']=b['rola']+360; z,th=V2.em(t,.5,.8); K2=2.92; t=t-(K2-2.66); bt=float(su((t-1.05)/.70)); zi=V2.em(K2-.04)[0]
    fl=por_parte(t,.06,[(1.1,-58*U_),(1.6,ar(-54,-55,-56,-56,-56,-56,-57,-58,-58,-58,-58,-58)),(2.05,ar(-40,-40,-38,-35,-33,-32,-32,-33,-34,-34,-34,-34)),(2.45,ar(-22,-21,-18,-14,-12,-10,-8,-6,-4,-2,0,2)),(2.68,ar(-4,-6,-7,-6,-4,-1,3,7,11,14,17,20)),(2.95,ar(10,7,4,1,-1,-3,-4,-6,-9,-12,-14,-16)),(3.4,ar(4,3,2,1,0,1,2,3,4,5,5,5)),(4.0,ar(-7,-6,-4,-2,0,1,1,0,-2,-4,-5,-6)),(5.,0*U_)])
    inc=-np.clip(th,-60,72)*.96*(1-bt)+fl*bt; zz=z if t<2.62 else float(spl(t,[(2.54,V2.em(K2-.12)[0]),(2.62,zi),(2.74,zi-4.4),(2.90,-4.),(3.15,-7.6),(3.7,-3.2),(4.15,.5),(4.44,0)]))
    ro=por_parte(t,.16,[(.85,0*U_),(1.12,12*U_),(2.40,160*U_),(2.70,176*U_),(2.95,182*U_),(3.95,345*U_),(4.2,360*U_),(6,360*U_)]); ar_=float(ch(t,[(1.0,0),(1.5,1),(2.6,1),(2.9,0)]))
    F=kf(t,bate=[(-.3,4),(.25,16),(.8,-26),(1.1,-10),(1.55,30),(2.2,34),(2.52,26),(2.72,-4),(3.0,6),(3.5,-14),(4.1,6)],var=[(0,14),(.4,8),(.85,42),(1.2,26),(1.6,0),(2.5,-6),(2.8,4),(3.3,34),(4.0,18),(4.6,14)],tor=[(0,0),(.4,-10),(.8,12),(1.2,-6),(2.4,-8),(2.8,0)],d2=[(0,3),(.4,10),(.85,-10),(1.3,-8),(1.9,6),(2.5,8),(2.74,-10),(3.1,4),(3.6,-6),(4.2,3)],d3=[(0,4),(.45,14),(.9,-14),(1.35,-12),(2.0,8),(2.5,10),(2.78,-16),(3.15,6),(3.7,-8),(4.3,4)])
    E=dict(F); D=dict(F); E['bate']+=10*ar_; D['bate']-=10*ar_
    Tt=kf(t,bate=[(0,2),(.5,10),(1.0,-14),(1.6,16),(2.5,14),(2.8,-6),(3.4,-8),(4.1,3)],var=[(0,12),(.95,30),(1.7,8),(2.7,6),(3.4,24),(4.2,12)],d2=[(0,2),(1,-6),(1.8,5),(2.8,-7),(3.8,2)],d3=[(0,3),(1.05,-8),(1.9,7),(2.85,-10),(3.9,3)])
    c=norm(dict(cm=False,inc=inc,rola=ro,vira=ondinha(t/1.4,A_NADO*.10),pos=(0,0,zz),F=dict(E=E,D=D),T=Tt,boca=float(spl(t,[(0,2),(.7,1),(1.0,8),(1.4,26),(2.3,20),(2.7,8),(3.,2),(4.6,2)])),leque=(float(spl(t,[(0,0),(.7,-12),(1.15,12),(1.7,-6),(2.6,-10),(2.85,12),(3.4,0)])),)*2))
    t=t+(K2-2.66); c=mist(a,c,su(t/.5-.25*SN)); return mist(c,b,su((t-3.82)/.88-.12*SN) if t<T else 1.)
# =============================================================== cauda na agua (como baleia)
def caudamar(t,T=4.2):
    a=parado(t); b=parado(t-T); B1,B2=1.62,2.72
    fr=float(spl(t,[(0,0),(.25,-.18),(.95,1),(2.75,1),(3.1,.75),(3.7,0)]))      # quanto a frente mergulha
    al=lambda i:float(spl(t-.032*(i-6),[(0,0),(.40,-.06),(1.08,1.),(1.28,1.04),(1.50,.02),(1.62,-.20),(1.86,.14),(2.22,.98),(2.38,1.02),(2.60,.02),(2.72,-.18),(3.05,0),(4,0)]))    # cauda para cima / para baixo, a ponta por ultimo
    I=ar(44,48,48,46,40,32,24,0,0,0,0,0)*fr; cd=ar(0,0,0,0,4,12,28,60,76,86,92,95); cb=ar(0,0,0,0,0,0,6,10,8,2,-5,-10)
    for i in range(5,NE): I[i]+=cd[i]*al(i)+cb[i]*fr*(1-min(1,abs(al(i))))
    sl=float(ch(t,[(1.3,0),(1.6,1),(1.85,0)])+ch(t,[(2.4,0),(2.7,1),(2.95,0)]))
    F=kf(t,bate=[(0,6),(.5,18),(1.1,-6),(1.5,10),(1.9,-8),(2.3,-4),(2.7,10),(3.2,-10),(3.8,6)],var=[(0,8),(.6,2),(1.2,10),(3,12),(4,8)],tor=[(0,0),(.7,14),(1.6,-6),(2.2,6),(2.8,-6),(3.6,0)],d2=[(0,3),(.6,8),(1.2,-5),(1.6,8),(2.1,-6),(2.8,8),(3.4,-4),(4,3)],d3=[(0,4),(.65,11),(1.3,-8),(1.7,11),(2.2,-8),(2.9,11),(3.5,-6),(4,4)])
    c=norm(dict(cm=False,inc=I,vira=ondinha(t/2.2,ar(1.,.8,.5,.3,.5,1.,1.5,2,3,4,5,6)),rola=(5*S2(t/2.4))*U_,pos=(0,0,0),F=F,T=kf(t,bate=[(0,4),(.9,22),(1.55,-10),(2.0,10),(2.35,22),(2.68,-10),(3.3,4)],var=8,d2=[(0,2),(1.2,6),(1.65,-6),(2.3,6),(2.75,-6),(3.4,2)],d3=[(0,3),(1.25,9),(1.7,-9),(2.35,9),(2.8,-9),(3.5,3)]),boca=float(spl(t,[(0,2),(.6,6),(1,2),(1.6,9),(2.1,2),(2.7,9),(3.3,2)])),leque=(float(spl(t,[(0,0),(.7,-14),(1.25,6),(1.50,-14),(1.66,16),(1.9,-8),(2.35,6),(2.6,-14),(2.76,16),(3.1,-6),(3.6,0)])),)*2))
    zq=float(spl(t,[(0,4.7),(.35,5.2),(1.08,10.2),(1.3,10.2),(1.62,5.4),(1.86,6.2),(2.25,10.),(2.42,10.),(2.72,5.2),(3.2,4.4),(4,4.7)])); yq=float(spl(t,[(0,9.8),(.4,8.6),(1.1,6.6),(1.6,7.6),(2.25,6.6),(2.7,7.6),(3.7,9.8)])); c=prende(c,'Cauda1',0,yq,zq); c=mist(a,c,su(t/.32)); return mist(c,b,su((t-3.15)/(T-3.15)))
# =============================================================== rolar de lado e bater a nadadeira
def rolar(t,T=5.2):
    a=parado(t); b=parado(t-T); r=por_parte(t,.16,[(0,0*U_),(.35,-9*U_),(1.30,100*U_),(1.75,92*U_),(1.95,94*U_),(2.32,58*U_),(2.55,60*U_),(3.05,97*U_),(3.45,95*U_),(3.95,16*U_),(4.2,-5*U_),(4.7,0*U_),(6,0*U_)]); on=float(ch(t,[(.2,0),(1.2,1),(3.5,1),(4.2,0)]))
    ac=S2((t-1.2)/.9)*float(ch(t,[(1.2,0),(1.5,1),(1.9,0)]))
    E=kf(t,bate=[(0,6),(.4,14),(1.2,-8),(1.55,16),(1.92,12),(2.30,-62),(2.45,-66),(3.0,4),(3.45,16),(3.92,-22),(4.12,-24),(4.7,6)],var=[(0,8),(1.2,-2),(1.9,-6),(2.32,4),(3.1,-4),(3.9,4),(4.7,8)],tor=[(0,0),(1.2,-8),(2.0,-12),(2.35,8),(3.2,-10),(3.95,8),(4.5,0)],d2=[(0,3),(1.0,-10),(1.5,8),(1.95,10),(2.18,22),(2.40,-10),(2.8,-14),(3.3,8),(3.7,22),(4.05,-9),(4.6,3)],d3=[(0,4),(1.05,-14),(1.6,10),(2.0,14),(2.22,28),(2.46,-14),(2.85,-20),(3.35,10),(3.75,28),(4.1,-13),(4.7,4)]); E['bate']+=7*ac; E['d2']+=8*ac; E['d3']+=10*ac
    D=kf(t,bate=[(0,6),(1.0,-20),(3.4,-22),(4.2,4),(4.8,6)],var=[(0,8),(1.1,30),(3.4,32),(4.3,12),(5,8)],d2=[(0,3),(1.1,-6),(3.4,-7),(4.4,3)],d3=[(0,4),(1.2,-9),(3.4,-9),(4.4,4)]); D['bate']+=5*S2(t/1.6)*on
    TE=kf(t,bate=[(0,4),(1.2,-4),(1.7,14),(2.35,-22),(3.1,8),(3.95,-10),(4.7,4)],var=6,d2=[(0,2),(1.7,6),(2.4,-8),(3.2,6),(4,-6),(4.8,2)],d3=[(0,3),(1.75,8),(2.45,-11),(3.3,8),(4.05,-8),(4.9,3)]); TD=kf(t,bate=[(0,4),(1.2,-14),(3.4,-14),(4.4,4)],var=[(0,6),(1.2,22),(3.4,22),(4.5,6)],d2=[(0,2),(1.3,-5),(3.4,-5),(4.5,2)],d3=[(0,3),(1.3,-7),(3.4,-7),(4.5,3)])
    c=norm(dict(cm=True,inc=ondinha(t/2.6,A_NADO*.30,.8)*(1-.4*on)+ar(-5,-4,-3,-1,0,1,1,0,-1,-2,-3,-4)*on,vira=(arco(26)+ondinha(t/2.6,ar(3,2,1,.5,1,2,3,4,5,6,7,8)))*on,rola=r,pos=(0,0,float(spl(t,[(0,0),(.4,-1.2),(1.3,1.6),(1.95,1.8),(2.32,.2),(2.6,-.4),(3.1,1.6),(3.5,1.8),(3.95,-1.8),(4.5,.4),(5.2,0)]))),F=dict(E=E,D=D),T=dict(E=TE,D=TD),boca=float(spl(t,[(0,2),(1.2,10),(2.1,4),(2.4,15),(3.2,6),(3.9,16),(4.6,2)])),leque=(4*S2(t/1.6),)*2)); c=mist(a,c,su(t/.45)); return mist(c,b,su((t-4.2)/(T-4.2)))
# =============================================================== espiar: cabeca na vertical para fora
def espiar(t,T=6.2):
    a=parado(t); b=parado(t-T); e=por_parte(t,.30,[(0,0*U_),(.40,-.10*U_),(1.65,1.03*U_),(2.1,1.*U_),(4.2,1.*U_),(5.2,.34*U_),(5.9,0*U_)]); s=float(spl(t,[(0,0),(.40,-.25),(1.75,1.05),(2.2,.98),(3.9,1.03),(5.3,.10),(6.2,0)])); bal=S2(t/2.4); o=float(spl(t,[(1.55,0),(2.35,1),(2.7,1),(3.65,-1),(4.0,-1),(4.7,0)]))
    I=ar(-46,-74,-84,-85,-82,-76,-68,-58,-50,-46,-46,-50)*e+ar(-3,-2,-1,1,2,3,2,-2,-6,-9,-11,-12)*bal*max(0,s); V_=o*ar(58,50,42,32,26,20,14,8,3,0,-3,-6)
    F=kf(t,bate=[(0,6),(.5,20),(1.2,-22),(1.8,14),(4.1,14),(4.8,34),(5.5,10),(6.2,6)],var=[(0,8),(1.0,18),(1.8,2),(4.2,4),(5.4,8)],tor=[(0,0),(.6,-8),(1.3,10),(2.0,0),(4.6,-8),(5.6,0)],d2=[(0,3),(.55,10),(1.3,-10),(2,2),(4.6,12),(5.6,3)],d3=[(0,4),(.6,14),(1.4,-14),(2.1,3),(4.7,16),(5.7,4)]); g=float(ch(t,[(1.6,0),(2.2,1),(4.0,1),(4.6,0)])); rm=lambda f:dict(bate=13*g*S2(t/1.2+f),d2=7*g*S2(t/1.2+f-.12),d3=10*g*S2(t/1.2+f-.24),tor=-9*g*C2(t/1.2+f))
    c=norm(dict(cm=False,inc=I,vira=V_,pos=(0,0,0),F=dict(E=som(F,rm(0)),D=som(F,rm(.5))),T=dict(E=dict(bate=4+12*g*S2(t/1.2+.3),var=8,d2=2+6*g*S2(t/1.2+.18),d3=3+8*g*S2(t/1.2+.06)),D=dict(bate=4+12*g*S2(t/1.2+.8),var=8,d2=2+6*g*S2(t/1.2+.68),d3=3+8*g*S2(t/1.2+.56))),boca=float(spl(t,[(0,2),(1.0,3),(1.7,16),(2.2,5),(3.2,12),(3.9,4),(4.6,8),(5.6,2)])),leque=(6*S2(t/1.2)*g,)*2))
    p0=onde(a,HUB); c=prende(c,HUB,0,-4.5+3.2*max(0,s),float(4.8+s*2.4+.55*bal*max(0,s))); c=mist(a,c,su(t/.40)); return mist(c,b,su((t-5.1)/(T-5.1)))
# =============================================================== poderes
def onda2(t,T=2.9):
    a=parado(t); b=parado(t-T); IM=1.42; e=por_parte(t,.05,[(0,0*U_),(.22,-.16*U_),(.75,.88*U_),(1.02,1.04*U_),(1.12,.97*U_),(1.22,.76*U_),(1.32,.40*U_),(1.42,-.04*U_),(1.56,-.20*U_),(2.05,.12*U_),(2.55,0*U_),(4,0*U_)])
    I=e*ar(-48,-54,-56,-54,-48,-39,-29,-19,-10,-3,2,5)+rampa(0,1,.55,1.)*float(spl(t,[(0,0),(.7,-10),(1.15,-14),(1.40,12),(1.62,26),(1.80,-12),(2.2,6),(2.7,0)]))
    F=kf(t,bate=[(0,6),(.24,-12),(.80,42),(1.02,58),(1.12,54),(1.22,41),(1.32,18),(1.42,-10),(1.56,-28),(1.8,-20),(2.3,10),(2.9,6)],var=[(0,8),(.3,14),(.95,-8),(1.18,-10),(1.42,-4),(1.66,30),(2.0,34),(2.6,8)],tor=[(0,0),(.5,-12),(1.1,-20),(1.42,8),(1.7,16),(2.3,0)],d2=[(0,3),(.35,-8),(.9,-10),(1.10,10),(1.30,24),(1.48,0),(1.66,-12),(2.2,3)],d3=[(0,4),(.4,-12),(.95,-14),(1.12,14),(1.33,32),(1.52,-2),(1.70,-18),(2.3,4)])
    c=norm(dict(cm=False,inc=I,rola=0*U_,pos=(0,float(spl(t,[(0,0),(.25,1.2),(1.05,3.2),(1.42,-4.5),(1.7,-6.),(2.5,0)])),float(spl(t,[(0,0),(.22,-2.6),(.80,9.),(1.03,12.8),(1.12,11.9),(1.22,9.2),(1.32,5.2),(1.42,.6),(1.60,-4.4),(2.05,1.),(2.5,-.2),(2.9,0)]))),F=F,T=kf(t,bate=[(0,4),(.3,12),(.95,-22),(1.42,14),(1.7,-6),(2.3,4)],var=[(0,6),(1.0,16),(2.2,6)],tor=[(0,0),(.9,10),(1.6,0)],d2=[(0,2),(1.0,-7),(1.46,9),(2.2,2)],d3=[(0,3),(1.05,-10),(1.5,12),(2.3,3)]),boca=float(spl(t,[(0,2),(.6,12),(1.05,38),(1.3,40),(1.46,24),(1.8,8),(2.5,2)])),ling=(float(spl(t,[(.5,0),(1.1,9),(1.6,0)])),)*2,leque=(float(spl(t,[(0,0),(.8,12),(1.3,-10),(1.62,-14),(1.8,16),(2.3,0)])),)*2)); c=mist(a,c,su(t/.16)); return mist(c,b,su((t-2.15)/(T-2.15)))
VOLTAS=2
def ruptura2(t,T=5.0):
    a=parado(t); b=parado(t-T); g=float(spl(t,[(0,0),(.75,1),(4.15,1),(4.95,0)])); xs=np.clip(t,0,T); vel=lambda x:su((x-.10)/.85)*su((4.92-x)/.85); X_=np.linspace(0,T,400); ang=360*VOLTAS*float(np.interp(xs,X_,np.cumsum(vel(X_))/np.sum(vel(X_)))) if t>0 else 0.; p=t/.95; r=13.*g; an=rad(ang); ru=float(ch(t,[(.5,0),(.95,1),(3.9,1),(4.4,0)])); v=(S2(t*6.3)*.6+S2(t*9.1)*.4)*ru; ol=S2(t/1.7)*ru
    c=dict(cm=False,base=(0,0,ang),piv=(0,0,5),inc=ondinha(p,A_NADO*.55,.95,.6)*g+g*ar(-14,-40,-44,-32,-15,-3,4,7,9,14,22,30)+seg(Cabeca=1.2,Pescoco2=.6)*v+seg(Cabeca=5,Pescoco2=3)*ol,vira=ar(56,44,34,20,4,-12,-28,-43,-57,-70,-81,-90)*g+ondinha(p+.1,A_NADO*.25)*g,rola=-30*g*ar(.35,.6,.8,1,1,1,.95,.85,.7,.6,.5,.5),F=dict(E=som(remo(p,9,-14,8,8,4,6),dict(bate=-4*g)),D=som(remo(p,12,26,-6,12,9),dict(bate=6*g))),T=dict(E=remo(p+.3,7,-10,10,6,4),D=remo(p+.3,13,14,0,12,8)),boca=float(spl(t,[(0,2),(.5,8),(.95,38),(1.7,34),(2.0,20),(2.5,39),(3.4,36),(3.9,26),(4.4,8),(5,2)]))+1.2*v,ling=(8*ru+1.4*v,7*ru+2.6*v),leque=(7*C2(p-.6)*g+5*g,)*2)
    c=norm(c); c['pos']=ar(-r*np.cos(an),-r*np.sin(an),-1.2*g+.6*S2(p*1.)*g)
    # o meio do corpo no circulo (a pose normal prende o osso Corpo em y=-4,5)
    R=Rz(ang); h=onde(c,HUB); alvo=R@ar(-13.*g,-4.5*(1-g)+1.5*g,0); c['pos']=c['pos']+ar(alvo[0]-h[0],alvo[1]-h[1],0)
    if t>.5*T: b=dict(b); b['base']=b['base']+ar(0,0,360.*VOLTAS)
    c=mist(a,c,su(t/.40)) if t<.5*T else c; return mist(c,b,su((t-4.25)/(T-4.25))) if t>.5*T else c
def emergir2(t,T=3.2):
    b=parado(t-T); IM=1.72; zt=float(spl(t,[(0,-20.),(.20,-15.5),(.42,-6.),(.62,5.5),(.82,15.),(1.02,20.6),(1.14,21.6),(1.28,20.),(1.42,15.6),(1.56,9.),(1.72,.6),(1.88,-4.6),(2.02,-5.8),(2.45,.9),(2.8,-.3),(3.2,0)])); rz=float(np.interp(t,[0,.45,.75,3.2],[-14,-3,0,0]))
    I=por_parte(t,.10,[(0,ar(-34,-38,-42,-42,-38,-32,-24,-14,-4,4,10,14)),(.40,ar(-58,-62,-64,-64,-62,-58,-54,-48,-42,-36,-30,-24)),(.85,ar(-50,-56,-60,-62,-62,-62,-61,-60,-59,-58,-58,-58)),(1.14,ar(-30,-34,-38,-42,-45,-48,-50,-52,-54,-55,-56,-57)),(1.45,ar(-10,-11,-12,-14,-17,-20,-23,-25,-26,-26,-25,-24)),(1.68,ar(6,6,5,3,2,2,4,8,13,18,23,27)),(1.86,ar(8,5,2,0,0,2,6,12,18,24,28,31)),(2.05,ar(-3,-3,-2,-1,0,0,-2,-6,-11,-15,-19,-22)),(2.40,ar(-9,-8,-6,-4,-2,0,2,4,6,7,7,6)),(2.9,ar(-2,-2,-1,0,0,0,0,-1,-2,-4,-5,-6)),(4,0*U_)])
    ro=por_parte(t,.14,[(0,0*U_),(.5,-6*U_),(1.1,-22*U_),(1.5,-20*U_),(1.74,-10*U_),(2.2,4*U_),(2.8,0*U_)])
    F=kf(t,bate=[(0,-26),(.40,-34),(.70,0),(1.05,40),(1.35,46),(1.50,36),(1.72,-10),(1.92,-22),(2.4,10),(3,6)],var=[(0,40),(.45,42),(.85,14),(1.2,-6),(1.72,2),(2.2,18),(2.9,8)],tor=[(0,0),(.45,8),(.9,-14),(1.5,-6),(1.76,8),(2.4,0)],d2=[(0,-6),(.5,-10),(.95,-10),(1.35,6),(1.64,20),(1.80,2),(2.0,-10),(2.5,4)],d3=[(0,-8),(.55,-14),(1.0,-14),(1.38,8),(1.66,26),(1.83,0),(2.05,-14),(2.6,5)])
    c=norm(dict(cm=False,inc=I,rola=ro,pos=(0,float(spl(t,[(0,5),(.6,1),(1.1,0),(1.72,-3.5),(2.6,0)])),zt-rz),F=F,T=kf(t,bate=[(0,-18),(.7,-10),(1.2,20),(1.5,18),(1.8,-8),(2.4,5),(3,4)],var=[(0,30),(.8,18),(1.4,6),(2.4,8)],d2=[(0,-4),(1.1,-6),(1.5,8),(1.84,10),(2.1,-7),(2.7,2)],d3=[(0,-6),(1.15,-9),(1.55,10),(1.87,14),(2.15,-10),(2.8,3)]),boca=float(spl(t,[(0,4),(.35,14),(.62,38),(1.2,40),(1.55,30),(1.75,14),(2.0,4),(3.2,2)])),ling=(float(spl(t,[(.3,0),(.8,10),(1.5,5),(1.9,0)])),float(spl(t,[(.3,0),(.9,12),(1.6,2),(2,0)]))),leque=(float(spl(t,[(0,10),(.4,-12),(.8,14),(1.3,-6),(1.72,-14),(1.95,16),(2.2,-10),(2.7,0)])),)*2)); return mist(c,b,su((t-2.45)/(T-2.45)))
def rugido2(t,T=3.4):
    a=parado(t); b=parado(t-T); g=float(spl(t,[(0,0),(.34,-.42),(.75,1.),(1.0,1.05),(2.35,1),(3.05,0)])); tr=float(spl(t,[(.6,0),(.80,1),(2.25,1),(2.6,0)])); v=(S2(t*6.3)*.6+S2(t*9.1)*.4)*tr; l=float(spl(t,[(.7,0),(1.15,1),(1.45,.85),(2.05,-1),(2.3,-.85),(2.8,0)]))
    F=kf(t,bate=[(0,6),(.34,-16),(.78,40),(1.05,34),(2.3,38),(2.75,-8),(3.1,8),(3.4,6)],var=[(0,8),(.34,22),(.78,-12),(2.3,-10),(2.9,8)],tor=[(0,0),(.75,-16),(2.3,-14),(2.9,0)],d2=[(0,3),(.4,-10),(.85,10),(1.2,3),(2.3,5),(2.7,16),(2.9,-6),(3.2,3)],d3=[(0,4),(.45,-14),(.9,16),(1.25,4),(2.3,7),(2.72,22),(2.95,-8),(3.3,4)]); F['bate']+=1.8*v; F['d2']+=1.2*v; F['d3']+=2.*v
    c=norm(dict(cm=False,inc=g*ar(-34,-55,-56,-49,-38,-26,-15,-6,-1,1,2,1)+seg(Cabeca=1.4,Pescoco2=.8,Pescoco1=.4)*v+seg(Cabeca=-6,Pescoco2=-3)*abs(l)*tr,vira=ar(26,20,14,7,3,0,-2,-4,-6,-8,-9,-10)*l,rola=(.5*v+ar(5,5,5,5,5,4,3,2,1,0,0,0)*l)*U_,pos=(0,1.8*g,6.6*g+.10*v),F=F,T=dict(bate=4+14*g+.8*v,var=6-6*g,tor=-6*g,d2=2+4*g+.8*v,d3=3+6*g+1.2*v),boca=float(spl(t,[(0,2),(.34,3),(.60,18),(.80,42),(2.25,42),(2.6,20),(2.9,5),(3.3,2)]))+1.3*v,ling=(11*max(g,0)*tr+1.8*v,10*max(g,0)*tr+3.4*v),leque=(8*g*tr+2.5*v,)*2)); c=mist(a,c,su(t/.16)); return mist(c,b,su((t-2.7)/(T-2.7)))
def cauda2(t,T=1.9):
    a=parado(t); b=parado(t-T); al=lambda i:float(spl(t-.026*max(0,i-6)+.08,[(0,0),(.14,-.12),(.58,1.),(.74,1.05),(.95,.02),(1.05,-.30),(1.36,.02),(1.7,.03),(2.,0)])); fr=float(spl(t,[(0,0),(.12,-.12),(.55,1),(.72,1.02),(1.0,-.18),(1.3,-.10),(1.7,0)]))
    I=ar(20,24,26,26,23,20,18,0,0,0,0,0)*fr; cd=ar(0,0,0,0,2,8,22,50,68,80,87,90)
    for i in range(5,NE): I[i]+=cd[i]*al(i)
    I=I+seg(Cabeca=-1,Pescoco2=-1,Pescoco1=-1,Corpo=-.6)*float(spl(t,[(.7,0),(.98,15),(1.3,4),(1.7,0)]))
    F=kf(t,bate=[(0,6),(.5,-18),(.72,-16),(1.0,26),(1.35,-6),(1.9,6)],var=[(0,8),(.5,18),(1.0,2),(1.6,8)],tor=[(0,0),(.5,12),(1.0,-12),(1.6,0)],d2=[(0,3),(.3,8),(.7,-6),(.9,-12),(1.1,10),(1.6,3)],d3=[(0,4),(.32,11),(.74,-9),(.94,-16),(1.15,14),(1.7,4)])
    c=norm(dict(cm=False,inc=I,vira=0*U_,pos=(0,0,0),F=F,T=kf(t,bate=[(0,4),(.55,26),(.75,24),(1.0,-16),(1.4,8),(1.9,4)],var=[(0,6),(.6,0),(1.0,14),(1.6,6)],d2=[(0,2),(.6,8),(.9,12),(1.05,-8),(1.5,2)],d3=[(0,3),(.62,11),(.93,16),(1.08,-11),(1.6,3)]),boca=float(spl(t,[(0,2),(.5,12),(.75,14),(1.0,30),(1.4,8),(1.8,2)])),leque=(float(spl(t,[(0,0),(.3,-14),(.62,8),(.86,-16),(1.02,20),(1.25,-8),(1.7,0)])),)*2))
    c=prende(c,'Cauda1',0,float(spl(t,[(0,9.8),(.55,7.2),(.98,9.9),(1.9,9.8)])),float(spl(t,[(0,4.7),(.12,4.),(.52,9.),(.70,8.8),(.98,4.8),(1.2,3.6),(1.5,4.8),(1.9,4.7)]))); c=mist(a,c,su(t/.15)); return mist(c,b,su((t-1.35)/(T-1.35)))
# =============================================================== medidas e gravacao
PASTA=AQ+'/anim/json_mar2'; RELM={}; _cb=[b for b in ESP]; SEC={}                # secao do corpo em cada osso da coluna, no repouso: meia largura, topo (sem placas), barriga por y
for b in _cb:
    v=VV[IXV[b]]; y0,y1=v[:,1].min(),v[:,1].max(); g=np.linspace(y0,y1,9); L=[]
    for y in g:
        m=v[abs(v[:,1]-y)<max(1.,(y1-y0)/7)]; w=np.percentile(abs(m[:,0]),92) if len(m) else 1.; zt=np.percentile(m[abs(m[:,0])>.25*w][:,2],96) if len(m) else 6.; L.append((w,zt,m[:,2].min() if len(m) else 0.))
    SEC[b]=(g,np.array(L))
IN={k:np.concatenate([IXV['Nad%s%d%s'%(k[0],j,k[1])] for j in(2,3)]) for k in('FE','FD','TE','TD')}
def folga_nad(X,q):
    """quanto as nadadeiras ficam fora do corpo (negativo = entrou)"""
    m=(9.,'')
    for k,ix in IN.items():
        for b in _cb:
            R,t=X[b]; p=(q[ix]-t)@R; g,L=SEC[b]; s=(p[:,1]>g[0])&(p[:,1]<g[-1])
            if not s.any(): continue
            p=p[s]; w,zt,zb=[np.interp(p[:,1],g,L[:,i]) for i in range(3)]; c=(zt+zb)/2; h=(zt-zb)/2; e=np.sqrt((p[:,0]/w)**2+((p[:,2]-c)/h)**2); f=(e-1)*np.minimum(w,h); i=int(f.argmin())
            if f[i]<m[0]: m=(float(f[i]),'%s x %s'%(k,b))
    return m
RAI=ar(*[np.interp(0,[0,1],[min(SEC[b][1][4][0],(SEC[b][1][4][1]-SEC[b][1][4][2])/2)]*2) for b in ESP])
def folga_corpo(X):
    P=np.stack([X[b][0]@((CAB[IX[b]]+PON[IX[b]])/2)+X[b][1] for b in ESP]); m=(99.,'')
    for i in range(NE):
        for j in range(i+4,NE): m=min(m,(float(np.linalg.norm(P[i]-P[j])-RAI[i]-RAI[j]),ESP[i]+' x '+ESP[j]))
    return m
PTS=dict(cabeca=('Cabeca',(0,-27.,5.6)),corpo=('Corpo',(0,-9.,1.6)),cauda=('Cauda5',(0,28.5,1.6)),nadE=('NadF3E',(20.5,-7.4,1.3)),nadD=('NadF3D',(-20.5,-7.4,1.3)))
_nd=np.array([OS[i].startswith(('Nad','Leque')) for i in _dom])
def grava2(nome,dur,fn,loop=False,vel=0.,eventos=None,onde_='superficie',cavaleiro=True,extra=None,impacto=None,min_folga=None):
    Q=int(round(dur*FPS))+(0 if loop else 1); OSS={b:[] for b in OS if b!='Raiz'}; fc=fg=fn_=(9,''); mx=(-99,''); mn=(99,''); tr={k:[] for k in PTS}; pvs=[]; fora=0; rz=(extra or {}).get('raiz_z'); ha=lambda t:float(np.interp(t,[x[0] for x in rz],[x[1] for x in rz])) if rz else 0.; tilt=0; rol=0
    for f in range(Q):
        t=f/FPS; c=fn(t); X=pose(c); q=pele(X); h=ha(t); a=folga_cavaleiro(X,q[_am],_am); fc=min(fc,(a[0],a[1]+' t%.2f'%t)); a=folga_nad(X,q); fn_=min(fn_,(a[0],a[1]+' t%.2f'%t)); a=folga_corpo(X); fg=min(fg,(a[0],a[1]+' t%.2f'%t)); i=int(np.where(_nd,-99,q[:,2]).argmax()); mx=max(mx,(float(q[i,2]+h),OS[_dom[i]]+' t%.2f'%t)); i=int(q[:,2].argmin()); mn=min(mn,(float(q[i,2]+h),OS[_dom[i]]+' t%.2f'%t)); fora=max(fora,float((q[~_nd][:,2]+h>AG).mean()))
        for k,(b,p) in PTS.items(): tr[k].append((X[b][0]@ar(0,-9.,5.)+X[b][1]+ar(0,0,h-3.4)) if k=='corpo' else X[b][0]@ar(*p)+X[b][1]+ar(0,0,h))   # corpo: o lado de baixo, seja barriga ou costas
        up=X[HUB][0]@ar(0,0,1); lt=X[HUB][0]@ar(1,0,0); tilt=max(tilt,np.degrees(np.arccos(np.clip(up[2],-1,1)))); rol=max(rol,abs(np.degrees(np.arcsin(np.clip(lt[2],-1,1))))); o=base_osso(X); pvs.append(q[::29])
        for b in OSS: OSS[b]+=o[b]
    vm=(0,'')
    for b,a in OSS.items():
        for f in range(1,Q):
            if sum(a[f*7+k]*a[f*7-7+k] for k in range(4))<0:
                for k in range(4): a[f*7+k]*=-1
            d=min(1.,abs(sum(a[f*7+k]*a[f*7-7+k] for k in range(4)))); w=2*np.degrees(np.arccos(d))*FPS; vm=max(vm,(round(w),b+' t%.2f'%(f/FPS)))
        a[:]=[round(x,5) for x in a]
    est=max(float(np.abs(np.array(a).reshape(-1,7)[:,4:]).max()) for b,a in OSS.items() if b!=HUB)
    bat=[]
    for k,L in tr.items():
        L=np.array(L)
        for f in range(1,Q):
            a,b=L[f-1,2]-AG,L[f,2]-AG
            if a*b<0 and abs(a)+abs(b)>.10: g=float((f-1+abs(a)/(abs(a)+abs(b)))/FPS); bat.append(dict(parte=k,tipo='sai' if b>0 else 'entra',t=round(g,2),frente=round(float(-L[f,1]),1),lado=round(float(L[f,0]),1),vel_vertical=round(float((L[f,2]-L[f-1,2])*FPS),1)))
    imp=None
    if impacto: te,b,p=impacto; w=pose(fn(te)); w=w[b][0]@ar(*p)+w[b][1]; imp=dict(t=te,parte=b,ponto=[round(float(w[0]),1),round(float(w[2]+ha(te)),1),round(float(-w[1]),1)])
    pv=np.array(pvs); dd=np.linalg.norm(np.diff(pv,axis=0),axis=2); dif=dd.max(1); ac=np.linalg.norm(np.diff(pv,2,axis=0),axis=2).max(1); fecha=float(np.linalg.norm(pele(pose(fn(dur)))-pele(pose(fn(0.))),axis=1).max()) if loop else 0
    os.makedirs(PASTA,exist_ok=True); json.dump(dict(nome=nome,fps=FPS,loop=loop,duracao=round(dur,4),quadros=Q,velocidade=vel,ossos=OSS,sincronizacao=dict(eventos=eventos or {}),extra=extra or {},meio='superficie',parcial=None,giro=0.),open(PASTA+'/%s.json'%nome,'w'))
    r=dict(nome=nome,dur=round(dur,3),loop=loop,vel=vel,ev=eventos or {},onde=onde_,altura_max_acima_da_agua=round(mx[0]-AG,1),alto=mx[1],mais_baixo=(round(mn[0],1),mn[1]),fora_max=round(fora,2),corpo=(round(fg[0],2),fg[1]),nad=(round(fn_[0],2),fn_[1]),cav=(round(fc[0],2),fc[1]),assento=(round(tilt),round(rol)),estica=round(est,4),giro_max=vm,passo_max=(round(float(dif.max()),2),round(float((dif.argmax()+1)/FPS),2),OS[_dom[::29][int(dd[dif.argmax()].argmax())]]),tranco=(round(float(ac.max()),2),round(float((ac.argmax()+1)/FPS),2)),fecha=round(fecha,3),batidas=sorted(bat,key=lambda x:x['t']),impacto_em=imp,cavaleiro=cavaleiro); RELM[nome]=r; print({k:v for k,v in r.items() if v not in(None,{},[])},flush=True)
RZE=[[0,-14],[.45,-3.],[.75,0],[3.2,0]]
CLIPES={
 'SaltoMar':dict(dur=TS,fn=saltomar,vel=VS,impacto=(3.0,'Corpo',(0,-9,.3))),
 'SaltoGiro':dict(dur=TG,fn=saltogiro,vel=VG,cavaleiro=False,impacto=(3.03,'Corpo',(0,-9,9.5))),
 'CaudaMar':dict(dur=4.2,fn=caudamar,cavaleiro=False,impacto=(1.62,'Cauda5',(0,28.5,1.6))),
 'Rolar':dict(dur=5.2,fn=rolar,cavaleiro=False,impacto=(2.33,'NadF3E',(20.5,-7.4,1.3))),
 'Espiar':dict(dur=6.2,fn=espiar,cavaleiro=False),
 'OndaTitanica':dict(dur=2.9,fn=onda2,eventos=dict(preparo=.75,dano=1.42,impacto=1.42),impacto=(1.42,'Cabeca',(0,-27,4.))),
 'RupturaMares':dict(dur=5.0,fn=ruptura2,eventos=dict(comeca=.6,dano_ini=.8,dano_fim=4.4),extra=dict(voltas=VOLTAS,raio_do_circulo=13.,nota='as voltas inteiras ja estao no clipe; o centro do redemoinho e a raiz')),
 'Emergir':dict(dur=3.2,fn=emergir2,eventos=dict(rompe=.42,dano=1.72,impacto=1.72),extra=dict(raiz_z=RZE,nota='o salto ja esta no clipe; o jogo so traz a raiz do fundo ate a superficie nos primeiros 0,75 s'),impacto=(1.72,'Corpo',(0,-9,.3))),
 'Rugido':dict(dur=3.4,fn=rugido2,eventos=dict(ruge=.75,fim_ruge=2.35)),
 'CaudaGolpe':dict(dur=1.9,fn=cauda2,eventos=dict(preparo=.55,dano=.98,impacto=.98),impacto=(.98,'Cauda5',(0,28.5,1.6))),
}
if __name__=='__main__':
    so=sys.argv[1:]
    for n,k in CLIPES.items():
        if not so or n in so: k=dict(k); grava2(n,k.pop('dur'),k.pop('fn'),k.pop('loop',False),**k)
    a=AQ+'/anim/relatorio_mar2.json'; R=json.load(open(a,encoding='utf-8')) if os.path.exists(a) else {}; R.update(RELM); json.dump(R,open(a,'w',encoding='utf-8'),indent=1,ensure_ascii=False)
