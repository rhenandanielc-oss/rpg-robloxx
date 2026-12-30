"""Monta a serpente inteira em numpy (rodar com python p/ testar; usado pelo Blender): cabeca (metade espelhada) + tubo + leques + espinhos + olhos + barbilhoes.
monta(idade) -> {malha:{co,no,t,uv,pesos}} e ossos da idade"""
import numpy as np, json, os, sys
AQ=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0,AQ+'/build'); import esq as E
T=2048.
IDADES={'Adulto':dict(f=1.,cab=1.,leque=1.,cor=1.,raio=1.,nad=1.,olho=1.),'PreAdulto':dict(f=.78,cab=1.07,leque=.86,cor=.84,raio=1.,nad=.95,olho=1.05),'Jovem':dict(f=.52,cab=1.17,leque=.68,cor=.62,raio=1.03,nad=.90,olho=1.13),'Filhote':dict(f=.30,cab=1.34,leque=.48,cor=.40,raio=1.07,nad=.85,olho=1.25)}
# ---- lugar de cada desenho no atlas 2048: (x,y do canto, escala, girado)
LUG={'nuca':(1358,702,1.0,0),'bochecha':(1864,702,.51,1),'cauda':(1358,1140,1.0,0),'nadadeira':(1824,1140,.69,1),'dorso':(1358,1622,.85,0),'coroa':(1824,1455,.58,1)}
OLHO=(1800,1740,160); FAX=(10,686)                                            # olho (x,y,lado); faixa do corpo (linha do dorso, linha da barriga)
CHI=(1806,1916,236,60)                                                        # chifre liso (barbilhoes e espinhos): x,y,largura,altura; raiz a esquerda
CAX={'nuca':(0,60,500,490),'cauda':(530,20,990,495),'dorso':(1030,70,1525,480),'bochecha':(10,585,495,935),'nadadeira':(540,620,985,940),'coroa':(1050,570,1510,950)}
def px_atlas(n,p):
    x0,y0,s,g=LUG[n]; cx,cy,_,_=CAX[n]; q=np.asarray(p,float)-[cx,cy]; q=q[:,::-1] if g else q; return np.stack([(q[:,0]*s+x0)/T,1-(q[:,1]*s+y0)/T],-1)
_u=np.arange(-9.5,26,.02); _U=np.cumsum(.02/(9.42*E.raio(_u))); U_=lambda u:np.interp(u,_u,_U)
def uv_faixa(u,fi): return np.stack([U_(u),1-(FAX[0]+(FAX[1]-FAX[0])*np.clip(fi/np.pi+.097*np.sin(np.clip(fi,0,np.pi)),0,1))/T],-1)
# ---- pesos
CAD=[('Cabeca',-99,-8.7)]+[(n,E.UF[i+1],E.UF[i]) for i,n in reversed(list(enumerate(E.PESC)))]+[('Corpo',-1.2,1.2)]+[(n,E.UT[i],E.UT[i+1]) for i,n in enumerate(E.CAUD)]+[('LequeCauda',E.UT[-1],99)]
def coluna(u,h=.85):
    u=np.asarray(u,float); F=lambda x:(lambda t:t*t*(3-2*t))(np.clip((x/h+1)/2,0,1)); return {n:F(u-a)*(1-F(u-b)) if a>-50 and b<50 else (1-F(u-b) if a<-50 else F(u-a)) for n,a,b in CAD}
def mistura(p,q,k): r={}; [r.__setitem__(n,r.get(n,0)+np.asarray(w)*(1-k)) for n,w in p.items()]; [r.__setitem__(n,r.get(n,0)+np.asarray(w)*k) for n,w in q.items()]; return r
def so(n,m): return {n:np.ones(m)}
su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1)); un=lambda v:v/(np.linalg.norm(v,axis=-1,keepdims=True)+1e-12)
def normais(co,t):
    n=np.cross(co[t[:,1]]-co[t[:,0]],co[t[:,2]]-co[t[:,0]]); r=np.zeros_like(co)
    for k in range(3): np.add.at(r,t[:,k],n)
    return un(r)
