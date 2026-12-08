# Video do 2o corretivo dos itens 1 e 2 do lote "mira circular" do Lobo Ancestral (07/12/2026, apos a queda de rede).
# Uso: python video_mira_corretivo2.py PASTA_SCRATCH PASTA_SAIDA RAIZ_REPO
# Fontes (todas quadros reais, sem interpolacao):
#   capN1/capN2/capN3/capR: PrintWindow das janelas dos clientes (J0 = Jogador 2, quem mira; J1 = Jogador 3, observador), ~10 Hz
#   item2/<cena>/q: video_capture do cliente do Jogador 2 (608x272, 15 quadros/s medidos no pts.json)
import os, sys, subprocess, shutil, json
from PIL import Image, ImageDraw, ImageFont
SC, OUT, RAIZ = sys.argv[1], sys.argv[2], sys.argv[3]
W, H, FPS = 1920, 1080, 15
FT = ImageFont.truetype("arialbd.ttf", 38); F = ImageFont.truetype("arial.ttf", 25); FB = ImageFont.truetype("arialbd.ttf", 30)
FS = ImageFont.truetype("arial.ttf", 22); FM = ImageFont.truetype("consola.ttf", 20); FG = ImageFont.truetype("arialbd.ttf", 34)
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
ref = Image.open(os.path.join(RAIZ, "REFERENCIAS/floresta-ancestral/lobo-ancestral/lobo-ancestral-referencia.png")).convert("RGB")
REF = fit(ref, 420, 250)
tmp = os.path.join(OUT, "_q_corr2"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]; caps = []
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=88); k[0] += 1
def capitulo(nome): caps.append((round(k[0] / FPS, 1), nome))
def texto(d, x, y, linhas):
    for l in linhas:
        av = l.startswith("!"); ok = l.startswith("+"); mau = l.startswith("-"); mono = l.startswith("#")
        cor = (255, 190, 120) if av else (140, 235, 140) if ok else (255, 130, 120) if mau else (170, 210, 255) if mono else (235, 235, 235)
        d.text((x, y), l.lstrip("!+-# "), fill=cor, font=FM if mono else FS if av else F); y += 27 if (av or mono) else 35
    return y
def base(titulo, comref=True):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W, 60), fill=(32, 60, 36)); d.text((24, 10), titulo, fill=(255, 235, 120), font=FT)
    if comref:
        im.paste(REF, (W - REF.width - 24, H - REF.height - 40)); d.text((W - REF.width - 24, H - 36), "referencia (visual, nao regra)", fill=(150, 150, 150), font=FS)
    return im, d
# ---------------- quadros PrintWindow por tempo (unix s)
def lista(c, J):
    p = os.path.join(SC, c, J); return sorted(((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p)))
def perto(l, t):
    lo, hi = 0, len(l) - 1
    while lo < hi:
        m = (lo + hi) // 2
        if l[m][0] < t: lo = m + 1
        else: hi = m
    if lo > 0 and abs(l[lo - 1][0] - t) < abs(l[lo][0] - t): lo -= 1
    return l[lo]
def estado(evs, t):
    s = evs[0][1]
    for te, e in evs:
        if te <= t: s = e
    return s
def take_nome(titulo, c, t0, t1, evs, nota, vel=2.0, dois=True):
    L0 = lista(c, "J0"); L1 = lista(c, "J1") if dois else None
    t = t0
    while t <= t1:
        im, d = base(titulo + "   (x%.0f)" % vel, comref=False)
        tt, f0 = perto(L0, t); q0 = fit(Image.open(f0).convert("RGB"), 940, 449); im.paste(q0, (14, 120))
        d.text((20, 78), "Jogador 2 (QUEM MIRA) - quadro real", fill=(255, 235, 120), font=FB)
        if dois:
            _, f1 = perto(L1, t); q1 = fit(Image.open(f1).convert("RGB"), 940, 449); im.paste(q1, (966, 120))
            d.text((972, 78), "Jogador 3 (observador) - quadro real", fill=(255, 235, 120), font=FB)
        sel, nome2 = estado(evs, t)
        d.rectangle((14, 590, W - 14, 690), fill=(30, 34, 30))
        d.text((30, 600), "tempo %.1f s   |   alvo do Jogador 2: %s" % (t - t0, sel), fill=(235, 235, 235), font=FG)
        cor = (140, 235, 140) if nome2.startswith("visivel") else (255, 160, 120)
        d.text((30, 645), "nome 'Player1' na tela do J2: " + nome2 + ("   |   na tela do J3: sempre visivel" if dois else ""), fill=cor, font=FB)
        texto(d, 30, 715, nota)
        salvar(im); t += vel / FPS
