import bpy, sys, os; sys.path.insert(0,os.path.abspath('build')); from cena import *
a=sys.argv[sys.argv.index('--')+1:]; sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=16; sc.render.resolution_x,sc.render.resolution_y=900,700
for c in a[0].split(','):
    for m in bpy.data.materials:
        if m.name.startswith('M_') and 'Sela' not in m.name: m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].links[0].from_node.image=bpy.data.images.load(os.path.abspath('tex/T_%s_cor.png'%c)); r=[x for x in m.node_tree.nodes if x.type=='TEX_IMAGE' and 'rug' in x.image.name][0]; r.image=bpy.data.images.load(os.path.abspath('tex/T_%s_rug.png'%('lend' if c in('lend','obsidiana') else 'bronze'))); r.image.colorspace_settings.name='Non-Color'
    for v in a[1].split(','): vista(sc,v,'review/q/c_%s_%s.png'%(c,v))
