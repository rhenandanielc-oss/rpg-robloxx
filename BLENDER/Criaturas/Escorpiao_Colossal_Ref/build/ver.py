"""blender -b arquivo.blend -P build/ver.py -- prefixo vistas [cor.png] [eevee]"""
import bpy, sys, os; sys.path.insert(0,os.path.abspath('build')); from cena import *
a=sys.argv[sys.argv.index('--')+1:]; sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=24; sc.eevee.use_raytracing=False
if len(a)>2:
    im=bpy.data.images.load(os.path.abspath(a[2]))
    for m in bpy.data.materials:
        if m.name.startswith('M_') and 'Sela' not in m.name: m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].links[0].from_node.image=im
for v in a[1].split(','): vista(sc,v,'review/q/%s_%s.png'%(a[0],v))
