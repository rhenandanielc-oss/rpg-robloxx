"""08/12 - Lote "Montar e descer com realismo" (Crocodilo Primordial P1).
Coreografia NOVA da subida/descida do cavaleiro R15 (substitui o manequim de blocos do Lote 5, que tinha cotovelos/joelhos
rigidos e membros saltando de pose em 1 quadro). Gera o mesmo formato do modulo CavaleiroCrocodilo (fps 15, lt = centro do
LowerTorso no espaco do pivo do crocodilo, r = rotacao de cada parte R15 nos eixos do crocodilo), entao o jogo nao muda.

- Esqueleto: juntas MEDIDAS no avatar R15 do teste (AnimationConstraint, 08/12): ombro, cotovelo, punho, quadril, joelho,
  tornozelo, cintura e pescoco com os mesmos Attachment0/1.
- Membros por IK analitico de 2 ossos (mao/pe no alvo, cotovelo/joelho para o lado do polo) -> as juntas DOBRAM.
- Apoios presos a superficie do crocodilo P1 (raios na malha avaliada do quadro): pe no topo do cotovelo da pata dianteira
  (decisao do usuario 08/12), maos nas abas/assento da sela; seguem o osso (sem deslizar) durante o apoio.
- Decisao do usuario 08/12: descer escorregando pelo flanco, segurando a sela, pousar com joelhos dobrados e so entao erguer.
- Duracoes iguais as atuais (Montar 4,0 s / 61 q; Desmontar 3,6 s / 55 q). Sentado = o mesmo do modulo atual (inalterado).
- Lado direito = mesma receita espelhada (x -> -x, Left <-> Right), com os apoios medidos no lado direito.
- Conferencia: interpenetracao das caixas R15 x malha (croc + sela), folga de mao/pe no apoio, deslizamento no apoio, maior
  passo angular entre quadros, dobra de cotovelo/joelho; pranchas de quadros (lateral e obliqua).

Uso: blender -b CR_Crocodilo_Sela_P1.blend -P coreografia_cavaleiro.py -- <modulo_atual.luau> <saida.luau> <pasta_relatorio>
"""
import bpy, sys, os, re, json, math
import numpy as np
from mathutils import Vector as V, Matrix as M, Quaternion as Q
from mathutils.bvhtree import BVHTree

ARGS = sys.argv[sys.argv.index("--") + 1:]
ENT, SAI, REL = ARGS[0], ARGS[1], ARGS[2]
SO_QA = len(ARGS) > 3 and ARGS[3] == "sem_render"
FILTRO = ARGS[4].split(",") if len(ARGS) > 4 else None     # so estas acoes (iteracao)
PASSO_PR = int(ARGS[5]) if len(ARGS) > 5 else 0            # >0: prancha a cada N quadros
os.makedirs(REL, exist_ok=True)
FPS = 15
ALT = 2.89                                   # pivo do crocodilo acima do chao (Blender z do pivo)
Y_CHAO = -ALT

# ------------------------------------------------------------------ eixos Blender <-> Roblox (espaco do pivo do crocodilo)
MAP = M(((-1, 0, 0), (0, 0, 1), (0, 1, 0)))
def b2r(p): return V((-p[0], p[2] - ALT, p[1]))
def r2b(p): return V((-p[0], p[2], p[1] + ALT))
def rot_b2r(R3): return MAP @ R3 @ MAP
def rot_r2b(R3): return MAP @ R3 @ MAP

# ------------------------------------------------------------------ esqueleto R15 medido (Roblox, espaco local de cada parte)
TAM = {"LowerTorso": (2, .4, 1), "UpperTorso": (2, 1.6, 1), "Head": (1.196, 1.203, 1.198),
       "LeftUpperArm": (1, 1.169, 1), "LeftLowerArm": (1, 1.052, 1), "LeftHand": (1, .3, 1),
       "RightUpperArm": (1, 1.169, 1), "RightLowerArm": (1, 1.052, 1), "RightHand": (1, .3, 1),
       "LeftUpperLeg": (1, 1.217, 1), "LeftLowerLeg": (1, 1.193, 1), "LeftFoot": (1, .3, 1),
       "RightUpperLeg": (1, 1.217, 1), "RightLowerLeg": (1, 1.193, 1), "RightFoot": (1, .3, 1)}
JUNTAS = {  # filho: (pai, a0 no pai, a1 no filho)
    "UpperTorso": ("LowerTorso", (0, .2, 0), (0, -.8, 0)), "Head": ("UpperTorso", (0, .8, 0), (0, -.586, 0)),
    "LeftUpperArm": ("UpperTorso", (-1, .563, 0), (.5, .394, 0)), "LeftLowerArm": ("LeftUpperArm", (0, -.334, 0), (0, .259, 0)),
    "LeftHand": ("LeftLowerArm", (0, -.501, 0), (0, .125, 0)),
    "RightUpperArm": ("UpperTorso", (1, .563, 0), (-.5, .394, 0)), "RightLowerArm": ("RightUpperArm", (0, -.334, 0), (0, .259, 0)),
    "RightHand": ("RightLowerArm", (0, -.501, 0), (0, .125, 0)),
    "LeftUpperLeg": ("LowerTorso", (-.5, -.2, 0), (0, .421, 0)), "LeftLowerLeg": ("LeftUpperLeg", (0, -.401, 0), (0, .379, 0)),
    "LeftFoot": ("LeftLowerLeg", (0, -.547, 0), (0, .102, 0)),
    "RightUpperLeg": ("LowerTorso", (.5, -.2, 0), (0, .421, 0)), "RightLowerLeg": ("RightUpperLeg", (0, -.401, 0), (0, .379, 0)),
    "RightFoot": ("RightLowerLeg", (0, -.547, 0), (0, .102, 0))}
PARTES = ["LowerTorso", "UpperTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "LeftUpperLeg", "LeftLowerLeg",
          "LeftFoot", "RightUpperArm", "RightLowerArm", "RightHand", "RightUpperLeg", "RightLowerLeg", "RightFoot"]
PALMA = V((0, -.15, 0))       # ponta/palma da mao (local da mao)
SOLA = V((0, -.15, 0))        # centro da sola (local do pe)
TORN_SOLA = .252              # tornozelo acima do centro da sola (eixo do pe)
LT_EM_PE = Y_CHAO + 2.2       # centro do LowerTorso de pe (HipHeight 2 + 0,2)

