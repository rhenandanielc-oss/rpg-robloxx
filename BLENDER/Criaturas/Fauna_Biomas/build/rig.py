"""Esqueleto e pesos. blender -b low/x.blend -P build/rig.py -- nome  -> rig/x.blend (Corpo + Rig, primeiro osso Raiz)"""
import bpy, sys, os, math, numpy as np
from mathutils import Vector as V
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); sys.path.insert(0,R+'/build'); import esq
from pernas import pes
nome=sys.argv[-1]; sc=bpy.context.scene; C=bpy.data.objects['Corpo']; me=C.data; n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); H=co[:,2].max()
ed=np.empty(len(me.edges)*2,int); me.edges.foreach_get('vertices',ed); ed=ed.reshape(-1,2)
su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1))
E=[]; J={}
def osso(b,p,h,t): E.append((b,p,tuple(map(float,h)),tuple(map(float,t))))
def centro(f,z,extra=0):
    c=f.mean(0); q=c[:2].copy(); r=max(np.ptp(f[:,0]),np.ptp(f[:,1]))*.7
    for h in np.arange(.03*H,z+.001,.02*H):
        s=co[(abs(co[:,2]-h)<.03*H)&(np.linalg.norm(co[:,:2]-q,axis=1)<r)]
        if len(s)>=3: q=(s[:,:2].min(0)+s[:,:2].max(0))/2
    return np.array([q[0],q[1],z])
def montar(nodef=('Raiz',),conect=None):
    ad=bpy.data.armatures.new('Rig'); A=bpy.data.objects.new('Rig',ad); sc.collection.objects.link(A); [o.select_set(False) for o in sc.objects]; bpy.context.view_layer.objects.active=A; A.select_set(True); bpy.ops.object.mode_set(mode='EDIT')
    for b_,p,h,t in E:
        b=ad.edit_bones.new(b_); b.head=h; b.tail=t; b.roll=0
        if p: b.parent=ad.edit_bones[p]
        b.use_deform=not b_.startswith(nodef); zl=V((0,0,1)) if abs((b.tail-b.head).normalized().z)<.9 else V((0,-1,0)); b.align_roll(zl)
    bpy.ops.object.mode_set(mode='OBJECT'); return A
def calor(A):
    from mathutils import Matrix as M
    for ke in (1,40/H,10/H,100/H,4/H,20/H):                                              # o calor do Blender falha em algumas escalas: tenta outras
        C.vertex_groups.clear(); [C.modifiers.remove(m) for m in list(C.modifiers)]; C.parent=None
        me.transform(M.Scale(ke,4)); A.data.transform(M.Scale(ke,4)); [o.select_set(False) for o in sc.objects]; C.select_set(True); A.select_set(True); bpy.context.view_layer.objects.active=A; bpy.ops.object.parent_set(type='ARMATURE_AUTO')
        A.data.transform(M.Scale(1/ke,4)); me.vertices.foreach_set('co',co.astype('f').ravel()); me.update()
        W=np.zeros((n,len(E))); nm=[g.name for g in C.vertex_groups]
        for v in me.vertices:
            for g in v.groups: W[v.index,ix[nm[g.group]]]=g.weight
        if (W.sum(1)<.01).mean()<.06: break
    z=W.sum(1)<.01; print('sem peso (calor)',z.sum())
    if z.any(): de=[i for i,e in enumerate(E) if A.data.bones[e[0]].use_deform]; q=1/np.maximum(dist(de)[z],.01*H)**6; W[np.ix_(z,de)]=q/q.sum(1,keepdims=True)
    return W/np.maximum(W.sum(1,keepdims=True),1e-9)
def dist(de):
    D=np.zeros((n,len(de)))
    for k,i in enumerate(de): a,b=np.array(E[i][2]),np.array(E[i][3]); d=b-a; u=np.clip(((co-a)@d)/(d@d),0,1); D[:,k]=np.linalg.norm(co-(a+u[:,None]*d),axis=1)
    return D
def suave(W,m,vezes=3):
    for _ in range(vezes):
        a=W.copy(); q=np.ones(n); np.add.at(a,ed[:,0],W[ed[:,1]]); np.add.at(a,ed[:,1],W[ed[:,0]]); np.add.at(q,ed[:,0],1); np.add.at(q,ed[:,1],1); W=W*(1-m[:,None])+a/q[:,None]*m[:,None]
    return W
