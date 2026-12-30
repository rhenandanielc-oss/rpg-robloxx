"""Motor dos movimentos da Serpente Marinha (numpy puro, fora do Blender). Frente -Y, +X = lado E, Z cima.
O corpo e uma CURVA: em cada ponto u (0 = assento, negativo = frente, positivo = cauda) digo para onde ele aponta: yaw (+ = vira para E), pit (+ = nariz sobe), rol (+ = dorso cai para E).
A curva e integrada a partir do assento e cada osso da coluna segue a corda do seu trecho; o comprimento nunca muda. Leques/boca/nadadeiras = giros locais por cima."""
import numpy as np, json, os, sys
AQ=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0,AQ+'/build'); import esq as E
OS,PAI,RM,CAB,PON=E.repouso(); IX={b:i for i,b in enumerate(OS)}; FPS=30; rad=np.radians
DU=.1; US=np.round(np.arange(-12.2,25.81,DU),3); I0=int(np.argmin(abs(US))); RA=E.raio(US); RC=E.alt_cima(US); RB=E.alt_baixo(US); Z0=E.Z0
_a=AQ+'/assado/rig.npz'; D_=np.load(_a) if os.path.exists(_a) else None
if D_ is not None: VV=D_['V'].astype(float); WI=D_['WI']; WP=D_['WP'].astype(float); PC=D_['peca']; UV_=VV[:,1]
ar=lambda *v:np.array(v,float); un=lambda v:v/(np.linalg.norm(v)+1e-12)
def Rx(a): c,s=np.cos(rad(a)),np.sin(rad(a)); return ar([1,0,0],[0,c,-s],[0,s,c])
def Ry(a): c,s=np.cos(rad(a)),np.sin(rad(a)); return ar([c,0,s],[0,1,0],[-s,0,c])
def Rz(a): c,s=np.cos(rad(a)),np.sin(rad(a)); return ar([c,-s,0],[s,c,0],[0,0,1])
suv=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1)); PI2=2*np.pi
def ch(t,pts,ease=suv):
    if t<=pts[0][0]: return np.asarray(pts[0][1],float)
    for (a,x),(b,y) in zip(pts,pts[1:]):
        if t<=b: x,y=np.asarray(x,float),np.asarray(y,float); return x+(y-x)*ease((t-a)/(b-a))
    return np.asarray(pts[-1][1],float)
def spl(t,pts):
    """chaves com curva suave que passa sem parar"""
    T=[p[0] for p in pts]; Y=[np.asarray(p[1],float) for p in pts]
    if t<=T[0]: return Y[0]
    if t>=T[-1]: return Y[-1]
    i=min(max(j for j in range(len(T)) if T[j]<=t),len(T)-2); h=T[i+1]-T[i]
    def m(j):
        if j==0 or j==len(T)-1: return Y[0]*0
        d0=(Y[j]-Y[j-1])/(T[j]-T[j-1]); d1=(Y[j+1]-Y[j])/(T[j+1]-T[j]); return np.where(d0*d1>0,2*d0*d1/(d0+d1+1e-12*np.sign(d0+d1+1e-30)),0.)
    s=(t-T[i])/h; return Y[i]*(2*s**3-3*s**2+1)+m(i)*h*(s**3-2*s**2+s)+Y[i+1]*(-2*s**3+3*s**2)+m(i+1)*h*(s**3-s**2)
_S={}
def perfil(*pts):
    """valor ao longo do corpo por pontos (u,valor), curva suave"""
    x=ar(*[p[0] for p in pts]); y=ar(*[p[1] for p in pts])
    if len(x)<3: return np.interp(US,x,y)
    return E._suave(x,y)(np.clip(US,x[0],x[-1]))
