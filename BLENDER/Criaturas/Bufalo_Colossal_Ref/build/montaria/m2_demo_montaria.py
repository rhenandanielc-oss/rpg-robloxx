"""Montaria M2 (10/11/2026): DEMONSTRACAO da subida e da descida da sela do Bufalo Colossal pelos dois lados, com o manequim de
TESTE (proporcoes aproximadas do R15; modulo manequim_r15.py do Crocodilo, so importado; nao e rig R15 validado nem animacao
publicada). Adaptado do m2_demo_montaria.py do Urso v2 (aprovado). O bufalo toca Bufalo_Montar_E/D e Bufalo_Desmontar_E/D
(build/montaria/clipes_montaria.py: ele DEITA); o manequim e animado por alvos (quadril, maos, pes) com IK e assado em FK.
Apoios (jarrete, joelho e coxa da traseira dobrada, borda da aba, argola da cilha, alca) sao pontos medidos na pele/sela do
bufalo deitado e acompanham o osso. Lado E = x+ do bufalo, lado D = x-.
Subida (o assento do bufalo deitado fica a ~9,9: nao se sobe do chao): dois passos ate a traseira dobrada; o bufalo deita;
o pe da frente sobe no JARRETE (no chao, ~2), o de tras no JOELHO/coxa (~4); as maos agarram a argola da cilha e a borda da
aba; o corpo sobe encostado no flanco; a perna de tras passa pela garupa; senta; o bufalo levanta com ele.
Descida: o mesmo caminho ao contrario (como se desce de um apoio alto) e dois passos para longe.
Uso: blender -b montaria/Bufalo_M1_sela.blend -P build/montaria/m2_demo_montaria.py -- <clipes_montaria.blend> <saida.blend> <saida_qa.json>"""
import bpy, sys, os, json, math
import numpy as np
from mathutils import Vector as V, Matrix as M, Quaternion as Q
from mathutils.bvhtree import BVHTree
RAIZ = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, RAIZ)
sys.path.insert(0, os.path.abspath(os.path.join(RAIZ, "..", "..", "..", "Crocodilo_Primordial_Ref", "scripts")))
import manequim_r15 as mq
import m1_sela_bufalo as sl
DZ_EXTRA = 0.10
A = sys.argv[sys.argv.index("--") + 1:]
sc = bpy.context.scene; FPS = 30; sc.render.fps = FPS
arm = bpy.data.objects["Bufalo_Rig"]; sela = bpy.data.objects[sl.NOME]; arm.animation_data_create()
CORPO = [bpy.data.objects["Bufalo_Colossal"]]; RIGIDOS = bpy.data.objects["Bufalo_Colossal_Rigidos"]
for pb in arm.pose.bones:
    for c in pb.constraints: c.mute = True
SENT = {tuple(k.split("|")): tuple(v) for k, v in json.loads(sela["sentado"]).items()}
mq.SENTADO = dict(SENT)
for lado_ in ("LeftFoot", "RightFoot"):
    x_, y_, z_ = SENT[("IK", lado_)]; mq.SENTADO[("IK", lado_)] = (x_, y_, z_ - DZ_EXTRA)
NOMES = ("Bufalo_Montar_E", "Bufalo_Montar_D", "Bufalo_Desmontar_E", "Bufalo_Desmontar_D")
with bpy.data.libraries.load(os.path.abspath(A[0])) as (src, dst): dst.actions = [n for n in src.actions if n in NOMES]
for a_ in dst.actions: a_.use_fake_user = True
XC = sl.XC
def bufalo_quadro(nome, t):
    arm.animation_data.action = bpy.data.actions["Bufalo_" + nome]; sc.frame_set(1 + int(round(t * FPS))); bpy.context.view_layer.update()
def zerar_bufalo():
    arm.animation_data.action = None
    for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
    bpy.context.view_layer.update()
zerar_bufalo()
def bvh_obj(o):
    dg = bpy.context.evaluated_depsgraph_get(); vs, fs = [], []
    for o_ in (o if isinstance(o, (list, tuple)) else [o]):
        ev = o_.evaluated_get(dg); m = ev.to_mesh(); W = o_.matrix_world; k = len(vs)
        vs += [W @ v.co for v in m.vertices]; fs += [tuple(i + k for i in p.vertices) for p in m.polygons]; ev.to_mesh_clear()
    return BVHTree.FromPolygons(vs, fs)
