"""Fios de pelo na textura de jogo (o Meshy deixa os tufos lisos, 'em folha'; a referencia tem mechas de fios finos):
1) campo de direcao do pelo na UV: direcao no mundo = para baixo e para tras (D), projetada no plano de cada triangulo
   e levada a UV pela jacobiana do triangulo; rasterizado por triangulo;
2) LIC (integral de convolucao de linha) de ruido ao longo do campo -> fios finos;
3) cor: albedo * (1 + K_COR * fios); normal: inclinacao pelo gradiente dos fios (K_NOR). So em pelo: chifres e cascos
   (ilhas fora da maior; cascos = ilhas baixas) ficam intactos; o focinho/nariz (cor escura) recebe menos.
Le e regrava os mapas mestres (2048) e gera os de 1024. Uso:
blender -b <jogo.blend> -P 30_pelagem.py -- <dir_tex> [K_COR=0.30] [K_NOR=1.6] [passos=14] [salvar_sem=1] [grao=2] [K_AO=0] [gama_AO=1.5] [AO_min=0.55] [K_topo=0]"""
import bpy, bmesh, sys, os, math, time
import numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; TEX = os.path.abspath(A[0])
KC = float(A[1]) if len(A) > 1 else 0.30; KN = float(A[2]) if len(A) > 2 else 1.6; NP = int(A[3]) if len(A) > 3 else 14
GRAO = int(A[5]) if len(A) > 5 else 2
KAO = float(A[6]) if len(A) > 6 else 0.0; GAO = float(A[7]) if len(A) > 7 else 1.5; AOMIN = float(A[8]) if len(A) > 8 else 0.55
KTOPO = float(A[9]) if len(A) > 9 else 0.0
t0 = time.time(); lo = bpy.data.objects["Bufalo_Colossal"]; me = lo.data; nt = lo.data.materials[0].node_tree
IM = {k: nt.nodes[k].image for k in ("cor", "normal", "rugosidade")}; R = IM["cor"].size[0]
# zonas por ilha: corpo = maior ilha; chifres = ilhas altas; cascos = ilhas baixas (z medio < 1,2)
bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table(); comp = [-1] * len(bm.faces); k = 0
for f in bm.faces:
    if comp[f.index] >= 0: continue
    pilha = [f]; comp[f.index] = k
    while pilha:
        g = pilha.pop()
        for e in g.edges:
            for h in e.link_faces:
                if comp[h.index] < 0: comp[h.index] = k; pilha.append(h)
    k += 1
