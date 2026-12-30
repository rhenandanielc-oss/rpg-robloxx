"""Mascara de silhueta da referencia principal (fundo cinza quente sat~0,075 + sombra cinza no chao). So PIL + numpy.
Buracos pequenos (< 3000 px) sao preenchidos; vaos grandes entre as patas continuam fundo.
Uso: python 00_mascara_ref.py <ref.png> <saida_mascara.png>"""
import sys, numpy as np
from PIL import Image, ImageFilter, ImageDraw
im = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(float) / 255
mx, mn = im.max(2), im.min(2); sat = (mx - mn) / np.maximum(mx, 1e-3)
m = Image.fromarray((((sat > 0.15) | (mx < 0.42)) * 255).astype(np.uint8))
m = m.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5))
m = m.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3))
f = m.copy(); ImageDraw.floodfill(f, (0, 0), 128)
a = np.asarray(f).copy(); obj = a == 255
buracos = a == 0
ys, xs = np.nonzero(buracos)
for y, x in zip(ys, xs):
    if a[y, x] != 0: continue
    g = Image.fromarray(a); ImageDraw.floodfill(g, (int(x), int(y)), 77); b = np.asarray(g)
    reg = (b == 77); n = int(reg.sum())
    a[reg] = 200 if n < 3000 else 100
res = (a == 255) | (a == 200)
Image.fromarray((res * 255).astype(np.uint8)).save(sys.argv[2])
ys, xs = np.nonzero(res); print("MASCARA bbox x", xs.min(), xs.max(), "y", ys.min(), ys.max(), "area", int(res.sum()))
