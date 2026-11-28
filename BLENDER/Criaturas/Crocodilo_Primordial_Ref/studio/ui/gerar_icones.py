"""Gera os icones do HUD do Crocodilo (28/11) como MASCARAS de alfa 128x128 (desenho vetorial em 512 px, reduzido
com antisserrilhado), comprime (RLE + base64) e escreve o ModuleScript IconesCrocodilo.luau. No jogo cada mascara vira
um EditableImage branco; a cor vem de ImageColor3/UIGradient (sem imagem externa, sem publicar asset).
Uso: python gerar_icones.py   (gera IconesCrocodilo.luau e a prancha previa_icones.png na mesma pasta)"""
import math, base64, os
from PIL import Image, ImageDraw, ImageFilter

S = 512; OUT = 128
AQUI = os.path.dirname(os.path.abspath(__file__))

def tela(): return Image.new("L", (S, S), 0)
def onda(d, y, amp, per, esp, x0=40, x1=472, fase=0.0, val=255):
    pts = [(x, y + amp * math.sin((x / per) * 2 * math.pi + fase)) for x in range(x0, x1 + 1, 4)]
    d.line(pts, fill=val, width=esp, joint="curve")
    for p in (pts[0], pts[-1]): d.ellipse((p[0] - esp / 2, p[1] - esp / 2, p[0] + esp / 2, p[1] + esp / 2), fill=val)
def arco_grosso(d, cx, cy, r, a0, a1, e0, e1, val=255, n=60):
    """faixa curva que afina de e0 a e1 (angulos em graus)"""
    ext, inn = [], []
    for i in range(n + 1):
        t = i / n; a = math.radians(a0 + (a1 - a0) * t); e = e0 + (e1 - e0) * t
        ext.append((cx + (r + e / 2) * math.cos(a), cy + (r + e / 2) * math.sin(a)))
        inn.append((cx + (r - e / 2) * math.cos(a), cy + (r - e / 2) * math.sin(a)))
    d.polygon(ext + inn[::-1], fill=val)
def seta(d, x0, y0, x1, y1, esp, cab, val=255):
    d.line((x0, y0, x1, y1), fill=val, width=esp)
    a = math.atan2(y1 - y0, x1 - x0)
    p = [(x1 + cab * math.cos(a), y1 + cab * math.sin(a)),
         (x1 + cab * math.cos(a + 2.4), y1 + cab * math.sin(a + 2.4)),
         (x1 + cab * math.cos(a - 2.4), y1 + cab * math.sin(a - 2.4))]
    d.polygon(p, fill=val)

def mordida():                      # cabeca de crocodilo de perfil, boca aberta, dentes
    im = tela(); d = ImageDraw.Draw(im)
    sup = [(60, 250), (130, 150), (250, 112), (380, 120), (470, 150), (480, 178), (360, 196), (250, 214), (150, 240)]
    inf = [(60, 262), (150, 280), (260, 318), (380, 350), (462, 372), (452, 398), (330, 400), (200, 380), (110, 340), (64, 300)]
    d.polygon(sup, fill=255); d.polygon(inf, fill=255)
    d.ellipse((40, 222, 120, 302), fill=255)                                  # articulacao
    d.polygon([(150, 150), (210, 100), (260, 120), (210, 150)], fill=255)     # sobrancelha / olho
    for x in range(180, 470, 42):                                             # dentes de cima (para baixo)
        yb = 198 + (x - 180) * -0.02 * 0 + (250 - 198) * (1 - (x - 150) / 330) * 0.15
        yb = 214 - (x - 150) * 0.06
        d.polygon([(x - 13, yb - 6), (x + 13, yb - 6), (x, yb + 44)], fill=255)
    for x in range(200, 460, 42):                                             # dentes de baixo (para cima)
        yb = 300 + (x - 150) * 0.18
        d.polygon([(x - 13, yb + 6), (x + 13, yb + 6), (x + 3, yb - 42)], fill=255)
    d.ellipse((196, 128, 232, 160), fill=0)                                   # olho vazado
    d.ellipse((208, 134, 222, 156), fill=255)                                 # pupila em fenda
    return im
