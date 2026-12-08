# Video do lote "mira do Salto em alvos reais" (07/12/2026). Uso: python video_mira_alvos.py PASTA_CAPTURAS PASTA_SAIDA RAIZ_REPO
# capM2: J0 = Jogador 1 (alvo), J1 = Jogador 2 (escolhe e salta por TOQUE/TECLA reais). capW2 = antes (Salto pedido pelo servidor).
# Horarios = registros LoboMiraLog/LoboBtnLog do cliente do J2 (hora do servidor) + log do servidor (deslocamento medido).
import os, sys, subprocess, shutil, json
from PIL import Image, ImageDraw, ImageFont
CAP, OUT, RAIZ = sys.argv[1], sys.argv[2], sys.argv[3]
W, H = 1920, 1080
FT = ImageFont.truetype("arialbd.ttf", 40); F = ImageFont.truetype("arial.ttf", 30); FB = ImageFont.truetype("arialbd.ttf", 34); FS = ImageFont.truetype("arial.ttf", 24)
def Q(p): return sorted((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p) if f.endswith(".jpg"))
R = {(s, j): Q(os.path.join(CAP, s, j)) for s in ("capM2", "capW2") for j in ("J0", "J1")}
CROP = {"J0": (197, 130, 353, 452), "J1": (197, 100, 353, 418), "J1d": (114, 178, 438, 342)}
B = 1796668000
def fr(s, j, t, crop=None):
    x = min(R[(s, j)], key=lambda a: abs(a[0] - (B + t))); return Image.open(x[1]).convert("RGB").crop(CROP[crop or j])
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
tmp = os.path.join(OUT, "_q_mira"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]; caps = []
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=88); k[0] += 1
def capitulo(nome): caps.append((round(k[0] / 15, 1), nome))
def texto(d, x, y, linhas):
    for l in linhas:
        av = l.startswith("!"); ok = l.startswith("+"); mau = l.startswith("-")
        cor = (255, 190, 120) if av else (140, 235, 140) if ok else (255, 130, 120) if mau else (235, 235, 235)
        d.text((x, y), l.lstrip("!+- "), fill=cor, font=FS if av else F); y += 32 if av else 42
def cartao(t1, linhas, seg=3.0, img=None):
    c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
    d.text((80, 80), t1, fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 56)); texto(d, 80, 180, linhas)
    if img: c.paste(img, (W - img.width - 60, H - img.height - 40))
    salvar(c, int(seg * 15))
EV = {}
def quadro(titulo, t, linhas, eventos, deitado=False, s="capM2"):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W, 64), fill=(32, 60, 36)); d.text((24, 12), titulo, fill=(255, 235, 120), font=FT)
    if deitado:
        a = fit(fr(s, "J0", t), 430, 990); im.paste(a, (24, 76)); d.text((30, 76 + a.height - 34), "JOGADOR 1 (alvo)", fill=(255, 255, 255), font=FS)
        b = fit(fr(s, "J1", t, "J1d"), 1000, 520); x0 = 24 + a.width + 24; im.paste(b, (x0, 76)); d.text((x0 + 6, 76 + b.height + 4), "JOGADOR 2 deitado (escolhe e salta por toque)", fill=(255, 255, 255), font=FS)
        tx, ty = x0, 76 + b.height + 50
    else:
        a = fit(fr(s, "J0", t), 470, 990); b = fit(fr(s, "J1", t), 470, 990)
        im.paste(a, (24, 76)); im.paste(b, (24 + a.width + 24, 76))
        d.text((30, 76 + a.height - 34), "JOGADOR 1 (alvo)", fill=(255, 255, 255), font=FS)
        d.text((24 + a.width + 30, 76 + b.height - 34), "JOGADOR 2 (escolhe e salta)", fill=(255, 255, 255), font=FS)
        tx, ty = 24 + a.width + 24 + b.width + 40, 100
    texto(d, tx, ty, linhas)
    y = H - 60 - 46 * len(eventos)
    for te, txt, cor in eventos:
        if t >= te: d.rounded_rectangle((tx, y, tx + 760, y + 40), 10, fill=cor); d.text((tx + 14, y + 4), txt, fill=(0, 0, 0), font=FS)
        y += 46
    d.text((W - 300, H - 30), "servidor %.2f" % (B + t), fill=(150, 150, 150), font=FS)
    return im
