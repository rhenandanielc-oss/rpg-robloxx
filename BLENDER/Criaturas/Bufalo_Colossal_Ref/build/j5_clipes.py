"""Clipes JSON aprovados do Bufalo -> KeyframeSequence .rbxmx (convencao medida no Studio). python build/j5_clipes.py <parte que tem o osso Raiz> <bruta|giro180y>
Alem dos 42 clipes: copias parciais (pescoco e cabeca) que tocam por cima do andar, Morto (ultimo quadro) e as marchas ajustadas."""
import json, math, struct, glob, os, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); B = os.path.dirname(AQUI); PARTE, CONV = sys.argv[1], sys.argv[2]
OUT = os.path.join(B, "export", "clipes"); os.makedirs(OUT, exist_ok=True)
raw = open(os.path.join(B, "export", "envio","Bufalo_Adulto.glb"), "rb").read(); g = json.loads(raw[20:20 + struct.unpack("<I", raw[12:16])[0]])
nodes = g["nodes"]; juntas = set(g["skins"][0]["joints"]); idx = {nodes[i]["name"]: i for i in juntas}; filhos = lambda i: [c for c in nodes[i].get("children", []) if c in juntas]
ALTO = {"Pescoco", "Pescoco2", "Cabeca", "Mandibula", "Barba"}
PAD = [0, 0, 0, 1, 0, 0, 0]; f = lambda v: "0" if abs(v) < 5e-6 else ("%.5f" % v).rstrip("0").rstrip(".")
def gerar(arq, nome, so=None, ganho=1.0, prio=2, fim=False):
    d = json.load(open(arq, encoding="utf-8"))
    if fim: d.update(ossos={b: a[-7:] * 2 for b, a in d["ossos"].items()}, quadros=2, fps=1, loop=True, sincronizacao={})
    fps, Q, loop = d["fps"], d["quadros"], bool(d["loop"]); O = {b: a for b, a in d["ossos"].items() if not so or b in so}
    n = [0]
    def ref(): n[0] += 1; return "R%d" % n[0]
    def cf(b, i):
        qx, qy, qz, qw, tx, ty, tz = O[b][i * 7:i * 7 + 7]
        if ganho != 1.0: qx, qy, qz = qx * ganho, qy * ganho, qz * ganho; qw = math.copysign(math.sqrt(max(0.0, 1 - qx * qx - qy * qy - qz * qz)), qw)
        if CONV == "giro180y": qx, qz, tx, tz = -qx, -qz, -tx, -tz
        k = math.sqrt(qx * qx + qy * qy + qz * qz + qw * qw); qx, qy, qz, qw = qx / k, qy / k, qz / k, qw / k
        return [tx, ty, tz, 1 - 2 * (qy * qy + qz * qz), 2 * (qx * qy - qz * qw), 2 * (qx * qz + qy * qw), 2 * (qx * qy + qz * qw), 1 - 2 * (qx * qx + qz * qz), 2 * (qy * qz - qx * qw), 2 * (qx * qz - qy * qw), 2 * (qy * qz + qx * qw), 1 - 2 * (qx * qx + qy * qy)]
    NM = ["X", "Y", "Z", "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22"]
    def pose(j, i):
        b = nodes[j]["name"]; fs = "".join(pose(c, i) for c in filhos(j)); tem = b in O
        if not tem and not fs: return ""
        c = '<CoordinateFrame name="CFrame">%s</CoordinateFrame>' % "".join("<%s>%s</%s>" % (k, f(v), k) for k, v in zip(NM, cf(b, i))) if tem else ""
        return '<Item class="Pose" referent="%s"><Properties><string name="Name">%s</string><float name="Weight">%d</float>%s</Properties>%s</Item>' % (ref(), b, 1 if tem else 0, c, fs)
    ult = Q if loop else Q - 1; ev = {}
    for e, t in ((d.get("sincronizacao") or {}).get("eventos") or {}).items(): ev.setdefault(min(ult, int(t * fps + 0.5)), []).append(e)
    x = ['<roblox version="4"><Item class="KeyframeSequence" referent="S"><Properties><string name="Name">Bufalo_%s</string><bool name="Loop">%s</bool><token name="Priority">%d</token></Properties>' % (nome, "true" if loop else "false", prio)]
    for q in range(ult + 1):
        x.append('<Item class="Keyframe" referent="%s"><Properties><string name="Name">Keyframe</string><float name="Time">%s</float></Properties><Item class="Pose" referent="%s"><Properties><string name="Name">%s</string><float name="Weight">0</float></Properties>%s</Item>%s</Item>' % (ref(), "%.6f" % (q / fps), ref(), PARTE, pose(idx["Raiz"], q % Q), "".join('<Item class="KeyframeMarker" referent="%s"><Properties><string name="Name">%s</string><string name="Value"></string></Properties></Item>' % (ref(), e) for e in ev.get(q, []))))
    x.append("</Item></roblox>"); p = os.path.join(OUT, "Bufalo_%s.rbxmx" % nome); open(p, "w", encoding="utf-8", newline="\n").write("".join(x)); return nome, {"dur": round(ult / fps, 4), "loop": loop, "kb": os.path.getsize(p) // 1024}
R = {}; V = {}
FONTES = {"anim_L4_revisao/r3": None, "anim_L4_revisao/r4_deitar": ["Deitar"], "anim_L5_combate": None, "anim_L6_marcha_nado": None, "montaria/clipes": None}
arqs = {}
for p_, so in FONTES.items():
    for a in sorted(glob.glob(os.path.join(B, p_, "**", "*.json"), recursive=True)):
        n = os.path.basename(a)[:-5].replace("Bufalo_", "")
        try: d = json.load(open(a, encoding="utf-8"))
        except Exception: continue
        if "ossos" not in d or (so and n not in so): continue
        arqs[n] = a; V[n] = d.get("velocidade_studs_s_PROPOSTA") or d.get("velocidade") or 0
for n, a in {"Galope": "anim_J_galope/Bufalo_Corrida.json", "Carga": "anim_J_galope/Bufalo_Investida.json", "ImpactoCarga": "anim_J_galope/Bufalo_ImpactoInvestida.json", "Pisoteio": "anim_J_pisoteio/Bufalo_Pisoteio.json", "PisoteioMov": "anim_J_pisoteio/Bufalo_PisoteioMov.json"}.items(): arqs[n] = os.path.join(B, a); V[n] = json.load(open(arqs[n], encoding="utf-8")).get("velocidade", 0)
for n in ("Corrida", "Investida", "ImpactoInvestida", "Arrancada", "Frenagem", "CorridaParaTrote", "TroteParaCorrida", "TroteParaAndar", "AndarParaTrote", "EntradaAgua", "SaidaAgua", "CocarChifres"): pass
def add(r): R[r[0]] = r[1]
for n, a in arqs.items(): add(gerar(a, n, None, 1.0, 1 if json.load(open(a, encoding="utf-8"))["loop"] else 2))
for n, ganho in (("Chifrada", 1.0), ("ReacaoGolpe", 1.1), ("Bramido", 1.0), ("Sacudir", 1.0)):
    k, v = gerar(arqs[n], n + "Mov", ALTO, ganho, 3); R[k] = v
k, v = gerar(arqs["Morte"], "Morto", prio=1, fim=True); R[k] = v
json.dump(R, open(os.path.join(OUT, "duracoes.json"), "w"), indent=1); print(len(R), {k: (v["dur"], v["loop"], round(V.get(k) or 0, 2)) for k, v in R.items()}); print("KB", sum(v["kb"] for v in R.values()))
