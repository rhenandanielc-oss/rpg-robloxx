# Video do lote "mira circular e direcao dos ataques" do Lobo Ancestral (07/12/2026).
# Uso: python video_mira_circular.py PASTA_CAPTURAS PASTA_SAIDA RAIZ_REPO
# capC1 = depois (captura em resolucao cheia; J0 = Jogador 1, J1 = Jogador 2); capR3 = antes (rotulo r2, meia resolucao).
import os, sys, subprocess, shutil
from PIL import Image, ImageDraw, ImageFont
CAP, OUT, RAIZ = sys.argv[1], sys.argv[2], sys.argv[3]
W, H = 1920, 1080
FT = ImageFont.truetype("arialbd.ttf", 40); F = ImageFont.truetype("arial.ttf", 25); FB = ImageFont.truetype("arialbd.ttf", 30); FS = ImageFont.truetype("arial.ttf", 23)
def Q(p): return sorted((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p) if f.endswith(".jpg"))
R = {(s, j): Q(os.path.join(CAP, s, j)) for s in ("capC1", "capR3") for j in ("J0", "J1")}
C = {"p1": (392, 196, 708, 840), "p0": (392, 260, 708, 904), "l1": (228, 362, 868, 674), "l0": (228, 426, 868, 738),
     "pe2": (197, 100, 353, 418)}
B, B3 = 1796673000, 1796671600
def fr(s, j, t, crop):
    x = min(R[(s, j)], key=lambda a: abs(a[0] - t)); return Image.open(x[1]).convert("RGB").crop(C[crop])
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
tmp = os.path.join(OUT, "_q_circ"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]; caps = []
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=88); k[0] += 1
def capitulo(nome): caps.append((round(k[0] / 15, 1), nome))
def texto(d, x, y, linhas, larg=None):
    for l in linhas:
        av = l.startswith("!"); ok = l.startswith("+"); mau = l.startswith("-")
        cor = (255, 190, 120) if av else (140, 235, 140) if ok else (255, 130, 120) if mau else (235, 235, 235)
        d.text((x, y), l.lstrip("!+- "), fill=cor, font=FS if av else F); y += 32 if av else 40
def topo(d, t): d.rectangle((0, 0, W, 64), fill=(32, 60, 36)); d.text((24, 12), t, fill=(255, 235, 120), font=FT)
def lupa(im, painel, cx, cy, r=70, z=3):   # close do anel: recorte quadrado ampliado
    c = painel.crop((cx - r, cy - r, cx + r, cy + r)).resize((2 * r * z, 2 * r * z), Image.LANCZOS)
    return c
def quadro(titulo, t, linhas, modo, ataca="J1", zoom=None):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im); topo(d, titulo)
    rot = {"J1": "JOGADOR 2", "J0": "JOGADOR 1"}
    papel = {ataca: "(mira e ataca)", ("J0" if ataca == "J1" else "J1"): "(alvo)"}
    if modo == "pe":
        a1 = fr("capC1", ataca, t, "p1" if ataca == "J1" else "p0"); b = fit(a1, 470, 960); im.paste(b, (24, 72))
        d.text((30, 72 + b.height + 4), rot[ataca] + " em pe " + papel[ataca], fill=(255, 255, 255), font=FS)
        o = "J0" if ataca == "J1" else "J1"
        a = fit(fr("capC1", o, t, "p0" if o == "J0" else "p1"), 400, 820); im.paste(a, (520, 72))
        d.text((526, 72 + a.height + 4), rot[o] + " " + papel[o], fill=(255, 255, 255), font=FS)
        if zoom:
            z = lupa(im, a1, *zoom); im.paste(z, (950, 72)); d.rectangle((950, 72, 950 + z.width, 72 + z.height), outline=(255, 235, 120), width=3)
            d.text((956, 72 + z.height + 4), "close do anel (x3)", fill=(255, 235, 120), font=FS)
            texto(d, 950, 72 + z.height + 50, linhas)
        else: texto(d, 950, 100, linhas)
    else:   # deitado: J2 grande em cima, J1 embaixo, texto a direita
        b = fit(fr("capC1", "J1", t, "l1"), 1180, 580); im.paste(b, (24, 72)); d.text((30, 72 + b.height + 2), "JOGADOR 2 deitado (mira e ataca)", fill=(255, 255, 255), font=FS)
        a = fit(fr("capC1", "J0", t, "l0"), 760, 372); im.paste(a, (24, 72 + b.height + 34)); d.text((30, 72 + b.height + 34 + a.height + 2), "JOGADOR 1 deitado (alvo)", fill=(255, 255, 255), font=FS)
        texto(d, 1240, 100, linhas)
    d.text((W - 320, H - 30), "servidor %.2f" % t, fill=(150, 150, 150), font=FS)
    return im
