"""folhas finais a partir do GLB entregue. blender -b --factory-startup -P build/r2_folhas.py"""
import bpy, os, sys, json; sys.path.insert(0,os.path.abspath('build')); from cena import *
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; bpy.ops.import_scene.gltf(filepath=os.path.abspath('export/envio/Escorpiao_Adulto.glb'))
for o in bpy.data.objects:
    if 'Sela' in o.name or not o.name.startswith('Escorpiao'): o.hide_render=True
luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=32; sc.render.resolution_x,sc.render.resolution_y=760,620
VIS.update(ref=(38,16,(0,-2,6),31),fr=(0,8,(0,0,6.6),27),ld=(90,6,(0,-1.8,6.6),32),tr=(180,12,(0,0,6.6),27),cm=(0,88,(0,-2,0),33),rosto=(16,12,(0,-5,3.6),11)); [vista(sc,k,'review/q/final_%s.png'%k) for k in('ref','fr','ld','tr','cm','rosto')]
m=bpy.data.materials['M_Escorpiao_Adulto']; nt=m.node_tree; b=nt.nodes['Principled BSDF']; tx=b.inputs['Base Color'].links[0].from_node
for n in('obsidiana','areia','lend'):
    im=bpy.data.images.load(os.path.abspath('export/tex/T_%s_cor.png'%n)); 
    if tx.type!='TEX_IMAGE': tx=[x for x in nt.nodes if x.type=='TEX_IMAGE' and 'cor' in x.image.name.lower()][0]
    tx.image=im
    if n=='lend':
        e=nt.nodes.new('ShaderNodeTexImage'); e.image=bpy.data.images.load(os.path.abspath('export/tex/T_lend_brilho.png')); mx=nt.nodes.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.blend_type='MULTIPLY'; mx.inputs[0].default_value=1; nt.links.new(e.outputs[0],mx.inputs[6]); nt.links.new(tx.outputs[0],mx.inputs[7]); nt.links.new(mx.outputs[2],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=1.0
    vista(sc,'ref','review/q/final_%s.png'%n)

w=sc.world.node_tree.nodes; [setattr(n.inputs['Strength'],'default_value',.25) for n in w if n.type=='BACKGROUND']
sc.render.film_transparent=False
for l in bpy.data.lights: l.energy*=.45
vista(sc,'ref','review/q/final_lend2.png'); VIS.update(cauda=(60,14,(0,5,9.5),17)); vista(sc,'cauda','review/q/final_lend3.png'); print('PRONTO')
