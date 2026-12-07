# Video do lote "acertos no PvP montado" (03/12/2026). Uso: python video_pvp_montado.py PASTA_CAPTURAS PASTA_SAIDA RAIZ_REPO
# capV1 = ANTES (so Jogador 1); capV3 = DEPOIS (J0 Jogador 1 montado, J1 Jogador 2 atacante); capV4 = Salto no cavaleiro.
# Horarios: log do servidor (os.clock) + deslocamento medido por sessao (queda/visual), +-0,5 s.
import os, sys, subprocess, shutil
from PIL import Image, ImageDraw, ImageFont
CAP, OUT, RAIZ = sys.argv[1], sys.argv[2], sys.argv[3]
FT = ImageFont.truetype("arialbd.ttf", 28); F = ImageFont.truetype("arial.ttf", 19); FS = ImageFont.truetype("arial.ttf", 15)
def Q(p): return sorted((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p) if f.endswith(".jpg")) if os.path.isdir(p) else []
R = {(s, j): Q(os.path.join(CAP, s, j)) for s in ("capV1", "capV3", "capV4") for j in ("J0", "J1")}
CROP = {"J0": (197, 130, 353, 452), "J1": (197, 100, 353, 418)}
OFF = {"capV1": 1796337978.7, "capV3": 1796338481.5, "capV4": 1796338649.0}
def fr(s, j, tl):
    t = OFF[s] + tl; x = min(R[(s, j)], key=lambda a: abs(a[0] - t)); return Image.open(x[1]).convert("RGB").crop(CROP[j])
W, H = 1280, 720
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
tmp = os.path.join(OUT, "_q_pvp"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=88); k[0] += 1
def topo(d, t): d.rectangle((0, 0, W, 54), fill=(32, 60, 36)); d.text((18, 11), t, fill=(255, 235, 120), font=FT)
def texto(d, x, y, linhas):
    for l in linhas:
        av = l.startswith("!"); ok = l.startswith("+"); mau = l.startswith("-")
        cor = (255, 190, 120) if av else (140, 235, 140) if ok else (255, 130, 120) if mau else (235, 235, 235)
        d.text((x, y), l.lstrip("!+- "), fill=cor, font=FS if av else F); y += 23 if av else 29
def cartao(t1, linhas, seg=3.0, img=None):
    c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
    d.text((60, 60), t1, fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 40))
    texto(d, 60, 130, linhas)
    if img: c.paste(img, (W - img.width - 40, 120))
    salvar(c, int(seg * 15))
def trecho(titulo, s, a, b, linhas, p2=True, vel=1.0):
    t = a
    while t <= b:
        im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im); topo(d, titulo + ("   (x%.1f)" % vel if vel != 1 else ""))
        x = 20
        a1 = fit(fr(s, "J0", t), 300, 620); im.paste(a1, (x, 64)); d.text((x, 64 + a1.height - 16), "JOGADOR 1 (alvo)", fill=(200, 230, 200), font=FS); x += a1.width + 16
        if p2 and R[(s, "J1")]:
            b1 = fit(fr(s, "J1", t), 300, 620); im.paste(b1, (x, 64)); d.text((x, 64 + b1.height - 16), "JOGADOR 2 (atacante, toque)", fill=(200, 230, 200), font=FS); x += b1.width + 20
        texto(d, x, 80, linhas)
        d.text((W - 260, H - 26), "log do servidor %.1f" % t, fill=(150, 150, 150), font=FS)
        salvar(im); t += vel / 15
ref = fit(Image.open(os.path.join(RAIZ, "REFERENCIAS/floresta-ancestral/lobo-ancestral/lobo-ancestral-referencia.png")).convert("RGB"), 420, 420)
INT = "! posicoes por script; golpe = toque real do J2"
cartao("Lobo Ancestral - acertos no PvP montado", ["Regra aprovada (03/12): golpe de contato no lobo montado acerta o LOBO",
      "de qualquer angulo; o cavaleiro so leva golpe quando e o alvo escolhido",
      "(Salto travado nele) ou quando o lobo dele esta fora do alcance.",
      "Servidor local + 2 jogadores (emulador iPhone 16), PvP ligado.",
      "! a referencia visual (direita) nao e regra de hitbox; o Lobo do jogo segue o modelo aprovado"], 4, ref)
# 1 -------------------------------------------------------------------------------------------- reproducao (ANTES)
cartao("1 - Reproducao (antes)", ["Mordida: frente/flanco D/tras -> lobo; flanco E -> CAVALEIRO (1a vez), lobo (2a)",
      "Garra: lobo nos 4 angulos", "Investida a 13 studs: lobo nos 4 angulos; flanco E a 9,5: CAVALEIRO",
      "- Defeito: o golpe ia para quem a boca tocava primeiro (pernas do cavaleiro)",
      "- Investida pegava o 1o da lista (resultado variava sem mudar o angulo)", INT], 4.5)
