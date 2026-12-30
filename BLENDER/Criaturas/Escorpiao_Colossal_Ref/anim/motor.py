"""Motor dos movimentos do escorpiao (numpy puro, fora do Blender). Frente = -Y, +X = lado E, Z para cima, 1 = 1 stud.
Corpo solto; 8 pernas por IK (quadril vira para o pe, joelho para cima, pe quase em pe); bracos por IK de 2 ossos + mao; cauda por angulo absoluto de cada gomo."""
import numpy as np, json, os, sys
AQ=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); D_=np.load(AQ+'/assado/rig.npz'); OS=[str(x) for x in D_['ossos']]; IX={b:i for i,b in enumerate(OS)}; PAI={b:str(p) for b,p in zip(OS,D_['pais'])}; RM=D_['RM'].astype(float); CAB=D_['cab'].astype(float); PON=D_['pon'].astype(float); VV=D_['V'].astype(float); WW=D_['W']; FPS=30
_E=json.load(open(AQ+'/build/esqueleto.json')); NOR={}
for k,(h,t,n) in _E.items():
    NOR[k]=np.array(n,float)
    if k.endswith('E'): NOR[k[:-1]+'D']=NOR[k]*(-1,1,1)
un=lambda v:v/(np.linalg.norm(v)+1e-12); rad=np.radians; ar=lambda *v:np.array(v,float)
def B3(d,n): d=un(d); n=n-d*(n@d); n=un(n); return np.stack([np.cross(d,n),d,n],1)
def Rx(a): c,s=np.cos(rad(a)),np.sin(rad(a)); return ar([1,0,0],[0,c,-s],[0,s,c])
def Ry(a): c,s=np.cos(rad(a)),np.sin(rad(a)); return ar([c,0,s],[0,1,0],[-s,0,c])
def Rz(a): c,s=np.cos(rad(a)),np.sin(rad(a)); return ar([c,-s,0],[s,c,0],[0,0,1])
def Rv(e,a): e=un(e); c,s=np.cos(rad(a)),np.sin(rad(a)); K=ar([0,-e[2],e[1]],[e[2],0,-e[0]],[-e[1],e[0],0]); return np.eye(3)+s*K+(1-c)*K@K
su=lambda t:(lambda t:t*t*(3-2*t))(min(1.,max(0.,t)))
def ch(t,pts,ease=su):
    """valor (numero ou vetor) por quadros-chave [(t,valor)] ; valor pode ser lista"""
    if t<=pts[0][0]: return np.asarray(pts[0][1],float)
    for (a,x),(b,y) in zip(pts,pts[1:]):
        if t<=b: x,y=np.asarray(x,float),np.asarray(y,float); return x+(y-x)*ease((t-a)/(b-a))
    return np.asarray(pts[-1][1],float)
def spl(t,pts):
    """quadros-chave com curva suave (hermite monotona simples): passa sem parar em cada chave"""
    T=[p[0] for p in pts]; Y=[np.asarray(p[1],float) for p in pts]
    if t<=T[0]: return Y[0]
    if t>=T[-1]: return Y[-1]
    i=max(j for j in range(len(T)) if T[j]<=t); i=min(i,len(T)-2); h=T[i+1]-T[i]
    def m(j):
        if j==0 or j==len(T)-1: return Y[0]*0
        d0=(Y[j]-Y[j-1])/(T[j]-T[j-1]); d1=(Y[j+1]-Y[j])/(T[j+1]-T[j]); w=np.where(d0*d1>0,2*d0*d1/(d0+d1+1e-12*np.sign(d0+d1+1e-30)),0.); return w
    s=(t-T[i])/h; return Y[i]*(2*s**3-3*s**2+1)+m(i)*h*(s**3-2*s**2+s)+Y[i+1]*(-2*s**3+3*s**2)+m(i+1)*h*(s**3-s**2)
PIV=ar(0,1.0,3.0); PERNAS=[k+l for l in 'ED' for k in '1234']; SEG=('Quadril','Coxa','Canela','Pe'); PE0={k:PON[IX['Pe'+k]].copy() for k in PERNAS}
LC=[np.linalg.norm(PON[IX[b]]-CAB[IX[b]]) for b in ('Cauda1','Cauda2','Cauda3','Cauda4','Cauda5','Ferrao')]; CA=['Cauda1','Cauda2','Cauda3','Cauda4','Cauda5','Ferrao']; ANG0=[float(np.degrees(np.arctan2(*(PON[IX[b]]-CAB[IX[b]])[[2,1]])))%360 for b in CA]
VP={k:VV[WW==IX['Pe'+k]] for k in PERNAS}; AFAST={}
VMAO={b+l:VV[WW==IX[b+l]] for b in('Mao','Dedo') for l in 'ED'}; FOLM=.06
def abre_sinal():
    r={}
    for s in 'ED':
        b='Dedo'+s; m='Mao'+s; q=[np.linalg.norm(CAB[IX[b]]+Rv(NOR[m],a)@(PON[IX[b]]-CAB[IX[b]])-PON[IX[m]]) for a in (8,-8)]; r[s]=1 if q[0]>q[1] else -1
    return r