def passa(W,de,para,k):
    for d in ([de] if isinstance(de,str) else de):
        if d in ix: q=W[:,ix[d]]*k; W[:,ix[d]]-=q; W[:,ix[para]]+=q
def tudo_para(W,para,k): W*=(1-k)[:,None]; W[:,ix[para]]+=k
def grava(W,A):
    W=np.clip(W,0,None); W/=np.maximum(W.sum(1,keepdims=True),1e-9); C.vertex_groups.clear(); s=np.argsort(-W,1)[:,:4]; M=np.zeros_like(W); np.put_along_axis(M,s,np.take_along_axis(W,s,1),1); M[M<.004]=0; M/=np.maximum(M.sum(1,keepdims=True),1e-9)
    for b,i in ix.items():
        g=C.vertex_groups.new(name=b)
        for v in np.flatnonzero(M[:,i]): g.add([int(v)],float(M[v,i]),'REPLACE')
    for b in A.data.bones: b.use_deform=b.name!='Raiz'
    if not any(m.type=='ARMATURE' for m in C.modifiers): m=C.modifiers.new('Rig','ARMATURE'); m.object=A
    C.parent=A; print('ossos',len(E),'verts',n); bpy.ops.wm.save_as_mainfile(filepath=f'{R}/rig/{nome}.blend',compress=True); print('OK',nome)
def perna(f,sp,l,pre,pai,s):
    """l: E/D; pre: nomes dos 4 ossos"""
    y0,y1=f[:,1].min(),f[:,1].max(); xc=(f[:,0].min()+f[:,0].max())/2; S=V((sp['S'][0]*s,sp['S'][1],sp['S'][2]))
    k=sp['K']; K=V(centro(f,k[1]))+V((0,k[2],0)) if k[0]=='c' else V((k[0]*s,k[1],k[2])); N=V(centro(f,sp['N']))+V((0,sp.get('dn',0),0))
    B=V(centro(f,sp['B'])) if sp.get('casco') else V((xc,y0+(y1-y0)*sp['fb'],sp['B']))
    T=V((xc,y0,.35*sp['B'])); a,b,c,d=[p+l for p in pre]; osso(a,pai,S,K); osso(b,a,K,N); osso(c,b,N,B); osso(d,c,B,T); return S,K,N,B
