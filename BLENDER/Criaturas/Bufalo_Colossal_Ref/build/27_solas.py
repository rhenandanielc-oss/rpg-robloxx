"""Apoio no chao: vertices da malha de jogo abaixo de z = 0 (inchaco do volume sob os cascos) vao para z = 0 (sola
plana). Mede quantos e quanto. Uso: blender -b <jogo.blend> -P 27_solas.py"""
import bpy, numpy as np
me = bpy.data.objects["Bufalo_Colossal"].data; n = len(me.vertices)
C = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
m = C[:, 2] < 0; print("SOLAS verts abaixo de 0:", int(m.sum()), "mais baixo %.3f" % C[:, 2].min())
C[m, 2] = 0.0; me.vertices.foreach_set("co", C.ravel()); me.update(); bpy.ops.wm.save_mainfile(); print("SOLAS_OK")