SDED=abre_sinal()
def pose(c):
    """c: corpo=(x,y,z) rot=(rx nariz desce, ry, rz vira p/ E) pes={perna:(x,y,z) absoluto na raiz} tarso={perna:graus} joelho={perna:giro}
    bE/bD: dict(d=(fora,y,z) do punho no corpo, yaw=+fora, pit=+ponta sobe, rol, ded=abertura graus, polo) ; cauda=[6 angulos], lado=[6 graus], estica ; quel=(abre,desce)"""
    X={}; R=Rz(c.get('rot',(0,0,0))[2])@Ry(c.get('rot',(0,0,0))[1])@Rx(c.get('rot',(0,0,0))[0]); t=PIV+ar(*c.get('corpo',(0,0,0)))-R@PIV; X['Raiz']=(np.eye(3),np.zeros(3)); X['Corpo']=(R,t); em=lambda p:R@p+t
    poe=lambda b,r,h:X.__setitem__(b,(r,h-r@CAB[IX[b]]))
    # pernas
    for k in PERNAS:
        s=1 if k[1]=='E' else -1; b=[x+k for x in SEG]; h=em(CAB[IX[b[0]]]); F=ar(*c.get('pes',{}).get(k,PE0[k])); L=[np.linalg.norm(PON[IX[x]]-CAB[IX[x]]) for x in b]; up=un(ar(0,0,1)+.35*(R@ar(0,0,1)))
        up=un(up+c.get('joelho',{}).get(k,0)*ar(0,1,0)); v=F-h; a=v-up*(v@up); n0=un(R@ar(s*1.,0,0)); a=un(a) if np.linalg.norm(a)>.4 else n0
        e0=rad(c.get('quad',28)); d0=a*np.cos(e0)+up*np.sin(e0); k1=h+d0*L[0]; dist=np.linalg.norm(v-up*(v@up)); r0=6.4*L[1]/3.95 if False else np.linalg.norm((PE0[k]-CAB[IX[b[0]]])[:2]); tar=-77+(dist-r0)*7+c.get('tarso',{}).get(k,0)
        for _ in range(14):                                                 # se nao alcanca, deita o pe
            g=rad(np.clip(tar,-125,-20)); dp=a*np.cos(g)+up*np.sin(g); k3=F-dp*L[3]; w=k3-k1; dw=np.linalg.norm(w)
            if dw<=(L[1]+L[2])*.995: break
            tar+=4
        dw=min(max(dw,abs(L[1]-L[2])*1.02+.05),(L[1]+L[2])*.998); dr=un(w); ca=np.clip((L[1]**2+dw**2-L[2]**2)/(2*L[1]*dw),-1,1); pl=un(up-dr*(up@dr)) if abs(up@dr)<.999 else a; k2=k1+(dr*ca+pl*np.sqrt(1-ca*ca))*L[1]; k3=k1+dr*dw
        n=ar(-a[1],a[0],0)*s; n=n if np.linalg.norm(n)>1e-6 else NOR[b[0]]
        for x,p0,p1 in ((b[0],h,k1),(b[1],k1,k2),(b[2],k2,k3),(b[3],k3,F)):
            i=IX[x]; r=B3(p1-p0,n)@B3(PON[i]-CAB[i],NOR[x]).T; poe(x,r,p0)
        AFAST[k]=np.linalg.norm(X[b[3]][0]@PON[IX[b[3]]]+X[b[3]][1]-F)
    # bracos
    for s_,l in ((1,'E'),(-1,'D')):
        q=c.get('b'+l,{}); m=ar(s_,1,1); S,Eb,W0,T0=CAB[IX['Braco'+l]],PON[IX['Braco'+l]],PON[IX['Antebraco'+l]],PON[IX['Mao'+l]]; l1,l2=np.linalg.norm(Eb-S),np.linalg.norm(W0-Eb); W_=W0+ar(*q.get('d',(0,0,0)))*m; pol=ar(*q.get('polo',(.55,.35,.75)))*m
        v=W_-S; dw=np.linalg.norm(v); dw2=min(max(dw,1.0),(l1+l2)*.997); dr=un(v); W_=S+dr*dw2; ca=(l1*l1+dw2*dw2-l2*l2)/(2*l1*dw2); pl=un(pol-dr*(pol@dr)); el=S+(dr*ca+pl*np.sqrt(max(0,1-ca*ca)))*l1
        rb=B3(el-S,NOR['Braco'+l])@B3(Eb-S,NOR['Braco'+l]).T; ra=B3(W_-el,NOR['Antebraco'+l])@B3(W0-Eb,NOR['Antebraco'+l]).T; hd=un(T0-W0); az=un(np.cross(hd,ar(0,0,1))*1.); rh=Rz(q.get('yaw',0)*s_)@Rv(az,q.get('pit',0)); rh=rh@Rv(hd,q.get('rol',0)*s_)
        for x,r,p in (('Braco'+l,rb,S),('Antebraco'+l,ra,el),('Mao'+l,rh,W_)): poe(x,R@r,em(p))
        i=IX['Dedo'+l]; hdp=X['Mao'+l][0]@CAB[i]+X['Mao'+l][1]; poe('Dedo'+l,X['Mao'+l][0]@Rv(NOR['Mao'+l],SDED[l]*q.get('ded',0)),hdp)
        i=IX['Quelicera'+l]; ab,de=c.get('quel',(0,0)); poe('Quelicera'+l,R@Rz(ab*s_)@Rx(-de),em(CAB[i]))
    # cauda
    A=c.get('cauda',ANG0); la=c.get('lado',[0]*6); p=em(CAB[IX['Cauda1']]); es=c.get('estica',0.)
    for j,b in enumerate(CA):
        i=IX[b]; r=R@Rz(la[j])@Rx(A[j]-ANG0[j]); poe(b,r,p); d=r@(PON[i]-CAB[i]); p=p+d+un(d)*es
    X['_ponta']=p-un(d)*es; return X