def quad():
    q=esq.Q[nome]; t=q['tronco']; P=[V(p) if len(p)==3 else V((0,*p)) for p in t]; osso('Raiz',None,(0,0,0),(0,-.4*H,0)); ant='Raiz'
    for i,b in enumerate(('Pelve','Coluna1','Coluna2','Peito','Pescoco1','Pescoco2','Cabeca')): osso(b,ant,P[i],P[i+1]); ant=b
    ca=q['cauda']; ant='Pelve'
    for i in range(len(ca)-1): osso('Cauda%d'%(i+1),ant,ca[i],ca[i+1]); ant='Cauda%d'%(i+1)
    F=pes(co); assert len(F)==4,len(F)
    for f in F:
        c=f.mean(0); s=1 if c[0]>0 else -1; l='E' if s>0 else 'D'
        if c[1]<0: perna(f,q['F'],l,('Braco','Antebraco','Mao','Dedos'),'Peito',s)
        else: perna(f,q['T'],l,('Coxa','Canela','Pe','DedosPe'),'Pelve',s)
    nd=['Raiz']
    if 'orelha' in q:
        for s,l in ((1,'E'),(-1,'D')): a,b=q['orelha']; osso('Orelha'+l,'Cabeca',(a[0]*s,a[1],a[2]),(b[0]*s,b[1],b[2]))
        nd.append('Orelha')
    if q.get('espinho'):
        k=q['espinho']; ys=np.linspace(P[5].y+.1,P[0].y+.5,k+1)
        for i in range(k):
            ym=(ys[i]+ys[i+1])/2; pai=min((b for b in E if b[0] in('Pelve','Coluna1','Coluna2','Peito','Pescoco1')),key=lambda b:abs((b[2][1]+b[3][1])/2-ym))[0]; topo=co[(abs(co[:,1]-ym)<.2)&(abs(co[:,0])<.25),2].max(); osso('Espinho%d'%(i+1),pai,(0,ys[i],topo*.86),(0,ys[i]+.4,topo*.9))
        nd.append('Espinho')
    global ix; ix={e[0]:i for i,e in enumerate(E)}; A=montar(tuple(nd)); W=calor(A)
    esq_=[b for b in ix if b[-1] in 'ED' and b[:4] in('Brac','Ante','MaoE','MaoD','Dedo','Coxa','Cane','PeE','PeD')]
    fr=('Brac','Ante','MaoE','MaoD','DedosE','DedosD')
    for b in esq_:
        s=1 if b[-1]=='E' else -1; W[co[:,0]*s<-.02*H,ix[b]]=0
        ff=b.startswith(('Brac','Ante','Mao')) or b in('DedosE','DedosD'); ym=(E[ix['BracoE']][2][1]+E[ix['CoxaE']][2][1])/2
        W[(co[:,1]>ym) if ff else (co[:,1]<ym),ix[b]]=0
    W/=np.maximum(W.sum(1,keepdims=True),1e-9)
    # cabeca rigida
    a,b=np.array(E[ix['Cabeca']][2]),np.array(E[ix['Cabeca']][3]); d=(b-a)/np.linalg.norm(b-a); L=np.linalg.norm(b-a); h=(co-a)@d; k=su((h+.10*L)/(.28*L)); k*=(co[:,1]<E[ix['Peito']][2][1])*(np.linalg.norm(co-a-h[:,None]*d,axis=1)<q.get('raio',.62)*L)
    if 'orelha' in q: k=np.maximum(k,su((co[:,2]-(q['orelha'][0][2]-.04*H))/(.05*H))*(co[:,1]<q['orelha'][0][1]+.12*H))
    if 'chifre' in q: k=np.maximum(k,su((co[:,2]-q['chifre']+.03*H)/(.03*H)))
    tudo_para(W,'Cabeca',k); W=suave(W,1-k*.9,3)
    if 'casca' in q:                                                                    # carapaca so segue o tronco
        kc=su((co[:,2]-q['casca'][0])/q['casca'][1]); tk=[ix[b] for b in ('Pelve','Coluna1','Coluna2','Peito')]; lm=[ix[b] for b in esq_]; tira=W[:,lm]*kc[:,None]; W[:,lm]-=tira; dt=1/np.maximum(dist(tk),.05)**4; W[:,tk]+=dt/dt.sum(1,keepdims=True)*tira.sum(1,keepdims=True); W=suave(W,1-k*.9,1)
    # do tornozelo para baixo: nada do corpo; pe rigido
    for b in ('Braco','Antebraco','Mao','Dedos','Coxa','Canela','Pe','DedosPe'): pass
    for l in 'ED':
        for u,m,p,dd in (('Braco','Antebraco','Mao','Dedos'),('Coxa','Canela','Pe','DedosPe')):
            Nz=E[ix[p+l]][2][2]; Bz=E[ix[dd+l]][2][2]; s=1 if l=='E' else -1; By=E[ix[dd+l]][2][1]; Ty=E[ix[dd+l]][3][1]; da=co[:,0]*s>0; pt=da&(np.hypot(co[:,1]-By,0)<.6*H)&((co[:,1]<0)==(u=='Braco'))
            kz=su((Nz-co[:,2])/(.35*Nz)+.35)*pt; tot=np.zeros(n)
            for b in ix:
                if b not in (p+l,dd+l): q_=W[:,ix[b]]*kz; W[:,ix[b]]-=q_; tot+=q_
            W[:,ix[p+l]]+=tot
            casco=esq.Q[nome]['F' if u=='Braco' else 'T'].get('casco')
            ks=(su((Bz*1.25-co[:,2])/(.5*Bz)) if casco else su((By+.12*(By-Ty)-co[:,1])/(.3*abs(By-Ty)+1e-6)))*pt*(co[:,2]<Nz)
            s_=W[:,ix[p+l]]+W[:,ix[dd+l]]; W[:,ix[dd+l]]=s_*ks; W[:,ix[p+l]]=s_*(1-ks)
    if 'orelha' in q:
        for l in 'ED':
            a,b=np.array(E[ix['Orelha'+l]][2]),np.array(E[ix['Orelha'+l]][3]); L=np.linalg.norm(b-a); d=(b-a)/L; r=co-a; h=r@d; lat=np.linalg.norm(r-h[:,None]*d,axis=1); s=1 if l=='E' else -1
            k=su((h+.05*L)/(.3*L))*(lat<.55*L)*(co[:,0]*s>0); passa(W,['Cabeca','Pescoco2','Pescoco1','Peito'],'Orelha'+l,k)
    if q.get('espinho'):
        sm=co.copy()
        for _ in range(25): a=sm.copy(); c=np.ones(n); np.add.at(a,ed[:,0],sm[ed[:,1]]); np.add.at(a,ed[:,1],sm[ed[:,0]]); np.add.at(c,ed[:,0],1); np.add.at(c,ed[:,1],1); sm=a/c[:,None]
        ex=np.linalg.norm(co-sm,axis=1); f=su((ex-.05)/.22)*(co[:,2]>.52*H)*(co[:,1]>E[ix['Pescoco2']][2][1]-.1)*(co[:,1]<2.6); print('espinhos',(f>.5).sum())
        ks=[ix['Espinho%d'%(i+1)] for i in range(q['espinho'])]; yb=np.array([E[i][2][1] for i in ks]); by=co[:,1]-.25; w=np.maximum(0,1-abs(by[:,None]-yb)/(yb[1]-yb[0])); w[by<=yb[0],0]=1; w[by>=yb[-1],-1]=1; w/=w.sum(1,keepdims=True); W*=(1-f)[:,None]; W[:,ks]+=w*f[:,None]
    grava(W,A)