# ---------------- abertura / recuperacao
capitulo("Recuperacao")
im, d = base("Lobo Ancestral - 2o corretivo da mira (itens 1 e 2) - Recuperacao")
texto(d, 50, 90, [
    "Queda de rede fechou o Team Create sem salvar. Estado registrado antes de testar:",
    "# ORIGINAL  AutoSaves/73543092389791_AutoRecovery_0.rbxl (18:02, 621.619 bytes, SHA-256 c0090dab...93f6) - intacto",
    "# COPIA     studio/recuperacao/Testes-loboancestral_TRABALHO_2026-12-07.rbxl (mesmo SHA-256; fora do git)",
    "# REMOTO    place 73543092389791, versao 216 (autosave do Team Create) - aberto so para LER, fechado sem salvar",
    "",
    "Scripts do kit (hash do codigo) - iguais nos tres e no repositorio:",
    "# LoboKit_Cliente 756865602 | LoboKit_Servidor 640866739 | LoboMontaria_Cliente 217361201 | LoboMontaria 239258551",
    "",
    "+ COPIA: TESTE_Mira removido; unico script 'teste' restante = Teste_LoboSelvagem (cenario antigo da area)",
    "- REMOTO: TESTE_Mira continua ATIVO em ServerScriptService (sem autorizacao para mexer no remoto)",
    "- COPIA e REMOTO: nada salvo nem publicado; nenhum commit/push",
    "",
    "Testes deste video: copia local, Play com 3 jogadores (J1 alvo/cavaleiro, J2 mira, J3 observador).",
    "! Harness so em tempo de execucao (TESTE_Mira_PLAY injetado no servidor do Play): posicoes, cameras, cura, parede, zona.",
    "! Escolha de alvo e golpes = toque/tecla reais nos clientes. Codigo do kit NAO foi alterado nesta rodada."])
salvar(im, FPS * 12)
# ---------------- item 1
capitulo("Nome antes/selecionado/restaurado")
antes = Image.open(os.path.join(SC, "antes_nome.jpg")).crop((632, 0, 948, 644))
im, d = base("1 - Nome acima do alvo: ANTES (lote anterior)")
im.paste(fit(antes, 420, 860), (60, 90))
texto(d, 560, 120, ["ANTES: cavaleiro selecionado = anel + nome 'Player1' em cima.",
                    "", "Pedido: o nome padrao do Roblox do personagem SELECIONADO some so na",
                    "tela de quem mira; volta ao trocar, perder ou limpar o alvo; os outros",
                    "jogadores continuam vendo o nome.", "",
                    "A seguir: tomadas continuas, J2 e J3 lado a lado (x2 = metade dos quadros,",
                    "sem quadro inventado): MONTADO (toque, limpar, troca, T) e A PE (toque, limpar, T)."])
salvar(im, FPS * 6)
V, E = "visivel", "ESCONDIDO"
B1 = 1796679000
take_nome("1a - MONTADO: toque no cavaleiro e toque no vazio", "capN1", B1 + 332.0, B1 + 348.5,
          [(0, ("nenhum", V)), (B1 + 337.7, ("Player1 (cavaleiro) por toque", E)), (B1 + 344.9, ("nenhum (toque no vazio)", V))],
          ["! tempos do registro LoboMiraLog do cliente do J2 (+-0,1 s)"])
take_nome("1b - MONTADO: troca lobo <-> cavaleiro e T", "capN2", B1 + 517.6, B1 + 541.5,
          [(0, ("Lobo_Ancestral por toque", V)), (B1 + 522.78, ("Player1 por toque", E)), (B1 + 527.31, ("Lobo_Ancestral (troca)", V)),
           (B1 + 531.84, ("Player1 por toque", E)), (B1 + 535.84, ("nenhum (T destrava)", V))],
          ["# LoboMiraLog J2: 522.78 Player1 | 527.31 Lobo_Ancestral | 531.84 Player1 | 535.84 destravou: T | nome no fim = Viewer"])
