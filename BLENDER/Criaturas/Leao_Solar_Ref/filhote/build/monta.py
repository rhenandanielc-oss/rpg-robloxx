"""junta tudo: corte da boca, bolsa da boca, lingua, dentes, palpebras, pesos -> tmp/corpo.npz e export/Leao_Bebe2.glb"""
import sys; sys.path.insert(0,'build'); from esq import *; import json,os
V,T,P,s=novo(); nm,pai,bind,rest,loc,BW,(j0,B0,v0,t0)=esqueleto(); ix={n:k for k,n in enumerate(nm)}; z=np.load('tmp/in.npz',allow_pickle=True); Wc=np.load('tmp/w.npz')['W'][z['inv']]; W=np.zeros((len(P),len(nm)))
for c,b in enumerate(z['B']): W[:,ix[b[0]]]=Wc[:,c]
W/=np.maximum(W.sum(1,keepdims=True),1e-9); N=V['NORMAL'].astype(float); U=V['TEXCOORD_0'].astype(float)
CAB=np.array(J['Cabeca']); u=(P-CAB)@np.array([0,.45,.89]); h=np.maximum(su(u,-.9,.9)*(P[:,1]>8.2),su(P[:,2],7.9,8.8)); h*=(P[:,1]>5.8)
W*=(1-h)[:,None]; W[:,ix['Cabeca']]+=h
for l,sg in(('D',1),('E',-1)): o=su(P[:,0]*sg,1.75,2.25)*su(P[:,1],10.2,10.9)*(P[:,2]>7); W*=(1-o)[:,None]; W[:,ix['Orelha_'+l]]+=o
# --- linha da boca: altura do labio em funcao de z e x
ZC=9.50; GJ=.66
def linha(p):
    x,zz=np.abs(p[:,0]),p[:,2]; lado=np.interp(zz,[8.6,9.2,9.47,9.7,9.9,10.2,10.7],[8.50,8.36,8.24,8.14,8.05,7.97,7.95]); return lado+.17*(1-su(x,.03,.42))*su(zz,10.2,10.5)
f=P[:,1]-linha(P); f[np.abs(f)<1e-4]=1e-4; frente=P[T].mean(1); reg=(P[T][:,:,2].min(1)>ZC-.25)&(frente[:,2]>ZC)&(np.abs(f[T]).max(1)<1.2)
sg=f[T]>0; corta=reg&(sg.any(1)&~sg.all(1)); print('triangulos cortados',corta.sum())
VP=[P];VN=[N];VU=[U];VW=[W]; nv=len(P); cache={}; TT=[t for t in T[~corta]]; bord=[]
def corte(a,b,cima):
    global nv
    k=(min(a,b),max(a,b),cima)
    if k in cache: return cache[k]
    a,b=k[:2]; q=f[a]/(f[a]-f[b])
    for L,A in((VP,P),(VN,N),(VU,U),(VW,W)): L.append((A[a]*(1-q)+A[b]*q)[None])
    cache[k]=nv; nv+=1; return cache[k]
for t in T[corta]:
    c=f[t]>0; i=[k for k in range(3) if c[k]!=c[(k+1)%3] and c[k]!=c[(k+2)%3]][0]; a,b,d=t[i],t[(i+1)%3],t[(i+2)%3]; ca=bool(f[a]>0); A1,A2=corte(a,b,ca),corte(a,d,ca); B1,B2=corte(a,b,not ca),corte(a,d,not ca); TT+=[[a,A1,A2],[B1,b,d],[B1,d,B2]]; bord.append((A1,A2) if ca else (B2,B1))   # ordem do contorno de cima
