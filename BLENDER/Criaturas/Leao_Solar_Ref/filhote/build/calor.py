# blender -b -P build/calor.py : pesos de calor (tmp/in.npz -> tmp/w.npz)
import bpy,numpy as np; from mathutils import Matrix as M
z=np.load('tmp/in.npz',allow_pickle=True); co=z['co']; T=z['T']; B=z['B']; n=len(co); bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
for ke in(1,.1,.3,3,10):
    [bpy.data.objects.remove(o) for o in list(bpy.data.objects)]
    me=bpy.data.meshes.new('c'); me.from_pydata((co*ke).tolist(),[],T.tolist()); C=bpy.data.objects.new('C',me); sc.collection.objects.link(C); ad=bpy.data.armatures.new('R'); A=bpy.data.objects.new('R',ad); sc.collection.objects.link(A); bpy.context.view_layer.objects.active=A; A.select_set(True); bpy.ops.object.mode_set(mode='EDIT')
    for nm,h,t in B: b=ad.edit_bones.new(nm); b.head=[x*ke for x in h]; b.tail=[x*ke for x in t]
    bpy.ops.object.mode_set(mode='OBJECT'); C.select_set(True); bpy.ops.object.parent_set(type='ARMATURE_AUTO'); W=np.zeros((n,len(B))); ix={b[0]:i for i,b in enumerate(B)}; g=[x.name for x in C.vertex_groups]
    for v in me.vertices:
        for q in v.groups: W[v.index,ix[g[q.group]]]=q.weight
    r=(W.sum(1)<.01).mean(); print('CALOR escala',ke,'sem peso',r)
    if r<.02: break
np.savez('tmp/w.npz',W=W)
