"""Chifres simetricos: o Meshy esticou o chifre do lado da camera (-X) para a frente (aparece como lamina na vista de
frente); o chifre +X tem a forma de bisao (sai para fora e sobe em crescente). Remove as cascas do chifre -X e cria a
copia espelhada (x -> -x) das cascas do chifre +X, com as mesmas UVs (mesma textura) e a ordem das faces invertida.
Cascas de chifre: nucleo = sat < 0,26 e >= 1000 verts na regiao da cabeca; anexas = sat < 0,30 cuja caixa toca
(folga 0,3) a caixa de um nucleo do mesmo lado. Feito por arrays (a malha tem ~4 milhoes de triangulos).
Uso: blender -b E1_neutro.blend -P 13_chifres_simetricos.py -- <cascas.json> <saida.blend> <relatorio.json> [lado_bom=+1]"""
import bpy, sys, json, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; tab = json.load(open(A[0])); SAIDA, JS = A[1], A[2]; BOM = int(A[3]) if len(A) > 3 else 1
ob = bpy.data.objects["Bufalo_Meshy"]; me = ob.data; n = len(me.vertices)
C = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
cs = np.empty(n, np.int32); me.attributes["Casca"].data.foreach_get("value", cs); k = len(tab)
cnt = np.bincount(cs, minlength=k).astype(np.float32)
cen = np.stack([np.bincount(cs, weights=C[:, i], minlength=k) for i in range(3)], 1) / np.maximum(cnt, 1)[:, None]
mn = np.full((k, 3), 1e9, np.float32); mx = np.full((k, 3), -1e9, np.float32)
for i in range(3): np.minimum.at(mn[:, i], cs, C[:, i]); np.maximum.at(mx[:, i], cs, C[:, i])
sat = np.array([c["sat"] for c in tab]); y0 = C[:, 1].min()
regiao = (mx[:, 1] < y0 + 7.0) & (mn[:, 2] > 5.5)
nucleo = np.nonzero((sat < 0.26) & regiao & (cnt >= 1000))[0]
cand = np.nonzero((sat < 0.30) & regiao)[0]
sel = set(nucleo.tolist())
for c in cand:
    for q in nucleo:
        if np.sign(cen[c, 0]) == np.sign(cen[q, 0]) and np.all(mn[c] <= mx[q] + 0.3) and np.all(mx[c] >= mn[q] - 0.3): sel.add(int(c)); break
sel = np.array(sorted(sel)); lado = np.sign(cen[sel, 0])
bons, ruins = sel[lado == BOM], sel[lado != BOM]
print("NUCLEO", nucleo.tolist(), "BONS", bons.tolist(), "RUINS", ruins.tolist())
eh_bom = np.isin(cs, bons); eh_ruim = np.isin(cs, ruins)
# arrays da malha
nl = len(me.loops); npoly = len(me.polygons)
ls = np.empty(npoly, np.int32); me.polygons.foreach_get("loop_start", ls); lt = np.empty(npoly, np.int32); me.polygons.foreach_get("loop_total", lt)
vi = np.empty(nl, np.int32); me.loops.foreach_get("vertex_index", vi)
uv = np.empty(nl * 2, np.float32); me.uv_layers.active.data.foreach_get("uv", uv); uv = uv.reshape(-1, 2)
mi = np.empty(npoly, np.int32); me.polygons.foreach_get("material_index", mi)
assert np.all(lt == 3), "esperava so triangulos"
T = vi.reshape(-1, 3); TU = uv.reshape(-1, 3, 2)
manter_v = ~eh_ruim; novo_idx = np.cumsum(manter_v) - 1
manter_f = manter_v[T].all(1)
V1 = C[manter_v]; F1 = novo_idx[T[manter_f]]; U1 = TU[manter_f]; M1 = mi[manter_f]; CS1 = cs[manter_v]
# copia espelhada do chifre bom
vb = np.nonzero(eh_bom)[0]; mapa = -np.ones(n, np.int64); mapa[vb] = len(V1) + np.arange(len(vb))
Vm = C[vb].copy(); Vm[:, 0] *= -1
fb = eh_bom[T].all(1)
Fm = mapa[T[fb]][:, ::-1]; Um = TU[fb][:, ::-1]; Mm = mi[fb]
V = np.concatenate([V1, Vm]); F = np.concatenate([F1, Fm]).astype(np.int32); U = np.concatenate([U1, Um]); MI = np.concatenate([M1, Mm])
CSn = np.concatenate([CS1, cs[vb] + 100000])        # casca espelhada = id + 100000
novo = bpy.data.meshes.new("Bufalo_Meshy_E1")
novo.vertices.add(len(V)); novo.vertices.foreach_set("co", V.ravel())
novo.loops.add(len(F) * 3); novo.loops.foreach_set("vertex_index", F.ravel())
novo.polygons.add(len(F)); novo.polygons.foreach_set("loop_start", np.arange(0, len(F) * 3, 3, dtype=np.int32)); novo.polygons.foreach_set("loop_total", np.full(len(F), 3, np.int32))
novo.polygons.foreach_set("material_index", MI)
uvl = novo.uv_layers.new(name="UVMap"); uvl.data.foreach_set("uv", U.reshape(-1).astype(np.float32))
for m in me.materials: novo.materials.append(m)
novo.polygons.foreach_set("use_smooth", np.ones(len(F), bool))
novo.update(calc_edges=True); novo.validate(verbose=False)
at = novo.attributes.new("Casca", "INT", "POINT"); at.data.foreach_set("value", CSn.astype(np.int32))
z = np.zeros(len(V), np.int32); z[np.isin(CSn, np.concatenate([bons, bons + 100000]))] = 1
novo.attributes.new("Zona", "INT", "POINT").data.foreach_set("value", z)
velho = ob.data; ob.data = novo; bpy.data.meshes.remove(velho); novo.name = "Bufalo_Meshy"
rel = {"lado_mantido": BOM, "cascas_mantidas_e_espelhadas": bons.tolist(), "cascas_removidas": ruins.tolist(),
       "verts_removidos": int(eh_ruim.sum()), "verts_espelhados": int(len(vb)), "tris_final": int(len(F)), "verts_final": int(len(V))}
json.dump(rel, open(JS, "w"), indent=1); print("CHIFRES", json.dumps(rel))
bpy.ops.wm.save_as_mainfile(filepath=SAIDA); print("CHIFRES_OK")