cima={}                                                                             # lado de cada vertice novo
for (a,b,c),k in cache.items(): cima[k]=c
P1,N1,U1,W1=[np.concatenate(L) for L in(VP,VN,VU,VW)]; T1=np.array(TT)
# --- peso da mandibula
fl=P1[:,1]-linha(P1); novos=np.array(sorted(cima)); baixo=fl<0; baixo[novos]=[not cima[k] for k in novos]
t1=su(P1[:,2],ZC,ZC+.40); r=P1-np.array(J['Mandibula']); ang=np.degrees(np.arctan2(-r[:,1],np.maximum(r[:,2],1e-3))); t2=su(ang,28,62)*su(P1[:,2],8.35,9.0)*(P1[:,1]>6.5)*(ang<120)
m=np.where(baixo&(P1[:,1]>6.3)&(P1[:,2]>8.2),1-(1-t1)*(1-t2),0); m*=(np.abs(P1[:,0])<2.2)*GJ; hw=W1[:,ix['Cabeca']].copy(); W1[:,ix['Cabeca']]-=hw*m; W1[:,ix['Mandibula']]+=hw*m
# o labio de baixo fica por dentro do de cima: recolhe a beirada para a largura do queixo (escondida com a boca fechada)
def recolhe(p,fl,k): 
    g=(1-su(-fl,.0,.34))*su(p[:,2],ZC-.02,ZC+.3)*k; p=p.copy(); p[:,0]*=1-(.19+.15*su(p[:,2],9.75,10.15))*g; p[:,2]-=.17*g*su(p[:,2],10.0,10.5); p[:,1]+=.07*g; return p
P1o=P1.copy(); P1=np.where((baixo&(P1[:,1]>6.3)&(P1[:,2]>ZC-.05))[:,None],recolhe(P1,fl,1.),P1)
# --- contorno em ordem, de um canto ao outro (por posicao)
key=lambda k:tuple(P1o[k].round(3)); seg={}
for a,b in bord:
    if key(a)!=key(b): seg.setdefault(key(a),set()).add(key(b)); seg.setdefault(key(b),set()).add(key(a))
pon=[k for k,v in seg.items() if len(v)==1]; print('pontas',[np.round(p,2).tolist() for p in pon],'nos',len(seg),'graus',sorted({len(v) for v in seg.values()}))
ini=max(pon,key=lambda p:p[0]); C=[ini]; ant=None
while True:
    nx=[q for q in seg[C[-1]] if q!=ant and q not in C]
    if not nx: break
    ant=C[-1]; C.append(nx[0])
C=np.array(C); print('contorno',len(C),C[0].round(2),C[-1].round(2))
wm=su(C[:,2],ZC,ZC+.40)*GJ
XP=[P1];XN=[N1];XU=[U1];XW=[W1];XT=[T1]
def junta(p,n,uv,w,t): 
    b=sum(len(x) for x in XP); XP.append(p);XN.append(n);XU.append(np.broadcast_to(uv,(len(p),2)) if np.ndim(uv)==1 else uv);XW.append(w);XT.append(np.array(t)+b)
def nrm(p,t): 
    n=np.zeros_like(p); F=np.cross(p[t[:,1]]-p[t[:,0]],p[t[:,2]]-p[t[:,0]]); [np.add.at(n,t[:,i],F) for i in range(3)]; return n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9)
PAT={'boca':(4,595,40),'lingua':(0,0,0),'dente':(0,0,0),'pele':(0,0,0)}
im=Image.new('L',(1024,1024)); d=ImageDraw.Draw(im); uvp=U*1024
for a in T: d.polygon([tuple(uvp[i]) for i in a],fill=255,outline=255)
from PIL import ImageFilter; occ=np.asarray(im.filter(ImageFilter.MaxFilter(7)))>0; occ=occ.copy()
for n,S in(('boca',40),('pele',40),('lingua',24),('dente',18)):
    c=np.cumsum(np.cumsum(np.pad(occ,((1,0),(1,0))).astype(int),0),1); q=c[S:,S:]-c[:-S,S:]-c[S:,:-S]+c[:-S,:-S]; w=np.argwhere(q==0); assert len(w),n; y,x=w[0]; PAT[n]=(int(x),int(y),S); occ[max(0,y-3):y+S+3,max(0,x-3):x+S+3]=True