def pele(X):
    r=np.empty_like(VV)
    for b,i in IX.items(): m=WW==i; r[m]=VV[m]@X[b][0].T+X[b][1]
    return r
def base_osso(X):
    """matrix_basis de cada osso -> [qx,qy,qz,qw,tx,ty,tz]"""
    o={}
    for b,i in IX.items():
        R1,t1=X[b]; p=PAI[b]
        if p: Rp,tp=X[p]; Ri=Rp.T; R2=Ri@R1; t2=Ri@(t1-tp)
        else: R2,t2=R1,t1
        Rr,tr=RM[i][:3,:3],RM[i][:3,3]; Rb=Rr.T@R2@Rr; tb=Rr.T@(R2@tr+t2-tr); o[b]=quat(Rb)+[float(x) for x in tb]
    return o
def quat(m):
    t=np.trace(m)
    if t>0: s=np.sqrt(t+1)*2; q=[(m[2,1]-m[1,2])/s,(m[0,2]-m[2,0])/s,(m[1,0]-m[0,1])/s,.25*s]
    else:
        i=int(np.argmax(np.diag(m))); j,k=(i+1)%3,(i+2)%3; s=np.sqrt(max(1e-12,m[i,i]-m[j,j]-m[k,k]+1))*2; q=[0,0,0,0]; q[i]=.25*s; q[3]=(m[k,j]-m[j,k])/s; q[j]=(m[j,i]+m[i,j])/s; q[k]=(m[k,i]+m[i,k])/s
    return [float(x) for x in q]
CAIXAS=[(1.15,-1.25,.15,6.35,10.1),(1.0,-2.7,-1.2,6.35,8.2),(1.9,-1.9,.0,5.6,7.2)]   # cavaleiro sentado (meia largura, y0,y1,z0,z1) no corpo
def folga_cavaleiro(X,q):
    R,t=X['Corpo']; f=9.; m=~np.isin(WW,[IX['Corpo'],IX['Raiz']]); p=(q[m]-t)@R; w=WW[m]; pior=''
    for hx,y0,y1,z0,z1 in CAIXAS:
        d=np.sqrt(np.maximum(abs(p[:,0])-hx,0)**2+np.maximum(np.maximum(y0-p[:,1],p[:,1]-y1),0)**2+np.maximum(np.maximum(z0-p[:,2],p[:,2]-z1),0)**2); i=int(d.argmin())
        if d[i]<f: f=float(d[i]); pior=OS[w[i]]
    return f,pior
