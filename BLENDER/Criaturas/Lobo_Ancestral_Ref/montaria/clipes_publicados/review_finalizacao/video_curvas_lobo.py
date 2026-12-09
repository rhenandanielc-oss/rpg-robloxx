# Video do lote "Lobo acompanha o dono em curvas" do Lobo Ancestral (08/12/2026).
# Uso: python video_curvas_lobo.py PASTA_SCRATCH PASTA_SAIDA RAIZ_REPO
# Fontes (quadros reais, sem interpolacao): PrintWindow das janelas dos 2 clientes do Play (~10 quadros/s).
#   J0 = cliente do Player1 (dono, camera de cima: cima da tela = -Z = W); J1 = cliente do Player2 (observador, camera lateral).
#   ANTES = codigo do commit 2b7dffa (cur_antes/*); DEPOIS = laco de seguir novo (cur_depois/*, v4; v6 conferida nos numeros).
#   Cada take comeca no mesmo instante relativo ao "reset" da cena (salto visivel no quadro), mesmas teclas reais, mesma camera.
import os, sys, subprocess, shutil, json
from PIL import Image, ImageDraw, ImageFont
SC, OUT, RAIZ = sys.argv[1], sys.argv[2], sys.argv[3]
W, H, FPS = 1920, 1080, 15
FT = ImageFont.truetype("arialbd.ttf", 36); F = ImageFont.truetype("arial.ttf", 25); FB = ImageFont.truetype("arialbd.ttf", 26)
FS = ImageFont.truetype("arial.ttf", 22); FM = ImageFont.truetype("consola.ttf", 20)
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
ref = Image.open(os.path.join(RAIZ, "REFERENCIAS/floresta-ancestral/lobo-ancestral/lobo-ancestral-referencia.png")).convert("RGB")
tmp = os.path.join(OUT, "_q_curvas"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]; caps = []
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
def t0de(pasta): return lista(pasta + "/J0")[0][0]
def estado(evs, t):
    s = evs[0][1]
    for te, e in evs:
        if te <= t: s = e
    return s
def take(titulo, grupos, dur, nota, vel=1.0, alt=800):
    """grupos = [(rotulo, cor, t_inicio_absoluto, [(pasta, rotulo_painel)], evs)]."""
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
AN, DE = (255, 160, 120), (140, 235, 140)
# instante do reset da cena (salto do lobo/dono visivel no quadro) em segundos desde o 1o quadro de cada pasta
RESET_A = {"flanco": 2.3, "meiavolta": 1.9, "zigue": 1.9, "circulo": 2.2, "parada": 2.4}
RESET_D = {"flanco": 0.8, "meiavolta": 0.9, "zigue": 0.9, "circulo": 0.8, "parada": 0.8}
# numeros medidos no servidor (TESTE_Resumo, 10 Hz); folga = distancia do dono ate a pegada do lobo (caixa do commit 2b7dffa)
NUM = {"flanco":    ("D 1,0 s",                         "pico 13,0 | retomada 3,6 s", "pico 10,6 | retomada 1,4 s"),
       "meiavolta": ("W 1,5  D 0,4  S 1,5",             "pico 18,9 | retomada 6,1 s", "pico 14,6 | retomada 1,9 s"),
       "zigue":     ("W .6 D .6 W .6 A 1,0 W .6 D .6",  "pico 18,4 | retomada 4,5 s", "pico 12,7 | retomada 0,8 s"),
       "circulo":   ("A .8  S 1,6  D 1,6  W 1,6  A .8", "pico 22,9 | retomada 6,5 s", "pico 10,9 | retomada 0,8 s"),
       "parada":    ("W 2,0 e solta",                   "pico 18,8 | retomada 5,2 s", "pico 14,2 | retomada 1,0 s")}
EXTRA_A = {"circulo": "anda a 3,02 e corta por dentro; galope antigo girava 171°/s deslizando de lado",
           "meiavolta": "anda a 3,02 até a folga passar de 25; aí galopa de lado (Lerp do giro)",
           "parada": "Andar o tempo todo (3,02): o dono abre 18,8 antes de o lobo chegar"}