def cadeia(B,frac=.42):
    """pesos ao longo de uma corrente de ossos (lista [(osso,a,b)] contigua): projecao no segmento mais perto, mistura suave nas juntas"""
    P=[np.array(b[1],float) for b in B]+[np.array(B[-1][2],float)]; cp=np.concatenate([[0],np.cumsum([np.linalg.norm(q-p) for p,q in zip(P,P[1:])])]); d0=np.full(n,1e9); s=np.zeros(n)
    for i,(p,q) in enumerate(zip(P,P[1:])):
        d=q-p; l=np.linalg.norm(d); u=(co-p)@d/(l*l); uc=np.clip(u,0,1); D=np.linalg.norm(co-(p+uc[:,None]*d),axis=1); m=D<d0; d0[m]=D[m]; s[m]=(cp[i]+uc*l)[m]
    w=np.zeros((n,len(B))); f=np.ones(n)
    for i in range(len(B)):
        if i+1<len(B): h=frac*min(cp[i+1]-cp[i],cp[i+2]-cp[i+1]); k=su((s-cp[i+1]+h)/(2*h))
        else: k=np.zeros(n)
        w[:,i]=f*(1-k); f=f*k
    return w
def ave():
    q=esq.AV[nome]; P=[V((0,*p)) for p in q['tronco']]; np_=len(P)-1; nb=['Pelve','Peito']+['Pescoco%d'%(i+1) for i in range(np_-3)]+['Cabeca']; osso('Raiz',None,(0,0,0),(0,-.3*H,0)); ant='Raiz'; cor=[]
    for i,b in enumerate(nb): osso(b,ant,P[i],P[i+1]); cor.append((b,P[i],P[i+1])); ant=b
    ca=[V((0,*p)) for p in q['cauda']]; ant='Pelve'; tr_=[]
    for i in range(len(ca)-1): b='Cauda%d'%(i+1); osso(b,ant,ca[i],ca[i+1]); tr_.append((b,ca[i],ca[i+1])); ant=b
    F=pes(co)
    F=np.concatenate(F); lado={s:F[F[:,0]*s>0] for s in (1,-1)}
    o,p_,x0,x1=q['asa'][:4]; cx=q['asa'][4] if len(q['asa'])>4 else None
    for s,l in ((1,'E'),(-1,'D')): osso('Asa'+l,'Peito',(o[0]*s,*o[1:]),(p_[0]*s,*p_[1:]))
    J={}
    for s,l in ((1,'E'),(-1,'D')):
        f=lado[s]; f=f[(f[:,1]>q['K'][1]-.35*H)&(f[:,1]<q.get('pe_y',q['K'][1]+.25*H))]; N=centro(f,q['N'])+np.array((0,q.get('dn',0),0)); b=centro(f,q['Bz'])
        if 'jt' in q: jt=q['jt'][l]; N=np.array((jt[0],jt[1],q['N'])); b=jt[2:]
        B=np.array((b[0],b[1],q['B'])); S=np.array(q['S'])*(s,1,1); K=np.array(q['K'])*(s,1,1); T=np.array((b[0],f[:,1].min(),.3*q['B'])); J[l]=(S,K,N,B,f)
        osso('Coxa'+l,'Pelve',S,K); osso('Canela'+l,'Coxa'+l,K,N); osso('Pe'+l,'Canela'+l,N,B); osso('DedosPe'+l,'Pe'+l,B,T); print('  perna',l,'N',N.round(2),'B',B.round(2),'pe y %.2f..%.2f'%(f[:,1].min(),f[:,1].max()))
    global ix; ix={e[0]:i for i,e in enumerate(E)}; A=montar(); W=np.zeros((n,len(E)))
    lig=[('_liga',ca[0],P[0])]; B=[(b,b_,a) for b,a,b_ in reversed(tr_)]+[('Pelve',ca[0],P[1])]+cor[1:]; w=cadeia(B)
    for k,b in enumerate(B): W[:,ix[b[0]]]+=w[:,k]
    if 'cab_z' in q: a,b=q['cab_z']; k=su((co[:,2]-a)/(b-a)); tudo_para(W,'Cabeca',k); passa(W,'Cabeca','Pescoco1',1-k)
    a_,b_=P[-2],P[-1]; Lc=(b_-a_).length; k=su((np.linalg.norm(co-np.array(a_),axis=1)*-1+.1*Lc)/Lc*0+(co[:,1]<a_.y-.12*Lc)*(co[:,2]>a_.z-.6*Lc)*1.0)
    if 'crista' in q: k2=(co[:,1]>q['crista'][0])&(co[:,2]>q['crista'][1]); tudo_para(W,'Cabeca',k2.astype(float))
    # asas fechadas: so a parte de fora, bem macio
    for s,l in ((1,'E'),(-1,'D')):
        k=su((co[:,0]*s-x0)/(x1-x0)); 
        if cx: k*=su((co[:,2]-cx[0])/.3)*su((cx[1]-co[:,2])/.4)*su((co[:,1]-cx[2])/.5)
        else: k*=su((o[2]+.08*H-co[:,2])/(.12*H))
        passa(W,['Pelve','Peito','Cauda1','Pescoco1'],'Asa'+l,.9*k)
    W=suave(W,np.ones(n)*(1 if 'crista' not in q else 1-k2*.9),4)
    # pernas: tudo abaixo da linha das penas e da perna; acima mistura com a Pelve
    for s,l in ((1,'E'),(-1,'D')):
        S,K,N,B_,f=J[l]; R_=q['r']; Dm=np.full(n,1e9)
        for a,b,ra,rb in ((K,N,R_[0],R_[1]),(N,B_,R_[1],R_[2])): d=b-a; u=np.clip((co-a)@d/(d@d),0,1); D=np.linalg.norm(co-(a+u[:,None]*d),axis=1)/(ra+(rb-ra)*u); Dm=np.minimum(Dm,D)
        m=1-su((Dm-1)/.35); pe=(co[:,2]<q['B']*1.9)&(co[:,0]*s>0)&(co[:,1]>f[:,1].min()-.02*H)&(co[:,1]<f[:,1].max()+.02*H); m=np.maximum(m,pe.astype(float))*(co[:,0]*s>0); m*=su((q['zp']+q['dz']-co[:,2])/q['dz'])
        kn=su((N[2]+R_[1]*.7-co[:,2])/(1.4*R_[1])); kd=su((q['B']*1.7-co[:,2])/(q['B']*1.1)); W*=(1-m)[:,None]; W[:,ix['Canela'+l]]+=m*(1-kn); W[:,ix['Pe'+l]]+=m*kn*(1-kd); W[:,ix['DedosPe'+l]]+=m*kn*kd
    perto=su((q['zp']+q['dz']-co[:,2])/q['dz'])*su((co[:,2]-q['zp']+.2*q['dz'])/(.4*q['dz'])); W=suave(W,perto,4)
    grava(W,A)
