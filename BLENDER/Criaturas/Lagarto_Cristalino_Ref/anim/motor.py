"""Motor dos movimentos do lagarto (numpy puro, fora do Blender). Frente = -Y, +X = lado E, Z para cima, 1 = 1 stud.
rx+ = nariz desce (na cauda: ponta sobe); rz+ = vira para o lado E (na cauda: ponta vai para o lado D); ry+ = tomba para o lado E.
patas por IK de 2 ossos, com a sola acertada no chao pela malha de verdade."""
import numpy as np, json, os
AQ=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); D_=np.load(AQ+'/assado/rig.npz'); OS=[str(x) for x in D_['ossos']]; IX={b:i for i,b in enumerate(OS)}; PAI={b:str(p) for b,p in zip(OS,D_['pais'])}; RM=D_['RM'].astype(float); HD={b:D_['cab'][i].astype(float) for b,i in IX.items()}; TL={b:D_['pon'][i].astype(float) for b,i in IX.items()}; VV=D_['V'].astype(float); WW=D_['W'].astype(float); NB=int(D_['nb']); NP=int(D_['npele']); FPS=30; pi=np.pi
un=lambda v:v/(np.linalg.norm(v)+1e-12); rad=np.radians; ar=lambda *v:np.array(v,float)
def Rx(a): c,s=np.cos(rad(a)),np.sin(rad(a)); return ar([1,0,0],[0,c,-s],[0,s,c])
def Ry(a): c,s=np.cos(rad(a)),np.sin(rad(a)); return ar([c,0,s],[0,1,0],[-s,0,c])
def Rz(a): c,s=np.cos(rad(a)),np.sin(rad(a)); return ar([c,-s,0],[s,c,0],[0,0,1])
def Rv(e,a): e=un(e); c,s=np.cos(rad(a)),np.sin(rad(a)); K=ar([0,-e[2],e[1]],[e[2],0,-e[0]],[-e[1],e[0],0]); return np.eye(3)+s*K+(1-c)*K@K
rot=lambda r:Rz(r[2])@Ry(r[1])@Rx(r[0]); tri=lambda d,n:np.stack([d,n,np.cross(n,d)],1)
su=lambda t:(lambda t:t*t*(3-2*t))(min(1.,max(0.,t)))
def ch(t,pts):
    if t<=pts[0][0]: return pts[0][1]
    for (a,x),(b,y) in zip(pts,pts[1:]):
        if t<=b: return x+(y-x)*su((t-a)/(b-a))
    return pts[-1][1]
def spl(t,pts):
    T=[p[0] for p in pts]; Y=[float(p[1]) for p in pts]
    if t<=T[0]: return Y[0]
    if t>=T[-1]: return Y[-1]
    i=min(max(j for j in range(len(T)) if T[j]<=t),len(T)-2); h=T[i+1]-T[i]
    def m(j):
        if j in(0,len(T)-1): return 0.
        d0=(Y[j]-Y[j-1])/(T[j]-T[j-1]); d1=(Y[j+1]-Y[j])/(T[j+1]-T[j]); return 2*d0*d1/(d0+d1) if d0*d1>0 else 0.
    s=(t-T[i])/h; return Y[i]*(2*s**3-3*s**2+1)+m(i)*h*(s**3-2*s**2+s)+Y[i+1]*(-2*s**3+3*s**2)+m(i+1)*h*(s**3-s**2)
PATA={"FE":("BracoE","AntebracoE","MaoE","DedosE"),"FD":("BracoD","AntebracoD","MaoD","DedosD"),"TE":("CoxaE","CanelaE","PeE","DedosPeE"),"TD":("CoxaD","CanelaD","PeD","DedosPeD")}; DONO={b:k for k,v in PATA.items() for b in v}; LEG={}
for k,(u,l,p,d) in PATA.items():
    S,K,N,B=HD[u],HD[l],HD[p],HD[d]; dr=un(N-S); pol=(K-S)-dr*((K-S)@dr); pol=un(pol); LEG[k]=dict(S=S,K=K,N=N,B=B,L1=np.linalg.norm(K-S),L2=np.linalg.norm(N-K),pol=pol,n=un(np.cross(dr,pol)))
