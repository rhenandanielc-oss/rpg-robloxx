import os, sys, subprocess, shutil
from PIL import Image, ImageDraw, ImageFont
SP = os.path.dirname(os.path.abspath(__file__)); OUT = sys.argv[1]
FT = ImageFont.truetype("arialbd.ttf", 32); F = ImageFont.truetype("arial.ttf", 21); FS = ImageFont.truetype("arial.ttf", 17); FB = ImageFont.truetype("arialbd.ttf", 21)
def Q(p): return sorted((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p) if f.endswith(".jpg"))
CAPS = ("capA_d", "capA_r", "cap_lote_d", "cap_lote_r")
R = {c: {j: Q(os.path.join(SP, c, j)) for j in ("J0", "J1")} for c in CAPS}
def fr(c, j, t): return Image.open(min(R[c][j], key=lambda x: abs(x[0] - t))[1]).convert("RGB")
CROP = {("capA_d", "J0"): (95, 195, 455, 385), ("capA_d", "J1"): (105, 175, 440, 345),
        ("capA_r", "J0"): (180, 112, 358, 466), ("capA_r", "J1"): (185, 90, 355, 430),
        ("cap_lote_d", "J0"): (95, 195, 455, 385), ("cap_lote_r", "J0"): (190, 115, 372, 462)}
W, H = 1280, 720
def fit(im, w, h):
    s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)))
def quadro(titulo, linhas, p1, p2=None):
    c = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(c)
    d.rectangle((0, 0, W, 56), fill=(32, 60, 36)); d.text((18, 10), titulo, fill=(255, 235, 120), font=FT)
    if p2 is None:
        i1 = fit(p1, 780, 600); c.paste(i1, (20, 72)); d.text((20, 72 + i1.height + 4), "JOGADOR 1 (dono, toque)", fill=(200, 230, 200), font=FS)
        tx, y = 20 + i1.width + 36, 90
        for l in linhas:
            aviso = l.startswith("!")
            d.text((tx, y), l.lstrip("! "), fill=(255, 190, 120) if aviso else (235, 235, 235), font=FS if aviso else F); y += 26 if aviso else 34
    else:
        i1, i2 = fit(p1, 600, 540), fit(p2, 600, 540)
        c.paste(i1, (20, 72)); c.paste(i2, (660, 72))
        d.text((20, 72 + i1.height + 4), "JOGADOR 1 (dono, toque)", fill=(200, 230, 200), font=FS)
        d.text((660, 72 + i2.height + 4), "JOGADOR 2 (observa)", fill=(200, 230, 200), font=FS)
        y = 640
        for l in [x for x in linhas if not x.startswith("!")][:3] + [INT]: d.text((20, y), l.lstrip("! "), fill=(235, 235, 235), font=FS); y += 20
    return c
tmp = os.path.join(SP, "q_loteA"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=86); k[0] += 1
def cartao(t1, t2, seg=2.2):
    c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
    d.text((80, 280), t1, fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 48)); d.text((80, 360), t2, fill=(225, 235, 225), font=F)
    salvar(c, int(seg * 15))
def trecho(cap, a, b, titulo, linhas, vel=1.0, p2=False):
    t = a
    while t <= b:
        i1 = fr(cap, "J0", t).crop(CROP[(cap, "J0")])
        i2 = fr(cap, "J1", t).crop(CROP[(cap, "J1")]) if p2 else None
        salvar(quadro(titulo + ("   (x%.0f)" % vel if vel > 1 else ""), linhas, i1, i2)); t += vel / 15