lo = CORPO
hit = bvh_obj(sela).ray_cast(V((XC, sl.ASSENTO_Y, 24)), V((0, 0, -1))); Z_Q = hit[0].z + sl.DZ_QUADRIL + DZ_EXTRA
OSSO = "Coluna1"; BL = arm.data.bones[OSSO].matrix_local; Q_REP = V((XC, sl.ASSENTO_Y, Z_Q))
def assento():
    return arm.matrix_world @ arm.pose.bones[OSSO].matrix @ BL.inverted() @ M.Translation(Q_REP)
print("ASSENTO quadril", [round(c, 3) for c in Q_REP])
def herm(t, pts):
    if t <= pts[0][0]: return pts[0][1]
    if t >= pts[-1][0]: return pts[-1][1]
    for i in range(len(pts) - 1):
        (t0, p0), (t1, p1) = pts[i], pts[i + 1]
        if t <= t1: break
    def tg(j):
        if j <= 0 or j >= len(pts) - 1: return p0 * 0
        return (pts[j + 1][1] - pts[j - 1][1]) / (pts[j + 1][0] - pts[j - 1][0])
    h = t1 - t0; u = (t - t0) / h; m0, m1 = tg(i) * h, tg(i + 1) * h
    return (2 * u ** 3 - 3 * u ** 2 + 1) * p0 + (u ** 3 - 2 * u ** 2 + u) * m0 + (-2 * u ** 3 + 3 * u ** 2) * p1 + (u ** 3 - u ** 2) * m1
def s_(x): x = max(0.0, min(1.0, x)); return x * x * (3 - 2 * x)
def Rz(g): return Q(V((0, 0, 1)), math.radians(g))
def Rx(g): return Q(V((1, 0, 0)), math.radians(g))
def passo(t, t0, t1, a, b, alt=0.45):
    u = s_((t - t0) / (t1 - t0)); p = a.lerp(b, u); p.z += alt * math.sin(math.pi * u); return p
def apoio(o_alvo, p_mundo, osso):
    bvh = bvh_obj(o_alvo); loc, nor, _, _ = bvh.find_nearest(p_mundo)
    if nor.dot(p_mundo - loc) < 0: nor = -nor                                  # normal para o lado de onde se chega (fora)
    pb = arm.pose.bones[osso]; Mb = arm.matrix_world @ pb.matrix
    return (osso, Mb.inverted() @ loc, (Mb.inverted().to_3x3() @ nor).normalized())
def apoio_raio(o_alvo, s, y, z, osso):
    """ponto da superficie visto DE FORA (raio horizontal vindo do lado s): mede a borda externa, simetrico nos dois lados"""
    bvh = bvh_obj(o_alvo); hit = bvh.ray_cast(V((XC + s * 14.0, y, z)), V((-s, 0, 0)))
    if not hit[0]: return apoio(o_alvo, V((XC + s * 2.0, y, z)), osso)
    pb = arm.pose.bones[osso]; Mb = arm.matrix_world @ pb.matrix; n_ = hit[1] if hit[1].x * s > 0 else -hit[1]   # normal para FORA
    return (osso, Mb.inverted() @ hit[0], (Mb.inverted().to_3x3() @ n_).normalized())
def no_osso(ap, d=0.0):
    osso, p, n = ap; Mb = arm.matrix_world @ arm.pose.bones[osso].matrix
    return Mb @ p + (Mb.to_3x3() @ n).normalized() * d
def q_apoio(ap, R):
    osso, p, n = ap; Mb = arm.matrix_world @ arm.pose.bones[osso].matrix
    return V((0, 0, 1)).rotation_difference((Mb.to_3x3() @ n).normalized()) @ R
