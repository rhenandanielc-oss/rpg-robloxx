"""Escala os dois chifres (Zona == 1) a partir da base (pontos do chifre mais perto do plano medio do cranio), igual
nos dois lados: a referencia tem chifres mais grossos que a reconstrucao do Meshy.
Uso: blender -b <entrada.blend> -P 18_chifres_escala.py -- <fator> <saida.blend>"""
import bpy, sys, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; K = float(A[0]); SAIDA = A[1]
me = bpy.data.objects["Bufalo_Meshy"].data; n = len(me.vertices)
C = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
z = np.empty(n, np.int32); me.attributes["Zona"].data.foreach_get("value", z)
for s in (-1, 1):
    idx = np.nonzero((z == 1) & (np.sign(C[:, 0]) == s))[0]; P = C[idx]
    ax = np.abs(P[:, 0]); base = P[ax <= np.quantile(ax, 0.05)].mean(0)
    C[idx] = base + (P - base) * K
    print("CHIFRE lado", s, "verts", len(idx), "base", base.round(2), "ponta mais alta z", round(float(C[idx][:, 2].max()), 2))
me.vertices.foreach_set("co", C.ravel()); me.update()
bpy.ops.wm.save_as_mainfile(filepath=SAIDA); print("ESCALA_OK", K)
