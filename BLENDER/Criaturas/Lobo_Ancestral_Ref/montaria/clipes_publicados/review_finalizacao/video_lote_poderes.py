# Video do lote "botoes dos poderes no celular" (02/12/2026). Uso: python video_lote_poderes.py PASTA_CAPTURAS PASTA_SAIDA
# Capturas (PrintWindow, nome = unix ms): capP1 = em pe (J0 = Jogador 1 dono, J1 = Jogador 2), capP3 = deitado (so J0).
# antes_empe.png / antes_deitado.png = quadros do video do Lote A (antes deste lote).
import os, sys, subprocess, shutil
from PIL import Image, ImageDraw, ImageFont
CAP, OUT = sys.argv[1], sys.argv[2]
FT = ImageFont.truetype("arialbd.ttf", 30); F = ImageFont.truetype("arial.ttf", 20); FS = ImageFont.truetype("arial.ttf", 16)
BASE = 1796248000                       # horario do servidor (GetServerTimeNow) = unix; os tempos abaixo sao BASE + t
def Q(p): return sorted((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p) if f.endswith(".jpg")) if os.path.isdir(p) else []
R = {(s, j): Q(os.path.join(CAP, s, j)) for s in ("capP1", "capP3") for j in ("J0", "J1")}
CROP = {("capP1", "J0"): (198, 128, 354, 454), ("capP1", "J1"): (194, 126, 350, 452), ("capP3", "J0"): (112, 212, 436, 370)}
def fr(s, j, t):
    lst = R[(s, j)]; x = min(lst, key=lambda a: abs(a[0] - (BASE + t)))
    return Image.open(x[1]).convert("RGB").crop(CROP[(s, j)])
W, H = 1280, 720
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
tmp = os.path.join(OUT, "_q_poderes"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=88); k[0] += 1
def cartao(t1, t2, seg=2.4):
    c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
    d.text((80, 270), t1, fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 46))
    y = 350
    for l in t2.split("\n"): d.text((80, y), l, fill=(225, 235, 225), font=F); y += 32
    salvar(c, int(seg * 15))
NOTA = "! maozinha do emulador = ~60 px ABAIXO do toque real; o botao tocado acende (verde ok / vermelho recusa)"
def texto(d, x, linhas, y=86):
    for l in [s2 for s1 in linhas for s2 in s1.split("\n")]:
        av = l.startswith("!")
        d.text((x, y), l.lstrip("! "), fill=(255, 190, 120) if av else (235, 235, 235), font=FS if av else F); y += 24 if av else 31
def quadro(titulo, linhas, s, t, p2=False):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W, 56), fill=(32, 60, 36)); d.text((18, 11), titulo, fill=(255, 235, 120), font=FT)
    if s == "capP3":
        a = fit(fr(s, "J0", t), 760, 400); im.paste(a, (20, 70)); d.text((20, 74 + a.height), "JOGADOR 1 (dono) - deitado 750x381", fill=(200, 230, 200), font=FS)
        texto(d, 20, linhas, y=100 + a.height)
    else:
        a = fit(fr(s, "J0", t), 330, 630); im.paste(a, (20, 66)); d.text((20, 68 + a.height - 2), "JOGADOR 1 (dono) - em pe", fill=(200, 230, 200), font=FS)
        x = 20 + a.width + 20
        if p2:
            b = fit(fr(s, "J1", t), 330, 630); im.paste(b, (x, 66)); d.text((x, 68 + b.height - 2), "JOGADOR 2 (nao e dono)", fill=(200, 230, 200), font=FS); x += b.width + 24
        texto(d, x, linhas)
    d.text((W - 300, H - 28), "servidor %.2f" % (BASE + t), fill=(150, 150, 150), font=FS)
    return im
def trecho(s, a, b, titulo, linhas, vel=1.0, p2=False):
    t = a
    while t <= b: salvar(quadro(titulo + ("   (x%.0f)" % vel if vel > 1 else ""), linhas, s, t, p2)); t += vel / 15