def Rx(d): return M.Rotation(math.radians(d), 3, "X")
def Ry(d): return M.Rotation(math.radians(d), 3, "Y")
def Rz(d): return M.Rotation(math.radians(d), 3, "Z")
def corpo(yaw, inc, rol=0.0):  # yaw -90 = olhando +X; inc > 0 = inclina para a frente
    return Ry(yaw) @ Rx(-inc) @ Rz(rol)

def pos_filho(nm, pais_cf):     # posicao do centro do filho dada a pose do pai e a rotacao do filho
    pai, a0, a1 = JUNTAS[nm]; Pp, Rp = pais_cf[pai]; Rc = pais_cf[nm][1]
    return Pp + Rp @ V(a0) - Rc @ V(a1)
def junta_mundo(nm, cf):        # posicao da junta (no espaco do crocodilo)
    pai, a0, _ = JUNTAS[nm]; Pp, Rp = cf[pai]; return Pp + Rp @ V(a0)

def quadro(u0, h0):             # base ortonormal (e1 = u0, e2 ~ h0)
    e1 = u0.normalized(); e2 = (h0 - e1 * h0.dot(e1)); e2.normalize(); e3 = e1.cross(e2)
    return M((e1, e2, e3)).transposed()
def ik2(S, T, a, b, polo):      # devolve E (cotovelo/joelho) e se alcancou
    d = (T - S); dl = d.length; ok = True
    # IK "macio": perto da extensao total a distancia e comprimida suavemente (o cotovelo/joelho nao estala de dobrado
    # para reto de um quadro para o outro); folga maxima ~0,08 no alvo
    kk = 0.08 * (a + b); da = a + b - kk
    if dl > da:
        ds = da + kk * (1 - math.exp(-(dl - da) / kk)); ok = (dl - ds) < 0.06; d = d * (ds / dl); dl = ds
    if dl > a + b - 1e-3: d = d * ((a + b - 1e-3) / dl); dl = a + b - 1e-3; ok = False
    dl = max(dl, abs(a - b) + 1e-3)
    dh = d.normalized(); p = polo - dh * polo.dot(dh)
    if p.length < 1e-6: p = dh.orthogonal()
    p.normalize(); ca = (a * a + dl * dl - b * b) / (2 * a * dl); sa = math.sqrt(max(0, 1 - ca * ca))
    return S + (dh * ca + p * sa) * a, S + d, ok

# vetores de repouso de cada cadeia (no espaco da parte, rotacao identidade)
def cadeia(lado, tipo):
    if tipo == "braco":
        up, lo, ex = lado + "UpperArm", lado + "LowerArm", lado + "Hand"
        u0 = V(JUNTAS[lo][1]) - V(JUNTAS[up][2])                      # ombro -> cotovelo (no braco)
        v0 = (V(JUNTAS[ex][1]) - V(JUNTAS[lo][2])) + (PALMA - V(JUNTAS[ex][2]))   # cotovelo -> palma (mao reta)
        h0 = V((1, 0, 0))
    else:
        up, lo, ex = lado + "UpperLeg", lado + "LowerLeg", lado + "Foot"
        u0 = V(JUNTAS[lo][1]) - V(JUNTAS[up][2]); v0 = V(JUNTAS[ex][1]) - V(JUNTAS[lo][2]); h0 = V((-1, 0, 0))
    return up, lo, ex, u0, v0, h0

# ------------------------------------------------------------------ interpolacao monotona (Fritsch-Carlson) por componente
def pchip(ts, ys, t):
    ts = np.asarray(ts, float); ys = np.asarray(ys, float)
    if len(ts) == 1: return ys[0]
    if t <= ts[0]: return ys[0]
    if t >= ts[-1]: return ys[-1]
    h = np.diff(ts); dlt = np.diff(ys, axis=0) / h[:, None] if ys.ndim > 1 else np.diff(ys) / h
    def dv(k):
        if k == 0 or k == len(ts) - 1:
            return dlt[0] * 0 if True else None
        a, b = dlt[k - 1], dlt[k]
        w1 = 2 * h[k] + h[k - 1]; w2 = h[k] + 2 * h[k - 1]
        with np.errstate(divide="ignore", invalid="ignore"):
            r = np.where(a * b > 0, (w1 + w2) / (w1 / np.where(a == 0, 1, a) + w2 / np.where(b == 0, 1, b)), 0.0)
        return r
    i = int(np.searchsorted(ts, t) - 1); i = max(0, min(i, len(ts) - 2))
    x = (t - ts[i]) / h[i]; d0 = dv(i); d1 = dv(i + 1)
    h00 = 2 * x ** 3 - 3 * x ** 2 + 1; h10 = x ** 3 - 2 * x ** 2 + x; h01 = -2 * x ** 3 + 3 * x ** 2; h11 = x ** 3 - x ** 2
    return h00 * ys[i] + h10 * h[i] * d0 + h01 * ys[i + 1] + h11 * h[i] * d1

# ------------------------------------------------------------------ crocodilo P1 (malha avaliada por quadro)
sc = bpy.context.scene
RIG = bpy.data.objects["CR_Croc_Rig"]; CROC = bpy.data.objects["CR_Croc_LOW"]; SELA = bpy.data.objects["CR_Croc_Sela"]
if not RIG.animation_data: RIG.animation_data_create()
_cache = {}
def croc_em(acao, k):
    """BVH (Roblox) e matrizes dos ossos no quadro k (15 qps) do clipe do crocodilo"""
    ch = (acao, k)
    if ch in _cache: return _cache[ch]
    a = bpy.data.actions[acao]; RIG.animation_data.action = a
    if a.slots: RIG.animation_data.action_slot = a.slots[0]
    f = min(int(a.frame_range[0]) + 2 * k, int(a.frame_range[1])); sc.frame_set(f); bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get(); vs = []; fs = []
    for o in (CROC, SELA):
        oe = o.evaluated_get(dg); me = oe.to_mesh(); me.calc_loop_triangles(); off = len(vs)
        mw = o.matrix_world; vs += [b2r(mw @ v.co) for v in me.vertices]
        fs += [tuple(off + i for i in t.vertices) for t in me.loop_triangles]; oe.to_mesh_clear()
    ossos = {}
    for nm in ("Coluna1", "Coluna2", "AntebracoE", "AntebracoD", "BracoE", "BracoD", "MaoE", "MaoD"):
        W = RIG.matrix_world @ RIG.pose.bones[nm].matrix
        R = rot_b2r(W.to_3x3().normalized()); P = b2r(W.translation)
        ossos[nm] = (P, R)
    _cache[ch] = (BVHTree.FromPolygons(vs, fs), ossos)
    return _cache[ch]

