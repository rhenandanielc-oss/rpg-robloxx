# Video curto: botao do Salto encadeado r2 (03/12/2026). Uso: python video_salto_encadeado_r2.py PASTA_CAPTURAS PASTA_SAIDA
# capC1: J1 = Jogador 1 (dono, toque), J0 = Jogador 2. Eventos = registro LoboBtnLog do cliente (horario do servidor).
import os, sys, subprocess, shutil
from PIL import Image, ImageDraw, ImageFont
CAP, OUT = sys.argv[1], sys.argv[2]
FT = ImageFont.truetype("arialbd.ttf", 30); F = ImageFont.truetype("arial.ttf", 20); FB = ImageFont.truetype("arialbd.ttf", 22); FS = ImageFont.truetype("arial.ttf", 16)
def Q(p): return sorted((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p) if f.endswith(".jpg"))
R = {j: Q(os.path.join(CAP, "capC1", j)) for j in ("J0", "J1")}
PE = (197, 130, 353, 452)
def fr(j, t): x = min(R[j], key=lambda a: abs(a[0] - t)); return Image.open(x[1]).convert("RGB").crop(PE)
B = 1796337000
EV = [(4.35, "toque no Salto -> aceito (recarga 8)"), (5.90, "pouso (servidor) - janela abre em +0,48 s"),
      (6.15, "toque cedo -> 'ocupado' (botao em recarga)"), (6.50, "botao acende ENCADEADO"),
      (7.28, "toque -> 2o salto ACEITO sem recarga"),
      (33.68, "toque no Salto -> aceito (recarga 8)"), (35.19, "pouso (servidor) - janela abre em +0,48 s"),
      (35.75, "botao acende ENCADEADO"), (37.41, "toque 3,7 s apos o 1o -> 2o salto ACEITO")]
W, H = 1280, 720
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
tmp = os.path.join(OUT, "_q_cad"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=88); k[0] += 1
def cartao(t1, t2, seg=2.6):
    c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
    d.text((80, 270), t1, fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 44)); y = 350
    for l in t2.split("\n"): d.text((80, y), l, fill=(225, 235, 225), font=F); y += 32
    salvar(c, int(seg * 15))
def trecho(titulo, a, b, vel=0.5):
    t = a
    while t <= b:
        im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im)
        d.rectangle((0, 0, W, 56), fill=(32, 60, 36)); d.text((18, 11), titulo + "   (camera lenta x%.1f)" % vel, fill=(255, 235, 120), font=FT)
        p1 = fr("J1", B + t); a1 = fit(p1, 330, 640); im.paste(a1, (20, 66)); d.text((20, 66 + a1.height - 18), "JOGADOR 1 (dono, toque)", fill=(200, 230, 200), font=FS)
        z = p1.crop((84, 176, 156, 248)); z = z.resize((z.width * 4, z.height * 4), Image.LANCZOS); im.paste(z, (370, 80)); d.rectangle((370, 80, 370 + z.width, 80 + z.height), outline=(255, 235, 120), width=2)
        d.text((370, 84 + z.height), "zoom: Salto (alto a direita) e vizinhos", fill=(200, 230, 200), font=FS)
        y = 90
        for te, txt in EV:
            if a - 0.5 <= te <= b + 0.5:
                feito = te <= t; d.text((680, y), ("%5.2f s  " % (te - a)) + txt, fill=(255, 235, 120) if feito else (110, 110, 110), font=FB if feito else F); y += 40
        d.text((680, H - 60), "relogio do servidor +%.2f" % (t - a), fill=(160, 160, 160), font=FS)
        salvar(im); t += vel / 15
cartao("Salto encadeado - botao r2", "Antes: o botao acendia 'encadeado' no pouso e um toque ali recebia 'ocupado' do servidor.\nAgora: acende so quando o servidor libera (1,95 s apos o 1o salto) e apaga 0,15 s antes do fim da janela.")
trecho("A - toque cedo (recusa coerente) e toque com o botao aceso", 3.8, 8.0)
trecho("B - toque perto do fim da janela", 33.2, 38.2)
cartao("Fim", "So cliente (LoboKit_Cliente). Atraso 0,49 s copiado do servidor: se o servidor mudar, ajustar aqui.\nCelular fisico e servidor publicado: NAO testados. Place NAO salvo.", 3)
saida = os.path.join(OUT, "Lobo_salto_encadeado_r2.mp4")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "15", "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p",
                "-crf", "23", "-threads", "2", saida], check=True)
print("quadros", k[0], "seg", k[0] / 15, saida); shutil.rmtree(tmp)
