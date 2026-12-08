# Video do lote "jogador a pe junto ao lobo" do Lobo Ancestral (08/12/2026).
# Uso: python video_ape_junto_lobo.py PASTA_SCRATCH PASTA_SAIDA RAIZ_REPO
# Fontes (todas quadros reais, sem interpolacao): PrintWindow das janelas dos clientes do Play de 2 jogadores (~10 quadros/s).
#   J0 = cliente do Jogador 2 (Player2, observador/quem mira); J1 = cliente do Jogador 1 (Player1, dono do Lobo_Ancestral).
#   ANTES: capP1 (seguir natural) e capP2 (toques no flanco). DEPOIS: capD1, capD2, capD3, capD5, capD7, capD8 (retrato, so J0).
import os, sys, subprocess, shutil, json
from PIL import Image, ImageDraw, ImageFont
SC, OUT, RAIZ = sys.argv[1], sys.argv[2], sys.argv[3]
W, H, FPS = 1920, 1080, 15
FT = ImageFont.truetype("arialbd.ttf", 38); F = ImageFont.truetype("arial.ttf", 25); FB = ImageFont.truetype("arialbd.ttf", 30)
FS = ImageFont.truetype("arial.ttf", 22); FM = ImageFont.truetype("consola.ttf", 20); FG = ImageFont.truetype("arialbd.ttf", 34)
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
ref = Image.open(os.path.join(RAIZ, "REFERENCIAS/floresta-ancestral/lobo-ancestral/lobo-ancestral-referencia.png")).convert("RGB")
tmp = os.path.join(OUT, "_q_ape"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]; caps = []
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=88); k[0] += 1
def capitulo(nome): caps.append((round(k[0] / FPS, 1), nome))
def texto(d, x, y, linhas):
    for l in linhas:
        av = l.startswith("!"); ok = l.startswith("+"); mau = l.startswith("-"); mono = l.startswith("#")
        cor = (255, 190, 120) if av else (140, 235, 140) if ok else (255, 130, 120) if mau else (170, 210, 255) if mono else (235, 235, 235)
        d.text((x, y), l.lstrip("!+-# "), fill=cor, font=FM if mono else FS if av else F); y += 27 if (av or mono) else 35
    return y
def base(titulo):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W, 60), fill=(32, 60, 36)); d.text((24, 10), titulo, fill=(255, 235, 120), font=FT)
    return im, d
def lista(p):
    p = os.path.join(SC, p); return sorted(((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p) if f.endswith(".jpg")))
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
def take(titulo, paineis, t0, t1, evs, nota, vel=1.0, crop=None):
    """paineis = [(pasta, rotulo)]; 1 ou 2 paineis lado a lado; evs = [(t, texto_estado)]"""
    Ls = [lista(p) for p, _ in paineis]
    t = t0
    while t <= t1:
        im, d = base(titulo + ("   (x%.1f)" % vel if vel != 1 else ""))
        if len(paineis) == 2:
            for i, ((p, rot), L) in enumerate(zip(paineis, Ls)):
                q = fit(Image.open(perto(L, t)[1]).convert("RGB"), 940, 449); im.paste(q, (14 + i * 952, 120))
                d.text((20 + i * 952, 78), rot, fill=(255, 235, 120), font=FB)
            y0 = 590
        else:
            q = Image.open(perto(Ls[0], t)[1]).convert("RGB")
            if crop: q = q.crop(crop)
            q = fit(q, 1100, 860) if crop else fit(q, 1300, 620); im.paste(q, (14, 120)); d.text((20, 78), paineis[0][1], fill=(255, 235, 120), font=FB)
            y0 = 120 + q.height + 10 if not crop else None
        if y0:
            d.rectangle((14, y0, W - 14, y0 + 100), fill=(30, 34, 30))
            d.text((30, y0 + 10), "tempo %.1f s   |   %s" % (t - t0, estado(evs, t)), fill=(235, 235, 235), font=FG)
            texto(d, 30, y0 + 120, nota)
        else:
            x = 1140; d.rectangle((x, 120, W - 14, 330), fill=(30, 34, 30))
            d.text((x + 16, 130), "tempo %.1f s" % (t - t0), fill=(235, 235, 235), font=FG)
            d.text((x + 16, 180), estado(evs, t), fill=(235, 235, 235), font=FB)
            texto(d, x + 16, 360, nota)
        salvar(im); t += vel / FPS
