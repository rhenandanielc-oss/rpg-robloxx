"""Pose neutra: endireita a cabeca (o Meshy copiou a cabeca virada para a camera da foto).
Busca guinada (Z), rolagem (eixo Y) e deslocamento lateral que maximizam a simetria espelhada da cabeca (y < Y_CAB),
girando em torno de um pivo no pescoco. Aplica com peso suave: 1 na cabeca, 0 atras de Y_FIM, e na faixa de
transicao o peso tambem cai com a distancia lateral ao eixo do pescoco (protege os flancos da capa).
Uso: blender -b <entrada.blend> -P 09_endireitar_cabeca.py -- <saida.blend> <saida.json> [cascas.json lim_sat]"""
import bpy, sys, math, json
import numpy as np
from mathutils import Vector, Matrix, kdtree
A = sys.argv[sys.argv.index("--") + 1:]; SAIDA, JS = A[0], A[1]
ob = bpy.data.objects["Bufalo_Meshy"]; me = ob.data; n = len(me.vertices)
C = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
# cascas de chifre (pouca saturacao na cabeca; ver 11_cascas.py) ficam FORA da medida de simetria: os dois chifres do
# Meshy sao assimetricos e puxariam o ajuste. Lista em A[2] (json de cascas) com limite A[3].
CHIFRE = np.zeros(n, bool)
if len(A) > 3:
    tab = json.load(open(A[2])); lim = float(A[3]); cs = np.empty(n, np.int32); me.attributes["Casca"].data.foreach_get("value", cs)
    sel = np.array([c["sat"] < lim and c["max"][1] < -6.0 and c["min"][2] > 5.5 for c in tab]); CHIFRE = sel[cs]
    print("CHIFRE verts excluidos da simetria", int(CHIFRE.sum()))
y0 = C[:, 1].min()
Y_CAB, Y_INI, Y_FIM = y0 + 4.0, y0 + 4.0, y0 + 7.0          # cabeca inteira a frente de Y_CAB; transicao ate Y_FIM
cab = C[(C[:, 1] < Y_CAB) & ~CHIFRE]
PIV = np.array([0.0, Y_FIM - 0.5, float(np.median(cab[:, 2]))], np.float32)
print("CABECA verts", len(cab), "pivo", PIV.round(2), "Y_CAB %.2f Y_FIM %.2f" % (Y_CAB, Y_FIM))
rng = np.random.default_rng(1); amostra = cab[rng.choice(len(cab), min(len(cab), 12000), replace=False)]
def transformar(P, yaw, rol, dx):
    Rz = np.array([[math.cos(yaw), -math.sin(yaw), 0], [math.sin(yaw), math.cos(yaw), 0], [0, 0, 1]], np.float32)
    Ry = np.array([[math.cos(rol), 0, math.sin(rol)], [0, 1, 0], [-math.sin(rol), 0, math.cos(rol)]], np.float32)
    Q = (P - PIV) @ (Rz @ Ry).T + PIV; Q[:, 0] += dx; return Q
def assimetria(yaw, rol, dx):
    Q = transformar(amostra, yaw, rol, dx); kd = kdtree.KDTree(len(Q))
    for i, p in enumerate(Q): kd.insert(p, i)
    kd.balance(); tot = 0.0
    for p in Q: tot += kd.find((-p[0], p[1], p[2]))[2]
    return tot / len(Q)
p = [0.0, 0.0, 0.0]; passo = [math.radians(8), math.radians(4), 0.6]; melhor = assimetria(*p)
print("INICIAL assimetria %.4f" % melhor, flush=True)
for r in range(10):
    mel = False
    for i in range(3):
        for s in (1, -1):
            q = list(p); q[i] += s * passo[i]; v = assimetria(*q)
            if v < melhor: melhor, p, mel = v, q, True
    print("RODADA", r, "assim %.4f yaw %.2f rol %.2f dx %.3f" % (melhor, math.degrees(p[0]), math.degrees(p[1]), p[2]), flush=True)
    if not mel: passo = [x * 0.5 for x in passo]
# peso suave
t = np.clip((Y_FIM - C[:, 1]) / (Y_FIM - Y_INI), 0, 1); w = t * t * (3 - 2 * t)
lat = np.sqrt((C[:, 0] - 0) ** 2 + (C[:, 2] - PIV[2]) ** 2)
radial = np.clip((7.0 - lat) / 3.0, 0, 1); radial = radial * radial * (3 - 2 * radial)
w = np.where(C[:, 1] < Y_INI, 1.0, w * radial).astype(np.float32)
N = C + (transformar(C, *p) - C) * w[:, None]
me.vertices.foreach_set("co", N.ravel()); me.update()
json.dump({"yaw_graus": math.degrees(p[0]), "rolagem_graus": math.degrees(p[1]), "dx": p[2], "assimetria_media_inicial": assimetria(0, 0, 0),
           "assimetria_media_final": melhor, "pivo": PIV.tolist(), "Y_CAB": float(Y_CAB), "Y_FIM": float(Y_FIM)}, open(JS, "w"), indent=1)
bpy.ops.wm.save_as_mainfile(filepath=SAIDA)
print("ENDIREITADO_OK", SAIDA)
