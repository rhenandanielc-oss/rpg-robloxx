"""Boca simples para abrir no rig (sem dentes/presas; anatomia bovina): fenda fina ao longo da linha dos labios ate a
comissura + cavidade elipsoidal atras dos labios (paredes dos labios >= 0,10), por booleano EXATO no corpo da E3.
O interior usa um quadrado LIVRE do atlas (mesma textura do corpo: um SurfaceAppearance por MeshPart), pintado de
vermelho-escuro com a borda quase preta (boca fechada so mostra a linha). Atributo de face 'Boca' = 1 no interior.
Texturas copiadas para <dir_tex_saida> (as aprovadas ficam intactas).
Uso: blender -b Bufalo_Colossal_E3_partes.blend -P 41_boca.py -- <saida.blend> <dir_tex_entrada> <dir_tex_saida>"""
import bpy, bmesh, sys, os, math, shutil, json
import numpy as np
from mathutils import Vector as V
A = sys.argv[sys.argv.index("--") + 1:]; SAIDA, TIN, TOUT = [os.path.abspath(a) for a in A[:3]]
os.makedirs(TOUT, exist_ok=True)
for f in os.listdir(TIN):
    if f.endswith(".png") and "sem_fios" not in f: shutil.copyfile(os.path.join(TIN, f), os.path.join(TOUT, f))
sc = bpy.context.scene; ob = bpy.data.objects["Bufalo_Colossal"]; me = ob.data
C = np.array([tuple(v.co) for v in me.vertices]); Y0 = C[:, 1].min()
# linha media do focinho: centro em x dos vertices da frente do focinho entre z 5 e 7
fr = C[(C[:, 1] < Y0 + 0.9) & (C[:, 2] > 5.0) & (C[:, 2] < 7.2)]; X0 = float((fr[:, 0].min() + fr[:, 0].max()) / 2)
# linha dos labios medida nas vistas (review/rig/focinho.png): frente z 5,47 em y ~ -13,05; comissura z 5,35 em y ~ -12,2
YF, ZF, YC, ZCm = Y0 - 0.3, 5.47, -12.20, 5.35
def labio_z(y): t = min(1.0, max(0.0, (y - YF) / (YC - YF))); return ZF + (ZCm - ZF) * t
# largura da boca: meia-largura do focinho na altura dos labios, menos 0,12 (comissura dentro da pele)
def meia_larg(y):
    s = C[(np.abs(C[:, 1] - y) < 0.12) & (np.abs(C[:, 2] - labio_z(y)) < 0.15)]
    return float(max(0.15, (s[:, 0].max() - s[:, 0].min()) / 2 - 0.12)) if len(s) else 0.5
print("BOCA X0 %.3f  Y0 %.2f  meia-largura na frente %.2f / meio %.2f" % (X0, Y0, meia_larg(-13.0), meia_larg(-12.6)))
# ---------------------------------------------------------------- quadrado livre do atlas (UV)
uvl = me.uv_layers["UV"]; me.calc_loop_triangles(); G = 256; occ = np.zeros((G, G), bool)
for t in me.loop_triangles:
    P = np.array([tuple(uvl.data[l].uv) for l in t.loops]) * G
    x0, y0 = np.maximum(np.floor(P.min(0)).astype(int) - 1, 0); x1, y1 = np.minimum(np.ceil(P.max(0)).astype(int) + 1, G - 1)
    occ[y0:y1 + 1, x0:x1 + 1] = True                              # caixa do triangulo (conservador)
rig = bpy.data.objects.get("Bufalo_Colossal_Rigidos")
if rig:
    rl = rig.data.uv_layers["UV"]; rig.data.calc_loop_triangles()
    for t in rig.data.loop_triangles:
        P = np.array([tuple(rl.data[l].uv) for l in t.loops]) * G
        x0, y0 = np.maximum(np.floor(P.min(0)).astype(int) - 1, 0); x1, y1 = np.minimum(np.ceil(P.max(0)).astype(int) + 1, G - 1)
        occ[y0:y1 + 1, x0:x1 + 1] = True
# maior quadrado vazio (programacao dinamica)
dp = np.zeros((G + 1, G + 1), int); best = (0, 0, 0)
for i in range(G):
    for j in range(G):
        if not occ[i, j]:
            dp[i + 1, j + 1] = 1 + min(dp[i, j + 1], dp[i + 1, j], dp[i, j])
            if dp[i + 1, j + 1] > best[0]: best = (dp[i + 1, j + 1], i, j)
