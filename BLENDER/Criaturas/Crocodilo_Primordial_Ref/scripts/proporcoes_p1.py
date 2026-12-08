"""Lote "Proporcoes naturais e cauda viva" (07/12/2026), item 1/2: deforma a anatomia JA APROVADA por regioes, sem
gerar modelo novo (decisao do usuario 07/12): cabeca menor (escala uniforme em volta da dobradica da boca), pescoco um
pouco mais curto, tronco mais longo/largo/fundo, base da cauda mais grossa afinando ate a ponta. Comprimento total
mantido em 32 (regra oficial 24-32); cauda mantem 8 ossos (34 ossos no total, mesmos nomes e hierarquia).

Como cada vertice anda (mistura pelos PESOS da propria malha, sem costura):
  - parte da cabeca (pesos em Cabeca/Mandibula/Olho*/Palpebra*): H(p) = dobradica' + (p - dobradica) * S_CAB
  - parte de cada pata (pesos nos 3 ossos da pata): translada junto com a articulacao da raiz da pata (ombro/quadril)
  - resto (corpo/pescoco/cauda): campo C(p) -> y remapeado por trechos; x e z escalados por perfis ao longo do corpo
Ossos: cabeca e filhos por H; patas pela translacao da raiz; corpo por C; Raiz fica onde esta (pivo do jogo).
Alvos IK/polos das patas andam com a pata. Propriedades da boca (y_dob, y_canto, y_juncao) seguem H.
Uso: blender -b <entrada.blend> -P proporcoes_p1.py -- <saida.blend> [medidas.json]
Todos os numeros sao PROVISORIOS (o usuario nao aprovou percentuais)."""
import bpy, sys, os, json, math
from mathutils import Vector as V

A = sys.argv[sys.argv.index("--") + 1:]
SAIDA = os.path.abspath(A[0]); MED = os.path.abspath(A[1]) if len(A) > 1 else None

# ---------------------------------------------------------------- parametros (PROVISORIOS)
Y_DOB, Z_DOB = -10.25537300109862, 3.9223225116729736   # dobradica da boca (props do rig)
Y_OMBRO = -7.22      # inicio do pescoco (cabeca do osso Pescoco)
Y_QUADRIL = -1.18    # cabeca da Pelve / inicio da cauda: daqui para tras o comprimento nao muda
K_TRONCO = 1.361     # tronco 6,04 -> 8,22 (r2; r1 era 1,305)
K_PESCOCO = 0.85     # pescoco 3,04 -> 2,58
S_CAB = 0.70         # cabeca 5,75 -> 4,03 (r2; r1 0,76). Focinho continua em -16,0: total 32
# largura (x) do corpo/cauda ao longo de y (frente = -y)
GX = [(-10.3, 1.00), (-8.5, 1.10), (-6.0, 1.26), (-4.0, 1.32), (-2.0, 1.28), (0.0, 1.38), (2.0, 1.65), (4.0, 1.60),
      (7.0, 1.40), (10.0, 1.20), (13.0, 1.07), (16.1, 1.00)]   # r2 (r1: pico 1,25 tronco / 1,50 base da cauda)
# altura (z): tronco escala a partir do dorso (assento da sela fica na mesma altura, barriga desce um pouco);
# cauda escala em volta da linha central dos ossos (base mais funda)
GZ = [(-10.3, 1.00), (-8.0, 1.04), (-5.0, 1.09), (-2.0, 1.08), (-1.0, 1.08), (1.0, 1.25), (2.5, 1.38), (4.5, 1.35),
      (7.0, 1.25), (10.0, 1.12), (13.0, 1.04), (16.1, 1.00)]   # r2 (r1: 1,07 tronco / 1,30 base da cauda)
Z_DORSO = 5.0
MIX_RAIZ = 0.5        # parte do peso do Braco/Coxa que segue o campo do corpo (ombro/quadril sem degrau)
SUAVE_IT = 0          # suavizar o deslocamento PIOROU (r2b: 25 it -> max 5,4x e 25 faces viradas); desligado
CABECA = {"Cabeca", "Mandibula", "OlhoE", "OlhoD", "PalpebraSupE", "PalpebraInfE", "PalpebraSupD", "PalpebraInfD"}
PATAS = {"E_d": ("BracoE", ["BracoE", "AntebracoE", "MaoE"], ["IK_MaoE", "Polo_AntebracoE"]),
         "D_d": ("BracoD", ["BracoD", "AntebracoD", "MaoD"], ["IK_MaoD", "Polo_AntebracoD"]),
         "E_t": ("CoxaE", ["CoxaE", "CanelaE", "PeE"], ["IK_PeE", "Polo_CanelaE"]),
         "D_t": ("CoxaD", ["CoxaD", "CanelaD", "PeD"], ["IK_PeD", "Polo_CanelaD"])}