REL=[]
def grava(nome,dur,fn,loop=False,vel=0.,eventos=None,apoio=None,g=None,nota=None,cav=True):
    """fn(t)->pose ; apoio(perna,t)->bool pe no chao ; g(t,p)=velocidade do chao na raiz para medir escorregao"""
    Q=int(round(dur*FPS))+(0 if loop else 1); OSS={b:[] for b in OS if b!='Raiz'}; ant=None; mn=9; mxz=-9; esc=0; fc=(9,''); pmin={k:9 for k in PERNAS}; ch_=[]; pt=[]; res=[]; al=0
    for f in range(Q):
        t=f/FPS; c=fn(t); ap={k:(apoio(k,t) if apoio else True) for k in PERNAS}; pes={k:ar(*c.get('pes',{}).get(k,PE0[k])) for k in PERNAS}; alvo={k:pes[k].copy() for k in PERNAS}
        for _ in range(3):                                                  # acerta a ponta do pe no chao pela malha
            c['pes']=pes; X=pose(c)
            for k in PERNAS:
                b='Pe'+k; z=(VP[k]@X[b][0].T+X[b][1])[:,2].min(); 
                if ap[k]: pes[k][2]-=z-alvo[k][2]
                elif z<.02 and not c.get('enterra'): pes[k][2]+=.02-z
        if not c.get('enterra'):                                            # pinca nao entra no chao: levanta a ponta e um pouco o punho
            for l in 'ED':
                q_=c.setdefault('b'+l,{}); q_=c['b'+l]=dict(q_); q_['d']=ar(*q_.get('d',(0,0,0)))
                for _ in range(8):
                    X=pose(c); z=min(float((VMAO[b]@X[b][0].T+X[b][1])[:,2].min()) for b in ('Mao'+l,'Dedo'+l)); fz_=FOLM-z
                    if fz_<.01: break
                    q_['pit']=q_.get('pit',0)+fz_*4.2; q_['d'][2]+=fz_*.32
        if c.get('caudachao'):                                              # cauda deitada: nenhum gomo entra no chao
            A_=c['cauda']=[float(x) for x in c['cauda']]
            for _ in range(10):
                X=pose(c); mud=0
                for j,b in enumerate(CA):
                    z=float((VV[WW==IX[b]]@X[b][0].T+X[b][1])[:,2].min())
                    if z<.03: A_[j]+=(.05-z)*7; mud=1; break
                if not mud: break
        X=pose(c); q=pele(X); 
        for k in PERNAS: al=max(al,AFAST[k])
        zz=q[:,2]; i=int(zz.argmin()); 
        if zz[i]<mn: mn=float(zz[i]); onde=(OS[WW[i]],round(t,2))
        fz=[float((VP[k]@X['Pe'+k][0].T+X['Pe'+k][1])[:,2].min()) for k in PERNAS if ap[k]]; ch_+=fz
        if cav: 
            fo=folga_cavaleiro(X,q); fc=min(fc,(fo[0],fo[1]+' t%.2f'%t))
        pontas={k:X['Pe'+k][0]@PON[IX['Pe'+k]]+X['Pe'+k][1] for k in PERNAS}
        topo={OS[i]:round(float(q[WW==i][:,2].max()),2) for i in range(len(OS)) if (WW==i).any()}
        if ant:
            for k in PERNAS:
                if ap[k] and ant[1][k]: vg=(g(t,pontas[k]) if g else ar(0,0,0)); esc=max(esc,float(np.linalg.norm((pontas[k]-ant[0][k])[:2]-vg[:2]/FPS)*FPS))
        ant=(pontas,ap); pt.append(X['_ponta']); o=base_osso(X)
        for b in OSS: OSS[b]+=o[b]
    for b,a in OSS.items():                                                 # quaternio sem pulo de sinal
        for f in range(1,Q):
            if sum(a[f*7+k]*a[f*7-7+k] for k in range(4))<0:
                for k in range(4): a[f*7+k]*=-1
        a[:]=[round(x,5) for x in a]
    fr=min(range(len(pt)),key=lambda i:pt[i][1]); json.dump(dict(nome=nome,fps=FPS,loop=loop,duracao=round(dur,4),quadros=Q,velocidade=vel,ossos=OSS,sincronizacao=dict(eventos=eventos or {})),open(AQ+'/anim/json/%s.json'%nome,'w'))
    r=dict(nome=nome,dur=round(dur,3),loop=loop,vel=vel,ev=eventos or {},chao=(round(min(ch_),3),round(max(ch_),3)) if ch_ else None,escorrega=round(esc,2),min=(round(mn,2),)+onde,cav=(round(fc[0],2),fc[1]) if cav else None,ponta_frente=[round(float(x),1) for x in pt[fr]]+[round(fr/FPS,2)],falta=round(float(al),2)); REL.append(r); print(r,flush=True); (print('   acima do chao no fim:',{k:v for k,v in topo.items() if v>-.3}) if c.get('enterra') else None); return r
