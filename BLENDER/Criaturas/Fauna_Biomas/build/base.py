"""Motor comum dos clipes da fauna: pose por formula (coluna em eixos do mundo, patas por IK de 2 ossos + pe), pele em numpy para medir chao, gravacao JSON e folha de quadros.
Eixos: olha para -Y; +X = lado E. rx+ = nariz desce; rz+ = vira para o lado E."""
import bpy, sys, os, math, json, numpy as np
from mathutils import Vector as V, Matrix as M, Quaternion as Q
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); FPS=30; pi=math.pi; sc=bpy.context.scene
A=bpy.data.objects['Rig']; C=bpy.data.objects['Corpo']; NOME=os.path.basename(bpy.data.filepath)[:-6]
OS=[b.name for b in A.data.bones]; PAI={b.name:(b.parent.name if b.parent else None) for b in A.data.bones}; RM={b.name:b.matrix_local.copy() for b in A.data.bones}
REL={b:(RM[PAI[b]].inverted()@RM[b] if PAI[b] else RM[b]) for b in OS}; HD={b.name:b.head_local.copy() for b in A.data.bones}; TL={b.name:b.tail_local.copy() for b in A.data.bones}
IX={b:i for i,b in enumerate(OS)}
_n=len(C.data.vertices); CO=np.empty(_n*3); C.data.vertices.foreach_get('co',CO); CO=CO.reshape(-1,3); W=np.zeros((_n,len(OS))); _g=[g.name for g in C.vertex_groups]
for v in C.data.vertices:
    for g in v.groups: W[v.index,IX[_g[g.group]]]=g.weight
W/=np.maximum(W.sum(1,keepdims=True),1e-9); DOM=np.array(OS)[W.argmax(1)]; H=CO[:,2].max()
def reg(*pre): return np.array([d.startswith(pre) for d in DOM])
def pele(P):
    r=np.zeros((_n,3))
    for b,i in IX.items():
        w=W[:,i]; m=w>0
        if m.any(): X=np.array(P[b]@RM[b].inverted()); r[m]+=w[m,None]*(CO[m]@X[:3,:3].T+X[:3,3])
    return r
def su(t): t=min(1,max(0,t)); return t*t*(3-2*t)
def ch(t,pts):
    if t<=pts[0][0]: return pts[0][1]
    for (a,x),(b,y) in zip(pts,pts[1:]):
        if t<=b: return x+(y-x)*su((t-a)/(b-a))
    return pts[-1][1]
def rot(r): return M.Rotation(math.radians(r[2]),3,'Z')@M.Rotation(math.radians(r[1]),3,'Y')@M.Rotation(math.radians(r[0]),3,'X')
def tri(d,n): e=n.cross(d); return M((d,n,e)).transposed()
PATA={}; LEG={}; TRONCO='Pelve'; ERR=[0,'']
def patas(d,tronco='Pelve',polo=None):
    """d: {nome:(coxa,canela[,pe,dedo])}. Com 2 ossos, a ponta da canela e o contato."""
    global TRONCO; TRONCO=tronco; PATA.clear(); PATA.update(d)
    for k,b in d.items():
        S,K=HD[b[0]],HD[b[1]]; N=HD[b[2]] if len(b)>2 else TL[b[1]]; Bp=HD[b[3]] if len(b)>3 else N; dr=(N-S).normalized(); pol=(K-S)-dr*(K-S).dot(dr)
        if polo: q=V(polo(k)); pol=q-dr*q.dot(dr)
        pol.normalize(); r=(K-S)-dr*(K-S).dot(dr); r.normalize(); LEG[k]=dict(S=S,K=K,N=N,B=Bp,L1=(K-S).length,L2=(N-K).length,pol=pol,n=dr.cross(r).normalized(),s=1 if S.x>0 else -1)
