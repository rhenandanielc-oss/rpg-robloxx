"""Pacote piloto (29/11/2026): gera Crocodilo_Repouso.rbxmx (KeyframeSequence importavel no Studio) a partir do JSON,
SEM Studio e sem dependencias novas, repetindo exatamente a conversao em uso:
  empacotar_clipes_croc.py (quantizacao 1e-4 / constantes %.5f / canais padrao omitidos)
  -> AdaptadorCrocodilo.lua (decodificacao, convencao giro180y, arvore de Poses dos Bones reais, poda, laco fechado).
Depois confere o resultado contra a leitura do KFS instalado (referencia_studio_instalado.txt).
Uso: python gerar_kfs_repouso.py   (caminhos relativos a esta pasta)"""
import json, math, os, struct, hashlib, re

AQUI = os.path.dirname(os.path.abspath(__file__))
CROC = os.path.normpath(os.path.join(AQUI, "..", ".."))
JSON = os.path.join(CROC, "clipes", "Crocodilo_Repouso.json")
GLB = os.path.join(CROC, "export", "CR_Crocodilo_Primordial_Olhos.glb")
SAIDA = os.path.join(AQUI, "Crocodilo_Repouso.rbxmx")
REF = os.path.join(AQUI, "referencia_studio_instalado.txt")
PARTE = "Crocodilo_Corpo"          # parte (MeshPart) que contem o osso Raiz no modelo do place (lido no Studio 29/11)
CONVENCAO = "giro180y"             # atributo Convencao do modelo no place (lido no Studio 29/11)
PRIORIDADE = ("Action", 2)         # igual ao KFS instalado (AdaptadorCrocodilo.montar sem prioridade -> Action)
PADRAO = [0, 0, 0, 1, 0, 0, 0]


def sha(p): return hashlib.sha256(open(p, "rb").read()).hexdigest()


# 1) canais como o Studio os recebe (mesma regra do empacotador + decodificador)
d = json.load(open(JSON, encoding="utf-8"))
nome, fps, loop, Q = d["nome"], d["fps"], bool(d["loop"]), d["quadros"]
canais = {}
for b, arr in d["ossos"].items():
    cs = []
    for k in range(7):
        ch = [arr[i * 7 + k] for i in range(Q)]
        if max(ch) - min(ch) < 1e-5:
            v = PADRAO[k] if abs(ch[0] - PADRAO[k]) < 1e-5 else float("%.5f" % ch[0])
            cs.append([v] * Q)
        else:
            cs.append([round(v * 10000) / 10000 for v in ch])
    canais[b] = cs


# 2) hierarquia real dos ossos (GLB do rig instalado: 34 ossos)
def glb_json(p):
    raw = open(p, "rb").read(); n = struct.unpack("<I", raw[12:16])[0]
    return json.loads(raw[20:20 + n])
g = glb_json(GLB); nodes = g["nodes"]
juntas = set(g["skins"][0]["joints"])
idx = {nodes[i]["name"]: i for i in juntas}
def filhos(i): return [c for c in nodes[i].get("children", []) if c in juntas]


# 3) conversao igual ao AdaptadorCrocodilo.cframe (nova = giro180y) e CFrame.new(x,y,z,qx,qy,qz,qw) (normaliza)
def cf(b, i):
    c = canais.get(b)
    if not c: return None
    qx, qy, qz, qw, tx, ty, tz = (c[k][i] for k in range(7))
    if CONVENCAO == "giro180y": qx, qz, tx, tz = -qx, -qz, -tx, -tz
    n = math.sqrt(qx * qx + qy * qy + qz * qz + qw * qw); qx, qy, qz, qw = qx / n, qy / n, qz / n, qw / n
    R = [1 - 2 * (qy * qy + qz * qz), 2 * (qx * qy - qz * qw), 2 * (qx * qz + qy * qw),
         2 * (qx * qy + qz * qw), 1 - 2 * (qx * qx + qz * qz), 2 * (qy * qz - qx * qw),
         2 * (qx * qz - qy * qw), 2 * (qy * qz + qx * qw), 1 - 2 * (qx * qx + qy * qy)]
    return [tx, ty, tz] + R


def arvore(i_quadro):
    """retorna (nome, peso, cframe|None, filhos) com a poda do AdaptadorCrocodilo"""
    def no(j):
        n = nodes[j]["name"]; fs = [x for x in (no(c) for c in filhos(j)) if x]
        tem = n in canais
        if not tem and not fs: return None
        return (n, 1 if tem else 0, cf(n, i_quadro) if tem else None, fs)
    return (PARTE, 0, None, [no(idx["Raiz"])])