class Ponto:
    """ponto preso a um osso: medido por raio no quadro k0 do clipe e levado pelo osso nos outros quadros"""
    def __init__(s, acao, k0, osso, origem, direcao, desloc=0.0):
        bvh, ossos = croc_em(acao, k0)
        hit = bvh.ray_cast(V(origem), V(direcao).normalized(), 30)
        assert hit[0] is not None, ("apoio sem superficie", origem, direcao)
        s.p0 = hit[0] + hit[1] * desloc; s.n0 = hit[1].copy(); s.osso = osso; s.acao = acao
        P, R = ossos[osso]; s.loc = R.transposed() @ (s.p0 - P); s.nloc = R.transposed() @ s.n0
    def em(s, acao, k):
        _, ossos = croc_em(acao, k); P, R = ossos[s.osso]; return P + R @ s.loc, (R @ s.nloc).normalized()

# ------------------------------------------------------------------ Sentado (pose montada atual, inalterada)
txt = open(ENT, encoding="utf-8").read()
def ler_acao(nome):
    m = re.search(r"\n\t" + nome + r" = \{dur = ([0-9.]+), n = ([0-9]+), lt = \{([-0-9.,e]+)\}, r = \{(.*?)\n\t\}\}", txt, re.S)
    lt = [float(v) for v in m.group(3).split(",")]; r = {}
    for mm in re.finditer(r"(\w+) = \{([-0-9.,e]+)\}", m.group(4)): r[mm.group(1)] = [float(v) for v in mm.group(2).split(",")]
    return float(m.group(1)), int(m.group(2)), lt, r
def qR(x, y, z, w): return Q((w, x, y, z)).to_matrix()
_, _, SLT, SR = ler_acao("Sentado")
SENT = {nm: qR(*SR[nm][0:4]) for nm in PARTES}
def fk_rot(P, rots):
    cf = {"LowerTorso": (P, rots["LowerTorso"])}
    for nm in PARTES[1:]:
        cf[nm] = (None, rots[nm])
    for nm in ["UpperTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand",
               "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot"]:
        cf[nm] = (pos_filho(nm, cf), rots[nm])
    return cf
SENT_P = V(SLT[0:3]); SENT_CF = fk_rot(SENT_P, SENT)
def sent_ponto(lado, tipo):
    if tipo == "mao": P, R = SENT_CF[lado + "Hand"]; return P + R @ PALMA
    P, R = SENT_CF[lado + "Foot"]; return P + R @ SOLA

# ------------------------------------------------------------------ receita (lado esquerdo; s espelha) ----------------
def espelha(v, s): return V((v[0] * (-s), v[1], v[2])) if s == 1 else V(v)   # receita escrita para o lado E (x < 0)

