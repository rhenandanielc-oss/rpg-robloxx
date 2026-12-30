"""Previa da boca (antes do rig): renders do focinho com a boca fechada e com abertura provisoria (vertices abaixo da
linha dos labios, a frente da articulacao, girados em torno do eixo X na articulacao; so para inspecao).
Uso: blender -b rig/Bufalo_R1_boca.blend -P 42_ver_boca.py -- <boca.json> <prefixo> [graus=22]"""
import bpy, sys, os, math, json, numpy as np
from mathutils import Matrix, Vector as V
A = sys.argv[sys.argv.index("--") + 1:]; J = json.load(open(A[0])); OUT = os.path.abspath(A[1]); GR = float(A[2]) if len(A) > 2 else 22
sc = bpy.context.scene; sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("C"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.52, 0.5, 1); sc.world = w
for o in sc.objects:
    if o.type == "MESH": o.hide_render = o.name not in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos")
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.lens = 70
def foto(nome, az, el):
    alvo = V((J["X0"], -12.8, 5.6)); d = V((-math.cos(math.radians(az)) * math.cos(math.radians(el)), -math.sin(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(el))))
    cam.location = alvo + d * 9; cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.resolution_x, sc.render.resolution_y = 700, 560; sc.render.filepath = OUT + nome + ".png"; bpy.ops.render.render(write_still=True)
foto("fechada_frente", 90, 5); foto("fechada_34", 50, 8)
me = bpy.data.objects["Bufalo_Colossal"].data; C = np.array([tuple(v.co) for v in me.vertices])
PIV = V((J["X0"], -11.2, 6.0))
def lz(y): t = min(1, max(0, (y - J["YF"]) / (J["YC"] - J["YF"]))); return J["ZF"] + (J["ZC"] - J["ZF"]) * t
R = Matrix.Rotation(math.radians(GR), 3, "X")
for v in me.vertices:
    p = v.co
    if p.y > -11.0 or abs(p.x - J["X0"]) > 2.2: continue
    lim = lz(p.y) if p.y < J["YC"] else lz(J["YC"]) - (p.y - J["YC"]) * 0.0
    if p.y > J["YC"]: wgt = max(0.0, min(1.0, (lz(J["YC"]) - p.z) / 0.6)) * max(0.0, min(1.0, (-11.0 - p.y) / (-11.0 - J["YC"])))
    else: wgt = 1.0 if p.z < lim else 0.0
    if wgt <= 0: continue
    q = PIV + R @ (p - PIV); v.co = p.lerp(q, wgt)
foto("aberta_frente", 90, 5); foto("aberta_34", 50, 8)
