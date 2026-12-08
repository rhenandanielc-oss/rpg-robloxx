"""Le a saida do coreografia_cavaleiro.py (linhas QA) e mostra o resumo. Uso: ... | python resumo_qa_coreo.py"""
import sys, json
for l in sys.stdin:
    if not l.startswith("QA "):
        if "Error" in l or "Traceback" in l or "line " in l or "OK" in l: print(l.strip()[:300])
        continue
    d = json.loads(l[3:]); print("==", d["acao"], "vel", d["vel_quadril_max(studs/s)"])
    print(" pen>0.05", {k: v for k, v in d["penetracao_max(parte: studs, quadro)"].items() if v[0] > 0.05})
    print(" passo>25", {k: v for k, v in d["maior_passo_angular(graus, quadro)"].items() if v[0] > 25})
    print(" dobras", d["dobra_min_max(graus)"])
    for k, v in d["folga_apoio_min_max(studs; <0 = dentro)"].items(): print("  folga", k, v, "desl", d["deslizamento_no_apoio_max(studs/quadro)"].get(k))
    print(" IK", {k: (len(v), v[:15]) for k, v in d["IK_sem_alcance(quadros)"].items()})
    print(" passos:", "; ".join(d.get("passos_quadros", [])))
    pq = d.get("pen_quadros", {})
    for k in sorted(pq, key=int): print("  q%s" % k, ", ".join(pq[k]))
