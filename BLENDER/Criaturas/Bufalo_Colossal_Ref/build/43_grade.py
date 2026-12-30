"""Vistas ortograficas com grade de 1 stud (argila, raio-X leve) para posicionar as articulacoes.
Uso: blender -b <arq.blend> -P 43_grade.py -- <prefixo>"""
import bpy, sys, os, math
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
sc = bpy.context.scene; sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "SINGLE"
sh.single_color = (0.7, 0.62, 0.55); sh.show_xray = True; sh.xray_alpha = 0.55
w = bpy.data.worlds.new("C"); w.color = (0.12, 0.12, 0.14); sc.world = w
for o in sc.objects:
    if o.type == "MESH": o.hide_render = o.name not in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos")
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.type = "ORTHO"; cd.ortho_scale = 30
for nome, loc, rot in (("lado", (-60, 0, 8), (90, 0, -90)), ("frente", (0, -60, 8), (90, 0, 0)), ("tras", (0, 60, 8), (90, 0, 180))):
    cam.location = loc; cam.rotation_euler = [math.radians(a) for a in rot]; sc.render.resolution_x = sc.render.resolution_y = 1500
    sc.render.filepath = OUT + nome + ".png"; bpy.ops.render.render(write_still=True)
