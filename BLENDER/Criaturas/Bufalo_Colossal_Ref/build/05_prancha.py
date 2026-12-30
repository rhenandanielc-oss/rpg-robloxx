"""Prancha de comparacao com a referencia aprovada (PIL + numpy):
1) referencia | modelo (mesma camera 3/4), 2) sobreposicao semitransparente com contornos
(magenta = referencia, ciano = modelo), 3) grade das vistas reconstruidas (marcadas como reconstrucao).
Imprime IoU de silhueta e diferencas por faixa (corcova, cabeca, patas). Metrica nao e nota de igualdade.
Uso: python 05_prancha.py <ref.png> <mascara_ref.png> <dir_render> <saida.png> <titulo>"""
import sys, os, numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
REF, MASC, DR, SAIDA, TIT = sys.argv[1:6]
ref = Image.open(REF).convert("RGB"); W, H = ref.size
mod = Image.open(os.path.join(DR, "ref34.png")).convert("RGB").resize((W, H))
mr = np.asarray(Image.open(MASC).convert("L")) > 127
ms = np.asarray(Image.open(os.path.join(DR, "ref34_silhueta.png")).convert("L").resize((W, H))) > 127
def contorno(m):
    im = Image.fromarray((m * 255).astype(np.uint8)); e = im.filter(ImageFilter.MinFilter(5))
    return (np.asarray(im) > 0) & ~(np.asarray(e) > 0)
iou = (mr & ms).sum() / max(1, (mr | ms).sum())
def faixa(m, y0, y1):
    s = m[int(y0 * H):int(y1 * H)]; cols = np.nonzero(s.any(0))[0]
    return (int(cols.min()), int(cols.max())) if len(cols) else (0, 0)
def topo(m):
    lin = np.nonzero(m.any(1))[0]; return int(lin.min()) if len(lin) else 0
def perfil_topo(m, xs):
    r = []
    for x in xs:
        c = np.nonzero(m[:, x])[0]; r.append(int(c.min()) if len(c) else -1)
    return r
xs = list(range(150, 1450, 100))
pr, pm = perfil_topo(mr, xs), perfil_topo(ms, xs)
print("IOU_SILHUETA %.4f" % iou)
print("TOPO ref", topo(mr), "modelo", topo(ms))
print("PERFIL_TOPO x:", xs); print("  ref   :", pr); print("  modelo:", pm)
print("DIF_TOPO(px, + = modelo mais baixo):", [b - a if a >= 0 and b >= 0 else None for a, b in zip(pr, pm)])
for nome, (a, b) in (("faixa 0.25-0.45 (corcova/chifres)", (0.25, 0.45)), ("faixa 0.45-0.70 (corpo/cabeca)", (0.45, 0.70)), ("faixa 0.85-0.97 (cascos)", (0.85, 0.97))):
    print(nome, "ref", faixa(mr, a, b), "modelo", faixa(ms, a, b))
# sobreposicao
sob = Image.blend(ref, mod, 0.5); d = np.asarray(sob).copy()
d[contorno(mr)] = (255, 0, 200); d[contorno(ms)] = (0, 230, 255); sob = Image.fromarray(d)
try: fonte = ImageFont.truetype("arial.ttf", 30); fp = ImageFont.truetype("arial.ttf", 22)
except Exception: fonte = fp = ImageFont.load_default()
esc = 0.5; w2, h2 = int(W * esc), int(H * esc)
vistas = [("lado_direito", "Lado direito (reconstrução)"), ("lado_esquerdo", "Lado esquerdo (reconstrução)"), ("frente", "Frente (reconstrução)"),
          ("tras", "Traseira (reconstrução)"), ("tres_quartos_tras", "3/4 traseira (reconstrução)"), ("topo", "Topo (reconstrução)")]
tem = [v for v in vistas if os.path.exists(os.path.join(DR, v[0] + ".png"))]
linhas = 2 + (1 if tem else 0) + (1 if len(tem) > 3 else 0)
P = Image.new("RGB", (w2 * 3, 60 + h2 * linhas), (32, 32, 34)); g = ImageDraw.Draw(P)
g.text((16, 14), TIT + "   |   IoU silhueta (só indicativo) = %.3f" % iou, fill=(240, 240, 240), font=fonte)
def colar(im, x, y, rot):
    P.paste(im.resize((w2, h2)), (x, y)); g.text((x + 10, y + 8), rot, fill=(255, 255, 255), font=fp)
colar(ref, 0, 60, "Referência aprovada"); colar(mod, w2, 60, "Modelo (mesma câmera 3/4)"); colar(sob, w2 * 2, 60, "Sobreposição: magenta=ref, ciano=modelo")
# segunda linha: recortes ampliados da cabeca e cascos (ref x modelo)
cab = (int(W * 0.55), int(H * 0.15), int(W * 0.95), int(H * 0.62)); cas = (int(W * 0.10), int(H * 0.78), int(W * 0.85), int(H * 0.99))
colar(ref.crop(cab), 0, 60 + h2, "Ref: cabeça/chifres"); colar(mod.crop(cab), w2, 60 + h2, "Modelo: cabeça/chifres")
cs = Image.new("RGB", (W, H), (32, 32, 34)); a = ref.crop(cas); b = mod.crop(cas)
cs.paste(a.resize((W, H // 2)), (0, 0)); cs.paste(b.resize((W, H // 2)), (0, H // 2)); colar(cs, w2 * 2, 60 + h2, "Cascos: ref (cima) x modelo (baixo)")
for i, (n, rot) in enumerate(tem):
    im = Image.open(os.path.join(DR, n + ".png")).convert("RGB"); im.thumbnail((w2, h2))
    x, y = (i % 3) * w2, 60 + h2 * (2 + i // 3); P.paste(im, (x, y)); g.text((x + 10, y + 8), rot, fill=(255, 255, 255), font=fp)
P.save(SAIDA); print("PRANCHA_OK", SAIDA)
