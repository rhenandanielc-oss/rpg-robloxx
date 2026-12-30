"""Meshy do Escorpiao Colossal (creditos do usuario, autorizado em 27/12/2026; teto 110). A chave vem so do registro do usuario e nunca e impressa.
python -I meshy/meshy_escorpiao.py saldo | corpo <pasta> <img1> [img2..img4] | uma <pasta> <img> [poligonos]
Trava: se <pasta>/tarefa.json existir, NAO cria outra tarefa; so acompanha e baixa."""
import base64, json, os, sys, time, urllib.request, urllib.error, winreg
with winreg.OpenKey(winreg.HKEY_CURRENT_USER, "Environment") as k: CHAVE = winreg.QueryValueEx(k, "MESHY_API_KEY")[0]
BASE = "https://api.meshy.ai/openapi/v1/"
def req(url, corpo=None):
    r = urllib.request.Request(url, data=json.dumps(corpo).encode() if corpo else None, method="POST" if corpo else "GET", headers={"Authorization": "Bearer " + CHAVE, "Content-Type": "application/json"})
    with urllib.request.urlopen(r, timeout=180) as h: return json.loads(h.read())
def uri(p): return "data:%s;base64,%s" % ("image/png" if p.lower().endswith("png") else "image/jpeg", base64.b64encode(open(p, "rb").read()).decode())
et = sys.argv[1]; print("saldo", req(BASE + "balance").get("balance"), flush=True)
if et == "saldo": sys.exit()
out = sys.argv[2]; os.makedirs(out, exist_ok=True); reg = out + "/tarefa.json"; rota = "multi-image-to-3d" if et == "corpo" else "image-to-3d"
if os.path.exists(reg): tid = json.load(open(reg))["tarefa"]
else:
    c = {"ai_model": "meshy-7.5", "should_texture": True, "enable_pbr": True, "texture_resolution": "4k" if et == "corpo" else "2k", "image_enhancement": False, "should_remesh": False, "target_formats": ["glb"]}
    if et == "corpo": c["image_urls"] = [uri(p) for p in sys.argv[3:]]
    else: c.update(image_url=uri(sys.argv[3]),should_remesh=True,topology="triangle",target_polycount=int(sys.argv[4]),save_pre_remeshed_model=True)
    try: tid = req(BASE + rota, c)["result"]
    except urllib.error.HTTPError as e: print("ERRO", e.code, e.read().decode()[:600]); sys.exit(2)
    json.dump(dict(tarefa=tid, rota=rota, imagens=sys.argv[3:]), open(reg, "w"), indent=1)
while True:
    try: t = req(BASE + rota + "/" + tid)
    except Exception: time.sleep(10); continue
    if t["status"] in ("SUCCEEDED", "FAILED", "CANCELED"): break
    time.sleep(12)
if t["status"] == "SUCCEEDED":
    for f, u in t["model_urls"].items():
        if u: urllib.request.urlretrieve(u, out + "/" + ("pre.glb" if "pre" in f else "modelo." + f))
    for n, u in (t.get("texture_urls") or [{}])[0].items():
        if u: urllib.request.urlretrieve(u, out + "/T_%s.png" % n)
    if t.get("thumbnail_url"): urllib.request.urlretrieve(t["thumbnail_url"], out + "/thumb.png")
d = json.load(open(reg)); d.update(status=t["status"], creditos=t.get("consumed_credits"), erro=t.get("task_error")); json.dump(d, open(reg, "w"), indent=1)
print(t["status"], "creditos", t.get("consumed_credits"), "saldo", req(BASE + "balance").get("balance"), "FIM")