take_nome("1c - MONTADO: ciclo do T (lobo -> cavaleiro -> destrava) e limpar", "capN1", B1 + 374.0, B1 + 391.5,
          [(0, ("Player1 por toque", E)), (B1 + 376.0, ("nenhum (T destrava)", V)), (B1 + 379.1, ("Lobo_Ancestral por T", V)),
           (B1 + 382.2, ("Player1 por T (cavaleiro)", E)), (B1 + 389.5, ("nenhum (toque no vazio)", V))],
          ["! tempos do registro LoboMiraLog do cliente do J2 (+-0,1 s)"])
B2 = 1796680000
take_nome("1d - A PE: toque, limpar e T", "capN3", B2 + 51.0, B2 + 92.0,
          [(0, ("Player1 por T (anterior)", E)), (B2 + 53.09, ("nenhum (toque no vazio)", V)), (B2 + 58.62, ("Player1 por toque", E)),
           (B2 + 64.15, ("nenhum (toque no vazio)", V)), (B2 + 69.69, ("Player1 por toque", E)), (B2 + 78.55, ("nenhum (T destrava)", V)),
           (B2 + 83.69, ("Player1 por T", E)), (B2 + 88.82, ("nenhum (T destrava)", V))],
          ["# LoboMiraLog J2: 53.09 vazio | 58.62 Player1 | 64.15 vazio | 69.69 Player1 | 78.55 T destrava | 83.69 Player1 por T | 88.82 T destrava",
           "! o toque no vazio abriu a caixa de chat do Roblox no emulador (toque processado tambem pelo jogo; ver relatorio)",
           "+ 'Player3' continua visivel na tela do J2 o tempo todo (os outros nomes ficam)"])
# folha de prova a pe (zoom)
z = Image.open(os.path.join(SC, "zoom_ape_p2.jpg")).convert("RGB")
im, d = base("1d - A PE: ampliacao da tela do J2 (quadros reais)")
im.paste(fit(z, 1860, 420), (30, 100))
texto(d, 40, 560, ["Linha de cima: 51 s (selecionado, anel no peito, SEM nome) | 56 s (limpo, nome) | 61 s (selecionado, sem nome) | 67 s (limpo, nome)",
                   "Linha de baixo: 72 s (selecionado) | 81 s (T destravou, nome) | 86 s (T selecionou, sem nome) | 91 s (T destravou, nome)",
                   "+ o anel no peito e o unico indicador sobre o corpo selecionado",
                   "# leitura auxiliar no J2: DisplayDistanceType None so com Player1 selecionado; Viewer depois; J3 sempre Viewer"])
