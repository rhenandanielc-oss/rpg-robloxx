"""Poe os pes da aguia pousada na aguia de voo (o modelo de voo veio sem pes). Le low/aguia_voo_0.blend (ou cria) e rig/aguia.blend; grava low/aguia_voo.blend e as texturas novas em modelo/aguia_voo (originais em *_orig.png).
Fase 1 (blender -b -P build/aguia_pes.py): malha + review/q/pes_uv.json. Fase 2 (python build/aguia_pes_tex.py): texturas."""
import bpy, os, sys, json, math, shutil, bmesh, numpy as np
from mathutils import Matrix as M, Vector as V
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); f=f'{R}/low/aguia_voo.blend'; o0=f[:-6]+'_0.blend'
if not os.path.exists(o0): shutil.copy(f,o0)
FX=.88                                                                                   # a textura de voo encolhe para esta altura; sobra a faixa de cima para os pes
bpy.ops.wm.open_mainfile(filepath=o0); C=bpy.data.objects['Corpo']; bpy.context.view_layer.objects.active=C; C.select_set(True)
# cabeca reta: gira em torno do pescoco
me=C.data; co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); y0,y1=-.95,-1.35; k=np.clip((co[:,1]-y0)/(y1-y0),0,1); k=k*k*(3-2*k)*(abs(co[:,0])<.7); a=np.radians(10)*k; dy=co[:,1]-y0; x=co[:,0]*np.cos(a)-dy*np.sin(a); y=co[:,0]*np.sin(a)+dy*np.cos(a)+y0; co[:,0]=x; co[:,1]=y; me.vertices.foreach_set('co',co.astype('f').ravel()); me.update()
ta=sum(len(p.vertices)-2 for p in me.polygons)
with bpy.data.libraries.load(f'{R}/rig/aguia.blend') as (s,d): d.objects=['Corpo']
P=d.objects[0]; bpy.context.scene.collection.objects.link(P); P.parent=None; P.modifiers.clear(); pm=P.data; g={x.index:x.name for x in P.vertex_groups}; w={}
for v in pm.vertices:
    for q in v.groups:
        n=g[q.group]
        if n.startswith(('Pe','DedosPe','Canela')) and n!='Pelve' and n[-1] in 'ED': w.setdefault(v.index,{})[n]=q.weight
bm=bmesh.new(); bm.from_mesh(pm); bm.verts.ensure_lookup_table(); fora=[v for v in bm.verts if sum(w.get(v.index,{}).values())<.9 or v.co.z>.72]; bmesh.ops.delete(bm,geom=fora,context='VERTS'); bm.to_mesh(pm); bm.free(); P.vertex_groups.clear(); print('pes tris',sum(len(p.vertices)-2 for p in pm.polygons),'verts',len(pm.vertices))
def dec(o,alvo):
    bpy.context.view_layer.objects.active=o; n=sum(len(p.vertices)-2 for p in o.data.polygons)
    if n>alvo: m=o.modifiers.new('d','DECIMATE'); m.ratio=alvo/n; m.use_collapse_triangulate=True; bpy.ops.object.modifier_apply(modifier='d')
    print(o.name,'tris',n,'->',sum(len(p.vertices)-2 for p in o.data.polygons))
dec(P,1100); dec(C,8850)
# posicao: perna para tras, dedos fechados para tras (como em voo)
HIP=dict(E=V((.27,.50,.27)),D=V((-.27,.50,.27))); JT=dict(E=(V((.44,-.93,.62)),V((.48,-1.0,.16))),D=(V((-.45,-1.03,.62)),V((-.52,-1.12,.16))))
bones={}; pc=np.array([v.co for v in pm.vertices]); novo=pc.copy()
for l,s in (('E',1),('D',-1)):
    m=pc[:,0]*s>0; a_,b_=JT[l]; Rp=M.Rotation(math.radians(84),4,'X'); Rt=M.Rotation(math.radians(160),4,'X'); H=HIP[l]; Bn=H+(Rp.to_3x3()@(b_-a_)); bones[l]=(tuple(H),tuple(Bn))
    for i in np.flatnonzero(m):
        c=V(pc[i]); k=min(1,max(0,(.27-c.z)/.14)); k=k*k*(3-2*k); p1=H+Rp.to_3x3()@(c-a_); p2=Bn+Rt.to_3x3()@(c-b_); novo[i]=p1.lerp(p2,k)
pm.vertices.foreach_set('co',novo.astype('f').ravel()); pm.update()
for o in (C,P):
    g=o.vertex_groups.new(name='_pes')
    if o is P: g.add(list(range(len(pm.vertices))),1,'REPLACE')
# ilhas UV dos pes
uvl=pm.uv_layers[0].data; bm=bmesh.new(); bm.from_mesh(pm); L=bm.loops.layers.uv[0]; seen=set(); IL=[]
bm.faces.ensure_lookup_table()
for f0 in bm.faces:
    if f0.index in seen: continue
    pilha=[f0]; seen.add(f0.index); il=[]
    while pilha:
        f1=pilha.pop(); il.append(f1)
        for lo in f1.loops:
            for lk in lo.edge.link_loops:
                f2=lk.face
                if f2.index in seen: continue
                a=(lo[L].uv,lo.link_loop_next[L].uv); b=(lk.link_loop_next[L].uv,lk[L].uv)
                if (a[0]-b[0]).length<1e-4 and (a[1]-b[1]).length<1e-4: seen.add(f2.index); pilha.append(f2)
    u=np.array([lo[L].uv[:] for f1 in il for lo in f1.loops]); IL.append((il,u.min(0),u.max(0)))
IL.sort(key=lambda t:-(t[2]-t[1])[1]); pad=.006
def pack(s):
    x=pad; y=FX+pad*1.5; h=0; r=[]
    for il,a,b in IL:
        w_,h_=(b-a)*s
        if x+w_+pad>1: x=pad; y+=h+pad; h=0
        r.append((x,y)); x+=w_+pad; h=max(h,h_)
    return r,y+h+pad
s=1.0
while pack(s)[1]>1: s*=.97
pos,_=pack(s); ret=[]
for (il,a,b),(x,y) in zip(IL,pos):
    ret.append(dict(de=[*map(float,a),*map(float,b)],para=[x,y,x+float((b-a)[0])*s,y+float((b-a)[1])*s]))
    for f1 in il:
        for lo in f1.loops: lo[L].uv=((lo[L].uv[0]-a[0])*s+x,(lo[L].uv[1]-a[1])*s+y)
bm.to_mesh(pm); bm.free(); json.dump(dict(FX=FX,ret=ret,ossos=bones,escala=s),open(f'{R}/review/q/pes_uv.json','w')); print('ilhas',len(IL),'escala',round(s,2))
uv=me.uv_layers[0].data
for d_ in uv: d_.uv=(d_.uv[0],d_.uv[1]*FX)
pm.uv_layers[0].name=me.uv_layers[0].name; pm.materials.clear(); pm.materials.append(me.materials[0]); [setattr(p,'material_index',0) for p in pm.polygons]
for o in bpy.context.scene.objects: o.select_set(o in (C,P))
bpy.context.view_layer.objects.active=C; bpy.ops.object.join()
for im in bpy.data.images: print('IMG',im.name,im.filepath)
bpy.ops.wm.save_as_mainfile(filepath=f,compress=True); print('OK pes total tris',sum(len(p.vertices)-2 for p in C.data.polygons),bones)
