"""Idades do Crocodilo Primordial (20/12/2026) [PROVISORIO ate o usuario ver]. Oficial (RPG_02): Ovo, Bebe, Jovem, Pre-adulto, Adulto, Anciao.
Mesma malha, UV, pesos e 34 ossos do Adulto P1 (os clipes e as aparencias de missao servem em todas). O Adulto nao e alterado.
Pernas com o comprimento do Adulto no modelo normalizado (licao do Lobo: perna diferente afunda/flutua nos clipes); o tamanho e Model:ScaleTo no jogo.
Corpo/cabeca/cauda: escala por osso nos eixos do mundo (x largura, y comprimento, z altura). Escamas do dorso: alisadas (novo) ou aumentadas (anciao).
Uso: blender -b CR_Crocodilo_Rig_Olhos_P1.blend --factory-startup -P idades/idades_croc.py -- <Idade> [cor] [glb] [render]"""
import bpy, sys, os, json, math
import numpy as np
from mathutils import Vector as V
a = sys.argv[sys.argv.index("--") + 1:]; IDADE = a[0]
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.dirname(AQUI); OUT = os.path.join(AQUI, "export_r1"); os.makedirs(OUT, exist_ok=True)
ESCALA = {"Filhote": 0.30, "Jovem": 0.60, "PreAdulto": 0.83, "Adulto": 1.0, "Anciao": 1.10}
# cab = cabeca; foc = comprimento do focinho sobre cab; olho = globo e palpebras sobre cab; tronco/cauda = (x, y, z); escama = 0 igual, <0 alisa, >0 aumenta
P = {
 "Filhote":   dict(cab=1.52, foc=0.60, olho=1.62, pesc=(1.08, 0.74, 1.12), tronco=(0.76, 0.74, 0.84), cauda=(0.64, 0.78, 0.70), perna=0.74, pata=0.96, escama=-0.92, dente=0.72),
 "Jovem":     dict(cab=1.20, foc=0.82, olho=1.28, dente=0.35, pesc=(0.98, 0.92, 0.98), tronco=(0.84, 0.94, 0.90), cauda=(0.80, 0.92, 0.86), perna=0.88, pata=1.00, escama=-0.45),
 "PreAdulto": dict(cab=1.04, foc=0.96, olho=1.06, pesc=(0.96, 0.98, 0.96), tronco=(0.92, 0.98, 0.95), cauda=(0.91, 0.97, 0.94), perna=0.95, pata=1.00, escama=-0.18),
 "Adulto": None,
 "Anciao":    dict(cab=1.06, foc=1.00, olho=0.94, pesc=(1.17, 1.00, 1.15), tronco=(1.10, 1.00, 1.05), cauda=(1.12, 1.00, 1.06), perna=1.10, pata=1.05, escama=0.45),
}[IDADE]
sc = bpy.context.scene; ARM = bpy.data.objects["CR_Croc_Rig"]; MB = bpy.data.objects["CR_Croc_LOW"]
for pb in ARM.pose.bones:
    for c in list(pb.constraints): pb.constraints.remove(c)
    pb.matrix_basis.identity()
for o in list(bpy.data.objects):
    if o not in (ARM, MB): bpy.data.objects.remove(o)
me = MB.data; n = len(me.vertices); co = np.empty(n * 3); me.vertices.foreach_get("co", co); co = co.reshape(-1, 3); co0 = co.copy()
nomes = [g.name for g in MB.vertex_groups]; W = np.zeros((n, len(nomes)))
for v in me.vertices:
    for g in v.groups: W[v.index, g.group] = g.weight
W /= np.maximum(W.sum(1, keepdims=True), 1e-9); gi = {k: i for i, k in enumerate(nomes)}
def peso(*pref): return sum(W[:, gi[k]] for k in nomes if k.startswith(pref))
ed = np.empty(len(me.edges) * 2, int); me.edges.foreach_get("vertices", ed); ed = ed.reshape(-1, 2)
grau = np.bincount(ed.ravel(), minlength=n)[:, None].astype(float)
def suaviza(x, it, lam=0.5):
    for _ in range(it):
        s = np.zeros_like(x); np.add.at(s, ed[:, 0], x[ed[:, 1]]); np.add.at(s, ed[:, 1], x[ed[:, 0]]); x = x + lam * (s / np.maximum(grau, 1) - x)
    return x