def lado(titulo, a, b, ra, rb, linhas, seg=6):
    im, d = base(titulo)
    qa = fit(Image.open(a).convert("RGB"), 940, 449); qb = fit(Image.open(b).convert("RGB"), 940, 449)
    im.paste(qa, (14, 120)); im.paste(qb, (966, 120))
    d.text((20, 78), ra, fill=(255, 160, 120), font=FB); d.text((972, 78), rb, fill=(140, 235, 140), font=FB)
    texto(d, 30, 600, linhas); salvar(im, FPS * seg)
ANTES, DEP = 1796761000, 1796762000
# ============================================================ Problema
capitulo("Problema")
im, d = base("Lobo Ancestral - jogador a pe junto ao lobo - 1. Problema")
texto(d, 50, 90, [
    "Pedido: o jogador a pe ao lado do proprio lobo ficava com o nome escondido para os outros e o toque nele pegava o lobo.",
    "Medido com 2 clientes (raios do cliente do observador ate a cabeca/tronco do Player1, 24 angulos em volta, a 12 studs):",
    "# seguir natural (ANTES)      cabeca: LOW 16 / Player1 8       tronco: Player1 11 / LOW 12 / SELA 1",
    "# flanco (lado do lobo)       cabeca: LOW 2 / Player1 22       tronco: Player1 19 / LOW 2 / SELA 3",
    "# grade de pontos da tela no flanco: 1189 pontos do Player1 -> toque pega Player1 708, LOW 453 (perna coberta de verdade), SELA 28",
    "",
    "Causa 1 (principal): o lobo do dono parava com o CENTRO a 6 studs do dono, mas o focinho fica 7,02 a frente do centro.",
    "   -> a cabeca do lobo ficava POR CIMA do jogador (sobreposicao real): nome oculto pelo corpo do lobo e toque no lobo.",
    "Causa 2: a sela invisivel (Lobo_Ancestral_Sela, transparencia 1) respondia a raios: toque no braco do jogador = lobo.",
    "Nao era a causa: colisao fisica (o corpo do lobo ja tem CanCollide falso) nem o formato da caixa de consulta (justa).",
    "! Limite: a caixa de consulta do lobo e a pose de repouso (nao acompanha a animacao); deitado/cabeca virada pode diferir.",
    "! Antes e depois: copia local do place, Play com 2 jogadores; cenas e cameras por script; toques e teclas reais."])
salvar(im, FPS * 13)
take("ANTES - o lobo segue o dono e para EM CIMA dele (depois o dono se afasta)",
     [("capP1/J0", "Player2 (observador) - quadro real"), ("capP1/J1", "Player1 (dono) - quadro real")],
     ANTES + 941.0, ANTES + 954.8,
     [(0, "lobo parado depois de seguir: cabeca do lobo sobre o Player1 -> nome 'Player1' some para o Player2"),
      (ANTES + 948.0, "Player1 afastado 12 studs do centro do lobo -> nome volta")],
     ["! posicoes por script; o lobo seguiu sozinho (regra do kit)"])
take("ANTES - toques reais do Player2 no Player1 ao lado do lobo",
     [("capP2/J0", "Player2 (quem toca) - quadro real"), ("capP2/J1", "Player1 - quadro real")],
     ANTES + 1009.0, ANTES + 1023.0,
     [(0, "nenhum alvo"), (ANTES + 1012.12, "toque no BRACO do Player1 -> raio pega Lobo_Ancestral_Sela (invisivel) -> selecionou o LOBO"),
      (ANTES + 1016.65, "toque no vazio -> destravou"), (ANTES + 1020.17, "toque no TRONCO -> selecionou Player1")],
     ["# registro LoboMiraLog do cliente do Player2 + raio do toque (TouchTapInWorld)"])
