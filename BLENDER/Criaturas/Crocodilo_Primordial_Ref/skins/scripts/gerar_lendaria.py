# Skin lendaria do Crocodilo (18/12/2026). Decisao do usuario: corpo azul-escuro, linhas azuis que brilham entre as escamas (so na lendaria).
# Gera skins/tex/CR_Croc_cor_lendario.png e CR_Croc_brilho_lendario.png (mascara em cinza) e as previas.
# As linhas sao uma rede de agua (bordas de Voronoi 3D esticadas no corpo), calculada na posicao 3D de cada pixel da UV.
# Uso: blender -b --factory-startup -P gerar_lendaria.py -- <pasta das previas>
import bpy, os, sys
import numpy as np
from mathutils import Vector
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.dirname(os.path.dirname(AQUI))
PREV = sys.argv[sys.argv.index('--') + 1]
def ler(p):
    im = bpy.data.images.load(p); w, h = im.size
    return np.array(im.pixels[:], np.float32).reshape(h, w, 4)[:, :, :3].copy()
def gravar(a, p):
    if a.ndim == 2: a = np.repeat(a[:, :, None], 3, 2)
    h, w = a.shape[:2]; im = bpy.data.images.new(os.path.basename(p), w, h, alpha=False)
    q = np.ones((h, w, 4), np.float32); q[:, :, :3] = np.clip(a, 0, 1); im.pixels[:] = q.ravel(); im.filepath_raw = p; im.file_format = 'PNG'; im.save()
FRENTE_MAIS = False
def suave(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(RAIZ, 'export', 'CR_Crocodilo_Primordial.glb'))
corpo = bpy.data.objects['Crocodilo_Corpo']; me = corpo.data; me.calc_loop_triangles()
A = ler(os.path.join(RAIZ, 'tex', 'CR_Croc_cor_1024.png')); T = A.shape[0]
def vetor(col, attr, n, d, tp=np.float32): v = np.empty(n * d, tp); col.foreach_get(attr, v); return v.reshape(-1, d)
tri = vetor(me.loop_triangles, 'loops', len(me.loop_triangles), 3, np.int32)
uv = vetor(me.uv_layers.active.data, 'uv', len(me.loops), 2); vi = vetor(me.loops, 'vertex_index', len(me.loops), 1, np.int32)[:, 0]
M = np.array(corpo.matrix_world); co = vetor(me.vertices, 'co', len(me.vertices), 3) @ M[:3, :3].T + M[:3, 3]
no = vetor(me.vertices, 'normal', len(me.vertices), 3) @ M[:3, :3].T; no /= np.linalg.norm(no, axis=1)[:, None] + 1e-9
mn, mx = co.min(0), co.max(0); eixo = int(np.argmax((mx - mn)[:2])); print('caixa', mn, mx, 'eixo', eixo)
P = np.zeros((T, T, 3), np.float32); N = np.zeros((T, T, 3), np.float32); cob = np.zeros((T, T), bool)
for t in tri:
    u = uv[t] * T; x0, y0 = np.maximum(np.floor(u.min(0)).astype(int) - 1, 0); x1, y1 = np.minimum(np.ceil(u.max(0)).astype(int) + 1, T - 1)
    gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5); (ax, ay), (bx, by), (cx, cy) = u
    den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
    if abs(den) < 1e-9: continue
    w0 = ((by - cy) * (gx - cx) + (cx - bx) * (gy - cy)) / den; w1 = ((cy - ay) * (gx - cx) + (ax - cx) * (gy - cy)) / den
    W = np.stack([w0, w1, 1 - w0 - w1], -1); d = (W >= -.08).all(-1); yy, xx = gy[d].astype(int), gx[d].astype(int)
    P[yy, xx] = W[d] @ co[vi[t]]; N[yy, xx] = W[d] @ no[vi[t]]; cob[yy, xx] = True
L = A @ np.array([.299, .587, .114], np.float32); vivo = L > .01; comp = (mx - mn)[eixo]
Q = P[cob] - (mn + mx) / 2; Q = Q / comp * 32                               # em "studs" do jogo (corpo com 32 de comprimento)
lon, lat, z = Q[:, eixo], Q[:, 1 - eixo], Q[:, 2]
alto = suave(N[cob][:, 2], -.15, .35)                                        # dorso e flancos; barriga sem linhas
# rede de agua: Voronoi 3D com a posicao ondulada e esticada no comprimento
S = np.stack([lon / 2.1 + .35 * np.sin(z * 1.7 + lat), lat / 1.15 + .4 * np.sin(lon * .9), z / 1.15 + .3 * np.sin(lon * 1.3 + 1)], 1)
def hsh(c, k): v = np.sin(c @ np.array([127.1 + k * 31, 311.7 + k * 17, 74.7 + k * 53])) * 43758.5453; return v - np.floor(v)
base = np.floor(S); viz = []
for i in (-1, 0, 1):
    for j in (-1, 0, 1):
        for k in (-1, 0, 1):
            c = base + (i, j, k); viz.append((c + np.stack([hsh(c, 0), hsh(c, 1), hsh(c, 2)], 1) - S).astype(np.float32))
