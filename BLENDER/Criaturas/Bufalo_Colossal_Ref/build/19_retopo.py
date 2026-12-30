"""Malha de jogo (LOW) a partir da fonte HIGH neutra (E1c):
1) CORPO = HIGH sem os chifres (Zona != 1) -> Mesh to Volume com banda interna -> Volume to Mesh (gn_volume.py:
   funde a sopa de cascas abertas numa pele fechada), descarta cavidades internas e ilhas pequenas -> reducao uniforme ate TRIS1 -> rosto protegido e o resto reduzido ate TRIS_CORPO;
2) CHIFRES = so as cascas de chifre -> voxel fino -> reducao ate TRIS_CHIFRE por chifre (simetria preservada: cada
   lado e reduzido igual porque a fonte e espelhada);
3) une tudo num objeto 'Bufalo_Colossal' (um material). Mede a distancia HIGH->LOW por zona.
Uso: blender -b E1c.blend -P 19_retopo.py -- <saida.blend> <voxel_corpo> <tris_corpo> <tris_chifre_cada> [tris1=80000] [banda=0.25] [fecho=3] [tris_casco=450] [fenda=0.26]
CASCOS = pecas proprias (volume fino) com a fenda entre os dois dedos aberta por booleano com uma cunha (a fonte do
Meshy tem o vao quase fechado, ~0,07 stud; a referencia mostra um vao aberto). O corpo termina dentro do casco."""
import bpy, bmesh, sys, time
import numpy as np
from mathutils.bvhtree import BVHTree
A = sys.argv[sys.argv.index("--") + 1:]; OUT, VOX, TC, TH = A[0], float(A[1]), int(A[2]), int(A[3]); TRIS1 = int(A[4]) if len(A) > 4 else 80000
BANDA = float(A[5]) if len(A) > 5 else 0.25
FECHO = int(A[6]) if len(A) > 6 else 3
TCASCO = int(A[7]) if len(A) > 7 else 450
FENDA = float(A[8]) if len(A) > 8 else 0.26
t0 = time.time(); sc = bpy.context.scene
hi = bpy.data.objects["Bufalo_Meshy"]; n = len(hi.data.vertices)
z = np.empty(n, np.int32); hi.data.attributes["Zona"].data.foreach_get("value", z)
C = np.empty(n * 3, np.float32); hi.data.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
Y0 = float(C[:, 1].min())
def copia(nome, manter):
    o = hi.copy(); o.data = hi.data.copy(); o.name = nome; sc.collection.objects.link(o)
    bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not manter[v.index]], context="VERTS"); bm.to_mesh(o.data); bm.free()
    for m in list(o.modifiers): o.modifiers.remove(m)
    return o
def ativo(o):
    for x in sc.objects: x.select_set(False)
    o.select_set(True); bpy.context.view_layer.objects.active = o
def voxel(o, v):
    ativo(o); rm = o.modifiers.new("Voxel", "REMESH"); rm.mode = "VOXEL"; rm.voxel_size = v; rm.adaptivity = 0.0; rm.use_smooth_shade = True
    bpy.ops.object.modifier_apply(modifier=rm.name)
def ilhas_pequenas(o, minimo):
    bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table(); vis = set(); ilhas = []
    for v in bm.verts:
        if v in vis: continue
        pilha = [v]; vis.add(v); comp = []
        while pilha:
            x = pilha.pop(); comp.append(x)
            for e in x.link_edges:
                y = e.other_vert(x)
                if y not in vis: vis.add(y); pilha.append(y)
        ilhas.append(comp)
    ilhas.sort(key=len, reverse=True); fora = [v for i in ilhas if len(i) < minimo for v in i]
    bmesh.ops.delete(bm, geom=fora, context="VERTS"); bm.to_mesh(o.data); bm.free()
    return [len(i) for i in ilhas[:8]], len(ilhas)
def ntri(o): return sum(len(p.vertices) - 2 for p in o.data.polygons)
def reduzir(o, alvo, grupo=None):
    ativo(o)
    for _ in range(5):
        t = ntri(o)
        if t <= alvo * 1.01: return
        dc = o.modifiers.new("Reduz", "DECIMATE"); dc.ratio = alvo / t; dc.use_collapse_triangulate = True
        if grupo: dc.vertex_group = grupo; dc.invert_vertex_group = True; dc.vertex_group_factor = 1.0
        bpy.ops.object.modifier_apply(modifier=dc.name)
def rosto(c): return c[1] < Y0 + 3.2 and abs(c[0]) < 2.6 and 4.0 < c[2] < 11.0
# ---------------------------------------------------------------- cascos: centros, plano da fenda (2 grupos na sola)
ZB, ZH, RC = 0.95, 1.0, 2.0                    # corpo termina em ZB perto dos cascos; casco vai ate ZH; raio horizontal
# planos das fendas medidos na imagem da sola (29_fendas.py -> review/fendas.json): a sola nao e plana e a fonte e
# casca oca, entao medidas geometricas simples erram o eixo
import json as _js, os as _os
cascos = [{"centro": np.array(f["centro"]), "p": np.array(f["p"]), "n": np.array(f["n"])}
          for f in _js.load(open(_os.path.join(_os.path.dirname(_os.path.dirname(_os.path.abspath(__file__))), "review", "fendas.json")))]