def voo():
    q=esq.VO[nome]; P=[V((0,*p)) for p in q['tronco']]; np_=len(P)-1; nb=['Pelve','Peito']+['Pescoco%d'%(i+1) for i in range(np_-3)]+['Cabeca']; osso('Raiz',None,(0,0,0),(0,-.15*(co[:,1].max()-co[:,1].min()),0)); ant='Raiz'; cor=[]
    for i,b in enumerate(nb): osso(b,ant,P[i],P[i+1]); cor.append((b,P[i],P[i+1])); ant=b
    ca=[V((0,*p)) for p in q['cauda']]; osso('Cauda1','Pelve',ca[0],ca[1]); a=q['asa']
    for s,l in ((1,'E'),(-1,'D')):
        for i,b in enumerate(('AsaA','AsaB','AsaC')): osso(b+l,'Peito' if i==0 else ('AsaA','AsaB')[i-1]+l,(a[i][0]*s,*a[i][1:]),(a[i+1][0]*s,*a[i+1][1:]))
        if 'pernas' in q: osso('Perna'+l,'Pelve',(q['pernas'][0][0]*s,*q['pernas'][0][1:]),(q['pernas'][1][0]*s,*q['pernas'][1][1:]))
        if 'pes' in q: import json; d=json.load(open(f'{R}/review/q/pes_uv.json'))['ossos'][l]; osso('Perna'+l,'Pelve',d[0],d[1]); osso('Pe'+l,'Perna'+l,d[1],(d[1][0],d[1][1]+.4,d[1][2]-.1))
    global ix; ix={e[0]:i for i,e in enumerate(E)}; pg=np.zeros(n)
    if 'pes' in q:
        gi=C.vertex_groups['_pes'].index
        for v in me.vertices:
            for g in v.groups:
                if g.group==gi: pg[v.index]=1
    A=montar(); W=np.zeros((n,len(E))); w=cadeia([('Cauda1',ca[1],ca[0]),('Pelve',ca[0],P[1])]+cor[1:])
    for k,b in enumerate(['Cauda1','Pelve']+nb[1:]): W[:,ix[b]]+=w[:,k]
    if 'crista' in q: tudo_para(W,'Cabeca',((co[:,1]>q['crista'][0])&(co[:,1]<-1.2)&(co[:,2]>q['crista'][1])).astype(float))
    x0=q['x0']; ax=abs(co[:,0]); m=su((ax-.65*x0)/(.8*x0)); cau=su((co[:,1]-q['yt']+.12)/.24)*(ax<q['xt']); m*=1-cau
    if 'yf' in q: m*=np.where(ax<1.2*x0,su((co[:,1]-q['yf'])/.25),1)
    if 'pernas' in q: pr=(co[:,1]>q['pernas'][0][1]-.1)&(co[:,2]<.43)&(ax<.4); m*=1-pr
    m*=1-pg
    for s,l in ((1,'E'),(-1,'D')):
        d=co[:,0]*s>0; h1=.32*min(a[1][0]-a[0][0],a[2][0]-a[1][0]); h2=.32*min(a[2][0]-a[1][0],a[3][0]-a[2][0]); k2=su((ax-a[1][0]+h1)/(2*h1)); k3=su((ax-a[2][0]+h2)/(2*h2)); f=m*d; W*=(1-f)[:,None]; W[:,ix['AsaA'+l]]+=f*(1-k2); W[:,ix['AsaB'+l]]+=f*k2*(1-k3); W[:,ix['AsaC'+l]]+=f*k2*k3
    W=suave(W,1-pg,3)
    for s,l in ((1,'E'),(-1,'D')):
        d=co[:,0]*s>0
        if 'pernas' in q: tudo_para(W,'Perna'+l,pr*d*su((co[:,1]-q['pernas'][0][1]+.05)/.3))
        if 'pes' in q: B=np.array(E[ix['Pe'+l]][2]); k=su((co[:,1]-B[1]+.12)/.2); W[(pg>0)&d]=0; W[:,ix['Perna'+l]]+=pg*d*(1-k); W[:,ix['Pe'+l]]+=pg*d*k
    grava(W,A)