EIXOP={'PalpebraE':D_['eixo'][0].astype(float),'PalpebraD':D_['eixo'][1].astype(float)}; ERR=[0.,'']; I3=np.eye(3)
ANCORA=ar(0,-2.7,0)                                                                  # meio dos quatro pes: pivo do giro
def pose(c):
    """c: corpo=(x,y,z), giro=graus do bicho inteiro no pivo, rot={osso:(rx,ry,rz)}, pes={pata:(dx,dy,dz,ponta,yaw,dedo)} (dx,yaw espelhados) ou pabs={pata:(x,y,z,ponta,yaw,dedo)}, olho 0..1, fora, segue. -> X[b]=(R,t)"""
    X={}; R_=c.get('rot',{}); g=c.get('giro',0.); G=Rz(g); cp=np.array(c.get('corpo',(0,0,0)),float); X['Raiz']=(I3,np.zeros(3))
    for b in OS[1:]:
        if b in DONO: continue
        Rp,tp=X[PAI[b]]; r=rot(R_[b]) if b in R_ else I3; h=Rp@HD[b]+tp
        if b=='Pelve': h=ANCORA+G@(HD[b]+cp-ANCORA); r=G@r
        if b in EIXOP and c.get('olho',0): r=r@Rv(EIXOP[b],58*c['olho'])
        if b.startswith('Crista'): h=h+Rp@ar(0,0,c.get('ergue',0.))
        q=Rp@r; X[b]=(q,h-q@HD[b])
    for k,(u,l,p,d) in PATA.items():
        q=LEG[k]; Rp,tp=X[PAI[u]]; S=Rp@q['S']+tp; s=1 if k[1]=='E' else -1
        if k in c.get('pabs',{}): x,y,z,pit,yw,ded=c['pabs'][k]; bola=ar(x,y,z)
        else:
            dx,dy,dz,pit,yaw,ded=(tuple(c.get('pes',{}).get(k,()))+(0,)*6)[:6]; yw=yaw*s; bola=q['B']+ar(dx*s,dy,dz)
            if c.get('segue'): h_=Rp@ar(0,-1,0); hd=np.degrees(np.arctan2(h_[0],-h_[1])); sg=c['segue']; yw+=hd*sg; b_=Rp@(q['B']+ar(dx*s,dy,0))+tp; bola[:2]+=(b_-bola)[:2]*sg
        Rf=Rz(yw)@Rx(pit); N=bola+Rf@(q['N']-q['B']); v=N-S; Dd=np.linalg.norm(v); L1,L2=q['L1'],q['L2']; Dm=min(max(Dd,abs(L1-L2)+.05,1.15),(L1+L2)*.997)
        if abs(Dd-Dm)>ERR[0]: ERR[0]=abs(Dd-Dm); ERR[1]=k+('longe' if Dd>Dm else 'perto')
        dr=un(v); N=S+dr*Dm; pol=Rp@q['pol']; fo=c.get('fora',0); pol=pol*(1-fo)+un(ar(s,.25 if k[0]=='F' else -.25,.55)@Rp.T)*fo; pol=un(pol-dr*(pol@dr)); a=(L1*L1-L2*L2+Dm*Dm)/(2*Dm); K=S+dr*a+pol*np.sqrt(max(L1*L1-a*a,0)); n=un(np.cross(dr,pol)); d1,d2=un(q['K']-q['S']),un(q['N']-q['K'])
        for b,r,h in((u,tri(un(K-S),n)@tri(d1,q['n']).T,S),(l,tri(un(N-K),n)@tri(d2,q['n']).T,K),(p,Rf,N)): X[b]=(r,h-r@HD[b])
        h=X[p][0]@HD[d]+X[p][1]; r=Rz(yw)@Rx(ded); X[d]=(r,h-r@HD[d])
    return X
def pele(X,sel=None):
    V=VV if sel is None else VV[sel]; W=WW if sel is None else WW[sel]; r=np.zeros_like(V)
    for b,i in IX.items():
        w=W[:,i]; m=w>0
        if m.any(): r[m]+=w[m,None]*(V[m]@X[b][0].T+X[b][1])
    return r