def bezier(p0, p1, p2, t):
    return ((1-t)**2*p0[0]+2*(1-t)*t*p1[0]+t*t*p2[0], (1-t)**2*p0[1]+2*(1-t)*t*p1[1]+t*t*p2[1])
def traco_bezier(d, p0, p1, p2, e0, e1, val=255, n=48, espinhos=0, esp_tam=0, lado=1):
    """traco grosso que afina ao longo de uma curva; espinhos opcionais do lado de cima (esquerda do sentido)"""
    ce, cd, topo = [], [], []
    for i in range(n + 1):
        t = i / n; x, y = bezier(p0, p1, p2, t); x2, y2 = bezier(p0, p1, p2, min(1, t + 1e-3))
        if t >= 1: x2, y2 = x + (x - bezier(p0, p1, p2, t - 1e-3)[0]), y + (y - bezier(p0, p1, p2, t - 1e-3)[1])
        dx, dy = x2 - x, y2 - y; L = math.hypot(dx, dy) or 1; nx, ny = -dy / L, dx / L
        e = (e0 + (e1 - e0) * t) / 2
        ce.append((x + nx * e, y + ny * e)); cd.append((x - nx * e, y - ny * e)); topo.append((x, y, nx, ny, e, dx / L, dy / L))
    d.polygon(ce + cd[::-1], fill=val)
    for k in range(espinhos):
        x, y, nx, ny, e, tx, ty = topo[int((k + 0.5) / espinhos * n)]; nx, ny = nx * lado, ny * lado
        s_ = esp_tam * (1 - 0.6 * k / max(1, espinhos))
        bx, by = x + nx * e * 0.8, y + ny * e * 0.8
        d.polygon([(bx - tx * s_ * 0.7, by - ty * s_ * 0.7), (bx + tx * s_ * 0.7, by + ty * s_ * 0.7), (bx + nx * s_ * 1.3 + tx * s_ * 0.4, by + ny * s_ * 1.3 + ty * s_ * 0.4)], fill=val)
def bote():                         # corpo saindo da agua em arco, cabeca de boca aberta na frente
    im = tela(); d = ImageDraw.Draw(im)
    traco_bezier(d, (70, 430), (150, 150), (330, 190), 40, 96)               # corpo em arco (afina para tras)
    cab = [(300, 150), (440, 70), (490, 74), (492, 96), (360, 200)]           # mandibula de cima
    cai = [(330, 222), (460, 176), (500, 186), (494, 206), (360, 256)]        # mandibula de baixo
    d.polygon(cab, fill=255); d.polygon(cai, fill=255)
    for x in range(370, 480, 28):
        y = 170 - (x - 370) * 0.62
        d.polygon([(x - 9, y - 2), (x + 9, y - 8), (x + 2, y + 28)], fill=255)
        y2 = 230 - (x - 370) * 0.36
        d.polygon([(x - 9, y2 + 4), (x + 9, y2 + 2), (x + 4, y2 - 26)], fill=255)
    d.ellipse((300, 130, 336, 166), fill=0)
    onda(d, 450, 16, 140, 28, 20, 300)
    for (x, y, r) in ((150, 440, 16), (40, 380, 14), (110, 360, 10), (200, 395, 9)):
        d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return im
def mergulho():                     # olhos e focinho sobre a linha d'agua, bolhas embaixo
    im = tela(); d = ImageDraw.Draw(im)
    d.pieslice((70, 150, 230, 310), 180, 360, fill=255)                       # olho E
    d.pieslice((250, 150, 410, 310), 180, 360, fill=255)                      # olho D
    d.ellipse((128, 186, 172, 228), fill=0); d.ellipse((143, 190, 157, 226), fill=255)
    d.ellipse((308, 186, 352, 228), fill=0); d.ellipse((323, 190, 337, 226), fill=255)
    d.rounded_rectangle((400, 206, 476, 236), 14, fill=255)                   # ponta do focinho
    onda(d, 252, 14, 120, 30, 34, 478)
    onda(d, 318, 12, 120, 22, 60, 452, fase=1.6)
    for (x, y, r) in ((180, 400, 22), (250, 450, 15), (300, 392, 11)):        # bolhas (aneis)
        d.ellipse((x - r, y - r, x + r, y + r), outline=255, width=10)
    return im
