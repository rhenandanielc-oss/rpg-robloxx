import re, json
ref = {}; cab = {}; atual = None
for ln in open("referencia_studio_instalado.txt", encoding="utf-8"):
    ln = ln.strip()
    if ln.startswith("#"):
        atual = ln.split()[0][1:]; ref[atual] = {}; cab[atual] = dict(kv.split("=") for kv in ln.split()[1:])
    elif ln:
        b, v = ln.split("="); ref[atual][b] = [float(x) for x in v.split(",")]
res = {}
for nome in ref:
    txt = open(nome + ".rbxmx", encoding="utf-8").read()
    tempos = [float(t) for t in re.findall(r'<Item class="Keyframe"[^>]*><Properties><string name="Name">Keyframe</string><float name="Time">([^<]+)</float>', txt)]
    soma = {}; n = 0
    for m in re.finditer(r'<string name="Name">([^<]+)</string><float name="Weight">([^<]+)</float><CoordinateFrame name="CFrame">(.*?)</CoordinateFrame>', txt):
        if float(m.group(2)) <= 0: continue
        v = [float(x) for x in re.findall(r">([^<]+)</", m.group(3))]
        # ordem XML: X Y Z R00..R22 = mesma de CFrame:GetComponents()
        s = soma.setdefault(m.group(1), [0.0] * 12)
        for i in range(12): s[i] += v[i]
        n += 1
    loop = re.search(r'<bool name="Loop">(\w+)</bool>', txt).group(1)
    prio = re.search(r'<token name="Priority">(\d+)</token>', txt).group(1)
    dmax = max(abs(a - b) for bn in ref[nome] for a, b in zip(soma[bn], ref[nome][bn]))
    res[nome] = {"keyframes": len(tempos), "kf_studio": int(cab[nome]["kf"]), "tmax": max(tempos), "poses": n, "poses_studio": int(cab[nome]["poses"]),
                 "mesmos_ossos": set(soma) == set(ref[nome]), "loop": loop, "loop_studio": cab[nome]["loop"], "prio_token": prio, "prio_studio": cab[nome]["prio"],
                 "max_dif_soma": dmax}
json.dump(res, open("conferencia.json", "w", encoding="utf-8"), indent=1, ensure_ascii=False)
for k, v in res.items(): print(k, v)