def receitas(s):
    """s = -1 lado esquerdo (Montar/Desmontar), +1 lado direito (MontarDireita/DesmontarDireita). Receita escrita para o
    lado E (x < 0); X() espelha. PE = perna/braco do lado da FRENTE do crocodilo (pe no estribo), LO = o outro (passa
    a perna pela garupa). Apoios: ("fl", y, z, osso) = flanco/aba da sela por raio de fora para dentro na altura y;
    ("tp", x, z, osso) = topo (raio de cima para baixo). Medidos no quadro 0 do clipe do crocodilo e levados pelo osso."""
    PE = "Left" if s == -1 else "Right"; LO = "Right" if s == -1 else "Left"
    X = lambda x, y, z: V((x if s == -1 else -x, y, z))
    yaw0 = -90 if s == -1 else 90                       # de frente para o crocodilo
    sy = 1 if s == -1 else -1                           # espelha yaw/rol
    ac_m = "Croc_Montar" if s == -1 else "Croc_MontarDireita"
    ac_d = "Croc_Desmontar" if s == -1 else "Croc_DesmontarDireita"
    BR = "BracoE" if s == -1 else "BracoD"; AB = "AntebracoE" if s == -1 else "AntebracoD"
    g = Y_CHAO; C1 = "Coluna1"
    # ===================== MONTAR (4,0 s)
    m = {"dur": 4.0, "n": 61, "acao_croc": ac_m, "apoios": {}, "s": s, "X": X, "PE": PE, "LO": LO}
    ESTRIBO = ("tp", -4.2, -8.7, AB, 0.03)
    m["pelve"] = [(0.0, X(-4.8, LT_EM_PE, -6.65)), (0.40, X(-4.78, LT_EM_PE - 0.04, -6.7)), (0.75, X(-4.75, LT_EM_PE + 0.08, -6.85)),
                  (1.05, X(-4.8, LT_EM_PE + 0.1, -6.9)), (1.30, X(-4.85, LT_EM_PE + 0.1, -6.95)), (1.65, X(-4.75, 0.5, -7.1)),
                  (2.00, X(-4.0, 1.6, -7.4)), (2.35, X(-2.95, 2.7, -7.2)), (2.70, X(-1.75, 3.45, -6.5)),
                  (3.05, X(-0.6, 3.75, -6.0)), (3.40, X(-0.1, SENT_P.y - 0.05, -5.85)), (3.75, V(SENT_P)), (4.0, V(SENT_P))]
    m["giro"] = [(0.0, (yaw0, 0, 0)), (0.40, (yaw0, 8, 0)), (0.75, (yaw0, 12, 0)), (1.05, (yaw0 + 2 * sy, 14, 0)),
                 (1.30, (yaw0 + 2 * sy, 18, 0)), (1.65, (yaw0 + 6 * sy, 26, 0)), (2.00, (yaw0 + 12 * sy, 38, 4 * sy)),
                 (2.35, (yaw0 + 24 * sy, 55, 8 * sy)), (2.70, (yaw0 + 50 * sy, 48, 6 * sy)), (3.05, (yaw0 + 78 * sy, 22, 2 * sy)),
                 (3.40, (yaw0 + 90 * sy, 6, 0)), (3.75, (yaw0 + 90 * sy, 4, 0)), (4.0, (yaw0 + 90 * sy, 4, 0))]
    m["cintura"] = [(0.0, (0, 0)), (0.75, (6, 0)), (1.65, (12, 0)), (2.35, (18, 8 * sy)), (2.7, (14, 6 * sy)), (3.4, (0, 0)), (4.0, (0, 0))]
    m["pescoco"] = [(0.0, (8, 0)), (0.75, (16, 0)), (1.65, (4, 0)), (2.35, (-16, 0)), (3.05, (-4, 0)), (3.6, (0, 0)), (4.0, (0, 0))]
    m["mao_" + PE] = [(0.0, ("rel", X(-1.45, -0.3, 0.4))), (0.05, ("rel", X(-1.45, -0.3, 0.4))), (0.40, ("fl", -0.3, -8.9, BR)),
                      (1.30, ("fl", -0.3, -8.9, BR)), (1.72, ("fl", 1.5, -7.6, C1)), (2.05, ("fl", 1.5, -7.6, C1)),
                      (2.40, ("tp", -1.55, -7.0, C1)), (2.80, ("tp", -1.55, -7.0, C1)), (3.10, ("tp", -0.55, -6.95, C1)),
                      (3.30, ("tp", -0.55, -6.95, C1)), (3.65, ("sent", PE)), (4.0, ("sent", PE))]
    m["mao_" + LO] = [(0.0, ("rel", X(1.5, -0.33, 0.05))), (0.15, ("rel", X(1.5, -0.33, 0.05))), (0.50, ("fl", 0.6, -6.0, C1, 0.3)),
                      (1.50, ("fl", 0.6, -6.0, C1, 0.3)), (1.88, ("fl", 1.6, -5.4, C1)), (2.12, ("fl", 1.6, -5.4, C1)),
                      (2.42, ("tp", -1.45, -4.75, C1)), (2.65, ("tp", -1.45, -4.75, C1)), (3.05, ("tp", 1.1, -5.6, C1)),
                      (3.25, ("tp", 1.1, -5.6, C1)), (3.65, ("sent", LO)), (4.0, ("sent", LO))]
    m["pe_" + PE] = [(0.0, ("w", X(-4.8, g, -7.15))), (0.55, ("w", X(-4.8, g, -7.15))), (0.75, ("w", X(-4.9, -2.1, -7.5))),
                     (0.92, ("w", X(-5.2, -0.9, -8.0))), (1.06, ("w", X(-4.9, 0.25, -8.5))), (1.18, ESTRIBO), (2.25, ESTRIBO),
                     (2.45, ("w", X(-4.0, 0.9, -8.2))), (2.75, ("rel", X(-0.7, -1.45, 0.3))), (3.05, ("rel", X(-0.9, -1.4, 0.0))), (3.40, ("rel", X(-1.3, -1.3, -0.3))),
                     (3.65, ("sent", PE)), (4.0, ("sent", PE))]
    m["pe_" + LO] = [(0.0, ("w", X(-4.8, g, -6.15))), (1.40, ("w", X(-4.8, g, -6.15))), (1.60, ("w", X(-4.8, -2.35, -6.2))),
                     (1.95, ("rel", X(0.55, -1.55, 0.45))), (2.30, ("rel", X(0.7, -0.9, 1.4))), (2.60, ("rel", X(1.0, -0.15, 1.7))),
                     (2.90, ("rel", X(1.9, -0.6, 0.9))), (3.25, ("rel", X(1.5, -1.4, 0.0))),
                     (3.65, ("sent", LO)), (4.0, ("sent", LO))]
    m["polo_mao_" + PE] = [(0.0, X(-0.7, -0.5, 0.5)), (4.0, X(-0.7, -0.5, 0.5))]
    m["polo_mao_" + LO] = [(0.0, X(0.7, -0.5, 0.5)), (4.0, X(0.7, -0.5, 0.5))]
    m["polo_pe_" + PE] = [(0.0, X(-0.2, 0, -1)), (0.7, X(-0.6, 0.25, -0.8)), (1.0, X(-0.8, 0.3, -0.6)), (2.0, X(-0.8, 0.3, -0.6)), (2.4, X(-0.6, 0, -1)), (3.0, X(-0.8, 0, -1)), (4.0, X(-0.8, 0, -1))]
    m["polo_pe_" + LO] = [(0.0, X(0, 0, -1)), (1.6, X(0, -0.2, -1)), (2.3, X(0.4, 0.5, -1)), (2.9, X(0.8, 0.3, -1)), (4.0, X(0.8, 0, -1))]
    m["pe_rot_" + PE] = [(0.0, ("chao",)), (0.70, ("chao",)), (0.95, ("pont", 25)), (1.18, ("normal", ESTRIBO)), (2.25, ("normal", ESTRIBO)),
                         (2.6, ("pont", 30)), (3.4, ("pont", 20)), (3.8, ("sent", PE)), (4.0, ("sent", PE))]
    m["pe_rot_" + LO] = [(0.0, ("chao",)), (1.40, ("chao",)), (1.65, ("pont", 45)), (2.6, ("pont", 30)), (3.4, ("pont", 20)),
                         (3.8, ("sent", LO)), (4.0, ("sent", LO))]
    m["sentado"] = [(0.0, 0), (3.15, 0), (3.85, 1), (4.0, 1)]
    # ===================== DESMONTAR (3,6 s)
    d = {"dur": 3.6, "n": 55, "acao_croc": ac_d, "apoios": {}, "s": s, "X": X, "PE": PE, "LO": LO}
    d["pelve"] = [(0.0, V(SENT_P)), (0.30, V(SENT_P)), (0.70, X(-0.1, 3.95, -6.0)), (1.05, X(-0.6, 3.8, -6.2)),
                  (1.35, X(-1.3, 3.55, -6.3)), (1.65, X(-2.3, 3.0, -6.4)), (2.05, X(-3.35, 1.75, -6.3)),
                  (2.40, X(-4.35, 0.2, -6.2)), (2.62, X(-4.75, LT_EM_PE - 0.55, -6.2)), (2.80, X(-4.85, LT_EM_PE - 0.68, -6.2)),
                  (3.20, X(-4.95, LT_EM_PE - 0.1, -6.2)), (3.45, X(-5.05, LT_EM_PE, -6.2)), (3.6, X(-5.05, LT_EM_PE, -6.2))]
    d["giro"] = [(0.0, (yaw0 + 90 * sy, 4, 0)), (0.30, (yaw0 + 90 * sy, 12, 0)), (0.70, (yaw0 + 90 * sy, 30, 0)),
                 (1.05, (yaw0 + 70 * sy, 50, 6 * sy)), (1.35, (yaw0 + 35 * sy, 55, 8 * sy)), (1.65, (yaw0 + 2 * sy, 45, 2 * sy)),
                 (2.05, (yaw0, 22, 0)), (2.40, (yaw0, 14, 0)), (2.62, (yaw0, 12, 0)), (2.80, (yaw0, 10, 0)), (3.20, (yaw0, 6, 0)),
                 (3.45, (yaw0, 1, 0)), (3.6, (yaw0, 0, 0))]
    d["cintura"] = [(0.0, (0, 0)), (0.70, (12, 0)), (1.35, (18, 8 * sy)), (2.05, (10, 0)), (2.80, (12, 0)), (3.45, (0, 0)), (3.6, (0, 0))]
    d["pescoco"] = [(0.0, (0, 0)), (0.70, (-6, 0)), (1.35, (-14, 0)), (2.05, (6, 0)), (2.80, (8, 0)), (3.45, (2, 0)), (3.6, (0, 0))]
    d["mao_" + PE] = [(0.0, ("sent", PE)), (0.15, ("sent", PE)), (0.45, ("tp", -0.55, -6.95, C1)), (1.30, ("tp", -0.55, -6.95, C1)),
                      (1.55, ("tp", -1.75, -7.05, C1)), (2.30, ("tp", -1.75, -7.05, C1)), (2.50, ("fl", 0.9, -7.3, C1)),
                      (2.75, ("fl", 0.9, -7.3, C1)), (3.15, ("rel", X(-1.5, -0.55, 0.35))), (3.6, ("rel", X(-1.45, -0.3, 0.3)))]
    d["mao_" + LO] = [(0.0, ("sent", LO)), (0.20, ("sent", LO)), (0.50, ("tp", 0.9, -6.9, C1)), (1.20, ("tp", 0.9, -6.9, C1)),
                      (1.55, ("tp", -1.7, -4.85, C1)), (2.35, ("tp", -1.7, -4.85, C1)), (2.55, ("fl", 0.9, -5.3, C1)),
                      (2.80, ("fl", 0.9, -5.3, C1)), (3.20, ("rel", X(1.5, -0.55, 0.35))), (3.6, ("rel", X(1.45, -0.3, 0.3)))]
    d["pe_" + LO] = [(0.0, ("sent", LO)), (0.45, ("sent", LO)), (0.80, ("rel", X(1.6, -0.9, 0.6))), (1.05, ("rel", X(1.0, -0.1, 1.7))),
                     (1.35, ("rel", X(-0.2, -0.2, 1.8))), (1.65, ("rel", X(0.6, -1.4, 0.6))), (2.05, ("rel", X(0.5, -1.55, 0.6))),
                     (2.30, ("w", X(-4.35, -1.75, -5.75))), (2.48, ("w", X(-4.6, -2.5, -5.7))), (2.62, ("w", X(-4.7, g, -5.7))), (3.6, ("w", X(-4.7, g, -5.7)))]
    d["pe_" + PE] = [(0.0, ("sent", PE)), (0.60, ("sent", PE)), (1.30, ("rel", X(-0.6, -1.5, 0.5))), (1.75, ("rel", X(-0.55, -1.55, 0.6))),
                     (2.10, ("rel", X(-0.5, -1.55, 0.6))), (2.48, ("w", X(-4.6, -2.4, -6.7))), (2.64, ("w", X(-4.7, g, -6.7))),
                     (3.12, ("w", X(-4.7, g, -6.7))), (3.30, ("w", X(-4.95, g + 0.3, -6.7))), (3.46, ("w", X(-5.05, g, -6.7))), (3.6, ("w", X(-5.05, g, -6.7)))]
    d["polo_mao_" + PE] = [(0.0, X(-0.7, -0.5, 0.5)), (3.6, X(-0.7, -0.5, 0.5))]
    d["polo_mao_" + LO] = [(0.0, X(0.7, -0.5, 0.5)), (3.6, X(0.7, -0.5, 0.5))]
    d["polo_pe_" + PE] = [(0.0, X(-0.8, 0, -1)), (1.2, X(-0.4, 0, -1)), (2.2, X(0, 0, -1)), (3.6, X(0, 0, -1))]
    d["polo_pe_" + LO] = [(0.0, X(0.8, 0, -1)), (0.8, X(0.6, 0.6, -1)), (1.4, X(0, 0.5, -1)), (2.2, X(0, 0, -1)), (3.6, X(0, 0, -1))]
    d["pe_rot_" + PE] = [(0.0, ("sent", PE)), (0.6, ("sent", PE)), (1.3, ("pont", 20)), (2.40, ("pont", 15)), (2.64, ("chao",)), (3.6, ("chao",))]
    d["pe_rot_" + LO] = [(0.0, ("sent", LO)), (0.45, ("sent", LO)), (1.1, ("pont", 30)), (2.38, ("pont", 15)), (2.62, ("chao",)), (3.6, ("chao",))]
    d["sentado"] = [(0.0, 1), (0.10, 1), (0.75, 0), (3.6, 0)]
    return m, d