AMAR, VERDE, VERM, CINZA = (250, 225, 120), (140, 235, 140), (255, 140, 120), (205, 205, 205)
def caso(titulo, a, b, linhas, eventos, lentos=(), deitado=False, s="capM2"):
    t = a
    while t <= b: salvar(quadro(titulo + "   (tempo real)", t, linhas, eventos, deitado, s)); t += 1 / 15
    for c0, c1 in lentos:
        t = c0
        while t <= c1: salvar(quadro(titulo + "   (camera lenta x0,25)", t, linhas, eventos, deitado, s)); t += 0.25 / 15
INT = "! posicoes/camera do J2 por script; escolha e Salto = toque/tecla reais do J2"
ref = fit(Image.open(os.path.join(RAIZ, "REFERENCIAS/floresta-ancestral/lobo-ancestral/lobo-ancestral-referencia.png")).convert("RGB"), 520, 420)
capitulo("Abertura e antes x depois")
cartao("Lobo Ancestral - mira do Salto em alvos reais", [
    "ANTES: a trava (T) e o mouse so aceitavam a pasta de teste; no celular nao havia como escolher alvo.",
    "         O Salto no cavaleiro do lote anterior foi PEDIDO PELO SERVIDOR (proxima cena).",
    "DEPOIS: toque curto no corpo seleciona exatamente ele (contorno branco + nome);",
    "         PC: T = lobo montado, T de novo = cavaleiro, T de novo = destrava; mouse = o que esta sob ele.",
    "         Alvo que o servidor recusaria = contorno CINZA + motivo. O servidor decide tudo.",
    "! referencia visual (dir.) nao define hitbox nem regra de alvo"], 5.5, ref)
# antes: capW2 (outra sessao), mesmo layout
def caso_antes():
    global B
    b0 = B; B = 1796666000
    t = 747.4
    while t <= 750.2:
        salvar(quadro("ANTES - Salto no cavaleiro: pedido pelo servidor, sem toque", t, ["- o jogador nao conseguia escolher o cavaleiro", "! pedido feito pelo servidor em nome do J2"], [(749.37, "CAVALEIRO -13,2 (sem escolha do jogador)", AMAR)], s="capW2")); t += 1 / 15
    B = b0
caso_antes()
capitulo("Escolha do alvo")
caso("DEPOIS - toque no LOBO montado", 144.4, 150.0, ["toque curto no corpo do lobo (tela do J2)", "+ 'selecionou Lobo_Ancestral por toque'", "+ Salto pelo botao: acerta o LOBO 400 -> 386,8", "+ cavaleiro 100", INT],
     [(145.26, "selecionado: Lobo_Ancestral (toque)", AMAR), (147.26, "toque no botao Salto", AMAR), (148.73, "LOBO -13,2", VERDE)], [(144.9, 145.7), (148.2, 149.2)])
caso("DEPOIS - toque no CAVALEIRO montado", 161.8, 167.0, ["toque curto no corpo do cavaleiro", "+ 'selecionou Player1 por toque'", "+ Salto: acerta o CAVALEIRO 100 -> 87,8", "+ lobo 400", INT],
     [(162.59, "selecionado: Player1 (toque)", AMAR), (164.56, "toque no botao Salto", AMAR), (166.02, "CAVALEIRO -13,2", VERDE)], [(162.2, 163.0), (165.5, 166.5)])
caso("DEPOIS - PC: T, T, T e depois T + Z", 216.8, 224.8, ["+ T = Lobo_Ancestral (lobo montado primeiro)", "+ T de novo = Player1 (cavaleiro dele)", "+ T de novo = destrava", "+ T + Z: Salto acerta o LOBO 400 -> 386,8", "! teclas enviadas pelo Studio (entrada de teclado real)"],
     [(217.54, "T: Lobo_Ancestral", AMAR), (218.81, "T: Player1 (cavaleiro)", AMAR), (220.14, "T: destravou", CINZA), (221.47, "T: Lobo_Ancestral", AMAR), (223.97, "LOBO -13,2", VERDE)])