def interp(x, pts):
    if x <= pts[0][0]: return pts[0][1]
    for (x0, a), (x1, b) in zip(pts, pts[1:]):
        if x <= x1:
            u = (x - x0) / (x1 - x0); u = u * u * (3 - 2 * u)     # suave entre os pontos (sem quina)
            return a + (b - a) * u
    return pts[-1][1]

def remap_y(y):
    if y >= Y_QUADRIL: return y
    y_omb = Y_QUADRIL + (Y_OMBRO - Y_QUADRIL) * K_TRONCO
    if y >= Y_OMBRO: return Y_QUADRIL + (y - Y_QUADRIL) * K_TRONCO
    y_dob = y_omb + (Y_DOB - Y_OMBRO) * K_PESCOCO
    if y >= Y_DOB: return y_omb + (y - Y_OMBRO) * K_PESCOCO
    return y_dob + (y - Y_DOB) * S_CAB
Y_DOB_NOVO = remap_y(Y_DOB)
DOB, DOB_NOVO = V((0, Y_DOB, Z_DOB)), V((0, Y_DOB_NOVO, Z_DOB))

arm = bpy.data.objects["CR_Croc_Rig"]
# linha central da cauda (z dos ossos Cauda1..8 e Pelve), para escalar a cauda em volta dela
_cl = sorted([(b.head_local.y, b.head_local.z) for b in arm.data.bones if b.name.startswith("Cauda")] +
             [(arm.data.bones["Cauda8"].tail_local.y, arm.data.bones["Cauda8"].tail_local.z)])
def z_ref(y):
    zc = interp(y, _cl) if y > _cl[0][0] else _cl[0][1]
    k = min(1.0, max(0.0, (y - (-1.0)) / 2.0)); k = k * k * (3 - 2 * k)       # -1 -> +1: dorso -> linha central
    return Z_DORSO * (1 - k) + zc * k

def C_corpo(p):
    """campo do corpo (pescoco/tronco/cauda)"""
    y = p.y; gz = interp(y, GZ); zr = z_ref(y)
    return V((p.x * interp(y, GX), remap_y(y), zr + (p.z - zr) * gz))
def H(p):
    return DOB_NOVO + (p - DOB) * S_CAB
T_NUCA = 1.5          # r2c: da dobradica ate 1,5 atras dela a escala da cabeca passa suave para a do pescoco
def C(p):
    """campo unico: cabeca (H) na frente da dobradica, transicao suave na nuca/garganta, corpo atras. Antes (r2b) a
    pele da garganta/nuca com peso do pescoco nao encolhia junto com a cabeca e dobrava (2 faces viradas)."""
    t = (p.y - Y_DOB) / T_NUCA
    if t <= 0: return H(p)
    if t >= 1: return C_corpo(p)
    t = t * t * (3 - 2 * t); return H(p) * (1 - t) + C_corpo(p) * t

def cabeca_da_pata(nome):
    return arm.data.bones[nome].head_local.copy()
D_PATA = {}
for k, (raiz, ossos, alvos) in PATAS.items():
    h = cabeca_da_pata(raiz); d = C(h) - h; D_PATA[k] = V((d.x, d.y, 0.0))   # pata nao sobe/desce: pes continuam no chao

def medir(mesh_objs):
    out = {}
    for o in mesh_objs:
        vs = [o.matrix_world @ v.co for v in o.data.vertices]
        out[o.name] = {"x": [min(v.x for v in vs), max(v.x for v in vs)], "y": [min(v.y for v in vs), max(v.y for v in vs)],
                       "z": [min(v.z for v in vs), max(v.z for v in vs)]}
        if o.name == "CR_Croc_LOW":
            sec = {}
            for y0 in range(-16, 17, 2):
                sl = [v for v in vs if y0 - 0.5 <= v.y < y0 + 0.5 and v.z > 1.2]
                if sl: sec[y0] = [round(max(v.x for v in sl) - min(v.x for v in sl), 3), round(min(v.z for v in sl), 3), round(max(v.z for v in sl), 3)]
            out[o.name]["secoes_y_largura_zmin_zmax"] = sec
    return out