# ------------------------------------------------------------------ avaliacao de uma receita no tempo t ----------------
def rot_pchip(keys, t):
    ts = [k[0] for k in keys]; ys = np.array([k[1] for k in keys], float); return pchip(ts, ys, t)
def suave(u): u = min(1, max(0, u)); return u * u * (3 - 2 * u)

def polo_continuo(rc, chave, polo, d):
    """se o polo pedido viraria o eixo da dobra (cotovelo/joelho trocando de lado de um quadro para o outro), usa o polo
    que mantem o eixo do quadro anterior"""
    hp = rc.get("_hv", {}).get(chave)
    if hp is None or d.length < 1e-6: return polo
    hv = polo.cross(d)
    if hv.length > 1e-6 and hv.normalized().dot(hp) > 0.2: return polo
    pe = d.normalized().cross(hp)
    if pe.length < 1e-6: return polo
    pe.normalize(); hv2 = polo.cross(d).normalized() if hv.length > 1e-6 else hp
    # mistura: gira no maximo ~20 graus por quadro em direcao ao polo pedido
    return (pe * 0.85 + polo.normalized() * 0.15).normalized() if hv2.dot(hp) > -0.9 else pe

def avaliar(rc, k):
    t = k / FPS; acao = rc["acao_croc"]; s = rc["s"]
    P = V(rot_pchip(rc["pelve"], t)); yaw, inc, rol = rot_pchip(rc["giro"], t)
    RL = corpo(yaw, inc, rol)
    wi, wt = rot_pchip(rc["cintura"], t); RU = RL @ Rx(-wi) @ Ry(wt)
    np_, ny_ = rot_pchip(rc["pescoco"], t); RH = RU @ Rx(-np_) @ Ry(ny_)
    rots = {"LowerTorso": RL, "UpperTorso": RU, "Head": RH}
    cf = {"LowerTorso": (P, RL), "UpperTorso": (None, RU)}; cf["UpperTorso"] = (pos_filho("UpperTorso", cf), RU)
    cf["Head"] = (None, RH); cf["Head"] = (pos_filho("Head", cf), RH)
    apo = rc["apoios"]; info = {"contatos": []}; X = rc["X"]
    def apoio(spec):                     # ponto de apoio medido por raio e preso ao osso (cache por receita)
        if spec not in apo:
            dsl = spec[4] if len(spec) > 4 else 0.2
            if spec[0] == "tp": apo[spec] = Ponto(acao, 0, spec[3], X(spec[1], 9, spec[2]), (0, -1, 0), dsl)
            else: apo[spec] = Ponto(acao, 0, spec[3], X(-9, spec[1], spec[2]), X(1, 0, 0), dsl)
        return apo[spec]

    def alvo_de(spec, tk):
        tipo = spec[0]
        if tipo == "w": return V(spec[1]), None
        if tipo in ("fl", "tp"): p, n = apoio(spec).em(acao, int(round(tk * FPS))); return p, n
        if tipo == "sent": return None, None
        if tipo == "rel":
            Pk = V(rot_pchip(rc["pelve"], tk)); y2, i2, r2 = rot_pchip(rc["giro"], tk); return Pk + corpo(y2, i2, r2) @ V(spec[1]), None
    def caminho(keys, lado, tipo):       # alvo no tempo t: segura exato nos apoios; transicao monotona entre chaves
        ts = [kk[0] for kk in keys]
        for a, b in zip(keys[:-1], keys[1:]):
            if a[0] <= t <= b[0] and a[1] == b[1] and a[1][0] in ("fl", "tp", "rel", "w"):
                p, n = alvo_de(a[1], t)
                if a[1][0] in ("fl", "tp"): info["contatos"].append((lado, tipo, a[1]))
                return p, n, a[1]
        pts = []
        for kk in keys:
            if kk[1][0] == "sent": pts.append(sent_ponto(lado, tipo))
            else: pts.append(alvo_de(kk[1], kk[0])[0])
        return V(pchip(ts, np.array([list(p) for p in pts]), t)), None, None

    # pes primeiro (definem a rotacao do pe), depois pernas e bracos
    for lado in ("Left", "Right"):
        # ---- pe
        keysr = rc["pe_rot_" + lado]; Rf = None
        def rot_pe(spec, tk):
            if spec[0] == "chao": return corpo(rot_pchip(rc["giro"], tk)[0], 0)
            if spec[0] == "pont": return corpo(rot_pchip(rc["giro"], tk)[0], -spec[1])  # ponta para baixo (pe pendurado)
            if spec[0] == "sent": return SENT[lado + "Foot"]
            if spec[0] == "normal":
                _, n = apoio(spec[1]).em(acao, int(round(tk * FPS))); fr = corpo(rot_pchip(rc["giro"], tk)[0], 0)
                up = V((0, 1, 0)); ax = up.cross(n); ang = math.asin(min(1, ax.length))
                return (M.Rotation(ang, 3, ax.normalized()) if ax.length > 1e-6 else M.Identity(3)) @ fr
        for a, b in zip(keysr[:-1], keysr[1:]):
            if a[0] <= t <= b[0]:
                u = suave((t - a[0]) / max(1e-6, b[0] - a[0])) if a[1] != b[1] else 0
                qa = rot_pe(a[1], t if a[1] == b[1] else a[0]).to_quaternion(); qb = rot_pe(b[1], b[0]).to_quaternion()
                Rf = qa.slerp(qb, u).to_matrix(); break
        if Rf is None: Rf = rot_pe(keysr[-1][1], t)
        sola, _, spec = caminho(rc["pe_" + lado], lado, "pe")
        up, lo, ex, u0, v0, h0 = cadeia(lado, "perna")
        H = P + RL @ V(JUNTAS[up][1]); Tt = sola + Rf @ V((0, TORN_SOLA, 0))
        polo = RL @ V(rot_pchip(rc["polo_pe_" + lado], t)).normalized()
        polo = polo_continuo(rc, lado + "_perna", polo, Tt - H)
        E, Tf, ok = ik2(H, Tt, u0.length, v0.length, polo)
        hv = polo.cross(Tf - H); hv = hv.normalized() if hv.length > 1e-6 else RL @ h0
        rc.setdefault("_hv", {})[lado + "_perna"] = hv
        Ru = quadro(E - H, hv) @ quadro(u0, h0).transposed(); Rl = quadro(Tf - E, hv) @ quadro(v0, h0).transposed()
        rots[up], rots[lo], rots[ex] = Ru, Rl, Rf; info[lado + "_pe_ok"] = ok
        # ---- braco
        S_ = cf["UpperTorso"][0] + RU @ V(JUNTAS[lado + "UpperArm"][1])
        palma, _, spec = caminho(rc["mao_" + lado], lado, "mao")
        up, lo, ex, u0, v0, h0 = cadeia(lado, "braco")
        polo = RU @ V(rot_pchip(rc["polo_mao_" + lado], t)).normalized()
        polo = polo_continuo(rc, lado + "_braco", polo, palma - S_)
        E, Tf, ok = ik2(S_, palma, u0.length, v0.length, polo)
        hv = polo.cross(Tf - S_); hv = hv.normalized() if hv.length > 1e-6 else RU @ h0
        rc.setdefault("_hv", {})[lado + "_braco"] = hv
        Ru = quadro(E - S_, hv) @ quadro(u0, h0).transposed(); Rl = quadro(Tf - E, hv) @ quadro(v0, h0).transposed()
        rots[up], rots[lo], rots[ex] = Ru, Rl, Rl; info[lado + "_mao_ok"] = ok
    # mistura com a pose Sentado (inicio da descida / fim da subida)
    w = suave(float(rot_pchip(rc["sentado"], t)))
    if w > 0:
        P = P.lerp(SENT_P, w)
        for nm in PARTES: rots[nm] = rots[nm].to_quaternion().slerp(SENT[nm].to_quaternion(), w).to_matrix()
    return fk_rot(P, rots), info

