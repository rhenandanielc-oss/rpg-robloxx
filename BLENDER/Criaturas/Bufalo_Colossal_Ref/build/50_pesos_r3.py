"""R3: revisao dos pesos da pele do R2 a partir do diagnostico (48/49). Esqueleto, pivos e pecas rigidas nao mudam.
Correcoes (cada uma resolve um defeito localizado):
0) PIVO DA CAUDA reposicionado sobre a cauda real (pende para -X); 1b) entre as patas a coluna domina (sem corte E/D
   na capa do peito); 1c) Mandibula so a frente da articulacao (vazava para garganta/peito).
1) PATAS EXCLUSIVAS: abaixo do tronco, cada vertice so fica com ossos da pata mais proxima (distancia a cadeia de
   ossos) + coluna/pelve. R2: a canela dianteira D tinha ate 0,63 de QuartelaTrasE (espeto de 3,1 stud ao flexionar a
   traseira E).
2) CABECA/PESCOCO SEM OSSO DE PATA: a frente de y = -9,0 (lado da cabeca, capa da bochecha) Escapula/Braco/Antebraco
   saem; entre -9,0 e -7,6 saem em degrade. O peso vai para Pescoco/Pescoco2/Cabeca pela posicao ao longo do pescoco.
   R2: bochecha/capa com 0,2-0,5 de Braco/Escapula esticava 1,5 stud ao virar a cabeca.
3) BRACO SO ABAIXO DO OMBRO: acima da articulacao (z do ombro - 0,3) o peso do Braco passa para a Escapula (degrade
   de 1,0 stud). R2: capa do ombro em z 8,7 com Braco esticava 0,85 ao erguer a pata.
4) CAUDA SO NA CAUDA: pesos Cauda* so a menos de 0,9 stud da cadeia da cauda; fora disso vao para Pelve/coxa vizinha.
   Cauda4 passa a pesar o tufo (antes sem peso, garantida por triangulo artificial no export).
5) CANTOS DA BOCA: corte seco cabeca/mandibula so dentro da fenda; na pele lateral, degrade vertical largo (canto em V
   em vez de paineis verticais).
7) cadeia do pescoco suave (funcoes-triangulo em y) em vez de limites secos;
6) suavizacao leve (cabeca/mandibula travadas), maximo 4 influencias, normalizacao.
Uso: blender -b rig/Bufalo_R2_rig.blend -P 50_pesos_r3.py -- <saida.blend>"""
import bpy, sys, os, math, json
import numpy as np
from mathutils import Vector as V
SAIDA = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
JB = json.load(open(os.path.join(os.path.dirname(bpy.data.filepath), "boca.json")))
sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; PELE = bpy.data.objects["Bufalo_Colossal"]; me = PELE.data; n = len(me.vertices)
# 0) PIVO DA CAUDA: a cauda do modelo pende para o lado direito do animal (x -1,7..-2,7, y 11-12); no R2 a cadeia estava
#    em x = 0 (a mais de 0,9 stud da pele). Cadeia nova pelos centros de fatias de altura da propria cauda.
CC = np.array([tuple(v.co) for v in me.vertices]); T = CC[CC[:, 1] > 10.3]
def centro_cauda(zz):
    q = T[np.abs(T[:, 2] - zz) < 0.3]; return V((float(q[:, 0].mean()), float(q[:, 1].mean()), zz))
PTS = [V((0.0, 10.45, 10.2)), centro_cauda(9.2), centro_cauda(7.6), centro_cauda(6.0), centro_cauda(4.6)]
for x_ in sc.objects: x_.select_set(False)
arm.select_set(True); bpy.context.view_layer.objects.active = arm; bpy.ops.object.mode_set(mode="EDIT")
for k_, nm in enumerate(("Cauda1", "Cauda2", "Cauda3", "Cauda4")):
    eb = arm.data.edit_bones[nm]; eb.use_connect = False; eb.head = PTS[k_]; eb.tail = PTS[k_ + 1]; eb.roll = 0.0
