"""Captura UMA janela do Studio (ex.: Server do teste com 2 jogadores) por PrintWindow, sem foco nem teclado, ate existir
PARAR na pasta. Uso: python capturar_um.py HWND PASTA [qps] [x0,y0,x1,y1]"""
import sys, os, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "..", "..", "review", "teaser_anuncio", "scripts"))
h, pasta = int(sys.argv[1]), sys.argv[2]
qps = float(sys.argv[3]) if len(sys.argv) > 3 else 15
corte = tuple(int(v) for v in sys.argv[4].split(",")) if len(sys.argv) > 4 else (2, 143, 1100, 820)
sys.argv = [sys.argv[0], str(h)]
import pw
os.makedirs(pasta, exist_ok=True)
n = 0; t0 = time.time(); tempos = []
while not os.path.exists(os.path.join(pasta, "PARAR")):
    t = time.time()
    ok, im = pw.grab(h)
    if ok:
        im.crop(corte).save(os.path.join(pasta, "f%05d.jpg" % n), quality=90); tempos.append(round(t - t0, 3)); n += 1
    dt = 1.0 / qps - (time.time() - t)
    if dt > 0: time.sleep(dt)
open(os.path.join(pasta, "tempos.txt"), "w").write("\n".join(map(str, tempos)))
print("capturados", n, "em", round(time.time() - t0, 1), "s")