if nome in esq.Q: quad()
if nome in esq.AV: ave()
if nome in esq.VO: voo()
import heapq
def geo(pt,raio=.0):
    """distancia pela superficie a partir do vertice mais perto de pt"""
    viz=[[] for _ in range(n)]; L_=np.linalg.norm(co[ed[:,0]]-co[ed[:,1]],axis=1)
    for (a,b),l in zip(ed,L_): viz[a].append((b,l)); viz[b].append((a,l))
    # vertices na mesma posicao (costura) contam como um so
    from collections import defaultdict as DD
    d_=DD(list); [d_[tuple(np.round(c,4))].append(i) for i,c in enumerate(co)]
    for g in d_.values():
        for a in g[1:]: viz[g[0]].append((a,0)); viz[a].append((g[0],0))
    D=np.full(n,1e9); dd=np.linalg.norm(co-np.array(pt),axis=1); s=[int(dd.argmin())]+list(np.flatnonzero(dd<raio)); h=[]
    for i in s: D[i]=0; h.append((0.,i))
    heapq.heapify(h)
    while h:
        a,i=heapq.heappop(h)
        if a>D[i]: continue
        for j,l in viz[i]:
            if a+l<D[j]-1e-9: D[j]=a+l; heapq.heappush(h,(a+l,j))
    return D