for k_, nm in enumerate(("Cauda2", "Cauda3", "Cauda4")): arm.data.edit_bones[nm].use_connect = True
bpy.ops.object.mode_set(mode="OBJECT")
print("CAUDA nova cadeia", [tuple(round(c, 2) for c in p_) for p_ in PTS])
B = {b.name: (V(b.head_local), V(b.tail_local)) for b in arm.data.bones}
ZLIVRE = 7.0              # abaixo disso a cauda pende livre (acima, colada a nadega)
def suave(x): x = max(0.0, min(1.0, x)); return x * x * (3 - 2 * x)
def dseg(p, a, b):
    ab = b - a; t = max(0.0, min(1.0, (p - a).dot(ab) / max(ab.length_squared, 1e-9))); return (p - (a + ab * t)).length
PATAS = {"DE": ["EscapulaE", "BracoE", "AntebracoE", "CanelaE", "QuartelaE"], "DD": ["EscapulaD", "BracoD", "AntebracoD", "CanelaD", "QuartelaD"],
         "TE": ["CoxaE", "PernaE", "CanelaTrasE", "QuartelaTrasE"], "TD": ["CoxaD", "PernaD", "CanelaTrasD", "QuartelaTrasD"]}
DONO = {b: k for k, bs in PATAS.items() for b in bs}
CAUDA = ["Cauda1", "Cauda2", "Cauda3", "Cauda4"]; PATA_SUP = ("Escapula", "Braco", "Antebraco")
gn = {g.index: g.name for g in PELE.vertex_groups}
def grupo(nm): return PELE.vertex_groups.get(nm) or PELE.vertex_groups.new(name=nm)
W = [dict((gn[g.group], g.weight) for g in v.groups if g.weight > 0) for v in me.vertices]
# CAUDA_LIVRE=1 (malha E4 em diante): a cauda e peca propria (ilha separada atras, y > 9). So a ilha da cauda usa Cauda1-4.
LIVRE = os.environ.get("CAUDA_LIVRE") == "1"; TV = set()
if LIVRE:
    import bmesh as _bm2
    _b = _bm2.new(); _b.from_mesh(me); _b.verts.ensure_lookup_table(); _il = [-1] * len(_b.verts); _k = 0
    for _v in _b.verts:
        if _il[_v.index] >= 0: continue
        _p = [_v]; _il[_v.index] = _k
        while _p:
            _a = _p.pop()
            for _e in _a.link_edges:
                _o = _e.other_vert(_a)
                if _il[_o.index] < 0: _il[_o.index] = _k; _p.append(_o)
        _k += 1
    _b.free(); _il = np.array(_il); _cc = np.array([tuple(v.co) for v in me.vertices]); _maior = np.bincount(_il).argmax()
    for _i in range(_k):
        _idx = np.nonzero(_il == _i)[0]; _c = _cc[_idx].mean(0)
        if _i != _maior and _c[1] > 9.0 and _c[2] > 2.0: TV.update(_idx.tolist())
    print("CAUDA livre: vertices da peca da cauda", len(TV))
CO = [v.co.copy() for v in me.vertices]
cont = {"patas": 0, "cabeca": 0, "ombro": 0, "cauda": 0, "comissura": 0}
def dist_pata(p, k): return min(dseg(p, *B[b]) for b in PATAS[k] if b not in ("EscapulaE", "EscapulaD"))
def mover(w, de, para, f=1.0):
    q = w.get(de, 0.0) * f
    if q <= 0: return 0.0
    w[de] -= q; w[para] = w.get(para, 0.0) + q; return q
