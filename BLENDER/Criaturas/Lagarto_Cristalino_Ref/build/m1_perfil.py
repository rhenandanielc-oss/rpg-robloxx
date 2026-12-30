"""compara perfil do modelo com o desenho de lado: exporta geometria e desenha. blender -b meshy/m1.blend -P build/m1_perfil.py"""
import bpy, numpy as np
me=bpy.data.objects['Alta'].data; a=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',a); t=np.empty(len(me.loops),int); me.loops.foreach_get('vertex_index',t); np.savez('meshy/m1_geo.npz',co=a.reshape(-1,3).astype('f4'),tri=t.reshape(-1,3).astype('i4')); print('PRONTO')
