"""Clipes JSON -> KeyframeSequence .rbxmx para publicar (mesma conversao ja usada no Crocodilo). Uso: python build/clipes_rbxmx.py <parte que tem o osso Raiz> <bruta|giro180y>
Alem dos 21 clipes gera as copias que tocam por cima do andar (so pescoco, cabeca e boca): MordidaMovE/D e as reacoes."""
import json, math, struct, glob, os, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); B = os.path.dirname(AQUI); PARTE, CONV = sys.argv[1], sys.argv[2]
OUT = os.path.join(B, "export", "clipes"); os.makedirs(OUT, exist_ok=True)
raw = open(os.path.join(B, "export", "CR_Basilisco.glb"), "rb").read(); g = json.loads(raw[20:20 + struct.unpack("<I", raw[12:16])[0]])
nodes = g["nodes"]; juntas = set(g["skins"][0]["joints"]); idx = {nodes[i]["name"]: i for i in juntas}; filhos = lambda i: [c for c in nodes[i].get("children", []) if c in juntas]
ALTO = {"Pescoco1", "Pescoco2", "Cabeca", "Mandibula", "OlhoE", "OlhoD", "PalpebraE", "PalpebraD", "MusgoQueixo", "MusgoPescocoE", "MusgoPescocoD"}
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
    x = ['<roblox version="4"><Item class="KeyframeSequence" referent="S"><Properties><string name="Name">Basilisco_%s</string><bool name="Loop">%s</bool><token name="Priority">%d</token></Properties>' % (nome, "true" if loop else "false", prio)]
    for q in range(ult + 1):
        x.append('<Item class="Keyframe" referent="%s"><Properties><string name="Name">Keyframe</string><float name="Time">%s</float></Properties><Item class="Pose" referent="%s"><Properties><string name="Name">%s</string><float name="Weight">0</float></Properties>%s</Item>%s</Item>' % (ref(), "%.6f" % (q / fps), ref(), PARTE, pose(idx["Raiz"], q % Q), "".join('<Item class="KeyframeMarker" referent="%s"><Properties><string name="Name">%s</string><string name="Value"></string></Properties></Item>' % (ref(), e) for e in ev.get(q, []))))
    x.append("</Item></roblox>"); p = os.path.join(OUT, "Basilisco_%s.rbxmx" % nome); open(p, "w", encoding="utf-8", newline="\n").write("".join(x)); return nome, {"dur": round(ult / fps, 4), "loop": loop, "kb": os.path.getsize(p) // 1024}
R = {}
for a in sorted(glob.glob(os.path.join(B, "clipes", "Basilisco_*.json"))):
    nome = os.path.basename(a)[10:-5]
    if nome.startswith("Reacao"): k, v = gerar(a, nome, ALTO, 1.25)
    else: k, v = gerar(a, nome, None, 1.0, 1 if json.load(open(a))["loop"] else 2)
    R[k] = v
    if nome.startswith("Mordida"): k, v = gerar(a, "MordidaMov" + nome[-1], ALTO, 1.25, 3); R[k] = v
k, v = gerar(os.path.join(B, "clipes", "Basilisco_Encarar.json"), "EncararMov", ALTO, 1.15, 3); R[k] = v      # olhar com o dono montado: so pescoco e cabeca, por cima do andar
k, v = gerar(os.path.join(B, "clipes", "Basilisco_Morte.json"), "Morto", prio=1, fim=True); R[k] = v
json.dump(R, open(os.path.join(OUT, "duracoes.json"), "w"), indent=1); print(R)