for i, p in enumerate(CO):
    w = W[i]
    # 1) patas exclusivas (abaixo do tronco)
    if p.z < 6.5 and any(b in DONO for b in w):
        perto = min(PATAS, key=lambda k: dist_pata(p, k))
        for b in list(w):
            if b in DONO and DONO[b] != perto:
                # o osso equivalente da pata certa (mesmo indice na cadeia) recebe o peso
                alvo = min(PATAS[perto], key=lambda bb: dseg(p, *B[bb])); mover(w, b, alvo); cont["patas"] += 1
    # 1b) ENTRE AS PATAS (capa do peito / barriga entre as patas): coluna domina, patas so perto delas
    if p.z < 6.5 and any(b in DONO for b in w):
        par = "D" if p.y < 0 else "T"; xs = [abs(B[PATAS[par + l][-1]][1].x) for l in "ED"]; lim = 0.55 * min(xs)
        if abs(p.x) < lim:
            f = 1 - suave((abs(p.x) - 0.3) / max(lim - 0.3, 0.1)); esp = "Pelve" if par == "T" else ("Coluna3" if p.y < -3.0 else "Coluna2")
            for b in list(w):
                if b in DONO: mover(w, b, esp, f)
    # 1c) mandibula so a frente da articulacao
    if p.y > -10.9 and w.get("Mandibula", 0) > 0: mover(w, "Mandibula", "Cabeca" if p.y < -10.4 else "Pescoco2"); cont["cabeca"] += 1
    # 2) cabeca/pescoco sem osso de pata
    if p.y < -7.6 and p.z > 4.6:
        f = 1.0 if p.y < -9.0 else suave((-7.6 - p.y) / 1.4)
        destino = "Cabeca" if p.y < -10.4 else ("Pescoco2" if p.y < -8.6 else "Pescoco")
        for b in list(w):
            if b.startswith(PATA_SUP) and mover(w, b, destino, f) > 0: cont["cabeca"] += 1
    # 3) braco so abaixo do ombro
    for lado in "ED":
        b = "Braco" + lado
        if w.get(b, 0) > 0:
            zo = B[b][0].z - 0.3
            if p.z > zo:
                if mover(w, b, "Escapula" + lado, suave((p.z - zo) / 1.0)) > 0: cont["ombro"] += 1
    # 4) cauda: pesos pela distancia a cadeia NOVA (1/d^4); fora de 0,9 stud nada de cauda
    ds = [dseg(p, *B[c]) for c in CAUDA]; dc = min(ds)
    for c in CAUDA:
        if w.get(c, 0) > 0 and dc > 0.9:
            lado = "E" if p.x > 0 else "D"; alvo = "Coxa" + lado if p.z < 9.0 and abs(p.x) > 1.2 else "Pelve"; mover(w, c, alvo); cont["cauda"] += 1
    if LIVRE and i not in TV:
        for c in CAUDA:
            if w.get(c, 0) > 0:
                lado = "E" if p.x > 0 else "D"; alvo = "Coxa" + lado if p.z < 9.0 and abs(p.x) > 1.2 else "Pelve"; mover(w, c, alvo); cont["cauda"] += 1
    elif (LIVRE and i in TV) or (dc < 0.9 and p.y > 10.2):
        # posicao ao longo da cadeia (comprimento de arco) -> 2 ossos vizinhos em degrade linear perto da junta
        # (1/d^4 por segmento rasgava o tufo em lascas: fronteiras duras entre segmentos)
        melhor = None; acum = 0.0
        for ci, c in enumerate(CAUDA):
            a_, b_ = B[c]; ab = b_ - a_; t_ = max(0.0, min(1.0, (p - a_).dot(ab) / max(ab.length_squared, 1e-9))); d_ = (p - (a_ + ab * t_)).length
            if melhor is None or d_ < melhor[0]: melhor = (d_, ci, t_)
        _, ci, t_ = melhor; pes = {CAUDA[ci]: 1.0}
        if t_ > 0.7 and ci < 3: f_ = (t_ - 0.7) / 0.6; pes = {CAUDA[ci]: 1 - f_, CAUDA[ci + 1]: f_}
        elif t_ < 0.3 and ci > 0: f_ = (0.3 - t_) / 0.6; pes = {CAUDA[ci]: 1 - f_, CAUDA[ci - 1]: f_}
        elif t_ < 0.5 and ci == 0: f_ = (0.5 - t_) / 0.5 * 0.6; pes = {"Cauda1": 1 - f_, "Pelve": f_}
        # a cauda da malha de jogo esta FUNDIDA a nadega direita (volume de raio 0,25 uniu as cascas): a parte de cima
        # (Cauda1/Cauda2, colada) fica presa a Pelve; so a ponta pendente (Cauda3/Cauda4) se move. Pendente: peca propria.
        livre = 1.0 if LIVRE else suave((ZLIVRE - p.z) / 1.2)
        pes2 = {}
        for c, x_ in pes.items():
            if not LIVRE and c in ("Cauda1", "Cauda2", "Pelve"): pes2["Pelve"] = pes2.get("Pelve", 0) + x_
            else: pes2[c] = pes2.get(c, 0) + x_ * livre; pes2["Pelve"] = pes2.get("Pelve", 0) + x_ * (1 - livre)
        k = 1.0 if LIVRE else suave((0.9 - dc) / 0.45)
        for b in list(w): w[b] *= (1 - k)
        for c, x_ in pes2.items(): w[c] = w.get(c, 0) + k * x_
        cont["cauda"] += 1
    # 5) CANTOS DA BOCA: no R2 o corte cabeca/mandibula era seco (0/1) em toda a frente da comissura, inclusive na pele
    #    LATERAL fora da fenda -> os cantos abriam em paineis verticais. Corte seco so dentro da fenda; fora dela (bochecha)
    #    degrade vertical largo (+-0,35 stud) e mais largo perto da comissura, para o canto abrir em V.
    t_ = max(0.0, min(1.0, (p.y - JB["YF"]) / (JB["YC"] + 0.05 - JB["YF"]))); hw = 0.5 * (1 - 0.6 * t_ ** 3)
    lzp = JB["ZF"] + (JB["ZC"] - JB["ZF"]) * t_
    dx = abs(p.x - JB["X0"]) - hw
    if p.y < JB["YC"] + 0.4 and dx > -0.03 and dx < 1.2 and abs(p.z - lzp) < 0.6:
        tot = w.get("Mandibula", 0) + w.get("Cabeca", 0)
        if tot > 0.3:
            larg = 0.25 + 0.3 * suave(dx / 0.8) + 0.25 * suave((p.y - (JB["YC"] - 0.4)) / 0.6)
            wm = tot * suave((lzp - p.z) / (2 * larg) + 0.5)
            mist = suave((dx + 0.03) / 0.12)                      # entra aos poucos a partir da borda da fenda
            w["Mandibula"] = w.get("Mandibula", 0) * (1 - mist) + wm * mist; w["Cabeca"] = tot - w["Mandibula"]; cont["comissura"] += 1