trecho("1 - ANTES: Mordida pelo flanco esquerdo", "capV1", 72.5, 77.5, ["- Mordida acertou o CAVALEIRO: 100 -> 90", "lobo: 400 -> 400", INT], p2=False)
trecho("1 - ANTES: Investida pelo flanco esquerdo (9,5 studs)", "capV1", 166.5, 171.0, ["- Investida acertou o CAVALEIRO: 100 -> 89", "lobo: 400 -> 400", INT], p2=False)
# 2 -------------------------------------------------------------------------------------------- selecao (DEPOIS)
cartao("2 - Selecao de alvo (depois)", ["+ Mordida: lobo nos 4 angulos (flanco E: 'cavaleiro tocado -> golpe no lobo montado')",
      "+ Garra: lobo nos 4 angulos", "+ Investida 9,5/12 studs: lobo nos 4 angulos; cavaleiro 100 em todos",
      "Investida: contato mais perto (nao o 1o da lista) e a corrida nao para",
      "nas pernas do cavaleiro montado: segue ate o lobo dele", "Um golpe = um corpo (sem acerto duplo)"], 4.5)
trecho("2 - DEPOIS: Investida pelo flanco esquerdo", "capV3", 52.5, 58.5, ["+ Investida acertou o LOBO: 400 -> 388", "+ cavaleiro: 100 -> 100", INT])
trecho("2 - DEPOIS: Investida pela frente e por tras", "capV3", 67.5, 77.5, ["+ frente: lobo -12; tras: lobo -12", "+ cavaleiro: 100", INT], vel=1.5)
trecho("2 - DEPOIS: Mordida e Garra pelo flanco esquerdo", "capV3", 79.0, 86.5, ["+ Mordida: lobo -11; Garra: lobo -8,8", "+ cavaleiro: 100", INT], vel=1.5)
# 3 -------------------------------------------------------------------------------------------- reacoes
cartao("3 - Reacoes da montaria", ["Golpes 'lento' (forcado por script nos itens 1-2): cavaleiro continua montado",
      "Queda (forcada): Investida pelo flanco D acerta o LOBO -> tomba -> cavaleiro",
      "arremessado a 7,0 studs, sem dano; Montar escondido ate o lobo levantar;", "remontou em 5,3 s"], 4)
trecho("3 - Queda: arremesso do cavaleiro (queda FORCADA)", "capV3", 112.5, 120.0, ["+ lobo -12 e tomba (golpe no lobo)", "+ cavaleiro arremessado 7,0 studs, vida 100",
      "+ Montar volta quando o lobo levanta (116,7 -> 118,0)", "! efeito queda forcado por script"])
trecho("3 - Remontar", "capV3", 120.0, 131.0, ["+ Jogador 1 monta de novo (5,3 s)", "! montar acionado por script (InputHold)"], vel=2)
# 4 -------------------------------------------------------------------------------------------- regressao
cartao("4 - Regressao e casos diretos", ["+ PvP desligado: Mordida pelo flanco -> ninguem leva dano (protecao)",
      "+ Jogador 1 A PE: Mordida acerta o jogador (100 -> 90) - sem imunidade",
      "+ Salto TRAVADO no cavaleiro montado: acerta o cavaleiro (100 -> 87,8), lobo intacto",
      "! Salto pedido pelo servidor em nome do J2 (o cliente so trava alvos da pasta de teste)",
      "- Nao testado: IA selvagem x montado (so rosnou em 28 s), celular fisico, servidor publicado"], 5)
trecho("4 - Protecao: PvP desligado", "capV3", 100.0, 103.5, ["+ Mordida sem alvo; lobo 400, cavaleiro 100", INT])
trecho("4 - Jogador 1 a pe: acerto direto", "capV3", 143.5, 148.0, ["+ Mordida acertou o Jogador 1: 100 -> 90", "(nao montado: regra de sempre)", INT])
trecho("4 - Salto travado no cavaleiro montado", "capV4", 46.5, 51.5, ["+ Salto acertou o cavaleiro: 100 -> 87,8", "+ lobo: 400 (alvo escolhido = acerto direto)", "! pedido forcado pelo servidor em nome do J2"])
cartao("Fim do lote", ["Arquivo alterado: LoboKit_Servidor.luau (so codigo do Lobo).", "Place NAO salvo; nada commitado.",
      "! horarios do video: log do servidor + deslocamento estimado (+-0,5 s)"], 3)
saida = os.path.join(OUT, "Lobo_pvp_montado_lote.mp4")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "15", "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p",
                "-crf", "23", "-threads", "2", saida], check=True)
print("quadros", k[0], "seg", k[0] / 15, saida); shutil.rmtree(tmp)