def q_mao(ap, R, lado_m):
    """M3c: mao apoiada. Em superficie de topo (aba/alca, normal para cima) mantem q_apoio (aprovado). Em PAREDE (flanco, borda
    lateral da manta, coxa; |n.z| < 0,7) a PALMA encosta na superficie e os DEDOS apontam para cima: com q_apoio o eixo do osso
    da mao (punho -> dedos = -Z local) ficava ao longo de -normal e a ponta dos dedos entrava 0,41 no flanco."""
    osso, p, n = ap; Mb = arm.matrix_world @ arm.pose.bones[osso].matrix; n_ = (Mb.to_3x3() @ n).normalized()
    if abs(n_.z) >= 0.7: return q_apoio(ap, R)
    up = (V((0, 0, 1)) - n_ * n_.z).normalized()          # tangente "para cima" na parede
    sl = 1 if lado_m == "Left" else -1
    X = n_ * sl; Zl = -up; Y = Zl.cross(X).normalized(); X = Y.cross(Zl).normalized()      # palma (-X do lado Left) contra a parede
    return M((X, Y, Zl)).transposed().to_quaternion()
MAO = 0.55; TORN = 0.33                                # mao 0,45 fora da superficie (0,33 deixava o antebraco dentro do flanco)
BV = {"q": None, "bvh": None}
def flanco(s, y, z):
    q = (sc.frame_current, arm.animation_data.action.name if arm.animation_data.action else "")
    if BV["q"] != q: BV["bvh"] = bvh_obj(lo); BV["q"] = q
    hit = BV["bvh"].ray_cast(V((XC + s * 14.0, y, z)), V((-s, 0, 0))); return hit[0].x if hit[0] else XC
def fora(p, s, folga=0.62):
    fx = [flanco(s, p.y + d, p.z + dz) for d in (-0.45, 0.0, 0.45) for dz in (-0.25, 0.1)]
    f_ = max(fx) if s > 0 else min(fx)
    return V((max(p.x, f_ + folga), p.y, p.z)) if s > 0 else V((min(p.x, f_ - folga), p.y, p.z))
def livre(P, psi, tronco, cabeca, alvos_):
    R = Rz(psi); Mp = M.Translation(P) @ R.to_matrix().to_4x4()
    est = {"pelve": Mp, "tronco": tronco, "cabeca": cabeca, "alvos": {}}
    for lado, s in (("Left", 1), ("Right", -1)):
        est["alvos"][("Polo", lado + "Foot")] = (Mp @ V((0.6 * s, -3.0, 0.8)), R)
        est["alvos"][("Polo", lado + "Hand")] = (Mp @ V((2.2 * s, 2.0, 1.5)), R)
    for k, v in alvos_.items(): est["alvos"][k] = v
    return est
def solto(Mp, lado): s = 1 if lado == "Left" else -1; return Mp @ V((1.55 * s, 0.05, 0.1))
# ------------------------------------------------------------------ apoios medidos no bufalo DEITADO (t = 5,0 s), por lado
T_BAIXO = 5.0
AP = {}; INFO = {}
for lado_l, s in (("E", 1), ("D", -1)):
    bufalo_quadro("Montar_" + lado_l, T_BAIXO); q_ = assento().translation
    PBn = arm.pose.bones; jar = arm.matrix_world @ PBn["CanelaTras" + lado_l].head; joe = arm.matrix_world @ PBn["Perna" + lado_l].head
    AP[lado_l] = {
        "jarrete": apoio(lo, jar + V((s * 1.2, 0.0, 0.9)), "CanelaTras" + lado_l),          # topo do jarrete (no chao, atras)
        "joelho": apoio(lo, joe + V((s * 1.6, 0.2, 1.4)), "Perna" + lado_l),                 # joelho/coxa da traseira dobrada
        "flanco": apoio_raio(lo, s, 5.6, 6.4, "Coluna1"),                                     # flanco alto (pe do cavaleiro encosta)
        "cilha": apoio_raio(sela, s, q_.y - 1.1, q_.z - 1.4, OSSO),                          # borda da manta atras da cilha (r2: na cilha a mao entrava na capa de pelo do lado E)
        "aba": apoio_raio(sela, s, q_.y + 0.5, q_.z - 0.75, OSSO),                           # borda externa da manta/aba
        "alca": apoio(sela, q_ + V((s * 0.18, -1.2, 0.45)), OSSO),                          # alca de chifre
    }
    INFO[lado_l] = {"quadril_sentado": [round(c, 2) for c in q_], **{k: [round(c, 2) for c in no_osso(v)] for k, v in AP[lado_l].items()}}
    print("APOIOS", lado_l, INFO[lado_l])