SELA = None; SELA_Y = (0, -9)
if IDADE in ("Anciao", "Adulto"):                                 # montavel (oficial): a sela do Adulto acompanha a mesma deformacao
    with bpy.data.libraries.load(os.path.join(RAIZ, "CR_Crocodilo_Sela_Atlas_P1.blend"), link=False) as (src, dst): dst.objects = ["CR_Croc_Sela"]
    SELA = dst.objects[0]; sc.collection.objects.link(SELA); SELA.parent = ARM
    for m in SELA.modifiers:
        if m.type == "ARMATURE": m.object = ARM
    for o in list(bpy.data.objects):
        if o not in (ARM, MB, SELA): bpy.data.objects.remove(o)
    ys = [v.co.y for v in SELA.data.vertices]; SELA_Y = ((min(ys) + max(ys)) / 2, (max(ys) - min(ys)) / 2 + 0.3)
BO = {b.name: b for b in ARM.data.bones}; novo = {b.name: (np.array(b.head_local), np.array(b.tail_local)) for b in ARM.data.bones}
if P:
    if P["escama"]:                                               # placas do dorso, pescoco e crista da cauda
        nrm = np.empty(n * 3); me.vertices.foreach_get("normal", nrm); nrm = nrm.reshape(-1, 3)
        liso = suaviza(co, 14); m = np.clip((suaviza(nrm, 6)[:, 2] + 0.05) / 0.45, 0, 1) * np.clip(peso("Pelve", "Coluna", "Pescoco", "Cauda"), 0, 1)
        m = suaviza(m[:, None], 4); d = (co - liso) * m
        if P["escama"] > 0: d[:, 2] = np.where(d[:, 2] > 0, d[:, 2], 0); d[:, :2] *= 0.3; d *= np.clip((np.abs(co[:, 1] - SELA_Y[0]) - SELA_Y[1]) / 1.0, 0, 1)[:, None]   # sob a sela as placas ficam como no Adulto
        co = co + P["escama"] * d
    if P.get("dente"):                                             # dentes menores: ponta recolhe para a gengiva (cor clara dentro da boca)
        im = bpy.data.images.load(os.path.join(RAIZ, "tex", "CR_Croc_cor_olhos_2048.png")); w, h = im.size; px = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(px); px = px.reshape(h, w, 4)[..., :3]; bpy.data.images.remove(im)
        luv = np.empty(len(me.loops) * 2); me.uv_layers[0].data.foreach_get("uv", luv); luv = luv.reshape(-1, 2); lv = np.empty(len(me.loops), int); me.loops.foreach_get("vertex_index", lv)
        cor = np.zeros((n, 3)); np.add.at(cor, lv, px[np.clip((luv[:, 1] * h).astype(int), 0, h - 1), np.clip((luv[:, 0] * w).astype(int), 0, w - 1)]); cor /= np.maximum(np.bincount(lv, minlength=n), 1)[:, None]
        md = ((cor @ [0.3, 0.59, 0.11] > 0.46) & (co0[:, 1] < -11.9) & (peso("Olho", "Palp") < 0.1)).astype(float)[:, None]; md = np.clip(suaviza(md, 2) * 1.8, 0, 1); DENTES = int((md > 0.5).sum())
        co = co + P["dente"] * md * (suaviza(co, 16) - co)
    S = {}
    for k in BO:
        if k in ("Cabeca", "Mandibula"): S[k] = np.diag((P["cab"], P["cab"] * P["foc"], P["cab"]))
        elif k[:4] in ("Olho", "Palp"): S[k] = np.eye(3) * P["cab"] * P["olho"]
        elif k.startswith("Pescoco"): S[k] = np.diag(P["pesc"])
        elif k in ("Pelve", "Coluna1", "Coluna2"): S[k] = np.diag(P["tronco"])
        elif k.startswith("Cauda"): S[k] = np.diag(P["cauda"])
        elif k == "Raiz": S[k] = np.eye(3)
        else:                                                     # perna: so a grossura, no eixo do proprio osso
            e = P["pata"] if k[:3] in ("Mao", "PeE", "PeD") else P["perna"]; y = np.array((BO[k].tail_local - BO[k].head_local).normalized())
            S[k] = np.eye(3) * e + np.outer(y, y) * (1 - e)
    T = {}
    for b in ARM.data.bones:                                      # pais antes dos filhos
        h = np.array(b.head_local); p = b.parent
        if not p: nh = h
        else:
            pn = "Cabeca" if b.name == "Mandibula" else p.name    # boca fecha igual: mandibula e cranio escalam em volta do mesmo ponto
            h0, n0 = T[pn]; nh = n0 + S[pn] @ (h - h0)
            if b.name[:-1] in ("Braco", "Coxa"): nh[2] = h[2]     # altura do quadril/ombro = Adulto: os pes ficam no chao em todos os clipes
        T[b.name] = (h, nh); novo[b.name] = (nh, nh + S[b.name] @ (np.array(b.tail_local) - h))
    res = np.zeros_like(co)
    for k, i in gi.items():
        h, nh = T[k]; q = nh + (co - h) @ S[k].T
        if IDADE == "Anciao" and k.startswith(("Pelve", "Coluna", "Pescoco", "Cauda")): b = co[:, 2] < h[2]; q[b, 2] = (nh[2] + (co[:, 2] - h[2]) * 0.965 - (nh[2] - h[2]))[b]   # engorda para os lados e para cima: a barriga nao desce no chao
        res += W[:, i:i + 1] * q
    co = res
    if SELA:
        for v in SELA.data.vertices:
            q = [(SELA.vertex_groups[g.group].name, g.weight) for g in v.groups if SELA.vertex_groups[g.group].name in T]; tt = sum(x[1] for x in q) or 1; c0 = np.array(v.co); v.co = sum((x[1] / tt) * (T[x[0]][1] + S[x[0]] @ (c0 - T[x[0]][0])) for x in q)
    me.vertices.foreach_set("co", co.ravel()); me.update()
    bpy.context.view_layer.objects.active = ARM; ARM.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
    rolos = {eb.name: eb.roll for eb in ARM.data.edit_bones}
    for eb in ARM.data.edit_bones: eb.use_connect = False
    for eb in ARM.data.edit_bones:                                # so a posicao muda; a direcao do osso fica igual (os clipes giram igual)
        h, t = novo[eb.name]; h = V(h); dirz = (BO[eb.name].tail_local - BO[eb.name].head_local).normalized(); comp = max((V(t) - h).length, 0.05)
        eb.head = h; eb.tail = h + dirz * comp; eb.roll = rolos[eb.name]
    bpy.ops.object.mode_set(mode="OBJECT")