INT = "! quedas FORCADAS; montar por script; aviso injetado"
cartao("Lobo Ancestral - tela no padrao do Crocodilo", "Lote A: pulo do Roblox, Correr/Passo em arco, Descer no alto, FINALIZAR acima. Emulador iPhone 17 Pro, 2 clientes, 02/12/2026")
cartao("1 - Pulo do Roblox pula o lobo", "Montado: o botao normal de pulo do Roblox faz o LOBO pular; o cavaleiro fica na sela")
L1 = ["Deitado: 3 toques no pulo = 3 pulos do lobo", "Em pe: 3 toques = 3 pulos (+1 na gravacao)", "Cavaleiro continua na sela (PlatformStanding)", "A pe: o pulo do Roblox pula o PERSONAGEM", "Bordas do pulo junto do Correr/Passo: so pulo", INT]
trecho("capA_d", 1796244030, 1796244074, "1 - Pulo e toques no canto direito (deitado)", L1, vel=3)
trecho("capA_r", 1796244444, 1796244451, "1 - Pulo do Roblox (em pe)", L1)
cartao("2 - Correr e Passo em arco", "Redondos (56 px) em volta do pulo: Correr a esquerda, Passo na diagonal; realce quando ligados")
L2 = ["Toques centro/bordas: deitado 10/10, em pe 8/8", "Vaos e fora do arco: 0 acionamentos", "Nenhum pulo acidental nas bordas", "Analogico por toque (deitado):", "  normal 7,7 | Correr 21,1 | Passo 3,1 studs/s", INT]
trecho("capA_d", 1796244074, 1796244122, "2 - Correr e Passo (deitado)", L2, vel=3)
trecho("capA_r", 1796244451, 1796244456, "2 - Correr e Passo liga/desliga (em pe)", L2)
cartao("3 - Descer no alto a direita", "Pilula 96 x 48 longe dos botoes de acao")
L3 = ["Toque no Descer: desmonta (deitado e em pe)", "O HUD da montaria some a pe", "A pe sobra so o pulo normal do Roblox", INT]
trecho("capA_d", 1796244158, 1796244176, "3 - Descer (deitado)", L3)
trecho("capA_r", 1796244469, 1796244474.5, "3 - Descer (em pe)", L3)
cartao("4 - FINALIZAR acima do arco + pior caso", "Painel, 2 avisos, rotulo, FINALIZAR, Descer, Correr, Passo e pulo ao mesmo tempo")
L4 = ["Pior caso deitado e em pe: 0 sobreposicoes", "Nada fora da tela", "FINALIZAR por toque: aceito, morte (boca -0,04)", "Jogador 2: alvo 'Morto, vida 0'", INT]
trecho("capA_d", 1796244127, 1796244141, "4 - Pior caso (deitado)", L4)
trecho("capA_d", 1796244146, 1796244153, "4 - FINALIZAR montado + Jogador 2 (deitado)", L4, p2=True)
trecho("capA_r", 1796244456, 1796244469, "4 - Pior caso + FINALIZAR (em pe)", L4, p2=True)
cartao("5 - Antes x depois", "Bloco 2x2 (lote anterior) x padrao do Crocodilo; referencia do Crocodilo")
def lado(a, b, titulo, ra, rb):
    c = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(c)
    d.rectangle((0, 0, W, 56), fill=(32, 60, 36)); d.text((18, 10), titulo, fill=(255, 235, 120), font=FT)
    ia, ib = fit(a, 610, 560), fit(b, 610, 560)
    c.paste(ia, (20, 76)); c.paste(ib, (650, 76))
    d.text((20, 76 + ia.height + 8), ra, fill=(255, 150, 150), font=FB); d.text((650, 76 + ib.height + 8), rb, fill=(140, 255, 140), font=FB)
    salvar(c, 15 * 5)
def crop(cap, j, t): return fr(cap, j, t).crop(CROP[(cap, j)])
lado(crop("cap_lote_d", "J0", 1796242252), crop("capA_d", "J0", 1796244136.5), "5 - Deitado, pior caso", "ANTES: bloco 2x2 com botao Pular proprio", "DEPOIS: pulo do Roblox + Correr/Passo em arco")
lado(crop("cap_lote_r", "J0", 1796240667), crop("capA_r", "J0", 1796244459.5), "5 - Em pe, pior caso", "ANTES: bloco 2x2", "DEPOIS: padrao do Crocodilo")
ref = Image.open(os.path.join(SP, "..", "..", "..", "..", "..", "..", "..", "..")) if False else None
croc = Image.open(r"C:\Users\Rhenan\Downloads\RPG_Roblox_GitHub_Pacote_Inicial\BLENDER\Criaturas\Crocodilo_Primordial_Ref\review\hud_compacto_2811\comparacao_antes_depois_compacto.jpg").convert("RGB").crop((682, 85, 1345, 430))
lado(croc, crop("capA_d", "J0", 1796244136.5), "5 - Referencia: Crocodilo x Lobo", "Crocodilo (HUD compacto aprovado)", "Lobo: mesmo canto direito, pulo do Roblox")
cartao("Fim do lote A", "Celular fisico e servidor publicado: NAO testados. Tamanhos e posicoes: PROVISORIOS. Poderes: lote separado.", 2.5)
os.makedirs(OUT, exist_ok=True)
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "15", "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p",
                "-crf", "23", "-threads", "2", os.path.join(OUT, "Lobo_HUD_padrao_Crocodilo_loteA.mp4")], check=True)
print("quadros", k[0], "seg", k[0] / 15); shutil.rmtree(tmp)