# ============================================================ Correcao
capitulo("Correção")
im, d = base("2. Correção (só no Lobo, 2 mudanças pequenas no LoboKit_Servidor + 1 número na config)")
texto(d, 50, 90, [
    "1) O lobo do dono segue/para pela FOLGA entre o FOCINHO e o dono (antes: centro a 9/6 studs).",
    "# folga = distancia(centro do lobo, dono) - frente(L)      frente(L) = ponta da frente das partes visiveis = 7,02 (medida uma vez por lobo)",
    "# segue se folga > 5,5 ; continuando, para com folga 2,5  (mesma diferenca de 3 entre seguir e parar; corrida > 25 igual)",
    "# config: Movimento.folgaSeguir = 5.5, folgaParar = 2.5  [PROVISORIO]   (distSeguir/distParar ficam so como registro)",
    "",
    "2) Partes INVISIVEIS do lobo (transparencia >= 0,99, sem colisao, exceto a RootPart) deixam de responder a raios.",
    "# hoje so a Lobo_Ancestral_Sela (o Assento_Sela ja era assim). A caixa da sela fica DENTRO da caixa do corpo do lobo:",
    "# LOW x -1,85..1,85 y 0..8,49 z -7,02..6,37  |  Sela x -1,56..1,56 y 3,08..6,56 z -2,24..1,80",
    "",
    "Nao mudou: silhueta, rig, clipes, montaria, regra do nome (escondido so para quem mira), mira, combate, IA, colisao fisica.",
    "Medido DEPOIS (mesmos 24 angulos, cliente do observador):",
    "+ seguir natural: lobo parou com folga 2,50 (centro a 9,52); cabeca: Player1 22 / LOW 2 ; tronco: Player1 22 / LOW 2 (antes 8 e 11)",
    "+ flanco: cabeca Player1 21 / LOW 3 ; tronco Player1 21 / LOW 3 (R25: 18/6) ; SELA 0 (antes 3)",
    "! os 2-3 LOW restantes = raios vindos de tras do lobo: o corpo cobre o jogador de verdade (correto)",
    "! custo: frente(L) 0,126 ms uma vez por lobo; depois 0,00004 ms por chamada (cache)."])
salvar(im, FPS * 16)
pa = lambda pasta, t: perto(lista(pasta), t)[1]
lado("Mesmo enquadramento: lobo parado depois de seguir (Player2 observa)",
     pa("capP1/J0", ANTES + 945.0), pa("capD1/J0", DEP + 346.0), "ANTES: nome do Player1 escondido (cabeca do lobo por cima)",
     "DEPOIS: lobo para 2,5 a frente; nome 'Player1' visivel",
     ["! mesma receita de cena e camera nos dois Plays; o fundo muda porque o lobo andou um pouco diferente"])
lado("Mesmo enquadramento: toque no braco do Player1 no flanco do lobo",
     pa("capP2/J0", ANTES + 1014.0), pa("capD3/J0", DEP + 413.0), "ANTES: toque no braco -> LOBO (anel no lobo)",
     "DEPOIS: toque no braco -> Player1 (anel no peito, nome so some p/ quem mira)",
     ["# mesmo ponto da tela (334,203): ANTES raio -> Lobo_Ancestral_Sela ; DEPOIS raio -> Player1.LeftUpperArm",
      "! neste Play aparece a barra do topo do Roblox no emulador (diferenca do Play, nao do kit)"])
# ============================================================ Selecao nos dois clientes
capitulo("Seleção nos dois clientes")
take("DEPOIS - o lobo segue o dono e para A FRENTE dele (depois o dono se afasta)",
     [("capD1/J0", "Player2 (observador) - quadro real"), ("capD1/J1", "Player1 (dono) - quadro real")],
     DEP + 344.0, DEP + 357.0,
     [(0, "lobo parado depois de seguir: focinho 2,5 a frente do Player1 -> nome 'Player1' visivel para o Player2"),
      (DEP + 350.05, "Player1 afastado -> nome continua visivel")],
     ["! posicoes por script; o lobo seguiu sozinho; nenhum alvo selecionado pelo Player2"])