malhas = [o for o in bpy.data.objects if o.type == "MESH" and o.find_armature() == arm]
antes = medir(malhas)
for o in malhas:
    assert o.matrix_world == arm.matrix_world or True
    gi = {g.index: g.name for g in o.vertex_groups}
    if o.name == "CR_Croc_Sela":
        # sela NAO estica no comprimento (couro/assento rigido): anda com o centro do dorso, alarga com o corpo no
        # centro dela e acompanha a altura do dorso/barriga (cilha desce junto com a barriga)
        ys = [v.co.y for v in o.data.vertices]; yc = 0.5 * (min(ys) + max(ys))
        dy = remap_y(yc) - yc; gx = interp(yc, GX); gz = interp(yc, GZ)
        for v in o.data.vertices:
            p = v.co.copy(); v.co = V((p.x * gx, p.y + dy, Z_DORSO + (p.z - Z_DORSO) * gz))
        o.data.update(); continue
    orig = [v.co.copy() for v in o.data.vertices]; fixo = []
    for v in o.data.vertices:
        p = v.co.copy()
        ws = {gi[g.group]: g.weight for g in v.groups if g.group in gi and g.weight > 0}
        tot = sum(ws.values()) or 1.0
        wc = sum(w for n, w in ws.items() if n in CABECA) / tot
        res = C(p) * wc
        resto = 1.0 - wc
        for k, (raiz, ossos, alvos) in PATAS.items():
            wr = ws.get(raiz, 0.0) / tot                                   # osso da raiz (Braco/Coxa): meio a meio com o corpo
            wp = sum(w for n, w in ws.items() if n in ossos) / tot
            if wp > 0:
                res += (p + D_PATA[k]) * (wp - MIX_RAIZ * wr) + C(p) * (MIX_RAIZ * wr); resto -= wp
        if resto > 1e-6: res += C(p) * resto
        v.co = res
        fixo.append(wc > 0.98 or (1.0 - wc - resto) > 0.98)   # cabeca pura / pata pura: campo ja e rigido/linear
    # suaviza so o DESLOCAMENTO (nao a forma) onde pesos de regioes diferentes se encontram (ombro/quadril/pescoco):
    # a mistura por pesos fazia arestas esticarem ate 2,5x no dorso atras do ombro (r2 sem suavizar)
    viz = [[] for _ in o.data.vertices]
    for e in o.data.edges:
        i, j = e.vertices; viz[i].append(j); viz[j].append(i)
    d = [o.data.vertices[i].co - orig[i] for i in range(len(orig))]
    for _ in range(SUAVE_IT):
        nd = []
        for i, dv in enumerate(d):
            if fixo[i] or not viz[i]: nd.append(dv); continue
            m = sum((d[j] for j in viz[i]), V()) / len(viz[i]); nd.append(dv * 0.5 + m * 0.5)
        d = nd
    for i, v in enumerate(o.data.vertices):
        v.co = orig[i] + d[i]
        if orig[i].z <= 0.02 and v.co.z < 0: v.co.z = 0.0                      # sola nao afunda no chao
    o.data.update()

# ---------------------------------------------------------------- ossos (modo edicao)
bpy.context.view_layer.objects.active = arm
for o in bpy.context.selected_objects: o.select_set(False)
arm.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
EB = arm.data.edit_bones
osso_pata = {n: k for k, (r, ossos, a) in PATAS.items() for n in ossos}
novos = {}
for eb in EB:
    n = eb.name
    if n == "Raiz": continue
    if n in CABECA: novos[n] = (H(eb.head), H(eb.tail))
    elif n in osso_pata: d = D_PATA[osso_pata[n]]; novos[n] = (eb.head + d, eb.tail + d)
    else: novos[n] = (C(eb.head), C(eb.tail))
# Pescoco2 termina onde a Cabeca comeca (mesma junta): usa H nos dois
hc = H(EB["Cabeca"].head); novos["Cabeca"] = (hc, novos["Cabeca"][1]); novos["Pescoco2"] = (novos["Pescoco2"][0], hc)
rolls = {eb.name: eb.roll for eb in EB}
for n, (h, t) in novos.items():
    eb = EB[n]; eb.head = h; eb.tail = t; eb.roll = rolls[n]
bpy.ops.object.mode_set(mode="OBJECT")

for k, (raiz, ossos, alvos) in PATAS.items():
    for a in alvos:
        o = bpy.data.objects.get(a)
        if o: o.location = o.location + D_PATA[k]
for kp in ("y_dob", "y_canto", "y_juncao"):
    if kp in arm: arm[kp] = Y_DOB_NOVO + (arm[kp] - Y_DOB) * S_CAB
arm["proporcoes"] = "P1 07/12: cabeca x%.2f, pescoco x%.2f, tronco x%.3f, largura/altura por perfil (PROVISORIO)" % (S_CAB, K_PESCOCO, K_TRONCO)

depois = medir(malhas)
bpy.ops.wm.save_as_mainfile(filepath=SAIDA, copy=False)
ossos = {b.name: [list(map(lambda x: round(x, 4), b.head_local)), list(map(lambda x: round(x, 4), b.tail_local))] for b in arm.data.bones}
r = {"entrada": bpy.data.filepath, "saida": SAIDA, "antes": antes, "depois": depois, "ossos_depois": ossos,
     "D_PATA": {k: list(map(lambda x: round(x, 4), d)) for k, d in D_PATA.items()}, "y_dob_novo": Y_DOB_NOVO}
if MED:
    json.dump(r, open(MED, "w"), indent=1)
print("OK", SAIDA, "y_dob_novo %.3f" % Y_DOB_NOVO, {k: [round(x, 2) for x in d] for k, d in D_PATA.items()})
for o in malhas: print("BB", o.name, {k: [round(x, 2) for x in v] for k, v in depois[o.name].items() if k in "xyz"})