print('manchas',PAT); cen=lambda n:np.array([(PAT[n][0]+PAT[n][2]/2)/1024,(PAT[n][1]+PAT[n][2]/2)/1024])
um=lambda n,k,w=1.:(lambda o:(o.__setitem__((slice(None),ix[n]),w),o)[1])(np.zeros((k,len(nm))))
fim=np.array([0,8.25,9.05]); K=len(C)
for up in(1,0):                                                                     # ceu da boca e assoalho
    C_=C; C0=C if up else recolhe(C,np.zeros(K),1.)
    q=[];w=[]; R_=[0,.12,.35,.6,.82,1]
    for r_ in R_:
        p=C0*(1-r_)+fim*r_; g=np.sin(np.pi*min(1,r_*1.15))**.8 if 0<r_<.87 else 0; p=p.copy(); p[:,1]+=(.20 if up else -.24)*g*su(C[:,2],ZC,ZC+.5)*(1 if r_ else 0)-(0 if up else 0); q.append(p); ww=np.zeros((K,len(nm))); mm=wm*(1-su(np.array(r_),.55,1.)) if not up else np.zeros(K); ww[:,ix['Mandibula']]=mm; ww[:,ix['Cabeca']]=1-mm; w.append(ww)
    q=np.concatenate(q); t=[]
    for a in range(len(R_)-1):
        for i in range(K-1): A,B_,D,E_=a*K+i,a*K+i+1,(a+1)*K+i,(a+1)*K+i+1; t+=[[A,B_,D],[B_,E_,D]]
    t=np.array(t); n=nrm(q,t); 
    if (n[K*2:K*3,1].mean()>0)==bool(up): t=t[:,::-1]; n=-n                           # ceu olha para baixo, assoalho para cima
    rr=np.repeat(R_,K); uv=np.stack([(PAT['boca'][0]+4+32*np.tile(np.linspace(0,1,K),len(R_)))/1024,(PAT['boca'][1]+3+34*rr)/1024],1); junta(q,n,uv,np.concatenate(w),t)
def bola(c,r,a=8,b=6):
    q=[];t=[]
    for i in range(b+1):
        for k in range(a): th,ph=np.pi*i/b,2*np.pi*k/a; q.append([c[0]+r[0]*np.sin(th)*np.cos(ph),c[1]+r[1]*np.sin(th)*np.sin(ph),c[2]+r[2]*np.cos(th)])
    for i in range(b):
        for k in range(a): A,B_=i*a+k,i*a+(k+1)%a; t+=[[A,A+a,B_],[B_,A+a,B_+a]]
    q=np.array(q);t=np.array(t); n=nrm(q,t); 
    if ((q-c)*n).sum()<0: t=t[:,::-1];n=-n
    return q,n,t
frente_z=C[:,2].max(); q,n,t=bola(np.array([0,7.93,frente_z-.80]),(.25,.055,.44)); w=um('Lingua1',len(q)); k=su(q[:,2],frente_z-.75,frente_z-.4); w[:,ix['Lingua1']]=1-k; w[:,ix['Lingua2']]=k; w=w*GJ+um('Cabeca',len(q),1-GJ); junta(q,n,cen('lingua'),w,t)
def dente(p,al,r,osso):                                                             # conezinho
    a=6; an=np.arange(a)/a*2*np.pi; q=np.concatenate([np.c_[p[0]+r*np.cos(an),np.full(a,p[1]),p[2]+r*np.sin(an)],[[p[0],p[1]+al,p[2]]]]); t=np.array([[i,(i+1)%a,a] for i in range(a)]); n=nrm(q,t)
    if ((q-q.mean(0))*n).sum()<0: t=t[:,::-1];n=-n
    w=um(osso,len(q)); w=w if osso=='Cabeca' else w*GJ+um('Cabeca',len(q),1-GJ); junta(q,n,cen('dente'),w,t)