_cy = np.array([f.calc_center_median().y for f in bm.faces]); _cz = np.array([f.calc_center_median().z for f in bm.faces])
bm.free(); comp = np.array(comp); corpo_id = np.bincount(comp).argmax()
_nk = comp.max() + 1; _my = np.bincount(comp, weights=_cy) / np.bincount(comp); _mz = np.bincount(comp, weights=_cz) / np.bincount(comp)
pelo_f = ((comp == corpo_id) | ((_my[comp] > 9.0) & (_mz[comp] > 2.0)))      # corpo + cauda propria
print("ILHAS", k, "faces de pelo", int(pelo_f.sum()), "de", len(comp), flush=True)
me.calc_loop_triangles(); uv = me.uv_layers.active.data
D = np.array([0.0, 0.55, -1.0]); D /= np.linalg.norm(D)          # para tras (+Y) e para baixo
FX = np.zeros((R, R), np.float32); FY = np.zeros((R, R), np.float32); MP = np.zeros((R, R), bool)
PZ = np.zeros((R, R), np.float32); PY = np.zeros((R, R), np.float32)          # posicao (centro do triangulo) por texel
V = np.array([tuple(v.co) for v in me.vertices], np.float64)
for t in me.loop_triangles:
    if not pelo_f[t.polygon_index]: continue
    P = V[list(t.vertices)]; U = np.array([tuple(uv[l].uv) for l in t.loops]) * R
    e1, e2 = P[1] - P[0], P[2] - P[0]; t1, t2 = U[1] - U[0], U[2] - U[0]
    Tm = np.array([[t1[0], t2[0]], [t1[1], t2[1]]])
    if abs(np.linalg.det(Tm)) < 1e-9: continue
    J = np.stack([e1, e2], 1) @ np.linalg.inv(Tm)                  # 3x2: d(mundo)/d(uv_px)
    N = np.cross(e1, e2); nn = np.linalg.norm(N)
    if nn < 1e-12: continue
    N /= nn; Dt = D - D.dot(N) * N
    if np.linalg.norm(Dt) < 0.15: Dt = np.array([0.0, 1.0, 0.0]) - N[1] * N   # superficie quase perpendicular: segue para tras
    w = np.linalg.lstsq(J, Dt, rcond=None)[0]; w /= max(np.linalg.norm(w), 1e-9)
    x0, y0 = np.maximum(np.floor(U.min(0)).astype(int) - 1, 0); x1, y1 = np.minimum(np.ceil(U.max(0)).astype(int) + 1, R - 1)
    X, Y = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
    (ax, ay), (bx, by), (cx, cy) = U; den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
    l1 = ((by - cy) * (X - cx) + (cx - bx) * (Y - cy)) / den; l2 = ((cy - ay) * (X - cx) + (ax - cx) * (Y - cy)) / den
    d = (l1 >= -0.05) & (l2 >= -0.05) & (1 - l1 - l2 >= -0.05); yy, xx = np.nonzero(d)
    FX[y0 + yy, x0 + xx] = w[0]; FY[y0 + yy, x0 + xx] = w[1]; MP[y0 + yy, x0 + xx] = True
    cc = P.mean(0); PZ[y0 + yy, x0 + xx] = cc[2]; PY[y0 + yy, x0 + xx] = cc[1]
print("CAMPO texels de pelo", int(MP.sum()), round(time.time() - t0, 1), "s", flush=True)
# LIC: ruido com grao de ~1,3 px, integrado +-NP passos ao longo do campo
rng = np.random.default_rng(7); ru = rng.random((R, R)).astype(np.float32)
if GRAO > 1: ru = (ru + np.roll(ru, 1, 0) + np.roll(ru, 1, 1)) / 3
yy, xx = np.mgrid[0:R, 0:R].astype(np.float32); acc = ru.copy(); cnt = np.ones((R, R), np.float32)
for sgn in (1, -1):
    px, py = xx.copy(), yy.copy()
    for s in range(NP):
        ix = np.clip(px.astype(np.int32), 0, R - 1); iy = np.clip(py.astype(np.int32), 0, R - 1)
        ok = MP[iy, ix]; px = px + sgn * FX[iy, ix]; py = py + sgn * FY[iy, ix]
        ix = np.clip(px.astype(np.int32), 0, R - 1); iy = np.clip(py.astype(np.int32), 0, R - 1)
        peso = (ok & MP[iy, ix]).astype(np.float32) * (1 - s / (NP + 1))
        acc += ru[iy, ix] * peso; cnt += peso
lic = acc / cnt; m = lic[MP]; lic = (lic - m.mean()) / (m.std() + 1e-6); lic[~MP] = 0
print("LIC pronto", round(time.time() - t0, 1), "s", flush=True)
# imagens: pixels do Blender vem de baixo para cima (linha 0 = v=0), igual a rasterizacao acima (y = v*R)
def _px(k_):
    # sempre parte do mapa SEM fios (copia guardada na 1a execucao), para o script poder ser repetido com outros ganhos
    g = os.path.join(TEX, "Bufalo_Colossal_%s_%d_sem_fios.png" % (k_, R))
    if os.path.exists(g):
        im = bpy.data.images.load(g, check_existing=False); im.colorspace_settings.name = IM[k_].colorspace_settings.name
        a = np.array(im.pixels[:], np.float32).reshape(R, R, 4); bpy.data.images.remove(im); return a
    return np.array(IM[k_].pixels[:], np.float32).reshape(R, R, 4)