SOLA={k:np.where((WW[:NP,[IX[v[2]],IX[v[3]]]].sum(1)>.5)&(VV[:NP,2]<.6))[0] for k,v in PATA.items()}; Z0={k:VV[SOLA[k],2].min() for k in PATA}
def quat(m):
    t=np.trace(m)
    if t>0: s=np.sqrt(t+1)*2; q=[(m[2,1]-m[1,2])/s,(m[0,2]-m[2,0])/s,(m[1,0]-m[0,1])/s,.25*s]
    else:
        i=int(np.argmax(np.diag(m))); j,k=(i+1)%3,(i+2)%3; s=np.sqrt(max(1e-12,m[i,i]-m[j,j]-m[k,k]+1))*2; q=[0,0,0,0]; q[i]=.25*s; q[3]=(m[k,j]-m[j,k])/s; q[j]=(m[j,i]+m[i,j])/s; q[k]=(m[k,i]+m[i,k])/s
    return np.array(q)
def base_osso(X):
    o={}
    for b,i in IX.items():
        R1,t1=X[b]; p=PAI[b]
        if p: Rp,tp=X[p]; R2=Rp.T@R1; t2=Rp.T@(t1-tp)
        else: R2,t2=R1,t1
        Rr,tr=RM[i][:3,:3],RM[i][:3,3]; o[b]=(quat(Rr.T@R2@Rr),Rr.T@(R2@tr+t2-tr))
    return o
# cavaleiro sentado, preso na Coluna1 (meia largura, y0,y1,z0,z1)
CAV=[(.9,-1.0,.05,6.3,10.0),(2.3,-1.7,-.1,5.2,7.0)]
CRI=np.arange(NB,len(VV)); LONGE=np.where((WW[:,[IX[x] for x in ('Coluna1','Coluna2','Pelve','Raiz')]].sum(1)<.35))[0]; REL={}
def folga(X):
    R,t=X['Coluna1']; f=9.; pior=''
    q=(pele(X,LONGE)-t)@R; w=WW[LONGE].argmax(1)
    for hx,y0,y1,z0,z1 in CAV:
        d=np.sqrt(np.maximum(abs(q[:,0])-hx,0)**2+np.maximum(np.maximum(y0-q[:,1],q[:,1]-y1),0)**2+np.maximum(np.maximum(z0-q[:,2],q[:,2]-z1),0)**2); i=int(d.argmin())
        if d[i]<f: f=float(d[i]); pior=OS[w[i]]
    return f,pior
