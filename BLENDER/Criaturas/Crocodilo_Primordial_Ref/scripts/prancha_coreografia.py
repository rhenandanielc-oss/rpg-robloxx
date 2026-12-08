"""Junta os quadros renderizados por coreografia_cavaleiro.py numa prancha por acao e vista. Uso: python prancha_coreografia.py <pasta>"""
import sys, glob, os
from PIL import Image, ImageDraw
d = sys.argv[1]
for nome in ["Montar", "Desmontar", "MontarDireita", "DesmontarDireita"]:
    for vista in ["lado", "obliqua", "frente"]:
        fs = sorted(glob.glob(os.path.join(d, "q_%s_%s_*.png" % (nome, vista))))
        if not fs: continue
        W = Image.new("RGB", (4 * 480, ((min(len(fs), 16) + 3) // 4) * 315), "white")
        for i, f in enumerate(fs[:16]):
            im = Image.open(f).convert("RGB").resize((480, 315))
            ImageDraw.Draw(im).text((6, 6), "%s %s q%s (t=%.2f s)" % (nome, vista, f[-6:-4], int(f[-6:-4]) / 15), fill=(200, 0, 0))
            W.paste(im, ((i % 4) * 480, (i // 4) * 315))
        W.save(os.path.join(d, "sheet_%s_%s.jpg" % (nome, vista)), quality=88)
print("ok")
