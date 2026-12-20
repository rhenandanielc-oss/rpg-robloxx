"""Junta as cenas do lote Idades num MP4 com cartao de titulo entre capitulos (nada escrito sobre a imagem)."""
import os, subprocess, json
from PIL import Image, ImageDraw, ImageFont
B = "review/idades_2012/video/"; W, H, FPS = 1104, 560, 30
def s(c, nome):  # corte anotado pelo servidor (ms) -> segundos na captura
    t0 = os.path.getmtime(B + c + "/f00000.jpg") - TEMPOS[c][0]
    a, b = CORTES[nome]; return (c, a / 1000 - t0, b / 1000 - t0)
TEMPOS = {c: [float(x) for x in open(B + c + "/tempos.txt")] for c in ["c1", "c2", "c3", "c4", "c5", "c6", "c7"]}
CORTES = {}
for l in open(B + "cortes.txt").read().replace("\n", "|").split("|"):
    if l.strip(): n, a, b = l.split(":"); CORTES[n] = (int(a), int(b))
CAPS = [
 ("1. Corpos no jogo", "as cinco idades lado a lado e as aparências em todas", [("c1", 0.5, 27.8)]),
 ("2. Crescimento com o tempo", "relógio adiantado só para o vídeo", [("c2", 0.5, 31)]),
 ("3. Força por idade", "o mesmo alvo: Filhote, Jovem, Pré-adulto, Adulto e Ancião", [s("c3", "3" + i) for i in ["Filhote", "Jovem", "PreAdulto", "Adulto", "Anciao"]]),
 ("4. Montar", "Pré-adulto: o pedido é recusado. Ancião: sobe, anda, corre e desce", [s("c4", "4recusa"), s("c4", "4anciao")]),
 ("5. Poderes por idade", "Jovem: Cauda de Maré. Pré-adulto: Emboscada. Ancião: agarrão", [s("c5", "5cauda_iniciado"), s("c5", "5emb_iniciado"), s("c5", "5ag_true")]),
 ("6. Vida do filhote", "morde o rabo, rola, chama o dono, segue o dono e brinca na água", [s("c6", "6FilhoteRabo"), s("c6", "6FilhoteRolar"), s("c6", "6FilhoteChamar"), s("c6", "6segue"), s("c7", "6FilhoteBrincar")]),
 ("7. Na água", "Filhote, Jovem, Pré-adulto e Ancião montado", [s("c7", "7" + i) for i in ["Filhote", "Jovem", "PreAdulto", "Anciao"]])]
out = B + "crocodilo_idades_2012.mp4"
p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-threads", "4", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-preset", "fast", "-crf", "21", "-pix_fmt", "yuv420p", "-movflags", "+faststart", out], stdin=subprocess.PIPE)
F1, F2 = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 46), ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 24)
n = 0; marcas = []; preto = Image.new("RGB", (W, H)).tobytes()
for tit, sub, segs in CAPS:
    marcas.append(f"{n/FPS:.1f}:{tit}"); c = Image.new("RGB", (W, H), (12, 20, 24)); d = ImageDraw.Draw(c)
    d.text((W/2, H/2-24), tit, font=F1, fill=(235, 240, 235), anchor="mm"); d.text((W/2, H/2+34), sub, font=F2, fill=(150, 190, 190), anchor="mm")
    for _ in range(54): p.stdin.write(c.tobytes()); n += 1
    for cap, a, b in segs:
        T = TEMPOS[cap]; k = 0; t = a; ult, buf = -1, None
        while t < b:
            while k + 1 < len(T) and T[k+1] <= t: k += 1
            if k != ult: buf = Image.open(f"{B}{cap}/f{k:05d}.jpg").resize((W, H), Image.LANCZOS).tobytes(); ult = k
            p.stdin.write(buf); n += 1; t += 1/FPS
        for _ in range(6): p.stdin.write(preto); n += 1
p.stdin.close(); p.wait(); open(B + "capitulos.txt", "w", encoding="utf8").write("|".join(marcas)); print(n/FPS, "s", os.path.getsize(out)/1e6, "MB"); print("|".join(marcas))