def pose(c):
    """c: corpo=(x,y,z), rot={osso:(rx,ry,rz)}, pes={pata:(dx fora,dy,dz,arfa,giro,dedo)}, fora=0..1 joelho para fora, mov={osso:(x,y,z)}"""
    P={}; RR=c.get('rot',{}); cp=V(c.get('corpo',(0,0,0))); mv=c.get('mov',{}); don={b for v in PATA.values() for b in v}
    for b in OS:
        if b in don: continue
        base=(P[PAI[b]]@REL[b]) if PAI[b] else REL[b].copy(); r3=RM[b].to_3x3(); B=M.Identity(4)
        if b in RR and any(RR[b]): B=(r3.inverted()@rot(RR[b])@r3).to_4x4()
        t=V((0,0,0))
        if b==TRONCO: t+=cp
        if b in mv: t+=V(mv[b])
        if t.length>0: B=M.Translation(r3.inverted()@t)@B
        P[b]=base@B
    for k,bs in PATA.items():
        g=LEG[k]; u,l=bs[:2]; T=P[PAI[u]]@RM[PAI[u]].inverted(); S=T@g['S']; dx,dy,dz,pit,yaw,ded=(tuple(c.get('pes',{}).get(k,()))+(0,)*6)[:6]; s=g['s']; yw=yaw*s
        Rf=M.Rotation(math.radians(yw),3,'Z')@M.Rotation(math.radians(pit),3,'X'); bola=g['B']+V((dx*s,dy,dz))
        if c.get('preso'): kp=c['preso']; bola=bola.lerp(T@(g['B']+V((dx*s,dy,dz))),kp)
        if c.get('gira'): Rf=(Q((1,0,0,0)).slerp(T.to_quaternion(),c['gira'])).to_matrix()@Rf
        N=bola+Rf@(g['N']-g['B']); v=N-S; D=v.length; L1,L2=g['L1'],g['L2']; Dm=min(max(D,abs(L1-L2)*1.02+.01*L1),(L1+L2)*.998)
        if abs(D-Dm)>ERR[0]: ERR[0]=abs(D-Dm); ERR[1]=k
        dr=v.normalized(); N=S+dr*Dm; fo=c.get('fora',0); fo=fo.get(k,0) if isinstance(fo,dict) else fo
        pol=T.to_3x3()@g['pol']; pol=pol*(1-fo)+V((s,.25,.55)).normalized()*fo; pol=(pol-dr*pol.dot(dr)).normalized(); a=(L1*L1-L2*L2+Dm*Dm)/(2*Dm); h=math.sqrt(max(L1*L1-a*a,0)); K=S+dr*a+pol*h; n=dr.cross(pol).normalized()
        d1r=(g['K']-g['S']).normalized(); d2r=(g['N']-g['K']).normalized()
        P[u]=M.Translation(S)@(tri((K-S).normalized(),n)@tri(d1r,g['n']).transposed()@RM[u].to_3x3()).to_4x4(); P[l]=M.Translation(K)@(tri((N-K).normalized(),n)@tri(d2r,g['n']).transposed()@RM[l].to_3x3()).to_4x4()
        if len(bs)>2: P[bs[2]]=M.Translation(N)@(Rf@RM[bs[2]].to_3x3()).to_4x4()
        if len(bs)>3: P[bs[3]]=M.Translation((P[bs[2]]@REL[bs[3]]).translation)@(M.Rotation(math.radians(yw),3,'Z')@M.Rotation(math.radians(ded),3,'X')@RM[bs[3]].to_3x3()).to_4x4()
        for b in OS:                                                                     # filhos de ossos de pata (pinca)
            if PAI[b] in bs and b not in don:
                r3=RM[b].to_3x3(); P[b]=P[PAI[b]]@REL[b]@((r3.inverted()@rot(RR.get(b,(0,0,0)))@r3).to_4x4())
    return P
def zmin(c,m): return pele(pose(c))[m,2].min()
def resolve(f,alvo,a,b,m,it=14):
    """acha x em [a,b] com zmin(f(x),m)=alvo (f decresce com x)"""
    for _ in range(it):
        x=(a+b)/2
        if zmin(f(x),m)>alvo: a=x
        else: b=x
    return (a+b)/2
def junta(*ds):
    r={}
    for d in ds:
        for k,v in d.items(): a=r.get(k,(0,0,0)); r[k]=tuple(x+y for x,y in zip(a,v))
    return r
def mix(a,b,k):
    r={}; m=lambda x,y:tuple(p+(q-p)*k for p,q in zip(x,y)); z3=(0,0,0); z6=(0,)*6
    for ch_ in ('rot','mov'): ks=set(a.get(ch_,{}))|set(b.get(ch_,{})); r[ch_]={x:m(a.get(ch_,{}).get(x,z3),b.get(ch_,{}).get(x,z3)) for x in ks}
    r['corpo']=m(a.get('corpo',z3),b.get('corpo',z3)); e6=lambda t:tuple(t)+z6[len(t):]; r['pes']={x:m(e6(a.get('pes',{}).get(x,())),e6(b.get('pes',{}).get(x,()))) for x in PATA}
    fd=lambda c,x:(c.get('fora',0) if not isinstance(c.get('fora',0),dict) else c['fora'].get(x,0)); r['fora']={x:fd(a,x)*(1-k)+fd(b,x)*k for x in PATA}; r['preso']=a.get('preso',0)*(1-k)+b.get('preso',0)*k; r['gira']=a.get('gira',0)*(1-k)+b.get('gira',0)*k; return r
def soma(a,b):
    r=dict(a); r['rot']=junta(a.get('rot',{}),b.get('rot',{})); r['corpo']=tuple(x+y for x,y in zip(a.get('corpo',(0,0,0)),b.get('corpo',(0,0,0)))); return r
def bezier(t): return su(t)
FEITOS={}
def grava(nome,dur,loop,fn,vel=0,ev=None):
    n=round(dur*FPS) if loop else math.ceil(dur*FPS-1e-6); N=n if loop else n+1; ERR[0]=0; qs=[pose(fn(i/FPS)) for i in range(N)]; o={b:[] for b in OS}; ant={}; zm=9; 
    for P in qs:
        for b in OS:
            B=(P[PAI[b]]@REL[b]).inverted()@P[b] if PAI[b] else REL[b].inverted()@P[b]; q=B.to_quaternion()
            if b in ant and ant[b].dot(q)<0: q.negate()
            ant[b]=q; t=B.translation; o[b]+=[round(x,6) for x in (q.x,q.y,q.z,q.w,t.x,t.y,t.z)]
    for i in sorted({0,N//4,N//2,3*N//4,N-1}): zm=min(zm,pele(qs[i])[:,2].min())
    fin={b:a for b,a in o.items() if any(abs(a[i]-(1 if i%7==3 else 0))>2e-4 for i in range(len(a)))}
    json.dump(dict(nome=NOME+'_'+nome,fps=FPS,loop=loop,duracao=n/FPS,quadros=N,velocidade=round(vel,3),ossos=fin,sincronizacao=dict(eventos=ev or {})),open(f'{R}/clipes/{NOME}_{nome}.json','w')); FEITOS[nome]=1
    print('CLIPE %-15s %-11s %.2fs vel %.1f erroIK %.3f(%s) zmin %.3f'%(NOME,nome,n/FPS,vel,ERR[0],ERR[1],zm))
