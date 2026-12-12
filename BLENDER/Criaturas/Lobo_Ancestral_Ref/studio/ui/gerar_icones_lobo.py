"""Gera os icones dos 5 poderes do Lobo Ancestral (02/12, lote botoes de poderes no celular) e, desde 12/12, Correr, Passo e Descer (HUD montado) como MASCARAS de alfa
128x128 (desenho vetorial em 512 px reduzido com antisserrilhado), comprime (RLE + base64) e escreve o ModuleScript
IconesLobo.luau. No jogo cada mascara vira um EditableImage branco; a cor vem de ImageColor3 (sem imagem externa,
sem publicar asset). Mesmo formato do IconesCrocodilo, desenhos proprios do Lobo.
Uso: python gerar_icones_lobo.py   (gera IconesLobo.luau e previa_icones_lobo.png na mesma pasta)"""
import math, base64, os
from PIL import Image, ImageDraw

S = 512; OUT = 128
AQUI = os.path.dirname(os.path.abspath(__file__))

def tela(): return Image.new("L", (S, S), 0)
def faixa(d, pts, e0, e1, val=255):
    """traco que afina de e0 a e1 ao longo de uma polilinha"""
    n = len(pts) - 1; ext, inn = [], []
    for i, (x, y) in enumerate(pts):
        a = pts[min(i + 1, n)]; b = pts[max(i - 1, 0)]
        dx, dy = a[0] - b[0], a[1] - b[1]; L = math.hypot(dx, dy) or 1
        nx, ny = -dy / L, dx / L; e = (e0 + (e1 - e0) * i / n) / 2
        ext.append((x + nx * e, y + ny * e)); inn.append((x - nx * e, y - ny * e))
    d.polygon(ext + inn[::-1], fill=val)
def bez(p0, p1, p2, n=40):
    return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0], (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]) for t in (i / n for i in range(n + 1))]

def garra():                        # tres rasgos de garra em diagonal, afinando
    im = tela(); d = ImageDraw.Draw(im)
    for k in range(3):
        o = (k - 1) * 105
        faixa(d, bez((150 + o, 70), (230 + o, 230), (330 + o, 450)), 18, 70)
    return im
def mordida():                      # mandibula aberta de frente: arcada de cima e de baixo com presas
    im = tela(); d = ImageDraw.Draw(im)
    d.chord((60, 40, 452, 300), 0, 180, fill=255); d.chord((110, 70, 402, 250), 0, 180, fill=0)
    d.chord((60, 250, 452, 500), 180, 360, fill=255); d.chord((110, 285, 402, 470), 180, 360, fill=0)
    for x, h in ((135, 95), (200, 60), (256, 50), (312, 60), (377, 95)):
        w = 34 if h > 70 else 26
        d.polygon([(x - w, 168), (x + w, 168), (x, 168 + h)], fill=255)
        d.polygon([(x - w, 370), (x + w, 370), (x, 370 - h * 0.8)], fill=255)
    return im
CABECA = [(0, 300), (25, 165), (85, 95), (105, 0), (165, 80), (225, 98), (275, 128), (395, 150), (412, 168), (395, 184),
          (330, 190), (300, 212), (235, 232), (150, 262), (140, 300)]   # lobo de perfil olhando para a direita
def cabeca(d, ang, esc, ox, oy, olho=True):
    c, s_ = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    T = lambda x, y: (ox + (x * c - y * s_) * esc, oy + (x * s_ + y * c) * esc)
    d.polygon([T(x, y) for x, y in CABECA], fill=255)
    if olho:
        ex, ey = T(238, 140); r = 13 * esc; d.ellipse((ex - r, ey - r, ex + r, ey + r), fill=0)
    return T
def investida():                    # cabeca de lobo baixa avancando + linhas de velocidade atras
    im = tela(); d = ImageDraw.Draw(im)
    cabeca(d, 8, 0.95, 105, 120)
    for y, x0, x1, e in ((190, 10, 120, 24), (275, 0, 135, 32), (360, 20, 140, 24)):
        faixa(d, [(x0, y), (x1, y)], e * 0.3, e)
    return im
def salto():                        # arco de salto alto terminando em garras (diferente da seta do pulo)
    im = tela(); d = ImageDraw.Draw(im)
    pts = bez((50, 470), (210, -60), (390, 300))
    faixa(d, pts, 6, 54)
    a = math.atan2(pts[-1][1] - pts[-4][1], pts[-1][0] - pts[-4][0])
    for da in (-0.6, 0, 0.6):       # tres garras na ponta do arco
        b = a + da; x0, y0 = pts[-1]
        faixa(d, [(x0, y0), (x0 + 70 * math.cos(b), y0 + 70 * math.sin(b)), (x0 + 108 * math.cos(b + 0.4), y0 + 108 * math.sin(b + 0.4))], 36, 4)
    return im