cor, nor = _px("cor"), _px("normal")
if len(A) <= 4 or A[4] != "0":
    import shutil
    for k_ in ("cor", "normal"):
        f = os.path.join(TEX, "Bufalo_Colossal_%s_%d.png" % (k_, R)); g = f.replace(".png", "_sem_fios.png")
        if not os.path.exists(g): shutil.copyfile(f, g)
# AO da HIGH (31_ao.py): sombra entre as mechas; normalizada pela media do pelo para nao escurecer o conjunto
fao = os.path.join(TEX, "Bufalo_Colossal_ao_%d.png" % R)
if os.path.exists(fao) and KAO > 0:
    im = bpy.data.images.load(fao, check_existing=False); im.colorspace_settings.name = "Non-Color"
    ao = np.array(im.pixels[:], np.float32).reshape(R, R, 4)[..., 0]; bpy.data.images.remove(im)
    # normaliza pelo percentil 80 (so escurece os vaos, nao clareia/satura os topos) e limita o escurecimento (sem preto)
    g = np.where(MP, np.power(np.clip(ao, 0.05, 1), GAO), 1.0); g = np.clip(g / np.percentile(g[MP], 80), 0, 1.06)
    g = np.maximum(1 + KAO * (g - 1), AOMIN)
    cor[..., :3] = np.clip(cor[..., :3] * g[..., None], 0, 1); print("AO aplicado: K", KAO, "gama", GAO, "faixa p5-p95", np.percentile(g[MP], [5, 95]).round(3))
# capa: na referencia o alto da corcova/capa e ocre-dourado mais claro, escurecendo para baixo (so metade da frente)
if KTOPO > 0:
    def _ss(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
    lift = KTOPO * _ss(PZ, 9.5, 14.5) * (1 - _ss(PY, 1.0, 4.0)) * MP
    ouro = np.array([1.0, 0.93, 0.80], np.float32)                     # puxa levemente para o ocre (menos vermelho)
    cor[..., :3] = np.clip(cor[..., :3] * (1 + lift[..., None] * ouro), 0, 1); print("TOPO clareado: K", KTOPO, "texels", int((lift > 0.01).sum()))
lum = cor[..., :3].mean(-1); fator = np.clip((lum - 0.04) / 0.10, 0, 1) * MP          # nariz/focinho muito escuro recebe menos
cor[..., :3] = np.clip(cor[..., :3] * (1 + KC * np.clip(lic, -2.5, 2.5)[..., None] * fator[..., None]), 0, 1)
gy, gx = np.gradient(lic * fator)
n = nor[..., :3] * 2 - 1; n[..., 0] -= KN * gx * 0.25; n[..., 1] -= KN * gy * 0.25
n /= np.linalg.norm(n, axis=-1, keepdims=True); nor[..., :3] = n * 0.5 + 0.5
IM["cor"].pixels[:] = cor.ravel(); IM["normal"].pixels[:] = nor.ravel()
for k_ in ("cor", "normal"):
    im = IM[k_]; im.filepath_raw = os.path.join(TEX, "Bufalo_Colossal_%s_%d.png" % (k_, R)); im.file_format = "PNG"; im.save()
    c = bpy.data.images.load(im.filepath_raw, check_existing=False); c.scale(1024, 1024)
    c.filepath_raw = os.path.join(TEX, "Bufalo_Colossal_%s_1024.png" % k_); c.file_format = "PNG"; c.save(); bpy.data.images.remove(c)
bpy.ops.wm.save_mainfile(); print("PELAGEM_OK", round(time.time() - t0, 1), "s", "K_COR", KC, "K_NOR", KN, "passos", NP)
