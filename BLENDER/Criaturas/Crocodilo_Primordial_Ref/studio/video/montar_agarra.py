"""Junta as cenas do lote Idades num MP4 com cartao de titulo entre capitulos (nada escrito sobre a imagem)."""
import os, subprocess, json
from PIL import Image, ImageDraw, ImageFont
B = "review/idades_2012/video/"; W, H, FPS = 1104, 560, 30
TEMPOS = {c: [float(x) for x in open(B + c + "/tempos.txt")] for c in ["agarra_terra", "agarra_jogador"]}
CAPS = [
 ("1. Adulto em terra", "o corpo cai, vai junto com a cabeça e levanta ao escapar", [("agarra_terra", 13.4, 18.8), ("agarra_terra", 32.8, 37.8)]),
 ("2. Ancião em terra", "a mesma coisa, com o crocodilo maior", [("agarra_terra", 99.7, 104.8), ("agarra_terra", 119.2, 124.2)]),
 ("3. Jogador preso pelo pé, na água", "o jogador vai junto com a boca e volta a nadar quando é solto", [("agarra_jogador", 19.6, 26.4), ("agarra_jogador", 102.8, 109.6)])]
out = B + "crocodilo_agarrao_2012.mp4"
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
p.stdin.close(); p.wait(); open(B + "capitulos_agarrao.txt", "w", encoding="utf8").write("|".join(marcas)); print(n/FPS, "s", os.path.getsize(out)/1e6, "MB"); print("|".join(marcas))
