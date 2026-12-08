# Video do corretivo dos itens 1 e 2 do lote "mira circular" do Lobo Ancestral (07/12/2026).
# Uso: python video_mira_corretivo.py PASTA_SCRATCH PASTA_SAIDA RAIZ_REPO
# Fontes (todas quadros reais, sem interpolacao): capV/parteA2, capV/parteB, capV/regr = video_capture do cliente do
# Jogador 2 (608x272, 15 quadros/s medidos no pts.json); capC1/J1 = captura do lote anterior (antes).
import os, sys, subprocess, shutil
from PIL import Image, ImageDraw, ImageFont
SC, OUT, RAIZ = sys.argv[1], sys.argv[2], sys.argv[3]
W, H, FPS = 1920, 1080, 15
FT = ImageFont.truetype("arialbd.ttf", 38); F = ImageFont.truetype("arial.ttf", 25); FB = ImageFont.truetype("arialbd.ttf", 30)
FS = ImageFont.truetype("arial.ttf", 22); FM = ImageFont.truetype("consola.ttf", 21)
def quadros(d): p = os.path.join(SC, "capV", d, "q"); return [os.path.join(p, f) for f in sorted(os.listdir(p))]
Q = {d: quadros(d) for d in ("parteA2", "parteB", "regr")}
def qd(d, t): l = Q[d]; return Image.open(l[max(0, min(len(l) - 1, int(round(t * FPS))))]).convert("RGB")
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
ref = Image.open(os.path.join(RAIZ, "REFERENCIAS/floresta-ancestral/lobo-ancestral/lobo-ancestral-referencia.png")).convert("RGB")
REF = fit(ref, 560, 330)
tmp = os.path.join(OUT, "_q_corr"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]; caps = []
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=88); k[0] += 1
def capitulo(nome): caps.append((round(k[0] / FPS, 1), nome))
def texto(d, x, y, linhas, larg=None):
    for l in linhas:
        av = l.startswith("!"); ok = l.startswith("+"); mau = l.startswith("-"); mono = l.startswith("#")
        cor = (255, 190, 120) if av else (140, 235, 140) if ok else (255, 130, 120) if mau else (170, 210, 255) if mono else (235, 235, 235)
        d.text((x, y), l.lstrip("!+-# "), fill=cor, font=FM if mono else FS if av else F); y += 28 if (av or mono) else 36
    return y
def base(titulo):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W, 60), fill=(32, 60, 36)); d.text((24, 10), titulo, fill=(255, 235, 120), font=FT)
    im.paste(REF, (W - REF.width - 24, H - REF.height - 40)); d.text((W - REF.width - 24, H - 36), "referencia (visual, nao regra)", fill=(150, 150, 150), font=FS)
    return im, d
def cena(titulo, d_, a, b, linhas, eventos, lenta=None):
    def um(t, rot):
        im, d = base(titulo + rot)
        g = fit(qd(d_, t), 1216, 544); im.paste(g, (24, 76))
        d.text((30, 76 + g.height + 4), "cliente do JOGADOR 2 (camera lateral fixa por script) - quadro real %.2f s" % t, fill=(200, 200, 200), font=FS)
        d.rectangle((24, 660, 1250, H - 24), outline=(90, 110, 90)); d.text((36, 668), "Servidor (log do LoboKit_Servidor):", fill=(255, 235, 120), font=FB)
        texto(d, 36, 710, eventos)
        texto(d, 1280, 90, linhas)
        return im
    t = a
    while t <= b + 1e-6: salvar(um(t, "")); t += 1 / FPS
    if lenta:   # mesmos quadros reais, cada um repetido 4x (camera lenta x0,25, sem quadro inventado)
        t = lenta[0]
        while t <= lenta[1] + 1e-6: salvar(um(t, "   (lenta x0,25, quadros reais)"), 4); t += 1 / FPS
INT = "! cena e camera por script; golpe = toque real"
# ---------- abertura
capitulo("Abertura")
im, d = base("Lobo Ancestral - corretivo da mira circular (itens 1 e 2)")
y = texto(d, 60, 100, ["1 - Texto acima do alvo: o nome padrao do Roblox do personagem SELECIONADO some so na tela de quem mira",
                       "2 - Virada da Mordida/Garra: ate 45 graus em 0,15 s, vista de lado, com os eventos do servidor",
                       "3 - Regressao: toque e T (lobo/cavaleiro), anel no peito, parede, nome volta ao destravar",
                       "",
                       "! Captura: 15 quadros/s REAIS (pts.json) no cliente do J2, 608x272 (ampliado 2x).",
                       "! A gravacao anterior a 54 quadros/s foi sobrescrita pela ferramenta (guarda so a ultima);",
                       "! regravei a 15 quadros/s: o Studio ficou limitado a 15 mesmo com a janela na frente.",
                       "! A virada de 0,15 s aparece em ~2-3 quadros; o servidor registra 9-10 passos (60 por segundo)."])