T_CH, T_SUB0, T_SUB1 = 1.5, 4.40, 6.35      # chega ao lado; inicio e fim da subida (o bufalo fica deitado de 4,3 a 7,0)
def subida(tau, lado_l):
    """estado livre do manequim durante a subida, tau 0..1 (o bufalo esta deitado e parado)"""
    s = 1 if lado_l == "E" else -1; ap = AP[lado_l]; psi0 = -90.0 * s
    frente, tras = ("Left", "Right") if s > 0 else ("Right", "Left")
    def L(x, y, z): return V((XC + s * x, y, z))
    jar = no_osso(ap["jarrete"]); joe = no_osso(ap["joelho"]); fl = no_osso(ap["flanco"]); ci = no_osso(ap["cilha"]); ab = no_osso(ap["aba"])
    S = mq.estado_sentado(assento()); Ms = S["pelve"]
    chao = L(6.4, jar.y - 0.9, 2.0)
    # r2: corpo mais afastado do flanco enquanto sobe (com 0,9 a mao e o antebraco da frente entravam 0,9 na pelagem do lado E)
    P = herm(tau, [(0.0, chao), (0.12, chao + V((0, 0, -0.08))), (0.25, fora(jar + V((s * 1.2, -0.6, 1.9)), s, 1.25)),
                   (0.42, fora(joe + V((s * 1.2, -0.4, 2.1)), s, 1.25)), (0.60, fora(fl + V((s * 0.9, -0.2, 1.3)), s, 1.25)),
                   (0.76, fora(ab + V((s * 0.4, 0.4, 0.5)), s, 0.5)), (0.88, Ms.translation + V((s * 0.8, 0.15, 0.6))),
                   (0.95, Ms.translation + V((0, 0, 0.12))), (1.0, Ms.translation)])
    psi = herm(tau, [(0.0, psi0), (0.70, psi0), (0.86, psi0 * 0.4), (0.97, 0.0)])
    tronco = herm(tau, [(0.0, 4.0), (0.12, 14.0), (0.25, 20.0), (0.42, 24.0), (0.60, 32.0), (0.76, 30.0), (0.88, 18.0), (1.0, 8.0)])   # M3c: menos inclinado em 0,25-0,42 (ombro encostava no flanco)
    cab = herm(tau, [(0.0, -14.0), (0.4, -8.0), (1.0, -5.0)])
    Mp = M.Translation(P) @ Rz(psi).to_matrix().to_4x4(); R = Rz(psi)
    # maos: argola da cilha (frente) e coxa (tras) -> borda da aba (as duas) -> a da frente passa para a alca
    def trilha_m(chaves, lado_m):
        ps = [(tk, (no_osso(v, MAO) if isinstance(v, tuple) else v)) for tk, v in chaves]
        qs = [(q_mao(v, R, lado_m) if isinstance(v, tuple) else R) for _, v in chaves]
        p = herm(tau, ps)
        for i in range(len(chaves) - 1):
            if tau <= chaves[i + 1][0]: return (p, qs[i].slerp(qs[i + 1], s_((tau - chaves[i][0]) / (chaves[i + 1][0] - chaves[i][0]))))
        return (p, qs[-1])
    sF = 1 if frente == "Left" else -1; sT = -sF
    # a mao da frente so alcanca a cilha depois de o pe subir no joelho (antes o braco esticado entrava no flanco)
    # M3c: as maos sobem em ARCO por fora, na altura do ombro (de pendurada direto para cima a trajetoria passava rente ao ombro e o
    # IK virava o cotovelo de uma vez: 2,9 studs em 2 quadros na mao de tras, quadros 138-140)
    mF = trilha_m([(0.0, solto(Mp, frente)), (0.05, Mp @ V((2.4 * sF, -1.0, 1.1))), (0.10, Mp @ V((1.1 * sF, -1.5, 2.4))), (0.22, ap["flanco"]), (0.27, ap["flanco"]),
                   # M3c: solta o flanco ANTES de o ombro passar da altura do apoio (segurando ate 0,34 o alvo ficava mais perto do
                   # ombro que o braco e o IK jogava a mao para baixo e para dentro do flanco: -0,41 nos dedos, quadro 152)
                   (0.32, no_osso(ap["flanco"], MAO).lerp(no_osso(ap["cilha"], MAO), 0.5) + V((s * 0.9, 0, 0.3))),   # mao passa POR FORA da capa
                   (0.38, ap["cilha"]), (0.52, ap["cilha"]), (0.60, ap["aba"]),   # M3c: estas 2 chaves estavam comentadas por engano na M3
                   (0.74, ap["aba"]), (0.86, ap["alca"]), (1.0, ap["alca"])], frente)
    # M3c: maos levantadas a >= 1,4 do ombro (mais perto o IK virava o cotovelo de uma vez)
    mT = trilha_m([(0.0, solto(Mp, tras)), (0.07, Mp @ V((2.4 * sT, -0.9, 1.0))), (0.14, Mp @ V((1.1 * sT, -1.4, 2.2))), (0.24, ap["joelho"]), (0.40, ap["joelho"]), (0.52, ap["aba"]), (1.0, ap["aba"])], tras)
    # pes: chao -> pe da frente no jarrete -> pe de tras no joelho -> pe da frente no flanco alto -> a perna de tras passa pela garupa
    gF = L(6.4, jar.y - 1.5, TORN); gT = L(6.5, jar.y - 0.2, TORN)
    def trilha_p(chaves, d=TORN + 0.35):                       # sola por cima do apoio (0,12 deixava a canela dentro do joelho)
        ps = [(tk, (no_osso(v, d) if isinstance(v, tuple) else v)) for tk, v in chaves]
        return (herm(tau, ps), R)
    pF = trilha_p([(0.0, gF), (0.10, gF), (0.16, jar + V((s * 1.0, -0.4, 1.0))), (0.22, ap["jarrete"]), (0.40, ap["jarrete"]),
                   (0.50, joe + V((s * 1.3, -0.2, 1.4))), (0.56, ap["joelho"]), (0.66, ap["joelho"]),
                   (0.71, fora(no_osso(ap["joelho"], TORN + 0.35).lerp(fl, 0.5) + V((s * 0.9, 0, 0.5)), s, 1.0)),   # M3c: pe passa por fora (cortava o flanco: -0,31)
                   (0.76, fora(fl + V((s * 1.0, -0.3, 0.8)), s, 0.9)), (1.0, S["alvos"][("IK", frente + "Foot")][0])])
    pT = trilha_p([(0.0, gT), (0.26, gT), (0.33, joe + V((s * 1.5, 0.3, 1.0))), (0.40, ap["joelho"]), (0.58, ap["joelho"])], TORN + 0.35)
    if tau > 0.58:                       # perna de tras passa pela garupa no referencial do quadril e desce do outro lado
        Lc = herm(tau, [(0.58, Mp.inverted() @ pT[0]), (0.70, V((0.7 * sT, 0.9, -0.9))), (0.80, V((1.0 * sT, 1.4, -0.3))), (0.88, V((1.7 * sT, 1.2, 0.3))),
                        (0.95, V((1.9 * sT, 0.3, -0.4))), (1.0, V((1.9 * sT, -0.5, -0.9)))])
        pT = (Mp @ Lc, R.slerp(R @ Rx(20), s_((tau - 0.58) / 0.15)))
    E = livre(P, psi, tronco, cab, {("IK", frente + "Hand"): mF, ("IK", tras + "Hand"): mT, ("IK", frente + "Foot"): pF, ("IK", tras + "Foot"): pT})
    E["alvos"][("Polo", frente + "Foot")] = (Mp @ (V((1.4 * sF, 2.5, 1.2)) if 0.15 < tau < 0.8 else V((0.6 * sF, -3.0, 0.8))), R)
    if tau < 0.42:            # M3c: cotovelo da mao da frente para FORA e para a frente (encostava na coxa traseira dobrada: -0,28;
        # e com o polo alto/atras o cotovelo virava de uma vez quando a mao passava acima do ombro)
        E["alvos"][("Polo", frente + "Hand")] = (Mp @ V((2.6 * sF, -1.6, 0.6)), R)
    if tau < 0.45:            # M3c: idem para a mao de tras (salto de 2,9 studs em 2 quadros, 138-140)
        E["alvos"][("Polo", tras + "Hand")] = (Mp @ V((2.6 * sT, -1.0, 0.6)), R)
    E["alvos"][("Polo", tras + "Foot")] = (Mp @ (V((2.0 * sT, -1.0, 2.0)) if tau > 0.55 else V((1.4 * sT, 2.5, 1.2)) if tau > 0.25 else V((0.6 * sT, -3.0, 0.8))), R)
    return mq.mistura(E, S, s_((tau - 0.93) / 0.07)), S