lado, bi, bj = best; Q = (lado - 2) / G; U0, V0 = (bj - lado + 2) / G, (bi - lado + 2) / G
print("ATLAS quadrado livre: %.3f x %.3f em (%.3f, %.3f)" % (Q, Q, U0, V0))
# ---------------------------------------------------------------- cortadores (fenda + cavidade) com UV no quadrado livre
def cortador_fenda():
    m = bpy.data.meshes.new("_fenda"); bm = bmesh.new(); NY, NX = 14, 10; vs = {}
    for i in range(NY + 1):
        y = YF + (YC + 0.05 - YF) * i / NY; hw = meia_larg(min(y, YC)) * (1 - 0.6 * (i / NY) ** 3); h = 0.008 + 0.012 * (i / NY)            # fina na frente (boca fechada = linha), um pouco mais alta atras
        for j in range(NX + 1):
            x = X0 - hw + 2 * hw * j / NX; zc = labio_z(y)
            vs[(i, j, 0)] = bm.verts.new((x, y, zc - h)); vs[(i, j, 1)] = bm.verts.new((x, y, zc + h))
    for i in range(NY):
        for j in range(NX):
            for k in (0, 1):
                q = [vs[(i, j, k)], vs[(i + 1, j, k)], vs[(i + 1, j + 1, k)], vs[(i, j + 1, k)]]
                bm.faces.new(q if k == 1 else q[::-1])
    for i in range(NY):                                           # laterais
        for j, s in ((0, 1), (NX, -1)):
            q = [vs[(i, j, 0)], vs[(i + 1, j, 0)], vs[(i + 1, j, 1)], vs[(i, j, 1)]]; bm.faces.new(q if s == 1 else q[::-1])
    for i, s in ((0, 1), (NY, -1)):                               # frente / fundo
        for j in range(NX):
            q = [vs[(i, j, 0)], vs[(i, j + 1, 0)], vs[(i, j + 1, 1)], vs[(i, j, 1)]]; bm.faces.new(q if s == 1 else q[::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(m); bm.free()
    o = bpy.data.objects.new("_fenda", m); sc.collection.objects.link(o); return o
def cortador_elipsoide(nome, c, r):
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=20, v_segments=12, radius=1.0)
    for v in bm.verts: v.co = V((c[0] + v.co.x * r[0], c[1] + v.co.y * r[1], c[2] + v.co.z * r[2]))
    m = bpy.data.meshes.new(nome); bm.to_mesh(m); bm.free(); o = bpy.data.objects.new(nome, m); sc.collection.objects.link(o); return o
corts = [cortador_fenda(),
         # cavidades atras dos labios: o focinho na altura dos labios termina em y ~ -13,0 e o queixo fica em z ~ 5,2
         # (a 1a versao furava a parede dos labios e o queixo); paredes >= 0,3 na frente e ~0,1 embaixo
         cortador_elipsoide("_cav1", (X0, -12.15, labio_z(-12.15) + 0.05), (0.45, 0.42, 0.12)),
         cortador_elipsoide("_cav2", (X0, -11.70, labio_z(-11.70) + 0.07), (0.42, 0.40, 0.14))]
mat = me.materials[0]
for c in corts:
    c.data.materials.append(mat); ul = c.data.uv_layers.new(name="UV")
    for poly in c.data.polygons:
        for li in poly.loop_indices:
            p = c.data.vertices[c.data.loops[li].vertex_index].co
            u = (p.x - (X0 - 1.0)) / 2.0; w = (p.y - (-13.9)) / 2.2          # projecao de cima no quadrado livre
            ul.data[li].uv = (U0 + Q * min(1, max(0, u)), V0 + Q * min(1, max(0, w)))
n_antes = len(me.polygons)
# o booleano EXATO trata a malha toda como solido e "come" ilhas encaixadas (a cauda propria, cuja raiz entra na
# garupa): separa as ilhas que nao sao a maior antes e junta de volta depois
import bmesh as _bm3
_b = _bm3.new(); _b.from_mesh(me); _b.faces.ensure_lookup_table(); _cf = [-1] * len(_b.faces); _k = 0
for _f in _b.faces:
    if _cf[_f.index] >= 0: continue
    _p = [_f]; _cf[_f.index] = _k
    while _p:
        _g = _p.pop()
        for _e in _g.edges:
            for _h in _e.link_faces:
                if _cf[_h.index] < 0: _cf[_h.index] = _k; _p.append(_h)
    _k += 1
_b.free(); _cf = np.array(_cf); _maior = np.bincount(_cf).argmax(); extra = None
if _k > 1:
    extra = ob.copy(); extra.data = me.copy(); extra.name = "_ilhas_extra"; sc.collection.objects.link(extra)
    for _o, _apagar in ((ob, _cf != _maior), (extra, _cf == _maior)):
        _bb = _bm3.new(); _bb.from_mesh(_o.data); _bb.faces.ensure_lookup_table()
        _bm3.ops.delete(_bb, geom=[_bb.faces[i] for i in np.nonzero(_apagar)[0]], context="FACES")
        _bm3.ops.delete(_bb, geom=[v for v in _bb.verts if not v.link_faces], context="VERTS"); _bb.to_mesh(_o.data); _bb.free()
    print("BOCA ilhas separadas antes do booleano:", _k - 1, "tris", sum(len(p.vertices) - 2 for p in extra.data.polygons))
for x in sc.objects: x.select_set(False)
ob.select_set(True); bpy.context.view_layer.objects.active = ob
for c in corts:
    bo = ob.modifiers.new("Boca", "BOOLEAN"); bo.operation = "DIFFERENCE"; bo.solver = "EXACT"; bo.object = c
    try: bo.material_mode = "TRANSFER"
    except Exception: pass
    bpy.ops.object.modifier_apply(modifier=bo.name)
for c in corts: bpy.data.objects.remove(c, do_unlink=True)
if extra is not None:
    for x in sc.objects: x.select_set(False)
    extra.select_set(True); ob.select_set(True); bpy.context.view_layer.objects.active = ob; bpy.ops.object.join()
# faces do interior = as que ficaram com UV dentro do quadrado livre
me = ob.data; uvl = me.uv_layers["UV"]; boca = np.zeros(len(me.polygons), bool)
for p in me.polygons:
    us = [uvl.data[li].uv for li in p.loop_indices]
    boca[p.index] = all(U0 - 1e-4 <= u.x <= U0 + Q + 1e-4 and V0 - 1e-4 <= u.y <= V0 + Q + 1e-4 for u in us)
at = me.attributes.get("Boca") or me.attributes.new("Boca", "INT", "FACE"); at.data.foreach_set("value", boca.astype(np.int32))
for p in me.polygons: p.material_index = 0
while len(me.materials) > 1: me.materials.pop(index=len(me.materials) - 1)
bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=bm.faces)
nm = sum(1 for e in bm.edges if not e.is_manifold); bd = sum(1 for e in bm.edges if e.is_boundary); bm.to_mesh(me); bm.free()
tri = sum(len(p.vertices) - 2 for p in me.polygons)
print("BOCA faces interiores", int(boca.sum()), "tris corpo", tri, "(antes %d)" % n_antes, "nao-manifold", nm, "bordas", bd)
# ---------------------------------------------------------------- pinta o quadrado do atlas (cor / normal / rugosidade)
for res in (2048, 1024):
    for k_, fn in (("cor", lambda yy, xx: None), ("normal", None), ("rugosidade", None)):
        f = os.path.join(TOUT, "Bufalo_Colossal_%s_%d.png" % (k_, res))
        im = bpy.data.images.load(f, check_existing=False); im.colorspace_settings.name = "sRGB" if k_ == "cor" else "Non-Color"
        a = np.array(im.pixels[:], np.float32).reshape(res, res, 4)
        i0, i1 = int(V0 * res), int((V0 + Q) * res); j0, j1 = int(U0 * res), int((U0 + Q) * res)
        if k_ == "cor":
            yy = np.linspace(0, 1, i1 - i0)[:, None]; xx = np.linspace(0, 1, j1 - j0)[None, :]
            # posicao no mundo da projecao: y = -13,9 + 2,2*v ; fundo da boca (y maior) mais rosado; frente (labios) escura
            prof = np.clip((yy * 2.2 - 1.25) / 0.9, 0, 1) ** 1.5      # quase preto ate y ~ -12,65 (perto dos labios)
            base = np.array([0.055, 0.020, 0.018]) * (1 - prof[..., None]) + np.array([0.32, 0.09, 0.09]) * prof[..., None]
            a[i0:i1, j0:j1, :3] = base * (0.92 + 0.08 * np.random.default_rng(1).random((i1 - i0, j1 - j0, 1)))
        elif k_ == "normal": a[i0:i1, j0:j1, :3] = (0.5, 0.5, 1.0)
        else: a[i0:i1, j0:j1, :3] = 0.9            # fosco: com 0,5 a fenda fechada refletia uma linha clara
        im.pixels[:] = a.ravel(); im.filepath_raw = f; im.file_format = "PNG"; im.save(); bpy.data.images.remove(im)
# material do arquivo passa a apontar para as texturas novas
for o in (ob, rig):
    if not o: continue
    for nd in o.data.materials[0].node_tree.nodes:
        if nd.type == "TEX_IMAGE" and nd.image and nd.image.filepath:
            nome = os.path.basename(bpy.path.abspath(nd.image.filepath)); novo = os.path.join(TOUT, nome)
            if os.path.exists(novo): cs = nd.image.colorspace_settings.name; nd.image = bpy.data.images.load(novo, check_existing=True); nd.image.colorspace_settings.name = cs
json.dump({"X0": X0, "Y0": Y0, "YF": YF, "ZF": ZF, "YC": YC, "ZC": ZCm, "atlas": [U0, V0, Q], "faces_boca": int(boca.sum()), "tris_corpo": tri},
          open(os.path.join(os.path.dirname(SAIDA), "boca.json"), "w"), indent=1)
bpy.ops.wm.save_as_mainfile(filepath=SAIDA, relative_remap=True); print("BOCA_OK")