def emergir():                      # seta para cima saindo da agua
    im = tela(); d = ImageDraw.Draw(im)
    seta(d, 256, 400, 256, 150, 64, 110)
    onda(d, 376, 16, 130, 30, 36, 476)
    onda(d, 444, 12, 130, 22, 70, 442, fase=1.6)
    for (x, y, r) in ((120, 250, 16), (392, 220, 12), (110, 170, 9)):
        d.ellipse((x - r, y - r, x + r, y + r), outline=255, width=9)
    return im
def cauda():                        # cauda com espinhos em curva varrendo + rastros do movimento
    im = tela(); d = ImageDraw.Draw(im)
    traco_bezier(d, (60, 300), (300, 520), (470, 160), 120, 14, espinhos=7, esp_tam=40, lado=-1)
    for (r, a0, a1, e) in ((150, 200, 250, 22), (215, 205, 245, 16)):
        arco_grosso(d, 400, 380, r, a0, a1, e, 4)
    return im
def correr():
    im = tela(); d = ImageDraw.Draw(im)
    for x0 in (150, 290):
        d.polygon([(x0, 120), (x0 + 70, 120), (x0 + 170, 256), (x0 + 70, 392), (x0, 392), (x0 + 100, 256)], fill=255)
    for (y, l) in ((190, 90), (256, 120), (322, 90)):
        d.rounded_rectangle((40, y - 12, 40 + l, y + 12), 12, fill=255)
    return im
def descer():
    im = tela(); d = ImageDraw.Draw(im)
    seta(d, 256, 70, 256, 300, 70, 120)
    d.rounded_rectangle((70, 420, 442, 462), 20, fill=255)
    return im
def emblema():                      # olho de crocodilo (amendoa + pupila em fenda)
    im = tela(); d = ImageDraw.Draw(im)
    d.ellipse((40, 130, 472, 382), fill=255)
    d.ellipse((90, 160, 422, 352), fill=0)
    d.ellipse((120, 176, 392, 336), fill=150)                                 # iris (tom medio: brilho do gradiente)
    d.ellipse((232, 168, 280, 344), fill=255)                                 # pupila
    d.ellipse((300, 200, 330, 230), fill=255)                                 # reflexo
    return im
def energia():                      # gota com brilho
    im = tela(); d = ImageDraw.Draw(im)
    d.polygon([(256, 40), (380, 260), (132, 260)], fill=255)
    d.ellipse((126, 200, 386, 460), fill=255)
    d.ellipse((180, 290, 230, 380), fill=0)
    return im
def alvo():
    im = tela(); d = ImageDraw.Draw(im)
    d.ellipse((60, 60, 452, 452), outline=255, width=44)
    d.ellipse((186, 186, 326, 326), fill=255)
    for (x0, y0, x1, y1) in ((256, 10, 256, 130), (256, 382, 256, 502), (10, 256, 130, 256), (382, 256, 502, 256)):
        d.line((x0, y0, x1, y1), fill=255, width=40)
    return im
def alerta():
    im = tela(); d = ImageDraw.Draw(im)
    d.polygon([(256, 40), (480, 450), (32, 450)], fill=255)
    d.rounded_rectangle((226, 160, 286, 330), 26, fill=0); d.ellipse((222, 360, 290, 428), fill=0)
    return im
def info():
    im = tela(); d = ImageDraw.Draw(im)
    d.ellipse((30, 30, 482, 482), fill=255)
    d.rounded_rectangle((222, 210, 290, 400), 28, fill=0); d.ellipse((218, 110, 294, 186), fill=0)
    return im
def espera():
    im = tela(); d = ImageDraw.Draw(im)
    d.ellipse((30, 30, 482, 482), fill=255); d.ellipse((80, 80, 432, 432), fill=0)
    d.rounded_rectangle((226, 120, 286, 276), 26, fill=255); d.rounded_rectangle((240, 236, 380, 290), 26, fill=255)
    return im
def ajuda():
    from PIL import ImageFont
    im = tela(); d = ImageDraw.Draw(im)
    f = ImageFont.truetype("arialbd.ttf", 440)
    d.text((256, 270), "?", font=f, fill=255, anchor="mm")
    return im