C_=dict(np.load(AQ+'/assado/cab_malha.npz')); C_['co']=C_['co']+[0,0,E.DZ0]; LM=json.load(open(AQ+'/assado/leques_malha.json'))
def peso_boca(co):
    d=E.HIN[0]-co[:,1]; b=E.HIN[1]-co[:,2]; th=np.degrees(np.arctan2(b,d)); return su((th-3.5)/9.)*(1-su((th-62)/70))*su((np.hypot(d,b)-.05)/.35)
def giro(co,ang,w):
    a=np.radians(ang)*w; y=co[:,1]-E.HIN[0]; z=co[:,2]-E.HIN[1]; r=co.copy(); r[:,1]=E.HIN[0]+y*np.cos(a)-z*np.sin(a); r[:,2]=E.HIN[1]+y*np.sin(a)+z*np.cos(a); return r
def topo_cab():
    """altura do topo da cabeca (sem os chifres) por u"""
    c=C_['co']; q=c[c[:,0]<.02]; us=np.arange(-11.5,-7.3,.1); z=np.array([q[(abs(q[:,1]-u)<.25)&(q[:,2]>E.Z0)][:,2].min() if ((abs(q[:,1]-u)<.25)&(q[:,2]>E.Z0)).any() else np.nan for u in us]); ok=~np.isnan(z); return us[ok],z[ok]
US_T,Z_T=topo_cab(); zt=lambda u:np.interp(u,US_T,np.convolve(np.pad(Z_T,3,'edge'),np.ones(7)/7,'valid'))
cab_escala=E.cab_escala
def malha(co,t,uvl,p,no=None,q=''): return dict(co=co,t=t,uv=uvl,p=p,no=normais(co,t) if no is None else no,q=np.full(len(co),q,'U12') if isinstance(q,str) else q)
def espelha(m):
    c=m['co']*[-1,1,1]; n=m['no']*[-1,1,1]; tr=lambda b:b[:-1]+'D' if b[-1]=='E' and b[:-1] in('Bochecha','Barbilhao','BarbilhaoPonta','Nadadeira','NadadeiraPonta') else b; return dict(q=m['q'],co=c,t=m['t'][:,::-1],uv=m['uv'][:,::-1],no=n,p={tr(b):w for b,w in m['p'].items()})
def junta(L):
    n=0; q=np.concatenate([m['q'] for m in L]); co,no,t,uv=[],[],[],[]; tot=sum(len(m['co']) for m in L); P={}
    for m in L:
        k=len(m['co']); co.append(m['co']); no.append(m['no']); t.append(m['t']+n); uv.append(m['uv'])
        for b,w in m['p'].items(): P.setdefault(b,np.zeros(tot))[n:n+k]+=w
        n+=k
    return dict(co=np.concatenate(co),no=np.concatenate(no),t=np.concatenate(t),uv=np.concatenate(uv),p=P,q=q)
