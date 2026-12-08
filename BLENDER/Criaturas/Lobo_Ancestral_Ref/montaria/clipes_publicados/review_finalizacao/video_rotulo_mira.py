# Video do lote corretivo "rotulo da mira" (item 2 da mira em alvos reais), 07/12/2026.
# Uso: python video_rotulo_mira.py PASTA_CAPTURAS PASTA_SAIDA RAIZ_REPO
# capR1 = depois, Jogador 2 deitado; capR3 = depois, os dois em pe (camera do J2 de lado); capM2 = antes (r1). J0 = Jogador 1 (alvo), J1 = Jogador 2.
import os, sys, subprocess, shutil, json
from PIL import Image, ImageDraw, ImageFont
CAP, OUT, RAIZ = sys.argv[1], sys.argv[2], sys.argv[3]
W, H = 1920, 1080
FT = ImageFont.truetype("arialbd.ttf", 40); F = ImageFont.truetype("arial.ttf", 25); FB = ImageFont.truetype("arialbd.ttf", 32); FS = ImageFont.truetype("arial.ttf", 24)
def Q(p): return sorted((int(f[:-4]) / 1000, os.path.join(p, f)) for f in os.listdir(p) if f.endswith(".jpg"))
R = {(s, j): Q(os.path.join(CAP, s, j)) for s in ("capR1", "capR3", "capM2") for j in ("J0", "J1")}
C = {"pe1": (197, 130, 353, 452), "pe2": (197, 100, 353, 418), "dei1": (116, 212, 434, 370), "dei2": (114, 178, 438, 342)}
def fr(s, j, t, crop):
    x = min(R[(s, j)], key=lambda a: abs(a[0] - t)); return Image.open(x[1]).convert("RGB").crop(C[crop])
def fit(im, w, h): s = min(w / im.width, h / im.height); return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
tmp = os.path.join(OUT, "_q_rot"); shutil.rmtree(tmp, ignore_errors=True); os.makedirs(tmp); k = [0]; caps = []
def salvar(im, n=1):
    for _ in range(n): im.save(os.path.join(tmp, "q%05d.jpg" % k[0]), quality=88); k[0] += 1
def capitulo(nome): caps.append((round(k[0] / 15, 1), nome))
def texto(d, x, y, linhas):
    for l in linhas:
        av = l.startswith("!"); ok = l.startswith("+"); mau = l.startswith("-")
        cor = (255, 190, 120) if av else (140, 235, 140) if ok else (255, 130, 120) if mau else (235, 235, 235)
        d.text((x, y), l.lstrip("!+- "), fill=cor, font=FS if av else F); y += 32 if av else 42
def topo(d, t): d.rectangle((0, 0, W, 64), fill=(32, 60, 36)); d.text((24, 12), t, fill=(255, 235, 120), font=FT)
def quadro(titulo, s, t, linhas, p2pe):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im); topo(d, titulo)
    if p2pe:   # os dois em pe: J2 (grande) a esquerda, J1 ao lado, texto a direita
        b = fit(fr(s, "J1", t, "pe2"), 520, 960); im.paste(b, (24, 72)); d.text((30, 72 + b.height + 2), "JOGADOR 2 em pe (escolhe)", fill=(255, 255, 255), font=FS)
        a = fit(fr(s, "J0", t, "pe1"), 420, 860); im.paste(a, (570, 72)); d.text((576, 72 + a.height + 2), "JOGADOR 1 em pe (alvo)", fill=(255, 255, 255), font=FS)
        texto(d, 1030, 100, linhas)
    else:      # J2 deitado (grande) em cima, J1 deitado embaixo
        b = fit(fr(s, "J1", t, "dei2"), 1200, 600); im.paste(b, (24, 72)); d.text((30, 72 + b.height + 2), "JOGADOR 2 deitado (escolhe e salta por toque)", fill=(255, 255, 255), font=FS)
        a = fit(fr(s, "J0", t, "dei1"), 640, 330); im.paste(a, (24, 72 + b.height + 36)); d.text((30, 72 + b.height + 36 + a.height + 2), "JOGADOR 1 (alvo)", fill=(255, 255, 255), font=FS)
        texto(d, 1250, 100, linhas)  # coluna da direita
    d.text((W - 320, H - 30), "servidor %.2f" % t, fill=(150, 150, 150), font=FS)
    return im
