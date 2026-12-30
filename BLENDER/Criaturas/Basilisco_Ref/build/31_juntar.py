"""Junta a cabeca aprovada (r2) ao corpo esculpido e refaz a malha numa peca so."""
import bpy, os
from mathutils import Vector as V, Matrix
RAIZ=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); U=.0424; E=U/6/.005
c=bpy.data.objects["Basilisco_Corpo"]
if bpy.context.object and bpy.context.object.mode!='OBJECT': bpy.ops.object.mode_set(mode='OBJECT')
with bpy.data.libraries.load(RAIZ+"/Basilisco_Cabeca_esculpida.blend") as (a,b): b.objects=["Basilisco_Cabeca"]
h=b.objects[0]; bpy.context.scene.collection.objects.link(h)
h.matrix_world=Matrix.Translation(((60+560/6-300)*U,0,(262-(15+340/6))*U))@Matrix.Scale(E,4)
bpy.ops.object.select_all(action='DESELECT'); h.select_set(True); c.select_set(True); bpy.context.view_layer.objects.active=c; bpy.ops.object.join()
c.data.remesh_voxel_size=.023; bpy.ops.object.voxel_remesh(); bpy.ops.object.shade_smooth(); c.data.use_mirror_x=False; c.data.use_mirror_y=True
bpy.ops.wm.save_as_mainfile(filepath=RAIZ+"/Basilisco_Juntos.blend"); print("VERTS",len(c.data.vertices),"DIM",[round(v,2) for v in c.dimensions])
