"""Clipes do filhote compostos dos clipes aprovados (JSON matrix_basis), sem Blender:
PerseguirRabo = 4 x VirarE acelerado, Raiz girando 90 graus por volta de patas, corpo arqueado para a cauda;
RolarBarriga = Deitar -> de lado (CaidoLadoE) com as patas abanando -> Deitado -> LevantarDeitado.
Uso: python comportamento/compor_filhote.py"""
import json, os, math, numpy as np
A = os.path.dirname(os.path.abspath(__file__)); R = os.path.dirname(A); inv = json.load(open(os.path.join(R, "studio", "inventario.json"), encoding="utf8"))
OUT = os.path.join(A, "clipes_l6"); os.makedirs(OUT, exist_ok=True); FPS = 30
def ler(n):
    d = json.load(open(os.path.join(R, inv[n]["fonte"]))); return {b: np.array(c).reshape(-1, 7) for b, c in d["ossos"].items()}, d
REP = {b: np.array(v) for b, v in json.load(open(os.path.join(A, "repouso_ossos.json"))).items()}       # matriz 3x3 de repouso (armadura)
def qm(a, b):
    x1, y1, z1, w1 = a; x2, y2, z2, w2 = b
    return np.array([w1*x2+x1*w2+y1*z2-z1*y2, w1*y2-x1*z2+y1*w2+z1*x2, w1*z2+x1*y2-y1*x2+z1*w2, w1*w2-x1*x2-y1*y2-z1*z2])
def eixo(b, ang, e):                                        # rotacao 'ang' graus no eixo do mundo e -> quaternion local do osso
    v = REP[b][:3, :3].T @ np.array(e, float); s = math.sin(math.radians(ang) / 2); return np.array([*(v * s), math.cos(math.radians(ang) / 2)])
def amostra(s, i):
    i = max(0.0, min(len(s) - 1.0, i)); a = int(i); b = min(a + 1, len(s) - 1); return mistura(s[a], s[b], i - a)
def mistura(p, q, u):
    q = q.copy()
    if np.dot(p[:4], q[:4]) < 0: q[:4] *= -1
    r = p * (1 - u) + q * u; r[:4] /= np.linalg.norm(r[:4]); return r
def sv(x): x = max(0.0, min(1.0, x)); return x * x * (3 - 2 * x)
def gravar(nome, quadros, marc):
    os_ = {}
    for b in quadros[0]:
        seq = []; ant = None
        for q in quadros:
            k = q[b].copy()
            if ant is not None and np.dot(ant, k[:4]) < 0: k[:4] *= -1
            ant = k[:4]; seq += [round(float(x), 5) for x in k]
        os_[b] = seq
    json.dump({"nome": "LoboAncestral_" + nome, "fps": FPS, "loop": False, "quadros": len(quadros), "duracao": round((len(quadros) - 1) / FPS, 3), "velocidade": 0.0,
               "marcadores": [{"nome": k, "t": v} for k, v in marc.items()], "rotacao_raiz_graus": 0.0, "ossos": os_}, open(os.path.join(OUT, "LoboAncestral_%s.json" % nome), "w"), separators=(",", ":"))
    print(nome, len(quadros))
CAUDA = ["Cauda%d" % i for i in range(1, 8)]
def girar_raiz(k, ang):                                     # gira a Raiz em torno do eixo vertical no MEIO do corpo (pivo do clipe VirarE = origem do modelo)
    M0 = REP["Raiz"]; r = math.radians(ang); Rz = np.array([[math.cos(r), -math.sin(r), 0, 0], [math.sin(r), math.cos(r), 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]])
    T = np.eye(4); T[:3, 3] = [0, PIV, 0]; Ti = np.eye(4); Ti[:3, 3] = [0, -PIV, 0]
    x, y, z, w = k[:4]; B = np.eye(4); B[:3, :3] = [[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)], [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)], [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]]; B[:3, 3] = k[4:]
    N = np.linalg.inv(M0) @ (T @ Rz @ Ti) @ M0 @ B; m = N[:3, :3]; w = math.sqrt(max(0, 1 + m[0, 0] + m[1, 1] + m[2, 2])) / 2
    if w > 1e-3: q = np.array([(m[2, 1] - m[1, 2]) / (4 * w), (m[0, 2] - m[2, 0]) / (4 * w), (m[1, 0] - m[0, 1]) / (4 * w), w])
    else:
        i = int(np.argmax(np.diag(m))); j, l = (i + 1) % 3, (i + 2) % 3; s = math.sqrt(1 + m[i, i] - m[j, j] - m[l, l]) * 2
        q = np.zeros(4); q[i] = s / 4; q[j] = (m[j, i] + m[i, j]) / s; q[l] = (m[l, i] + m[i, l]) / s; q[3] = (m[l, j] - m[j, l]) / s
    return np.array([*(q / np.linalg.norm(q)), *N[:3, 3]])
