import bpy, numpy as np
me = bpy.data.objects["Bufalo_Meshy"].data
co = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", co); co = co.reshape(-1, 3)
for y in np.arange(-12.5, 12.5, 1.0):
    for z0, z1 in ((2, 6), (6, 10), (10, 17)):
        s = co[(co[:, 1] >= y) & (co[:, 1] < y + 1) & (co[:, 2] >= z0) & (co[:, 2] < z1)]
        if len(s) > 500: print("y %5.1f z%2d-%2d  xmin %6.2f xmax %6.2f  meio %6.2f" % (y, z0, z1, s[:, 0].min(), s[:, 0].max(), (s[:, 0].min() + s[:, 0].max()) / 2))