cartao("Lobo Ancestral - poderes no celular", "Lote aprovado 02/12: Salto Predatorio, Uivo, Investida, Mordida e Garra por toque.\nIcones desenhados por codigo (sem asset). Em pe e deitado. 2 jogadores no Studio (emulador iPhone 17 Pro).")
# ---------------------------------------------------------------- 1 Acesso
cartao("1 - Acesso", "5 botoes redondos so para o DONO do lobo, a pe e montado.\nO Salto (arco com garras) e diferente do pulo do Roblox (seta). Sem FINALIZAR duplicado.")
L1 = ["Jogador 1 (dono): 5 botoes (Morder, Garra,", "Investida, Salto, Uivo) em volta do pulo", "Jogador 2 (nao e dono): nenhum botao", "Mesmo pedido da tecla (Z X C V B):", "  mesma funcao pedirPoder no cliente", "Salto/Investida pelo botao miram como no", "  celular: alvo travado ou camera", NOTA]
trecho("capP1", 655.0, 662.0, "1 - Acesso: so o dono ve os poderes", L1, p2=True)
L1b = ["Tecla V e B no PC: 1 pedido cada (origem V / B)", "Ao usar teclado os botoes somem (entrada = teclado)", "Um toque devolve os botoes", "! tecla enviada pelo Studio (entrada real de teclado)"]
trecho("capP1", 731.5, 737.0, "1 - Acesso: PC sem disparo duplo", L1b)
# ---------------------------------------------------------------- 2 Layout e retorno
cartao("2 - Layout e retorno", "Arco de dentro: pulo, Correr, Passo, Mordida. Arco de fora: Garra, Investida, Salto, Uivo.\nRetorno so por sinais do servidor: Energia, Recarga_<poder> e a resposta ok/recusa.")
L2 = ["Uivo em recarga: contagem no botao", "Toque no Uivo -> recusado 'recarga 12.0s'", "Investida aceita -> contagem 6", "Toque de novo -> recusado 'recarga 3.3s'", "  (a contagem do botao marcava 3-4)", "Salto aceito -> contagem 8", NOTA]
trecho("capP1", 683.5, 694.5, "2 - Recarga e recusa (em pe)", L2, p2=True)
L2b = ["Energia zerada pelo teste (setEnergia 0)", "Investida/Salto/Uivo apagados (falta energia)", "Toque na Investida -> 'Recusado: energia'", "! energia forcada por script; o toque e real"]
trecho("capP1", 723.0, 728.5, "2 - Sem energia: botao apagado e recusa", L2b)
L2c = ["Deitado (750x381): arcos em volta do pulo,", "FINALIZAR a esquerda do arco (fora do analogico)", "Nenhuma sobreposicao (medido nos AbsolutePosition)", "Salto aceito -> 'encadeado' aceso por 2 s"]
trecho("capP3", 183.5, 191.5, "2 - Layout deitado", L2c)
# ---------------------------------------------------------------- 3 Funcionamento e regressao
cartao("3 - Funcionamento e regressao", "Cada acao por toque: a pe, montado parado, montado andando, em pe e deitado.\nAcerto/recusa, latencia (40-100 ms), visao do Jogador 2, pulo do lobo e teclas do PC.")
L3a = ["A pe: Mordida, Garra, Garra, Uivo", "  (1o Uivo recusado: 'ocupado (Garra)')", "Pedido -> resposta: 40 a 100 ms", "Jogador 2 ve os golpes do lobo", NOTA]
trecho("capP1", 665.5, 678.0, "3 - A pe (em pe)", L3a, p2=True)
L3b = ["Montado parado: Mordida, Garra, Uivo,", "Investida e Salto aceitos por toque", "Correr/Passo/Descer junto: menor vao 9 px"]
trecho("capP1", 805.5, 821.0, "3 - Montado parado (em pe)", L3b, vel=1.5, p2=True)
L3c = ["Montado ANDANDO (~8 studs/s medido no servidor):", "Mordida, Garra e Uivo aceitos por toque", "! direcao da montaria forcada por script", "! (TESTE_MontariaDir); os toques sao reais"]
trecho("capP1", 899.5, 908.0, "3 - Montado andando (em pe)", L3c, p2=True)
L3d = ["Salto -> pouso -> botao 'encadeado' (2 s)", "2o Salto 0,95 s apos o pouso: aceito sem recarga", "! toque logo no pouso: servidor responde 'ocupado'"]
trecho("capP3", 210.5, 217.5, "3 - Salto encadeado (deitado)", L3d)
L3e = ["Montado deitado: Mordida, Garra, Uivo, Investida", "aceitos por toque; pulo do Roblox pula o lobo", "  (subiu 2,6 studs)"]
trecho("capP3", 245.5, 263.0, "3 - Montado deitado + pulo", L3e, vel=1.5)
L3f = ["Centros: 5/5  |  bordas (raio 25 px): 40/40", "Fora (raio 32 px): 0/40  |  meio dos vaos: 0", "Toque real no vao: nenhum pedido", "Toque real na borda da Garra: Garra"]
trecho("capP1", 764.5, 768.0, "3 - Centros, bordas e vaos", L3f)
# ---------------------------------------------------------------- 4 Antes x depois
cartao("4 - Antes x depois", "Antes (Lote A): poderes so pelo teclado. Depois: 5 botoes no celular.")
SP = os.path.dirname(os.path.abspath(CAP + "/x"))
def antes_depois():
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W, 56), fill=(32, 60, 36)); d.text((18, 11), "4 - Antes (Lote A) x depois (este lote)", fill=(255, 235, 120), font=FT)
    ae = fit(Image.open(os.path.join(CAP, "antes_empe.png")).convert("RGB"), 220, 440); de = fit(fr("capP1", "J0", 670.0), 220, 440)
    ad = fit(Image.open(os.path.join(CAP, "antes_deitado.png")).convert("RGB"), 360, 200); dd = fit(fr("capP3", "J0", 248.0), 360, 200)
    im.paste(ae, (20, 90)); im.paste(de, (260, 90)); d.text((20, 66), "ANTES em pe", fill=(200, 230, 200), font=FS); d.text((260, 66), "DEPOIS em pe", fill=(200, 230, 200), font=FS)
    im.paste(ad, (520, 90)); im.paste(dd, (900, 90)); d.text((520, 66), "ANTES deitado", fill=(200, 230, 200), font=FS); d.text((900, 66), "DEPOIS deitado", fill=(200, 230, 200), font=FS)
    texto(d, 520, ["Antes: so pulo, Correr, Passo e Descer no toque;", "poderes so com Z X C V B (sem teclado no celular)", "Depois: + Mordida, Garra, Investida, Salto, Uivo", "Pulo, Correr, Passo, Descer: mesmas posicoes", "FINALIZAR: acima do arco (em pe) / a esquerda (deitado)", "! antes = quadros do video do Lote A (outro cenario)"], y=330)
    return im
salvar(antes_depois(), 15 * 7)
cartao("Fim do lote", "Nao testado: celular fisico e servidor publicado. Icones, posicoes e cores: PROVISORIOS.\nO place NAO foi salvo; nada foi enviado/publicado.", 3)
os.makedirs(OUT, exist_ok=True)
saida = os.path.join(OUT, "Lobo_poderes_celular_lote.mp4")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "15", "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p",
                "-crf", "23", "-threads", "2", saida], check=True)
print("quadros", k[0], "seg", k[0] / 15, saida); shutil.rmtree(tmp)