salvar(im, FPS * 7)
# ---------------- item 2
capitulo("Virada da Mordida/Garra")
I2 = os.path.join(SC, "item2")
def qlist(c): p = os.path.join(I2, c, "q"); return [os.path.join(p, f) for f in sorted(os.listdir(p))]
def cena2(titulo, c, a, b, faixa, linhas, eventos):
    Q = qlist(c)
    def painel(i, extra=""):
        im, d = base(titulo + extra)
        g = fit(Image.open(Q[i]).convert("RGB"), 1216, 544); im.paste(g, (24, 76))
        d.text((30, 76 + g.height + 4), "cliente do J2, camera lateral fixa por script - quadro real n.%d (15/s reais, pts.json)" % i, fill=(200, 200, 200), font=FS)
        d.rectangle((24, 660, 1250, H - 24), outline=(90, 110, 90)); d.text((36, 668), "Servidor (log do LoboKit_Servidor):", fill=(255, 235, 120), font=FB)
        texto(d, 36, 708, eventos); texto(d, 1280, 90, linhas)
        return im
    for i in range(a, b + 1): salvar(painel(i))
    # tira estatica com os quadros reais da virada (nenhum repetido como movimento)
    im, d = base(titulo + "  - quadros reais da virada lado a lado")
    n = faixa[1] - faixa[0] + 1; cols = 4; ww, hh = 456, 204
    for kk, i in enumerate(range(faixa[0], faixa[1] + 1)):
        q = fit(Image.open(Q[i]).convert("RGB"), ww, hh); x, y = 24 + (kk % cols) * (ww + 8), 80 + (kk // cols) * (hh + 30)
        im.paste(q, (x, y)); d.text((x, y + hh + 2), "quadro %d (+%.3f s)" % (i, (i - faixa[0]) / FPS), fill=(220, 220, 220), font=FS)
    texto(d, 24, 80 + ((n + cols - 1) // cols) * (hh + 30) + 10, eventos[:2] + ["! imagem parada para leitura; nao e camera lenta nem prova de fluidez"])
    salvar(im, FPS * 5)
INT = "! cena e camera por script; selecao e golpe = toque/tecla reais"
cena2("2a - Mordida SEM alvo", "s1_semalvo", 125, 160, (132, 139),
      ["+ toque no vazio: sem alvo (anel no chao)", "+ Mordida sai para a FRENTE", "+ nenhuma virada (servidor nao registra virada)", INT],
      ["# 1138.15 Mordida: pedido do jogador -> executada", "# 1138.63 Mordida sem alvo (Lobo_Ancestral a 7,11 do focinho; limite 1,0)", "# dano: nenhum"])
cena2("2b - Mordida mirando a 35 graus", "s2_mordida35", 170, 200, (176, 187),
      ["Lobo do J2 a 8 studs, virado 35 graus", "+ virou 35 graus em 0,156 s", "+ contato real da boca decide o corpo:",
       "  encostou no cavaleiro (0,24) e o lobo dele", "  ficou fora do alcance (1,25) -> dano no", "  cavaleiro (regra do raspao ja aprovada)",
       "! contorno verde = Marca da Presa (so ao dono)", INT],
      ["# 1104.07 Mordida virando para Lobo_Ancestral: -35 graus (pedido -35)",
       "# 1104.22 virada aplicada -35,0 em 0,156 s, 9 quadros do servidor:",
       "#   -4,2 -7,9 -11,7 -15,6 -19,6 -23,3 -27,3 -31,0 -35,0",
       "# 1104.55 HITBOX cavaleiro Player1 tocado (0,24); lobo fora (1,25; limite 1,0)",
       "# 1104.55 Mordida acertou Player1: 10,0 -> aplicado 10,0"])
cena2("2c - Garra que VIRA mas ERRA por alcance", "s3_garra_erra", 130, 160, (136, 147),
      ["Lobo do J2 a 7 studs, virado 30 graus", "+ virou 30 graus em 0,149 s", "+ pata nao encostou: sem dano", "+ mirar nao garante acerto", INT],
      ["# 1168.41 Garra virando para Lobo_Ancestral: -30 graus (pedido -30)",
       "# 1168.56 virada aplicada -30,0 em 0,149 s, 10 quadros do servidor:",
       "#   -3,8 -6,6 -10,1 -13,5 -16,9 -20,1 -23,2 -26,6 -30,0 -30,0",
       "# 1168.93 Garra sem alvo (Lobo_Ancestral a 1,47 do golpe da pata; limite 1,0)", "# dano: nenhum"])
cena2("2d - Garra que ACERTA por contato", "s4_garra_acerta", 116, 146, (122, 133),
      ["Lobo do J2 a 5,5 studs, virado 30 graus", "+ virou 30 graus em 0,134 s", "+ contato 0,48 -> 8 de dano no lobo", "  (vida 400 -> 392)", INT],
      ["# 1199.03 Garra virando para Lobo_Ancestral: -30 graus (pedido -30)",
       "# 1199.16 virada aplicada -30,0 em 0,134 s, 9 quadros do servidor:",
       "#   -3,2 -6,6 -10,0 -13,4 -16,6 -20,0 -23,4 -26,6 -30,0",
       "# 1199.53 HITBOX Garra contato 0,48 (limite 1,0)",
       "# 1199.53 Garra acertou Lobo_Ancestral: 8,0 -> aplicado 8,0 (+ lento 0,8 s)"])
cena2("2e - Golpe MONTADO: pedido 46 graus, aplicado 45", "s5_montado45", 122, 152, (128, 139),
      ["J1 montado mira o lobo do J2 (toque real no", "cliente do J1) e aperta V", "+ pedido 46 graus -> virou 45 (limite)",
       "+ 0,134 s; contato -0,91 -> 10 de dano", "  (vida do lobo do J2 400 -> 390)", "! o lobo do J2 fica na frente nesta camera", INT],
      ["# 1240.84 BOTE montado: Mordida em Lobo_J2",
       "# 1240.84 Mordida virando para Lobo_J2: -45 graus (pedido -46)",
       "# 1240.98 virada aplicada -45,0 em 0,134 s, 9 quadros: -4,8 -9,9 -15,0 -19,8 -24,9 -30,0 -34,8 -39,9 -45,0",
       "# 1241.33 HITBOX Mordida contato -0,91 (limite 1,0)",
       "# 1241.33 Mordida acertou Lobo_J2: 10,0 -> aplicado 10,0"])
im, d = base("2 - Limite de fluidez")
texto(d, 50, 100, ["- O cliente observado ficou em 15 quadros/s reais (pts.json: 1 quadro a cada ~0,067 s), mesmo com a janela",
                   "- do J2 na frente (render 5,9 ms por quadro: o limite e do Studio com 3 jogadores, nao do PC).",
                   "- A virada de 0,13-0,16 s aparece em 2-3 quadros reais; o servidor aplica 9-10 passos (~60/s).",
                   "- Portanto a SUAVIDADE VISUAL da virada continua SEM COMPROVACAO neste video.",
                   "+ Comprovado: angulo, tempo, passos, contato, corpo atingido e dano (registros do servidor).",
                   "+ Quadros tirados direto do arquivo gravado; nenhum repetido ou interpolado pela montagem.",
                   "! Conferencia automatica: 1 par de quadros seguidos iguais nas janelas de 2b e 2e (do proprio Studio)."])
salvar(im, FPS * 7)
# ---------------- regressao
capitulo("Regressao")
take_nome("3 - Regressao: anel no peito, troca, parede, protegido", "capR", B2 + 434.5, B2 + 460.5,
          [(0, ("Lobo_Ancestral (anel no peito)", V)), (B2 + 437.62, ("Lobo_Ancestral por toque", V)), (B2 + 442.16, ("Player1 por toque (troca)", E)),
           (B2 + 446.0, ("Lobo_Ancestral + PAREDE no meio: anel some", V)), (B2 + 450.0, ("Lobo_Ancestral (parede removida)", V)),
           (B2 + 454.0, ("Lobo_Ancestral em ZONA PROTEGIDA: tracejado", V)), (B2 + 458.0, ("Lobo_Ancestral (zona removida)", V))],
          ["! parede e zona por script; selecao por toque real", "! nesta camera (atras do lobo do J2) o nome nao aparece por ocultacao do pelo; item 1 = tomadas acima"],
          dois=False)
zr = Image.open(os.path.join(SC, "zoom_regr.jpg")).convert("RGB")
im, d = base("3 - Regressao: ampliacao (quadros reais)")
im.paste(fit(zr, 1600, 400), (40, 100))
texto(d, 40, 540, ["anel no peito do lobo | protegido = anel tracejado | troca para o cavaleiro = anel nele | parede = sem anel"])
salvar(im, FPS * 5)
# ---------------- referencia
capitulo("Referencia")
im, d = base("Postura do lobo x referencia", comref=False)
im.paste(fit(ref, 900, 640), (24, 90)); d.text((24, 740), "referencia oficial", fill=(200, 200, 200), font=FB)
lado = Image.open(qlist("s4_garra_acerta")[110]).convert("RGB"); im.paste(fit(lado, 960, 430), (950, 90))
d.text((950, 530), "jogo (cliente do J2, quadro real, de lado)", fill=(200, 200, 200), font=FB)
texto(d, 950, 590, ["+ mesma silhueta: cabeca alta, juba volumosa, cauda longa e baixa",
                    "+ pelagem escura com marrom/creme como na referencia",
                    "! no jogo o pelo em cartoes fica mais espetado e escuro;",
                    "! comparacao visual, nao de hitbox"])
salvar(im, FPS * 6)
# ---------------- montagem
nome = os.path.join(OUT, "Lobo_mira_corretivo2_itens1e2.mp4")
subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-framerate", str(FPS), "-i", os.path.join(tmp, "q%05d.jpg"),
                "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "22", "-preset", "veryfast", "-threads", "2", nome], check=True)
shutil.rmtree(tmp, ignore_errors=True)
json.dump(caps, open(os.path.join(OUT, "capitulos_corretivo2.json"), "w"))
print(nome, round(k[0] / FPS, 1), "s", caps)