CORPOB=[IX[b] for b in OS if b not in DONO]; CENTRO=np.where((WW[:NP,[IX[x] for x in('Coluna1','Coluna2','Pelve','Peito')]].sum(1)>.6))[0]
GTR=np.where(WW[:NP,[IX[x] for x in('Pelve','Coluna1','Coluna2','Peito')]].sum(1)>.55)[0]; GCA=np.where(WW[:NP,[IX[x] for x in('Pescoco1','Pescoco2','Cabeca','Mandibula')]].sum(1)>.55)[0]; GRA={i:np.where(WW[:NP,IX['Cauda%d'%i]]>.5)[0] for i in range(1,9)}
def grava(nome,dur,loop,fn,ev=None,vel=0.,apoio=None,chao=None,solto=False,nota=None):
    """apoio(k,t)->True se a sola encosta; chao(t,p)=velocidade do chao na raiz (mede escorregao); solto=True nao acerta altura (agua, parede)"""
    n=int(round(dur*FPS)); Q=n if loop else n+1; ERR[0]=0.; OSS={b:[] for b in OS if b!='Raiz'}; ant={}; mn=9; onde=''; fc=(9.,''); esc=0.; pv={}; alt=[]; pontos={}
    for f in range(Q):
        t=f/FPS; c=fn(t); c=dict(c); X=pose(c)
        if not solto:
            for _ in range(3):
                for k in PATA:
                    z=pele(X,SOLA[k])[:,2].min(); ap=apoio(k,t) if apoio else True
                    if k in c.get('pabs',{}): p=list(c['pabs'][k]); cam='pabs'
                    else: p=list((tuple(c.get('pes',{}).get(k,()))+(0,)*6)[:6]); cam='pes'
                    if ap: p[2]-=z-0.
                    elif z<.03: p[2]+=.03-z
                    c[cam]=dict(c.get(cam,{})); c[cam][k]=tuple(p)
                X=pose(c)
            for _ in range(9):                                                      # tronco, cabeca e cauda nao entram no chao
                mexeu=False; zt=pele(X,GTR)[:,2].min()
                if zt<.0: q=c.get('corpo',(0,0,0)); c['corpo']=(q[0],q[1],q[2]-zt+.01); X=pose(c); mexeu=True
                zc=pele(X,GCA)[:,2].min()
                fc_=.13 if nome in('Comer','Beber','Morte','Morto') else .02                  # folga: a cabeca do filhote e maior
                if zc<fc_: r=c['rot']=dict(c.get('rot',{})); g_=np.degrees((fc_+.01-zc)/4.2); [r.__setitem__(b_,(r.get(b_,(0,0,0))[0]-g_*f_,*r.get(b_,(0,0,0))[1:])) for b_,f_ in(('Pescoco1',.6),('Pescoco2',.4))]; X=pose(c); mexeu=True
                for i_ in range(1,9):
                    zq=pele(X,GRA[i_])[:,2].min()
                    if zq<.02:
                        r=c['rot']=dict(c.get('rot',{})); b_='Cauda%d'%i_; o_=r.get(b_,(0,0,0)); g_=np.degrees((.03-zq)/1.3); r[b_]=(o_[0]+g_,*o_[1:])
                        if i_<8: b2='Cauda%d'%(i_+1); o_=r.get(b2,(0,0,0)); r[b2]=(o_[0]-g_*.97,*o_[1:])     # so este gomo sobe; o resto continua deitado
                        X=pose(c); mexeu=True
                if not mexeu: break
        v=pele(X); 
        if f%2==0 or not loop:
            q=folga(X); fc=min(fc,q,key=lambda a:a[0])
        z=v[:,2]; i=int(z.argmin()); 
        if z[i]<mn: mn=float(z[i]); onde='%s t%.2f'%(OS[int(WW[i].argmax())],t)
        alt.append(float(z.max()))
        for k in PATA:
            ap=apoio(k,t) if apoio else True; pt=X[PATA[k][3]][0]@HD[PATA[k][3]]+X[PATA[k][3]][1]
            if ap and pv.get(k) is not None: vv=(pt-pv[k])*FPS; g=np.array(chao(t,pt) if chao else (0,0)); esc=max(esc,float(np.hypot(*(vv[:2]-g))))
            pv[k]=pt if ap else None
        o=base_osso(X)
        for b,(q,tr) in o.items():
            if b=='Raiz': continue
            if b in ant and ant[b]@q<0: q=-q
            ant[b]=q; OSS[b]+=[round(float(x),6) for x in (*q,*tr)]
        for e,te in (ev or {}).items():
            if abs(te-t)<.5/FPS:
                hb=X['Cabeca'][0]@ar(0,-10.75,3.45)+X['Cabeca'][1]; cb=X['Cauda8'][0]@ar(0,10.9,4.4)+X['Cauda8'][1]; pontos[e]=dict(boca=[round(float(x),2) for x in (hb[0],hb[2],-hb[1])],cauda=[round(float(x),2) for x in (cb[0],cb[2],-cb[1])])
    json.dump(dict(nome='Lagarto_'+nome,fps=FPS,loop=loop,duracao=n/FPS,quadros=Q,velocidade=round(float(vel),2),ossos=OSS,sincronizacao=dict(eventos=ev or {})),open(AQ+'/anim/json/%s.json'%nome,'w'))
    REL[nome]=dict(dur=round(n/FPS,3),loop=loop,vel=round(float(vel),2),min_z=round(mn,3),onde=onde,altura_max=round(max(alt),2),erro_ik=round(float(ERR[0]),3),ik=ERR[1] if ERR[0]>.01 else '',escorrega=round(esc,2),folga_cav=round(fc[0],2),pior=fc[1],pontos=pontos,**(nota or {})); r=REL[nome]
    print('%-15s %.2fs %s v%.1f chao %.2f (%s) IK %.2f %s escorr %.1f cav %.2f %s %s'%(nome,n/FPS,'L' if loop else '-',vel,mn,onde,ERR[0],r['ik'],esc,fc[0],fc[1],json.dumps(pontos) if pontos else ''),flush=True); return r
