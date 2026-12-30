"""Closes de deformacao: para cada pose, render EEVEE com textura e render Workbench com o estiramento POR FACE
desta pose (cor: azul = normal, vermelho = >= 2,5x; amarelo = compressao < 0,5x), mesma camera.
Camera e alvo por pose (mesmos para R2 e revisoes). Uso: blender -b <rig.blend> -P 49_closes_deformacao.py -- <dir_saida>"""
import bpy, sys, os, math, json
import numpy as np
from mathutils import Vector as V, Euler
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1]); os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; PELE = bpy.data.objects["Bufalo_Colossal"]; me = PELE.data
X0 = json.load(open(os.path.join(os.path.dirname(bpy.data.filepath), "boca.json")))["X0"]
for o in list(sc.objects):
    if o.type == "MESH" and o.name not in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos"): o.hide_render = True
POSES = {
    "boca_aberta": ({"Mandibula": (24, 0, 0)}, (X0, -12.5, 5.6), 90, 4, 7, 40),
    "boca_aberta_34": ({"Mandibula": (24, 0, 0)}, (X0, -12.3, 5.6), 40, 10, 8, 40),
    "carga_cabeca_baixa": ({"Pescoco": (18, 0, 0), "Pescoco2": (15, 0, 0), "Cabeca": (12, 0, 0), "Coluna3": (4, 0, 0)}, (0, -9, 7.5), 20, 8, 22, 40),
    "cabeca_virada": ({"Pescoco": (0, 0, 18), "Pescoco2": (0, 0, 16), "Cabeca": (0, 0, 8)}, (0.5, -9.5, 8), 150, 15, 22, 40),
    "cabeca_virada_outro_lado": ({"Pescoco": (0, 0, -18), "Pescoco2": (0, 0, -16), "Cabeca": (0, 0, -8)}, (-0.5, -9.5, 8), 30, 15, 22, 40),
    "pata_dianteira_erguida": ({"BracoE": (-35, 0, 0), "AntebracoE": (75, 0, 0), "CanelaE": (35, 0, 0), "QuartelaE": (20, 0, 0)}, (3, -6, 4.5), 170, 5, 20, 40),
    "pata_dianteira_erguida_D": ({"BracoD": (-35, 0, 0), "AntebracoD": (75, 0, 0), "CanelaD": (35, 0, 0), "QuartelaD": (20, 0, 0)}, (-3, -5, 4.5), 10, 5, 20, 40),
    "pata_traseira_flexionada": ({"CoxaD": (30, 0, 0), "PernaD": (-45, 0, 0), "CanelaTrasD": (40, 0, 0)}, (-2.5, 7.5, 5), -15, 5, 20, 40),
    "cauda": ({"Cauda1": (0, 0, 15), "Cauda2": (0, 0, 20), "Cauda3": (0, 0, 20), "Cauda4": (0, 0, 20)}, (-1.5, 11, 7), 300, 10, 16, 40),
    "pata_traseira_flexionada_E": ({"CoxaE": (30, 0, 0), "PernaE": (-45, 0, 0), "CanelaTrasE": (40, 0, 0)}, (2.5, 7.5, 5), 195, 5, 20, 40),
}
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam
w = bpy.data.worlds.new("C"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.52, 0.5, 1); w.color = (0.2, 0.2, 0.22); sc.world = w
sol = bpy.data.lights.new("S", "SUN"); sol.energy = 2.5; so = bpy.data.objects.new("S", sol); sc.collection.objects.link(so); so.rotation_euler = (math.radians(40), 0, math.radians(-55))
ED = np.array([tuple(e.vertices) for e in me.edges])
def malha():
    dg = bpy.context.evaluated_depsgraph_get(); ev = PELE.evaluated_get(dg); m = ev.to_mesh(); co = np.array([tuple(v.co) for v in m.vertices]); ev.to_mesh_clear(); return co
for pb in arm.pose.bones: pb.rotation_mode = "XYZ"; pb.rotation_euler = (0, 0, 0)
bpy.context.view_layer.update(); C0 = malha(); L0 = np.linalg.norm(C0[ED[:, 0]] - C0[ED[:, 1]], axis=1)
at = me.color_attributes.get("EsticaPose") or me.color_attributes.new("EsticaPose", "FLOAT_COLOR", "POINT"); me.color_attributes.active_color = at
for nome, (rots, alvo, az, el, dist, lens) in POSES.items():
    for pb in arm.pose.bones: pb.rotation_euler = (0, 0, 0)
    for b, r in rots.items(): arm.pose.bones[b].rotation_euler = Euler([math.radians(a) for a in r], "XYZ")
    bpy.context.view_layer.update(); C = malha(); ra = np.linalg.norm(C[ED[:, 0]] - C[ED[:, 1]], axis=1) / np.maximum(L0, 1e-6)
    vmax = np.ones(len(C0)); np.maximum.at(vmax, ED[:, 0], ra); np.maximum.at(vmax, ED[:, 1], ra)
    vmin = np.ones(len(C0)); np.minimum.at(vmin, ED[:, 0], ra); np.minimum.at(vmin, ED[:, 1], ra)
    t = np.clip((vmax - 1.2) / 1.3, 0, 1); cpr = np.clip((0.6 - vmin) / 0.3, 0, 1)
    cols = np.stack([0.2 + 0.8 * np.maximum(t, cpr), 0.35 * (1 - t) + 0.75 * cpr, 0.85 * (1 - t) * (1 - cpr), np.ones(len(C0))], 1).astype(np.float32)
    at.data.foreach_set("color", cols.ravel())
    alvo = V(alvo); d = V((-math.cos(math.radians(az)) * math.cos(math.radians(el)), -math.sin(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(el))))
    cam.location = alvo + d * dist; cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler(); cd.lens = lens
    sc.render.resolution_x, sc.render.resolution_y = 640, 520
    sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"; sc.render.filepath = os.path.join(OUT, nome + "_tex.png"); bpy.ops.render.render(write_still=True)
    sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "VERTEX"; sh.show_backface_culling = True
    sc.render.filepath = os.path.join(OUT, nome + "_calor.png"); bpy.ops.render.render(write_still=True)
print("CLOSES_OK", OUT)
