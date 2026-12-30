"""Meshy m2 -> cena do Basilisco. Cabeca em -Y, cauda +Y, pes em z=0, comprimento 32. Guarda alta em Basilisco_m2_alta.blend.
Uso: blender -b --factory-startup -P m1_normalizar.py -- <glb> <saida.blend>"""
import bpy, sys, math, numpy as np
from mathutils import Matrix, Vector as V
A=sys.argv[sys.argv.index("--")+1:]; GLB,SAI=A[:2]; COMP=32.0
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; bpy.ops.import_scene.gltf(filepath=GLB)
ob=[o for o in sc.objects if o.type=="MESH"]
for o in ob: o.select_set(True)
bpy.context.view_layer.objects.active=ob[0]
if len(ob)>1: bpy.ops.object.join()
o=bpy.context.view_layer.objects.active; o.name="Basilisco_ALTA"; mw=o.matrix_world.copy(); o.parent=None; o.data.transform(mw); o.matrix_world=Matrix()
for x in list(sc.objects):
    if x.type=="EMPTY": bpy.data.objects.remove(x)
me=o.data
def P():
    a=np.empty(len(me.vertices)*3); me.vertices.foreach_get("co",a); return a.reshape(-1,3)
p=P(); d=np.ptp(p,axis=0); print("BRUTO",d.round(3),"verts",len(p),"tris",sum(len(q.vertices)-2 for q in me.polygons))
if d[0]>d[1]: me.transform(Matrix.Rotation(math.radians(90),4,"Z")); p=P()
y0,y1=p[:,1].min(),p[:,1].max(); L=y1-y0
def ar(a,b): s=p[(p[:,1]>=a)&(p[:,1]<=b)]; return np.ptp(s[:,0])*np.ptp(s[:,2])
if ar(y0,y0+.08*L)<ar(y1-.08*L,y1): me.transform(Matrix.Rotation(math.pi,4,"Z")); p=P()
k=COMP/np.ptp(p[:,1]); c=[-(p[:,0].min()+p[:,0].max())/2,-(p[:,1].min()+p[:,1].max())/2,-p[:,2].min()]
me.transform(Matrix.Scale(k,4)@Matrix.Translation(V(c))); me.update(); p=P()
print("FINAL",np.ptp(p,axis=0).round(2),"mats",[m.name for m in me.materials],"imgs",[(i.name,tuple(i.size)) for i in bpy.data.images])
w=bpy.data.worlds.new("N"); sc.world=w; w.use_nodes=True; w.node_tree.nodes["Background"].inputs[0].default_value=(.42,.42,.43,1); w.node_tree.nodes["Background"].inputs[1].default_value=1.2
for n,e,r in (("Chave",3.4,(45,0,140)),("Preench",1.1,(60,0,-60)),("Contra",1.5,(120,0,10))):
    l=bpy.data.lights.new(n,"SUN"); l.energy=e; l.angle=math.radians(8); lo=bpy.data.objects.new(n,l); sc.collection.objects.link(lo); lo.rotation_euler=[math.radians(q) for q in r]
sc.render.engine="BLENDER_EEVEE"; sc.eevee.taa_render_samples=24; sc.view_settings.view_transform="AgX"; sc.render.resolution_x,sc.render.resolution_y=1500,844
cd=bpy.data.cameras.new("Cam"); cam=bpy.data.objects.new("Cam",cd); sc.collection.objects.link(cam); sc.camera=cam
bpy.ops.file.pack_all(); bpy.ops.wm.save_as_mainfile(filepath=SAI); print("OK")
