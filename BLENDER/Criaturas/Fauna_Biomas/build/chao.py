"""confere todos os clipes: menor z da malha por quadro e altura do centro. blender -b -P build/chao.py -- nomes"""
import sys, os, bpy, json, glob
import numpy as np
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..'))
from mathutils import Matrix as M, Quaternion as Q, Vector as V
for n in sys.argv[sys.argv.index('--')+1:]:
    bpy.ops.wm.open_mainfile(filepath=f'{R}/rig/{n}.blend'); A=bpy.data.objects['Rig']; C=bpy.data.objects['Corpo']; me=C.data; N=len(me.vertices); co=np.empty(N*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); OS=[b.name for b in A.data.bones]; PAI={b.name:(b.parent.name if b.parent else None) for b in A.data.bones}; RM={b.name:b.matrix_local.copy() for b in A.data.bones}; REL={b:(RM[PAI[b]].inverted()@RM[b] if PAI[b] else RM[b]) for b in OS}; g=[x.name for x in C.vertex_groups]; W=np.zeros((N,len(OS)))
    for v in me.vertices:
        for x in v.groups:
            if g[x.group] in OS: W[v.index,OS.index(g[x.group])]=x.weight
    W/=np.maximum(W.sum(1,keepdims=True),1e-9); H=np.hstack([co,np.ones((N,1))]); L=[]
    for f in sorted(glob.glob(f'{R}/clipes/{n}_*.json')):
        k=os.path.basename(f)[len(n)+1:-5]
        if k.startswith(('voo_','brejo_')): continue
        d=json.load(open(f)); F=d['quadros']; z=[]; ce=[]
        for i in range(0,F,max(1,F//12)):
            P={}; r=np.zeros((N,3))
            for j,b in enumerate(OS):
                a=d['ossos'].get(b); B=M.Identity(4)
                if a: x=a[i*7:i*7+7]; B=M.Translation(V(x[4:7]))@Q((x[3],*x[:3])).to_matrix().to_4x4()
                P[b]=(P[PAI[b]]@REL[b] if PAI[b] else REL[b])@B; X=np.array(P[b]@RM[b].inverted()); r+=W[:,j:j+1]*(H@X.T)[:,:3]
            z.append(r[:,2].min()); ce.append((r[:,2].min()+r[:,2].max())/2)
        L.append(f'{k} {min(z):.2f}..{max(z):.2f} c{np.mean(ce):.2f}')
    print('CHAO',n,' | '.join(L))