def chegada(t, lado_l, ida=True):
    """dois passos ate o ponto de subida (ida) ou para longe (volta, t relativo ao fim da descida)"""
    s = 1 if lado_l == "E" else -1; ap = AP[lado_l]; psi0 = -90.0 * s
    def L(x, y, z): return V((XC + s * x, y, z))
    jar = no_osso(ap["jarrete"]); frente, tras = ("Left", "Right") if s > 0 else ("Right", "Left")
    longe, perto = L(9.6, jar.y - 0.9, 2.0), L(6.4, jar.y - 0.9, 2.0)
    gF, gT = L(6.4, jar.y - 1.5, TORN), L(6.5, jar.y - 0.2, TORN); lF, lT = L(9.6, jar.y - 1.5, TORN), L(9.7, jar.y - 0.2, TORN)
    if ida: P = herm(t, [(0.0, longe), (T_CH, perto)]); pF = passo(t, 0.75, 1.35, lF, gF); pT = passo(t, 0.1, 0.7, lT, gT)
    else: P = herm(t, [(0.0, perto), (T_CH, longe)]); pF = passo(t, 0.1, 0.7, gF, lF); pT = passo(t, 0.75, 1.35, gT, lT)
    R = Rz(psi0)
    return livre(P, psi0, 4.0, -14.0 if ida else -8.0, {("IK", frente + "Hand"): (solto(M.Translation(P) @ R.to_matrix().to_4x4(), frente), R),
                                                     ("IK", tras + "Hand"): (solto(M.Translation(P) @ R.to_matrix().to_4x4(), tras), R),
                                                     ("IK", frente + "Foot"): (pF, R), ("IK", tras + "Foot"): (pT, R)})