# ------------------------------------------------------------------ conferencia (QA) -------------------------------
def amostras_caixa(nm, cf, n=3):
    P, R = cf[nm]; sx, sy, sz = (v / 2 for v in TAM[nm]); out = []
    for a in np.linspace(-1, 1, n):
        for b in np.linspace(-1, 1, n):
            for c in np.linspace(-1, 1, n):
                if max(abs(a), abs(b), abs(c)) < 0.99: continue      # so a superficie da caixa
                out.append(P + R @ V((a * sx, b * sy, c * sz)))
    return out
DIR_PAR = V((0.31, 1.0, 0.17)).normalized()
def dentro(bvh, p):            # paridade de cruzamentos num raio (malha fechada)
    n = 0; o = V(p)
    for _ in range(40):
        h = bvh.ray_cast(o, DIR_PAR, 40)
        if h[0] is None: break
        n += 1; o = h[0] + DIR_PAR * 1e-4
    return n % 2 == 1
def penetracao(bvh, p):
    if not dentro(bvh, p): return 0.0
    loc, nor, _, dist = bvh.find_nearest(p, 4.0)
    return dist if loc is not None else 4.0
def angulo(Ra, Rb):
    a = math.degrees(Ra.to_quaternion().rotation_difference(Rb.to_quaternion()).angle) % 360
    return min(a, 360 - a)

