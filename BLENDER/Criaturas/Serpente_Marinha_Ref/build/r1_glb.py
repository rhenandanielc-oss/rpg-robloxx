"""folhas a partir dos GLB finais: 4 lados do adulto e idades em escala. blender -b --factory-startup -P build/r1_glb.py -- lados|idades"""
import bpy, sys, os; sys.path.insert(0,os.path.abspath('build')); from cena import *; from mathutils import Vector as V
q=sys.argv[sys.argv.index('--')+1]; bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=24; [setattr(o.data,'energy',o.data.energy*.72) for o in bpy.data.objects if o.type=='LIGHT']; bpy.data.worlds['w'].node_tree.nodes['Background'].inputs[1].default_value=.55
def traz(n,f=1.,y=0,x=0):
    a=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.abspath('export/envio/Serpente_%s.glb'%n)); N=[o for o in bpy.data.objects if o not in a]
    for o in N:
        if o.parent is None: o.scale=[f]*3; o.location=(x,y,0)
        if o.type=='MESH' and not o.name.startswith('Serpente'): o.hide_render=True
    return N
def liso(n,c):
    m=bpy.data.materials.new(n); m.use_nodes=True; m.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(*c,1); m.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.9; return m
bpy.ops.mesh.primitive_plane_add(size=200); bpy.context.object.data.materials.append(liso('chao',(.55,.50,.42)))
if q=='lados':
    N=traz('Adulto'); s=[o for o in N if o.name.startswith('Serpente_Sela')][0]; s.hide_render=True; sc.render.resolution_x,sc.render.resolution_y=1500,330
    VIS.update(E=(90,4,(0,6.6,2.6),40),D=(-90,4,(0,6.6,2.6),40),cima=(90,89.9,(0,6.6,0),40)); [vista(sc,k,'review/q/g_%s.png'%k) for k in('E','D','cima')]
    sc.render.resolution_x,sc.render.resolution_y=500,420; VIS.update(fr=(0,5,(0,0,2.7),11),tr=(180,8,(0,0,2.7),11),cab=(58,10,(0,-9.2,2.6),8)); [vista(sc,k,'review/q/g_%s.png'%k) for k in('fr','tr','cab')]
else:
    y=0
    for i,(n,f) in enumerate((('Adulto',1.),('PreAdulto',.78),('Jovem',.52),('Filhote',.30))):
        for o in traz(n,f,-.0,0): 
            if o.name.startswith('Serpente_Sela'): o.hide_render=True
        for o in bpy.context.selected_objects: pass
        x=(0,-9.5,-17,-22.5)[i]
        for o in [o for o in bpy.data.objects if o.parent is None and o.type in('ARMATURE','EMPTY') and not o.get('ok')]: o['ok']=1; o.location=(-x,-6.6*f+0,0)
    mm=liso('boneco',(.12,.25,.48))
    for c,t in (((33,-14,3.0),(2,1,2)),((33,-14,4.6),(1.15,1.15,1.15)),((32.5,-14,1.0),(.95,1,2)),((33.5,-14,1.0),(.95,1,2)),((31.5,-14,3.0),(.95,1,2)),((34.5,-14,3.0),(.95,1,2))): bpy.ops.mesh.primitive_cube_add(size=1,location=c); o=bpy.context.object; o.scale=t; o.data.materials.append(mm)
    sc.render.resolution_x,sc.render.resolution_y=1500,760; VIS.update(id1=(62,28,(14,1,0),50),id2=(28,30,(14,3,0),58)); [vista(sc,k,'review/q/g_%s.png'%k) for k in('id1','id2')]
print('PRONTO')