ICONES = {"mordida": mordida, "bote": bote, "mergulho": mergulho, "emergir": emergir, "cauda": cauda, "correr": correr,
          "descer": descer, "emblema": emblema, "energia": energia, "alvo": alvo, "alerta": alerta, "info": info,
          "espera": espera, "ajuda": ajuda}

def rle(buf):                       # pares (contagem 1-255, valor)
    out = bytearray(); i = 0
    while i < len(buf):
        v = buf[i]; n = 1
        while i + n < len(buf) and buf[i + n] == v and n < 255: n += 1
        out += bytes((n, v)); i += n
    return bytes(out)

linhas = ["-- IconesCrocodilo (ModuleScript filho de MontariaCrocodilo_Cliente) - 28/11 interface vibrante.",
          "-- GERADO por studio/ui/gerar_icones.py (nao editar a mao). Mascaras de alfa %dx%d, RLE + base64." % (OUT, OUT),
          "-- Cada mascara vira um EditableImage BRANCO (a cor vem de ImageColor3/UIGradient). Sem imagem externa.",
          "local TAM = %d" % OUT, "local D = {"]
prev = Image.new("RGB", (OUT * 7 + 80, OUT * 2 + 40), (20, 30, 32)); px = 10; py = 10
for k, (nome, f) in enumerate(ICONES.items()):
    big = f()
    m = big.resize((OUT, OUT), Image.LANCZOS)
    dados = base64.b64encode(rle(m.tobytes())).decode()
    linhas.append('\t%s = "%s",' % (nome, dados))
    prev.paste(Image.merge("RGB", (m, m, m)), (10 + (k % 7) * (OUT + 10), 10 + (k // 7) * (OUT + 10)))
linhas += ["}", """
local B64 = {}
do local a = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"; for i = 1, 64 do B64[string.byte(a, i)] = i - 1 end end
local function de64(s)
	local out, n = buffer.create(math.floor(#s * 3 / 4) + 3), 0
	for i = 1, #s, 4 do
		local a, b, c, d = string.byte(s, i, i + 3)
		local v = bit32.lshift(B64[a], 18) + bit32.lshift(B64[b], 12) + bit32.lshift(B64[c] or 0, 6) + (B64[d] or 0)
		buffer.writeu8(out, n, bit32.rshift(v, 16)); n += 1
		if c ~= 61 then buffer.writeu8(out, n, bit32.band(bit32.rshift(v, 8), 255)); n += 1 end
		if d ~= 61 then buffer.writeu8(out, n, bit32.band(v, 255)); n += 1 end
	end
	return out, n
end
local M = {TAM = TAM, nomes = {}}
for k in pairs(D) do table.insert(M.nomes, k) end
local cache = {}
-- devolve um Content (EditableImage branco com alfa da mascara) ou nil se o recurso nao estiver disponivel
function M.conteudo(nome)
	if cache[nome] ~= nil then return cache[nome] or nil end
	local ok, res = pcall(function()
		local rl, n = de64(D[nome])
		local px = buffer.create(TAM * TAM * 4); local p = 0
		for i = 0, n - 1, 2 do
			local cnt, v = buffer.readu8(rl, i), buffer.readu8(rl, i + 1)
			for _ = 1, cnt do buffer.writeu32(px, p * 4, 0x00FFFFFF + v * 0x1000000); p += 1 end
		end
		local img = game:GetService("AssetService"):CreateEditableImage({Size = Vector2.new(TAM, TAM)})
		img:WritePixelsBuffer(Vector2.zero, Vector2.new(TAM, TAM), px)
		return Content.fromObject(img)
	end)
	cache[nome] = ok and res or false
	if not ok then warn("[IconesCrocodilo] " .. nome .. ": " .. tostring(res)) end
	return ok and res or nil
end
return M"""]
saida = os.path.join(AQUI, "IconesCrocodilo.luau")
open(saida, "w", encoding="utf-8", newline="\n").write("\n".join(linhas) + "\n")
prev.save(os.path.join(AQUI, "previa_icones.png"))
print("ok", saida, os.path.getsize(saida), "bytes")
