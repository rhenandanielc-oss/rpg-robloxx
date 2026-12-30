"""QA das emendas entre clipes (lote 2): diferenca angular maxima por osso entre o ultimo quadro de um clipe e o primeiro
do seguinte, a partir dos JSON (quaternion local por osso). Uso: python 62_transicoes.py <dir_anim>"""
import json, math, sys, os
D = sys.argv[1]
def q(nome, i):
    d = json.load(open(os.path.join(D, "Bufalo_%s.json" % nome))); n = d["quadros"]; i = i % n if i >= 0 else n + i
    return {o: s[i * 7:i * 7 + 4] for o, s in d["ossos"].items()}, {o: s[i * 7 + 4:i * 7 + 7] for o, s in d["ossos"].items()}
def dif(a, b):
    (qa, ta), (qb, tb) = a, b; pior = (0, ""); despl = 0.0
    for o in qa:
        dot = abs(sum(x * y for x, y in zip(qa[o], qb[o]))); g = math.degrees(2 * math.acos(min(1.0, dot)))
        if g > pior[0]: pior = (round(g, 2), o)
        despl = max(despl, math.dist(ta[o], tb[o]))
    return {"graus_max": pior[0], "osso": pior[1], "transl_max": round(despl, 3)}
PARES = [("Arrancada", -1, "Corrida", 0, "emenda exata (arrancada termina no quadro 0 da corrida)"),
         ("Corrida", 0, "Frenagem", 0, "emenda exata (frenagem comeca no quadro 0 da corrida)"),
         ("Frenagem", -1, "Repouso", 0, "frenagem termina no repouso"),
         ("Repouso", 0, "Arrancada", 0, "arrancada parte do repouso"),
         ("Andar", 0, "Trote", 0, "cross-fade no jogo (so referencia)"), ("Trote", 0, "Corrida", 0, "cross-fade no jogo (so referencia)"),
         ("Andar", 0, "VirarE", 0, "cross-fade no jogo"), ("Andar", 0, "VirarD", 0, "cross-fade no jogo")]
if os.path.exists(os.path.join(D, "Bufalo_Deitar.json")):                 # lote 3
    PARES += [("Repouso", 0, "Deitar", 0, "deitar parte do repouso"), ("Deitar", -1, "Deitado", 0, "emenda exata"),
              ("Deitado", 0, "Levantar", 0, "emenda exata (levantar parte da pose deitada)"), ("Levantar", -1, "Repouso", 0, "levantar termina no repouso"),
              ("Repouso", 0, "Sacudir", 0, "parte do repouso"), ("Sacudir", -1, "Repouso", 0, "volta ao repouso"),
              ("Repouso", 0, "Susto", 0, "parte do repouso"), ("Susto", -1, "Repouso", 0, "volta ao repouso"),
              ("Repouso", 0, "Pastar", 0, "sem PastarEntrar (so referencia)")]
if os.path.exists(os.path.join(D, "Bufalo_PastarEntrar.json")):            # lote 3 revisado
    PARES += [("Repouso", 0, "PastarEntrar", 0, "entrada parte do repouso"), ("PastarEntrar", -1, "Pastar", 0, "emenda exata"),
              ("Pastar", 0, "PastarSair", 0, "emenda exata"), ("PastarSair", -1, "Repouso", 0, "saida termina no repouso")]
res = []
for a, ia, b, ib, nota in PARES:
    r = dif(q(a, ia), q(b, ib)); r.update({"de": "%s[%d]" % (a, ia), "para": "%s[%d]" % (b, ib), "nota": nota}); res.append(r); print("TRANS", r)
json.dump(res, open(os.path.join(D, "transicoes.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
