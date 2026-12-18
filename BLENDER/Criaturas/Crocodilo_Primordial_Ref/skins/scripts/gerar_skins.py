# Skins do Crocodilo (17/12/2026, lote "Skins do Crocodilo"; decisao do usuario: cores e padroes naturais, mesmo corpo).
# Recolore a textura de cor do jogo (tex/CR_Croc_cor_1024.png = ColorMap 105336153671809) por mapa de gradiente no brilho,
# mantendo o desenho das escamas; o relevo (NormalMap) e o resto da SurfaceAppearance nao mudam.
# Uso: python gerar_skins.py  (gera skins/tex/CR_Croc_cor_<skin>.png)
import os, numpy as np
from PIL import Image, ImageFilter
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.dirname(os.path.dirname(AQUI))
src = np.asarray(Image.open(os.path.join(RAIZ, 'tex', 'CR_Croc_cor_1024.png')).convert('RGB')).astype(np.float32) / 255
fundo = src.max(-1) < 0.01                                   # fora das ilhas de UV (preto)
L = src @ np.array([0.299, 0.587, 0.114], np.float32)
lo, hi = np.percentile(L[~fundo], 2), np.percentile(L[~fundo], 99.5)
t = np.clip((L - lo) / (hi - lo), 0, 1)
rng = np.random.default_rng(5)
# boca (gengiva rosada/vermelha) e dentes/garras (claros, pouco saturados) ficam com a cor original
r, g, b = src[..., 0], src[..., 1], src[..., 2]
boca = np.clip((r / np.maximum(g, 1e-3) - 1.36) / 0.08, 0, 1) * np.clip((1.75 - g / np.maximum(b, 1e-3)) / 0.15, 0, 1) * np.clip((L - 0.15) / 0.1, 0, 1)   # gengiva (r/g alto); as pontas amarelas tem r/g ~1,2
sat = src.max(-1) - src.min(-1)
dente = np.clip((L - 0.62) / 0.1, 0, 1) * np.clip((0.2 - sat) / 0.06, 0, 1)
guarda = np.asarray(Image.fromarray((np.clip(boca + dente, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.5))).astype(np.float32)[..., None] / 255
def manchas(escala, limiar):
    """manchas suaves no espaco da textura (0..1)."""
    n = Image.fromarray((rng.random((1024 // escala, 1024 // escala)) * 255).astype(np.uint8)).resize((1024, 1024), Image.BICUBIC)
    n = np.asarray(n.filter(ImageFilter.GaussianBlur(escala / 3))).astype(np.float32) / 255
    return np.clip((n - limiar) / 0.12, 0, 1)
SKINS = {
    # nome: (posicoes, cores sRGB, contraste gama, mistura do original)
    'albino':        ([0.0, 0.35, 0.7, 1.0], [(132, 104, 96), (205, 182, 162), (236, 222, 200), (250, 243, 228)], 0.9, 0.06),
    'pantano_escuro': ([0.0, 0.4, 0.75, 1.0], [(8, 10, 8), (26, 31, 20), (52, 60, 34), (110, 112, 78)], 1.1, 0.08),
    'bronze_rio':    ([0.0, 0.3, 0.65, 1.0], [(40, 26, 10), (118, 82, 34), (190, 148, 74), (238, 210, 140)], 1.25, 0.08),
}
os.makedirs(os.path.join(RAIZ, 'skins', 'tex'), exist_ok=True)
for nome, (pos, cores, gama, mix) in SKINS.items():
    cor = np.array(cores, np.float32) / 255
    tt = t ** gama
    out = np.stack([np.interp(tt, pos, cor[:, k]) for k in range(3)], -1)
    if nome == 'pantano_escuro':      # manchas verde-oliva grandes sobre o quase-preto
        m = manchas(48, 0.55)[..., None] * 0.55
        out = out * (1 - m) + np.array([70, 84, 40], np.float32) / 255 * (0.6 + 0.6 * tt[..., None]) * m
    out = out * (1 - mix) + src * mix
    out = out * (1 - guarda) + src * guarda
    out[fundo] = 0
    Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).save(os.path.join(RAIZ, 'skins', 'tex', 'CR_Croc_cor_%s.png' % nome))
    print('skin', nome, 'media', (out[~fundo].mean(0) * 255).round())
