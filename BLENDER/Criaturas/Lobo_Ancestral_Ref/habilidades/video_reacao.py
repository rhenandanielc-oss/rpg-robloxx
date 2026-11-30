# Monta o video e a prancha da reacao do alvo (28/11/2026) a partir dos quadros de render_reacao.py.
# Uso: python video_reacao.py <pasta_quadros> <saida_dir>
import os, sys, subprocess, shutil
from PIL import Image, ImageDraw, ImageFont
Q, OUT = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2]); os.makedirs(OUT, exist_ok=True)
F = ImageFont.truetype("arial.ttf", 22); FP = ImageFont.truetype("arial.ttf", 17)
VIS = [("frente", "frente"), ("ladoE", "lado E"), ("tres_quartosD", "3/4 lado D")]
ROT = [("parado_frente", "PARADO - golpe pela FRENTE (ReacaoFrente)"), ("parado_E", "PARADO - golpe pelo lado E (ReacaoE)"),
       ("parado_D", "PARADO - golpe pelo lado D (ReacaoD)"), ("trote_E", "TROTANDO - golpe pelo lado E (parcial sobre o Trote)"),
       ("trote_frente", "TROTANDO - golpe pela FRENTE"), ("montado_E", "MONTADO - golpe pelo lado E (cavaleiro balanca junto)"),
       ("montado_D", "MONTADO - golpe pelo lado D"), ("montado_frente", "MONTADO - golpe pela FRENTE"),
       ("montado_trote_D", "MONTADO TROTANDO - golpe pelo lado D")]
W, H = 560, 347
def quadro(nome, q, txt):
    c = Image.new("RGB", (W * 3, H + 41), (18, 18, 18)); d = ImageDraw.Draw(c)
    for i, (v, vn) in enumerate(VIS):
        c.paste(Image.open(os.path.join(Q, v, "%s_%03d.png" % (nome, q))).convert("RGB").resize((W, H)), (i * W, 0))
        d.text((i * W + 8, 6), vn, fill=(255, 255, 255), font=FP)
    d.text((10, H + 8), txt, fill=(140, 255, 140), font=F)
    return c
tmp = os.path.join(OUT, "_q"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp)
k = 0
def gravar(im):
    global k; im.save(os.path.join(tmp, "q%05d.jpg" % k), quality=88); k += 1
for nome, txt in ROT:                                  # tempo real (30 fps); a bola vermelha marca de onde veio o golpe
    for q in range(45): gravar(quadro(nome, q, "TEMPO REAL  -  " + txt))
for nome, txt in ROT[:3] + [ROT[3], ROT[5]]:          # camera lenta 0,25x so na janela da reacao
    for q in range(10, 30):
        for _ in range(4): gravar(quadro(nome, q, "CAMERA LENTA 0,25x  -  " + txt))
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "30", "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264",
                "-pix_fmt", "yuv420p", "-crf", "21", "-threads", "2", os.path.join(OUT, "Reacao_alvo_r1.mp4")], check=True)
shutil.rmtree(tmp)
# prancha: linhas = roteiros principais; colunas = antes (q12), pico (q15), rebote (q19), assentado (q27), cada uma em 2 vistas
w, h = 300, 186
LIN = [("parado_frente", "Frente"), ("parado_E", "Lado E"), ("parado_D", "Lado D"), ("trote_E", "Trotando E"), ("montado_E", "Montado E"), ("montado_trote_D", "Montado trote D")]
COL = [(12, "antes"), (15, "pico 0,07"), (19, "rebote 0,22"), (27, "assentado")]
VV = [("frente", "frente"), ("tres_quartosD", "3/4")]
fo = Image.new("RGB", (150 + w * len(COL) * len(VV), 30 + h * len(LIN)), (20, 20, 20)); d = ImageDraw.Draw(fo)
for j, (q, cn) in enumerate(COL):
    for i, (v, vn) in enumerate(VV):
        x = 150 + (j * len(VV) + i) * w; d.text((x + 4, 6), "%s - %s" % (cn, vn), fill=(255, 230, 0), font=FP)
        for r, (nome, ln) in enumerate(LIN):
            fo.paste(Image.open(os.path.join(Q, v, "%s_%03d.png" % (nome, q))).convert("RGB").resize((w, h)), (x, 30 + r * h))
for r, (nome, ln) in enumerate(LIN): d.text((8, 30 + r * h + h // 2 - 10), ln, fill=(255, 255, 255), font=FP)
fo.save(os.path.join(OUT, "prancha_reacao_r1.jpg"), quality=88)
print("ok", k)