PIV = -2.196                                                # = Y_MEIO do rig (O_CURVA do jogo)
def perseguir():
    V, d = ler("VirarE"); n = d["quadros"]; mk = next((m["t"] for m in d["marcadores"] if m["nome"] == "GiroCompleto"), (n - 1) / FPS); nf = int(round(mk * FPS))
    VEL = 2.6; NV = 4; tot = int(NV * nf / VEL); Q = []                                    # 4 x 90 graus = 1 volta
    for i in range(tot + 1):
        f = i * VEL; volta = min(int(f // nf), NV - 1); loc = f - volta * nf; w = sv(i / 8) * (1 - sv((i - tot + 10) / 10)); q = {}
        for b, s in V.items():
            k = amostra(s, loc).copy()
            if b == "Raiz": k = girar_raiz(k, 90.0 * volta)
            add = {"Coluna1": 11, "Coluna2": 13, "Peito": 11, "Pescoco1": 15, "Pescoco2": 12, "Cabeca": 16}.get(b, 0)
            if b in CAUDA: add = -13
            if add: k[:4] = qm(k[:4], eixo(b, add * w, (0, 0, 1)))
            if b == "Mandibula": k[:4] = qm(k[:4], eixo(b, (9 + 5 * math.sin(i * 1.1)) * w, (1, 0, 0)))
            q[b] = k
        Q.append(q)
    gravar("PerseguirRabo", Q, {"Pega": round(tot / FPS * 0.9, 2)})
PAIS = json.load(open(os.path.join(A, "pais_ossos.json")))
def mat(k):
    x, y, z, w = k[:4]; M = np.eye(4); M[:3, :3] = [[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)], [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)], [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]]; M[:3, 3] = k[4:]; return M
def altura(q, b):
    M = np.eye(4)
    while b: p = PAIS[b]; M = (np.linalg.inv(REP[p]) @ REP[b] if p else REP[b]) @ mat(q[b]) @ M; b = p
    return M[2, 3]
def erguer(Q, alvo=0.12):                                     # nenhuma pata enterrada: ergue o corpo o necessario, suave
    f = np.array([max(0.0, alvo - min(altura(q, b) for b in ("DedosE", "DedosD", "PeE", "PeD"))) for q in Q])
    m = np.array([f[max(0, i - 4):i + 5].max() for i in range(len(f))]); m = np.array([m[max(0, i - 4):i + 5].mean() for i in range(len(m))])
    for q, h in zip(Q, m): q["Raiz"] = q["Raiz"].copy(); q["Raiz"][4:] += REP["Raiz"][:3, :3].T @ np.array([0, 0, h])
    print("ergue max %.2f" % m.max())
LEVANTA = -5.0                                               # so para cima: deitado de lado, curvar para o outro lado enterra a cabeca
def rolar():
    D, dd = ler("Deitar"); L, _ = ler("CaidoLadoE"); E, de = ler("Deitado"); U, du = ler("LevantarDeitado"); Q = []
    n1 = int((dd["quadros"] - 1) / 2.0)
    for i in range(n1): Q.append({b: amostra(D[b], i * 2.0) for b in D})
    n2, n3, n4 = 16, 72, 16
    for i in range(n2 + n3 + n4):
        a = sv(i / n2) * (1 - sv((i - n2 - n3) / n4)); t = i / FPS; w = sv((i - n2 * .6) / 12) * (1 - sv((i - n2 - n3 + 8) / 10)); q = {}
        for b in D:
            k = mistura(E[b][0], L[b][0], a)
            lado = 1 if b.endswith("E") else -1; fase = {"Braco": 0, "Antebraco": .8, "Coxa": 1.6, "Canela": 2.4, "Mao": 1.2, "Metatarso": 3.0}.get(b[:-1])
            if fase is not None: k[:4] = qm(k[:4], eixo(b, (20 if b[:-1] in ("Braco", "Coxa", "Antebraco") else 13) * math.sin(2 * math.pi * 1.7 * t + fase + (0 if lado > 0 else 1.5)) * w, (1, 0, 0)))
            if b in ("Coluna1", "Coluna2", "Peito", "Pescoco1", "Cabeca"): k[:4] = qm(k[:4], eixo(b, LEVANTA * (0.5 - 0.5 * math.cos(2 * math.pi * 1.25 * t + (0 if "Col" in b else 0.6))) * w, (0, 0, 1)))
            if b in CAUDA: k[:4] = qm(k[:4], eixo(b, 5 * math.sin(2 * math.pi * 2.2 * t - 0.5 * int(b[5:])) * w, (0, 0, 1)))
            if b == "Mandibula": k[:4] = qm(k[:4], eixo(b, (7 + 4 * math.sin(2 * math.pi * 2 * t)) * w, (1, 0, 0)))
            q[b] = k
        Q.append(q)
    n5 = int((du["quadros"] - 1) / 1.6)
    for i in range(n5 + 1): Q.append({b: amostra(U[b], i * 1.6) for b in U})
    erguer(Q); gravar("RolarBarriga", Q, {"Rola": round((n1 + 8) / FPS, 2), "Levanta": round((n1 + n2 + n3 + n4) / FPS, 2)})
perseguir(); rolar()
