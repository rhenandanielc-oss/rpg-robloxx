"""Captura DUAS janelas de cliente do Studio (teste Servidor local + 2 jogadores) lado a lado, por PrintWindow (sem foco
nem teclado), ate existir o arquivo PARAR na pasta. Uso: python capturar_duplo.py HWND_A HWND_B PASTA [qps]"""
import sys, os, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "..", "..", "review", "teaser_anuncio", "scripts"))
a, b, pasta = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
qps = float(sys.argv[4]) if len(sys.argv) > 4 else 12
sys.argv = [sys.argv[0], str(a)]
import pw
from PIL import Image, ImageDraw
os.makedirs(pasta, exist_ok=True)
CORTE = (2, 143, 1100, 736)
n = 0; t0 = time.time()
while not os.path.exists(os.path.join(pasta, "PARAR")):
    t = time.time()
    okA, imA = pw.grab(a); okB, imB = pw.grab(b)
    if okA and okB:
        A = imA.crop(CORTE); B = imB.crop(CORTE)
        out = Image.new("RGB", (A.width * 2 + 6, A.height), (0, 0, 0))
        out.paste(A, (0, 0)); out.paste(B, (A.width + 6, 0))
        d = ImageDraw.Draw(out)
        d.rectangle((0, A.height - 26, 260, A.height), fill=(0, 0, 0)); d.text((8, A.height - 22), "CLIENTE A (Player1, cavaleiro)", fill=(255, 255, 255))
        d.rectangle((A.width + 6, A.height - 26, A.width + 266, A.height), fill=(0, 0, 0)); d.text((A.width + 14, A.height - 22), "CLIENTE B (Player2, observa)", fill=(255, 255, 255))
        out.save(os.path.join(pasta, "f%05d.jpg" % n), quality=88); n += 1
    dt = 1.0 / qps - (time.time() - t)
    if dt > 0: time.sleep(dt)
print("capturados", n, "em", round(time.time() - t0, 1), "s")
