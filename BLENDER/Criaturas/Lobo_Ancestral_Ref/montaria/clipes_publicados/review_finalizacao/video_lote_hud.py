import os, sys, subprocess, shutil
from PIL import Image, ImageDraw, ImageFont
SP = os.path.dirname(os.path.abspath(__file__)); OUT = sys.argv[1]
FT = ImageFont.truetype("arialbd.ttf", 34); F = ImageFont.truetype("arial.ttf", 21); FS = ImageFont.truetype("arial.ttf", 17); FB = ImageFont.truetype("arialbd.ttf", 22)
def Q(p): return sorted((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p) if f.endswith(".jpg"))
R = {c: {j: Q(os.path.join(SP, c, j)) for j in ("J0", "J1")} for c in ("cap_lote_r", "cap_lote_d")}
def fr(c, j, t): return Image.open(min(R[c][j], key=lambda x: abs(x[0] - t))[1]).convert("RGB")
CROP = {("cap_lote_r", "J0"): (190, 115, 372, 462), ("cap_lote_d", "J0"): (95, 195, 455, 385),
        ("cap_lote_r", "J1"): (180, 92, 362, 440), ("cap_lote_d", "J1"): (180, 92, 362, 440)}
W, H = 1280, 720
def fit(im, w, h):
    s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)))
def quadro(titulo, linhas, p1, p2=None, rot1="JOGADOR 1 (dono, toque)", rot2="JOGADOR 2 (observa)"):
    c = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(c)
    d.rectangle((0, 0, W, 58), fill=(32, 60, 36)); d.text((18, 10), titulo, fill=(255, 235, 120), font=FT)
    area = (W - 40) if p2 is None else (W - 60) // 2
    i1 = fit(p1, area if p2 else 760, 560 if p2 is None else 520); x1 = 20
    c.paste(i1, (x1, 74)); d.text((x1, 74 + i1.height + 4), rot1, fill=(200, 230, 200), font=FS)
    if p2 is not None:
        i2 = fit(p2, area, 520); c.paste(i2, (40 + area, 74)); d.text((40 + area, 74 + i2.height + 4), rot2, fill=(200, 230, 200), font=FS)
        y = 630
        for l in linhas: d.text((20, y), l, fill=(235, 235, 235), font=FS); y += 22
    else:
        y = 90; tx = 20 + i1.width + 40
        for l in linhas:
            d.text((tx, y), l, fill=(235, 235, 235) if not l.startswith("!") else (255, 190, 120), font=F if not l.startswith("!") else FS); y += 34 if not l.startswith("!") else 26
    return c
tmp = os.path.join(SP, "q_lote"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=86); k[0] += 1
def cartao(t1, t2, seg=2.2):
    c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
    d.text((80, 280), t1, fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 50)); d.text((80, 360), t2, fill=(225, 235, 225), font=F)
    salvar(c, int(seg * 15))
def trecho(cap, a, b, titulo, linhas, vel=1.0, com_p2=False):
    t = a
    while t <= b:
        p1 = fr(cap, "J0", t).crop(CROP[(cap, "J0")])
        p2 = fr(cap, "J1", t).crop(CROP[(cap, "J1")]) if com_p2 else None
        salvar(quadro(titulo + ("   (x%.0f)" % vel if vel > 1 else ""), linhas, p1, p2)); t += vel / 15
