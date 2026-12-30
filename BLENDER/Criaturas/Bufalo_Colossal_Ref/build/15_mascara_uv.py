"""Rasteriza as mascaras de UV (chifre, casco) exportadas pelo 14 e borra levemente a borda (sem vazar entre ilhas:
dilata 2 px antes). Saida: PNG RGB (R = chifre, G = casco) no tamanho pedido.
Uso: python 15_mascara_uv.py <zonas.npz> <saida.png> [tamanho=4096]"""
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFilter
d = np.load(sys.argv[1]); S = int(sys.argv[3]) if len(sys.argv) > 3 else 4096
canais = []
for nome in ("chifre", "casco"):
    im = Image.new("L", (S, S), 0); g = ImageDraw.Draw(im)
    for t in d[nome]:
        g.polygon([(float(u) * S, (1 - float(v)) * S) for u, v in t], fill=255)
    im = im.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(1.5)); canais.append(im)
    print(nome, "cobertura", round(float((np.asarray(im) > 127).mean()), 4))
Image.merge("RGB", (canais[0], canais[1], Image.new("L", (S, S), 0))).save(sys.argv[2]); print("MASCARA_OK", sys.argv[2])
