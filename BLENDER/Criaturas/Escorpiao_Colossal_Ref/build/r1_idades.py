"""familia: as 4 idades lado a lado no tamanho real + filhote de perto. blender -b --factory-startup -P build/r1_idades.py (le os GLB finais)"""
import bpy, os, sys; sys.path.insert(0,os.path.abspath('build')); from cena import *; from mathutils import Vector as V
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; F={'Adulto':(1,-13),'PreAdulto':(.78,8),'Jovem':(.52,22.5),'Filhote':(.30,31.5)}
for n,(f,x) in F.items():
    a=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.abspath('export/envio/Escorpiao_%s.glb'%n)); 
    for o in set(bpy.data.objects)-a:
        if o.type=='ARMATURE': o.scale=(f,)*3; o.location=(x,0,0); o.hide_render=True
        if 'Sela' in o.name or not o.name.startswith('Escorpiao'): o.hide_render=True
bpy.ops.mesh.primitive_plane_add(size=300); ch=bpy.context.object; mg=bpy.data.materials.new('chao'); mg.use_nodes=True; mg.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.60,.46,.30,1); mg.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=1; ch.data.materials.append(mg)
bpy.ops.mesh.primitive_cube_add(size=1,location=(3.0,-13,2.5)); c=bpy.context.object; c.scale=(2,1,5); mc=bpy.data.materials.new('c'); mc.use_nodes=True; mc.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.1,.22,.42,1); c.data.materials.append(mc)
luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=16; sc.render.resolution_x,sc.render.resolution_y=1500,640
VIS.update(fam=(-12,14,(9,0,4),66)); vista(sc,'fam','review/q/fam.png')
sc.render.resolution_x,sc.render.resolution_y=640,520; VIS.update(f1=(38,16,(31.5,-.6,1.5),8.6),j1=(38,16,(22.5,-1,2.6),15),p1=(38,16,(8,-1.5,3.9),22.5)); [vista(sc,k,'review/q/fam_%s.png'%k) for k in('f1','j1','p1')]; print('PRONTO')