def montar(t, lado_l):
    if t < T_SUB0: return chegada(min(t, T_CH), lado_l, True)
    if t < T_SUB1: return subida((t - T_SUB0) / (T_SUB1 - T_SUB0), lado_l)[0]
    return mq.estado_sentado(assento())
T_DES0, T_DES1 = 4.45, 6.45
def desmontar(t, lado_l):
    if t < T_DES0: return mq.estado_sentado(assento())
    if t < T_DES1: return subida(1.0 - (t - T_DES0) / (T_DES1 - T_DES0), lado_l)[0]      # o mesmo caminho, ao contrario
    return chegada(min(t - T_DES1, T_CH), lado_l, False)
# ------------------------------------------------------------------ assar em FK + medicoes (como no Urso)
amo = mq.amostras_partes(0.2)
DOBRA_JOELHO = float(os.environ.get("S2_DOBRA", "15"))
col = bpy.data.collections.new("TESTE_Montaria_M2"); sc.collection.children.link(col)
ra, ob, alvos = mq.criar(col)
def assar(nome_acao, clipe, fn, dur):
    nq = int(round(dur * FPS)) + 1; poses = []; med = []; prev = None
    for qi in range(nq):
        t = qi / FPS
        if clipe: bufalo_quadro(clipe, t)
        else: zerar_bufalo()
        for pb in ra.pose.bones:
            for c in pb.constraints: c.mute = False
        mq.aplicar(ra, alvos, fn(t))
        for lado_ in ("Left", "Right"):
            ra.pose.bones[lado_ + "LowerLeg"].rotation_quaternion = Q(V((1, 0, 0)), math.radians(DOBRA_JOELHO))
        bpy.context.view_layer.update()
        poses.append({pb.name: ra.convert_space(pose_bone=pb, matrix=pb.matrix, from_space="POSE", to_space="LOCAL").copy() for pb in ra.pose.bones})
        bvh = bvh_obj(lo + [RIGIDOS]); fo = mq.folgas(ra, amo, bvh)
        bs = BVHTree.FromObject(sela, bpy.context.evaluated_depsgraph_get()); fs = mq.folgas(ra, amo, bs, Minv=sela.matrix_world.inverted(), raio=3.0, passo=2)
        pel = ra.matrix_world @ ra.pose.bones["LowerTorso"].head
        sola = min((ra.matrix_world @ ra.pose.bones[f].matrix @ ra.data.bones[f].matrix_local.inverted() @ V(p)).z for f in ("LeftFoot", "RightFoot") for p in amo[f])
        vel = (pel - prev).length * FPS if prev is not None else 0.0; prev = pel.copy()
        med.append({"q": qi + 1, "t": round(t, 3), "folga_bufalo": fo, "folga_sela": fs, "quadril": [round(c, 3) for c in pel], "vel_quadril": round(vel, 2), "sola_min_z": round(sola, 3)})
    for pb in ra.pose.bones:
        for c in pb.constraints: c.mute = True
    if not ra.animation_data: ra.animation_data_create()
    act = bpy.data.actions.get(nome_acao) or bpy.data.actions.new(nome_acao); ra.animation_data.action = act
    for qi, pose in enumerate(poses):
        for pb in ra.pose.bones:
            m = pose[pb.name]; pb.rotation_quaternion = m.to_quaternion(); pb.location = m.translation
            pb.keyframe_insert("rotation_quaternion", frame=qi + 1); pb.keyframe_insert("location", frame=qi + 1)
    act.use_fake_user = True; act["demonstracao"] = "manequim R15 aproximado, nao publicado"; act["clipe_bufalo"] = clipe or "(repouso)"
    ra.animation_data.action = None
    return med