NS=12; PASSO_AN=.30
def corpo(kr=1.):
    """metade E: cabeca + costura + tubo (soldados)"""
    co=C_['co'].copy(); t=C_['t']; uv=C_['uv'].copy(); uv=np.stack([uv[...,0]*1352/T,1-(696+(1-uv[...,1])*1352)/T],-1)
    # borda do corte
    ed={}
    for a in t:
        for i in range(3): e=(a[i],a[(i+1)%3]); ed[tuple(sorted(e))]=ed.get(tuple(sorted(e)),0)+1
    bv=sorted({v for e,n in ed.items() if n==1 for v in e if abs(co[v,1]-E.CORTE)<2e-3 and all(abs(co[x,1]-E.CORTE)<2e-3 for x in e)}); bv=np.array(bv); fi=np.arctan2(co[bv,0],co[bv,2]-E.Z0); o=np.argsort(fi); bv=bv[o]; fi=fi[o]
    # tubo
    us=[E.CORTE+.42]; 
    while us[-1]<23.0: us.append(us[-1]+np.clip(PASSO_AN*(.55+.45*E.raio(us[-1])/1.2),.2,.36))
    us=np.array(us); an=np.linspace(0,np.pi,NS+1); r=E.raio(us)*(1+(kr-1)*su((us+7.0)/3)*(1-su((us-14)/6)))*(1-.97*su((us-21.6)/1.4)**1.5); c_=np.cos(an); hz=np.where(c_>0,E.alt_cima(us)[:,None],E.alt_baixo(us)[:,None])*(r/E.raio(us))[:,None]
    # barriga um pouco mais chata, dorso com quina leve
    X=r[:,None]*np.sin(an)**.94; Z=hz*np.sign(c_)*np.abs(c_)**.97; Z=np.where(c_>0,Z,Z*(1-.03*(1-np.abs(c_)))); X[:,0]=0; X[:,-1]=0; tb=np.stack([X,np.repeat(us[:,None],NS+1,1),E.Z0+Z+((r/E.raio(us)-1)*E.alt_baixo(us)*(us<16))[:,None]],-1); nb=len(co); m=len(us)
    ids=nb+np.arange(m*(NS+1)).reshape(m,NS+1); f=[]; fu=[]; uvt=np.stack([uv_faixa(np.full(NS+1,u),an) for u in us])
    for i in range(m-1):
        for j in range(NS):
            a,b,c,d=(i,j),(i+1,j),(i+1,j+1),(i,j+1); q=[(a,c,b),(a,d,c)] if (i+j)%2 else [(a,d,b),(b,d,c)]
            for tr in q: f.append([ids[k] for k in tr]); fu.append([uvt[k] for k in tr])
    # costura entre a borda (bv) e o 1o anel
    uvb=uv_faixa(np.full(len(bv),E.CORTE),fi); i=j=0
    while i<len(bv)-1 or j<NS:
        if j>=NS or (i<len(bv)-1 and fi[i+1]<=an[j+1]): f.append([bv[i],bv[i+1],ids[0,j]]); fu.append([uvb[i],uvb[i+1],uvt[0,j]]); i+=1
        else: f.append([bv[i],ids[0,j+1],ids[0,j]]); fu.append([uvb[i],uvt[0,j+1],uvt[0,j]]); j+=1
    CO=np.concatenate([co,tb.reshape(-1,3)]); f=np.array(f); fu=np.array(fu)
    # sentido das faces: para fora
    cen=CO[f].mean(1); nn=np.cross(CO[f[:,1]]-CO[f[:,0]],CO[f[:,2]]-CO[f[:,0]]); fora=cen-np.stack([0*cen[:,0],cen[:,1],np.full(len(cen),E.Z0)],-1); inv=(nn*fora).sum(1)<0; f[inv]=f[inv][:,::-1]; fu[inv]=fu[inv][:,::-1]
    return CO,np.concatenate([t,f]),np.concatenate([uv,fu]),nb
def leque(n,pos,esp=.085,pleg=.0,curl=None):
    """dois lados de um leque; pos(px Nx2)-> (N,3) no plano, normal (N,3)"""
    L=LM[n]; p=np.array(L['p']); t=np.array(L['t']); k=np.array(L['raio']); s=np.array(L['s']); c,nr=pos(p); h=np.where(k>=0,esp*(1-.78*s),0.); pl=np.where(k>=0,np.where(k%2==0,1,-1)*pleg*np.sin(np.pi*np.clip(s*1.15,0,1)),0.); uv=px_atlas(n,p); A=c+nr*(h+pl)[:,None]; B=c-nr*(h-pl)[:,None]; g=np.cross(A[t[:,1]]-A[t[:,0]],A[t[:,2]]-A[t[:,0]]); inv=(g*nr[t].mean(1)).sum(1)<0; t1=np.where(inv[:,None],t[:,::-1],t); m=len(p); t2=t1[:,::-1]; ar={}
    for q in t1:
        for i in range(3): e=(int(q[i]),int(q[(i+1)%3])); ar[e]=1
    pa=[(i,j) for (i,j) in ar if (j,i) not in ar and (h[i]>.004 or h[j]>.004)]; t3=np.array([x for i,j in pa for x in ((j,i,i+m),(j,i+m,j+m))]).reshape(-1,3); u3=np.concatenate([uv,uv])
    co=np.concatenate([A,B]); tt=np.concatenate([t1,t2+m,t3]).astype(int); return co,tt,np.concatenate([uv[t1],uv[t2],u3[t3]]) if len(t3) else np.concatenate([uv[t1],uv[t2]]),np.concatenate([k,k]),np.concatenate([s,s]),np.concatenate([p,p])
