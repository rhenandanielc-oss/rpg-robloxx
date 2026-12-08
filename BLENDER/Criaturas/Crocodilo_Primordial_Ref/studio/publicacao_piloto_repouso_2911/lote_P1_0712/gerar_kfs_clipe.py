"""Lote P1 proporcoes (07/12/2026): mesma conversao do lote Emboscada, lendo clipes_P1/ e o GLB P1 (mesmos 34 ossos).
Lote agua (30/11/2026; copia do gerador do lote Andar/Corrida) - copia parametrizada do gerador do Repouso (mesma conversao). Uso: python gerar_kfs_clipe.py Crocodilo_Andar
Pacote piloto (29/11/2026): gera Crocodilo_Repouso.rbxmx (KeyframeSequence importavel no Studio) a partir do JSON,
SEM Studio e sem dependencias novas, repetindo exatamente a conversao em uso:
  empacotar_clipes_croc.py (quantizacao 1e-4 / constantes %.5f / canais padrao omitidos)
  -> AdaptadorCrocodilo.lua (decodificacao, convencao giro180y, arvore de Poses dos Bones reais, poda, laco fechado).
Depois confere o resultado contra a leitura do KFS instalado (referencia_studio_instalado.txt).
Uso: python gerar_kfs_repouso.py   (caminhos relativos a esta pasta)"""
import json, math, os, struct, hashlib, re

import sys
AQUI = os.path.dirname(os.path.abspath(__file__))
CROC = os.path.normpath(os.path.join(AQUI, "..", "..", ".."))
CLIPE = sys.argv[1]
# 02/12 lote mordida: 2o argumento "cabeca" = copia SO CABECA (igual a TestePlayCrocodilo.parcialDe: poses fora de CABECA com
# Weight 0, prioridade Action). Saida <clipe>_cabeca.rbxmx.
CABECA_SO = len(sys.argv) > 2 and sys.argv[2] == "cabeca"
CABECA = {"Pescoco", "Pescoco2", "Cabeca", "Mandibula", "OlhoD", "OlhoE", "PalpebraInfD", "PalpebraInfE", "PalpebraSupD", "PalpebraSupE"}
JSON = os.path.join(CROC, "clipes_P1", CLIPE + ".json")
GLB = os.path.join(CROC, "export", "CR_Crocodilo_Primordial_Olhos_P1.glb")
SAIDA = os.path.join(AQUI, CLIPE + ("_cabeca" if CABECA_SO else "") + ".rbxmx")
REF = os.path.join(AQUI, "referencia_studio_instalado.txt")
PARTE = "Crocodilo_Corpo"          # parte (MeshPart) que contem o osso Raiz no modelo do place (lido no Studio 29/11)
CONVENCAO = "bruta"                # P1 07/12: modelo P1 subido pela Open Cloud chega SEM o giro de 180 no Y (medido: bruta 0,0013 x giro180y 9,65)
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
        w = 1 if tem else 0
        if CABECA_SO and n not in CABECA: w = 0                # copia so cabeca (parcialDe)
        return (n, w, cf(n, i_quadro) if tem else None, fs)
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
# 02/12 lote cauda: MARCADORES (eventos da sincronizacao), igual ao instalado: empacotar_clipes_croc.py grava "%.4f";
# AdaptadorCrocodilo poe KeyframeMarker(Name=evento, Value="%.3f") no quadro q = floor(t*fps + 0.5) (limitado ao ultimo)
EVENTOS = {}
for evn, tev in ((d.get("sincronizacao") or {}).get("eventos") or {}).items():
    tev = float("%.4f" % tev)
    q = min(max(int(math.floor(tev * fps + 0.5)), 0), ultimo)
    EVENTOS.setdefault(q, []).append((evn, "%.3f" % tev))
def marcadores_xml(q):
    return "".join('<Item class="KeyframeMarker" referent="%s"><Properties><string name="Name">%s</string><string name="Value">%s</string></Properties></Item>'
                   % (novo_ref(), n, v) for n, v in EVENTOS.get(q, []))
for q, (t, arv) in enumerate(quadros):
    xml.append('<Item class="Keyframe" referent="%s"><Properties><string name="Name">Keyframe</string><float name="Time">%s</float></Properties>%s%s</Item>'
               % (novo_ref(), fmt(t), pose_xml(arv), marcadores_xml(q)))
xml.append("</Item></roblox>")
open(SAIDA, "w", encoding="utf-8", newline="\n").write("".join(xml))

# 5) resumo (a conferencia do conteudo e feita no Studio contra o KFS instalado, depois de baixar o asset publicado)
txt = open(SAIDA, encoding="utf-8").read()
nkf = txt.count('<Item class="Keyframe"')
res = {"nome": nome, "fps": fps, "loop": loop, "quadros_json": Q, "duracao_json_s": d["duracao"], "keyframes_gerados": nkf,
       "tempo_ultimo": quadros[-1][0], "marcadores": {q: m for q, m in EVENTOS.items()}, "ossos_json": len(d["ossos"]), "parte_topo": PARTE, "convencao": CONVENCAO, "prioridade": PRIORIDADE[0],
       "sha256_json": sha(JSON), "sha256_glb": sha(GLB), "sha256_rbxmx": sha(SAIDA), "bytes_rbxmx": os.path.getsize(SAIDA)}
res["so_cabeca"] = CABECA_SO
json.dump(res, open(os.path.join(AQUI, CLIPE + ("_cabeca" if CABECA_SO else "") + "_manifesto.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
for k, v in res.items(): print(k, "=", v)