QA = {}
QA["Sentado"] = assar("DEMO_Cav_Sentado", None, lambda t: mq.estado_sentado(assento()), 0.0)
DUR_MONT = 10.8                                         # = T_SOBE1 (7,0) + DUR_LEVANTAR (3,8) em clipes_montaria.py
for lado_l in ("E", "D"):
    QA["Montar_" + lado_l] = assar("DEMO_Cav_Montar_" + lado_l, "Montar_" + lado_l, lambda t, l=lado_l: montar(t, l), DUR_MONT)
    QA["Desmontar_" + lado_l] = assar("DEMO_Cav_Desmontar_" + lado_l, "Desmontar_" + lado_l, lambda t, l=lado_l: desmontar(t, l), DUR_MONT)
resumo = {}
for k, med in QA.items():
    r = {"folga_bufalo_min": {}, "folga_sela_min": {}}
    for m in med:
        for nm, v in m["folga_bufalo"].items():
            if nm not in r["folga_bufalo_min"] or v < r["folga_bufalo_min"][nm][0]: r["folga_bufalo_min"][nm] = (v, m["q"])
        for nm, v in m["folga_sela"].items():
            if nm not in r["folga_sela_min"] or v < r["folga_sela_min"][nm][0]: r["folga_sela_min"][nm] = (v, m["q"])
    r["vel_quadril_max"] = max(m["vel_quadril"] for m in med); r["sola_min_z"] = min(m["sola_min_z"] for m in med)
    resumo[k] = r; print("QA_DEMO", k, json.dumps(r), flush=True)
zerar_bufalo(); ra.animation_data.action = bpy.data.actions["DEMO_Cav_Sentado"]
sc["m2"] = "cena de TESTE: bufalo + sela M1 + manequim R15 aproximado; acoes DEMO_Cav_* = demonstracao"
json.dump({"resumo": resumo, "quadros": QA, "assento_quadril": list(Q_REP), "apoios": INFO}, open(A[2], "w"))
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(A[1])); print("DEMO_OK")
