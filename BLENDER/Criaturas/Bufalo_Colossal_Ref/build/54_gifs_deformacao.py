"""GIFs de teste de deformacao (nao sao clipes de producao): cada sequencia vai repouso -> pose -> repouso em N quadros
(curva seno), render EEVEE pequeno; tambem mede a deriva final (malha do ultimo quadro x repouso).
Uso: blender -b <rig.blend> -P 54_gifs_deformacao.py -- <dir_saida> [quadros=14]"""
import bpy, sys, os, math, json
import numpy as np
from mathutils import Vector as V, Euler
A = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(A[0]); os.makedirs(OUT, exist_ok=True); NQ = int(A[1]) if len(A) > 1 else 14
sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; PELE = bpy.data.objects["Bufalo_Colossal"]
X0 = json.load(open(os.path.join(os.path.dirname(bpy.data.filepath), "boca.json")))["X0"]
for o in sc.objects:
    if o.type == "MESH" and o.name not in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos"): o.hide_render = True
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
try: sc.eevee.taa_render_samples = 16
except Exception: pass
w = bpy.data.worlds.new("C"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.52, 0.5, 1); sc.world = w
sol = bpy.data.lights.new("S", "SUN"); sol.energy = 2.5; so = bpy.data.objects.new("S", sol); sc.collection.objects.link(so); so.rotation_euler = (math.radians(40), 0, math.radians(-55))
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.lens = 40
SEQ = {
    "boca_abre_fecha": ({"Mandibula": (24, 0, 0)}, (X0, -12.5, 5.6), 50, 6, 6),
    "cabeca_baixa_volta": ({"Pescoco": (18, 0, 0), "Pescoco2": (15, 0, 0), "Cabeca": (12, 0, 0), "Coluna3": (4, 0, 0)}, (0, -8, 8), 20, 8, 26),
    "giro_direita": ({"Pescoco": (0, 0, -18), "Pescoco2": (0, 0, -16), "Cabeca": (0, 0, -8)}, (0, -9, 8), 60, 25, 26),
    "giro_esquerda": ({"Pescoco": (0, 0, 18), "Pescoco2": (0, 0, 16), "Cabeca": (0, 0, 8)}, (0, -9, 8), 120, 25, 26),
    "dianteira_E": ({"BracoE": (-35, 0, 0), "AntebracoE": (75, 0, 0), "CanelaE": (35, 0, 0), "QuartelaE": (20, 0, 0)}, (2, -5, 5), 170, 5, 24),
    "dianteira_D": ({"BracoD": (-35, 0, 0), "AntebracoD": (75, 0, 0), "CanelaD": (35, 0, 0), "QuartelaD": (20, 0, 0)}, (-2, -5, 5), 10, 5, 24),
    "traseira_E": ({"CoxaE": (30, 0, 0), "PernaE": (-45, 0, 0), "CanelaTrasE": (40, 0, 0)}, (2, 6, 5), 190, 5, 24),
    "traseira_D": ({"CoxaD": (30, 0, 0), "PernaD": (-45, 0, 0), "CanelaTrasD": (40, 0, 0)}, (-2, 6, 5), -10, 5, 24),
    "cauda_balanca_E": ({"Cauda1": (0, 0, 15), "Cauda2": (0, 0, 20), "Cauda3": (0, 0, 20), "Cauda4": (0, 0, 20)}, (-1.5, 11, 7), 250, 15, 22),
    "cauda_balanca_D": ({"Cauda1": (0, 0, -15), "Cauda2": (0, 0, -20), "Cauda3": (0, 0, -20), "Cauda4": (0, 0, -20)}, (-1.5, 11, 7), 250, 15, 22),
    "combinado_carga": ({"Pescoco": (14, 0, -6), "Pescoco2": (12, 0, -5), "Cabeca": (10, 0, 0), "Mandibula": (14, 0, 0), "BracoD": (-25, 0, 0),
                         "AntebracoD": (50, 0, 0), "CanelaD": (25, 0, 0), "Coluna3": (3, 0, 0)}, (0, -3, 7), 30, 10, 40),
}
def malha():
    dg = bpy.context.evaluated_depsgraph_get(); ev = PELE.evaluated_get(dg); m = ev.to_mesh(); c = np.array([tuple(v.co) for v in m.vertices]); ev.to_mesh_clear(); return c
for pb in arm.pose.bones: pb.rotation_mode = "XYZ"; pb.rotation_euler = (0, 0, 0)
bpy.context.view_layer.update(); C0 = malha(); deriva = {}
for nome, (rots, alvo, az, el, dist) in SEQ.items():
    alvo = V(alvo); d = V((-math.cos(math.radians(az)) * math.cos(math.radians(el)), -math.sin(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(el))))
    cam.location = alvo + d * dist; cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler()
    pasta = os.path.join(OUT, nome); os.makedirs(pasta, exist_ok=True)
    for q in range(NQ + 1):
        f = math.sin(math.pi * q / NQ)                      # 0 -> 1 -> 0
        for pb in arm.pose.bones: pb.rotation_euler = (0, 0, 0)
        for b, r in rots.items(): arm.pose.bones[b].rotation_euler = Euler([math.radians(a) * f for a in r], "XYZ")
        bpy.context.view_layer.update()
        sc.render.resolution_x, sc.render.resolution_y = 420, 320; sc.render.filepath = os.path.join(pasta, "q%02d.png" % q); bpy.ops.render.render(write_still=True)
    deriva[nome] = float(np.abs(malha() - C0).max())
    print("SEQ", nome, "deriva final %.6f" % deriva[nome], flush=True)
json.dump(deriva, open(os.path.join(OUT, "deriva.json"), "w"), indent=1); print("GIFS_QUADROS_OK")