take("DEPOIS - toques reais do Player2 no Player1 (celular deitado)",
     [("capD3/J0", "Player2 (quem toca) - quadro real"), ("capD3/J1", "Player1 - quadro real")],
     DEP + 409.0, DEP + 426.0,
     [(0, "nenhum alvo (nome 'Player1' visivel)"), (DEP + 411.55, "toque no BRACO -> Player1.LeftUpperArm -> selecionou Player1 (nome some so p/ o Player2)"),
      (DEP + 416.08, "toque no vazio -> destravou (nome volta)"), (DEP + 419.61, "toque no TRONCO -> selecionou Player1"),
      (DEP + 424.15, "toque no vazio -> destravou")],
     ["# registro LoboMiraLog do Player2: 411.55 Player1 | 416.08 vazio | 419.61 Player1 | 424.15 vazio"])
take("DEPOIS - toque no CORPO do lobo continua selecionando o lobo",
     [("capD2/J0", "Player2 (quem toca) - quadro real"), ("capD2/J1", "Player1 - quadro real")],
     DEP + 382.0, DEP + 398.0,
     [(0, "nenhum alvo"), (DEP + 384.48, "toque no dorso do lobo -> Lobo_Ancestral_LOW -> selecionou o LOBO"),
      (DEP + 389.02, "toque no vazio -> destravou"), (DEP + 392.55, "toque no dorso do lobo -> selecionou o LOBO"),
      (DEP + 397.08, "toque no vazio -> destravou")],
     ["! estes toques cairam 58 px abaixo do braco (barra do topo) e acertaram o corpo do lobo: prova de 'toque no lobo = lobo'"])
take("DEPOIS - celular EM PE (retrato): braco do Player1 e corpo do lobo",
     [("capD8", "Player2 em retrato (iPhone 16) - quadro real")], DEP + 960.0, DEP + 977.5,
     [(0, "nenhum alvo"), (DEP + 963.59, "toque no braco -> Player1"), (DEP + 968.13, "vazio -> destravou"),
      (DEP + 971.66, "toque no corpo do lobo -> Lobo_Ancestral"), (DEP + 976.19, "vazio -> destravou")],
     ["# toques: 110,382 -> Player1.LeftUpperArm", "# 40,382 -> Lobo_Ancestral_LOW", "! giro do emulador pela barra da janela", "  do cliente (sem tirar o foco)"],
     crop=(390, 0, 710, 640))
take("DEPOIS - Player1 no PC: lobo montado com cavaleiro (tecla T)",
     [("capD7/J1", "Player1 (PC, tecla T) - quadro real")], DEP + 860.0, DEP + 869.0,
     [(0, "nenhum alvo"), (DEP + 862.12, "T -> selecionou Lobo_J2 (lobo montado primeiro)"),
      (DEP + 864.79, "T -> selecionou Player2 (cavaleiro do lobo travado)"), (DEP + 867.39, "T -> destravou")],
     ["! Player2 montado no Lobo_J2 pelo proprio modulo de montaria (K.montar) por script"])
take("DEPOIS - Player1: toques no cavaleiro e no lobo montado",
     [("capD5/J1", "Player1 - quadro real")], DEP + 752.0, DEP + 764.0,
     [(0, "nenhum alvo"), (DEP + 754.59, "toque no cavaleiro -> Player2 (nome some so p/ o Player1)"),
      (DEP + 758.66, "toque no lobo montado -> Lobo_J2"), (DEP + 762.73, "toque no vazio -> destravou")],
     ["# 353,156 -> Player2.LeftUpperArm | 300,211 -> Lobo_J2.Lobo_Ancestral_LOW | 600,100 -> nada"])
# ============================================================ Regressoes
capitulo("Regressões")
take("Regressao - parede: toque nao atravessa; T atras da parede sem anel",
     [("capD7/J1", "Player1 - quadro real")], DEP + 876.5, DEP + 889.0,
     [(0, "Player2 desmontado (K.desmontar) atras de uma parede de teste"), (DEP + 879.5, "(~) toque sobre o Player2 -> raio pega a PAREDE -> nada selecionado"),
      (DEP + 884.72, "T -> Player2 travado, anel NAO aparece atras da parede (como no lote da mira)"), (DEP + 887.39, "T -> destravou")],
     ["# toque 354,103 -> Workspace.TESTE_Parede", "! parede e descer por script"])
