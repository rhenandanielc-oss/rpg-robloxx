"""Renders EEVEE com materiais, fundo cinza-claro quente e luz neutra suave (sem profundidade de campo):
- ref34: camera Cam_Ref (casada com a referencia), 1536x1024, e a silhueta (Workbench) na mesma camera;
- vistas reconstruidas: lado direito, lado esquerdo, frente, tras, 3/4 tras e topo (ortograficas/perspectiva);
- closes: rosto/chifres, capa, cascos.
Sem Cam_Ref no arquivo, recria a camera pelo JSON do 03 (CAMERA_JSON, padrao review/camera_ref.json).
Uso: blender -b <arquivo.blend> -P 04_render.py -- <saida_dir> [so_ref34]"""
import bpy, sys, os, math
from mathutils import Vector
A = sys.argv[sys.argv.index("--") + 1:]
OUT = os.path.abspath(A[0]); os.makedirs(OUT, exist_ok=True); SO = len(A) > 1 and A[1] == "so_ref34"
sc = bpy.context.scene
malhas = [o for o in sc.objects if o.type == "MESH" and o.visible_get()]
def bb(i, f): return f((o.matrix_world @ Vector(c))[i] for o in malhas for c in o.bound_box)
mn = Vector((bb(0, min), bb(1, min), bb(2, min))); mx = Vector((bb(0, max), bb(1, max), bb(2, max)))
L, Hh = mx.y - mn.y, mx.z
FUNDO = (0.58, 0.52, 0.50)          # ~ (199,189,184) em sRGB da referencia, convertido para linear aproximado
def preparar_eevee():
    sc.render.engine = "BLENDER_EEVEE"
    try: sc.eevee.taa_render_samples = 64
    except Exception: pass
    for k, v in (("use_raytracing", True), ("use_shadows", True)):
        if hasattr(sc.eevee, k): setattr(sc.eevee, k, v)
    sc.view_settings.view_transform = "Standard"; sc.view_settings.look = "None"; sc.render.film_transparent = False
    w = bpy.data.worlds.get("Neutro") or bpy.data.worlds.new("Neutro"); sc.world = w; w.use_nodes = True
    bg = w.node_tree.nodes.get("Background"); bg.inputs[0].default_value = (*FUNDO, 1); bg.inputs[1].default_value = 1.0
    if not bpy.data.objects.get("Sol_Rev"):
        for nome, en, rot in (("Sol_Rev", 2.4, (40, 0, -55)), ("Preench_Rev", 0.6, (65, 0, 130))):
            l = bpy.data.lights.new(nome, "SUN"); l.energy = en; l.angle = math.radians(35)
            o = bpy.data.objects.new(nome, l); sc.collection.objects.link(o); o.rotation_euler = [math.radians(a) for a in rot]
    if not bpy.data.objects.get("Chao_Rev"):
        bpy.ops.mesh.primitive_plane_add(size=400, location=(0, 0, 0)); ch = bpy.context.active_object; ch.name = "Chao_Rev"
        m = bpy.data.materials.new("Chao_Rev"); m.use_nodes = True
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (FUNDO[0] * 0.62, FUNDO[1] * 0.62, FUNDO[2] * 0.62, 1)
        m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1.0; ch.data.materials.append(m)
        ch.is_shadow_catcher = True
def render(nome, w_, h_):
    sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = w_, h_, 100
    sc.render.filepath = os.path.join(OUT, nome + ".png"); bpy.ops.render.render(write_still=True)