bpy.context.view_layer.update()
pes = {k: float(co[W[:, gi[k]] > 0.5][:, 2].min()) for k in ("MaoE", "MaoD", "PeE", "PeD")}; pes0 = {k: float(co0[W[:, gi[k]] > 0.5][:, 2].min()) for k in pes}
# ---------------------------------------------------------------- cor da idade (a posicao no corpo vem do Adulto: faixas iguais em todas)
TEX = os.path.join(RAIZ, "tex"); arq = {"cor": os.path.join(TEX, "CR_Croc_cor_olhos_2048.png"), "normal": os.path.join(TEX, "CR_Croc_normal_olhos_2048.png")}
def ler(p):
    im = bpy.data.images.load(p); w, h = im.size; x = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(x); bpy.data.images.remove(im); return x.reshape(h, w, 4)
def gravar(x, p):
    h, w = x.shape[:2]; im = bpy.data.images.new("t", w, h); im.pixels.foreach_set(np.clip(x, 0, 1).astype(np.float32).ravel()); im.filepath_raw = p; im.file_format = "PNG"; im.save(); bpy.data.images.remove(im)
def mapa_posicao(R=1024):                                         # textura -> (x, y, z, peso do olho, peso da boca) no corpo do Adulto
    cache = os.path.join(OUT, "mapa_pos.npy")
    if os.path.exists(cache): return np.load(cache)
    me.calc_loop_triangles(); uv = me.uv_layers[0].data; M = np.full((R, R, 5), np.nan, np.float32)
    olho = peso("Olho", "Palp"); nz = np.empty(n * 3); me.vertices.foreach_get("normal", nz); nz = nz.reshape(-1, 3)[:, 2]
    for t in me.loop_triangles:
        q = np.array([uv[l].uv for l in t.loops]) * R - 0.5; x0, y0 = np.floor(q.min(0)).astype(int) - 1; x1, y1 = np.ceil(q.max(0)).astype(int) + 1
        xs, ys = np.meshgrid(np.arange(max(x0, 0), min(x1, R - 1) + 1), np.arange(max(y0, 0), min(y1, R - 1) + 1))
        d = (q[1, 1] - q[2, 1]) * (q[0, 0] - q[2, 0]) + (q[2, 0] - q[1, 0]) * (q[0, 1] - q[2, 1])
        if abs(d) < 1e-9: continue
        l0 = ((q[1, 1] - q[2, 1]) * (xs - q[2, 0]) + (q[2, 0] - q[1, 0]) * (ys - q[2, 1])) / d; l1 = ((q[2, 1] - q[0, 1]) * (xs - q[2, 0]) + (q[0, 0] - q[2, 0]) * (ys - q[2, 1])) / d; l2 = 1 - l0 - l1
        e = 0.6 * 2 / max(abs(d) ** 0.5, 1); ok = (l0 > -e) & (l1 > -e) & (l2 > -e)
        if not ok.any(): continue
        vs = list(t.vertices); A = np.column_stack((co0[vs], olho[vs], nz[vs])); M[ys[ok], xs[ok]] = l0[ok, None] * A[0] + l1[ok, None] * A[1] + l2[ok, None] * A[2]
    np.save(cache, M); return M