EXTRA_D = {"circulo": "trota/galopa e vira no máx. 110°/s (trote) / 75°/s (galope), sem deslizar de lado",
           "meiavolta": "dono volta DE FRENTE a 16: lobo freia antes (mín. 0,97 no meio do percurso)",
           "parada": "galopa acompanhando, freia firme e para junto do dono (chega a 3,1 de velocidade)"}
TIT = {"flanco": "dono corre para o lado (flanco)", "meiavolta": "meia-volta", "zigue": "zigue-zague", "circulo": "dono corre em círculo", "parada": "corre e para"}
DUR = {"flanco": 10.0, "meiavolta": 13.0, "zigue": 12.0, "circulo": 16.0, "parada": 11.0}
def par(nome, alt=760):
    teclas, na, nd = NUM[nome]
    ta = t0de("cur_antes/" + nome) + RESET_A[nome] - 0.3; td = t0de("cur_depois/" + nome) + RESET_D[nome] - 0.3
    ea = [(0, "cena posta por script; teclas reais no Player1: " + teclas), (1.2, na + ("\n" + EXTRA_A[nome] if nome in EXTRA_A else ""))]
    ed = [(0, "mesma cena e mesmas teclas: " + teclas), (1.2, nd + ("\n" + EXTRA_D[nome] if nome in EXTRA_D else ""))]
    take("ANTES x DEPOIS - " + TIT[nome] + " (mesmo percurso e ângulo)",
         [("ANTES (2b7dffa)", AN, ta, [("cur_antes/%s/J0" % nome, "antes: dono (de cima)"), ("cur_antes/%s/J1" % nome, "antes: observador")], ea),
          ("DEPOIS", DE, td, [("cur_depois/%s/J0" % nome, "depois: dono (de cima)"), ("cur_depois/%s/J1" % nome, "depois: observador")], ed)],
         DUR[nome], "quadros reais ~10/s; início alinhado no reset da cena", alt=alt)
# ===================================================================== 1. Atraso atual
capitulo("Atraso atual")
im, d = base("Lobo Ancestral - acompanhar o dono em curvas - 1. Atraso atual (código 2b7dffa)")
texto(d, 50, 90, [
    "Play com 2 jogadores (servidor local). Dono = Player1 com teclas reais (W/A/S/D, WalkSpeed 16). Observador = Player2.",
    "Folga = distância do dono até a pegada do lobo (caixa aprovada no 2b7dffa). Medida no servidor a 10 Hz.",
    "# percurso        teclas                              pico   retomada",
    "# flanco          D 1,0 s                             13,0   3,6 s",
    "# meia-volta      W 1,5 D 0,4 S 1,5                   18,9   6,1 s",
    "# zigue-zague     W .6 D .6 W .6 A 1,0 W .6 D .6      18,4   4,5 s",
    "# círculo         A .8 S 1,6 D 1,6 W 1,6 A .8         22,9   6,5 s",
    "# corre e para    W 2,0                               18,8   5,2 s",
    "retomada = do dono parar até o lobo parar junto dele. Parada final em todos: folga 2,45-2,49.",
    "",
    "- Causa: o lobo do dono anda a 3,02 até a folga passar de 25 (dono corre a 16). Só então galopa, girando por Lerp",
    "-   enquanto anda na direção do dono: escorrega de lado (lateral 9,05 no círculo, medido no pivô) e gira até 171°/s.",
    "! Intervenção: cena, câmeras e posições iniciais por script; movimento do dono = teclas reais no cliente do Player1.",
    "! Os mesmos percursos, câmeras e posições foram repetidos depois da mudança (capítulo 2)."])