def monta(idade='Adulto',ossos_so=False):
    a=IDADES[idade]; O=E.ossos(); kc=a['cab']*E.KC; ce=lambda q:cab_escala(cab_escala(q,E.KC),a['cab'],E.ZQ); kl=a['leque']; ko=a['cor']; kn=a['nad']; L1=[]; L2=[]
    CO,TT,UV,nb=corpo(a['raio']); u=CO[:,1]; ro=np.hypot(CO[:,0],CO[:,2]-E.Z0); w=np.zeros(len(CO)); w[:nb]=peso_boca(CO[:nb]); CO=giro(CO,-E.FECHA,w); p=coluna(u,.75)
    fi=np.arctan2(CO[:,0],CO[:,2]-E.Z0); rt=1/np.sqrt((np.sin(fi)/E.raio(u))**2+(np.cos(fi)/np.where(np.cos(fi)>0,E.alt_cima(u),E.alt_baixo(u)))**2); sal=su((ro-rt-.06)/.16)*(u<-6.9)*(np.arange(len(u))<nb); p=mistura(p,so('Cabeca',len(u)),sal); p=mistura(p,so('Mandibula',len(u)),w)
    nq=normais(CO,TT); lg=(np.arange(len(u))<nb)&(w>.8)&(nq[:,2]>.25)&(abs(CO[:,0])<.34)&(u>-11.7)&(u<-9.7); print('lingua',int(lg.sum())) if idade=='Adulto' else 0; p=mistura(p,so('Lingua',len(u)),lg*su((-9.75-u)/.9)*(1-su((abs(CO[:,0])-.16)/.18)))
    # lingua: carne vermelha solta sobre o piso da boca
    CO=ce(CO); m=malha(CO,TT,UV,p,q=np.where((np.arange(len(u))<nb)&(u<-8.2),'Cabeca','Corpo')); m['no'][(abs(CO[:,0])<1e-5)]*=[0,1,1]; m['no']=un(m['no']); L1+=[m,espelha(m)]
    hin=ce(np.array([[0,*E.HIN]]))[0]; hp=lambda q:ce(np.atleast_2d(np.array(q,float)))
    up=np.array([0,0,1.]); ex=np.array([1.,0,0])
    def add(n,pos,peso,L=L2,q='',**k):
        co,t,uv,kk,s,px=leque(n,pos,**k); nn=len(LM[n]['t'])*2; no=normais(co,t[:nn]); L.append(malha(co,t,uv,peso(co,kk,s,px),no,q=q)); return co
    # ---- crista da nuca
    PP=100./kl; RN=np.array([470,468])
    def pos_nuca(p):
        d=(RN-p)/PP; an=np.degrees(np.arctan2(d[:,1],d[:,0])); f=.60+.40*su(an/62); sh=2.3*kl*(1-su((an-2)/72)); y=-8.2+d[:,0]*f+sh; yb=np.clip(y,-8.2,-4.0); z=E.Z0+E.alt_cima(yb)-.42+d[:,1]*f*1.06; 
        z=np.maximum(z,E.Z0+E.alt_cima(np.minimum(y,-2))-.42); c=np.stack([0*y,y,z],-1); return c,np.repeat(ex[None],len(p),0)
    def peso_nuca(co,k,s,px):
        d=(RN-px)/PP; an=np.degrees(np.arctan2(d[:,1],d[:,0])); h=co[:,2]-E.Z0-E.alt_cima(np.clip(co[:,1],-8.2,-4)); q=su((h-.05)/.9); f=su((an-14)/40); return mistura(coluna(np.clip(co[:,1],-8.6,-5.0)),{'LequeNucaA':f,'LequeNucaB':1-f},q)
    add('nuca',pos_nuca,peso_nuca,q='LequeNuca',esp=.10*kl**.5,pleg=.16*kl)
    # ---- crista da cabeca
    PC_=112./ko
    def pos_coroa(p):
        y=-10.40+(1490-p[:,0])/PC_*1.0+0.; h=(934-p[:,1])/PC_; z=zt(np.clip(y,-10.4,-8.0))-.10+h; c=np.stack([0*y,y,z],-1); return hp(c),np.repeat(ex[None],len(p),0)
    add('coroa',pos_coroa,lambda co,k,s,px:mistura(so('Cabeca',len(co)),so('CristaCabeca',len(co)),su(((934-px[:,1])/PC_-.1)/.8)),esp=.075*ko**.5,pleg=.05*ko,q='CristaCabeca')
    # ---- cristas do dorso
    DO=[(4.6,2.75,1.22,'Crista1'),(8.35,2.25,1.24,'Crista2'),(11.5,1.85,1.26,'Crista3'),(14.1,1.45,1.28,None),(16.25,1.15,1.22,None),(18.0,2.6,1.0,'LequeCaudaC')]
    for u0,alt,es,b in DO:
        pp=375/(alt*kl); cr=(1505-1085)/pp*es; um=u0+ (alt*430/375*es-cr)/2
        def pos(p): y=um+(1505-p[:,0])/pp*es; h=(466-p[:,1])/pp; yb=np.clip(y,um,um+cr); z=E.Z0+E.alt_cima(yb)*1.0-.10+h; return np.stack([0*y,y,z],-1),np.repeat(ex[None],len(p),0)
        def peso(co,k,s,px):
            h=(466-px[:,1])/pp; q=su((h-.1*alt)/(.75*alt)); q=q*(.75 if b else 0); q=np.where(np.array([b=='LequeCaudaC']*len(co)),q*.8,q); return mistura(coluna(np.clip(co[:,1],um,um+cr)),so(b or 'Corpo',len(co)),q if b else 0*q)
        add('dorso',pos,peso,q='LequeCauda' if u0>17 else 'Dorso%d'%(1 if u0<7 else 2 if u0<10 else 3),esp=.075*kl**.5,pleg=.05*alt/2*kl)
    # ---- leque da cauda
    PA=90./(.35+.65*kl); u0=20.95
    def pos_cauda(p): y=u0+(980-p[:,0])/PA; z=E.Z0+(256-p[:,1])/PA; return np.stack([0*y,y,z],-1),np.repeat(ex[None],len(p),0)
    def peso_cauda(co,k,s,px):
        d=(980-px[:,0])/PA; v=(256-px[:,1])/PA; q=su((np.hypot(d,v)-.7)/1.8); f=su((v/np.maximum(d,.3)+.55)/1.1); m=1-abs(2*f-1); return mistura(coluna(np.minimum(co[:,1],22.5)),{'LequeCaudaC':np.clip(2*f-1,0,1),'LequeCaudaB':np.clip(1-2*f,0,1),'LequeCauda':m},q)
    add('cauda',pos_cauda,peso_cauda,q='LequeCauda',esp=.10,pleg=.10)
    # ---- leques da bochecha (de cima, na cabeca; de baixo, na mandibula) e nadadeiras: metade E, espelhada
    def plano(r,ppu,d,n_up,curl,px0,ang0=0.):
        d=un(np.array(d,float)); e=np.array(n_up,float); e=un(e-d*(e@d)); n=np.cross(d,e); n=n if n[0]>0 or abs(n[0])<1e-6 else -n
        ca,sa=np.cos(np.radians(ang0)),np.sin(np.radians(ang0))
        def f(p): q=(np.array(px0)-p)/ppu; x=q[:,0]*ca+q[:,1]*sa; y=-q[:,0]*sa+q[:,1]*ca; g=np.array(r)+x[:,None]*d+y[:,None]*e+(curl*(x**2))[:,None]*n; nn=np.repeat(n[None],len(p),0)-2*curl*x[:,None]*d; return g,un(nn)
        return f
    RB1=np.array([.93,-9.35,E.Z0+.22]); RB2=np.array([.80,-9.55,E.Z0-.42]); r1=hp(RB1)[0]; r2=hp(RB2)[0]
    HB=[]
    for (r,ppu,d,upv,curl,quem) in ((r1,150./(kl*.5+kc*.5),(.50,.84,.20),(-.30,0,1),.05,'BochechaE'),(r2,205./(kl*.5+kc*.5),(.42,.82,-.40),(-.35,.25,1),.06,'Mandibula')):
        def peso(co,k,s,px,quem=quem,r=r): q=su((np.linalg.norm(co-r,axis=1)-.15)/.7); return mistura(so('Cabeca' if quem=='BochechaE' else 'Mandibula',len(co)),so(quem,len(co)),q)
        HB.append(len(L2)); add('bochecha',plano(r,ppu,d,upv,curl,(478,746)),peso,q='Bochecha',esp=.06,pleg=.05); L2.append(espelha(L2[-1]))
    rn=np.array([E.raio(2.95)*a['raio']*.72,2.75,E.Z0-.55]); d=un(np.array([.66,.66,-.36])); PN=98./kn
    def peso_n(co,k,s,px):
        q=np.linalg.norm(co-rn,axis=1); return mistura(mistura(coluna(np.full(len(co),rn[1])),so('NadadeiraE',len(co)),su((q-.05)/.45)),so('NadadeiraPontaE',len(co)),su((q-1.1)/1.2))
    add('nadadeira',plano(rn,PN,d,(0,-1,.1),-.05,(945,655),-30.5),peso_n,q='Nadadeira',esp=.17,pleg=.07); L2.append(espelha(L2[-1]))
    # ---- olhos: calota
    ol=np.load(AQ+'/assado/olho.npy') if os.path.exists(AQ+'/assado/olho.npy') else np.array([.62,-10.55,2.35,.9,-.35,.2,.13]); ol[2]+=E.DZ0; oc,on,ora=ol[:3],un(ol[3:6]),ol[6]*a['olho']; f1=un(np.cross(up,on)); f2=np.cross(on,f1); P=[oc+on*ora*.62]; U=[(0,0)]
    for r_,z_ in((.5,.50),(.85,.22),(1.05,-.15)):
        for k in range(9): q=2*np.pi*k/9; P.append(oc+(f1*np.cos(q)+f2*np.sin(q))*ora*r_+on*ora*z_); U.append((np.cos(q)*r_/1.05,np.sin(q)*r_/1.05))
    F=[(0,1+k,1+(k+1)%9) for k in range(9)]+[x for a_ in range(2) for k in range(9) for x in ((1+a_*9+k,10+a_*9+k,10+a_*9+(k+1)%9),(1+a_*9+k,10+a_*9+(k+1)%9,1+a_*9+(k+1)%9))]; F=np.array(F); U=np.array(U); ouv=np.stack([(OLHO[0]+OLHO[2]*(.5+.47*U[:,0]))/T,1-(OLHO[1]+OLHO[2]*(.5-.47*U[:,1]))/T],-1); c=hp(np.array(P)); m=malha(c,F,ouv[F],so('Cabeca',len(c)),q='Cabeca'); g=(m['no']*on).sum(1).mean()
    if g<0: F=F[:,::-1]; m=malha(c,F,ouv[F],so('Cabeca',len(c)),q='Cabeca')
    L1+=[m,espelha(m)]
    # ---- barbilhoes do queixo e espinhos pequenos do dorso (cor dos raios: pixel do raio principal da crista)
    ray=np.array([(x,y) for x,y in json.load(open(AQ+'/assado/raios.json'))['dorso'][0]],float); sr=np.linspace(0,1,len(ray)); rp=lambda s:np.stack([np.interp(s,sr,ray[:,0]),np.interp(s,sr,ray[:,1])],-1)
    def tubo(pts,r,peso,lados=5):
        pts=np.array(pts); n=len(pts); tg=un(np.gradient(pts,axis=0)); V=[]; F=[]; us=np.linspace(1,0,n); ce=rp(us); uvv=[]
        for i in range(n):
            a1=un(np.cross(tg[i],[.3,.2,1.])); a2=np.cross(tg[i],a1)
            for k in range(lados): q=2*np.pi*k/lados; V.append(pts[i]+(a1*np.cos(q)+a2*np.sin(q))*r[i]); uvv.append(((CHI[0]+4+(CHI[2]-8)*i/(n-1))/T,1-(CHI[1]+CHI[3]*(.5+.38*np.cos(q)))/T))
        for i in range(n-1):
            for k in range(lados): p0,p1,p2,p3=i*lados+k,(i+1)*lados+k,(i+1)*lados+(k+1)%lados,i*lados+(k+1)%lados; F+=[(p0,p1,p2),(p0,p2,p3)]
        V=np.array(V); F=np.array(F); uvv=np.array(uvv); nn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); ce_=np.repeat(pts,lados,0)
        if ((V[F].mean(1)-ce_[F].mean(1))*nn).sum()<0: F=F[:,::-1]
        return malha(V,F,uvv[F],peso(V),q='Barbilhao')
    b0=np.array([.30,-10.95,E.Z0-.70]); C3=np.array([b0,b0+[.06,.22,-.50],b0+[.13,.72,-.92],b0+[.18,1.35,-1.02],b0+[.20,1.95,-.80],b0+[.19,2.25,-.42]]); s_=np.linspace(0,1,5); idx=np.linspace(0,5,9); C3=np.stack([np.interp(idx,range(6),C3[:,k]) for k in range(3)],-1); C3[1:-1]=.25*C3[:-2]+.5*C3[1:-1]+.25*C3[2:]; C3=hp(C3); d_=lambda V:np.linalg.norm(V-hp(b0)[0],axis=1)
    m=tubo(C3,np.linspace(.085,.018,9),lambda V:mistura(mistura(so('Mandibula',len(V)),so('BarbilhaoE',len(V)),su((d_(V)-.05)/.35)),so('BarbilhaoPontaE',len(V)),su((d_(V)-.75)/.7))); L2+=[m,espelha(m)]
    esp=[(u_,.20+.16*np.exp(-((u_-4.2)/1.6)**2)) for u_ in np.arange(3.35,4.7,.42)]+[(u_,.24-.02*abs(u_+3.2)) for u_ in np.arange(-4.6,-1.75,.44)]
    for u_,h_ in esp:
        h_*=(.4+.6*kl); z=E.Z0+E.alt_cima(u_); q=np.array([(0,-.20,-.07),(.13,.02,-.07),(-.13,.02,-.07),(0,.24,-.05),(0,.34,h_)])*[1,1,1]; q[:,1]+=u_; q[:,2]+=z; q[3:,2]+=float(E.alt_cima(u_+.25)-E.alt_cima(u_)); F=np.array([(0,1,4),(0,4,2),(1,3,4),(2,4,3)]); uvv=np.array([((CHI[0]+4+(CHI[2]-8)*a_)/T,1-(CHI[1]+CHI[3]*b_)/T) for a_,b_ in((0,.5),(.15,.12),(.15,.88),(.4,.5),(.97,.5))]); cc=q[F]; V=cc.reshape(-1,3); FF=np.arange(12).reshape(4,3); L2.append(malha(V,FF,uvv[F],coluna(V[:,1]),q='Espinho'))
    A1,A2=junta(L1),junta(L2)
    # ossos desta idade
    if a['cab']!=1:
        for b in E.DA_CAB: h,t_,n,pa=O[b]; O[b]=(h if b=='Cabeca' else cab_escala(h,a['cab'],E.ZQ),cab_escala(t_,a['cab'],E.ZQ),n,pa)
    return {'Serpente_Marinha':A1,'Serpente_Marinha_Leques':A2},O