if "cor" in a and P:
    C = ler(arq["cor"]); M = np.repeat(np.repeat(mapa_posicao(), 2, 0), 2, 1); ok = ~np.isnan(M[..., 0]); M = np.nan_to_num(M); x, y, z, ol, nz = [M[..., i] for i in range(5)]
    rgb = C[..., :3].copy(); luz = rgb @ np.array([0.3, 0.59, 0.11], np.float32); sat = rgb.max(-1) - rgb.min(-1)
    boca = np.clip((rgb[..., 0] - rgb[..., 1] - 0.10) / 0.08, 0, 1) * (y < -11) ; dente = np.clip((luz - 0.55) / 0.1, 0, 1) * (y < -11.5); muda = ok * (1 - np.clip(ol * 3, 0, 1)) * (1 - boca) * (1 - dente)
    dorso = np.clip((nz + 0.25) / 0.7, 0, 1)
    ond = np.sin(x * 2.1 + np.sin(y * 1.7)) * 0.35 + np.sin(x * 5.3 + y * 3.1) * 0.12        # borda irregular das faixas
    per = np.where(y > 0, 1.75, 1.55); fase = (y + ond) / per; faixa = np.clip((np.cos(2 * np.pi * fase) - 0.05) / 0.35, 0, 1)
    k = {"Filhote": 1.0, "Jovem": 0.62, "PreAdulto": 0.28}.get(IDADE, 0)
    if k:
        claro = np.array([0.66, 0.60, 0.30], np.float32); barriga = np.array([0.86, 0.80, 0.56], np.float32); escuro = np.array([0.10, 0.095, 0.05], np.float32)
        det = np.clip(0.72 + (luz - luz[ok].mean()) * 1.7, 0.45, 1.35)[..., None]            # guarda o desenho das escamas
        base = (barriga * (1 - dorso[..., None]) + claro * dorso[..., None]) * det; f = (faixa * np.clip(dorso * 1.5, 0, 1) * np.where(y < -11.5, 0.35, 1.0))[..., None]
        alvo = base * (1 - f * 0.82) + escuro * det * f * 0.82; peso_c = (muda * (0.92 * k))[..., None]
        rgb = rgb * (1 - peso_c) + alvo * peso_c
    if IDADE == "Anciao":
        cinza = luz[..., None] * np.array([0.92, 0.93, 0.86], np.float32); rgb2 = rgb * 0.45 + cinza * 0.45
        r = np.sin(x * 1.3 + 2 * np.sin(y * 0.6)) + np.sin(y * 1.1 + 1.7 * np.sin(x * 0.9)) + 0.6 * np.sin(x * 4.1 - y * 3.7); limo = np.clip((r - 0.35) / 0.8, 0, 1) * np.clip((nz - 0.1) / 0.5, 0, 1) * np.where(y < -11.5, 0.35, 1)
        rgb2 = rgb2 * (1 - 0.5 * limo[..., None]) + np.array([0.17, 0.23, 0.09], np.float32) * np.clip(0.6 + luz * 1.8, 0.5, 1.5)[..., None] * 0.5 * limo[..., None]
        gasto = np.clip((luz - 0.30) / 0.2, 0, 1) * np.clip(nz, 0, 1); rgb2 = rgb2 * (1 - 0.45 * gasto[..., None]) + np.array([0.62, 0.60, 0.50], np.float32) * 0.45 * gasto[..., None]
        rosto = np.clip((-11.2 - y) / 1.5, 0, 1) * np.clip(nz + 0.2, 0, 1) * 0.35; rgb2 = rgb2 * (1 - rosto[..., None]) + np.array([0.46, 0.45, 0.38], np.float32) * np.clip(0.5 + luz * 2, 0.5, 1.4)[..., None] * rosto[..., None]
        rgb = rgb * (1 - muda[..., None]) + rgb2 * muda[..., None]
    C[..., :3] = rgb; arq["cor"] = os.path.join(OUT, "CR_Croc_cor_%s.png" % IDADE); gravar(C, arq["cor"])
    fn = {"Filhote": 0.35, "Jovem": 0.65, "PreAdulto": 0.88, "Anciao": 1.25}[IDADE]; N = ler(arq["normal"]); q = (N[..., :3] * 2 - 1); q[..., :2] *= fn; q /= np.linalg.norm(q, axis=-1, keepdims=True); N[..., :3] = q * 0.5 + 0.5
    arq["normal"] = os.path.join(OUT, "CR_Croc_normal_%s.png" % IDADE); gravar(N, arq["normal"])
