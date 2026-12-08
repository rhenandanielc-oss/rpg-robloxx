"""Render ortografico de revisao (lado, topo, frente, 3/4) de um rig do crocodilo, em pose de repouso, mesma camera e
escala para antes/depois. Nao salva o .blend. Grade de 2 studs no chao para medir.
Uso: blender -b <arq.blend> -P render_vistas_p1.py -- <saida_dir> <prefixo>"""
import bpy, sys, os, math
from mathutils import Vector as V
A = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(A[0]); PRE = A[1]; os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene
arm = bpy.data.objects["CR_Croc_Rig"]
for pb in arm.pose.bones: pb.matrix_basis.identity()
for o in list(sc.objects):
    if o.type in ("LIGHT", "CAMERA"): bpy.data.objects.remove(o)
sc.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE_NEXT"
sc.render.resolution_x, sc.render.resolution_y = 1400, 700; sc.render.film_transparent = False
w = bpy.data.worlds.new("W") if not sc.world else sc.world; sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.66, 0.70, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 1.0
def luz(nome, rot, e):
    l = bpy.data.lights.new(nome, "SUN"); l.energy = e; o = bpy.data.objects.new(nome, l); sc.collection.objects.link(o); o.rotation_euler = rot
luz("K", (math.radians(50), 0, math.radians(35)), 3.5); luz("F", (math.radians(60), 0, math.radians(-140)), 1.2)
# chao com grade de 2 studs
bpy.ops.mesh.primitive_grid_add(x_subdivisions=24, y_subdivisions=24, size=48); g = bpy.context.object
m = bpy.data.materials.new("Chao"); m.use_nodes = True; m.node_tree.nodes["Principled BSDF"].inputs[0].default_value = (0.35, 0.33, 0.30, 1)
g.data.materials.append(m); g.location.z = -0.01
mw = g.modifiers.new("W", "WIREFRAME"); mw.thickness = 0.04; mw.use_replace = False
cd = bpy.data.cameras.new("C"); cam = bpy.data.objects.new("C", cd); sc.collection.objects.link(cam); sc.camera = cam
VISTAS = {"lado": (V((40, 0, 3)), V((0, 0, 3)), 34.0, "ORTHO"), "topo": (V((0, 0, 40)), V((0, 0, 0)), 34.0, "ORTHO"),
          "frente": (V((0, -40, 3)), V((0, 0, 3)), 17.0, "ORTHO"), "tres_quartos": (V((26, -26, 14)), V((0, 0, 2.5)), 0, "PERSP"),
          "close_nuca": (V((9, -16, 7)), V((0, -9, 3.5)), 0, "PERSP"), "close_quadril": (V((10, 6, 6)), V((0, 1, 2.5)), 0, "PERSP"),
          "close_ombro_d": (V((-10, -12, 5)), V((0, -7, 2.5)), 0, "PERSP")}
for nome, (pos, alvo, esc, tipo) in VISTAS.items():
    cd.type = tipo
    if tipo == "ORTHO": cd.ortho_scale = esc
    else: cd.lens = 35
    cam.location = pos; d = alvo - pos
    cam.rotation_euler = d.to_track_quat("-Z", "Y" if nome != "topo" else "Y").to_euler()
    if nome == "topo": cam.rotation_euler = (0, 0, math.radians(90))
    if nome == "frente" or nome == "frente": pass
    sc.render.filepath = os.path.join(OUT, "%s_%s.png" % (PRE, nome)); bpy.ops.render.render(write_still=True)
print("RENDER_OK", OUT, PRE)