salvar(im, FPS * 7)
# ---------- item 1
capitulo("Texto acima do alvo")
antes = Image.open(os.path.join(SC, "antes_nome.jpg")).crop((632, 0, 948, 644))
dep = fit(qd("regr", 13.0).crop((150, 0, 450, 200)), 480, 320); dep_l = fit(qd("regr", 7.0).crop((150, 0, 450, 200)), 480, 320)
im, d = base("1 - Texto acima do alvo: antes x depois")
im.paste(fit(antes, 360, 740), (24, 110)); d.text((24, 72), "ANTES (lote anterior)", fill=(255, 235, 120), font=FB)
d.text((24, 860), "cavaleiro selecionado:", fill=(235, 235, 235), font=FS); d.text((24, 886), "anel + nome 'Player1' em cima", fill=(255, 130, 120), font=FS)
d.text((420, 72), "DEPOIS: lobo selecionado", fill=(255, 235, 120), font=FB); im.paste(dep_l, (420, 110))
d.text((420, 450), "DEPOIS: cavaleiro selecionado", fill=(255, 235, 120), font=FB); im.paste(dep, (420, 488))
texto(d, 930, 90, ["Leitura no cliente do J2 (Humanoid de Player1):",
                    "# lobo selecionado       -> DisplayDistanceType Viewer",
                    "# cavaleiro (toque)      -> None  (nome some)",
                    "# T: destrava            -> Viewer (nome volta)",
                    "# T: lobo                -> Viewer",
                    "# T: cavaleiro           -> None",
                    "# parede (sem visao)     -> None, anel some",
                    "# toque no vazio         -> Viewer",
                    "# cliente do J1 no mesmo momento -> Viewer",
                    "+ so a tela de quem mira muda; os outros nomes ficam",
                    "",
                    "! LIMITE: nesta camera nova o nome do Roblox nao",
                    "! aparece nem com o LOBO selecionado (quando deveria",
                    "! aparecer). Provavel ocultacao pelo pelo do lobo do J2",
                    "! (NameOcclusion) ou tamanho do texto em 608x272.",
                    "! O video NAO prova o item 1 sozinho: a prova e a leitura",
                    "! acima. Falta recaptura em resolucao cheia."])
salvar(im, FPS * 12)
# ---------- item 2
capitulo("Virada da Mordida/Garra")
A2, BB = 1517.41, 1485.15   # tempo do video = tempo do servidor - deslocamento (casado pelo movimento)
cena("2a - Mordida SEM alvo", "parteA2", 3.6, 7.0,
     ["+ toque no vazio: destrava (anel no chao)", "+ Mordida sai para a FRENTE", "+ nenhuma virada", INT],
     ["# 1522,34 Mordida pedida sem alvo travado: sem virada", "# 1522,83 contato: Lobo_Ancestral a 1,19 do focinho (limite 1,0)", "# resultado: sem alvo, dano 0"], lenta=(4.8, 6.0))
cena("2b - Mordida com alvo a 35 graus", "parteA2", 10.8, 14.0,
     ["+ toque no lobo montado (anel peito)", "+ Mordida: o corpo todo vira 35 graus", "+ depois morde (contato real decide)", INT],
     ["# 1529,87 direcao pedida -35 graus (limite 45)", "# 1530,01 aplicada -35,0 em 0,135 s, 9 quadros do servidor:",
      "#   -3,7 -7,7 -11,7 -15,7 -19,4 -23,4 -27,4 -31,1 -35,0", "# 1530,36 contato: cavaleiro tocado 0,11 -> golpe no LOBO montado 0,21",
      "# corpo atingido: Lobo_Ancestral   dano 10,0 (400 -> 390)"], lenta=(12.2, 13.3))
cena("2c - Garra a 7 studs: vira e erra", "parteA2", 16.8, 19.9,
     ["+ alvo travado: Garra vira 35 graus", "+ a pata nao alcanca -> erra", "+ mirar nao garante acerto", INT],
     ["# 1535,60 direcao pedida -35 graus", "# 1535,74 aplicada -35,0 em 0,134 s, 9 quadros:", "#   -4,0 -7,9 -11,7 -15,6 -19,6 -23,3 -27,3 -31,3 -35,0",
      "# 1536,12 contato: Lobo_Ancestral a 1,10 da pata (limite 1,0)", "# resultado: sem alvo, dano 0"], lenta=(18.0, 19.2))