# 7) CADEIA DO PESCOCO SUAVE: a soma dos pesos de Coluna3/Pescoco/Pescoco2/Cabeca de cada vertice entre y -10,6 e -4,6
#    (acima da barriga) e redistribuida por funcoes-triangulo nos nos da cadeia (Coluna3 -5,0 | Pescoco -7,2 |
#    Pescoco2 -9,0 | Cabeca -10,6). Na 1a versao do R3 o destino era por limites secos de y e a torcao se concentrava
#    numa faixa vertical da capa ao virar a cabeca. A cabeca rigida (y < -10,6) nao muda.
NOS = [("Coluna3", -5.0), ("Pescoco", -7.2), ("Pescoco2", -9.0), ("Cabeca", -10.6)]
def chapeu(yy):
    if yy >= NOS[0][1]: return {NOS[0][0]: 1.0}
    if yy <= NOS[-1][1]: return {NOS[-1][0]: 1.0}
    for (a_, ya), (b_, yb) in zip(NOS, NOS[1:]):
        if yb <= yy <= ya: t_ = (ya - yy) / (ya - yb); t_ = t_ * t_ * (3 - 2 * t_); return {a_: 1 - t_, b_: t_}
cadeia = {nm for nm, _ in NOS}; n7 = 0
for i, p in enumerate(CO):
    if not (-10.6 < p.y < -4.6 and p.z > 4.6): continue
    w = W[i]; s_ = sum(w.get(b, 0) for b in cadeia)
    if s_ <= 1e-4: continue
    for b in cadeia: w.pop(b, None)
    for b, x_ in chapeu(p.y).items(): w[b] = w.get(b, 0) + s_ * x_
    n7 += 1
cont["cadeia_pescoco"] = n7
for i, w in enumerate(W):
    for g in list(me.vertices[i].groups): PELE.vertex_groups[g.group].remove([i])
    tot = sum(v for v in w.values() if v > 0)
    for b, v in w.items():
        if v > 1e-4: grupo(b).add([i], v / tot, "REPLACE")
