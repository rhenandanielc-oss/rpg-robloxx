"""Classifica vertices em zonas (atributo inteiro 'Zona' no ponto: 0 pelo/pele, 1 chifre, 2 casco) pela cor do albedo
amostrada nas UVs + regiao geometrica + componentes conexos dentro da zona. Grava tambem grupos de vertices.
Uso: blender -b <arquivo.blend> -P 10_zonas.py -- <saida.blend> <relatorio.json>"""
import bpy, sys, json, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; SAIDA, JS = A[0], A[1]
ob = bpy.data.objects["Bufalo_Meshy"]; me = ob.data
img = None
for nd in me.materials[0].node_tree.nodes:
    if nd.type == "TEX_IMAGE" and nd.outputs["Color"].links and nd.outputs["Color"].links[0].to_socket.name == "Base Color": img = nd.image
w, h = img.size; px = np.empty(w * h * 4, np.float32); img.pixels.foreach_get(px); px = px.reshape(h, w, 4)[:, :, :3]
nl = len(me.loops); uv = np.empty(nl * 2, np.float32); me.uv_layers.active.data.foreach_get("uv", uv); uv = uv.reshape(-1, 2)
vi = np.empty(nl, np.int32); me.loops.foreach_get("vertex_index", vi)
xs = np.clip((uv[:, 0] % 1) * w, 0, w - 1).astype(int); ys = np.clip((uv[:, 1] % 1) * h, 0, h - 1).astype(int)
cor_l = px[ys, xs]; n = len(me.vertices)
cor = np.zeros((n, 3), np.float32); cnt = np.zeros(n, np.float32)
np.add.at(cor, vi, cor_l); np.add.at(cnt, vi, 1); cor /= np.maximum(cnt, 1)[:, None]
C = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
mx, mn = cor.max(1), cor.min(1); sat = (mx - mn) / np.maximum(mx, 1e-4)        # cor em linear (pixels do Blender)
y0 = C[:, 1].min(); H = C[:, 2].max()
cand_ch = (sat < 0.42) & (mx > 0.06) & (C[:, 1] < y0 + 7.5) & (C[:, 2] > 0.40 * H)
cand_cs = (sat < 0.45) & (C[:, 2] < 1.6)
# componentes conexos dentro de cada zona (pelas arestas); mantem os grandes
ne = len(me.edges); ed = np.empty(ne * 2, np.int32); me.edges.foreach_get("vertices", ed); ed = ed.reshape(-1, 2)
def componentes(mask, minimo):
    pai = np.arange(n)
    def raiz(i):
        while pai[i] != i: pai[i] = pai[pai[i]]; i = pai[i]
        return i
    e = ed[mask[ed[:, 0]] & mask[ed[:, 1]]]
    for a, b in e:
        ra, rb = raiz(a), raiz(b)
        if ra != rb: pai[ra] = rb
    idx = np.nonzero(mask)[0]; r = np.array([raiz(i) for i in idx]); u, c = np.unique(r, return_counts=True)
    bons = set(u[c >= minimo]); return idx[np.array([x in bons for x in r])] if len(idx) else idx, sorted(c.tolist(), reverse=True)[:6]
ch, tam_ch = componentes(cand_ch, 3000); cs, tam_cs = componentes(cand_cs, 800)
z = np.zeros(n, np.int32); z[ch] = 1; z[cs] = 2
at = me.attributes.get("Zona") or me.attributes.new("Zona", "INT", "POINT"); at.data.foreach_set("value", z)
for nome, idx in (("Chifres", ch), ("Cascos", cs)):
    g = ob.vertex_groups.get(nome) or ob.vertex_groups.new(name=nome); g.add(idx.tolist(), 1.0, "REPLACE")
lados = {"chifre_x_neg": int((C[ch, 0] < 0).sum()), "chifre_x_pos": int((C[ch, 0] >= 0).sum())}
rel = {"chifre_verts": int(len(ch)), "casco_verts": int(len(cs)), "maiores_comp_chifre": tam_ch, "maiores_comp_casco": tam_cs, **lados}
if len(ch):
    for s, nome in ((-1, "neg"), (1, "pos")):
        P = C[ch][(C[ch, 0] * s) > 0]
        if len(P): rel["chifre_" + nome + "_bbox"] = [P.min(0).round(2).tolist(), P.max(0).round(2).tolist()]
print("ZONAS", json.dumps(rel)); json.dump(rel, open(JS, "w"), indent=1)
bpy.ops.wm.save_as_mainfile(filepath=SAIDA); print("ZONAS_OK")
