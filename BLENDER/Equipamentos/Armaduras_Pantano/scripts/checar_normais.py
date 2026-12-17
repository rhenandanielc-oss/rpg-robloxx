# Quantas faces o recalculo de normais (para fora, por ilha) inverteria. Roblox nao desenha o verso da face.
import bpy, bmesh
tot = 0
for o in sorted(bpy.data.objects, key=lambda o: o.name):
    if o.type != 'MESH' or o.name.startswith('Manequim'): continue
    bm = bmesh.new(); bm.from_mesh(o.data); bm.faces.ensure_lookup_table()
    antes = [f.normal.copy() for f in bm.faces]
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    vir = sum(1 for f, n in zip(bm.faces, antes) if f.normal.dot(n) < 0)
    if vir: print('NORM %-40s %4d/%4d' % (o.name, vir, len(bm.faces))); tot += vir
    bm.free()
print('NORM total', tot)
