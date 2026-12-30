"""Valida a DEFORMACAO da malha exportada (nao so a contagem): grava as poses de teste como uma acao (1 pose por
quadro; quadro 0 = repouso), exporta um GLB de TESTE (armature + 2 malhas + acao), reimporta numa cena vazia e compara,
quadro a quadro, a pele posada reimportada com a pele posada original (vertice a vertice pelo mais proximo no repouso).
O GLB de producao (sem animacao) e feito pelo 47_exportar_rig.py. Uso:
blender -b <rig.blend> -P 55_validar_reimport.py -- <glb_teste> <relatorio.json>"""
import bpy, sys, os, math, json
import numpy as np
from mathutils import Euler
from mathutils.kdtree import KDTree
A = sys.argv[sys.argv.index("--") + 1:]; GLB, JS = os.path.abspath(A[0]), os.path.abspath(A[1]); os.makedirs(os.path.dirname(GLB), exist_ok=True)
sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; PELE = bpy.data.objects["Bufalo_Colossal"]
POSES = [("repouso", {}),
         ("carga_cabeca_baixa", {"Pescoco": (18, 0, 0), "Pescoco2": (15, 0, 0), "Cabeca": (12, 0, 0), "Coluna3": (4, 0, 0)}),
         ("cabeca_virada", {"Pescoco": (0, 0, 18), "Pescoco2": (0, 0, 16), "Cabeca": (0, 0, 8)}),
         ("cabeca_virada_outro_lado", {"Pescoco": (0, 0, -18), "Pescoco2": (0, 0, -16), "Cabeca": (0, 0, -8)}),
         ("boca_aberta", {"Mandibula": (24, 0, 0)}),
         ("pata_dianteira_erguida", {"BracoE": (-35, 0, 0), "AntebracoE": (75, 0, 0), "CanelaE": (35, 0, 0), "QuartelaE": (20, 0, 0)}),
         ("pata_dianteira_erguida_D", {"BracoD": (-35, 0, 0), "AntebracoD": (75, 0, 0), "CanelaD": (35, 0, 0), "QuartelaD": (20, 0, 0)}),
         ("pata_traseira_flexionada", {"CoxaD": (30, 0, 0), "PernaD": (-45, 0, 0), "CanelaTrasD": (40, 0, 0)}),
         ("pata_traseira_flexionada_E", {"CoxaE": (30, 0, 0), "PernaE": (-45, 0, 0), "CanelaTrasE": (40, 0, 0)}),
         ("cauda", {"Cauda1": (0, 0, 15), "Cauda2": (0, 0, 20), "Cauda3": (0, 0, 20), "Cauda4": (0, 0, 20)})]
act = bpy.data.actions.new("Teste_Deformacao"); arm.animation_data_create(); arm.animation_data.action = act
for pb in arm.pose.bones: pb.rotation_mode = "XYZ"
def malha(obj):
    dg = bpy.context.evaluated_depsgraph_get(); ev = obj.evaluated_get(dg); m = ev.to_mesh(); c = np.array([tuple(obj.matrix_world @ v.co) for v in m.vertices]); ev.to_mesh_clear(); return c
ORIG = []
for q, (nome, rots) in enumerate(POSES):
    for pb in arm.pose.bones: pb.rotation_euler = (0, 0, 0)
    for b, r in rots.items(): arm.pose.bones[b].rotation_euler = Euler([math.radians(a) for a in r], "XYZ")
    for pb in arm.pose.bones: pb.keyframe_insert("rotation_euler", frame=q); pb.keyframe_insert("location", frame=q)
for q in range(len(POSES)): sc.frame_set(q); ORIG.append(malha(PELE))
sc.frame_start, sc.frame_end = 0, len(POSES) - 1
for o in sc.objects: o.select_set(o.name in ("Bufalo_Rig", "Bufalo_Colossal", "Bufalo_Colossal_Rigidos"))
bpy.context.view_layer.objects.active = arm
bpy.ops.export_scene.gltf(filepath=GLB, export_format="GLB", use_selection=True, export_animations=True, export_yup=True, export_skins=True,
                          export_all_influences=False, export_materials="NONE", export_frame_range=True, export_force_sampling=True, export_animation_mode="ACTIONS")
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=GLB)
sc = bpy.context.scene; P2 = next(o for o in sc.objects if o.type == "MESH" and o.name.startswith("Bufalo_Colossal") and "Rigidos" not in o.name)
a2 = next(o for o in sc.objects if o.type == "ARMATURE")
acts = [a for a in bpy.data.actions]; print("ACOES reimportadas", [a.name for a in acts])
if a2.animation_data is None: a2.animation_data_create()
if a2.animation_data.action is None and acts: a2.animation_data.action = acts[0]
fr0 = int(a2.animation_data.action.frame_range[0]) if a2.animation_data.action else 0
sc.frame_set(fr0); R0 = malha(P2)
kd = KDTree(len(ORIG[0]))
for i, c in enumerate(ORIG[0]): kd.insert(c, i)
kd.balance(); mapa = np.array([kd.find(c)[1] for c in R0]); dmap = np.array([kd.find(c)[2] for c in R0])
rel = {"glb_teste": GLB, "acao": a2.animation_data.action.name if a2.animation_data.action else None, "erro_mapeamento_repouso_max": round(float(dmap.max()), 6), "poses": {}}
for q, (nome, _) in enumerate(POSES):
    sc.frame_set(fr0 + q); R = malha(P2); d = np.linalg.norm(R - ORIG[q][mapa], axis=1)
    rel["poses"][nome] = {"desvio_max": round(float(d.max()), 4), "desvio_medio": round(float(d.mean()), 5), "p99": round(float(np.percentile(d, 99)), 4)}
    print("REIMPORT", nome, rel["poses"][nome], flush=True)
json.dump(rel, open(JS, "w"), indent=1); print("VALIDAR_OK")