viz = np.stack(viz, 1); d = np.linalg.norm(viz, axis=2); q = np.take_along_axis(viz, d.argmin(1)[:, None, None].repeat(3, 2), 1)
dif = viz - q; n = np.linalg.norm(dif, axis=2); e = np.where(n > 1e-4, ((viz + q) * .5 * dif).sum(2) / np.maximum(n, 1e-4), 9.).min(1)   # distancia exata ate a borda
grosso = .022 + .020 * (np.sin(lon * .8 + lat * 1.3) * .5 + .5)                # a linha afina e engrossa, como agua correndo
borda = 1 - suave(e, grosso * .45, grosso * 1.35); halo = (1 - suave(e, .02, .17)) ** 2 * .22
onda = suave(np.sin(lon * .55 + 1.2 * np.sin(lat * .8)) + .7 * np.sin(z * 1.1 + lon * .35), -.45, .55)   # a rede aparece em trechos, nao no corpo todo
frente = lon * (1 if FRENTE_MAIS else -1); rosto = 1 - .75 * suave(frente, 10.5, 12.5)        # focinho quase limpo
m = np.zeros((T, T), np.float32); m[cob] = np.clip(borda + halo, 0, 1) * alto * (.10 + .90 * onda) * rosto
# boca e dentes ficam como estao (mesma mascara das outras skins)
r, g, b = A[..., 0], A[..., 1], A[..., 2]
boca = np.clip((r / np.maximum(g, 1e-3) - 1.36) / .08, 0, 1) * np.clip((1.75 - g / np.maximum(b, 1e-3)) / .15, 0, 1) * np.clip((L - .15) / .1, 0, 1)
dente = np.clip((L - .62) / .1, 0, 1) * np.clip((.2 - (A.max(-1) - A.min(-1))) / .06, 0, 1); guarda = np.clip(boca + dente, 0, 1)
m *= (1 - guarda) * vivo
lo, hi = np.percentile(L[vivo], 2), np.percentile(L[vivo], 99.5); t = np.clip((L - lo) / (hi - lo), 0, 1)
cores = np.array([(5, 12, 24), (14, 38, 66), (36, 82, 116), (150, 196, 212)], np.float32) / 255
cor = np.stack([np.interp(t, [0, .4, .75, 1], cores[:, k]) for k in range(3)], -1)
G = np.array([.16, .66, 1.], np.float32); cor = cor * (1 - m[..., None]) + G * m[..., None]
cor = cor * (1 - guarda[..., None]) + A * guarda[..., None]; cor[~vivo] = 0
fc, fb = [os.path.join(RAIZ, 'skins', 'tex', 'CR_Croc_%s_lendario.png' % n) for n in ('cor', 'brilho')]
gravar(cor, fc); gravar(m, fb); print('brilho: area acesa', float((m[vivo] > .5).mean()))
# previas
for o in bpy.data.objects:
    if o.type == 'MESH' and o != corpo and 'Olho' not in o.name: o.hide_render = True
for mat in corpo.data.materials:
    nt = mat.node_tree; bs = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    n = next(n for n in nt.nodes if n.type == 'TEX_IMAGE' and n.image and 'cor' in n.image.name.lower()); n.image = bpy.data.images.load(fc)
    e = nt.nodes.new('ShaderNodeTexImage'); e.image = bpy.data.images.load(fb); e.image.colorspace_settings.name = 'Non-Color'
    nt.links.new(e.outputs[0], bs.inputs['Emission Strength']); bs.inputs['Emission Color'].default_value = (.03, .4, 1, 1)
sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x = 900; sc.render.resolution_y = 560; sc.view_settings.view_transform = 'Standard'
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.32, .34, .36, 1)
for ang, e in ((.8, 3.), (-2.2, 1.3)):
    s = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sc.collection.objects.link(s); s.rotation_euler = (.9, 0, ang); s.data.energy = e
c = Vector((mn + mx) / 2); R = float(np.linalg.norm(mx - mn)) / 2
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 50
for nome, v in (('34', (1.35, -1.45, .9)), ('cima', (.5, -.2, 2.3)), ('costas', (-1.3, 1.5, .8)), ('lado', (2.1, 0, .35))):
    cam.location = c + Vector(v) * R; cam.rotation_euler = (c - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = os.path.join(PREV, 'lend_%s.png' % nome); bpy.ops.render.render(write_still=True)
print('LENDARIA_OK')
