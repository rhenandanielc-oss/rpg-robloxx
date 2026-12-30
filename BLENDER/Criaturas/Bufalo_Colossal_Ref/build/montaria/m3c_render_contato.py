"""M3c: renders da janela de contato da subida (so leitura). Cameras ABSOLUTAS no lado E (x+): close lateral e 3/4 frente,
mesma luz e enquadramento para antes/depois. Modo 'normal' (EEVEE, materiais reais) ou 'xray' (Workbench com transparencia:
bufalo cinza translucido, sela marrom, cavaleiro vermelho; so diagnostico). Gera PNG por quadro e videos (30 fps e lento 10 fps).
Uso: blender -b <cena_montaria.blend> -P m3c_render_contato.py -- <saida> <prefixo> <clipe> <q0> <q1> <normal|xray> [res=420]"""
import bpy, sys, os, math
from mathutils import Vector as V
A = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(A[0]); PRE = A[1]; CL = A[2]; Q0, Q1 = int(A[3]), int(A[4]); MODO = A[5]
RES = int(A[6]) if len(A) > 6 else 420; os.makedirs(OUT, exist_ok=True); sc = bpy.context.scene; sc.render.fps = 30
arm = bpy.data.objects["Bufalo_Rig"]; ra = bpy.data.objects["TESTE_Manequim_R15aprox_Rig"]
for o in (arm, ra):
    for pb in o.pose.bones:
        for c in pb.constraints: c.mute = True
arm.animation_data.action = bpy.data.actions["Bufalo_" + CL]; ra.animation_data.action = bpy.data.actions["DEMO_Cav_" + CL]
bpy.ops.mesh.primitive_plane_add(size=400); ch = bpy.context.active_object
mc = bpy.data.materials.new("_c"); mc.use_nodes = True; ck = mc.node_tree.nodes.new("ShaderNodeTexChecker"); ck.inputs["Scale"].default_value = 100
ck.inputs["Color1"].default_value = (0.47, 0.43, 0.36, 1); ck.inputs["Color2"].default_value = (0.38, 0.35, 0.29, 1)
mc.node_tree.links.new(ck.outputs["Color"], mc.node_tree.nodes["Principled BSDF"].inputs["Base Color"]); ch.data.materials.append(mc)
if MODO == "xray":
    sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "OBJECT"
    sh.show_xray = True; sh.xray_alpha = 0.45
    for o in sc.objects:
        if o.type == "MESH":
            o.color = (0.55, 0.55, 0.58, 1) if o.name.startswith("Bufalo_Colossal") and "Sela" not in o.name else (0.45, 0.28, 0.12, 1)
            if o.name.startswith("TESTE_") or o.parent == ra: o.color = (0.95, 0.1, 0.08, 1)
    ch.color = (0.85, 0.85, 0.85, 1)
else:
    sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
    w = bpy.data.worlds.new("N"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.64, 0.66, 1)
    sol = bpy.data.lights.new("Sol", "SUN"); sol.energy = 2.6; so = bpy.data.objects.new("Sol", sol); sc.collection.objects.link(so); so.rotation_euler = (math.radians(50), 0, math.radians(35))
cd = bpy.data.cameras.new("C"); cam = bpy.data.objects.new("C", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.lens = 32
sc.render.resolution_x, sc.render.resolution_y = int(RES * 16 / 9) // 2 * 2, RES; sc.render.image_settings.file_format = "PNG"
CAMS = {"lado": ((17.0, 6.0, 6.5), (3.0, 6.0, 5.6)), "34": ((12.5, -3.5, 9.5), (3.0, 5.6, 6.0))}
def video(pasta, pref, nq, saida, fps):
    s2 = bpy.data.scenes.new("_v"); s2.sequence_editor_create(); s2.render.fps = fps; s2.frame_start = 1; s2.frame_end = nq
    st = s2.sequence_editor.strips.new_image("img", os.path.join(pasta, "%s_%04d.png" % (pref, Q0)), channel=1, frame_start=1)
    for f in range(Q0 + 1, Q1 + 1): st.elements.append("%s_%04d.png" % (pref, f))
    s2.render.resolution_x, s2.render.resolution_y = sc.render.resolution_x, sc.render.resolution_y; im = s2.render.image_settings
    try: im.media_type = "VIDEO"
    except Exception: pass
    im.file_format = "FFMPEG"; s2.render.ffmpeg.format = "MPEG4"; s2.render.ffmpeg.codec = "H264"; s2.render.ffmpeg.constant_rate_factor = "HIGH"
    s2.render.filepath = saida; bpy.ops.render.render(animation=True, scene=s2.name); bpy.data.scenes.remove(s2)
for v, (p, a) in CAMS.items():
    cam.location = V(p); cam.rotation_euler = (V(a) - V(p)).to_track_quat("-Z", "Y").to_euler()
    pasta = os.path.join(OUT, "%s_%s_%s" % (PRE, MODO, v)); os.makedirs(pasta, exist_ok=True)
    for f in range(Q0, Q1 + 1):
        sc.frame_set(f); sc.render.filepath = os.path.join(pasta, "q_%04d.png" % f); bpy.ops.render.render(write_still=True)
    nq = Q1 - Q0 + 1
    video(pasta, "q", nq, os.path.join(OUT, "%s_%s_%s_%s.mp4" % (PRE, CL, MODO, v)), 30)
    video(pasta, "q", nq, os.path.join(OUT, "%s_%s_%s_%s_lento.mp4" % (PRE, CL, MODO, v)), 10)
print("RENDER_CONTATO_OK", PRE, MODO)