def uivo():                         # cabeca de lobo erguida uivando + ondas de som saindo do focinho
    im = tela(); d = ImageDraw.Draw(im)
    T = cabeca(d, -50, 1.0, 20, 430)
    nx, ny = T(412, 168)
    for r, e in ((50, 20), (92, 20), (134, 18)):
        d.arc((nx - r, ny - r, nx + r, ny + r), -95, 5, fill=255, width=e)
    return im

def pegada(d, cx, cy, e, ang=0):    # pegada de lobo: almofada + 4 dedos, girada (ang em graus, 0 = dedos para cima)
    c, s_ = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    T = lambda x, y: (cx + (x * c - y * s_) * e, cy + (x * s_ + y * c) * e)
    def oval(x, y, rx, ry):
        pts = [T(x + rx * math.cos(t / 20 * math.tau), y + ry * math.sin(t / 20 * math.tau)) for t in range(20)]
        d.polygon(pts, fill=255)
    oval(0, 30, 62, 52)
    for x, y in ((-68, -38), (-24, -78), (24, -78), (68, -38)):
        oval(x, y, 22, 30)
def correr():                       # 12/12 HUD montado: pegada inclinada para a frente + linhas de velocidade atras
    im = tela(); d = ImageDraw.Draw(im)
    pegada(d, 320, 270, 1.55, 60)
    for y, x0, x1, e in ((150, 20, 170, 22), (260, 0, 150, 30), (370, 30, 170, 22)):
        faixa(d, [(x0, y), (x1, y)], e * 0.3, e)
    return im
def passo():                        # 12/12 HUD montado: duas pegadas lado a lado + seta curta para o lado (passo lateral)
    im = tela(); d = ImageDraw.Draw(im)
    pegada(d, 150, 330, 0.95, 0); pegada(d, 360, 330, 0.95, 0)
    faixa(d, [(90, 110), (380, 110)], 34, 34)
    d.polygon([(370, 50), (470, 110), (370, 170)], fill=255)
    return im
def descer():                       # 12/12 HUD montado: seta grossa para baixo pousando numa linha de chao
    im = tela(); d = ImageDraw.Draw(im)
    d.rectangle((206, 40, 306, 250), fill=255)
    d.polygon([(110, 240), (402, 240), (256, 400)], fill=255)
    d.rounded_rectangle((70, 430, 442, 470), radius=20, fill=255)
    return im

ICONES = {"salto": salto, "uivo": uivo, "investida": investida, "mordida": mordida, "garra": garra, "correr": correr, "passo": passo, "descer": descer}

def rle(buf):
    out = bytearray(); i = 0
    while i < len(buf):
        v = buf[i]; n = 1
        while i + n < len(buf) and buf[i + n] == v and n < 255: n += 1
        out += bytes((n, v)); i += n
    return bytes(out)

linhas = ["-- IconesLobo (ModuleScript filho de LoboKit_Cliente) - 02/12 botoes dos poderes no celular.",
          "-- GERADO por studio/ui/gerar_icones_lobo.py (nao editar a mao). Mascaras de alfa %dx%d (16 niveis), RLE + base64." % (OUT, OUT),
          "-- Cada mascara vira um EditableImage BRANCO (a cor vem de ImageColor3). Sem imagem externa, nenhum asset enviado.",
          "local TAM = %d" % OUT, "local D = {"]
prev = Image.new("RGB", (len(ICONES) * 150 + 10, 330), (16, 24, 18))
for k, (nome, f) in enumerate(ICONES.items()):
    big = f(); m = big.resize((OUT, OUT), Image.LANCZOS)
    m = m.point(lambda v: min(255, round(v / 17) * 17))   # 16 niveis de alfa: corridas longas no RLE (~12 KB no total)
    linhas.append('\t%s = "%s",' % (nome, base64.b64encode(rle(m.tobytes())).decode()))
    prev.paste(Image.merge("RGB", (m, m, m)), (10 + k * 150, 10))
    # como fica no botao (56 px, fundo verde escuro, icone creme a 70%)
    bt = Image.new("RGB", (112, 112), (16, 24, 18)); dd = ImageDraw.Draw(bt)
    dd.ellipse((0, 0, 111, 111), fill=(30, 40, 34), outline=(150, 230, 150), width=4)
    ic = m.resize((76, 76), Image.LANCZOS); bt.paste(Image.new("RGB", (76, 76), (235, 240, 215)), (18, 18), ic)
    prev.paste(bt, (18 + k * 150, 170))
linhas += ["}", open(os.path.join(AQUI, "_decodificador.luau.txt"), encoding="utf-8").read()]
open(os.path.join(AQUI, "IconesLobo.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(linhas) + "\n")
prev.save(os.path.join(AQUI, "previa_icones_lobo.png"))
print("ok", os.path.getsize(os.path.join(AQUI, "IconesLobo.luau")), "bytes")
