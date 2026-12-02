# Video SO do item 2 (layout) refeito em GRADE (02/12/2026, pedido do usuario "mais organizacao").
# Uso: python video_lote_poderes_grade.py PASTA_CAPTURAS PASTA_SAIDA
# capG1 = depois (grade; iPhone 16 deitado e em pe); capP1/capP3 = antes (arcos, r1; iPhone 17 Pro).
import os, sys, subprocess, shutil
from PIL import Image, ImageDraw, ImageFont
CAP, OUT = sys.argv[1], sys.argv[2]
FT = ImageFont.truetype("arialbd.ttf", 30); F = ImageFont.truetype("arial.ttf", 20); FS = ImageFont.truetype("arial.ttf", 16)
def Q(p): return sorted((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p) if f.endswith(".jpg"))
R = {s: Q(os.path.join(CAP, s, "J0")) for s in ("capG1", "capP1", "capP3")}
def fr(s, t, crop):
    x = min(R[s], key=lambda a: abs(a[0] - t)); return Image.open(x[1]).convert("RGB").crop(crop)
DEIT_G, PE_G = (116, 212, 434, 370), (197, 130, 353, 452)
DEIT_A, PE_A = (112, 212, 436, 370), (198, 128, 354, 454)
W, H = 1280, 720
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
tmp = os.path.join(OUT, "_q_grade"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=88); k[0] += 1
def cartao(t1, t2, seg=2.4):
    c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
    d.text((80, 270), t1, fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 46)); y = 350
    for l in t2.split("\n"): d.text((80, y), l, fill=(225, 235, 225), font=F); y += 32
    salvar(c, int(seg * 15))
def topo(d, t): d.rectangle((0, 0, W, 56), fill=(32, 60, 36)); d.text((18, 11), t, fill=(255, 235, 120), font=FT)
def texto(d, x, y, linhas):
    for l in linhas:
        av = l.startswith("!"); d.text((x, y), l.lstrip("! "), fill=(255, 190, 120) if av else (235, 235, 235), font=FS if av else F); y += 24 if av else 31
NOTA = "! maozinha do emulador fica deslocada do toque real; o botao tocado acende"
def lado_a_lado(titulo, antes, depois, linhas, deitado):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im); topo(d, titulo)
    if deitado:
        a = fit(antes, 610, 330); b = fit(depois, 610, 330)
        im.paste(a, (20, 90)); im.paste(b, (650, 90)); d.text((20, 66), "ANTES (arcos)", fill=(200, 230, 200), font=FS); d.text((650, 66), "DEPOIS (grade)", fill=(200, 230, 200), font=FS)
        texto(d, 20, 110 + a.height, linhas)
    else:
        a = fit(antes, 300, 600); b = fit(depois, 300, 600)
        im.paste(a, (20, 90)); im.paste(b, (340, 90)); d.text((20, 66), "ANTES (arcos)", fill=(200, 230, 200), font=FS); d.text((340, 66), "DEPOIS (grade)", fill=(200, 230, 200), font=FS)
        texto(d, 670, 100, linhas)
    return im
def trecho(titulo, a, b, linhas, crop, vel=1.0):
    t = a
    while t <= b:
        im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im); topo(d, titulo + ("   (x%.1f)" % vel if vel > 1 else ""))
        f = fr("capG1", t, crop)
        if crop == DEIT_G: f = fit(f, 820, 420); im.paste(f, (20, 70)); texto(d, 20, 100 + f.height, linhas)
        else: f = fit(f, 330, 630); im.paste(f, (20, 66)); texto(d, 380, 90, linhas)
        d.text((W - 300, H - 28), "servidor %.2f" % t, fill=(150, 150, 150), font=FS)
        salvar(im); t += vel / 15
B = 1796250000
cartao("2 - Layout (refeito em GRADE)", "Pedido do usuario: mais organizacao. Grade igual ao Crocodilo, so icone.\nColunas alinhadas ao pulo do Roblox; quadrados arredondados de 52 px (Mordida 64).")
L0 = ["Fileira 1:            Salto | Uivo", "Fileira 0: Investida | Garra | MORDIDA (64)", "Embaixo:   Correr | Passo | PULO",
      "Colunas alinhadas com o pulo; vao minimo 8 px", "Correr/Passo (Lote A) mudaram para a fileira", "  de baixo, a esquerda do pulo (escolha do usuario)"]
salvar(lado_a_lado("2 - Antes x depois em pe (montado)", fr("capP1", 1796248810.0, PE_A), fr("capG1", B + 290.5, PE_G), L0, False), 15 * 6)
L1 = ["Deitado: mesma grade; FINALIZAR a esquerda da grade,", "fora da area do analogico (40% esquerdos)", "Sem sobreposicao; vao minimo 8 px (Investida/Garra)"]
salvar(lado_a_lado("2 - Antes x depois deitado (montado)", fr("capP3", 1796249250.0, DEIT_A), fr("capG1", B + 245.0, DEIT_G), L1, True), 15 * 5)
L2 = ["Toques reais (iPhone 16 deitado): Mordida, Garra,", "Uivo, Investida, Salto aceitos; 'encadeado' apos o pouso", "Toque no vao Investida/Garra: nenhum pedido", NOTA]
trecho("2 - Grade deitado: toques", B + 197.5, B + 222.5, L2, DEIT_G, vel=1.5)
L3 = ["Montado em pe: Mordida, Garra aceitos;", "Correr e Passo ligam/desligam (fileira de baixo);", "Investida e Salto aceitos; pulo pula o lobo (2,6 studs)",
      "Medido: centro + 6 pontos de borda", "  49/49 nos 7 botoes quadrados", "Sem sobreposicao em pe e deitado", NOTA]
trecho("2 - Grade em pe (montado): toques", B + 288.5, B + 310.0, L3, PE_G, vel=1.5)
cartao("Fim - item 2 refeito", "Itens 1, 3 e 4 nao mudaram. Celular fisico e servidor publicado: NAO testados.\nPosicoes/tamanhos PROVISORIOS. Place NAO salvo.", 3)
saida = os.path.join(OUT, "Lobo_poderes_celular_item2_grade.mp4")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "15", "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p",
                "-crf", "23", "-threads", "2", saida], check=True)
print("quadros", k[0], "seg", k[0] / 15, saida); shutil.rmtree(tmp)