im, d = base("Regressões - números (servidor do Play, gancho de teste do proprio kit: mesmas validacoes)")
texto(d, 50, 90, [
    "+ Mordida por contato no Player2 a pe (PvP ligado): 10,0 (config 10)   | Garra: 8,0 (config 8), contato 0,74 (limite 1,0)",
    "+ PvP desligado: Mordida 0   | zona segura (tag ZonaSegura): Mordida 0",
    "+ Salto Predatorio no Player2: acertou 13,2 = 12 x1,10 (presa marcada)",
    "+ Lobo montado x cavaleiro: Mordida pedida no cavaleiro -> acertou o LOBO montado (10; vida 390 -> 380), cavaleiro 0 (prioridade do lobo)",
    "+ Mordida no Lobo_J2 a pe: 10 (vida 400 -> 390), reacao e controle normais",
    "! fora de alcance continua errando (ex.: Player2 a 1,19 do focinho, limite 1,0 -> 'sem alvo')",
    "",
    "Movimento curto do dono (lobo parado na folga 2,5):",
    "# dono anda 2,0 -> lobo fica parado (folga 4,49 < 5,5)",
    "# dono anda mais 2,9 -> lobo anda 4,93 e para com folga 2,46 | dono anda 4 -> lobo 3,98, folga 2,48 | dono anda 8 -> lobo 8,01, folga 2,48",
    "+ chao: pivo do lobo em 0,00 em todas as paradas (mesma altura de antes)",
    "+ montar/descer pelo modulo de montaria: 'montado' -> 'livre'; seguir desligado enquanto montado (regra ja existente)",
    "+ colisao fisica: nenhuma propriedade CanCollide mudou (LOW, Sela, Assento e RootPart ja eram CanCollide falso)",
    "+ raios da IA/montaria: so a sela invisivel saiu das consultas; caixa da sela fica dentro da do corpo (consultas por caixa iguais)",
    "+ custo: frente(L) 0,126 ms uma vez por lobo; o laco de seguir faz a mesma conta de antes",
    "",
    "! Erro no log do servidor ao iniciar o Play: 'LoboKit_Servidor:1811 attempt to index nil with modelo' do Teste_LoboSelvagem",
    "! (gancho de teste chamado antes do lobo registrar); ele tenta de novo e cria o lobo. Linha nao mexida neste lote (pre-existente).",
    "! NAO testado: celular fisico, servidor publicado, 3 jogadores (o 'observador' aqui e o proprio Player2)."])
salvar(im, FPS * 16)
# ============================================================ Referencia
im, d = base("Lobo x referencia (visual, nao hitbox)")
im.paste(fit(ref, 900, 640), (24, 90)); d.text((24, 740), "referencia oficial", fill=(200, 200, 200), font=FB)
q = Image.open(pa("capD1/J0", DEP + 346.0)).convert("RGB"); im.paste(fit(q, 960, 460), (950, 90))
d.text((950, 560), "jogo depois da correcao (cliente do Player2, quadro real)", fill=(200, 200, 200), font=FB)
texto(d, 950, 610, ["+ silhueta, juba volumosa, cauda longa e cores iguais as de antes:",
                    "+ a correcao nao toca malha, rig nem clipes",
                    "+ o jogador fica a frente do focinho, nao dentro da cabeca"])
salvar(im, FPS * 6)
nome = os.path.join(OUT, "Lobo_ape_junto_lobo.mp4")
subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-framerate", str(FPS), "-i", os.path.join(tmp, "q%05d.jpg"),
                "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "22", "-preset", "veryfast", "-threads", "2", nome], check=True)
shutil.rmtree(tmp, ignore_errors=True)
json.dump(caps, open(os.path.join(OUT, "capitulos_ape_junto_lobo.json"), "w", encoding="utf-8"), ensure_ascii=False)
print(nome, round(k[0] / FPS, 1), "s", caps)
