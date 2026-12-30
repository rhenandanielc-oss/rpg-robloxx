"""troca o material do low/x.blend por um simples lendo modelo/x/T_*.png. blender -b low/x.blend -P build/material.py"""
import bpy, os
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); n=os.path.basename(bpy.data.filepath)[:-6]; me=bpy.data.objects['Corpo'].data; m=bpy.data.materials.new('M_'+n); m.use_nodes=True; nt=m.node_tree; b=next(x for x in nt.nodes if x.type=='BSDF_PRINCIPLED')
def im(k,cs): t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(f'{R}/modelo/{n}/T_{k}.png'); t.image.colorspace_settings.name=cs; return t.outputs['Color']
nt.links.new(im('base_color','sRGB'),b.inputs['Base Color']); nt.links.new(im('roughness','Non-Color'),b.inputs['Roughness']); nm=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(im('normal','Non-Color'),nm.inputs['Color']); nt.links.new(nm.outputs['Normal'],b.inputs['Normal'])
me.materials.clear(); me.materials.append(m); [setattr(p,'material_index',0) for p in me.polygons]
for i in list(bpy.data.images):
    if i.users==0 or i.name.startswith(('Image_','normal')): bpy.data.images.remove(i)
bpy.ops.wm.save_mainfile(compress=True); print('OK material',n)
