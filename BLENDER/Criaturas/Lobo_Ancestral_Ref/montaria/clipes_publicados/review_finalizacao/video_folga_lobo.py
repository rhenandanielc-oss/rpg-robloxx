# Video do corretivo "distancia de seguir/parar" do lote "jogador a pe junto ao lobo" do Lobo Ancestral (08/12/2026).
# Uso: python video_folga_lobo.py PASTA_SCRATCH PASTA_SAIDA RAIZ_REPO
# Fontes (quadros reais, sem interpolacao): PrintWindow das janelas dos 2 clientes do Play (~10 quadros/s).
#   J0 = cliente do Player2 (observador, camera lateral); J1 = cliente do Player1 (dono, camera de cima: cima da tela = frente do lobo).
#   ANTES (codigo "radial - frente"): capF1 (contorno com teclas reais), capF2 (afastar-se na frente/direita/esquerda/tras).
#   DEPOIS (folga ate a pegada do lobo): capG1 (contorno), capG2 (mesmas 4 cenas), capG4 (paisagem: toques/T/parede), capG5 (retrato: toques, montar/descer, Mordida).
import os, sys, subprocess, shutil, json
from PIL import Image, ImageDraw, ImageFont
SC, OUT, RAIZ = sys.argv[1], sys.argv[2], sys.argv[3]
W, H, FPS = 1920, 1080, 15
FT = ImageFont.truetype("arialbd.ttf", 36); F = ImageFont.truetype("arial.ttf", 25); FB = ImageFont.truetype("arialbd.ttf", 26)
FS = ImageFont.truetype("arial.ttf", 22); FM = ImageFont.truetype("consola.ttf", 20); FG = ImageFont.truetype("arialbd.ttf", 30)
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
ref = Image.open(os.path.join(RAIZ, "REFERENCIAS/floresta-ancestral/lobo-ancestral/lobo-ancestral-referencia.png")).convert("RGB")
tmp = os.path.join(OUT, "_q_folga"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]; caps = []
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=88); k[0] += 1
def capitulo(nome): caps.append((round(k[0] / FPS, 1), nome))
def texto(d, x, y, linhas):
    for l in linhas:
        av = l.startswith("!"); ok = l.startswith("+"); mau = l.startswith("-"); mono = l.startswith("#")
        cor = (255, 190, 120) if av else (140, 235, 140) if ok else (255, 130, 120) if mau else (170, 210, 255) if mono else (235, 235, 235)
        d.text((x, y), l.lstrip("!+-# "), fill=cor, font=FM if mono else FS if av else F); y += 27 if (av or mono) else 34
    return y
def base(titulo):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W, 58), fill=(32, 60, 36)); d.text((24, 10), titulo, fill=(255, 235, 120), font=FT)
    return im, d
_cache = {}
def lista(p):
    if p not in _cache:
        q = os.path.join(SC, p); _cache[p] = sorted(((int(f[:-4]) / 1000, os.path.join(q, f)) for f in os.listdir(q) if f.endswith(".jpg")))
    return _cache[p]
def perto(l, t):
    lo, hi = 0, len(l) - 1
    while lo < hi:
        m = (lo + hi) // 2
        if l[m][0] < t: lo = m + 1
        else: hi = m
    if lo > 0 and abs(l[lo - 1][0] - t) < abs(l[lo][0] - t): lo -= 1
    return l[lo][1]
def estado(evs, t):
    s = evs[0][1]
    for te, e in evs:
        if te <= t: s = e
    return s