def ramo(W,ossos_,P,raiz=.55,fol=1.12,raio=None,G=None,bl=.10):
    """ossos_ ao longo da linha P (raiz->ponta). O ramo e o que fica perto da ponta pela superficie; some suave perto da raiz."""
    P=[np.array(p,float) for p in P]; s=[np.linalg.norm(b-a) for a,b in zip(P,P[1:])]; Lt=sum(s); G=geo(P[-1]) if G is None else G; ga=G/fol
    m=1-su((ga-(Lt-s[0]*raiz))/(s[0]*raiz)); d=np.full(n,1e9); par=np.zeros(n); ac=0
    for a,b,l in zip(P,P[1:],s):
        u=np.clip(((co-a)@(b-a))/(l*l),0,1); q=np.linalg.norm(co-(a+u[:,None]*(b-a)),axis=1); k=q<d; par[k]=ac+u[k]*l; d[k]=q[k]; ac+=l
    if raio: m*=1-su((d-raio)/(raio*.5))
    X=np.zeros((n,len(ossos_))); X[:,0]=1; ac=0
    for i in range(1,len(ossos_)): ac+=s[i-1]; h=bl*min(s[i-1],s[i]); k=su((par-ac+h)/(2*h)); X[:,i]=k; X[:,:i]*=(1-k)[:,None]
    W*=(1-m)[:,None]
    for i,b in enumerate(ossos_): W[:,ix[b]]+=m*X[:,i]
    return m
def esp(p,s): return (p[0]*s,p[1],p[2])
def inseto():
    q=esq.IN[nome]; global ix; osso('Raiz',None,(0,0,0),(0,-.5,0)); y1=co[:,1].max(); zt=q['tor'][1]; osso('Torax','Raiz',(0,.35*y1,zt),(0,q['pr'],zt)); osso('Pronoto','Torax',(0,q['pr'],zt),(0,q['cab'][0],zt*.95)); zc=np.mean([p[2] for p in q['ant'][:1]]); osso('Cabeca','Pronoto',(0,q['cab'][0]+.05,zc),(0,q['cab'][0]-.3*abs(q['cab'][0]),zc))
    for s,l in ((1,'E'),(-1,'D')):
        for k in 'FMH':
            P=q[k]
            for i,b in enumerate(('Femur','Tibia','Tarso')): osso(b+k+l,('Pronoto' if k=='F' else 'Torax') if i==0 else ('Femur','Tibia')[i-1]+k+l,esp(P[i],s),esp(P[i+1],s))
        P=q['ant']; osso('AntenaA'+l,'Cabeca',esp(P[0],s),esp(P[1],s)); osso('AntenaB'+l,'AntenaA'+l,esp(P[1],s),esp(P[2],s))
        if 'mand' in q: osso('Mand'+l,'Cabeca',esp(q['mand'][0],s),esp(q['mand'][1],s))
    ix={e[0]:i for i,e in enumerate(E)}; A=montar(); W=np.zeros((n,len(E))); W[:,ix['Torax']]=1; bl=.035*np.ptp(co[:,1])
    k=1-su((co[:,1]-q['pr']+bl*.5)/bl); W[:,ix['Torax']]=1-k; W[:,ix['Pronoto']]=k; cy,cz=q['cab']; k=(1-su((co[:,1]-cy+bl*.5)/bl))*(co[:,2]<cz); tudo_para(W,'Cabeca',k); W=suave(W,np.ones(n),1)
    for s,l in ((1,'E'),(-1,'D')):
        for k in 'FMH': m=ramo(W,['Femur'+k+l,'Tibia'+k+l,'Tarso'+k+l],[esp(p,s) for p in q[k]]); print(k+l,int((m>.5).sum()),end=' ')
        ramo(W,['AntenaA'+l,'AntenaB'+l],[esp(p,s) for p in q['ant']],raiz=.2,bl=.4)
        if 'mand' in q: ramo(W,['Mand'+l],[esp(p,s) for p in q['mand']],raiz=.35)
    grava(W,A)