ultimo = Q if loop else Q - 1
quadros = [(i / fps, arvore(i % Q)) for i in range(ultimo + 1)]

# 4) rbxmx (XML do Roblox)
ref = [0]
def novo_ref(): ref[0] += 1; return "RBX%d" % ref[0]
def fmt(v): return repr(float(v)) if abs(v) > 1e-12 else "0"
def pose_xml(p):
    n, w, c, fs = p
    props = '<string name="Name">%s</string><float name="Weight">%s</float>' % (n, fmt(w))
    if c:
        nomes = ["X", "Y", "Z", "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22"]
        props += '<CoordinateFrame name="CFrame">%s</CoordinateFrame>' % "".join("<%s>%s</%s>" % (k, fmt(v), k) for k, v in zip(nomes, c))
    return '<Item class="Pose" referent="%s"><Properties>%s</Properties>%s</Item>' % (novo_ref(), props, "".join(pose_xml(f) for f in fs))
xml = ['<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">',
       '<Item class="KeyframeSequence" referent="%s"><Properties><string name="Name">%s</string><bool name="Loop">%s</bool>'
       '<token name="Priority">%d</token></Properties>' % (novo_ref(), nome, "true" if loop else "false", PRIORIDADE[1])]
for t, arv in quadros:
    xml.append('<Item class="Keyframe" referent="%s"><Properties><string name="Name">Keyframe</string><float name="Time">%s</float></Properties>%s</Item>'
               % (novo_ref(), fmt(t), pose_xml(arv)))
xml.append("</Item></roblox>")
open(SAIDA, "w", encoding="utf-8", newline="\n").write("".join(xml))

# 5) conferencia: le o .rbxmx GERADO (nao a memoria) e compara com o KFS instalado
txt = open(SAIDA, encoding="utf-8").read()
kfs = re.findall(r'<Item class="Keyframe".*?<float name="Time">([^<]+)</float></Properties>(.*?)</Item></Item>(?=<Item class="Keyframe"|</Item></roblox>)', txt, re.S)
tempos = [float(t) for t, _ in kfs]
def poses_de(bloco):
    out = {}
    for m in re.finditer(r'<string name="Name">([^<]+)</string><float name="Weight">([^<]+)</float>(?:<CoordinateFrame name="CFrame">(.*?)</CoordinateFrame>)?', bloco):
        vals = [float(x) for x in re.findall(r">([^<]+)</", m.group(3))] if m.group(3) else None
        out[m.group(1)] = (float(m.group(2)), vals)
    return out
lidos = [poses_de(b) for _, b in kfs]
somas = {}
for P in lidos:
    for n, (w, v) in P.items():
        if w > 0 and v:
            s = somas.setdefault(n, [0.0] * 12)
            for j in range(12): s[j] += v[j]
refS, refA = {}, {}
for ln in open(REF, encoding="utf-8"):
    if ln.startswith("S "): _, n, v = ln.split(); refS[n] = [float(x) for x in v.split(",")]
    if ln.startswith("A "): _, k, v = ln.split(); refA[k] = [float(x) for x in v.split(",")]
dS = max(abs(a - b) for n in refS for a, b in zip(somas[n], refS[n]))
dA = max(abs(a - b) for k, v in refA.items() for a, b in zip(lidos[int(k.split("/")[0])][k.split("/")[1]][1], v))
ossos_peso = sorted(n for n, (w, v) in lidos[0].items() if w > 0)
res = {
    "nome": nome, "fps": fps, "loop": loop, "quadros_json": Q, "duracao_json_s": d["duracao"],
    "keyframes_gerados": len(kfs), "tempo_primeiro": tempos[0], "tempo_ultimo": tempos[-1],
    "passo_constante": max(abs((tempos[i + 1] - tempos[i]) - 1 / fps) for i in range(len(tempos) - 1)) < 1e-9,
    "ultimo_igual_ao_primeiro": lidos[-1] == lidos[0],
    "poses_com_peso": len(ossos_peso), "ossos_json": len(d["ossos"]), "mesmos_ossos": set(ossos_peso) == set(d["ossos"]),
    "parte_topo": PARTE, "convencao": CONVENCAO, "prioridade": PRIORIDADE[0],
    "max_dif_soma_vs_instalado": dS, "max_dif_amostras_vs_instalado": dA,
    "sha256_json": sha(JSON), "sha256_glb": sha(GLB), "sha256_rbxmx": sha(SAIDA), "bytes_rbxmx": os.path.getsize(SAIDA),
}
json.dump(res, open(os.path.join(AQUI, "conferencia.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
for k, v in res.items(): print(k, "=", v)
