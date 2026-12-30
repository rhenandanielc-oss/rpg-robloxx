"""Teste de deformacao do rig: diagrama dos ossos (lado/frente, ortografico) + poses de teste renderizadas com textura
e medida de estiramento das arestas da pele (comprimento posado / repouso: p99 e maximo; > 2,0 = esticao).
Uso: blender -b rig/Bufalo_R2_rig.blend -P 45_poses.py -- <dir_saida>"""
import bpy, bmesh, sys, os, math, json
import numpy as np
from mathutils import Vector as V, Euler
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1]); os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; PELE = bpy.data.objects["Bufalo_Colossal"]
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("C"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.52, 0.5, 1); sc.world = w
sol = bpy.data.lights.new("S", "SUN"); sol.energy = 2.5; so = bpy.data.objects.new("S", sol); sc.collection.objects.link(so); so.rotation_euler = (math.radians(40), 0, math.radians(-55))
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam
def ortho(loc, rot, esc):
    cd.type = "ORTHO"; cd.ortho_scale = esc; cam.location = loc; cam.rotation_euler = [math.radians(a) for a in rot]
def persp(alvo, az, el, dist, lens=50):
    cd.type = "PERSP"; cd.lens = lens; alvo = V(alvo)
    d = V((-math.cos(math.radians(az)) * math.cos(math.radians(el)), -math.sin(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(el))))
    cam.location = alvo + d * dist; cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler()
def render(nome, w_=900, h_=700):
    sc.render.resolution_x, sc.render.resolution_y = w_, h_; f = os.path.join(OUT, nome + ".png"); sc.render.filepath = f; bpy.ops.render.render(write_still=True); return f
# diagrama dos ossos: posicoes projetadas (ortografico lado: px = 450 - y*k ; py = 350 - (z-8)*k)
ossos = [(b.name, tuple(arm.matrix_world @ b.head_local), tuple(arm.matrix_world @ b.tail_local)) for b in arm.data.bones]
json.dump(ossos, open(os.path.join(OUT, "ossos.json"), "w"))
ortho((-60, 0, 8), (90, 0, -90), 30); render("diag_lado", 900, 900)
ortho((0, -60, 8), (90, 0, 0), 30); render("diag_frente", 900, 900)
# estiramento
def comprimentos():
    dg = bpy.context.evaluated_depsgraph_get(); ev = PELE.evaluated_get(dg); m = ev.to_mesh()
    co = np.array([tuple(v.co) for v in m.vertices]); ed = np.array([tuple(e.vertices) for e in m.edges]); ev.to_mesh_clear()
    return np.linalg.norm(co[ed[:, 0]] - co[ed[:, 1]], axis=1), co, ed
L0, C0, ED = comprimentos()
POSES = {
    "repouso": {},
    "carga_cabeca_baixa": {"Pescoco": (18, 0, 0), "Pescoco2": (15, 0, 0), "Cabeca": (12, 0, 0), "Coluna3": (4, 0, 0)},
    "cabeca_virada": {"Pescoco": (0, 0, 18), "Pescoco2": (0, 0, 16), "Cabeca": (0, 0, 8)},
    "boca_aberta": {"Mandibula": (24, 0, 0)},
    "pata_dianteira_erguida": {"BracoE": (-35, 0, 0), "AntebracoE": (75, 0, 0), "CanelaE": (35, 0, 0), "QuartelaE": (20, 0, 0)},
    "pata_traseira_flexionada": {"CoxaD": (30, 0, 0), "PernaD": (-45, 0, 0), "CanelaTrasD": (40, 0, 0)},
    "cauda": {"Cauda1": (0, 0, 15), "Cauda2": (0, 0, 20), "Cauda3": (0, 0, 20), "Cauda4": (0, 0, 20)},
}
# az = 0: camera no lado DIREITO do animal (-X, patas D); 180: lado esquerdo (+X, patas E)
VISTA = {"repouso": (40, 10, 50), "carga_cabeca_baixa": (20, 5, 46), "cabeca_virada": (75, 25, 46), "boca_aberta": (35, 3, 9),
         "pata_dianteira_erguida": (160, 5, 34), "pata_traseira_flexionada": (-10, 5, 34), "cauda": (215, 15, 40)}
ALVO = {"boca_aberta": (-0.4, -12.4, 5.6), "pata_dianteira_erguida": (0, -5, 5), "pata_traseira_flexionada": (0, 5, 5)}
res = {}
for nome, rots in POSES.items():
    for pb in arm.pose.bones: pb.rotation_mode = "XYZ"; pb.rotation_euler = (0, 0, 0)
    for b, r in rots.items(): arm.pose.bones[b].rotation_euler = Euler([math.radians(a) for a in r], "XYZ")
    bpy.context.view_layer.update()
    L, C_, _ = comprimentos(); ra = L / np.maximum(L0, 1e-6)
    res[nome] = {"p99": round(float(np.percentile(ra, 99)), 3), "max": round(float(ra.max()), 3), "min": round(float(ra.min()), 3),
                 "arestas_>2x": int((ra > 2).sum()), "arestas_<0,4x": int((ra < 0.4).sum())}
    az, el, dist = VISTA[nome]; persp(ALVO.get(nome, (0, 0, 7)), az, el, dist); render(nome)
    print("POSE", nome, res[nome], flush=True)
for pb in arm.pose.bones: pb.rotation_euler = (0, 0, 0)
json.dump(res, open(os.path.join(OUT, "estiramento.json"), "w"), indent=1); print("POSES_OK")
