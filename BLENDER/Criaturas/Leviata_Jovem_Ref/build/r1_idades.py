"""as 4 idades lado a lado no tamanho real + de perto (le os GLB finais). bash b.sh --factory-startup -P build/r1_idades.py"""
import bpy, os, sys; sys.path.insert(0,os.path.abspath('build')); from cena import *
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; F={'Adulto':(1,-24,0),'PreAdulto':(.78,20,0),'Jovem':(.52,51,0),'Filhote':(.30,70,0)}
for n,(f,x,y) in F.items():
    a=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.abspath('export/envio/Leviata_%s.glb'%n))
    for o in set(bpy.data.objects)-a:
        if o.type=='ARMATURE': o.scale=(f,)*3; o.location=(x,y,0); o.hide_render=True
        if 'Sela' in o.name or not o.name.startswith('Leviata'): o.hide_render=True
bpy.ops.mesh.primitive_plane_add(size=400); ch=bpy.context.object; mg=bpy.data.materials.new('chao'); mg.use_nodes=True; mg.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.55,.48,.36,1); mg.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=1; ch.data.materials.append(mg)
mc=bpy.data.materials.new('c'); mc.use_nodes=True; mc.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.55,.10,.06,1)
for x in(-10,34,59.5,75.5):
    for z,t in((1.0,(1.9,1,2)),(3.0,(2,1,2)),(4.6,(1.1,1.1,1.2))): bpy.ops.mesh.primitive_cube_add(size=1,location=(x,-20 if x<0 else -14 if x<40 else -9 if x<62 else -6,z)); c=bpy.context.object; c.scale=t; c.data.materials.append(mc)
luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=24; sc.render.resolution_x,sc.render.resolution_y=1700,760
VIS.update(fam=(-22,26,(17,2,4),132)); vista(sc,'fam','review/q/fam.png'); sc.render.resolution_x,sc.render.resolution_y=850,520; VIS.update(f1=(48,14,(70,-1,2),21),j1=(48,14,(51,-1.5,3),36),p1=(48,14,(20,-2,4.5),53)); [vista(sc,k,'review/q/fam_%s.png'%k) for k in('f1','j1','p1')]; print('PRONTO')
