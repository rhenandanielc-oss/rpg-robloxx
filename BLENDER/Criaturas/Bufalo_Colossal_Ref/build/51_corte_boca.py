"""Corte da boca aberta (Mandibula 24 graus) na linha media: camera de lado com plano de recorte em x = X0 (metade
da cabeca removida), argila + bordas, para ver o interior, pontes e paredes. Uso: blender -b <rig.blend> -P 51_corte_boca.py -- <saida.png>"""
import bpy, sys, os, math, json
from mathutils import Euler
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; J = json.load(open(os.path.join(os.path.dirname(bpy.data.filepath), "boca.json")))
for o in sc.objects:
    if o.type == "MESH" and o.name not in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos"): o.hide_render = True
arm.pose.bones["Mandibula"].rotation_mode = "XYZ"; arm.pose.bones["Mandibula"].rotation_euler = Euler((math.radians(24), 0, 0))
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "TEXTURE"; sh.show_backface_culling = False
w = bpy.data.worlds.new("C"); w.color = (0.25, 0.25, 0.27); sc.world = w
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam
cd.type = "ORTHO"; cd.ortho_scale = 3.2; cd.clip_start = 20.0 + 0.0; cd.clip_end = 60
cam.location = (J["X0"] - 20.0, -12.2, 5.5); cam.rotation_euler = (math.radians(90), 0, math.radians(-90))
sc.render.resolution_x, sc.render.resolution_y = 800, 640; sc.render.filepath = OUT; bpy.ops.render.render(write_still=True)
cd.clip_start = 0.1; cam.location = (J["X0"], -20, 5.4); cam.rotation_euler = (math.radians(90), 0, 0); cd.ortho_scale = 2.4
sc.render.filepath = OUT.replace(".png", "_frente.png"); bpy.ops.render.render(write_still=True); print("CORTE_OK")