FORC = "! quedas FORCADAS; montar = prompt por script"
cartao("Lobo Ancestral - HUD do celular", "Lote de acabamento (v183 + toque 48 px), emulador do Studio, servidor local + 2 clientes, 02/12/2026")
cartao("1 - Area de toque >= 48 px", "Passo, Correr, Pular e Descer com 84 x 48; centro, bordas e vaos, em pe e deitado")
L1 = ["Botoes 84 x 48 (antes 84 x 44), vao 8 px", "Em pe: 18 toques em botoes = 18 certos", "Em pe: 7 toques em vaos/fora = 0 acionamentos", "Deitado: 15 + 1 toques = todos certos", "Deitado: 7 em vaos/fora = 0 acionamentos", "Pular: 5 toques = 5 pulos no servidor", FORC, "! a mao na tela e o cursor do emulador"]
trecho("cap_lote_r", 1796240318, 1796240372, "1 - Area de toque (em pe, 401 x 778)", L1, vel=3)
trecho("cap_lote_d", 1796242190, 1796242244, "1 - Area de toque (deitado, 750 x 381)", L1, vel=3)
cartao("2 - Layout: pior caso", "Painel, 2 avisos, rotulo, FINALIZAR e bloco 2x2 ao mesmo tempo; nada fora da tela, nada sobreposto")
L2 = ["9 elementos visiveis ao mesmo tempo", "Medicao no cliente: 0 sobreposicoes", "Nada fora da tela (em pe e deitado)", "Avisos quebram em 2 linhas", "! aviso da montaria INJETADO pelo servidor", "! (so para o teste visual)", FORC]
trecho("cap_lote_r", 1796240663, 1796240669, "2 - Pior caso (em pe)", L2)
trecho("cap_lote_d", 1796242248, 1796242254, "2 - Pior caso (deitado)", L2)
cartao("3 - Comandos por toque", "Passo, Correr, Pular, Descer e FINALIZAR; resposta do jogo e o que o Jogador 2 ve")
L3a = ["Analogico arrastado por toque (3 passadas iguais):", "  normal 7,7 studs/s", "  Correr (toque) 17,6 studs/s", "  Passo (toque) 3,0 studs/s", "Pular: 5 pulos no servidor", "Descer: desmonta (em pe e deitado)", FORC]
trecho("cap_lote_r", 1796240560, 1796240640, "3 - Passo / Correr com o analogico (em pe)", L3a, vel=3)
L3b = ["FINALIZAR montado por toque: aceito, morte (boca -0,04)", "Jogador 2 (cliente): alvo 'Morto, vida 0' aos 4,0 s", "Recusas aparecem com o motivo (aviso no topo)", FORC.replace("! ", "")]
trecho("cap_lote_r", 1796240645, 1796240653, "3 - FINALIZAR montado (em pe) + Jogador 2", L3b, com_p2=True)
trecho("cap_lote_d", 1796242258, 1796242266, "3 - FINALIZAR montado (deitado) + Jogador 2", L3b, com_p2=True)
L3c = ["Descer pela borda de cima (junto do Correr): so Descer", "A pe: FINALIZAR por toque -> morte", "Pulo do Roblox longe do FINALIZAR", FORC]
trecho("cap_lote_d", 1796242268, 1796242285, "3 - Descer e FINALIZAR a pe (deitado)", L3c)
cartao("4 - Antes x depois", "v180 (inicio do dia) e v181 deitado  x  final (v183 + 48 px), em pe e deitado")
def lado(a, b, titulo, ra, rb):
    c = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(c)
    d.rectangle((0, 0, W, 58), fill=(32, 60, 36)); d.text((18, 10), titulo, fill=(255, 235, 120), font=FT)
    ia, ib = fit(a, 610, 560), fit(b, 610, 560)
    c.paste(ia, (20, 80)); c.paste(ib, (650, 80))
    d.text((20, 80 + ia.height + 8), ra, fill=(255, 150, 150), font=FB); d.text((650, 80 + ib.height + 8), rb, fill=(140, 255, 140), font=FB)
    salvar(c, 15 * 5)
def img(p, box=None):
    im = Image.open(os.path.join(SP, p)).convert("RGB"); return im.crop(box) if box else im
lado(img("cel_c2_0.jpg"), fr("cap_lote_r", "J0", 1796240667).crop(CROP[("cap_lote_r", "J0")]), "4 - Em pe, pior caso", "ANTES v180: aviso 460 px > tela; painel sobre o analogico", "DEPOIS: botoes 84x48, 0 sobreposicoes")
lado(img("cel_c3_0.jpg"), fr("cap_lote_r", "J0", 1796240667).crop(CROP[("cap_lote_r", "J0")]), "4 - Em pe, montado", "ANTES v180: 'Passo' cortado; legenda passa da tela", "DEPOIS: bloco 2x2 acima do pulo")
lado(img("full_724102.jpg", (225, 420, 875, 740)), fr("cap_lote_d", "J0", 1796242252).crop(CROP[("cap_lote_d", "J0")]), "4 - Deitado, montado", "ANTES v181: medido - aviso ate x 596 cobriria o FINALIZAR", "DEPOIS: avisos no centro, coluna livre, 0 sobrep.")
cartao("Fim do lote", "Celular fisico e servidor publicado: NAO testados. Tamanhos e posicoes: PROVISORIOS.", 2.5)
os.makedirs(OUT, exist_ok=True)
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "15", "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p",
                "-crf", "23", "-threads", "2", os.path.join(OUT, "Lobo_HUD_celular_lote_capitulos.mp4")], check=True)
print("quadros", k[0], "seg", k[0] / 15); shutil.rmtree(tmp)
