"""Corrige a cor do albedo do Meshy contra a referencia aprovada (PIL + numpy; nao altera o original do Meshy).
1) Ajuste: pares de pixels (render ref34 x referencia, ambos borrados, dentro das duas mascaras) de PELO
   (saturado, matiz laranja-castanho) -> curva por canal ref = a * modelo^g (sRGB), em medianas por faixa.
2) Aplicacao: na textura, a curva entra com peso = mascara de pelo (suave por saturacao); chifres ficam;
   cascos (pouca saturacao e escuros) recebem ganho uniforme GANHO_CASCO.
Com <mascara_zonas.png> (15_mascara_uv.py: R = chifre, G = casco), as zonas vem da geometria e nao da cor.
Uso: python 06_cor_albedo.py <ref.png> <mascara_ref.png> <dir_render> <tex_entrada.png> <tex_saida.png> <saida.json> [ganho_casco] [mascara_zonas.png]"""
import sys, json, numpy as np
from PIL import Image, ImageFilter
REF, MASC, DR, TIN, TOUT, JS = sys.argv[1:7]; GC = float(sys.argv[7]) if len(sys.argv) > 7 else 1.10
MZ = sys.argv[8] if len(sys.argv) > 8 else None
Image.MAX_IMAGE_PIXELS = None
def hsv(a):
    mx, mn = a.max(-1), a.min(-1); s = (mx - mn) / np.maximum(mx, 1e-4)
    d = np.maximum(mx - mn, 1e-4); r, g, b = a[..., 0], a[..., 1], a[..., 2]
    h = np.where(mx == r, ((g - b) / d) % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) / 6
    return h, s, mx
def peso_pelo(a):
    h, s, v = hsv(a)
    return np.clip((s - 0.18) / 0.15, 0, 1) * ((h < 0.12) | (h > 0.97))          # laranja/castanho/vermelho saturado
def peso_casco(a):
    h, s, v = hsv(a); return np.clip((0.22 - s) / 0.08, 0, 1) * np.clip((0.55 - v) / 0.1, 0, 1)
ref = Image.open(REF).convert("RGB"); W, H = ref.size
mod = Image.open(DR + "/ref34.png").convert("RGB").resize((W, H))
R = np.asarray(ref.filter(ImageFilter.GaussianBlur(5))).astype(np.float32) / 255
M = np.asarray(mod.filter(ImageFilter.GaussianBlur(5))).astype(np.float32) / 255
mr = np.asarray(Image.open(MASC).convert("L").filter(ImageFilter.MinFilter(15))) > 127
ms = np.asarray(Image.open(DR + "/ref34_silhueta.png").convert("L").resize((W, H)).filter(ImageFilter.MinFilter(15))) > 127
sel = mr & ms & (peso_pelo(M) > 0.9) & (peso_pelo(R) > 0.5)
Mp, Rp = M[sel], R[sel]; print("PARES_PELO", int(sel.sum()))
curva = {}
for c, nome in enumerate("RGB"):
    x, y = Mp[:, c], Rp[:, c]; qs = np.quantile(x, np.linspace(0.03, 0.97, 16))
    bx, by = [], []
    for a, b in zip(qs[:-1], qs[1:]):
        k = (x >= a) & (x < b)
        if k.sum() > 200: bx.append(np.median(x[k])); by.append(np.median(y[k]))
    bx, by = np.log(np.array(bx)), np.log(np.array(by))
    g, la = np.polyfit(bx, by, 1); curva[nome] = (float(np.exp(la)), float(g))
    print("CURVA", nome, "a=%.3f g=%.3f" % curva[nome], "pontos", [(round(float(np.exp(p)), 3), round(float(np.exp(q)), 3)) for p, q in zip(bx, by)])
T = np.asarray(Image.open(TIN).convert("RGB")).astype(np.float32) / 255
if MZ:
    Z = np.asarray(Image.open(MZ).convert("RGB").resize((T.shape[1], T.shape[0]))).astype(np.float32) / 255
    wc = Z[..., 1:2] * (1 - Z[..., 0:1]); wp = 1 - np.maximum(Z[..., 0:1], Z[..., 1:2])
else:
    wp = peso_pelo(T)[..., None]; wc = peso_casco(T)[..., None] * (1 - wp)
F = np.stack([np.clip(curva[n][0] * np.power(np.maximum(T[..., i], 1e-4), curva[n][1]), 0, 1) for i, n in enumerate("RGB")], -1)
S = T * (1 - wp) + F * wp
S = S * (1 - wc) + np.clip(S * GC, 0, 1) * wc
Image.fromarray((S * 255 + 0.5).astype(np.uint8)).save(TOUT)
json.dump({"curva_pelo_sRGB": curva, "ganho_casco": GC, "pares": int(sel.sum()), "frac_pelo_textura": float(wp.mean()), "frac_casco_textura": float(wc.mean())}, open(JS, "w"), indent=1)
print("COR_OK", TOUT, "frac pelo", round(float(wp.mean()), 3), "casco", round(float(wc.mean()), 3))
