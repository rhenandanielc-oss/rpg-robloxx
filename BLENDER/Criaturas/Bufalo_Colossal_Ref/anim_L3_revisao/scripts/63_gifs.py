"""Junta os PNG de 61_render_clipes.py em GIF por clipe/vista (30 fps). Uso: python 63_gifs.py <dir_render> <clipe> [...]"""
import sys, os, glob
from PIL import Image
D = sys.argv[1]
for c in sys.argv[2:]:
    for v in sorted(os.listdir(os.path.join(D, c))) if os.path.isdir(os.path.join(D, c)) else []:
        if not os.path.isdir(os.path.join(D, c, v)): continue
        fs = sorted(glob.glob(os.path.join(D, c, v, "q*.png")))
        if not fs: continue
        im = [Image.open(f).convert("RGB").quantize(128) for f in fs]
        im[0].save(os.path.join(D, "%s_%s.gif" % (c, v)), save_all=True, append_images=im[1:], duration=33, loop=0)
        if os.environ.get("GIF_LENTO"): im[0].save(os.path.join(D, "%s_%s_lento.gif" % (c, v)), save_all=True, append_images=im[1:], duration=100, loop=0)   # 1/3 da velocidade
        print("GIF", c, v, len(fs))
