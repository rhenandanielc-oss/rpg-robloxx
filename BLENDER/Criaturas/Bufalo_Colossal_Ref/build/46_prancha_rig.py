"""Prancha do teste de deformacao: diagrama dos ossos (cores: E vermelho, D azul, eixo amarelo) + poses.
Uso: python 46_prancha_rig.py <dir_poses> <saida.png> <titulo>"""
import sys, json
from PIL import Image, ImageDraw, ImageFont
D, SAIDA, TIT = sys.argv[1:4]; O = json.load(open(D + "/ossos.json")); E = json.load(open(D + "/estiramento.json"))
def proj(view, p):
    k = 900 / 30; return (450 - p[1] * k, 450 - (p[2] - 8) * k) if view == "lado" else (450 + p[0] * k, 450 - (p[2] - 8) * k)
f = ImageFont.truetype("arial.ttf", 26); fp = ImageFont.truetype("arial.ttf", 19)
diag = []
for view in ("lado", "frente"):
    im = Image.open(D + "/diag_%s.png" % view).convert("RGB"); g = ImageDraw.Draw(im)
    for nm, h, t in O:
        a, b = proj(view, h), proj(view, t); cor = (255, 60, 60) if nm.endswith("E") else ((60, 160, 255) if nm.endswith("D") else (255, 230, 0))
        g.line([a, b], fill=cor, width=3); g.ellipse([a[0] - 4, a[1] - 4, a[0] + 4, a[1] + 4], fill=cor)
    diag.append(im)
n = ["carga_cabeca_baixa", "cabeca_virada", "boca_aberta", "pata_dianteira_erguida", "pata_traseira_flexionada", "cauda"]
P = Image.new("RGB", (1800, 60 + 900 + 2 * 500), (30, 30, 30)); g = ImageDraw.Draw(P); g.text((14, 16), TIT, fill=(240, 240, 240), font=f)
P.paste(diag[0], (0, 60)); P.paste(diag[1], (900, 60))
for i, x in enumerate(n):
    im = Image.open(D + "/%s.png" % x).convert("RGB").resize((600, 467)); X, Y = (i % 3) * 600, 60 + 900 + (i // 3) * 500
    P.paste(im, (X, Y)); e = E[x]; g.text((X + 6, Y + 470), "%s  |  estiramento p99 %.2f, max %.2f, arestas >2x: %d" % (x, e["p99"], e["max"], e["arestas_>2x"]), fill=(255, 255, 255), font=fp)
P.save(SAIDA); print("PRANCHA_OK", SAIDA)