def trecho(titulo, a, b, linhas, modo="pe", vel=1.0, ataca="J1", zoom=None):
    t = B + a
    while t <= B + b: salvar(quadro(titulo + ("   (camera lenta x%.2f)" % vel if vel < 1 else ""), t, linhas, modo, ataca, zoom)); t += vel / 15
def antes_depois(titulo, pares, linhas, seg=6):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im); topo(d, titulo); x = 24
    for rot, (s, j, t, crop) in pares:
        p = fit(fr(s, j, t, crop), 440, 760)
        im.paste(p, (x, 120)); d.text((x, 78), rot, fill=(255, 235, 120), font=FB); x += p.width + 60
    texto(d, x + 20, 140, linhas)
    salvar(im, 15 * seg)
INT = "! posicoes, camera fixa e parede/zona/PvP por script; escolha e golpes = toque/tecla REAIS"
ref = Image.open(os.path.join(RAIZ, "REFERENCIAS/floresta-ancestral/lobo-ancestral/lobo-ancestral-referencia.png")).convert("RGB")
capitulo("Abertura: antes x depois")
c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
d.text((80, 80), "Lobo Ancestral - mira circular e direcao dos ataques", fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 54))
texto(d, 80, 180, ["1 - Mira circular: anel fino branco no peito do alvo; sem contorno e sem texto; anel menor no chao sem alvo",
                   "2 - Ataques: Salto/Investida seguem a mira; Mordida/Garra viram ate 45 graus e so acertam por contato",
                   "3 - Estados: parede esconde o anel; protegido = anel cinza tracejado; recusa vem do servidor",
                   "4 - Teste: 2 clientes, toque em pe e deitado, PC (T/Z), a pe e montado, custo medido",
                   "! referencia visual (dir.) nao define mira nem hitbox"])
rf = fit(ref, 520, 420); c.paste(rf, (W - rf.width - 60, H - rf.height - 40)); salvar(c, 15 * 5)
antes_depois("Antes x depois - alvo selecionado", [("ANTES: contorno + rotulo", ("capR3", "J1", B3 + 29.0, "pe2")), ("DEPOIS: so o anel no peito", ("capC1", "J1", B + 427.0, "p1"))],
             ["- antes: contorno iluminava o corpo inteiro", "- e o nome ficava escrito sobre o alvo", "+ depois: anel de 28 px no peito,", "+ sem contorno e sem texto"])
antes_depois("Antes x depois - alvo atras da parede", [("ANTES: aviso 'Alvo sem visao'", ("capR3", "J1", B3 + 59.5, "pe2")), ("DEPOIS: nada na tela", ("capC1", "J1", B + 661.0, "p1"))],
             ["- antes: aviso persistente no alto", "+ depois: o anel some; nada revela", "+ o alvo; a recusa vem do servidor"])
capitulo("Item 1 - Mira circular")
trecho("1 - Sem alvo: anel pequeno no chao; toque escolhe o corpo", 420.0, 438.5,
       ["+ sem alvo: anel menor no chao (ponto do Salto)", "+ toque no lobo: anel no peito do lobo", "+ toque no cavaleiro: anel no tronco dele", "+ troca: o anel antigo some na hora", "+ toque no vazio: limpa; volta o anel do chao", INT], zoom=(116, 310, 70))
trecho("1 - PC: T lobo -> T cavaleiro -> T destrava", 765.5, 778.0,
       ["+ T: lobo montado", "+ T de novo: cavaleiro", "+ T de novo: destrava (anel do chao)", "+ T + Z: Salto aceito no lobo", "! teclas reais no cliente emulado"])