def janela(a,b,c,d): return suv((US-a)/(b-a+1e-9))*(1-suv((US-c)/(d-c+1e-9)))
def tang(yaw,pit): y,p=rad(yaw),rad(pit); return np.stack([np.sin(y)*np.cos(p),-np.cos(y)*np.cos(p),np.sin(p)],-1)
def curva(yaw,pit,rol,corpo):
    T=tang(yaw,pit); M=(T[1:]+T[:-1])/2*DU; C=np.concatenate([np.zeros((1,3)),np.cumsum(M,0)]); P=-(C-C[I0])+ar(*corpo)
    y,p,r=rad(yaw),rad(pit),rad(rol); up=np.stack([-np.sin(y)*np.sin(p),np.cos(y)*np.sin(p),np.cos(p)],-1); e=np.stack([np.cos(y),np.sin(y),0*y],-1); return P,T,up*np.cos(r)[:,None]+e*np.sin(r)[:,None]
def de_caminho(pts,u0=0.,rol=0.):
    """pts = caminho (N,3) da CABECA para a CAUDA; u0 = distancia da ponta da frente do caminho ate o assento. -> yaw,pit,corpo"""
    d=np.linalg.norm(np.diff(pts,axis=0),axis=1); s=np.concatenate([[0],np.cumsum(d)]); q=u0+US; P=np.stack([np.interp(q,s,pts[:,k]) for k in range(3)],-1)
    a=q<0; b=q>s[-1]; t0=un(pts[1]-pts[0]); t1=un(pts[-1]-pts[-2]); P[a]=pts[0]+t0*q[a][:,None]; P[b]=pts[-1]+t1*(q[b]-s[-1])[:,None]
    T=-np.gradient(P,DU,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); yaw=np.degrees(np.unwrap(np.arctan2(T[:,0],-T[:,1]))); pit=np.degrees(np.arcsin(np.clip(T[:,2],-1,1))); return yaw,pit,P[I0]
def chao_pit(): return np.degrees(np.arcsin(np.clip(-np.gradient(RB,DU),-1,1)))   # barriga encostada no chao
PCH=chao_pit()
RAMO=[('Corpo',1.2,-1.2)]+[(n,E.UF[i],E.UF[i+1]) for i,n in enumerate(E.PESC)]+[('Cabeca',-8.7,-11.9)]+[(n,E.UT[i],E.UT[i+1]) for i,n in enumerate(E.CAUD)]+[('LequeCauda',E.UT[-1],E.UT[-1]+2.2)]
def pose(c):
    """c: yaw,pit,rol (campos em US), corpo=(x,y,z) do eixo no assento, giros={osso:(rx,ry,rz)}"""
    yaw,pit=c['yaw'],c['pit']; rol=c.get('rol',0*US); P,T,U=curva(yaw,pit,rol,c['corpo']); at=lambda A,u:np.array([np.interp(u,US,A[:,k]) for k in range(3)]); X={'Raiz':(np.eye(3),np.zeros(3))}; G=c.get('giros',{})
    for b,a,z in RAMO:
        d=at(P,z)-at(P,a); n=at(U,(a+z)/2); i=IX[b]; R=E.base(d,n)@RM[i][:3,:3].T
        if b in G: R=R@Rx(G[b][0])@Ry(G[b][1])@Rz(G[b][2])
        h=at(P,1.2) if b=='Corpo' else X[PAI[b]][0]@CAB[i]+X[PAI[b]][1]; X[b]=(R,h-R@CAB[i])
    for b in OS:
        if b in X: continue
        Rp,tp=X[PAI[b]]; g=G.get(b,(0,0,0)); R=Rp@Rx(g[0])@Ry(g[1])@Rz(g[2]); h=Rp@CAB[IX[b]]+tp; X[b]=(R,h-R@CAB[IX[b]])
    X['_P']=P; X['_U']=U; return X
def pele(X):
    r=np.zeros_like(VV); M=np.stack([X[b][0] for b in OS]); t=np.stack([X[b][1] for b in OS])
    for k in range(WI.shape[1]): i=WI[:,k]; r+=WP[:,k:k+1]*(np.einsum('nij,nj->ni',M[i],VV)+t[i])
    return r
