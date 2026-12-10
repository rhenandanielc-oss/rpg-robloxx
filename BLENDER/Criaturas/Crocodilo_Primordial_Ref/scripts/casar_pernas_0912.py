"""09/12 lote Acabamento: casa as pernas dos clipes novos com os clipes publicados vizinhos (o IK reamostrado parava ate 25
graus longe). Uso: python casar_pernas_0912.py (na pasta do crocodilo; le clipes_P1 e a versao anterior)."""
import json, math
P = "clipes_P1/Crocodilo_%s.json"; ANT = "studio/versao_antes_Acabamento_0912/clipes_P1/Crocodilo_%s.json"
PERNAS = [n + s for n in ("Braco", "Antebraco", "Mao", "Coxa", "Canela", "Pe") for s in "ED"]
suave = lambda x: (lambda u: u * u * (3 - 2 * u))(max(0.0, min(1.0, x)))
mul = lambda a, b: [a[3]*b[0]+a[0]*b[3]+a[1]*b[2]-a[2]*b[1], a[3]*b[1]-a[0]*b[2]+a[1]*b[3]+a[2]*b[0], a[3]*b[2]+a[0]*b[1]-a[1]*b[0]+a[2]*b[3], a[3]*b[3]-a[0]*b[0]-a[1]*b[1]-a[2]*b[2]]
inv = lambda q: [-q[0], -q[1], -q[2], q[3]]
def slerp(a, b, t):
    d = sum(x*y for x, y in zip(a, b))
    if d < 0: b = [-x for x in b]; d = -d
    if d > 0.9999: r = [x+(y-x)*t for x, y in zip(a, b)]
    else:
        o = math.acos(d); r = [(math.sin((1-t)*o)*x+math.sin(t*o)*y)/math.sin(o) for x, y in zip(a, b)]
    n = math.sqrt(sum(x*x for x in r)); return [x/n for x in r]
L = lambda p: json.load(open(p, encoding="utf-8"))
rep = L(P % "Repouso")["ossos"]; voo = L(P % "EmboscadaVoo")["ossos"]; sai0 = L(ANT % "EmboscadaSaida")["ossos"]
for c in ("Deitar", "Levantar", "EmboscadaSaida"):
    d = L(P % c); Q = d["quadros"]
    for b in PERNAS:
        a = d["ossos"][b]; k = 0 if c == "Deitar" else Q - 1
        if c != "EmboscadaSaida": corr = mul(rep[b][:4], inv(a[k*7:k*7+4]))
        for i in range(Q):
            if c == "EmboscadaSaida": q = slerp(sai0[b][:4], voo[b][:4], suave((i/30 - 0.12)/0.42))
            else:
                w = 1 - suave(i/30/0.9) if c == "Deitar" else suave((i - (Q-1-27))/27)
                q = mul(slerp([0, 0, 0, 1], corr, w), a[i*7:i*7+4])
            a[i*7:i*7+4] = [round(x, 5) for x in q]
    json.dump(d, open(P % c, "w"), separators=(",", ":"))