LIM_PASSO = 25.0
def suavizar(cfs, rel):
    """filtro temporal local: onde uma parte gira mais de LIM_PASSO graus entre dois quadros, media ponderada (1-2-1) das
    rotacoes vizinhas daquela parte, repetida ate caber no limite; as posicoes saem de novo da cadeia (FK). As outras
    partes e os quadros sem salto ficam como estao."""
    rots = [{nm: cf[nm][1].to_quaternion() for nm in PARTES} for cf in cfs]; n = len(rots); mexidos = 0
    for it in range(60):
        pior = 0
        for nm in PARTES:
            if nm == "LowerTorso": continue
            for k in range(1, n):
                qa, qb = rots[k - 1][nm], rots[k][nm]
                if qa.dot(qb) < 0: qb.negate()
                dd = math.degrees(qa.rotation_difference(qb).angle) % 360; dd = min(dd, 360 - dd)
                if dd > LIM_PASSO:
                    pior = max(pior, dd); mexidos += 1
                    for j in range(max(1, k - 2), min(n - 1, k + 2)):
                        q0, q1, q2 = rots[j - 1][nm], rots[j][nm].copy(), rots[j + 1][nm]
                        m01 = q0.slerp(q1, 0.5); m12 = q1.slerp(q2, 0.5); rots[j][nm] = m01.slerp(m12, 0.5)
        if pior == 0: break
    rel["suavizacao(iteracoes, ajustes)"] = (it, mexidos)
    return [fk_rot(cfs[k]["LowerTorso"][0], {nm: rots[k][nm].to_matrix() for nm in PARTES}) for k in range(n)]

def gerar(rc, nome):
    rc["_hv"] = {}
    quadros = []; rel = {"acao": nome}; pen = {}; passos = {}; dobras = {}; apoio_desl = {}; folgas = {}; ok_ik = {}
    anterior = None; prev_ap = {}
    brutos = [avaliar(rc, k) for k in range(rc["n"])]
    suav = suavizar([b[0] for b in brutos], rel)
    for k in range(rc["n"]):
        cf, info = suav[k], brutos[k][1]; quadros.append(cf)
        bvh, _ = croc_em(rc["acao_croc"], k)
        for nm in PARTES:
            pm = max(penetracao(bvh, p) for p in amostras_caixa(nm, cf))
            if pm > pen.get(nm, (0, 0))[0]: pen[nm] = (round(pm, 3), k)
            if pm > 0.08: rel.setdefault("pen_quadros", {}).setdefault(k, []).append("%s %.2f" % (nm, pm))
            if anterior:
                d = angulo(anterior[nm][1], cf[nm][1])
                if d > passos.get(nm, (0, 0))[0]: passos[nm] = (round(d, 1), k)
                if d > 25 and nm.endswith(("UpperArm", "UpperLeg", "LowerArm", "LowerLeg")):
                    rel.setdefault("passos_quadros", []).append("q%d %s %.0f ok=%s" % (k, nm, d, info.get(("Left" if "Left" in nm else "Right") + ("_mao_ok" if "Arm" in nm else "_pe_ok"))))
        for lado in ("Left", "Right"):
            for a, b, chave in ((lado + "UpperLeg", lado + "LowerLeg", lado + "Joelho"), (lado + "UpperArm", lado + "LowerArm", lado + "Cotovelo")):
                dd = angulo(cf[a][1], cf[b][1]); lo_, hi_ = dobras.get(chave, (999, -1)); dobras[chave] = (round(min(lo_, dd), 1), round(max(hi_, dd), 1))
            for chave in ("_pe_ok", "_mao_ok"):
                if not info.get(lado + chave, True): ok_ik.setdefault(lado + chave, []).append(k)
        # contatos: distancia real da palma/sola ate a superficie e deslizamento no espaco do osso
        for (lado, tipo, ap) in info["contatos"]:
            P_, R_ = cf[lado + ("Hand" if tipo == "mao" else "Foot")]; pt = P_ + R_ @ (PALMA if tipo == "mao" else SOLA)
            loc, nor, _, dist = bvh.find_nearest(pt, 3.0); sinal = 1 if (pt - loc).dot(nor) >= 0 else -1
            chave = "%s_%s(%s)" % (lado, tipo, ",".join(str(v) for v in ap)); lo_, hi_ = folgas.get(chave, (9, -9))
            folgas[chave] = (round(min(lo_, sinal * dist), 3), round(max(hi_, sinal * dist), 3))
            alvo = rc["apoios"][ap]; _, ossos = croc_em(rc["acao_croc"], k); Po, Ro = ossos[alvo.osso]; lp = Ro.transposed() @ (pt - Po)
            if chave in prev_ap: apoio_desl[chave] = round(max(apoio_desl.get(chave, 0), (lp - prev_ap[chave]).length), 3)
            prev_ap[chave] = lp
        for chave in list(prev_ap):
            if not any(chave == "%s_%s(%s)" % (c[0], c[1], ",".join(str(v) for v in c[2])) for c in info["contatos"]): prev_ap.pop(chave)
        anterior = cf
    vel = max((V(quadros[i + 1]["LowerTorso"][0]) - V(quadros[i]["LowerTorso"][0])).length * FPS for i in range(len(quadros) - 1))
    rel.update({"penetracao_max(parte: studs, quadro)": pen, "maior_passo_angular(graus, quadro)": passos, "dobra_min_max(graus)": dobras,
                "folga_apoio_min_max(studs; <0 = dentro)": folgas, "deslizamento_no_apoio_max(studs/quadro)": apoio_desl,
                "IK_sem_alcance(quadros)": ok_ik, "vel_quadril_max(studs/s)": round(vel, 2)})
    return quadros, rel