def limpa(p,n,maxi=4):
    B=list(p); W=np.stack([np.asarray(p[b])*np.ones(n) for b in B],1); W[W<.012]=0; o=np.argsort(-W,1)[:,maxi:]; np.put_along_axis(W,o,0,1); W/=W.sum(1,keepdims=True); return B,W
def rig():
    S,O=monta('Adulto'); IX={b:i for i,b in enumerate(O)}; V,I,W,Q=[],[],[],[]
    for m in S.values():
        B,w=limpa(m['p'],len(m['co'])); o=np.argsort(-w,1)[:,:4]; V.append(m['co']); W.append(np.take_along_axis(w,o,1)); I.append(np.array([IX[b] for b in B])[o]); Q.append(m['q'])
    np.savez_compressed(AQ+'/assado/rig.npz',V=np.concatenate(V),WI=np.concatenate(I),WP=np.concatenate(W),peca=np.concatenate(Q))
if __name__=='__main__':
    if len(sys.argv)<2: rig()
    M,O=monta(sys.argv[1] if len(sys.argv)>1 else 'Adulto')
    for n,m in M.items(): B,W=limpa(m['p'],len(m['co'])); print(n,'verts',len(m['co']),'tris',len(m['t']),m['co'].min(0).round(2),m['co'].max(0).round(2),'ossos',int((W.max(0)>0).sum()),'uv',m['uv'].reshape(-1,2).min(0).round(3),m['uv'].reshape(-1,2).max(0).round(3))
