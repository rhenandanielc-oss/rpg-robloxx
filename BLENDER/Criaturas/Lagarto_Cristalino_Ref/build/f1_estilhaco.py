"""4 lascas de cristal (2x2) com fundo transparente. blender -b --factory-startup -P build/f1_estilhaco.py -> tex/T_estilhaco.png"""
import bpy, sys, os, math, numpy as np; sys.path.insert(0,os.path.abspath('build')); import cristais as CR; from m6_monta import material; from mathutils import Vector as V
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; mt=material('c',cor='tex/T_quartzo_cor.png',nor='tex/T_adulto_normal.png',rug='tex/T_quartzo_rug.png'); rg=np.random.default_rng(11)
L=[(( -1,0, 1),.42,1.75,.55),((1,0,1),-.70,1.25,.70),((-1,0,-1),-.25,1.45,.42),((1,0,-1),1.05,1.60,.62)]
for i,(c,a,C,la) in enumerate(L):
    ax=np.array([math.sin(a),-.25,math.cos(a)]); ax/=np.linalg.norm(ax); p=np.array(c,float)-ax*C*.45; q=dict(p=p,ax=ax,C=C,la=la,z=(0,2,4,5)[i],v=i%2,giro=rg.uniform(0,1),jit=rg.uniform(.75,1.2,6),pt=rg.normal(0,.22,2)); v,t,u=CR.malha(q,1.0,fundo=.02)
    v=list(map(tuple,v)); b=len(v); r0=[v[k*7] for k in range(6)]; v.append(tuple(np.mean(r0,0)-ax*rg.uniform(.10,.28))); t=t.tolist()+[(k*7+1,k*7,b) for k in range(6)]; u=list(map(tuple,u))+[(u[0][0],.02)]; me=bpy.data.meshes.new('l'); me.from_pydata(v,[],t); ul=me.uv_layers.new(name='UVMap')
    for l in me.loops: ul.data[l.index].uv=u[l.vertex_index]
    me.materials.append(mt); o=bpy.data.objects.new('l',me); sc.collection.objects.link(o)
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.85,.9,1,1); w.node_tree.nodes['Background'].inputs[1].default_value=.8
for r,e in (((.9,.2,.7),3.2),((1.2,-.3,-2.2),1.2)): l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=e; l.rotation_euler=r; sc.collection.objects.link(l)
c=bpy.data.objects.new('C',bpy.data.cameras.new('C')); sc.collection.objects.link(c); sc.camera=c; c.data.type='ORTHO'; c.data.ortho_scale=4; c.location=(0,-20,0); c.rotation_euler=(math.pi/2,0,0); sc.render.engine='BLENDER_EEVEE'; sc.eevee.taa_render_samples=32; sc.render.film_transparent=True; sc.view_settings.view_transform='Standard'; sc.render.resolution_x=sc.render.resolution_y=512; sc.render.image_settings.color_mode='RGBA'; sc.render.filepath=os.path.abspath('tex/T_estilhaco.png'); bpy.ops.render.render(write_still=True)