trecho("1 - Deitado: lobo, cavaleiro, lobo", 1355.5, 1370.0, ["+ mesmo anel deitado", "+ lobo -> cavaleiro -> lobo", "+ Salto por toque aceito", "! Salto aplicou 0: o lobo-alvo esquivou (ReceberDano)", INT], modo="deitado")
capitulo("Item 2 - Ataques seguem a mira")
trecho("2 - Salto no lobo e no cavaleiro", 452.5, 476.5, ["+ Salto no lobo: 13,2 aplicado", "+ Salto no cavaleiro: 13,2 aplicado (Humanoid)", "! vida do cavaleiro regenera 1/s (script Health do Roblox)", INT])
trecho("2 - Investida, Uivo e Salto sem alvo", 535.0, 559.5, ["+ Investida no lobo: contato 0,73, 12,0", "+ Uivo: area (bonus), sem alvo", "+ Salto sem alvo: 30 studs, segue o anel do chao", "! o boneco do J2 passa na frente da camera fixa", INT])
trecho("2 - Mordida SEM alvo: golpe a frente (erra)", 586.0, 590.0, ["lobo do J2 virado 35 graus para fora", "+ sem alvo: nao vira; Mordida a frente", "+ servidor: sem alvo (focinho a 1,82; limite 1,0)", INT])
trecho("2 - Mordida COM alvo: vira e acerta pelo contato", 596.0, 601.0, ["+ toque no lobo; Mordida", "+ servidor: virando -35 graus (0,15 s)", "+ contato da boca -0,03 -> 10,0 no lobo", INT], zoom=(202, 282, 70))
trecho("2 - Mordida COM alvo", 598.4, 599.4, ["virada e contato"], vel=0.25)
trecho("2 - Garra COM alvo", 608.0, 623.0, ["+ a 7 studs: vira 35 graus e ERRA (pata a 1,71; limite 1,0)", "+ a 5,5 studs: vira e acerta (contato 0,59) -> 8,0", "+ a mira so orienta; o contato decide", INT])
trecho("2 - Mira no cavaleiro, contato no lobo", 629.5, 635.0, ["+ toque no cavaleiro (Player1)", "+ Mordida vira para ele", "+ a boca encosta no LOBO montado -> 10,0 no lobo", "+ cavaleiro 100 (sem dano garantido)", INT])
trecho("2 - Montado: Jogador 1 mira o lobo do Jogador 2", 803.5, 810.0, ["+ Jogador 1 MONTADO toca o lobo do J2", "+ Mordida vira 35 graus com o cavaleiro", "+ contato -0,93 -> 10,0 no lobo do J2", INT], ataca="J0")
capitulo("Item 3 - Parede e estados")
trecho("3 - Parede, zona segura e PvP desligado", 656.0, 676.5, ["+ parede: o anel SOME (nao revela o alvo)", "+ sem parede: o anel volta", "+ zona segura: anel cinza tracejado", "+ PvP desligado: anel cinza tracejado", "+ normal: anel branco cheio", "! parede/zona/PvP por script"], zoom=(116, 310, 70))
trecho("3 - Recusas reais do Salto", 727.5, 743.5, ["+ parede: 'sem linha de visao'", "+ zona segura: 'alvo protegido (zona segura)'", "+ PvP desligado: 'alvo protegido (PvP desligado...)'", "+ nenhum dano", INT])
trecho("3 - Alvo perdido", 754.5, 759.5, ["+ alvo a mais de 80 studs: 'destravou: alvo muito longe'", "+ o anel some na hora", INT])
trecho("3 - Deitado: parede, zona, toque no vazio", 1373.0, 1400.0, ["+ parede: anel some; Salto recusado 'sem linha de visao'", "+ zona: anel tracejado", "+ toque no vazio: destrava", INT], modo="deitado", vel=1.5)
capitulo("Item 4 - Conferencia e referencia")
c = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(c); topo(d, "4 - Lobo no jogo x referencia (postura e leitura)")
c.paste(fit(ref, 900, 800), (24, 90)); jogo = fit(fr("capC1", "J1", B + 427.0, "p1"), 470, 900); c.paste(jogo, (960, 90))
texto(d, 1460, 110, ["referencia (esq.)", "x lobo no jogo (dir.)", "", "+ silhueta longa e baixa,", "+ peito largo, pelagem densa:", "+ o anel no peito fica legivel", "  sem cobrir o animal", "! a referencia nao define mira nem hitbox"])
salvar(c, 15 * 7)
c = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(c); topo(d, "4 - Resultado dos testes")
texto(d, 60, 100, ["+ 2 clientes; toque em pe e deitado; PC (T, Z); a pe (J2) e montado (J1)",
                   "+ custo do anel: 0,023-0,043 ms por quadro (desenho + 10 raios/s)",
                   "+ Salto, Investida, Mordida, Garra e Uivo com resultado do servidor",
                   "+ dano, energia, recarga, protecoes e hitbox: sem mudanca",
                   "+ dano 2,1 x 12,2 no cavaleiro: o Salto aplica 13,2; a vida lida depois sobe 1/s (regeneracao do Roblox)",
                   "- Garra a 7 studs com alvo: virou e errou (contato decide)",
                   "! Salto deitado: 0 aplicado (o lobo-alvo esquivou pelo proprio ReceberDano)",
                   "! nao testado: celular fisico, servidor publicado; Studio a 15 fps com 3 sessoes + captura"])
salvar(c, 15 * 8)
capitulo("Fim")
c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
d.text((80, 80), "Fim do lote", fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 56))
texto(d, 80, 180, ["Arquivos alterados: LoboKit_Cliente.luau e LoboKit_Servidor.luau (so o kit do Lobo).",
                   "Provisorio: anel 28 px / chao 20 px, cores, virada 45 graus em 0,15 s.",
                   "! captura ~8 quadros/s por janela", "Place NAO salvo; nada commitado."]); salvar(c, 15 * 4)
saida = os.path.join(OUT, "Lobo_mira_circular_ataques.mp4")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "15", "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "22", "-threads", "2", saida], check=True)
print("quadros", k[0], "seg", k[0] / 15); print("|".join("%g:%s" % c for c in caps)); shutil.rmtree(tmp)