def quat(m):
    t=np.trace(m)
    if t>0: s=np.sqrt(t+1)*2; q=[(m[2,1]-m[1,2])/s,(m[0,2]-m[2,0])/s,(m[1,0]-m[0,1])/s,.25*s]
    else:
        i=int(np.argmax(np.diag(m))); j,k=(i+1)%3,(i+2)%3; s=np.sqrt(max(1e-12,m[i,i]-m[j,j]-m[k,k]+1))*2; q=[0,0,0,0]; q[i]=.25*s; q[3]=(m[k,j]-m[j,k])/s; q[j]=(m[j,i]+m[i,j])/s; q[k]=(m[k,i]+m[i,k])/s
    return [float(x) for x in q]
def base_osso(X):
    o={}
    for b in OS:
        i=IX[b]; R1,t1=X[b]; p=PAI[b]
        if p: Rp,tp=X[p]; Ri=Rp.T; R2=Ri@R1; t2=Ri@(t1-tp)
        else: R2,t2=R1,t1
        Rr,tr=RM[i][:3,:3],RM[i][:3,3]; o[b]=quat(Rr.T@R2@Rr)+[float(x) for x in Rr.T@(R2@tr+t2-tr)]
    return o
JF=np.arange(0,len(US),4); _du=abs(US[JF][:,None]-US[JF][None]); _so=RA[JF][:,None]+RA[JF][None]; _lon=_du>np.maximum(3.2,_so*1.7)
def folga_corpo(P):
    """menor distancia pele a pele entre trechos distantes do corpo (negativo = atravessa)"""
    Q=P[JF]; d=np.linalg.norm(Q[:,None]-Q[None],axis=-1)-_so; d=np.where(_lon,d,9.); i=np.unravel_index(d.argmin(),d.shape); return float(d[i]),(round(float(US[JF][i[0]]),1),round(float(US[JF][i[1]]),1))
SEAT=.5; CAV=[(1.0,SEAT-.6,SEAT+.55,3.78,5.88),(.62,SEAT-.5,SEAT+.5,5.88,7.1),(2.35,SEAT-1.5,SEAT+.6,1.85,4.1)]; ZS=round(Z0+float(E.alt_cima(SEAT))+.10,2)   # cavaleiro sentado: meia largura, y0,y1,z0,z1 (tronco, cabeca, pernas) no corpo
def folga_cav(X,q):
    R,t=X['Corpo']; m=np.isin(PC,['LequeNuca','CristaCabeca','Cabeca','Bochecha','Dorso1','LequeCauda','Nadadeira']); p=(q[m]-t)@R; f=9.; quem=''
    for k,(hx,y0,y1,z0,z1) in enumerate(CAV):
        d=np.sqrt(np.maximum(abs(p[:,0])-hx,0)**2+np.maximum(np.maximum(y0-p[:,1],p[:,1]-y1),0)**2+np.maximum(np.maximum(z0-p[:,2],p[:,2]-z1),0)**2); i=int(d.argmin())
        if d[i]<f: f=float(d[i]); quem=str(PC[m][i])
    return f,quem
NAD=['LequeNuca','CristaCabeca','Bochecha','Dorso1','Dorso2','Dorso3','LequeCauda','Nadadeira']
def folga_nad(P,q):
    """pontas dos leques contra trechos distantes do corpo"""
    m=np.isin(PC,NAD); p=q[m][::3]; uu=UV_[m][::3]; Q=P[JF]; d=np.linalg.norm(p[:,None]-Q[None],axis=-1)-RA[JF][None]; d=np.where(abs(uu[:,None]-US[JF][None])>5.5,d,9.); i=np.unravel_index(d.argmin(),d.shape); return float(d[i]),(round(float(uu[i[0]]),1),round(float(US[JF][i[1]]),1))
_sv=lambda a,b:suv((US-a)/(b-a))
def apoia(c):
    """nada entra no chao: ergue o pescoco (cabeca), as nadadeiras e a ponta da cauda so o necessario"""
    c=dict(c); c['pit']=np.array(c['pit'],float); G=c['giros']=dict(c['giros']); mc=UV_<-7.0; mt=PC=='LequeCauda'; mE=(PC=='Nadadeira')&(VV[:,0]>0); mD=(PC=='Nadadeira')&(VV[:,0]<0)
    for it in range(4):
        z=pele(pose(c))[:,2]; ok=True; d=.04-z[mc].min()
        if d>.01: c['pit']=c['pit']+np.degrees(d/7.2)*np.where(US<-2.0,_sv(-2.0,-5.6),0)*1.05; ok=False
        d=.03-z[mt].min()
        if d>.01: c['pit']=c['pit']-np.degrees(d/6.5)*_sv(14.5,20.0)*1.05; ok=False
        for m,b in((mE,'NadadeiraE'),(mD,'NadadeiraD')):
            d=.03-z[m].min()
            if d>.01: a=G.get(b,(0,0,0)); G[b]=(a[0]+np.degrees(d/3.6),a[1],a[2]); ok=False
        if ok: break
    return c
