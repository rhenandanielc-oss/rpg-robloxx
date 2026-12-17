# 17/12 (usuario: "a cabeca estar de uma cor diferente da armadura"): recolore a textura do cranio com as cores da armadura
# (mapa de gradiente pelo brilho: sombra -> escama -> escama2 -> osso), mantendo o desenho das escamas e os dentes claros.
import sys, numpy as np
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
im = np.asarray(Image.open(src).convert('RGB')).astype(np.float32) / 255
L = im @ np.array([0.299, 0.587, 0.114], np.float32)
lo, hi = np.percentile(L, 3), np.percentile(L, 99.5)
t = np.clip((L - lo) / (hi - lo), 0, 1)
pos = [0.0, 0.40, 0.68, 1.0]
cor = np.array([(20, 23, 18), (60, 66, 50), (93, 89, 63), (196, 188, 158)], np.float32) / 255   # TEMA da armadura (sRGB)
out = np.stack([np.interp(t, pos, cor[:, k]) for k in range(3)], -1)
out = out * 0.88 + im * 0.12                        # um pouco do original para nao ficar chapado
Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).save(dst)
print('tingida', dst, 'media antes', (im.reshape(-1, 3).mean(0) * 255).round(), 'depois', (out.reshape(-1, 3).mean(0) * 255).round())
