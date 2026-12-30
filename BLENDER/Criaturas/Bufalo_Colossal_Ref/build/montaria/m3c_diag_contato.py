"""Montaria M3c (10/11): diagnostico do pior contato cavaleiro x bufalo na subida (so leitura). Reproduz a medida de m2_qa.json
(manequim_r15.folgas: pontos a cada 0,2 stud na superficie de cada caixa do manequim; distancia ao ponto mais proximo da malha
DEFORMADA do bufalo naquele quadro, com sinal negativo quando o ponto esta DENTRO da malha fechada por paridade de 2 raios).
Para o ponto mais fundo de cada parte informa: posicao, profundidade, sub-regiao da parte (palma/dorso/punho/dedos, antebraco/
cotovelo), osso dominante e posicao de REPOUSO do vertice mais proximo do bufalo e a cor do albedo naquele ponto (classificacao
visual aproximada: capa ocre/laranja x pelo curto escuro). Unidade: stud (1 unidade do Blender = 1 stud).
Uso: blender -b <cena_montaria.blend> -P m3c_diag_contato.py -- <saida.json> <clipe> <q0> <q1> [partes]"""
import bpy, sys, os, json, math
import numpy as np
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
RAIZ = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.abspath(os.path.join(RAIZ, "..", "..", "..", "Crocodilo_Primordial_Ref", "scripts")))
import manequim_r15 as mq
A = sys.argv[sys.argv.index("--") + 1:]; OUT = A[0]; CL = A[1]; Q0, Q1 = int(A[2]), int(A[3])
PARTES = (A[4] if len(A) > 4 else "LeftHand,LeftLowerArm,LeftUpperArm,LeftLowerLeg,LeftFoot,RightHand,RightLowerArm,RightUpperArm,RightLowerLeg,RightFoot").split(",")
sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; ra = bpy.data.objects["TESTE_Manequim_R15aprox_Rig"]
for pb in arm.pose.bones:
    for c in pb.constraints: c.mute = True
for pb in ra.pose.bones:
    for c in pb.constraints: c.mute = True
CORPO = bpy.data.objects["Bufalo_Colossal"]; RIG = bpy.data.objects["Bufalo_Colossal_Rigidos"]
arm.animation_data.action = bpy.data.actions["Bufalo_" + CL]; ra.animation_data.action = bpy.data.actions["DEMO_Cav_" + CL]
gn = {g.index: g.name for g in CORPO.vertex_groups}
DOM = [(gn[max(v.groups, key=lambda g: g.weight).group] if v.groups else "") for v in CORPO.data.vertices]
REP = [tuple(v.co) for v in CORPO.data.vertices]
# albedo: imagem ligada a cor base do material do corpo
img = None
for n in CORPO.active_material.node_tree.nodes:
    if n.type == "TEX_IMAGE" and any(l.to_socket.name == "Base Color" for l in n.outputs["Color"].links): img = n.image
PX = np.array(img.pixels[:], dtype=np.float32).reshape(img.size[1], img.size[0], 4) if img else None
amo = mq.amostras_partes(0.2); res = []
def subregiao(nm, p):
    _, cab, cau, tam, cen = mq.PARTES[nm]; d = np.array(p) - np.array(cen); s = 1 if "Left" in nm else -1
    if nm.endswith("Hand"):
        if d[2] > 0.08: return "punho"
        if d[2] < -0.08: return "ponta dos dedos"
        return "palma" if d[0] * s < 0 else "dorso da mao"
    if nm.endswith("LowerArm"): return "cotovelo" if d[2] > 0.25 else ("antebraco (perto do punho)" if d[2] < -0.25 else "antebraco")
    if nm.endswith("UpperArm"): return "ombro" if d[2] > 0.3 else ("cotovelo" if d[2] < -0.3 else "braco")
    if nm.endswith("LowerLeg"): return "joelho" if d[2] > 0.25 else ("tornozelo" if d[2] < -0.25 else "canela")
    if nm.endswith("Foot"): return "sola" if d[2] < -0.1 else ("bico" if d[1] < -0.3 else "peito do pe")
    return "?"
for f in range(Q0, Q1 + 1):
    sc.frame_set(f); bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get(); ev = CORPO.evaluated_get(dg); me = ev.to_mesh()
    vs = [CORPO.matrix_world @ v.co for v in me.vertices]; fs = [tuple(p.vertices) for p in me.polygons]
    uvl = me.uv_layers.active.data; loops = [list(p.loop_indices) for p in me.polygons]
    uvs = [[tuple(uvl[li].uv) for li in lp] for lp in loops]; ev.to_mesh_clear()
    bvh = BVHTree.FromPolygons(vs, fs)
    for nm in PARTES:
        Mb = ra.matrix_world @ ra.pose.bones[nm].matrix @ ra.data.bones[nm].matrix_local.inverted(); pior = None
        for p in amo[nm]:
            w = Mb @ V(p); loc, nor, fi, d = bvh.find_nearest(w, 6.0)
            if loc is None: continue
            s_ = -d if mq.dentro(bvh, w) else d
            if pior is None or s_ < pior[0]: pior = (s_, p, w, loc, fi)
        if pior is None or pior[0] > -0.05: continue
        s_, p, w, loc, fi = pior
        vi = min(fs[fi], key=lambda i: (vs[i] - loc).length)
        cor = None
        if PX is not None:
            u, v = np.mean(uvs[fi], axis=0); cor = [round(float(c), 3) for c in PX[int(v % 1 * (PX.shape[0] - 1)), int(u % 1 * (PX.shape[1] - 1)), :3]]
        tipo = "capa (ocre/laranja)" if cor and cor[0] > 0.30 and cor[0] > 1.6 * cor[2] else "pelo curto (escuro)" if cor else "?"
        res.append({"quadro": f, "t": round((f - 1) / 30, 3), "parte": nm, "subregiao": subregiao(nm, p), "profundidade": round(s_, 3),
                    "ponto_mundo": [round(c, 2) for c in w], "superficie": [round(c, 2) for c in loc], "osso_bufalo": DOM[vi],
                    "vertice_repouso": [round(c, 2) for c in REP[vi]], "albedo": cor, "classe_visual": tipo})
for r in res: print("DIAG", json.dumps(r, ensure_ascii=False))
json.dump(res, open(OUT, "w", encoding="utf-8"), indent=1, ensure_ascii=False); print("DIAG_OK", len(res))
