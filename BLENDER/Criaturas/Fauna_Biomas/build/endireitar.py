"""Desentorta a malha pelo proprio esqueleto (cabeca virada, cauda torta) e regrava low/x.blend; a original fica em low/x_0.blend. blender -b rig/x.blend -P build/endireitar.py -- '{"rot":{...}}' dx"""
import sys, os, json, shutil; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from base import *
a=sys.argv[sys.argv.index('--')+1:]; P=pose(json.loads(a[0])); r=pele(P); r[:,0]+=float(a[1]) if len(a)>1 else 0; r[:,2]-=r[:,2].min()
o=f'{R}/low/{NOME}_0.blend'
if not os.path.exists(o): shutil.copy(f'{R}/low/{NOME}.blend',o)
C.data.vertices.foreach_set('co',r.astype('f').ravel()); C.modifiers.clear(); C.parent=None; C.vertex_groups.clear(); bpy.data.objects.remove(A); C.data.update(); bpy.ops.wm.save_as_mainfile(filepath=f'{R}/low/{NOME}.blend',compress=True); print('OK reto',NOME)