REL=[]
def grava(nome,dur,fn,loop=False,vel=0.,eventos=None,chao=False,agua=None,extra=None):
    """fn(t)->pose. chao=True: confere barriga no chao. agua = altura da linha d'agua acima da Raiz"""
    Q=int(round(dur*FPS))+(0 if loop else 1); OSS={b:[] for b in OS if b!='Raiz'}; mn=9; onde=None; fc=(9,''); fg=(9,''); fn_=(9,''); foc=[]; enc=[]
    for f in range(Q):
        t=f/FPS; c=fn(t); c=apoia(c) if chao and D_ is not None else c; X=pose(c)
        if D_ is not None:
            q=pele(X); z=q[:,2]
            if chao:                                                        # nada entra no chao: sobe o corpo so se for pouco
                pass
            i=int(z.argmin())
            if z[i]<mn: mn=float(z[i]); onde=(str(PC[i]),round(float(UV_[i]),1),round(t,2))
            enc.append(float(z.min())); a=folga_cav(X,q); fc=min(fc,(a[0],a[1]+' t%.2f'%t)); a=folga_nad(X['_P'],q); fn_=min(fn_,(a[0],str(a[1])+' t%.2f'%t))
        a=folga_corpo(X['_P']); fg=min(fg,(a[0],str(a[1])+' t%.2f'%t)); foc.append(X['Cabeca'][0]@ar(0,-12.0,Z0-.1)+X['Cabeca'][1]); o=base_osso(X)
        for b in OSS: OSS[b]+=o[b]
    for b,a in OSS.items():
        for f in range(1,Q):
            if sum(a[f*7+k]*a[f*7-7+k] for k in range(4))<0:
                for k in range(4): a[f*7+k]*=-1
        a[:]=[round(x,5) for x in a]
    os.makedirs(AQ+'/anim/json',exist_ok=True); json.dump(dict(nome=nome,fps=FPS,loop=loop,duracao=round(dur,4),quadros=Q,velocidade=vel,ossos=OSS,sincronizacao=dict(eventos=eventos or {})),open(AQ+'/anim/json/%s.json'%nome,'w'))
    ev=eventos or {}; r=dict(nome=nome,dur=round(dur,3),loop=loop,vel=vel,ev=ev,agua=agua,min=(round(mn,2),onde),corpo=(round(fg[0],2),fg[1]),nad=(round(fn_[0],2),fn_[1]),cav=(round(fc[0],2),fc[1]))
    if D_ is not None:
        ap=lambda c:apoia(c) if chao else c; X=pose(ap(fn(0.))); q=pele(X); g=lambda p,b:[round(float(x),2) for x in X[b][0]@ar(*p)+X[b][1]]; r['pontos']=dict(assento=g((0,SEAT,ZS),'Corpo'),focinho=g((0,-12.5,Z0-.11),'Cabeca'),ponta_cauda=g((0,25.7,Z0),'LequeCauda'),baixo=round(float(q[:,2].min()),2),dorso_no_assento=g((0,SEAT,Z0+float(E.alt_cima(SEAT))),'Corpo')[2])
        if not loop: X=pose(ap(fn(dur))); r['pontos']['assento_fim']=g((0,SEAT,ZS),'Corpo')
    im=ev.get('dano',ev.get('agarra'))
    if im is not None: r['boca']=[round(float(x),1) for x in foc[min(Q-1,int(round(im*FPS)))]]
    if extra: r.update(extra)
    REL.append(r); print({k:v for k,v in r.items() if v not in(None,{})},flush=True); return r