def trecho(titulo, s, a, b, linhas, p2pe=False, vel=1.0):
    t = a
    while t <= b: salvar(quadro(titulo + ("   (camera lenta x%.2f)" % vel if vel < 1 else ""), s, t, linhas, p2pe)); t += vel / 15
def antes_depois(titulo, pares, linhas, seg=6):
    im = Image.new("RGB", (W, H), (18, 20, 18)); d = ImageDraw.Draw(im); topo(d, titulo); x = 24
    for rot, (s, j, t, crop) in pares:
        p = fit(fr(s, j, t, crop), 440, 740) if crop.startswith("pe") else fit(fr(s, j, t, crop), 800, 450)
        im.paste(p, (x, 120)); d.text((x, 78), rot, fill=(255, 235, 120), font=FB); x += max(p.width, 520) + 40
    texto(d, 24, H - 150, linhas)
    salvar(im, 15 * seg)
INT = "! posicoes e camera do J2 por script; escolha e Salto = toque real do J2"
B1, B3, B0 = 1796669000, 1796671600, 1796668000
ref = fit(Image.open(os.path.join(RAIZ, "REFERENCIAS/floresta-ancestral/lobo-ancestral/lobo-ancestral-referencia.png")).convert("RGB"), 520, 420)
capitulo("Abertura: antes x depois")
c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
d.text((80, 80), "Lobo Ancestral - rotulo da mira (lote corretivo)", fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 56))
texto(d, 80, 180, ["1 - Alvo visivel: rotulo acima da silhueta do lobo (antes: enterrado no corpo)",
                   "2 - Alvo atras de obstaculo: contorno e rotulo ficam ocultos; so o aviso generico 'Alvo sem visao' na tela",
                   "3 - Conferencia: lobo, cavaleiro, parede, zona segura, PvP desligado; deitado e em pe (os dois jogadores)",
                   "! referencia visual (dir.) nao cria regra de mira"])
c.paste(ref, (W - ref.width - 60, H - ref.height - 40)); salvar(c, 15 * 5)
antes_depois("Antes x depois - lobo selecionado (Jogador 2 em pe)", [("ANTES: sem rotulo visivel", ("capM2", "J1", B0 + 146.0, "pe2")), ("DEPOIS: 'Alvo: Lobo_Ancestral' acima", ("capR3", "J1", B3 + 29.0, "pe2"))],
             ["- antes: o rotulo ficava 2,5 studs acima do pe (dentro do corpo)", "+ depois: 1,5 stud acima do topo visivel (Y 9,99; cavaleiro 11,3)"])
antes_depois("Antes x depois - alvo atras da parede", [("ANTES: nada indica 'sem visao'", ("capM2", "J1", B0 + 180.5, "pe2")), ("DEPOIS: aviso 'Alvo sem visao'", ("capR3", "J1", B3 + 59.5, "pe2"))],
             ["- antes: o rotulo cinza ficava escondido pela parede junto com o alvo", "+ depois: rotulo/contorno continuam ocultos (sem vazar) e a tela mostra so o aviso generico"])
