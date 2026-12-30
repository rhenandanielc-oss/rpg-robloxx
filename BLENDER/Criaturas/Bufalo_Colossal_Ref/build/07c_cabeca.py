import bpy, numpy as np, math
me = bpy.data.objects["Bufalo_Meshy"].data
C = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
cab = C[(C[:, 1] < -8.0) & (C[:, 2] > 8.5)]
e = cab[np.argmin(cab[:, 0])]; d = cab[np.argmax(cab[:, 0])]
print("CHIFRE_PONTA x- ", e.round(2), " x+ ", d.round(2))
v = d - e; print("vetor entre pontas", v.round(2), "yaw %.1f graus" % math.degrees(math.atan2(v[1], v[0])), "roll %.1f graus" % math.degrees(math.atan2(v[2], v[0])))
nar = C[C[:, 1] < C[:, 1].min() + 0.4]; print("FOCINHO frente", nar.mean(0).round(2), "n", len(nar))
# topo da cabeca entre chifres
for y in (-12.5, -11.5, -10.5, -9.5, -8.5, -7.5):
    s = C[(np.abs(C[:, 1] - y) < 0.5) & (C[:, 2] > 4) & (C[:, 2] < 8)]
    print("y", y, "z4-8 x", s[:, 0].min().round(2), s[:, 0].max().round(2), "meio", ((s[:, 0].min() + s[:, 0].max()) / 2).round(2))