print("CORRECOES (vertices tocados)", cont)
for x in sc.objects: x.select_set(False)
PELE.select_set(True); bpy.context.view_layer.objects.active = PELE
travados = {"Mandibula", "Cabeca"}
for g in PELE.vertex_groups: g.lock_weight = g.name in travados
bpy.ops.object.mode_set(mode="WEIGHT_PAINT"); bpy.ops.object.vertex_group_smooth(group_select_mode="ALL", factor=0.4, repeat=2); bpy.ops.object.mode_set(mode="OBJECT")
for g in PELE.vertex_groups: g.lock_weight = False
# a suavizacao espalha de novo um pouco: reaplica a exclusividade das patas e da cauda nos vertices afetados (sem degrade)
gn = {g.index: g.name for g in PELE.vertex_groups}; rees = 0
for v in me.vertices:
    p = v.co; w = {gn[g.group]: g.weight for g in v.groups}
    mudou = False
    if p.z < 6.5 and any(b in DONO for b in w):
        perto = min(PATAS, key=lambda k: dist_pata(p, k))
        for b in list(w):
            if b in DONO and DONO[b] != perto: w.pop(b); mudou = True
    if (LIVRE and v.index not in TV) or (not LIVRE and min(dseg(p, *B[c]) for c in CAUDA) > 0.9):
        for c in CAUDA:
            if c in w: w.pop(c); mudou = True
    if p.y > -10.9 and "Mandibula" in w: w.pop("Mandibula"); mudou = True
    if p.y < -9.0 and p.z > 4.6:
        for b in list(w):
            if b.startswith(PATA_SUP): w.pop(b); mudou = True
    if mudou:
        rees += 1; tot = sum(w.values()) or 1.0
        for g in list(v.groups): PELE.vertex_groups[g.group].remove([v.index])
        for b, x in w.items(): grupo(b).add([v.index], x / tot, "REPLACE")
print("REAPLICADO apos suavizar:", rees)
# CAUDA FUNDIDA: a cauda da malha de jogo esta unida a nadega/coxa direita em quase todo o comprimento (o volume de
# raio 0,25 juntou as cascas). Qualquer peso proprio rasga a pele de ligacao (testado: 1/d^4, degrade pela cadeia e so a
# ponta livre; todos com lascas). Ate a cauda virar peca propria (proposta), cada vertice da cauda copia os pesos do
# vertice mais proximo FORA da cauda: ela acompanha a nadega/coxa sem rasgar. Os ossos da cauda ficam no lugar certo.
from mathutils.kdtree import KDTree
gn = {g.index: g.name for g in PELE.vertex_groups}
def na_cauda(p): return (not LIVRE) and p.y > 10.2 and min(dseg(p, *B[c]) for c in CAUDA) < 0.9
fora = [v.index for v in me.vertices if not na_cauda(v.co) and v.co.y > 7.0]
kd = KDTree(max(1, len(fora)))
for i_ in fora: kd.insert(me.vertices[i_].co, i_)
kd.balance(); copiados = 0
for v in me.vertices:
    if not na_cauda(v.co): continue
    _, j, _ = kd.find(v.co); wj = {gn[g.group]: g.weight for g in me.vertices[j].groups}
    for g in list(v.groups): PELE.vertex_groups[g.group].remove([v.index])
    for b, x_ in wj.items(): grupo(b).add([v.index], x_, "REPLACE")
    copiados += 1
print("CAUDA fundida: vertices que copiam a pele vizinha", copiados)
bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4)
bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False)
semp = sum(1 for v in me.vertices if not v.groups); infl = max(len([g for g in v.groups if g.weight > 1e-4]) for v in me.vertices)
soma = max(abs(sum(g.weight for g in v.groups) - 1) for v in me.vertices if v.groups)
usados = {gn2.name for gn2 in PELE.vertex_groups if any(g.group == gn2.index and g.weight > 1e-3 for v in me.vertices for g in v.groups)}
print("PESOS R3: sem peso", semp, "max influencias", infl, "erro max da soma", round(soma, 6), "ossos com peso na pele", len(usados), "Cauda4 com peso:", "Cauda4" in usados)
bpy.ops.wm.save_as_mainfile(filepath=SAIDA); print("R3_OK", SAIDA)
