"""Prancha antes/depois R2 x R3: mesmas poses, camera e luz (49_closes_deformacao.py), textura + mapa de estiramento,
com as metricas de cada pose (48_diag_deformacao.py). Uso: python 53_prancha_r2_r3.py <dir_r3> <saida.png>"""
import sys, json
from PIL import Image, ImageDraw, ImageFont
D, SAIDA = sys.argv[1], sys.argv[2]
J = {v: json.load(open(f"{D}/diag_{v}/diagnostico.json"))["poses"] for v in ("R2", "R3")}
POS = ["carga_cabeca_baixa", "cabeca_virada", "cabeca_virada_outro_lado", "pata_dianteira_erguida", "pata_dianteira_erguida_D",
       "pata_traseira_flexionada", "pata_traseira_flexionada_E", "cauda"]
f = ImageFont.truetype("arial.ttf", 24); fp = ImageFont.truetype("arial.ttf", 17)
W, H = 400, 325; P = Image.new("RGB", (W * 4, 50 + len(POS) * (H + 30)), (30, 30, 34)); g = ImageDraw.Draw(P)
g.text((10, 12), "R2 (antes) x R3 (depois) — textura e mapa de estiramento (vermelho >= 2,5x; amarelo = compressao)", fill=(240, 240, 240), font=f)
for i, pz in enumerate(POS):
    y = 50 + i * (H + 30)
    for j, v in enumerate(("R2", "R3")):
        for k, t in enumerate(("tex", "calor")):
            im = Image.open(f"{D}/closes_{v}/{pz}_{t}.png").convert("RGB").resize((W, H)); P.paste(im, ((j * 2 + k) * W, y))
        m = J[v].get(pz, {}); g.text((j * 2 * W + 6, y + H + 4), "%s %s | >2x: %s  maior ganho %.2f stud  max %.2fx" % (v, pz, m.get("arestas_>2x"), m.get("maior_ganho_absoluto", 0), m.get("max", 0)), fill=(255, 255, 255), font=fp)
P.save(SAIDA); print("PRANCHA_OK", SAIDA)