for k in cascos: print("CASCO centro", k["centro"].round(2), "normal fenda", k["n"].round(2))
def perto_casco(P, zmax):
    m = np.zeros(len(P), bool)
    for k in cascos: m |= (P[:, 2] < zmax) & (np.linalg.norm(P[:, :2] - k["centro"], axis=1) < RC)
    return m
# ---------------------------------------------------------------- corpo
# CAUDA PROPRIA (opcional, CAUDA_MASCARA = npy do 56_cauda_cascas.py): no volume do corpo (raio 0,25) a cauda se fundia
# a nadega/coxa direita e rasgava ao balancar. Ela sai do corpo e da barreira do preenchimento e vira peca de volume fino.
import os as _os2
_mc = _os2.environ.get("CAUDA_MASCARA")
CAUDA = np.load(_mc) if _mc else np.zeros(n, bool)
if _mc: print("CAUDA propria: verts da fonte", int(CAUDA.sum()), flush=True)
corpo = copia("Bufalo_Colossal", (z != 1) & ~perto_casco(C, ZB) & ~CAUDA)
_bar = copia("_hi_sem_cauda", ~CAUDA) if _mc else hi
import os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from gn_volume import fechar, encolher
# barreira = HIGH com chifres: sem eles ficam furos no cranio por onde a inundacao entraria
# o remesh por voxel direto nao serve: a sopa do Meshy e de folhas abertas (deu 7.816 ilhas sem pele principal)
print("VOLUME corpo", fechar(corpo, VOX, BANDA, preencher=True, fecho=FECHO, barreira=_bar, excluir=lambda P: perto_casco(P, ZH)), "faces", len(corpo.data.polygons), round(time.time() - t0, 1), "s", flush=True)
reduzir(corpo, TRIS1)
if _mc: bpy.data.objects.remove(_bar, do_unlink=True)
fonte_corpo = copia("_fonte_corpo", (z != 1) & ~CAUDA); encolher(corpo, fonte_corpo, BANDA + 0.2); bpy.data.objects.remove(fonte_corpo, do_unlink=True)
print("ENCOLHIDO corpo", round(time.time() - t0, 1), "s", flush=True)
co = np.array([v.co for v in corpo.data.vertices]); g = corpo.vertex_groups.new(name="detalhe")
g.add([int(i) for i in np.nonzero([rosto(c) for c in co])[0]], 1.0, "REPLACE")
reduzir(corpo, TC, "detalhe"); corpo.vertex_groups.remove(corpo.vertex_groups["detalhe"])   # a referencia g fica invalida apos aplicar modificador
print("CORPO tris", ntri(corpo), round(time.time() - t0, 1), "s", flush=True)
# ---------------------------------------------------------------- chifres (cada lado separado, mesma reducao)
partes = []
for s in (-1, 1):
    ch = copia("_chifre%d" % s, (z == 1) & (np.sign(C[:, 0]) == s))
    print("VOLUME chifre", s, fechar(ch, 0.025, 0.06, minimo=200, so_maior=True)); reduzir(ch, 6000)
    reduzir(ch, TH); partes.append(ch)
    print("CHIFRE", s, "tris", ntri(ch), flush=True)