def caranguejo():
    q=esq.CR; global ix; osso('Raiz',None,(0,0,0),(0,-.6,0)); osso('Torax','Raiz',(0,.9,.95),(0,-.3,.95))
    for s,l in ((1,'E'),(-1,'D')):
        for i,P in enumerate(q['pernas']): osso(f'Coxa{i+1}{l}','Torax',esp(P[0],s),esp(P[1],s)); osso(f'Canela{i+1}{l}',f'Coxa{i+1}{l}',esp(P[1],s),esp(P[2],s))
        P=q['braco']; osso('Braco'+l,'Torax',esp(P[0],s),esp(P[1],s)); osso('Pinca'+l,'Braco'+l,esp(P[1],s),esp(P[2],s)); osso('Dedo'+l,'Pinca'+l,esp(q['dedo'][0],s),esp(q['dedo'][1],s)); osso('Olho'+l,'Torax',esp(q['olho'][0],s),esp(q['olho'][1],s))
    ix={e[0]:i for i,e in enumerate(E)}; A=montar(); W=np.zeros((n,len(E))); W[:,ix['Torax']]=1
    for s,l in ((1,'E'),(-1,'D')):
        gb=geo(esp(q['braco'][2],s)); gd=geo(esp(q['dedo'][1],s)); g=np.minimum(gb,gd+.08); ramo(W,['Braco'+l,'Pinca'+l],[esp(p,s) for p in q['braco']],G=g,bl=.12); ld=np.linalg.norm(np.array(q['dedo'][0])-np.array(q['dedo'][1])); k=(1-su((gd-ld*.95)/(ld*.2)))*(gd<gb); tudo_para(W,'Dedo'+l,k)
        for i,P in enumerate(q['pernas']): m=ramo(W,[f'Coxa{i+1}{l}',f'Canela{i+1}{l}'],[esp(p,s) for p in P]); print(i+1,l,int((m>.5).sum()),end=' ')
        ramo(W,['Olho'+l],[esp(p,s) for p in q['olho']],raiz=.3,fol=1.25)
    grava(W,A)
def mariposa():
    q=esq.MA; global ix; osso('Raiz',None,(0,0,0),(0,-.4,0)); osso('Torax','Raiz',(0,.25,.38),(0,-.15,.4)); osso('Cabeca','Torax',(0,-.15,.3),(0,-.38,.2)); osso('Abdome','Torax',(0,.25,.38),(0,.95,.3))
    for s,l in ((1,'E'),(-1,'D')):
        for k in 'AB': P=q[k]; osso(f'Asa{k}1{l}','Torax',esp(P[0],s),esp(P[1],s)); osso(f'Asa{k}2{l}',f'Asa{k}1{l}',esp(P[1],s),esp(P[2],s))
        P=q['ant']; osso('Antena'+l,'Cabeca',esp(P[0],s),esp(P[2],s))
    ix={e[0]:i for i,e in enumerate(E)}; A=montar(); W=np.zeros((n,len(E))); ax=abs(co[:,0]); k=1-su((co[:,1]+.25)/.14); W[:,ix['Torax']]=1-k; W[:,ix['Cabeca']]=k*(co[:,2]<.36); W[:,ix['Torax']]+=k*(co[:,2]>=.36); k=su((co[:,1]-.2)/.16)*(ax<.21)*(co[:,2]>.17); tudo_para(W,'Abdome',k); W=suave(W,np.ones(n),2)
    for s,l in ((1,'E'),(-1,'D')):
        asa=(co[:,2]>.27)&(co[:,2]<.52)&(co[:,0]*s>.24); fr=1-su((co[:,1]+.055)/.04)
        for k,g in (('A',fr),('B',1-fr)):
            P=[np.array(p) for p in q[k]]; m=asa*su((ax-.26)/.12); x1=q[k][1][0]; u=su((ax-x1+.25)/.5); W*=(1-m*(k=='A'))[:,None]; W[:,ix[f'Asa{k}1{l}']]+=m*g*(1-u); W[:,ix[f'Asa{k}2{l}']]+=m*g*u
        ramo(W,['Antena'+l],[esp(q['ant'][0],s),esp(q['ant'][2],s)],raiz=.2)
    grava(W,A)
if nome in esq.IN: inseto()
if nome=='caranguejo': caranguejo()
if nome=='mariposa': mariposa()