for no in me.materials[0].node_tree.nodes:
    if no.type == "TEX_IMAGE" and no.name in arq:
        p = arq[no.name]
        if P and no.name in ("cor", "normal") and os.path.exists(os.path.join(OUT, "CR_Croc_%s_%s.png" % (no.name, IDADE))): p = os.path.join(OUT, "CR_Croc_%s_%s.png" % (no.name, IDADE))
        im = bpy.data.images.load(p); im.colorspace_settings.name = "sRGB" if no.name == "cor" else "Non-Color"; no.image = im
ext = co.max(0) - co.min(0); e = ESCALA[IDADE]
rel = dict(idade=IDADE, escala=e, tris=sum(len(p.vertices) - 2 for p in me.polygons), ossos=len(ARM.data.bones), comprimento_jogo=round(float(ext[1] * e), 1), largura=round(float(ext[0] * e), 1), altura=round(float(ext[2] * e), 2), pes={k: round(pes[k] - pes0[k], 3) for k in pes}, chao=round(float(co[:, 2].min()), 3))
json.dump(rel, open(os.path.join(OUT, "idade_%s.json" % IDADE), "w"), indent=1)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "CR_Croc_%s.blend" % IDADE), copy=True)
if "clipes" in a:                                                  # os clipes do Adulto nesta idade: menor altura por quadro, sem mexer neles
    with bpy.data.libraries.load(os.path.join(RAIZ, "CR_Crocodilo_Anim_P1.blend"), link=False) as (src, dst): dst.actions = ["Croc_" + c for c in ("Repouso", "Andar", "Corrida", "VirarDireita", "Mordida", "Deitar", "DescansoDeitado", "Comer", "Bramido", "Nado") if "Croc_" + c in src.actions]
    ARM.animation_data_create(); cl = {}; pe = [i for i in range(n) if max(W[i, gi[k]] for k in ("MaoE", "MaoD", "PeE", "PeD")) > 0.5]; cz = [i for i in range(n) if i not in set(pe)]
    for act in dst.actions:
        ARM.animation_data.action = act
        if getattr(act, "slots", None): ARM.animation_data.action_slot = act.slots[0]
        f0, f1 = act.frame_range; mp, mc = [], []
        for f in np.linspace(f0, f1, 14):
            sc.frame_set(int(round(f))); ev = MB.evaluated_get(bpy.context.evaluated_depsgraph_get()); m = ev.to_mesh(); z = np.empty(n * 3); m.vertices.foreach_get("co", z); z = z.reshape(-1, 3)[:, 2]; mp.append(z[pe].min()); mc.append(z[cz].min()); ev.to_mesh_clear()
        cl[act.name[5:]] = dict(pe_min=round(float(min(mp)), 2), pe_max=round(float(max(mp)), 2), corpo_min=round(float(min(mc)), 2))
    json.dump(cl, open(os.path.join(OUT, "clipes_%s.json" % IDADE), "w"), indent=1); print("CLIPES", IDADE, json.dumps(cl)); ARM.animation_data.action = None
    for pb in ARM.pose.bones: pb.matrix_basis.identity()
    bpy.context.view_layer.update()
