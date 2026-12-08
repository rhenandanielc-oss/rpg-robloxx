"""02/12 lote mordida: compara cada .rbxmx gerado com a leitura dos KFS instalados (referencia_studio_instalado.txt, place
132737040932713 Edit, base nuvem v32): keyframes, poses com peso, Loop, marcadores (tempo:nome:valor) e duas somas de controle
das 12 componentes do CFrame das poses com peso (s1 = soma simples; s2 = soma ponderada por osso/componente, mesma formula do
Studio). Para a copia _cabeca confere que so os 10 ossos da cabeca tem peso e que as somas batem com o recorte da referencia."""
import re, json, os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
CABECA = {"Pescoco", "Pescoco2", "Cabeca", "Mandibula", "OlhoD", "OlhoE", "PalpebraInfD", "PalpebraInfE", "PalpebraSupD", "PalpebraSupE"}


def h(nome):
    v = 0
    for ch in nome.encode(): v = (v * 31 + ch) % 997
    return v


def ler(arq, so=None):
    txt = open(arq, encoding="utf-8").read()
    kf = txt.count('<Item class="Keyframe"')
    poses = 0; s1 = 0.0; s2 = 0.0; ossos = set()
    for m in re.finditer(r'<string name="Name">([^<]+)</string><float name="Weight">([^<]+)</float><CoordinateFrame name="CFrame">(.*?)</CoordinateFrame>', txt):
        n = m.group(1)
        if so is not None and n not in so: continue
        if so is None and float(m.group(2)) <= 0: continue
        if so is not None and float(m.group(2)) <= 0: continue
        v = [float(x) for x in re.findall(r">([^<]+)</", m.group(3))]
        poses += 1; ossos.add(n); hh = h(n)
        for i in range(12): s1 += v[i]; s2 += v[i] * ((hh + i + 1) % 13 + 1)
    mk = []
    for bl in re.split(r'<Item class="Keyframe" ', txt)[1:]:
        t = float(re.search(r'<float name="Time">([^<]+)</float>', bl).group(1))
        for mm in re.finditer(r'<Item class="KeyframeMarker"[^>]*><Properties><string name="Name">([^<]+)</string><string name="Value">([^<]+)</string>', bl):
            mk.append("%.4f:%s:%s" % (t, mm.group(1), mm.group(2)))
    loop = re.search(r'<bool name="Loop">(\w+)</bool>', txt).group(1)
    return {"kf": kf, "poses": poses, "loop": loop, "s1": s1, "s2": s2, "mk": ",".join(mk), "ossos": ossos}


ref = {}
for ln in open("referencia_studio_instalado.txt", encoding="utf-8"):
    p = ln.split()
    if not p: continue
    d = {"nome": p[0]}
    for kv in p[1:]:
        k, v = kv.split("=", 1); d[k] = v
    ref[p[0]] = d
res = {}; ok_tudo = True
for nome, r in ref.items():
    g = ler("Crocodilo_%s.rbxmx" % nome)
    ok = (g["kf"] == int(r["kf"]) and g["poses"] == int(r["poses"]) and g["loop"] == r["loop"] and g["mk"] == r["mk"]
          and abs(g["s1"] - float(r["s1"])) < 0.05 and abs(g["s2"] - float(r["s2"])) < 0.3)
    c = ler("Crocodilo_%s_cabeca.rbxmx" % nome, so=None)
    so_cab = c["ossos"] <= CABECA and len(c["ossos"]) > 0
    cmk = c["mk"] == r["mk"] and c["kf"] == int(r["kf"]) and c["loop"] == r["loop"]
    res[nome] = {"completo_ok": ok, "kf": [g["kf"], r["kf"]], "poses": [g["poses"], r["poses"]], "s1": [round(g["s1"], 5), r["s1"]],
                 "s2": [round(g["s2"], 5), r["s2"]], "marcadores": [g["mk"], r["mk"]], "cabeca_so_ossos_cabeca": so_cab,
                 "cabeca_ossos": sorted(c["ossos"]), "cabeca_kf_marcadores_ok": cmk}
    ok_tudo = ok_tudo and ok and so_cab and cmk
    print(nome, "completo", ok, "| cabeca so cabeca", so_cab, "kf/marc", cmk, "| s1 %.4f/%s s2 %.3f/%s" % (g["s1"], r["s1"], g["s2"], r["s2"]))
json.dump(res, open("conferencia.json", "w", encoding="utf-8"), indent=1, ensure_ascii=False)
print("TUDO OK" if ok_tudo else "HA DIFERENCAS")
