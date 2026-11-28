"""Foto da janela do Studio (PrintWindow, sem foco), recortando a area do emulador ate as bordas do aparelho.
Uso: python foto_emulador.py HWND saida.png [x0 y0 x1 y1]   (sem recorte = viewport inteira do Studio)"""
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "..", "..", "review", "teaser_anuncio", "scripts"))
h, saida = int(sys.argv[1]), sys.argv[2]
corte = tuple(int(v) for v in sys.argv[3:7]) if len(sys.argv) >= 7 else None
sys.argv = [sys.argv[0], str(h)]
import pw
from PIL import ImageChops, Image
ok, im = pw.grab(h)
if not ok: sys.exit("falhou")
if corte: im = im.crop(corte)
else:
    vp = im.crop((8, 190, 1734, 940))                      # area de jogo do Studio (abaixo da barra do emulador)
    fundo = Image.new(vp.mode, vp.size, vp.getpixel((4, 4)))
    dif = ImageChops.difference(vp.convert("RGB"), fundo.convert("RGB")).convert("L").point(lambda v: 255 if v > 18 else 0)
    bb = dif.getbbox()                                        # recorta ate o aparelho (fundo cinza liso em volta)
    im = vp.crop((max(0, bb[0] - 6), max(0, bb[1] - 6), min(vp.width, bb[2] + 6), min(vp.height, bb[3] + 6))) if bb else vp
os.makedirs(os.path.dirname(os.path.abspath(saida)), exist_ok=True)
im.save(saida); print("ok", im.size)
