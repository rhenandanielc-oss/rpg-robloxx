"""Medidas e QA final da malha de jogo: cernelha (topo do dorso na vertical das patas dianteiras), topo da corcova,
garupa, altura total, pontas dos chifres, comprimento/largura, tris por zona, ilhas de UV, densidade de texel, imagens
e caminhos (existem?). Salva os triangulos de UV (.npy) para desenhar o layout fora do Blender (o exportador de layout exige GPU). Uso: blender -b <jogo.blend> -P 28_medidas_qa.py -- <saida.json> <uv.png>"""
import bpy, bmesh, sys, os, json, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; JS, UVP = os.path.abspath(A[0]), os.path.abspath(A[1])
lo = bpy.data.objects["Bufalo_Colossal"]; me = lo.data; n = len(me.vertices)
C = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
# zona chifre = faces fora da maior ilha (os chifres sao pecas separadas unidas ao objeto); regrava 'ZonaFace'
bm0 = bmesh.new(); bm0.from_mesh(me); bm0.faces.ensure_lookup_table(); comp = [-1] * len(bm0.faces); k = 0
for f in bm0.faces:
    if comp[f.index] >= 0: continue
    pilha = [f]; comp[f.index] = k
    while pilha:
        g = pilha.pop()
        for e in g.edges:
            for h in e.link_faces:
                if comp[h.index] < 0: comp[h.index] = k; pilha.append(h)
    k += 1
cz = np.array([f.calc_center_median().z for f in bm0.faces]); bm0.free(); comp = np.array(comp); maior = np.bincount(comp).argmax()
zc = np.bincount(comp, weights=cz) / np.bincount(comp)                     # altura media de cada ilha
_yy = np.array([p_.center.y for p_ in me.polygons]); yc_ = np.bincount(comp, weights=_yy) / np.bincount(comp)
_corpo = (np.arange(len(zc)) == maior) | ((yc_ > 9.0) & (zc > 2.0))      # cauda propria fica no corpo
zf = np.where(_corpo[comp], 0, np.where(zc[comp] < 2.0, 2, 1)).astype(np.int32)   # 1 chifre, 2 casco
me.attributes["ZonaFace"].data.foreach_set("value", zf)
ch = np.zeros(n, bool); cs_v = np.zeros(n, bool)
for p in me.polygons:
    if zf[p.index] == 1: ch[list(p.vertices)] = True
    if zf[p.index] == 2: cs_v[list(p.vertices)] = True
L = C[:, 1].max() - C[:, 1].min(); H = C[:, 2].max()
baixos = C[(C[:, 2] < 0.06 * H) & ~ch]; yf = baixos[baixos[:, 1] < 0][:, 1].mean(); yt = baixos[baixos[:, 1] >= 0][:, 1].mean()
def topo(y, f=0.04):
    s = C[(np.abs(C[:, 1] - y) < f * L) & (np.abs(C[:, 0]) < 3) & ~ch]; return float(s[:, 2].max())
corpo = C[~ch]; ys = np.linspace(C[:, 1].min(), C[:, 1].max(), 60); tops = [topo(y, 0.01) if ((np.abs(C[:, 1] - y) < 0.01 * L) & ~ch & (np.abs(C[:, 0]) < 3)).any() else 0 for y in ys]
i = int(np.argmax(tops))
me.calc_loop_triangles(); uv = me.uv_layers.active.data
a3 = sum(t.area for t in me.loop_triangles)
a2 = 0.0
for t in me.loop_triangles:
    u = [uv[l].uv for l in t.loops]; a2 += abs((u[1] - u[0]).cross(u[2] - u[0])) / 2
bm = bmesh.new(); bm.from_mesh(me); uvl = bm.loops.layers.uv.active
# ilhas de UV por conectividade em UV
pai = {}
def r(x):
    while pai.setdefault(x, x) != x: pai[x] = pai[pai[x]]; x = pai[x]
    return x
for f in bm.faces:
    for l in f.loops:
        k = (l.vert.index, round(l[uvl].uv.x, 6), round(l[uvl].uv.y, 6)); kn = (l.link_loop_next.vert.index, round(l.link_loop_next[uvl].uv.x, 6), round(l.link_loop_next[uvl].uv.y, 6))
        pai[r(k)] = r(kn)
ilhas = len({r(k) for k in list(pai)})
tri_ch = int(sum(len(p.vertices) - 2 for p in me.polygons if zf[p.index] == 1)); tri_cs = int(sum(len(p.vertices) - 2 for p in me.polygons if zf[p.index] == 2)); bm.free()
imgs = [(im.name, im.filepath, os.path.exists(bpy.path.abspath(im.filepath)) if im.filepath else None, list(im.size)) for im in bpy.data.images if im.users]
rel = {"cernelha_ombro_studs": round(topo(yf), 2), "topo_corcova_studs": round(tops[i], 2), "y_topo_corcova": round(float(ys[i]), 2),
       "garupa_studs": round(topo(yt), 2), "altura_total_com_chifres": round(float(H), 2), "ponta_chifre_z": round(float(C[ch][:, 2].max()), 2),
       "comprimento_total_com_cauda": round(float(L), 2), "largura_total_chifres": round(float(C[:, 0].max() - C[:, 0].min()), 2),
       "largura_corpo": round(float(corpo[:, 0].max() - corpo[:, 0].min()), 2),
       "tris_total": len(me.loop_triangles), "tris_chifres": tri_ch, "tris_cascos": tri_cs, "tris_corpo": len(me.loop_triangles) - tri_ch - tri_cs, "ilhas_malha": int(comp.max() + 1), "verts": n,
       "ilhas_uv": ilhas, "uso_uv_area": round(a2, 3), "densidade_texel_2048_px_por_stud": round(float(np.sqrt(a2 / a3) * 2048), 1),
       "densidade_texel_1024_px_por_stud": round(float(np.sqrt(a2 / a3) * 1024), 1), "imagens": imgs}
print("MEDIDAS", json.dumps(rel, ensure_ascii=False)); json.dump(rel, open(JS, "w"), indent=1, ensure_ascii=False)
T = np.array([[tuple(uv[l].uv) for l in t.loops] for t in me.loop_triangles], np.float32); np.save(UVP.replace(".png", ".npy"), T)
bpy.ops.wm.save_mainfile(); print("UV_OK")
