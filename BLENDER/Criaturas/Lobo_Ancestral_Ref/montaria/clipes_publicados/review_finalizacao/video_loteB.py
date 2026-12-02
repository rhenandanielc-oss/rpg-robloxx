import os, sys, subprocess, shutil
from PIL import Image, ImageDraw, ImageFont
SP = os.path.dirname(os.path.abspath(__file__)); OUT = sys.argv[1]
FT = ImageFont.truetype("arialbd.ttf", 32); F = ImageFont.truetype("arial.ttf", 21); FS = ImageFont.truetype("arial.ttf", 17)
def Q(p): return sorted((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p) if f.endswith(".jpg"))
R = {j: Q(os.path.join(SP, "capB6", j)) for j in ("J0", "J1")}
OFF = 1796246191.63                                   # relogio do servidor -> unix
CROP = {"J0": (180, 112, 358, 458), "J1": (180, 90, 358, 436)}
def fr(j, c): t = OFF + c; return Image.open(min(R[j], key=lambda x: abs(x[0] - t))[1]).convert("RGB").crop(CROP[j])
W, H = 1280, 720
def fit(im, w, h):
    s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)))
tmp = os.path.join(SP, "q_loteB"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=86); k[0] += 1
def cartao(t1, t2, seg=2.2):
    c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
    d.text((80, 280), t1, fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 48)); d.text((80, 360), t2, fill=(225, 235, 225), font=F)
    salvar(c, int(seg * 15))
def quadro(titulo, linhas, c, p2):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W, 56), fill=(32, 60, 36)); d.text((18, 10), titulo, fill=(255, 235, 120), font=FT)
    a = fit(fr("J0", c), 380, 600); im.paste(a, (20, 70)); d.text((20, 74 + a.height), "JOGADOR 1 (cavaleiro)", fill=(200, 230, 200), font=FS)
    x = 20 + a.width + 20
    if p2:
        b = fit(fr("J1", c), 380, 600); im.paste(b, (x, 70)); d.text((x, 74 + b.height), "JOGADOR 2 (atacante)", fill=(200, 230, 200), font=FS); x += b.width + 30
    else: x += 20
    y = 90
    for l in [s2 for s1 in linhas for s2 in s1.split("\n")]:
        av = l.startswith("!")
        d.text((x, y), l.lstrip("! "), fill=(255, 190, 120) if av else (235, 235, 235), font=FS if av else F); y += 26 if av else 34
    d.text((x, H - 40), "relogio do servidor %.2f" % c, fill=(160, 160, 160), font=FS)
    return im
def trecho(a, b, titulo, linhas, vel=1.0, p2=False):
    c = a
    while c <= b: salvar(quadro(titulo + ("   (x%.0f)" % vel if vel > 1 else ""), linhas, c, p2)); c += vel / 15
INT = "! quedas do cap. 1 FORCADAS; cap. 3 sorteio normal\n! (Investida pedida pelo servidor em nome do Jogador 2);\n! montar por script"
cartao("Lobo Ancestral - queda derruba o cavaleiro", "Lote B: so na queda; arremessado para o lado de cima; cai sem dano e levanta; Montar bloqueado ate o lobo levantar. 02/12/2026")
cartao("1 - Arremesso para o lado de cima", "Lobo tomba para um lado -> o cavaleiro voa ~7 studs para o outro e cai deitado")
L1 = ["Tombo para a ESQUERDA -> pouso 7,0 studs a DIREITA", "parado a 6,7 studs; 1,1 s no chao; vida 100 -> 100", INT]
trecho(67.6, 72.5, "1 - Ataque pela direita: lobo tomba para a esquerda", L1)
L2 = ["Tombo para a DIREITA -> pouso 7,0 studs a ESQUERDA", "parado a 6,6 studs; 1,08 s no chao; vida 100 -> 100", INT]
trecho(120.1, 125.0, "1 - Ataque pela esquerda: lobo tomba para a direita", L2)
cartao("2 - Montar bloqueado ate o lobo levantar", "O botao Montar some enquanto o lobo esta caido e volta quando ele levanta")
L3 = ["Cliente do Jogador 1: 25 amostras com o lobo caido,", "  Montar ligado em 0 (nas duas quedas)", "Servidor: 'lobo levantou: Montar liberado'", INT]
trecho(68.0, 72.0, "2 - Montar escondido durante a queda", L3, vel=1)
cartao("3 - So a queda derruba + visao do Jogador 2", "Investidas com sorteio normal: lento e manca nao derrubam; a queda derruba")
L4 = ["7 Investidas: lento x3, manca x1, imune x2 -> cavaleiro FICA", "7a: QUEDA -> arremesso 6,6 studs, 1,12 s no chao, vida 100", "Jogador 2 ve o lobo sem cavaleiro e o Jogador 1 a 6,6 studs", INT]
trecho(140.0, 182.5, "3 - Lento/manca: o cavaleiro continua montado", L4, vel=4, p2=True)
trecho(182.8, 188.5, "3 - Queda natural: cavaleiro arremessado", L4, p2=True)
cartao("Fim do lote B", "Celular fisico e servidor publicado: NAO testados. Distancia, voo e tempo no chao: PROVISORIOS.", 2.5)
os.makedirs(OUT, exist_ok=True)
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "15", "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p",
                "-crf", "23", "-threads", "2", os.path.join(OUT, "Lobo_queda_arremessa_cavaleiro_loteB.mp4")], check=True)
print("quadros", k[0], "seg", k[0] / 15); shutil.rmtree(tmp)