if "glb" in a and P:
    vistos = {nomes[g.group] for v in me.vertices for g in v.groups if g.weight > 0.001} | ({SELA.vertex_groups[g.group].name for v in SELA.data.vertices for g in v.groups} if SELA else set())
    for o in sc.objects: o.select_set(o in (ARM, MB, SELA))
    bpy.context.view_layer.objects.active = ARM; os.makedirs(os.path.join(RAIZ, "export", "idades"), exist_ok=True); g = os.path.join(RAIZ, "export", "idades", "CR_Crocodilo_%s.glb" % IDADE)
    bpy.ops.export_scene.gltf(filepath=g, use_selection=True, export_format="GLB", export_yup=True, export_animations=False, export_skins=True, export_def_bones=False, export_tangents=True)
    rel["glb_MB"] = round(os.path.getsize(g) / 1e6, 2); rel["sem_peso"] = sorted(set(BO) - vistos); rel["tris_sela"] = sum(len(p.vertices) - 2 for p in SELA.data.polygons) if SELA else 0
    json.dump(rel, open(os.path.join(OUT, "idade_%s.json" % IDADE), "w"), indent=1)
if "render" in a:
    if SELA: SELA.hide_render = True
    RV = os.path.join(RAIZ, "review", "idades_2012"); os.makedirs(RV, exist_ok=True)
    sc.render.engine = "BLENDER_EEVEE"; sc.render.resolution_x, sc.render.resolution_y = 900, 500; sc.view_settings.view_transform = "Standard"; sc.render.film_transparent = False
    w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.5, 0.55, 0.6, 1)
    bpy.ops.mesh.primitive_plane_add(size=400, location=(0, 0, 0)); ch = bpy.context.object; mc = bpy.data.materials.new("Ch"); mc.use_nodes = True; mc.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.20, 0.19, 0.14, 1); mc.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1; ch.data.materials.append(mc)
    s = bpy.data.objects.new("S", bpy.data.lights.new("S", "SUN")); s.data.energy = 3.2; s.data.angle = 0.1; s.rotation_euler = (math.radians(42), 0, math.radians(120)); sc.collection.objects.link(s)
    cam = bpy.data.objects.new("C", bpy.data.cameras.new("C")); sc.collection.objects.link(cam); sc.camera = cam; cy = float(co[:, 1].min() + co[:, 1].max()) / 2; L = float(ext[1]); hy = float(co[:, 1].min())
    def foto(p, t, nome, l=50): cam.location = p; cam.rotation_euler = (V(t) - V(p)).to_track_quat("-Z", "Y").to_euler(); cam.data.lens = l; sc.render.filepath = os.path.join(RV, "%s_%s.png" % (IDADE, nome)); bpy.ops.render.render(write_still=True)
    foto((L * 1.48, cy, 5), (0, cy, 2.2), "perfil"); foto((L * .62, hy - L * .42, L * .30), (0, cy - L * .12, 1.5), "34"); foto((9, hy - 5.5, 6.5), (0, hy + 3.2, 3.2), "rosto", 55); foto((0.01, cy, L * 1.5), (0, cy, 0), "cima"); foto((13, 0, 1.2), (0, -1.5, 1.4), "barriga")
if "render" in a and SELA: SELA.hide_render = False; foto((L * .62, hy - L * .42, L * .30), (0, cy - L * .12, 1.5), "sela"); foto((11, SELA_Y[0] - 4, 11), (0, SELA_Y[0], 4.2), "sela_perto")
print("IDADE_OK", json.dumps(rel))
