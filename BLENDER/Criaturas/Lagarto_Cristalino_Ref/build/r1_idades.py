"""familia: as 4 idades lado a lado no tamanho real + filhote de perto. blender -b --factory-startup -P build/r1_idades.py (le os GLB finais)"""
import bpy, os, sys; sys.path.insert(0,os.path.abspath('build')); from cena import *; from mathutils import Vector as V
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; F={'Adulto':(1,-9),'PreAdulto':(.78,2.5),'Jovem':(.52,11.5),'Filhote':(.30,17.5)}
for n,(f,x) in F.items():
    a=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.abspath('export/envio/Lagarto_%s.glb'%n)); 
    for o in set(bpy.data.objects)-a:
        if o.type=='ARMATURE': o.scale=(f,)*3; o.location=(x,0,0); o.hide_render=True
        if 'Sela' in o.name or not o.name.startswith('Lagarto'): o.hide_render=True
bpy.ops.mesh.primitive_plane_add(size=300); ch=bpy.context.object; mg=bpy.data.materials.new('chao'); mg.use_nodes=True; mg.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.60,.46,.30,1); mg.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=1; ch.data.materials.append(mg)
bpy.ops.mesh.primitive_cube_add(size=1,location=(-3.2,-9,2.6)); c=bpy.context.object; c.scale=(2,1,5.2); mc=bpy.data.materials.new('c'); mc.use_nodes=True; mc.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.1,.22,.42,1); c.data.materials.append(mc)
luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=16; sc.render.resolution_x,sc.render.resolution_y=1500,640
VIS.update(fam=(24,20,(3.5,-1,3),44)); vista(sc,'fam','review/q/fam.png')
sc.render.resolution_x,sc.render.resolution_y=640,520; VIS.update(f1=(38,16,(17.5,-.6,1.2),8.4),j1=(38,16,(11.5,-1,2.1),14.5),p1=(38,16,(2.5,-1.5,3.3),21)); [vista(sc,k,'review/q/fam_%s.png'%k) for k in('f1','j1','p1')]; print('PRONTO')
