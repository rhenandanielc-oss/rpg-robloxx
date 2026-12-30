"""Rig R5 (11/11/2026): pesos do peito/ventre. Pedido do usuario ("Ajusta, deixe mais realista") sobre a proposta de ajustar os pesos
do peito. Parte do R4 aprovado (rig4/Bufalo_R4_rig.blend, NAO alterado) e grava rig5/Bufalo_R5_rig.blend.
Diagnostico (r5_00_pesos_peito_diag.py): vertices do peito e da barriga dominados pelo tronco (Coluna2/3) levavam 0,15-0,34 de
Braco/Antebraco ate no meio da barriga (y -2..-1, atras do cotovelo); quando a pata sai de sob o corpo (Espojar) a pele ia junto
(arestas 12x). Regra: em vertices do TRONCO (osso dominante Coluna1/2/3, Pelve, Corcova, Escapula), o peso de cada osso de pata
(Braco/Antebraco/Canela, Coxa/Perna) cai com a distancia do vertice ao SEGMENTO do osso: inteiro ate 0,8 stud, zero a partir de
2,6 (suave); Antebraco/Canela/Perna x0,5 adicional (so o osso de cima segura a pele do sovaco/virilha). O peso tirado vai para o
osso de tronco dominante. Malha, rig, nomes e contagem de ossos inalterados. Uso:
blender -b rig4/Bufalo_R4_rig.blend -P build/r5_01_pesos_peito.py -- rig5/Bufalo_R5_rig.blend <relatorio.json>"""
import bpy, sys, os, json
import numpy as np
from mathutils import Vector as V
A = sys.argv[sys.argv.index("--") + 1:]
arm = bpy.data.objects["Bufalo_Rig"]; P = bpy.data.objects["Bufalo_Colossal"]; B = arm.data.bones
TRONCO = ("Coluna1", "Coluna2", "Coluna3", "Pelve", "Corcova", "EscapulaE", "EscapulaD")
PATA_CIMA = ("BracoE", "BracoD", "CoxaE", "CoxaD"); PATA_BAIXO = ("AntebracoE", "AntebracoD", "CanelaE", "CanelaD", "PernaE", "PernaD")
D0, D1 = 0.8, 2.6
def ss(x): x = max(0.0, min(1.0, x)); return x * x * (3 - 2 * x)
def dist_seg(p, a, b):
    ab = b - a; t = max(0.0, min(1.0, (p - a).dot(ab) / max(ab.length_squared, 1e-9))); return (p - (a + ab * t)).length
gi = {g.name: g for g in P.vertex_groups}; gn = {g.index: g.name for g in P.vertex_groups}
mud = 0; tirado = {}; antes = {}
for v in P.data.vertices:
    w = {gn[q.group]: q.weight for q in v.groups}
    if not w: continue
    dom = max(w, key=w.get)
    if dom not in TRONCO: continue
    novo = dict(w); total_tirado = 0.0
    for b in PATA_CIMA + PATA_BAIXO:
        if b not in w or w[b] <= 0: continue
        d = dist_seg(v.co, B[b].head_local, B[b].tail_local); f = 1.0 - ss((d - D0) / (D1 - D0))
        if b in PATA_BAIXO: f *= 0.5
        nw = w[b] * f
        if nw < w[b] - 1e-4: total_tirado += w[b] - nw; tirado[b] = tirado.get(b, 0.0) + w[b] - nw; novo[b] = nw
    if total_tirado > 1e-4:
        novo[dom] = novo[dom] + total_tirado; mud += 1
        for b, x in novo.items():
            if x <= 1e-4: gi[b].remove([v.index])
            else: gi[b].add([v.index], x, "REPLACE")
os.makedirs(os.path.dirname(os.path.abspath(A[0])), exist_ok=True)
rel = {"vertices_alterados": mud, "peso_tirado_por_osso": {k: round(x, 2) for k, x in sorted(tirado.items(), key=lambda i: -i[1])}, "D0": D0, "D1": D1}
print("R5_PESOS", json.dumps(rel)); json.dump(rel, open(A[1], "w"), indent=1)
P["etapa_pesos"] = "R5 11/11: pesos de pata no tronco caem com a distancia ao osso (peito/ventre); base R4 aprovado"
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(A[0])); print("R5_OK")
