"""Exporta os triangulos de UV das zonas chifre (Zona == 1) e casco (centro z < Z_CASCO e casca com sat < 0,35)
para rasterizar a mascara de textura fora do Blender (15_mascara_uv.py).
Uso: blender -b <arquivo.blend> -P 14_uv_zonas.py -- <cascas.json> <saida.npz> [z_casco=1.0]"""
import bpy, sys, json, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; tab = json.load(open(A[0])); OUT = A[1]; ZC = float(A[2]) if len(A) > 2 else 1.0
me = bpy.data.objects["Bufalo_Meshy"].data; n = len(me.vertices)
C = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
z = np.empty(n, np.int32); me.attributes["Zona"].data.foreach_get("value", z)
cs = np.empty(n, np.int32); me.attributes["Casca"].data.foreach_get("value", cs)
sat = np.array([c["sat"] for c in tab] + [0.0]); csat = sat[np.where(cs >= 100000, len(tab), cs)]
nl = len(me.loops); vi = np.empty(nl, np.int32); me.loops.foreach_get("vertex_index", vi); T = vi.reshape(-1, 3)
uv = np.empty(nl * 2, np.float32); me.uv_layers.active.data.foreach_get("uv", uv); U = uv.reshape(-1, 3, 2)
ch = (z[T] == 1).all(1)
cz = C[T][:, :, 2].mean(1); ca = (cz < ZC) & (csat[T].max(1) < 0.35) & ~ch
print("TRIS chifre", int(ch.sum()), "casco", int(ca.sum()))
np.savez_compressed(OUT, chifre=U[ch], casco=U[ca])
