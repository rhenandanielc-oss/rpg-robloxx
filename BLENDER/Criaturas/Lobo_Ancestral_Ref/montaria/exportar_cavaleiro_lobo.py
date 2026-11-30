"""20/11 - Montaria do Lobo Ancestral no Studio "igual ao Blender" (decisao do usuario 20/11). Exporta o cavaleiro de TESTE
aprovado em 10/11 (manequim R15 aproximado, acoes DEMO_Cav_Montar_E/D, DEMO_Cav_Desmontar_E/D, DEMO_Cav_Sentado de
LA_M2_montaria.blend) para o Roblox. Adaptado de Crocodilo_Primordial_Ref/scripts/exportar_cavaleiro.py (aprovado 20/11).
Por quadro (15 qps): centro da caixa LowerTorso e rotacao (delta ao repouso, eixos do mundo) de cada parte R15, no espaco
do osso Raiz do lobo convertido para Roblox. O Studio soma o offset Raiz->pivo medido no modelo (RAIZ_R passado na linha
de comando). Eixos: Blender (x, y, z) -> Roblox (-x, z, y).
Uso: blender -b montaria/LA_M2_montaria.blend -P montaria/exportar_cavaleiro_lobo.py -- <saida.json> [rx ry rz]"""
import bpy, sys, os, json
from mathutils import Vector as V, Matrix as Mx
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "Crocodilo_Primordial_Ref", "scripts")))
import manequim_r15 as mq
A = sys.argv[sys.argv.index("--") + 1:]; OUT = A[0]
RAIZ_R = V(tuple(float(x) for x in A[1:4])) if len(A) >= 4 else V((0, 0, 0))
sc = bpy.context.scene
ra = bpy.data.objects[mq.NOME + "_Rig"]
arm = bpy.data.objects["Lobo_Ancestral_Rig"]
print("OSSOS_RAIZ", [b.name for b in arm.data.bones if b.parent is None])
raiz = arm.data.bones.get("Raiz") or [b for b in arm.data.bones if b.parent is None][0]
MAP = Mx(((-1, 0, 0), (0, 0, 1), (0, 1, 0)))
RAIZ_B = arm.matrix_world @ raiz.head_local
print("RAIZ_B", tuple(round(v, 4) for v in RAIZ_B), "osso", raiz.name)
def pos_r(p): return MAP @ (V(p) - RAIZ_B) + RAIZ_R
def rot_r(R3): return MAP @ R3 @ MAP.transposed()
ACOES = {"Montar_E": "DEMO_Cav_Montar_E", "Montar_D": "DEMO_Cav_Montar_D", "Desmontar_E": "DEMO_Cav_Desmontar_E",
         "Desmontar_D": "DEMO_Cav_Desmontar_D", "Sentado": "DEMO_Cav_Sentado"}
print("ACOES_DEMO", [a.name for a in bpy.data.actions if a.name.startswith("DEMO_Cav")])
arm.animation_data.action = None if arm.animation_data else None
PASSO = 2
res = {"fps": 30 / PASSO, "partes": list(mq.PARTES.keys()), "acoes": {}, "origem": "LA_M2_montaria.blend (M2 r3/M4 aprovados 10/11)",
       "raiz_r": [RAIZ_R.x, RAIZ_R.y, RAIZ_R.z]}
for nome, acao in ACOES.items():
    if acao not in bpy.data.actions: print("FALTA", acao); continue
    act = bpy.data.actions[acao]
    if not ra.animation_data: ra.animation_data_create()
    ra.animation_data.action = act
    if act.slots: ra.animation_data.action_slot = act.slots[0]
    f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
    quadros = []
    for f in range(f0, f1 + 1, PASSO):
        sc.frame_set(f); bpy.context.view_layer.update()
        q = {}; lt = None
        for nm in mq.PARTES:
            pb = ra.pose.bones[nm]; bo = ra.data.bones[nm]
            W = ra.matrix_world @ pb.matrix; Wr = ra.matrix_world @ bo.matrix_local
            Rd = (W.to_3x3().normalized() @ Wr.to_3x3().normalized().inverted())
            qq = rot_r(Rd).to_quaternion()
            q[nm] = [round(qq.x, 4), round(qq.y, 4), round(qq.z, 4), round(qq.w, 4)]
            if nm == "LowerTorso":
                lt = pos_r(W @ (Wr.inverted() @ (ra.matrix_world @ V(mq.PARTES[nm][4]))))
        quadros.append({"lt": [round(lt.x, 3), round(lt.y, 3), round(lt.z, 3)], "r": q})
    res["acoes"][nome] = {"quadros": quadros, "dur": (f1 - f0) / 30.0}
    print("ACAO", nome, len(quadros), "quadros, dur", (f1 - f0) / 30.0, "LT ini", quadros[0]["lt"], "fim", quadros[-1]["lt"], flush=True)
json.dump(res, open(OUT, "w"), separators=(",", ":"))
print("CAVALEIRO_OK", OUT)
