"""ve a textura na malha aberta. bash b.sh Leviata_baixa.blend -P build/v_cor.py -- azul vista1 vista2 ..."""
import bpy, sys, os, numpy as np; sys.path.insert(0,os.path.abspath('build')); from cena import *
a=sys.argv[sys.argv.index('--')+1:]; pad=a[0]; sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=16; sc.render.resolution_x,sc.render.resolution_y=1000,600
def mat(i,pad):
    m=bpy.data.materials.new('M%d'%i); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; 
    def im(p,nc): t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(os.path.abspath(p)); t.image.colorspace_settings.name='Non-Color' if nc else 'sRGB'; return t
    c=im('tex/T_%s_cor_%d.png'%(pad,i),0); nt.links.new(c.outputs[0],b.inputs['Base Color']); r=im('tex/T_rug_%d.png'%i,1); nt.links.new(r.outputs[0],b.inputs['Roughness']); n=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(im('tex/T_adulto_normal_%d.png'%i,1).outputs[0],n.inputs['Color']); nt.links.new(n.outputs[0],b.inputs['Normal'])
    if os.path.exists('tex/T_%s_brilho_%d.png'%(pad,i)):
        e=im('tex/T_%s_brilho_%d.png'%(pad,i),1); mx=nt.nodes.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.blend_type='MULTIPLY'; mx.inputs[0].default_value=1; nt.links.new(e.outputs[0],mx.inputs[6]); nt.links.new(c.outputs[0],mx.inputs[7]); nt.links.new(mx.outputs[2],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=1.6
    return m
for i,n in((1,'L_frente'),(2,'L_corpo')):
    o=bpy.data.objects[n]; o.data.materials.clear(); o.data.materials.append(mat(i,pad)); p=o.copy(); sc.collection.objects.link(p); p.scale.x=-1
VIS.update(cabE=(70,8,(0,-22,6),20),cabq=(38,12,(0,-22,6),18),bocaE=(40,5,(0,-24,5),14),dorsoE=(75,40,(0,-4,8),26),topo=(90,89.9,(0,0,0),66),lado=(90,0,(0,0,6),66),face=(12,5,(0,-24,6),17),garg=(45,-30,(0,-12,5),40),olho=(65,6,(2.8,-23,8.2),4),tq=(35,25,(0,-2,6),60),tras=(145,30,(0,0,5),62),nadF=(90,75,(14,-9,3),24),leque=(100,60,(0,24,3),30),ref=(62,12,(0,0,6),64))
for v in a[1:]: vista(sc,v,'review/q/k_%s_%s.png'%(pad,v))