def q_txt(R):
    q = R.to_quaternion(); return [q.x, q.y, q.z, q.w]
def acao_luau(nome, dur, quadros):
    lt = []; rr = {nm: [] for nm in PARTES}; prevq = {}
    for cf in quadros:
        lt += [round(v, 3) for v in cf["LowerTorso"][0]]
        for nm in PARTES:
            q = q_txt(cf[nm][1])
            if nm in prevq and sum(a * b for a, b in zip(q, prevq[nm])) < 0: q = [-v for v in q]   # continuidade do sinal
            prevq[nm] = q; rr[nm] += [round(v, 4) for v in q]
    corpo_r = "".join("\t\t%s = {%s},\n" % (nm, ",".join("%g" % v for v in rr[nm])) for nm in PARTES)
    return "\t%s = {dur = %g, n = %d, lt = {%s}, r = {\n%s\t}}," % (nome, dur, len(quadros), ",".join("%g" % v for v in lt), corpo_r)

# ------------------------------------------------------------------ pranchas (Workbench) -------------------------------
def pranchas(nome, rc, quadros, ks):
    col = bpy.data.collections.new("R15_" + nome); sc.collection.children.link(col); objs = {}
    for nm in PARTES:
        bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.active_object
        for c in o.users_collection: c.objects.unlink(o)
        col.objects.link(o); o.name = "R15_" + nm; objs[nm] = o
        mt = bpy.data.materials.new("m_" + nm); mt.diffuse_color = (0.25, 0.55, 0.9, 1) if "Left" in nm else ((0.95, 0.55, 0.2, 1) if "Right" in nm else (0.85, 0.85, 0.85, 1))
        o.data.materials.append(mt)
    sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.color_type = "MATERIAL"; sc.display.shading.light = "STUDIO"
    sc.render.resolution_x, sc.render.resolution_y = 640, 420
    cam = bpy.data.objects.get("Cam") or bpy.data.objects.new("CamQA", bpy.data.cameras.new("CamQA"))
    if cam.name not in sc.objects: sc.collection.objects.link(cam)
    sc.camera = cam; cam.data.lens = 50
    s = rc["s"]; imgs = []
    for vista, (dx, dy, dz) in (("lado", (-22, -1.5, 1.5)), ("obliqua", (-15, -15, 5.0)), ("frente", (-4, -24, 3.0))):
        for k in ks:
            cf = quadros[k]; a = bpy.data.actions[rc["acao_croc"]]; RIG.animation_data.action = a
            if a.slots: RIG.animation_data.action_slot = a.slots[0]
            sc.frame_set(min(int(a.frame_range[0]) + 2 * k, int(a.frame_range[1])))
            for nm in PARTES:
                P, R = cf[nm]; Mt = M.Translation(r2b(P)) @ rot_r2b(R).to_4x4() @ M.Diagonal(V((TAM[nm][0], TAM[nm][2], TAM[nm][1], 1)))
                # caixa: Roblox (x, y, z) -> Blender (-x, z, y): a escala do cubo segue os eixos locais convertidos
                objs[nm].matrix_world = Mt
            alvo = r2b(V((-2.5 * (1 if s == -1 else -1), 0.6, -6.8)))
            cam.location = alvo + V((dx * (1 if s == -1 else -1) * -1, dy, dz)) if False else alvo + V((-dx if s == -1 else dx, dy, dz))
            dirv = (alvo - cam.location); cam.rotation_euler = dirv.to_track_quat("-Z", "Y").to_euler()
            arq = os.path.join(REL, "q_%s_%s_%02d.png" % (nome, vista, k)); sc.render.filepath = arq
            bpy.ops.render.render(write_still=True); imgs.append(arq)
    bpy.data.collections.remove(col)
    return imgs

# ------------------------------------------------------------------ principal -------------------------------------
saida = {}; relatorio = []
for s in (-1, 1):
    m, d = receitas(s)
    for nome, rc in ((("Montar" if s == -1 else "MontarDireita"), m), (("Desmontar" if s == -1 else "DesmontarDireita"), d)):
        if FILTRO and nome not in FILTRO: continue
        quadros, rel = gerar(rc, nome); saida[nome] = (rc["dur"], quadros); relatorio.append(rel)
        print("QA", json.dumps(rel, ensure_ascii=False), flush=True)
        if not SO_QA:
            ks = list(range(0, rc["n"], PASSO_PR)) if PASSO_PR else ([0, 8, 15, 22, 30, 37, 45, rc["n"] - 1] if rc["n"] > 55 else [0, 8, 15, 22, 30, 37, 42, rc["n"] - 1])
            pranchas(nome, rc, quadros, ks)
if FILTRO: raise SystemExit(0)
json.dump(relatorio, open(os.path.join(REL, "qa_coreografia.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
# modulo: novas acoes + Sentado inalterado
ms = re.search(r"(\n\tSentado = \{dur.*?\n\t\}\},)", txt, re.S).group(1)
cab = ("-- 08/12 lote \"Montar e descer com realismo\": Montar/Desmontar/MontarDireita/DesmontarDireita = coreografia NOVA\n"
       "-- (scripts/coreografia_cavaleiro.py: R15 medido, IK com cotovelos/joelhos dobrando, apoios presos a malha P1). Sentado inalterado.\n"
       "-- RETORNO: ServerStorage.Crocodilo_ANTES_Realismo_0812.CavaleiroCrocodilo (ou studio/versao_antes_Realismo_0812).\n"
       "-- CavaleiroCrocodilo (ModuleScript em ReplicatedStorage): por quadro (15 qps), centro do LowerTorso no espaco LOCAL DO PIVO\n"
       "-- do crocodilo (lt = x,y,z) e a rotacao de cada parte R15 nos eixos do crocodilo (quaternion x,y,z,w).\n")
corpo_txt = "\n".join(acao_luau(nm, saida[nm][0], saida[nm][1]) for nm in ("Montar", "Desmontar", "MontarDireita", "DesmontarDireita"))
mod = cab + "return {fps = 15, partes = {%s}, acoes = {\n%s%s\n}}\n" % (", ".join('"%s"' % p for p in PARTES), corpo_txt, ms)
open(SAI, "w", encoding="utf-8", newline="\n").write(mod)
print("COREOGRAFIA_OK", SAI, len(mod))