cena("2d - Garra a 5,5 studs: vira e acerta", "parteB", 1.3, 4.6,
     ["+ mesma virada de 35 graus", "+ agora a pata encosta -> acerta", INT],
     ["# 1487,88 direcao pedida -35 graus", "# 1488,01 aplicada -35,0 em 0,134 s, 9 quadros:", "#   -4,2 -8,2 -11,9 -15,6 -19,6 -23,3 -27,5 -31,3 -35,0",
      "# 1488,38 contato 0,58 (limite 1,0)", "# corpo atingido: Lobo_Ancestral   dano 8,0 (400 -> 392)"], lenta=(2.5, 3.6))
cena("2e - Golpe montado (J1 morde o lobo do J2)", "parteB", 11.3, 14.8,
     ["+ J1 MONTADO toca o lobo do J2", "+ toque real no cliente do J1", "+ o lobo montado vira com o cavaleiro", "+ pedido 46 graus -> limitado a 45", "! visto pela camera do J2"],
     ["# 1497,88 BOTE montado: Mordida em Lobo_J2; direcao pedida 46 -> 45 graus", "# 1498,01 aplicada 45,0 em 0,133 s, 9 quadros:",
      "#   5,1 9,9 15,2 20,3 25,4 30,3 35,4 40,5 45,0", "# 1498,36 contato -0,88 (limite 1,0)", "# corpo atingido: Lobo_J2   dano 10,0 (400 -> 390)"], lenta=(12.6, 13.7))
# ---------- regressao
capitulo("Regressao")
R = [(0.0, 2.4, ["estado inicial -> toque no vazio: limpa, anel pequeno no chao"]),
     (2.4, 11.8, ["+ toque no LOBO: anel no peito do lobo", "# nome do cavaleiro: Viewer (fica)"]),
     (11.8, 13.9, ["+ toque no CAVALEIRO: anel no tronco", "# nome do cavaleiro: None (so nesta tela)"]),
     (13.9, 18.6, ["+ T (PC): cavaleiro -> destrava", "# nome volta: Viewer", "! (o painel do PC aparece)"]),
     (18.6, 22.6, ["+ T: lobo"]), (22.6, 26.8, ["+ T: cavaleiro", "# None"]),
     (26.8, 30.0, ["+ parede de TESTE: o anel some", "+ (nao revela o alvo)", "# motivo 'sem visao'", "# nome segue oculto"])]
t = 0.0
while t < 29.9:
    lin = next(l for a, b, l in R if a <= t < b)
    im, d = base("3 - Regressao (toque, T, anel no peito, parede)")
    g = fit(qd("regr", t), 1216, 544); im.paste(g, (24, 76)); d.text((30, 624), "cliente do JOGADOR 2 - quadro real %.2f s" % t, fill=(200, 200, 200), font=FS)
    texto(d, 1280, 90, lin + ["", "! cena/camera/parede por script;", "! toques e T reais"])
    texto(d, 36, 680, ["Fora do video (a ferramenta corta em 30 s; o trecho seguinte saiu em branco):",
                       "# zona segura com o cavaleiro selecionado -> anel tracejado (lido: 'zona segura', tracejado=true)",
                       "# zona removida + toque no vazio -> anel some, nome volta: Viewer"])
    salvar(im); t += 1 / FPS
# ---------- fim
capitulo("Fim")
im, d = base("Fim do corretivo")
texto(d, 60, 100, ["Arquivos alterados: LoboKit_Cliente.luau (nome oculto do alvo) e LoboKit_Servidor.luau",
                   "(so o registro da virada por quadro; regra de 45 graus/0,15 s, dano, alcance e energia iguais).",
                   "",
                   "! Captura: 15 quadros/s reais, 608x272; a virada aparece em 2-3 quadros.",
                   "! Item 1 sem prova visual do nome nesta camera (so leitura do cliente).",
                   "! A internet caiu as 18:01 e o Studio fechou o place (Team Create) as 18:02;",
                   "! copia de recuperacao com os scripts atuais guardada. Place NAO salvo; nada commitado.",
                   "! Nao testado: celular fisico, servidor publicado."])
salvar(im, FPS * 6)
saida = os.path.join(OUT, "Lobo_mira_corretivo_itens1e2.mp4")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", str(FPS), "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "22", "-threads", "2", saida], check=True)
print("quadros", k[0], "seg", k[0] / FPS); print("|".join("%g:%s" % c for c in caps)); shutil.rmtree(tmp)