def take(titulo, grupos, dur, nota, vel=1.0, alt=800):
    """grupos = [(rotulo_grupo, cor, t0, [(pasta, rotulo_painel)], evs)]; evs = [(segundos desde t0, texto)].
    Todos os paineis lado a lado, mesma altura; abaixo de cada grupo o estado no instante."""
    n = sum(len(g[3]) for g in grupos); gap = 12
    larg = (W - 28 - gap * (n - 1)) // n
    s = 0.0
    while s <= dur:
        im, d = base(titulo + ("   (x%.1f)" % vel if vel != 1 else ""))
        x = 14
        for rot, cor, t0, paineis, evs in grupos:
            gx = x
            for pasta, rp in paineis:
                q = fit(Image.open(perto(lista(pasta), t0 + s)).convert("RGB"), larg, alt)
                im.paste(q, (x + (larg - q.width) // 2, 112)); d.text((x + 4, 84), rp, fill=(200, 200, 200), font=FS)
                x += larg + gap
            gw = x - gx - gap
            d.rectangle((gx, 112 + alt + 6, gx + gw, H - 8), fill=(30, 34, 30))
            d.text((gx + 10, 112 + alt + 12), "%s   t %.1f s" % (rot, s), fill=cor, font=FB)
            y = 112 + alt + 46
            for linha in estado(evs, s).split("\n"):
                d.text((gx + 10, y), linha, fill=(235, 235, 235), font=FS); y += 26
        if nota: d.text((W - 14 - d.textlength(nota, font=FS), 62), nota, fill=(255, 190, 120), font=FS)
        salvar(im); s += vel / FPS
A2, D2 = 1796765000, 1796766000
# ===================================================================== 1. Frente, flancos e tras ANTES
capitulo("Frente, flancos e trás antes")
im, d = base("Lobo Ancestral - distância de seguir/parar - 1. Frente, flancos e trás ANTES")
texto(d, 50, 90, [
    "Código anterior: folga = distância (centro do lobo -> dono) - 7,02 (ponta do focinho). Segue se folga > 5,5; para com 2,5.",
    "Isso só é o espaço real com o dono À FRENTE. Ao lado o corpo tem só 1,85 de meia largura; atrás a cauda vai até 6,37.",
    "",
    "Medido no Play com 2 jogadores (espaço real = raios do jogador até a malha do lobo, 72 direções x 5 alturas, menos 1,0 do tronco):",
    "# bateria parada (dono posto por script, 2,5 s)    espaço real 2 | 4 | 6 | 8",
    "# frente                                           fica | fica | SEGUE (para a 1,81) | SEGUE (para a 1,88)",
    "# direita / esquerda                               fica | fica | FICA (6,41)          | FICA (8,41)",
    "# trás                                             fica | fica | gira no lugar         | gira no lugar",
    "",
    "- Flancos: com o dono a 8,8 do corpo o lobo não se mexia (folga calculada 4,23 < 5,5).",
    "- Trás: seguia com espaço real menor que na frente (7,6 x 6,3) por causa da cauda.",
    "! Contorno com teclas reais: enquanto o dono corre em volta (~16 studs/s), o lobo anda a 3,02 e orbita a 14-20 do corpo.",
    "! Intervenção: cenas, câmeras e posições iniciais por script. Movimento do dono = teclas reais (W/A/S/D) no cliente do Player1.",
    "! Nos dois Plays a câmera de cima é igual (cima da tela = frente do lobo) e a lateral do observador também."])
salvar(im, FPS * 15)
CEN_A = [("frente", 649.02, "dono anda para a FRENTE (W)", [(0, "lobo parado; dono a 2,4 do focinho"), (3.4, "dono a 6,3 do focinho -> SEGUE"), (5.3, "para: focinho a 1,84 do dono")]),
         ("direita", 661.52, "dono anda para a DIREITA (D)", [(0, "dono a 2,4 do flanco direito"), (4.0, "dono a 8,8 do flanco -> NÃO SEGUE\n(folga calculada 4,2 < 5,5)")]),
         ("esquerda", 674.26, "dono anda para a ESQUERDA (A)", [(0, "dono a 2,4 do flanco esquerdo"), (4.3, "dono a 8,8 do flanco -> NÃO SEGUE\n(folga calculada 4,2 < 5,5)")]),
         ("trás", 687.27, "dono anda para TRÁS (S)", [(0, "dono a 2,3 da cauda"), (3.4, "dono a 7,6 da cauda -> gira no lugar"), (5.8, "anda em curva até o dono"), (10.8, "para: focinho a 1,90")])]
for nome, t0, tit, evs in CEN_A:
    take("ANTES - " + tit, [("ANTES", (255, 160, 120), A2 + t0, [("capF2/J1", "Player1 (dono), de cima"), ("capF2/J0", "Player2 (observador)")], evs)],
         12.0 if nome != "trás" else 13.0, "teclas reais no Player1", alt=800)
take("ANTES - contorno: dono anda em volta do lobo (teclas reais D, S, A, W, D)",
     [("ANTES", (255, 160, 120), A2 + 515.5, [("capF1/J1", "Player1 (dono), de cima"), ("capF1/J0", "Player2 (observador)")],
       [(0, "dono parado à frente"), (1.5, "dono contorna o lobo: o lobo anda só para a frente (curva de 30°/s)\ne orbita a 14-20 do corpo"), (19.0, "(~) dono parou; lobo para à frente a 2,15")])],
     24.0, "x1.5", vel=1.5)
# ===================================================================== 2. Folga corrigida
capitulo("Folga corrigida")
im, d = base("2. Folga corrigida: distância do dono até a PEGADA do lobo (só no Lobo)")
texto(d, 50, 90, [
    "Mudança (LoboKit_Servidor, laço de seguir do lobo do dono): folga = distância horizontal do dono até a caixa das partes VISÍVEIS",
    "do lobo no espaço do pivô (pegada), em vez de 'distância ao centro - 7,02'. Medida uma vez por lobo e guardada (L.caixa).",
    "# pegada medida no Studio: x -1,85..1,85 (lados)   z -7,02 (focinho) .. +6,37 (cauda)",
    "# folga = sqrt(dx² + dz²), dx/dz = quanto o dono está fora da caixa (0 dentro). Na frente é igual ao antes (focinho).",
    "# números mantidos: segue > 5,5 ; continuando, para com 2,5 [PROVISÓRIO]. Mesma histerese, velocidades, clipes, curva e giro.",
    "Por que 5,5 / 2,5 continuam: na frente a conta não mudou e as paradas medidas ficam a 1,8-1,9 de espaço real (sem tocar o",
    "jogador e sem cabeça por cima); agora os flancos e a traseira usam o mesmo critério.",
    "",
    "Bateria parada DEPOIS (mesmas posições):            espaço real 2 | 4 | 6 | 8",
    "# frente                                          fica | fica | segue, para a 1,81 | segue, para a 1,88",
    "# direita / esquerda                              fica | fica | segue, para a 2,33 / 1,85 | segue, para a 2,45",
    "# trás                                            fica | fica | gira+segue, para a 2,00 | gira+segue, para a 1,84",
    "+ nenhuma sobreposição (espaço real mínimo 1,80 em todos os testes depois)",
    "+ custo: caixa 0,13 ms uma vez por lobo; folga 0,0004 ms por chamada (vários lobos sem custo perceptível)",
    "! o lobo continua só andando para a frente em curva: do flanco ele faz um arco (~5,5 s, espaço sobe de 6,4 para 7,4) e chega",
    "! na frente/lado do dono; o contorno rápido do dono ainda deixa o lobo para trás (velocidade 3,02 preservada, pedido do lote)."])
salvar(im, FPS * 18)
CEN_D = [("frente", 242.73, 649.02), ("direita", 252.26, 661.52), ("esquerda", 263.47, 674.26), ("trás", 274.64, 687.27)]
EVD = {"frente": [(0, "dono a 2,4 do focinho"), (2.0, "dono a 6,7 -> SEGUE"), (4.3, "para: focinho a 1,80")],
       "direita": [(0, "dono a 2,4 do flanco direito"), (1.4, "dono a 7,2 do flanco -> SEGUE em arco"), (5.9, "para: 2,57 do dono (dono à frente-direita)")],
       "esquerda": [(0, "dono a 2,4 do flanco esquerdo"), (1.4, "dono a 7,2 do flanco -> SEGUE em arco"), (6.0, "para: 2,57 do dono (dono à frente-esquerda)")],
       "trás": [(0, "dono a 2,3 da cauda"), (1.7, "dono a 7,0 da cauda -> gira no lugar"), (4.0, "anda em curva até o dono"), (9.3, "para: focinho a 1,90")]}
for (nome, td, ta), (_, _, tit, eva) in zip(CEN_D, CEN_A):
    take("ANTES x DEPOIS - " + tit + " (mesmo ângulo)",
         [("ANTES", (255, 160, 120), A2 + ta, [("capF2/J1", "antes: Player1 (cima)"), ("capF2/J0", "antes: Player2")], eva),
          ("DEPOIS", (140, 235, 140), D2 + td, [("capG2/J1", "depois: Player1 (cima)"), ("capG2/J0", "depois: Player2")], EVD[nome])],
         11.5 if nome != "trás" else 12.5, "teclas reais; tempos de reação dos Plays diferem ~1 s", alt=760)
take("DEPOIS - contorno com as mesmas teclas reais (D, S, A, W, D)",
     [("DEPOIS", (140, 235, 140), D2 + 205.5, [("capG1/J1", "Player1 (dono), de cima"), ("capG1/J0", "Player2 (observador)")],
       [(0, "dono parado à frente (folga 2,49)"), (2.0, "dono contorna: o lobo segue em curva; enquanto o dono corre ele fica\na 14-21 (mesma limitação de antes: anda a 3,02, só para a frente)"),
        (16.4, "dono parou; lobo chega e para a 2,58, à frente (sem sobrepor; mínimo 1,84)")])],
     24.0, "x1.5", vel=1.5)
take("DEPOIS - o giro no lugar (dono atrás) é contínuo na tela",
     [("DEPOIS", (140, 235, 140), D2 + 274.64 + 2.5, [("capG2/J1", "Player1 (dono), de cima")],
       [(0, "o log mostra um salto de 90° no fim do giro: é a troca do clipe VirarE/D para o pivô"), (1.0, "nos quadros 3,9 -> 4,1 s não há salto visível")])],
     3.0, "x0.5 (quadros reais)", vel=0.5, alt=800)
# ===================================================================== 3. Selecao e regressoes
capitulo("Seleção e regressões")
take("Seleção - celular EM PÉ: dono parado à frente do lobo depois de seguir (toques reais do Player2)",
     [("DEPOIS", (140, 235, 140), D2 + 754.0, [("capG5/J0", "Player2 (quem toca) - retrato"), ("capG5/J1", "Player1 (dono), de cima")],
       [(0, "lobo segue o dono e para: focinho a 1,81; nome 'Player1' visível p/ o Player2"),
        (10.6, "toque no tronco do Player1 -> selecionou Player1 (nome some só p/ quem mira)"),
        (14.1, "toque no peito do lobo -> selecionou Lobo_Ancestral"), (17.7, "toque no vazio -> destravou")])],
     19.0, "toques: 347,336 -> Player1.RightUpperArm | 243,357 -> Lobo_Ancestral_LOW", alt=800)
take("Seleção - celular DEITADO (paisagem): dono parado no flanco depois de seguir em arco; PC: tecla T; parede",
     [("DEPOIS", (140, 235, 140), D2 + 705.5, [("capG4/J0", "Player2 (quem toca) - paisagem"), ("capG4/J1", "Player1 (dono), de cima")],
       [(0, "lobo parado a 1,84 do dono (dono à frente-direita)"), (2.3, "toque no tronco do Player1 -> selecionou Player1"),
        (5.9, "toque no lobo -> selecionou Lobo_Ancestral"), (9.4, "toque no vazio -> destravou"),
        (11.9, "PC: T -> selecionou Lobo_Ancestral"), (14.5, "T -> destravou"),
        (16.0, "parede de teste entre o Player2 e o Player1 (script)"), (18.0, "toque no Player1 atrás da parede -> raio pega a PAREDE -> nada selecionado")])],
     21.0, "toques: 320,186 -> Player1.UpperTorso | 432,193 -> Lobo_Ancestral_LOW | 320,186 -> TESTE_Parede", alt=640)
take("Regressões - montar/descer pelo módulo da montaria e Mordida por contato",
     [("DEPOIS", (140, 235, 140), D2 + 773.0, [("capG5/J0", "Player2 - retrato"), ("capG5/J1", "Player1 (dono), de cima")],
       [(0, "montar (K.montar, lado D) -> 'montado'"), (4.8, "descer (K.desmontar) -> 'livre': dono no chão do lado D, espaço 2,76:\no lobo NÃO anda em cima dele (folga 3,34 < 5,5)"),
        (9.9, "Mordida no Player2 a pé (PvP ligado): acertou 10,0 por contato 0,05")])],
     13.0, "montar/descer e posições por script; dano pelo próprio kit", alt=800)
im, d = base("Regressões - números (servidor do Play; gancho de teste do próprio kit, mesmas validações)")
texto(d, 50, 90, [
    "+ Mordida por contato no Player2 a pé: 10,0 (config 10)   | Garra: 8,8 = 8 x1,10 (presa marcada pela Mordida anterior; log do kit)",
    "+ PvP desligado: Mordida 0   | zona segura (tag ZonaSegura): Mordida 0",
    "+ Salto Predatório no Player2: aplicado 13,2 = 12 x1,10 (igual ao lote anterior; 12,2 na vida por causa da regeneração)",
    "+ montar/descer: 'montado' -> 'livre'; depois de descer o lobo fica parado (dono a 2,76 do flanco)",
    "+ chão: pivô 0,00 / chão 2,00 nas paradas de flanco e de trás (mesma leitura do lote anterior)",
    "+ toque: jogador -> jogador, lobo -> lobo, vazio -> destrava, em retrato (frente e flanco) e em paisagem (flanco)",
    "+ PC: T -> lobo, T de novo -> destrava | parede: toque não atravessa",
    "+ nome do Player1 para o observador: DisplayDistanceType 'Viewer' (não escondido); raio câmera->nome bloqueado só 3 de 7",
    "+   amostras num instante do contorno rápido (corpo do lobo passando entre os dois: oclusão real, não sobreposição)",
    "+ custo: caixa 0,13 ms uma vez por lobo; folga 0,0004 ms por chamada",
    "+ correção anterior preservada: partes invisíveis (Lobo_Ancestral_Sela) seguem sem consulta de raio (toques acima)",
    "",
    "! Não refeito neste corretivo (código não tocado): prioridade do lobo montado no PvP, anel da mira atrás da parede,",
    "! Garra/Mordida montado, Investida. A mudança fica só no laço de seguir do lobo do dono (a pé, livre, sem ordem).",
    "! Erro pré-existente no início do Play: 'LoboKit_Servidor:1811 attempt to index nil with modelo' (Teste_LoboSelvagem). Não mexido.",
    "! NÃO testado: celular físico, servidor publicado, terreno inclinado, 3+ jogadores."])
salvar(im, FPS * 16)
pa = lambda pasta, t: perto(lista(pasta), t)
im, d = base("Postura x referência (visual)")
im.paste(fit(ref, 900, 640), (24, 90)); d.text((24, 740), "referência oficial", fill=(200, 200, 200), font=FB)
q = Image.open(pa("capG5/J0", D2 + 762.0)).convert("RGB"); im.paste(fit(q, 420, 860), (980, 90))
q2 = Image.open(pa("capG4/J0", D2 + 706.0)).convert("RGB"); im.paste(fit(q2, 480, 240), (1420, 90))
d.text((1420, 350), "jogo depois do corretivo\n(Player2, quadros reais)", fill=(200, 200, 200), font=FB)
texto(d, 1420, 440, ["+ lobo parado em Repouso,", "+ mesma malha/clipes", "+ jogador à frente do", "+ focinho, fora do corpo",
                     "! a pose é a do clipe", "! Repouso; o corretivo", "! não muda postura"])
salvar(im, FPS * 6)
nome = os.path.join(OUT, "Lobo_folga_corrigida.mp4")
subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-framerate", str(FPS), "-i", os.path.join(tmp, "q%05d.jpg"),
                "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "22", "-preset", "veryfast", "-threads", "2", nome], check=True)
shutil.rmtree(tmp, ignore_errors=True)
json.dump(caps, open(os.path.join(OUT, "capitulos_folga_lobo.json"), "w", encoding="utf-8"), ensure_ascii=False)
print(nome, round(k[0] / FPS, 1), "s", caps)