capitulo("Item 1 - Alvo visivel")
trecho("1 - Lobo e cavaleiro (deitado)", "capR1", B1 + 939.5, B1 + 958.0, ["+ toque no lobo: rotulo 'Alvo: Lobo_Ancestral' acima do lobo", "+ Salto acerta o lobo (400 -> 386,8)", "+ toque no cavaleiro: 'Alvo: Player1' acima da cabeca", "+ Salto acerta o cavaleiro (100 -> 87,8)", INT])
trecho("1 - Lobo em pe", "capR3", B3 + 135.0, B3 + 142.0, ["+ toque no lobo: rotulo acima da silhueta, legivel", "+ Salto acerta o lobo (400 -> 386,8)", INT], p2pe=True)
trecho("1 - Cavaleiro em pe", "capR3", B3 + 163.5, B3 + 171.0, ["+ toque no cavaleiro: 'Alvo: Player1' acima da cabeca", "+ Salto acerta o cavaleiro (100 -> 97,9)", INT], p2pe=True)
trecho("1 - Troca de alvo em pe", "capR3", B3 + 25.5, B3 + 36.0, ["+ lobo -> cavaleiro -> lobo: so um rotulo por vez", "+ o rotulo antigo some na troca", INT], p2pe=True)
capitulo("Item 2 - Alvo atras de obstaculo")
trecho("2 - Parede (deitado)", "capR1", B1 + 968.5, B1 + 977.0, ["parede de TESTE aparece entre os lobos", "+ contorno e rotulo do mundo ficam OCULTOS (nao vazam)", "+ tela: aviso generico 'Alvo sem visao' (sem nome)", "+ Salto: servidor recusa 'sem linha de visao'", "+ parede removida: aviso some", "! parede criada por script"])
trecho("2 - Parede (deitado)", "capR1", B1 + 973.0, B1 + 975.0, ["camera lenta do aviso e da recusa"], vel=0.25)
trecho("2 - Parede (em pe)", "capR3", B3 + 36.5, B3 + 44.0, ["+ parede: contorno e rotulo ocultos; aviso 'Alvo sem visao'", "+ aviso no alto, sem cobrir painel nem botoes", "+ parede removida: aviso some, rotulo volta", "! parede criada por script"], p2pe=True)
trecho("2 - Parede + Salto (em pe)", "capR3", B3 + 54.5, B3 + 63.0, ["+ Salto: servidor recusa 'sem linha de visao'", "+ toque no vazio: destrava e o aviso some", "! parede criada por script"], p2pe=True)
trecho("2 - Parede + Salto (em pe)", "capR3", B3 + 58.0, B3 + 59.6, ["camera lenta da recusa"], p2pe=True, vel=0.25)
trecho("2 - Perder o alvo limpa o aviso", "capR1", B1 + 996.0, B1 + 1002.5, ["+ com a parede: aviso ligado", "+ toque no vazio: 'destravou' e o aviso some"])
capitulo("Item 3 - Protegidos e regressao")
trecho("3 - Zona segura e PvP desligado (deitado)", "capR1", B1 + 980.0, B1 + 995.0, ["+ zona segura: rotulo cinza 'Lobo_Ancestral - zona segura'; recusa do servidor", "+ PvP desligado: rotulo cinza 'Lobo_Ancestral - PvP desligado'; recusa", "+ nenhum dano", "! zona e PvP alternados por script"], vel=1.5)
trecho("3 - Zona segura e PvP desligado (em pe)", "capR3", B3 + 44.0, B3 + 54.5, ["+ zona segura e PvP desligado: rotulo cinza + motivo", "! zona e PvP alternados por script"], p2pe=True)
capitulo("Fim")
c = Image.new("RGB", (W, H), (14, 26, 16)); d = ImageDraw.Draw(c)
d.text((80, 80), "Fim do lote corretivo", fill=(255, 235, 120), font=ImageFont.truetype("arialbd.ttf", 56))
texto(d, 80, 180, ["Arquivo alterado: LoboKit_Cliente.luau (so o cliente do Lobo).",
                   "Nao testado: celular fisico, servidor publicado.",
                   "! captura ~7 quadros/s por janela", "Place NAO salvo; nada commitado."]); salvar(c, 15 * 4)
saida = os.path.join(OUT, "Lobo_rotulo_mira_corretivo.mp4")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "15", "-i", os.path.join(tmp, "q%05d.jpg"), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "22", "-threads", "2", saida], check=True)
print("quadros", k[0], "seg", k[0] / 15); print("|".join("%g:%s" % c for c in caps)); shutil.rmtree(tmp)
