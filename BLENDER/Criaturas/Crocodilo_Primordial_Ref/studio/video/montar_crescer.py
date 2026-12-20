"""Junta as cenas do lote Crescer devagar num MP4 com cartao de titulo entre capitulos (nada escrito sobre a imagem)."""
import os, subprocess, json
from PIL import Image, ImageDraw, ImageFont
B = "review/crescer_2012/video/"; W, H, FPS = 1104, 560, 30
TEMPOS = {c: [float(x) for x in open(B + c + "/tempos.txt")] for c in ["take", "troca3", "agarrao"]}
CAPS = [
 ("1. Cresce aos poucos: Filhote até Ancião", "tempo adiantado; no jogo leva dias", [("take", 2.5, 62.5)]),
 ("2. Troca de idade sem pulo", "Pré-adulto vira Adulto no mesmo tamanho", [("troca3", 6.0, 17.0)]),
 ("3. Agarrão no meio da idade", "Adulto a 50%: prende pela mão como no tamanho de base", [("agarrao", 1.0, 9.0)]),
 ("4. Para de crescer montado, submerso ou em golpe", "sem cena: parado 2,5 s e depois volta a crescer", []),
 ("5. Pacote e 2 jogadores", "sem cena: pacote igual ao place; as duas telas com o mesmo tamanho", [])]
out = B + "crocodilo_crescer_2012.mp4"
p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-threads", "4", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-preset", "fast", "-crf", "21", "-pix_fmt", "yuv420p", "-movflags", "+faststart", out], stdin=subprocess.PIPE)
F1, F2 = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 46), ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 24)
n = 0; marcas = []; preto = Image.new("RGB", (W, H)).tobytes()
for tit, sub, segs in CAPS:
    marcas.append(f"{n/FPS:.1f}:{tit}"); c = Image.new("RGB", (W, H), (12, 20, 24)); d = ImageDraw.Draw(c)
    d.text((W/2, H/2-24), tit, font=F1, fill=(235, 240, 235), anchor="mm"); d.text((W/2, H/2+34), sub, font=F2, fill=(150, 190, 190), anchor="mm")
    for _ in range(54 if segs else 110): p.stdin.write(c.tobytes()); n += 1
    for cap, a, b in segs:
        T = TEMPOS[cap]; k = 0; t = a; ult, buf = -1, None
        while t < b:
            while k + 1 < len(T) and T[k+1] <= t: k += 1
            if k != ult: buf = Image.open(f"{B}{cap}/f{k:05d}.jpg").resize((W, H), Image.LANCZOS).tobytes(); ult = k
            p.stdin.write(buf); n += 1; t += 1/FPS
        for _ in range(6): p.stdin.write(preto); n += 1
p.stdin.close(); p.wait(); open(B + "capitulos.txt", "w", encoding="utf8").write("|".join(marcas)); print(n/FPS, "s", os.path.getsize(out)/1e6, "MB"); print("|".join(marcas))
