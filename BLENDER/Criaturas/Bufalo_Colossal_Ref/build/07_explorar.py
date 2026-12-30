import bpy, numpy as np
ob = bpy.data.objects["Bufalo_Meshy"]; me = ob.data
n = len(me.vertices); co = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", co); co = co.reshape(-1, 3)
print("BBOX", co.min(0).round(2), co.max(0).round(2))
# cabeca: frente
y0 = co[:, 1].min()
for dy in (1, 2, 3, 4, 5, 6, 7):
    s = co[(co[:, 1] < y0 + dy) & (co[:, 1] >= y0 + dy - 1)]
    if len(s): print("FATIA y", round(y0 + dy - 1, 1), "x", s[:, 0].min().round(2), s[:, 0].max().round(2), "z", s[:, 2].min().round(2), s[:, 2].max().round(2), len(s))
lat = co[np.abs(co[:, 0]) > 3.0]
print("LATERAIS |x|>3: y", lat[:, 1].min().round(2), lat[:, 1].max().round(2), "z", lat[:, 2].min().round(2), lat[:, 2].max().round(2))
for zc in (0.3, 0.6, 0.9, 1.2, 1.5, 2.0):
    print("z<", zc, (co[:, 2] < zc).sum())
print("UV layers", [u.name for u in me.uv_layers], "loops", len(me.loops))
