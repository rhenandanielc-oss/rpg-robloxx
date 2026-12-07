# Video do lote CORRETIVO "PvP montado" (itens 2 e 4), 07/12/2026. Uso: python video_pvp_corretivo.py PASTA_CAPTURAS PASTA_SAIDA RAIZ_REPO
# capW1 = ANTES (codigo r2), capW2 = DEPOIS (r3). J0 = Jogador 1 (montado/alvo), J1 = Jogador 2 (atacante, toque real).
# Horarios = registro LoboBtnLog do cliente do J2 (hora do servidor) + log do servidor (deslocamento medido por pedido).
import os, sys, subprocess, shutil, json
from PIL import Image, ImageDraw, ImageFont
CAP, OUT, RAIZ = sys.argv[1], sys.argv[2], sys.argv[3]
W, H = 1920, 1080
FT = ImageFont.truetype("arialbd.ttf", 40); F = ImageFont.truetype("arial.ttf", 30); FB = ImageFont.truetype("arialbd.ttf", 34); FS = ImageFont.truetype("arial.ttf", 24)
def Q(p): return sorted((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p) if f.endswith(".jpg"))
R = {(s, j): Q(os.path.join(CAP, s, j)) for s in ("capW1", "capW2") for j in ("J0", "J1")}
CROP = {"J0": (197, 130, 353, 452), "J1": (197, 100, 353, 418)}
B = 1796666000
def fr(s, j, t):
    x = min(R[(s, j)], key=lambda a: abs(a[0] - (B + t))); return Image.open(x[1]).convert("RGB").crop(CROP[j])
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
tmp = os.path.join(OUT, "_q_corr"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]
caps = []
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=88); k[0] += 1
def capitulo(nome): caps.append((round(k[0] / 15, 1), nome))
def texto(d, x, y, linhas, larg=900):
    for l in linhas:
        av = l.startswith("!"); ok = l.startswith("+"); mau = l.startswith("-")
        cor = (255, 190, 120) if av else (140, 235, 140) if ok else (255, 130, 120) if mau else (235, 235, 235)
        d.text((x, y), l.lstrip("!+- "), fill=cor, font=FS if av else F); y += 32 if av else 42
def cartao(t1, linhas, seg=3.0, img=None):
    c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
    d.text((80, 80), t1, fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 58)); texto(d, 80, 180, linhas)
    if img: c.paste(img, (W - img.width - 60, H - img.height - 40))
    salvar(c, int(seg * 15))
def quadro(titulo, s, t, linhas, marca):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W, 64), fill=(32, 60, 36)); d.text((24, 12), titulo, fill=(255, 235, 120), font=FT)
    a = fit(fr(s, "J0", t), 470, 990); b = fit(fr(s, "J1", t), 470, 990)
    im.paste(a, (24, 76)); im.paste(b, (24 + a.width + 24, 76))
    d.text((30, 76 + a.height - 34), "JOGADOR 1 (montado, alvo)", fill=(255, 255, 255), font=FS)
    d.text((24 + a.width + 30, 76 + b.height - 34), "JOGADOR 2 (ataca por toque)", fill=(255, 255, 255), font=FS)
    x = 24 + a.width + 24 + b.width + 40
    texto(d, x, 100, linhas)
    if marca: d.rounded_rectangle((x, H - 200, x + 560, H - 120), 14, fill=marca[1]); d.text((x + 20, H - 185), marca[0], fill=(0, 0, 0), font=FB)
    return im
def caso(titulo, s, tp, th, linhas, resultado, cor):
    # tempo real de tp-1,0 a th+1,5; depois camera lenta (x0,25) de th-0,6 a th+0,6
    t = tp - 1.0
    while t <= th + 1.5:
        salvar(quadro(titulo + "   (tempo real)", s, t, linhas, (resultado, cor) if t >= th else ("toque no botao" if t >= tp else None, (240, 220, 120)) if t >= tp else None)); t += 1 / 15
    t = th - 0.6
    while t <= th + 0.6:
        salvar(quadro(titulo + "   (camera lenta x0,25)", s, t, linhas, (resultado, cor) if t >= th else None)); t += 0.25 / 15
VERDE, VERM, CINZA = (140, 235, 140), (255, 140, 120), (200, 200, 200)
INT = "! posicoes e camera do J2 por script; o golpe e o toque real do J2"
ref = fit(Image.open(os.path.join(RAIZ, "REFERENCIAS/floresta-ancestral/lobo-ancestral/lobo-ancestral-referencia.png")).convert("RGB"), 520, 440)
lobo = fit(fr("capW2", "J1", 703.0), 220, 440)
cmp_img = Image.new("RGB", (ref.width + lobo.width + 20, max(ref.height, lobo.height)), (14, 26, 16)); cmp_img.paste(ref, (0, 0)); cmp_img.paste(lobo, (ref.width + 20, 0))
capitulo("Abertura")
cartao("Lobo Ancestral - PvP montado: lote corretivo (itens 2 e 4)", [
    "Regra aprovada: golpe acerta o LOBO montado se ele estiver ao alcance do mesmo golpe;",
    "se o cavaleiro e tocado e o lobo esta FORA do alcance, o cavaleiro pode levar o dano.",
    "Correcao r3: a Investida so ignora o cavaleiro enquanto a corrida ainda alcanca o lobo dele.",
    "Itens 1 e 3 (aprovados) nao mudaram. Servidor local + 2 jogadores (emulador iPhone 16).",
    "! referencia (esq.) x Lobo no jogo (dir.): a referencia e visual, nao regra de hitbox"], 5, cmp_img)
