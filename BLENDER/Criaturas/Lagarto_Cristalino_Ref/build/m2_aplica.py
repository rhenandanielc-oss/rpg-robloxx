"""blender -b meshy/m1.blend -P build/m2_aplica.py -> meshy/m2.blend (alta com a forma acertada)"""
import bpy, numpy as np, os
o=bpy.data.objects['Alta']; o.data.vertices.foreach_set('co',np.load('meshy/m2_geo.npz')['co'].ravel()); o.data.update()
try:
    if o.data.has_custom_normals: bpy.context.view_layer.objects.active=o; o.select_set(True); bpy.ops.mesh.customdata_custom_splitnormals_clear()
except Exception as e: print(e)
o.data.polygons.foreach_set('use_smooth',np.ones(len(o.data.polygons),bool)); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('meshy/m2.blend'),compress=True); print('PRONTO')
