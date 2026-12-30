"""Separa a sopa do Meshy em cascas soltas (sem mudar geometria) e mede por casca: n verts, caixa, cor media sRGB
do albedo (amostrada nas UVs), saturacao e valor. Grava a tabela em JSON e um atributo de ponto 'Casca' (indice)
no objeto unido de volta, para as etapas seguintes filtrarem por casca.
Uso: blender -b <entrada.blend> -P 11_cascas.py -- <saida.blend> <cascas.json>"""
import bpy, sys, json, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; SAIDA, JS = A[0], A[1]
ob = bpy.data.objects["Bufalo_Meshy"]; me = ob.data
img = None
for nd in me.materials[0].node_tree.nodes:
    if nd.type == "TEX_IMAGE" and nd.outputs["Color"].links and nd.outputs["Color"].links[0].to_socket.name == "Base Color": img = nd.image
w, h = img.size; px = np.empty(w * h * 4, np.float32); img.pixels.foreach_get(px); px = px.reshape(h, w, 4)[:, :, :3]
px = np.where(px <= 0.0031308, px * 12.92, 1.055 * np.power(np.maximum(px, 0), 1 / 2.4) - 0.055)      # linear -> sRGB
n = len(me.vertices); nl = len(me.loops)
uv = np.empty(nl * 2, np.float32); me.uv_layers.active.data.foreach_get("uv", uv); uv = uv.reshape(-1, 2)
vi = np.empty(nl, np.int32); me.loops.foreach_get("vertex_index", vi)
xs = np.clip((uv[:, 0] % 1) * w, 0, w - 1).astype(int); ys = np.clip((uv[:, 1] % 1) * h, 0, h - 1).astype(int)
cor = np.zeros((n, 3), np.float32); cnt = np.zeros(n, np.float32); np.add.at(cor, vi, px[ys, xs]); np.add.at(cnt, vi, 1); cor /= np.maximum(cnt, 1)[:, None]
# componentes conexos por arestas (uniao-busca vetorizada por propagacao de rotulo minimo)
ne = len(me.edges); ed = np.empty(ne * 2, np.int32); me.edges.foreach_get("vertices", ed); ed = ed.reshape(-1, 2)
lab = np.arange(n, dtype=np.int64)
for it in range(200):
    a, b = lab[ed[:, 0]], lab[ed[:, 1]]; m = np.minimum(a, b)
    novo = lab.copy(); np.minimum.at(novo, ed[:, 0], m); np.minimum.at(novo, ed[:, 1], m); novo = novo[novo]
    if np.array_equal(novo, lab): break
    lab = novo
u, inv = np.unique(lab, return_inverse=True); print("CASCAS", len(u), "iteracoes", it)
C = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
k = len(u); cntc = np.bincount(inv, minlength=k).astype(np.float32)
media = np.stack([np.bincount(inv, weights=cor[:, i], minlength=k) for i in range(3)], 1) / cntc[:, None]
cen = np.stack([np.bincount(inv, weights=C[:, i], minlength=k) for i in range(3)], 1) / cntc[:, None]
mn = np.full((k, 3), 1e9, np.float32); mx = np.full((k, 3), -1e9, np.float32)
for i in range(3): np.minimum.at(mn[:, i], inv, C[:, i]); np.maximum.at(mx[:, i], inv, C[:, i])
v = media.max(1); s = (v - media.min(1)) / np.maximum(v, 1e-4)
tab = [{"id": int(i), "n": int(cntc[i]), "centro": cen[i].round(3).tolist(), "min": mn[i].round(3).tolist(), "max": mx[i].round(3).tolist(),
        "cor": media[i].round(3).tolist(), "sat": round(float(s[i]), 3), "val": round(float(v[i]), 3)} for i in range(k)]
json.dump(tab, open(JS, "w")); at = me.attributes.get("Casca") or me.attributes.new("Casca", "INT", "POINT"); at.data.foreach_set("value", inv.astype(np.int32))
bpy.ops.wm.save_as_mainfile(filepath=SAIDA); print("CASCAS_OK", k)
