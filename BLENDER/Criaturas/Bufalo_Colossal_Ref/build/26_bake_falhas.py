"""Corrige texels de bake sem acerto (pretos): na base dos chifres a fonte tem furos (cascas de chifre removidas) e
o raio curto nao acha superficie. Segunda passada com alcance maior (fonte com os chifres incluidos) e composicao
SO nos texels falhos (cor quase preta dentro das ilhas de UV). Regrava mestre e 1024.
Uso: blender -b <jogo.blend> -P 26_bake_falhas.py -- <dir_tex> [extrusao=0.8] [limiar=0.03]"""
import bpy, sys, os, time
import numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; TEX = os.path.abspath(A[0]); EXT = float(A[1]) if len(A) > 1 else 0.8; LIM = float(A[2]) if len(A) > 2 else 0.03
sc = bpy.context.scene; lo = bpy.data.objects["Bufalo_Colossal"]; hi = bpy.data.objects["Bufalo_HIGH_fonte"]
hi.hide_render = False; hi.hide_viewport = False
nt = lo.data.materials[0].node_tree
IM = {k: nt.nodes[k].image for k in ("cor", "normal", "rugosidade")}; RES = IM["cor"].size[0]
BASE = {k: np.array(im.pixels[:], np.float32).reshape(RES, RES, 4) for k, im in IM.items()}
# texels cobertos pelas ilhas (rasterizacao da UV) para nao confundir fundo com falha
lo.data.calc_loop_triangles(); uv = lo.data.uv_layers.active.data; cob = np.zeros((RES, RES), bool)
for t in lo.data.loop_triangles:
    P = np.array([uv[l].uv for l in t.loops]) * RES
    x0, y0 = np.maximum(np.floor(P.min(0)).astype(int), 0); x1, y1 = np.minimum(np.ceil(P.max(0)).astype(int), RES - 1)
    X, Y = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
    (ax, ay), (bx, by), (cx, cy) = P; den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
    if abs(den) < 1e-12: continue
    l1 = ((by - cy) * (X - cx) + (cx - bx) * (Y - cy)) / den; l2 = ((cy - ay) * (X - cx) + (ax - cx) * (Y - cy)) / den
    d = (l1 >= -0.02) & (l2 >= -0.02) & (1 - l1 - l2 >= -0.02); yy, xx = np.nonzero(d); cob[y0 + yy, x0 + xx] = True
falha = cob & (BASE["cor"][..., :3].max(-1) < LIM)
print("TEXELS cobertos", int(cob.sum()), "falhos", int(falha.sum()), "(%.2f%%)" % (100 * falha.sum() / max(1, cob.sum())), flush=True)
sc.render.engine = "CYCLES"; sc.cycles.samples = 4; bk = sc.render.bake; bk.margin = 8
novas = {}
for k, im in IM.items():
    n = bpy.data.images.new("_b2_" + k, RES, RES, alpha=False, float_buffer=(k == "normal")); n.colorspace_settings.name = im.colorspace_settings.name; novas[k] = n
for o in sc.objects: o.select_set(False)
hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active = lo
for k, tipo, kw in (("cor", "DIFFUSE", {"pass_filter": {"COLOR"}}), ("normal", "NORMAL", {"normal_space": "TANGENT"}), ("rugosidade", "ROUGHNESS", {})):
    nd = nt.nodes[k]; velho = nd.image; nd.image = novas[k]
    for x in nt.nodes: x.select = False
    nd.select = True; nt.nodes.active = nd
    bk.use_selected_to_active = True; bk.cage_extrusion = EXT; bk.max_ray_distance = 3 * EXT
    t = time.time(); bpy.ops.object.bake(type=tipo, **kw); print("BAKE2", k, round(time.time() - t, 1), "s", flush=True)
    B2 = np.array(novas[k].pixels[:], np.float32).reshape(RES, RES, 4); nd.image = velho
    BASE[k][falha] = B2[falha]
ainda = cob & (BASE["cor"][..., :3].max(-1) < LIM); print("TEXELS ainda falhos", int(ainda.sum()), flush=True)
# o que restar: cor/rugosidade pela media dos vizinhos validos (difusao), normal plana
if ainda.any():
    for k in ("cor", "rugosidade"):
        I = BASE[k].copy(); ok = ~ainda
        for _ in range(64):
            acc = np.zeros_like(I); cnt = np.zeros(I.shape[:2], np.float32)
            for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                s = np.roll(np.roll(I, dy, 0), dx, 1); m = np.roll(np.roll(ok, dy, 0), dx, 1)
                acc += s * m[..., None]; cnt += m
            novo = (~ok) & (cnt > 0); I[novo] = acc[novo] / cnt[novo][:, None]; ok = ok | novo
            if ok[ainda].all(): break
        BASE[k][ainda] = I[ainda]
    BASE["normal"][ainda, :3] = (0.5, 0.5, 1.0)
for k, im in IM.items():
    im.pixels[:] = BASE[k].ravel(); im.filepath_raw = os.path.join(TEX, "Bufalo_Colossal_%s_%d.png" % (k, RES)); im.file_format = "PNG"; im.save()
    c = im.copy(); c.scale(1024, 1024); c.filepath_raw = os.path.join(TEX, "Bufalo_Colossal_%s_1024.png" % k); c.file_format = "PNG"; c.save(); bpy.data.images.remove(c)
for n in novas.values(): bpy.data.images.remove(n)
sc.render.engine = "BLENDER_EEVEE"; hi.hide_render = True; hi.hide_viewport = True
bpy.ops.wm.save_mainfile(); print("FALHAS_OK")