salvar(im, FPS * 16)
par("flanco"); par("meiavolta")
# ===================================================================== 2. Curvas e retomada
capitulo("Curvas e retomada")
im, d = base("2. Curvas e retomada: o que mudou (só no laço de seguir do lobo do dono, a pé)")
texto(d, 50, 90, [
    "Marchas com histerese pela folga: Andar -> Trote (folga > 7 ou dono > 45° com folga > 3,5) -> Corrida (folga > 12, ângulo <= 45°).",
    "Volta: Corrida -> Trote (folga < 6 ou ângulo > 60°); Trote -> Andar (folga < 4, ângulo < 45° e dono abaixo de 1,3 x andar).",
    "Trote e Corrida andam SEMPRE para onde o lobo olha e viram no máximo 110°/s (trote) / 75°/s (galope): sem deslizar de lado.",
    "Galope acompanha o dono: v = v.dono + 1,5 x (folga - 8), entre 0,74 x e 1 x corrida; trote idem com o dono andando devagar.",
    "Chegada: v <= v.dono + raiz(2 x 14 x (folga - 2,5)) -> para na folga de parada sem passar; freada 28 se vier rápido demais.",
    "Dono vindo DE FRENTE: a folga de parada/seguir sobe 0,3 s x velocidade de aproximação (sem oscilar).",
    "Ritmo do clipe = velocidade / velocidade do clipe (passada casa com o chão); clipes, curva do Andar e giro no lugar intactos.",
    "# segue > 5,5 e para com 2,5 (folga do 2b7dffa) NÃO mudaram. Números novos [PROVISÓRIO] em ConfigKitLobo.Movimento.",
    "",
    "# percurso        pico ANTES -> DEPOIS     retomada ANTES -> DEPOIS",
    "# flanco          13,0 -> 10,6             3,6 -> 1,4 s",
    "# meia-volta      18,9 -> 14,6             6,1 -> 1,9 s",
    "# zigue-zague     18,4 -> 12,7             4,5 -> 0,8 s",
    "# círculo         22,9 -> 10,9             6,5 -> 0,8 s",
    "# corre e para    18,8 -> 14,2             5,2 -> 1,0 s",
    "+ parada final em todos: folga 2,46-2,48 (antes 2,45-2,49)",
    "+ deslize lateral (meio do corpo) <= 0,82; giro <= 112°/s; passada x velocidade: mediana 1-5% (máx. 15-30% nas trocas)",
    "! v6 (última): trote casa com o dono devagar. Zigue-zague refeito na v6: pico 13,2, retomada 0,6 s, para a 2,48 (= v4)."])
salvar(im, FPS * 20)
par("zigue"); par("circulo", alt=760)
# ===================================================================== 3. Parada junto ao dono
capitulo("Parada junto ao dono")
par("parada")
c0 = t0de("cur_regr/curtas") + 0.5
take("DEPOIS - paradas curtas com teclas reais (anda, para, anda, para)",
     [("DEPOIS", DE, c0, [("cur_regr/curtas/J0", "dono (de cima)"), ("cur_regr/curtas/J1", "observador")],
       [(0, "dono dá passos curtos e para várias vezes"), (1.0, "seguir liga/desliga só 2 vezes (histerese 5,5 / 2,5 preservada)\nparada final a 2,46 - sem encostar, sem cobrir o dono, sem oscilar")])],
     13.0, "teclas reais no Player1", alt=800)
im, d = base("3. Parada junto ao dono - números")
texto(d, 50, 90, [
    "Bateria parada (dono posto por script em volta do lobo parado, mesma do lote anterior):",
    "# posição        folga 4                folga 7",
    "# frente         fica parado            segue e para a 2,46-2,49",
    "# direita        fica parado            segue em arco e para a 2,46-2,49",
    "# esquerda       fica parado            segue em arco e para a 2,46-2,49",
    "# trás           fica parado            gira no lugar, segue e para a 2,46-2,49",
    "+ liga/desliga do seguir: 2 por cena (sem oscilação)",
    "+ todas as paradas dos 5 percursos: 2,46-2,48 (antes 2,45-2,49): a folga segura do 2b7dffa ficou igual",
    "+ dono lento (WalkSpeed 6, v6): trota acompanhando a ~6,0 (ritmo 0,79), pico 7,3, para a 2,48; 3 trocas de clipe (v5: 6)",
    "",
    "- Limite: dono correndo DE FRENTE para o lobo a 16 (aproximação ~37 studs/s): folga mínima 0,97 no meio da meia-volta e",
    "-   o lobo para vindo de ~15. É o limite físico do freio (28) sem teleporte; os dois se cruzam rápido, mas não se sobrepõem.",
    "! Clipes Freada/Partida não usados: a Freada é uma rampa de trote com passos, não serve para parada imediata."])