# ---------------------------------------------------------------- cascos: volume fino + fenda aberta por booleano (cunha)
import bmesh as _bm
from mathutils import Vector
for i, k in enumerate(cascos):
    cs_ = copia("_casco%d" % i, (z != 1) & (C[:, 2] < ZH) & (np.linalg.norm(C[:, :2] - k["centro"], axis=1) < RC))
    print("VOLUME casco", i, fechar(cs_, 0.025, 0.05, minimo=300, preencher=True, fecho=2, barreira=None))
    reduzir(cs_, TCASCO)          # reduz ANTES do booleano: reduzir depois deixava faces degeneradas na fenda
    n2 = Vector((k["n"][0], k["n"][1], 0)); t2 = Vector((0, 0, 1)).cross(n2).normalized(); p0 = Vector((k["p"][0], k["p"][1], 0))
    W0, W1, HT, LL = FENDA, 0.06, 0.85, 1.6     # largura embaixo, no topo, altura do topo, meia extensao ao longo do casco
    mw = bpy.data.meshes.new("_cunha"); bmw = _bm.new(); vs = []
    for sl in (-LL, LL):
        for dd, zz in ((-W0 / 2, -0.2), (W0 / 2, -0.2), (W1 / 2, HT), (-W1 / 2, HT)): vs.append(bmw.verts.new(p0 + n2 * dd + t2 * sl + Vector((0, 0, zz))))
    for f in ((0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)): bmw.faces.new([vs[j] for j in f])
    bmw.normal_update(); bmw.to_mesh(mw); bmw.free(); cw = bpy.data.objects.new("_cunha", mw); sc.collection.objects.link(cw)
    ativo(cs_); bo = cs_.modifiers.new("Fenda", "BOOLEAN"); bo.operation = "DIFFERENCE"; bo.object = cw; bo.solver = "EXACT"
    bpy.ops.object.modifier_apply(modifier=bo.name); bpy.data.objects.remove(cw, do_unlink=True)
    # limpeza: a reducao depois do booleano deixa faces degeneradas e bordas soltas na fenda
    bmc = _bm.new(); bmc.from_mesh(cs_.data)
    _bm.ops.dissolve_degenerate(bmc, dist=1e-4, edges=bmc.edges); _bm.ops.remove_doubles(bmc, verts=bmc.verts, dist=1e-4)
    bor = [e for e in bmc.edges if e.is_boundary]
    if bor: r_ = _bm.ops.holes_fill(bmc, edges=bor, sides=0); _bm.ops.triangulate(bmc, faces=r_["faces"])
    soltas = [f for f in bmc.faces if all(not e.is_manifold for e in f.edges)]; _bm.ops.delete(bmc, geom=soltas, context="FACES")
    _bm.ops.recalc_face_normals(bmc, faces=bmc.faces); _bm.ops.triangulate(bmc, faces=bmc.faces)
    nb = sum(1 for e in bmc.edges if not e.is_manifold); bmc.to_mesh(cs_.data); bmc.free()
    partes.append(cs_); print("CASCO", i, "tris", ntri(cs_), "arestas nao-manifold depois da limpeza", nb, flush=True)
if _mc:
    TCAUDA = int(_os2.environ.get("TRIS_CAUDA", "1300"))
    ca_ = copia("_cauda", CAUDA & (z != 1))
    # raio 0,07 deixava cada mecha uma lamina e a reducao picotava em cacos; com ~0,14 as mechas se fundem num volume
    RC_ = float(_os2.environ.get("CAUDA_RAIO", "0.14")); VC_ = float(_os2.environ.get("CAUDA_VOXEL", "0.04"))
    print("VOLUME cauda", fechar(ca_, VC_, RC_, minimo=300, preencher=True, fecho=3, barreira=None, so_maior=True), flush=True)
    reduzir(ca_, TCAUDA)
    nil = ilhas_pequenas(ca_, 200); print("CAUDA ilhas apos reducao (maiores, total)", nil, flush=True)   # descarta cacos soltos
    partes.append(ca_); print("CAUDA tris", ntri(ca_), flush=True)
for o in sc.objects: o.select_set(False)
for o in partes: o.select_set(True)
corpo.select_set(True); bpy.context.view_layer.objects.active = corpo; bpy.ops.object.join()
lo = corpo; me = lo.data
for p in me.polygons: p.use_smooth = True
# zona por face (para orcamento e etapas seguintes): chifre = face mais perto da casca de chifre da HIGH
hch = copia("_hch", z == 1); hch.data.calc_loop_triangles()
bvc = BVHTree.FromPolygons([v.co for v in hch.data.vertices], [list(t.vertices) for t in hch.data.loop_triangles])
zf = np.zeros(len(me.polygons), np.int32)
for p in me.polygons:
    r = bvc.find_nearest(p.center)
    if r[0] is not None and r[3] < 0.03: zf[p.index] = 1
bpy.data.objects.remove(hch, do_unlink=True)
me.attributes.new("ZonaFace", "INT", "FACE").data.foreach_set("value", zf)
def regiao(p):
    c = p.center
    if zf[p.index] == 1: return "chifres"
    if rosto(c): return "rosto/focinho"
    if c.z < 1.2: return "cascos/canelas baixas"
    if c.y > 9.0 and c.z > 3.0: return "cauda/garupa traseira"
    return "corpo/capa"
cont = {}
for p in me.polygons: k = regiao(p); cont[k] = cont.get(k, 0) + len(p.vertices) - 2
print("TRIS por regiao", cont)
lo.data.calc_loop_triangles()
bv = BVHTree.FromPolygons([v.co for v in me.vertices], [list(t.vertices) for t in me.loop_triangles])
idx = np.random.default_rng(0).choice(n, 30000, replace=False)
d = np.array([bv.find_nearest(hi.data.vertices[int(i)].co)[3] for i in idx]); zi = z[idx]
for nome, m in (("tudo", np.ones(len(idx), bool)), ("chifres", zi == 1), ("resto", zi != 1)):
    if m.any(): print("DIST HIGH->LOW", nome, "media %.4f p95 %.4f max %.4f" % (d[m].mean(), np.percentile(d[m], 95), d[m].max()))
print("LOW tris", ntri(lo), "verts", len(me.vertices), round(time.time() - t0, 1), "s")
hi.hide_render = True; hi.hide_viewport = True; hi.name = "Bufalo_HIGH_fonte"
bpy.ops.wm.save_as_mainfile(filepath=OUT); print("RETOPO_OK")