capitulo("Item 2 - Investida: raspao (antes x depois)")
caso("ANTES (r2) - raspao: lobo fora do alcance", "capW1", 577.73, 578.40,
     ["Corrida paralela ao lado esquerdo do lobo", "boca passa a ~0,7-0,9 do cavaleiro; lobo a ~1,7 (limite 1,0)",
      "- r2 ignorava todo cavaleiro montado:", "- a corrida PASSOU sem acertar ninguem", "lobo 400 / cavaleiro 100", INT], "NENHUM ACERTO (defeito)", VERM)
caso("DEPOIS (r3) - raspao: lobo fora do alcance", "capW2", 693.34, 693.98,
     ["Mesma corrida (lateral 2,8 studs)", "+ cavaleiro tocado (0,97); lobo fora do alcance (1,62)", "+ golpe no CAVALEIRO: 100 -> 89; lobo 400",
      "registro: 'lobo montado fora do alcance -> golpe no cavaleiro'", INT], "CAVALEIRO -12", VERDE)
capitulo("Item 2 - Investida: lobo ao alcance (antes x depois)")
caso("ANTES (r2) - flanco esquerdo: lobo ao alcance", "capW1", 590.59, 590.92,
     ["Investida pelo flanco a 9,5 studs", "+ acertou o LOBO: 400 -> 388; cavaleiro 100", INT], "LOBO -12", VERDE)
caso("DEPOIS (r3) - flanco esquerdo: lobo ao alcance", "capW2", 704.07, 704.41,
     ["Mesma Investida pelo flanco", "+ continua acertando o LOBO: 400 -> 388", "+ cavaleiro 100 (prioridade do lobo preservada)", INT], "LOBO -12", VERDE)
capitulo("Item 4 - Protecao, obstaculo e PvP desligado")
caso("DEPOIS - zona segura de teste (alvo protegido)", "capW2", 709.54, 709.86,
     ["Zona segura de TESTE cobrindo lobo e cavaleiro", "+ corrida para encostada no cavaleiro, SEM dano", "lobo 400 / cavaleiro 100", "! zona criada so na sessao de teste", INT], "PROTEGIDO, SEM DANO", CINZA)
caso("DEPOIS - parede no caminho (obstaculo)", "capW2", 719.41, 719.64,
     ["Parede de TESTE entre os lobos", "+ 'investida parou em obstaculo: TESTE_Parede'", "lobo 400 / cavaleiro 100", INT], "OBSTACULO, SEM DANO", CINZA)
caso("DEPOIS - PvP desligado", "capW2", 724.87, 725.19,
     ["PvPAtivo = falso", "+ corrida para encostada no cavaleiro (protegido)", "lobo 400 / cavaleiro 100", INT], "PvP OFF, SEM DANO", CINZA)
capitulo("Item 4 - Regressao e repeticao")
caso("DEPOIS - raspao repetido (2a vez)", "capW2", 735.27, 735.91,
     ["+ de novo: cavaleiro tocado (0,97), lobo fora -> cavaleiro 100 -> 89", INT], "CAVALEIRO -12", VERDE)
caso("DEPOIS - Mordida pelo flanco (regressao)", "capW2", 740.21, 740.69,
     ["+ Mordida acerta o LOBO (400 -> 390); cavaleiro 100", INT], "LOBO -10", VERDE)
caso("DEPOIS - Garra pelo flanco (regressao)", "capW2", 743.74, 744.26,
     ["+ Garra acerta o LOBO (400 -> 391,2); cavaleiro 100", INT], "LOBO -8,8", VERDE)
caso("DEPOIS - Salto travado no cavaleiro", "capW2", 747.91, 749.37,
     ["! PEDIDO PELO SERVIDOR em nome do J2 (sem toque):", "! o cliente so trava alvos da pasta de teste", "+ acerta o CAVALEIRO: 100 -> 87,8; lobo 400; segue montado"], "CAVALEIRO -13,2", VERDE)
capitulo("Fim")
cartao("Fim do lote corretivo", ["Arquivo alterado: LoboKit_Servidor.luau (so codigo do Lobo).",
      "Nao testado: celular fisico, servidor publicado, Salto no cavaleiro por entrada real.",
      "! horarios: registro do cliente do J2 + log do servidor (+-0,2 s); captura ~7 quadros/s por janela",
      "Place NAO salvo; nada commitado."], 4)
saida = os.path.join(OUT, "Lobo_pvp_corretivo_itens2e4.mp4")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "15", "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p",
                "-crf", "22", "-threads", "2", saida], check=True)
json.dump(caps, open(os.path.join(OUT, "Lobo_pvp_corretivo_capitulos.json"), "w", encoding="utf-8"), ensure_ascii=False)
print("quadros", k[0], "seg", k[0] / 15, saida); print("|".join("%g:%s" % c for c in caps)); shutil.rmtree(tmp)
