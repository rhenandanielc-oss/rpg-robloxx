# Desenha os medalhões do menu em roda do Lobo Ancestral (madeira escura entalhada + aro de ferro envelhecido)
# e a plaquinha de nome. Saída: PNG 256x256 (medalhões) e 256x72 (placa) nesta pasta.
# Uso: python desenhar_icones.py
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops

AQUI = os.path.dirname(os.path.abspath(__file__))
S = 1024                      # desenha grande e reduz (bordas suaves)
rng = np.random.default_rng(7)

def ruido(w, h, escala, oit=4):
    out = np.zeros((h, w))
    amp = 1.0
    for o in range(oit):
        gw, gh = max(2, int(w / escala * 2 ** o)), max(2, int(h / escala * 2 ** o))
        g = rng.random((gh, gw))
        im = Image.fromarray((g * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
        out += np.asarray(im) / 255.0 * amp
        amp *= 0.5
    return out / out.max()

def madeira(w, h):
    y, x = np.mgrid[0:h, 0:w]
    n = ruido(w, h, 260)
    veio = np.sin(y * 0.055 + n * 7.0 + np.sin(x * 0.004) * 3) * 0.5 + 0.5   # veios finos na horizontal
    veio = veio ** 3                                                             # linhas escuras/claras marcadas
    fino = ruido(w, h, 6, 2)
    t = 0.55 * veio + 0.2 * fino + 0.25 * n
    escuro, claro = np.array([38, 25, 16]), np.array([96, 64, 38])
    rgb = escuro + (claro - escuro) * t[..., None]
    return Image.fromarray(rgb.clip(0, 255).astype(np.uint8), "RGB")

def ferro(w, h):
    n = ruido(w, h, 90)
    f = ruido(w, h, 10, 2)
    base = np.array([70, 70, 72]); fer = np.array([110, 72, 44])           # ferro + manchas de ferrugem
    mist = (n > 0.62).astype(float) * 0.55 + f * 0.25
    rgb = base * (0.75 + f[..., None] * 0.5) * (1 - mist[..., None]) + fer * mist[..., None]
    return Image.fromarray(rgb.clip(0, 255).astype(np.uint8), "RGB")

def circulo(r, c=S // 2):
    m = Image.new("L", (S, S), 0); ImageDraw.Draw(m).ellipse((c - r, c - r, c + r, c + r), fill=255); return m

def entalhe(base, mascara):
    """Símbolo entalhado: fundo escuro rebaixado + luz no lado de baixo + osso/latão gasto por cima."""
    sombra = ImageChops.offset(mascara.filter(ImageFilter.MaxFilter(15)), -16, -16).filter(ImageFilter.GaussianBlur(8))
    luz = ImageChops.offset(mascara.filter(ImageFilter.MaxFilter(9)), 14, 14).filter(ImageFilter.GaussianBlur(6))
    out = base.copy()
    out.paste(Image.new("RGB", (S, S), (14, 9, 6)), (0, 0), sombra.point(lambda v: int(v * 0.85)))
    out.paste(Image.new("RGB", (S, S), (170, 136, 92)), (0, 0), luz.point(lambda v: int(v * 0.6)))
    tinta = Image.new("RGB", (S, S), (222, 196, 150))
    gasto = Image.fromarray((ruido(S, S, 40, 3) * 80 + 175).clip(0, 255).astype(np.uint8))
    out.paste(tinta, (0, 0), ImageChops.multiply(mascara, gasto))
    return out

def medalhao(simbolo):
    c = S // 2
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    disco = madeira(S, S)
    # vinheta: borda da madeira mais escura
    y, x = np.mgrid[0:S, 0:S]; d = np.hypot(x - c, y - c) / (S * 0.42)
    vin = Image.fromarray((np.clip(1 - (d - 0.55) * 0.9, 0.45, 1) * 255).astype(np.uint8))
    disco = ImageChops.multiply(disco, Image.merge("RGB", (vin, vin, vin)))
    m = Image.new("L", (S, S), 0); simbolo(ImageDraw.Draw(m), c)
    disco = entalhe(disco, m)
    # aro de ferro com rebites
    aro = ferro(S, S)
    anel = ImageChops.subtract(circulo(int(S * 0.47)), circulo(int(S * 0.40)))
    img.paste(disco, (0, 0), circulo(int(S * 0.41)))
    img.paste(aro, (0, 0), anel)
    dr = ImageDraw.Draw(img)
    dr.ellipse((c - S * .47, c - S * .47, c + S * .47, c + S * .47), outline=(20, 18, 16, 255), width=10)
    dr.ellipse((c - S * .40, c - S * .40, c + S * .40, c + S * .40), outline=(18, 14, 10, 255), width=8)
    dr.arc((c - S * .455, c - S * .455, c + S * .455, c + S * .455), 200, 320, fill=(170, 165, 158, 200), width=6)   # brilho do ferro
    for k in range(8):
        a = math.radians(k * 45 + 22.5); rx, ry = c + math.cos(a) * S * .435, c + math.sin(a) * S * .435
        dr.ellipse((rx - 17, ry - 17, rx + 17, ry + 17), fill=(60, 58, 56, 255), outline=(18, 16, 14, 255), width=4)
        dr.ellipse((rx - 9, ry - 11, rx + 3, ry - 1), fill=(165, 160, 150, 255))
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

def placa():
    W, H = 1024, 288
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).rounded_rectangle((8, 8, W - 8, H - 8), 60, fill=255)
    wd = madeira(W, H)
    img.paste(wd, (0, 0), m)
    dr = ImageDraw.Draw(img)
    dr.rounded_rectangle((8, 8, W - 8, H - 8), 60, outline=(70, 68, 66, 255), width=22)
    dr.rounded_rectangle((8, 8, W - 8, H - 8), 60, outline=(18, 15, 12, 255), width=6)
    for x in (70, W - 70):
        dr.ellipse((x - 26, H // 2 - 26, x + 26, H // 2 + 26), fill=(62, 60, 58, 255), outline=(18, 16, 14, 255), width=5)
        dr.ellipse((x - 14, H // 2 - 16, x + 4, H // 2 - 2), fill=(170, 165, 155, 255))
    return img.resize((256, 72), Image.LANCZOS)

if __name__ == "__main__":
    for nome, f in [("sela", sela), ("lua", lua), ("fogueira", fogueira), ("frasco", frasco), ("fechar", fechar)]:
        medalhao(f).save(os.path.join(AQUI, f"icone_{nome}.png"))
    placa().save(os.path.join(AQUI, "placa_nome.png"))
    # folha para revisão
    fs = [Image.open(os.path.join(AQUI, f"icone_{n}.png")) for n in ("sela", "lua", "fogueira", "frasco", "fechar")]
    folha = Image.new("RGBA", (256 * 5 + 60, 256 + 110), (40, 46, 38, 255))
    for i, f in enumerate(fs): folha.paste(f, (10 + i * 268, 10), f)
    p = Image.open(os.path.join(AQUI, "placa_nome.png")); folha.paste(p, (10, 280), p)
    folha.save(os.path.join(AQUI, "folha_icones.png")); print("ok")
