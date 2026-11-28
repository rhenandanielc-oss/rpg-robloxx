"""Captura a janela do Studio com o emulador de celular (PrintWindow, sem foco nem teclado), recortando a moldura do
aparelho, ate existir o arquivo PARAR na pasta. Uso: python capturar_celular.py HWND PASTA x0 y0 x1 y1 [qps] [rotulo]"""
import sys, os, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "..", "..", "review", "teaser_anuncio", "scripts"))
h, pasta = int(sys.argv[1]), sys.argv[2]
corte = tuple(int(v) for v in sys.argv[3:7])
qps = float(sys.argv[7]) if len(sys.argv) > 7 else 12
rot = sys.argv[8] if len(sys.argv) > 8 else "CELULAR (emulador iPhone XR, toque)"
sys.argv = [sys.argv[0], str(h)]
import pw
from PIL import Image, ImageDraw
os.makedirs(pasta, exist_ok=True)
n = 0; t0 = time.time()
while not os.path.exists(os.path.join(pasta, "PARAR")):
    t = time.time()
    ok, im = pw.grab(h)
    if ok:
        A = im.crop(corte).resize(((corte[2] - corte[0]) * 2 // 2 * 2, (corte[3] - corte[1]) * 2 // 2 * 2))
        out = Image.new("RGB", (A.width, A.height + 28), (0, 0, 0)); out.paste(A, (0, 0))
        ImageDraw.Draw(out).text((8, A.height + 7), rot, fill=(255, 255, 255))
        out.save(os.path.join(pasta, "f%05d.jpg" % n), quality=88); n += 1
    dt = 1.0 / qps - (time.time() - t)
    if dt > 0: time.sleep(dt)
print("capturados", n, "em", round(time.time() - t0, 1), "s")
