"""previa da montagem com as pecas altas. blender -b Escorpiao_alta.blend -P build/m2_ver.py -- prefixo [vistas]"""
import bpy, sys, os, math, numpy as np; sys.path.insert(0,os.path.abspath('build')); from montar import *
a=sys.argv[sys.argv.index('--')+1:]; pre=a[0]; vs=a[1].split(',') if len(a)>1 else ['alto','frente','lado','cima','tras']
sc=bpy.context.scene; E=esq(); base_={o.name:o for o in sc.objects if o.type=='MESH'}
for o in base_.values(): o.hide_render=True; m=o.modifiers.new('d','DECIMATE'); m.ratio=.12
dg=bpy.context.evaluated_depsgraph_get(); leve={n:bpy.data.meshes.new_from_object(o.evaluated_get(dg)) for n,o in base_.items()}
for p,os_,A,d,esp in instancias(E):
    x=leve[p].copy(); T=M(A.tolist()).to_4x4(); T.translation=V(d); x.transform(T); 
    if esp: x.flip_normals()
    o=bpy.data.objects.new('I_'+os_,x); sc.collection.objects.link(o)
sys.path.insert(0,os.path.abspath('build')); from cena import *
luz(sc); [vista(sc,v,'review/q/%s_%s.png'%(pre,v)) for v in vs]