salvar(im, FPS * 16)
# ===================================================================== 4. Regressoes
capitulo("Regressões")
m0 = t0de("cur_regr/montar") + 2.5
take("Regressão - montar (E) e descer (E) com teclas reais; depois o dono anda e o lobo segue",
     [("DEPOIS", DE, m0, [("cur_regr/montar/J0", "dono (de cima)"), ("cur_regr/montar/J1", "observador")],
       [(0, "E: MONTAR -> MONTADO; E: DESMONTAR -> DESMONTADO (log do kit)"), (8.0, "depois de descer o seguir recomeça em Andar:\npico 12,8, para a 2,50")])],
     19.0, "teclas reais", alt=800)
j0 = t0de("cur_regr/jogador2") + 2.5
take("Regressão - lobo do Player2 (Lobo_J2) segue o PRÓPRIO dono; o do Player1 não reage",
     [("DEPOIS", DE, j0, [("cur_regr/jogador2/J0", "Player1 (de cima)"), ("cur_regr/jogador2/J1", "Player2")],
       [(0, "Player2 anda (teclas reais); Lobo_J2 segue e para a 2,48\no lobo do Player1 fica parado (dono parado)")])],
     10.5, "teclas reais no Player2", alt=800)
im, d = base("Regressões - números (servidor do Play, 2 jogadores)")
texto(d, 50, 90, [
    "+ montar/descer: MONTAR, MONTADO, DESMONTAR, DESMONTADO; depois o seguir recomeça em Andar e para a 2,50",
    "+ montado, Garra no Lobo_J2: contato 0,88 (limite 1,0), vida 400 -> 381,2; Mordida entrou em recarga (código não tocado)",
    "+ toques no celular, RETRATO e PAISAGEM (Player2): jogador -> 'selecionou Player1', lobo -> 'selecionou Lobo_Ancestral',",
    "+   vazio -> 'destravou'",
    "+ outro jogador: o Lobo_J2 segue o Player2 e para a 2,48; o lobo do Player1 não muda",
    "+ chão: altura do pivô não é tocada pelo laço novo (o Y é o mesmo de antes); paradas no chão plano do teste",
    "+ custo (servidor): HeartbeatTimeMs com 5 lobos extras parados 0,158 ms | seguindo (3 em movimento) 0,873 ms",
    "",
    "! T (mira por tecla) com a câmera de teste de cima: 'nenhum alvo' - a câmera de cima não aponta para o alvo; a mira",
    "!   não foi tocada neste lote (aprovada 08/12). Toques de seleção OK nas duas orientações.",
    "! Não refeito: obstáculos/rampas no percurso (o laço não mexe na altura nem em colisão), celular físico, servidor publicado,",
    "!   3+ jogadores. Erro pré-existente 'LoboKit_Servidor:1848 index nil with modelo' (Teste_LoboSelvagem), não mexido."])
salvar(im, FPS * 16)
pa = lambda pasta, t: perto(lista(pasta), t)
im, d = base("Postura e marcha x referência (visual)")
im.paste(fit(ref, 900, 640), (24, 90)); d.text((24, 740), "referência oficial", fill=(200, 200, 200), font=FB)
tz = t0de("cur_depois/zigue") + RESET_D["zigue"]
for i, (dt, rot) in enumerate([(2.6, "trote (zigue-zague)"), (5.0, "curva"), (11.0, "parado junto ao dono")]):
    q = Image.open(pa("cur_depois/zigue/J1", tz + dt)).convert("RGB"); qq = fit(q, 300, 620)
    im.paste(qq, (960 + i * 318, 90)); d.text((960 + i * 318, 720), rot, fill=(200, 200, 200), font=FS)
texto(d, 960, 770, ["+ mesma malha e clipes (Andar/Trote/Corrida/Repouso); o lote só mudou velocidade, marcha e giro",
                    "! a pose é a dos clipes já aprovados; o lote não muda postura"])
salvar(im, FPS * 6)
nome = os.path.join(OUT, "Lobo_curvas_acompanha_dono.mp4")
subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-framerate", str(FPS), "-i", os.path.join(tmp, "q%05d.jpg"),
                "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "22", "-preset", "veryfast", "-threads", "2", nome], check=True)
shutil.rmtree(tmp, ignore_errors=True)
json.dump(caps, open(os.path.join(OUT, "capitulos_curvas_lobo.json"), "w", encoding="utf-8"), ensure_ascii=False)
print(nome, round(k[0] / FPS, 1), "s", caps)
