"""Traz os 4 animais aprovados antes (cervo, javali, javali_brejo, coruja_voo) para a mesma interface: 1 malha Corpo + Rig em studs, atlas 1024 (cabeca em baixo, corpo em cima). So le as pastas originais.
blender -b -P build/adota.py -- nome   depois   python build/adota2.py nome"""
import bpy, sys, os, json, numpy as np
from mathutils import Matrix as M
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); CR=os.path.dirname(R); n=sys.argv[-1]; F='Fauna_Floresta_Ancestral/'
S={'cervo':(F+'Cervo_do_Bosque_Ref/rig/CR_Cervo_Rig_r2.blend',3.0),'javali':(F+'Javali_Silvestre_Ref/rig/CR_Javali_Rig_r4.blend',4.35),'javali_brejo':('Javali_do_Brejo_Ref/CR_JavaliBrejo_v4.blend',4.6),'coruja_voo':(F+'Coruja_da_Floresta_Ref/rig/r4/CR_Coruja_Rig.blend',4.68)}[n]
bpy.ops.wm.open_mainfile(filepath=f'{CR}/{S[0]}'); A=next(o for o in bpy.data.objects if o.type=='ARMATURE'); ms=[o for o in bpy.data.objects if o.type=='MESH' and o.name.endswith(('_Corpo','_Cabeca'))]; assert len(ms)==2,[o.name for o in ms]
A.animation_data_clear(); 
for p in A.pose.bones: p.matrix_basis.identity()
for o in ms:
    assert all(abs(o.matrix_world[i][j]-(i==j))<1e-5 for i in range(4) for j in range(4)),o.matrix_world
    uv=o.data.uv_layers.active.data; a=np.empty(len(uv)*2); uv.foreach_get('uv',a); a=a.reshape(-1,2); print('UV',o.name,a.min(0).round(3),a.max(0).round(3)); a=np.clip(a,0,1); cab=o.name.endswith('_Cabeca'); a[:,1]=a[:,1]*.4 if cab else .4+a[:,1]*.6; uv.foreach_set('uv',a.astype('f').ravel()); o.data.uv_layers.active.name='UVMap'
    for u in [u for u in o.data.uv_layers if u.name!='UVMap']: o.data.uv_layers.remove(u)
corpo=next(o for o in ms if o.name.endswith('_Corpo')); bpy.ops.object.select_all(action='DESELECT'); [o.hide_set(False) for o in ms]; [o.select_set(True) for o in ms]; bpy.context.view_layer.objects.active=corpo; bpy.ops.object.join(); C=corpo; C.name='Corpo'; C.data.name='Corpo'; A.name='Rig'; A.data.name='Rig'
C.data.transform(M.Scale(S[1],4)); A.data.transform(M.Scale(S[1],4)); C.data.update()
t=sum(len(p.vertices)-2 for p in C.data.polygons)
if t>10000: d=C.modifiers.new('d','DECIMATE'); d.ratio=9980/t; d.use_collapse_triangulate=True; C.modifiers.move(len(C.modifiers)-1,0); bpy.ops.object.modifier_apply(modifier='d')
for o in list(bpy.data.objects):
    if o not in (A,C): bpy.data.objects.remove(o)
m=bpy.data.materials.new('M_'+n); m.use_nodes=True; nt=m.node_tree; b=next(x for x in nt.nodes if x.type=='BSDF_PRINCIPLED')
def im(k,cs): t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(f'{R}/modelo/{n}/T_{k}.png'); t.image.colorspace_settings.name=cs; return t.outputs['Color']
nt.links.new(im('base_color','sRGB'),b.inputs['Base Color']); nt.links.new(im('roughness','Non-Color'),b.inputs['Roughness']); nm=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(im('normal','Non-Color'),nm.inputs['Color']); nt.links.new(nm.outputs['Normal'],b.inputs['Normal'])
C.data.materials.clear(); C.data.materials.append(m); [setattr(p,'material_index',0) for p in C.data.polygons]
for a_ in list(bpy.data.actions): bpy.data.actions.remove(a_)
for i in list(bpy.data.images):
    if i.users==0: bpy.data.images.remove(i)
co=np.empty(len(C.data.vertices)*3); C.data.vertices.foreach_get('co',co); co=co.reshape(-1,3); print('ADOTA',n,'tris',sum(len(p.vertices)-2 for p in C.data.polygons),'ossos',len(A.data.bones),co.min(0).round(2),co.max(0).round(2),[x.type for x in C.modifiers])
bpy.ops.wm.save_as_mainfile(filepath=f'{R}/rig/{n}.blend',compress=True)
