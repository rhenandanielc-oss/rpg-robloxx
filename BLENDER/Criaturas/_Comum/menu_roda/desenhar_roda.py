# Gerador comum dos medalhões da roda de ações (MenuRodaAnimal) — lote "Roda comum dos animais" (11/12/2026).
# Mesmo desenho para todos; muda o TEMA (material do disco, do aro e cor do entalhe) e os símbolos de cada animal.
# Base: kit do Lobo Ancestral (madeira escura + aro de ferro). Os outros temas são PROPOSTAS: cada chat de criatura
# confirma o seu com o usuário antes de publicar (publicar imagens = autorização do usuário).
# Uso: python desenhar_roda.py                 -> prévia de todos os temas em previa/ (não publica nada)
#      python desenhar_roda.py <tema> <pasta>   -> icone_<simbolo>.png + placa_nome.png do tema na pasta
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops

AQUI = os.path.dirname(os.path.abspath(__file__))
S = 1024

def ruido(w, h, escala, oit=4, semente=7):
    rng = np.random.default_rng(semente)
    out = np.zeros((h, w)); amp = 1.0
    for o in range(oit):
        gw, gh = max(2, int(w / escala * 2 ** o)), max(2, int(h / escala * 2 ** o))
        g = rng.random((gh, gw))
        im = Image.fromarray((g * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
        out += np.asarray(im) / 255.0 * amp; amp *= 0.5
    return out / out.max()

def rgbimg(a): return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGB")

# ---- materiais do disco ----
def mat_madeira(w, h, escuro, claro):
    y, x = np.mgrid[0:h, 0:w]; n = ruido(w, h, 260)
    veio = (np.sin(y * 0.055 + n * 7.0 + np.sin(x * 0.004) * 3) * 0.5 + 0.5) ** 3
    t = 0.55 * veio + 0.2 * ruido(w, h, 6, 2) + 0.25 * n
    return rgbimg(np.array(escuro) + (np.array(claro) - np.array(escuro)) * t[..., None])

def mat_pedra(w, h, escuro, claro, veios=None):
    n = ruido(w, h, 120, 5, 11); f = ruido(w, h, 8, 2, 12)
    t = 0.6 * n + 0.4 * f
    rgb = np.array(escuro) + (np.array(claro) - np.array(escuro)) * t[..., None]
    if veios is not None:                                   # rachaduras brilhantes (brasa, gelo, magia)
        r = ruido(w, h, 70, 4, 13); linha = np.clip(1 - np.abs(r - 0.5) * 28, 0, 1) ** 2
        rgb = rgb * (1 - linha[..., None]) + np.array(veios) * linha[..., None]
    return rgbimg(rgb)

def mat_escamas(w, h, escuro, claro):
    y, x = np.mgrid[0:h, 0:w]; e = 70.0
    lin = (y / (e * 0.75)).astype(int); xx = x + (lin % 2) * e / 2
    cx = (np.floor(xx / e) + 0.5) * e - (lin % 2) * e / 2; cy = (lin + 0.5) * e * 0.75
    d = np.hypot(x - cx, (y - cy) * 1.25) / (e * 0.55)
    t = np.clip(1 - d, 0, 1) * 0.7 + ruido(w, h, 30, 3, 14) * 0.3
    return rgbimg(np.array(escuro) + (np.array(claro) - np.array(escuro)) * t[..., None])

def mat_couro(w, h, escuro, claro):
    t = ruido(w, h, 18, 3, 15) * 0.5 + ruido(w, h, 200, 3, 16) * 0.5
    return rgbimg(np.array(escuro) + (np.array(claro) - np.array(escuro)) * t[..., None])

# ---- aro (metal/osso/gelo) ----
def mat_aro(w, h, base, mancha, brilho_mancha=0.55):
    n = ruido(w, h, 90, 4, 21); f = ruido(w, h, 10, 2, 22)
    mist = (n > 0.62).astype(float) * brilho_mancha + f * 0.25
    rgb = np.array(base) * (0.75 + f[..., None] * 0.5) * (1 - mist[..., None]) + np.array(mancha) * mist[..., None]
    return rgbimg(rgb)

# ---- temas (propostas; o Lobo é o aprovado) ----
TEMAS = {
    "lobo":      dict(disco=("madeira", (38, 25, 16), (96, 64, 38)), aro=((70, 70, 72), (110, 72, 44)), tinta=(222, 196, 150), rebite=(60, 58, 56)),
    "fogo":      dict(disco=("pedra", (26, 20, 18), (70, 52, 44), (255, 120, 30)), aro=((48, 40, 36), (150, 60, 20)), tinta=(255, 176, 90), rebite=(40, 34, 30)),
    "glacial":   dict(disco=("pedra", (60, 90, 115), (170, 205, 225), (235, 250, 255)), aro=((150, 158, 168), (210, 225, 240)), tinta=(240, 250, 255), rebite=(170, 178, 188)),
    "sombrio":   dict(disco=("pedra", (14, 10, 20), (46, 36, 60), (170, 90, 255)), aro=((40, 36, 48), (100, 60, 150)), tinta=(205, 160, 255), rebite=(34, 30, 40)),
    "wyvern":    dict(disco=("pedra", (40, 44, 48), (88, 94, 98)), aro=((120, 90, 50), (70, 100, 80)), tinta=(226, 200, 140), rebite=(100, 76, 44)),
    "urso":      dict(disco=("madeira", (70, 48, 28), (140, 104, 66)), aro=((70, 50, 34), (40, 28, 20)), tinta=(240, 222, 186), rebite=(58, 52, 46)),
    "crocodilo": dict(disco=("escamas", (34, 46, 30), (92, 112, 70)), aro=((92, 82, 50), (60, 100, 80)), tinta=(222, 214, 160), rebite=(84, 74, 46)),
    "leao":      dict(disco=("pedra", (150, 110, 60), (222, 186, 120)), aro=((190, 150, 60), (240, 210, 120)), tinta=(255, 236, 170), rebite=(170, 130, 50)),
    "bufalo":    dict(disco=("couro", (60, 38, 24), (120, 80, 50)), aro=((206, 190, 160), (150, 130, 100)), tinta=(240, 226, 196), rebite=(110, 96, 80)),
    "cerbero":   dict(disco=("pedra", (22, 16, 16), (62, 44, 40), (220, 50, 30)), aro=((56, 50, 50), (120, 30, 20)), tinta=(255, 150, 110), rebite=(44, 38, 38)),
}

def disco_de(tema, w=S, h=S):
    t = TEMAS[tema]["disco"]
    if t[0] == "madeira": return mat_madeira(w, h, t[1], t[2])
    if t[0] == "escamas": return mat_escamas(w, h, t[1], t[2])
    if t[0] == "couro": return mat_couro(w, h, t[1], t[2])
    return mat_pedra(w, h, t[1], t[2], t[3] if len(t) > 3 else None)

def circulo(r, c=S // 2):
    m = Image.new("L", (S, S), 0); ImageDraw.Draw(m).ellipse((c - r, c - r, c + r, c + r), fill=255); return m

def entalhe(base, mascara, tinta):
    sombra = ImageChops.offset(mascara.filter(ImageFilter.MaxFilter(15)), -16, -16).filter(ImageFilter.GaussianBlur(8))
    luz = ImageChops.offset(mascara.filter(ImageFilter.MaxFilter(9)), 14, 14).filter(ImageFilter.GaussianBlur(6))
    out = base.copy()
    out.paste(Image.new("RGB", (S, S), (14, 9, 6)), (0, 0), sombra.point(lambda v: int(v * 0.85)))
    out.paste(Image.new("RGB", (S, S), tuple(int(c * 0.7) for c in tinta)), (0, 0), luz.point(lambda v: int(v * 0.6)))
    gasto = Image.fromarray((ruido(S, S, 40, 3) * 80 + 175).clip(0, 255).astype(np.uint8))
    out.paste(Image.new("RGB", (S, S), tinta), (0, 0), ImageChops.multiply(mascara, gasto))
    return out

def medalhao(tema, simbolo):
    T = TEMAS[tema]; c = S // 2
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    disco = disco_de(tema)
    y, x = np.mgrid[0:S, 0:S]; d = np.hypot(x - c, y - c) / (S * 0.42)
    vin = Image.fromarray((np.clip(1 - (d - 0.55) * 0.9, 0.45, 1) * 255).astype(np.uint8))
    disco = ImageChops.multiply(disco, Image.merge("RGB", (vin, vin, vin)))
    m = Image.new("L", (S, S), 0); simbolo(ImageDraw.Draw(m), c)
    disco = entalhe(disco, m, T["tinta"])
    aro = mat_aro(S, S, *T["aro"])
    anel = ImageChops.subtract(circulo(int(S * 0.47)), circulo(int(S * 0.40)))
    img.paste(disco, (0, 0), circulo(int(S * 0.41))); img.paste(aro, (0, 0), anel)
    dr = ImageDraw.Draw(img)
    dr.ellipse((c - S * .47, c - S * .47, c + S * .47, c + S * .47), outline=(20, 18, 16, 255), width=10)
    dr.ellipse((c - S * .40, c - S * .40, c + S * .40, c + S * .40), outline=(18, 14, 10, 255), width=8)
    dr.arc((c - S * .455, c - S * .455, c + S * .455, c + S * .455), 200, 320, fill=(200, 196, 188, 200), width=6)
    for k in range(8):
        a = math.radians(k * 45 + 22.5); rx, ry = c + math.cos(a) * S * .435, c + math.sin(a) * S * .435
        dr.ellipse((rx - 17, ry - 17, rx + 17, ry + 17), fill=T["rebite"] + (255,), outline=(18, 16, 14, 255), width=4)
        dr.ellipse((rx - 9, ry - 11, rx + 3, ry - 1), fill=(190, 186, 176, 255))
    return img.resize((256, 256), Image.LANCZOS)

# ---- símbolos (desenhados na máscara, centro c) ----
def sela(d, c):
    # sela vista de lado: patilha atras (esq.), assento fundo, cabecote com pito na frente (dir.), aba e estribo
    topo = [(c - 250, c - 200), (c - 205, c - 215), (c - 175, c - 120), (c - 90, c - 70), (c + 30, c - 70),
            (c + 120, c - 110), (c + 165, c - 190), (c + 215, c - 185), (c + 205, c - 90), (c + 175, c - 20)]
    base = [(c + 175, c - 20), (c + 60, c + 15), (c - 120, c + 15), (c - 230, c - 30)]
    d.polygon(topo + base, fill=255)
    d.ellipse((c + 150, c - 250, c + 240, c - 165), fill=255)                                # pito
    d.rounded_rectangle((c - 170, c - 20, c + 110, c + 110), 40, fill=255)                   # aba (saia)
    d.line([(c - 120, c + 55), (c + 70, c + 55)], fill=0, width=14)                          # costura da aba
    d.rectangle((c - 40, c + 100, c - 5, c + 175), fill=255)                                 # loro
    d.polygon([(c - 95, c + 260), (c - 70, c + 170), (c + 30, c + 170), (c + 55, c + 260)], fill=255)  # estribo
    d.polygon([(c - 60, c + 235), (c - 45, c + 195), (c + 5, c + 195), (c + 20, c + 235)], fill=0)

def lua(d, c):
    d.ellipse((c - 220, c - 220, c + 220, c + 220), fill=255)
    d.ellipse((c - 120, c - 270, c + 290, c + 140), fill=0)
    for (x, y, r) in [(c + 150, c + 130, 38), (c + 60, c - 10, 24), (c + 200, c - 120, 22)]:
        d.polygon([(x, y - r * 2), (x + r * .5, y - r * .5), (x + r * 2, y), (x + r * .5, y + r * .5),
                   (x, y + r * 2), (x - r * .5, y + r * .5), (x - r * 2, y), (x - r * .5, y - r * .5)], fill=255)

def fogueira(d, c):
    def chama(cx, by, w, h):
        pts = []
        for i in range(41):
            t = i / 40 * math.pi * 2
            x = math.sin(t) * w * (0.55 + 0.45 * math.cos(t / 2) ** 2)
            y = -((1 - math.cos(t)) / 2) ** 0.8 * h
            pts.append((cx + x * (1 - (-y / h) * 0.85), by + y))
        d.polygon(pts, fill=255)
    chama(c, c + 110, 150, 360); chama(c - 120, c + 120, 80, 200); chama(c + 120, c + 120, 80, 220)
    d.polygon([(c - 80, c + 40), (c, c - 90), (c + 70, c + 40)], fill=0)                    # vão no meio da chama
    for s in (-1, 1):
        d.line([(c - 230 * s, c + 230), (c + 230 * s, c + 130)], fill=255, width=60)          # toras cruzadas
        d.ellipse((c - 230 * s - 34, c + 196, c - 230 * s + 34, c + 264), fill=255)

def frasco(d, c):
    d.ellipse((c - 190, c - 70, c + 190, c + 270), fill=255)                                 # bojo
    d.rectangle((c - 62, c - 220, c + 62, c - 30), fill=255)                                 # gargalo
    d.rounded_rectangle((c - 95, c - 275, c + 95, c - 205), 18, fill=255)                    # rolha
    d.ellipse((c - 150, c - 30, c + 150, c + 230), fill=0)                                   # vidro (vazio)
    d.chord((c - 150, c - 30, c + 150, c + 230), 15, 165, fill=255)                          # líquido
    d.ellipse((c - 110, c + 10, c - 60, c + 70), fill=255)                                   # bolha/reflexo

def fechar(d, c):
    for s in (-1, 1):
        d.line([(c - 190, c - 190 * s), (c + 190, c + 190 * s)], fill=255, width=95)
    for (x, y) in [(c - 190, c - 190), (c + 190, c + 190), (c - 190, c + 190), (c + 190, c - 190)]:
        d.ellipse((x - 47, y - 47, x + 47, y + 47), fill=255)


def placa(tema):
    T = TEMAS[tema]; W, H = 1024, 288
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).rounded_rectangle((8, 8, W - 8, H - 8), 60, fill=255)
    img.paste(disco_de(tema, W, H), (0, 0), m)
    dr = ImageDraw.Draw(img)
    dr.rounded_rectangle((8, 8, W - 8, H - 8), 60, outline=tuple(T["aro"][0]) + (255,), width=22)
    dr.rounded_rectangle((8, 8, W - 8, H - 8), 60, outline=(18, 15, 12, 255), width=6)
    for x in (70, W - 70):
        dr.ellipse((x - 26, H // 2 - 26, x + 26, H // 2 + 26), fill=T["rebite"] + (255,), outline=(18, 16, 14, 255), width=5)
        dr.ellipse((x - 14, H // 2 - 16, x + 4, H // 2 - 2), fill=(190, 186, 176, 255))
    return img.resize((256, 72), Image.LANCZOS)

SIMBOLOS = {"sela": sela, "lua": lua, "fogueira": fogueira, "frasco": frasco, "fechar": fechar}

def gerar(tema, pasta):
    os.makedirs(pasta, exist_ok=True)
    for nome, f in SIMBOLOS.items(): medalhao(tema, f).save(os.path.join(pasta, f"icone_{nome}.png"))
    placa(tema).save(os.path.join(pasta, "placa_nome.png"))

if __name__ == "__main__":
    if len(sys.argv) >= 3:
        gerar(sys.argv[1], sys.argv[2]); print("ok", sys.argv[1]); sys.exit()
    # prévia: uma linha por tema (sela, lua, fechar + placa), sem publicar nada
    linhas = list(TEMAS)
    folha = Image.new("RGBA", (150 * 3 + 170 + 30, 160 * len(linhas) + 10), (34, 38, 32, 255))
    dr = ImageDraw.Draw(folha)
    for i, t in enumerate(linhas):
        for k, s in enumerate(("sela", "lua", "fechar")):
            im = medalhao(t, SIMBOLOS[s]).resize((140, 140), Image.LANCZOS); folha.paste(im, (10 + k * 150, 10 + i * 160), im)
        p = placa(t).resize((160, 45), Image.LANCZOS); folha.paste(p, (470, 50 + i * 160), p)
        dr.text((470, 110 + i * 160), t, fill=(240, 230, 200, 255))
    os.makedirs(os.path.join(AQUI, "previa"), exist_ok=True)
    folha.save(os.path.join(AQUI, "previa", "folha_temas.png")); print("ok previa")