def noc(x): i=np.argmin(np.abs(C[:,0]-x)+(C[:,2]<frente_z-.6)*9); return C[i]
for x in(-.33,.33): b=noc(x); dente(b*[.80,1,1]+[0,.12,-.30],-.17,.045,'Cabeca'); b=noc(x*.8); dente(b*[.55,1,1]+[0,-.10,-.24],.17,.04,'Mandibula')
for x in(-.18,-.09,0,.09,.18): b=noc(x); dente(np.array([x*.9,b[1]+.05,b[2]-.20]),-.09,.036,'Cabeca'); dente(np.array([x*.62,b[1]-.09,b[2]-.22]),.085,.03,'Mandibula')
# --- palpebras: copia da pele em volta do olho, guardada dentro da cabeca; o osso gira 30 graus e ela cobre o olho
def Rx(a): a=np.radians(a); return np.array([[1,0,0],[0,np.cos(a),-np.sin(a)],[0,np.sin(a),np.cos(a)]])
OLHO={'D':np.array([.92,9.93]),'E':np.array([-.93,9.93])}
_f=P[(N[:,2]>.1)&(P[:,2]>8.6)&(P[:,1]>9)&(P[:,1]<11.5)]
def zs(xy,s=.09): d=((_f[None,:,:2]-xy[:,None])**2).sum(2); w=np.exp(-d/s**2)+1e-12; return (w*_f[:,2]).sum(1)/w.sum(1)
def I3(): return np.eye(3)
# a palpebra desenrola: a fileira de cima fica presa embaixo da sobrancelha (Cabeca) e as outras descem cada vez mais com o osso
for l,o in OLHO.items():
    a,b=13,9; q=[]; g=[]; pes=[]
    for i in range(b):
        v=i/(b-1)
        for k in range(a): x=k/(a-1)*2-1; h=.33*(1-.55*x*x); xy=np.array([o[0]+.44*x,o[1]+h-2*h*v]); q.append([*xy,0]); g.append([x,-v]); pes.append(v)
    q=np.array(q); g=np.array(g); pes=np.array(pes); q[:,2]=zs(q[:,:2])+np.interp(pes,[0,.17,.34,1],[-.02,.08,.11,.10])-.10*np.abs(g[:,0])**4
    t=[]
    for i in range(b-1):
        for k in range(a-1): A=i*a+k; t+=[[A,A+a,A+1],[A+1,A+a,A+a+1]]
    t=np.array(t); n=nrm(q,t)
    if n[:,2].mean()<0: t=t[:,::-1]; n=-n
    Q=np.array(J['Palpebra_'+l]); q0=np.array([np.linalg.solve(I3()+w_*(Rx(29)-I3()),p-Q)+Q for p,w_ in zip(q,pes)]); W_=um('Palpebra_'+l,len(q))*pes[:,None]+um('Cabeca',len(q))*(1-pes[:,None])
    uv=np.stack([(PAT['pele'][0]+3+34*(g[:,0]+1)/2)/1024,(PAT['pele'][1]+3+34*(-g[:,1]))/1024],1); junta(q0,n,uv,W_,t); np.save('tmp/olho_%s.npy'%l,q)
P2,N2,U2,W2,T2=[np.concatenate(L) for L in(XP,XN,XU,XW,XT)]; o=np.argsort(-W2,1)[:,:4]; w=np.take_along_axis(W2,o,1); w[w<.004]=0; w/=w.sum(1,keepdims=True); W4=np.zeros_like(W2); np.put_along_axis(W4,o,w,1); N2/=np.maximum(np.linalg.norm(N2,axis=1,keepdims=True),1e-9); print('verts',len(P2),'tris',len(T2))
np.savez('tmp/corpo.npz',P=P2,N=N2,U=U2,W=W4,T=T2,ob=len(P),pat=json.dumps(PAT)); json.dump(dict(nomes=nm,local={n:[*(L[:3,3].round(5).tolist())] for n,L in zip(nm,loc)}),open('tmp/descanso.json','w'))
