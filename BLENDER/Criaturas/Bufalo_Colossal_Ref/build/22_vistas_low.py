"""Vistas de argila (Workbench, cor unica, cavidade) da malha de jogo para checar forma, furos e facetas.
Uso: blender -b <low.blend> -P 22_vistas_low.py -- <saida.png> [objeto=Bufalo_Colossal]"""
import bpy, sys, os, math
A = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(A[0]); NOME = A[1] if len(A) > 1 else "Bufalo_Colossal"
sc = bpy.context.scene
for o in sc.objects:
    if o.type == "MESH": o.hide_render = o.name != NOME
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "SINGLE"; sh.single_color = (0.62, 0.55, 0.5)
sh.show_cavity = True; sh.show_backface_culling = True
w = bpy.data.worlds.new("C"); w.color = (0.25, 0.25, 0.27); sc.world = w
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam
from mathutils import Vector
imgs = []
for i, (az, el) in enumerate(((30, 10), (90, 5), (150, 10), (250, 15), (0, 60), (60, -25))):
    cd.type = "PERSP"; cd.lens = 50; alvo = Vector((0, 0, 7.5)); dist = 55
    d = Vector((-math.cos(math.radians(az)) * math.cos(math.radians(el)), -math.sin(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(el))))
    cam.location = alvo + d * dist; cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.resolution_x, sc.render.resolution_y = 900, 640; f = OUT.replace(".png", "_%d.png" % i); sc.render.filepath = f
    bpy.ops.render.render(write_still=True); imgs.append(f)
print("VISTAS", imgs)