capitulo("Acerto em alvos reais")
caso("DEPOIS - criatura real sem dono (lobo do kit, sem IA)", 293.0, 297.8, ["+ toque seleciona Lobo_Selvagem_Parado", "+ Salto acerta: 400 -> 386,8 (PvE)", "! criatura criada pelo gancho de teste do kit (sem IA)", "! o lobo selvagem com IA se mexia e atacava: nao serviu"],
     [(293.74, "selecionado: lobo sem dono (toque)", AMAR), (295.43, "toque no botao Salto", AMAR), (296.90, "CRIATURA -13,2", VERDE)], [(296.4, 297.3)])
caso("DEPOIS - Jogador 1 A PE", 344.6, 349.2, ["+ toque seleciona Player1 (a pe)", "+ Salto acerta o jogador: 100 -> 87,8", INT],
     [(345.20, "selecionado: Player1 (toque)", AMAR), (346.90, "toque no botao Salto", AMAR), (348.37, "JOGADOR -13,2", VERDE)], [(347.9, 348.8)])
caso("DEPOIS - DEITADO: lobo e depois cavaleiro", 454.6, 472.0, ["Jogador 2 deitado (733x391)", "+ toque no lobo -> Salto acerta o LOBO (400 -> 386,8)", "+ toque no cavaleiro -> Salto acerta o CAVALEIRO (100 -> 87,8)", INT],
     [(455.16, "selecionado: Lobo_Ancestral", AMAR), (458.33, "LOBO -13,2", VERDE), (468.10, "selecionado: Player1", AMAR), (471.26, "CAVALEIRO -13,2", VERDE)], [(457.8, 458.8), (470.8, 471.7)], deitado=True)
capitulo("Recusas verdadeiras")
caso("DEPOIS - parede entre os lobos", 176.8, 182.6, ["alvo escolhido antes da parede aparecer", "+ contorno CINZA 'sem visao' antes do toque", "+ servidor recusa: 'sem linha de visao'", "lobo 400 / cavaleiro 100", "! parede de TESTE criada por script"],
     [(177.48, "selecionado: Lobo_Ancestral", AMAR), (179.0, "parede aparece -> cinza 'sem visao'", CINZA), (181.54, "RECUSA: sem linha de visao", VERM)])
caso("DEPOIS - zona segura e PvP desligado", 186.6, 194.4, ["+ zona segura: cinza 'zona segura'; recusa 'alvo protegido (zona segura)'", "+ PvP off: cinza 'PvP desligado'; recusa 'alvo protegido (PvP desligado)'", "lobo 400 / cavaleiro 100", "! zona e PvP alternados por script"],
     [(188.71, "RECUSA: zona segura", VERM), (193.30, "RECUSA: PvP desligado", VERM)])
capitulo("Regressao")
caso("DEPOIS - toque no vazio limpa; Salto sem alvo; outras acoes", 201.2, 206.0, ["+ toque no ceu: 'destravou: toque no vazio'", "+ Salto sem alvo: salto de mobilidade (30 studs), como antes", "+ Mordida, Garra, Uivo e Investida por toque: aceitas (registro)", "+ 60 fps com alvo travado; atualizacao ~0,01 ms, 5x/s"],
     [(201.87, "destravou (toque no vazio)", CINZA), (204.84, "salto de mobilidade pousou", VERDE)])
capitulo("Fim")
cartao("Fim do lote", ["Arquivo alterado: LoboKit_Cliente.luau (so cliente do Lobo); servidor intacto.",
     "Nao testado: celular fisico, servidor publicado, mouse passando sobre o alvo (so T e toque).",
     "! captura ~7 quadros/s por janela; horarios dos registros do cliente/servidor (+-0,2 s)",
     "Place NAO salvo; nada commitado."], 4)
saida = os.path.join(OUT, "Lobo_mira_alvos_reais.mp4")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "15", "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "22", "-threads", "2", saida], check=True)
json.dump(caps, open(os.path.join(OUT, "Lobo_mira_alvos_capitulos.json"), "w", encoding="utf-8"), ensure_ascii=False)
print("quadros", k[0], "seg", k[0] / 15); print("|".join("%g:%s" % c for c in caps)); shutil.rmtree(tmp)