cd = bpy.data.cameras.new("Cam_Rev"); cam = bpy.data.objects.new("Cam_Rev", cd); sc.collection.objects.link(cam)
cref = bpy.data.objects.get("Cam_Ref")
CJ = os.environ.get("CAMERA_JSON", os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "review", "camera_ref.json"))
if not cref and os.path.exists(CJ):
    import json
    J = json.load(open(CJ)); az, el, dist, lens, tx, ty, tz, rol = J["parametros"]; alvo_ = Vector(J["centro"]) + Vector((tx, ty, tz))
    cdr = bpy.data.cameras.new("Cam_Ref"); cref = bpy.data.objects.new("Cam_Ref", cdr); sc.collection.objects.link(cref)
    cdr.sensor_fit = "HORIZONTAL"; cdr.sensor_width = 36; cdr.lens = lens
    d = Vector((-math.cos(math.radians(az)) * math.cos(math.radians(el)), -math.sin(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(el))))
    cref.location = alvo_ + d * dist; cref.rotation_euler = (alvo_ - cref.location).to_track_quat("-Z", "Y").to_euler()
    cref.rotation_euler.rotate_axis("Z", math.radians(rol)); print("CAM_REF recriada de", CJ)
preparar_eevee()
if cref:
    sc.camera = cref; render("ref34", 1536, 1024)
    # silhueta na mesma camera
    sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.light = "FLAT"; sc.display.shading.color_type = "SINGLE"
    sc.display.shading.single_color = (1, 1, 1); ch = bpy.data.objects.get("Chao_Rev"); ch.hide_render = True
    wp = bpy.data.worlds.new("PretoSil"); wp.color = (0, 0, 0); wn = sc.world; sc.world = wp
    render("ref34_silhueta", 1536, 1024); sc.world = wn; ch.hide_render = False; preparar_eevee()
if SO: sys.exit(0)
sc.camera = cam
def ortho(nome, loc, rot, escala, w_, h_):
    cd.type = "ORTHO"; cd.ortho_scale = escala; cam.location = loc; cam.rotation_euler = [math.radians(a) for a in rot]; render(nome, w_, h_)
def persp(nome, alvo, az, el, dist, lens, w_, h_):
    # az = 0 lado direito do animal (-X); 90 = frente (-Y); 180 = lado esquerdo; 270 = tras
    cd.type = "PERSP"; cd.lens = lens; alvo = Vector(alvo)
    d = Vector((-math.cos(math.radians(az)) * math.cos(math.radians(el)), -math.sin(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(el))))
    cam.location = alvo + d * dist; cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler(); render(nome, w_, h_)
cy = (mn.y + mx.y) / 2; esc = max(L, Hh) * 1.08
ortho("lado_direito", (-100, cy, Hh / 2), (90, 0, -90), esc, 1400, 1000)
ortho("lado_esquerdo", (100, cy, Hh / 2), (90, 0, 90), esc, 1400, 1000)
ortho("frente", (0, -100, Hh / 2), (90, 0, 0), max(mx.x - mn.x, Hh) * 1.1, 1000, 1000)
ortho("tras", (0, 100, Hh / 2), (90, 0, 180), max(mx.x - mn.x, Hh) * 1.1, 1000, 1000)
ortho("topo", (0, cy, 100), (0, 0, 0), max(L, mx.x - mn.x) * 1.08, 1000, 1400)
persp("tres_quartos_tras", (0, cy, Hh * 0.45), 215, 12, L * 2.3, 50, 1400, 1000)
persp("tres_quartos_esq", (0, cy, Hh * 0.45), 145, 10, L * 2.3, 50, 1400, 1000)
# closes: cabeca = regiao mais a frente (-Y)
cab = Vector((0, mn.y + 0.10 * L, Hh * 0.45))
persp("close_rosto_34", cab, 50, 8, L * 0.75, 50, 1000, 1000)
persp("close_rosto_frente", cab, 90, 5, L * 0.75, 50, 1000, 1000)
persp("close_capa", (0, mn.y + 0.35 * L, Hh * 0.6), 20, 15, L * 0.9, 50, 1000, 1000)
persp("close_cascos", (0, mn.y + 0.3 * L, Hh * 0.08), 30, 6, L * 0.7, 50, 1200, 700)
persp("close_cascos_tras", (0, mx.y - 0.25 * L, Hh * 0.08), 300, 6, L * 0.7, 50, 1200, 700)
persp("jogo_pequeno", (0, cy, Hh * 0.45), 40, 12, L * 2.6, 50, 240, 160)
print("RENDER_OK", OUT)
