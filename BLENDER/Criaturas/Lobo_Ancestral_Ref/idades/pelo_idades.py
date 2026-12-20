"""Pelo e cor por idade do Lobo Ancestral (r3, 20/12/2026, pedido do usuario: "igual ao lobo do artico, mais pelo, menos pelo") [PROVISORIO].
PELO: o corpo tem juba/cauda esculpidas na malha principal e ~395 tufos soltos (5 vertices).
  quanto = volume do pelo esculpido: v' = liso + quanto*(v - liso);  tufos = fracao que fica;  comp = comprimento;  extra = tufos a mais.
COR: pinta uma copia da textura (marcas verdes nascem e crescem com a idade; Filhote escuro; Anciao grisalho)."""
import bpy, bmesh, random, os, math
import numpy as np
from mathutils import Vector as V, Matrix, kdtree
from mathutils.bvhtree import BVHTree
R = {  #            liso(iter) quanto tufos comp extra | verde  mistura(cor)                    prata
    "Filhote":   dict(it=45, mu=0.30, quanto=0.0, tufos=0.0, comp=0.45, extra=0,   verde=0.0, mist=0.55, tom=(0.30, 0.235, 0.185), prata=0.0),
    "Jovem":     dict(it=32, mu=0.38, quanto=0.12, tufos=0.22, comp=0.55, extra=0,   verde=0.15, mist=0.42, tom=(0.47, 0.36, 0.26), prata=0.0),
    "PreAdulto": dict(it=22, mu=0.44, quanto=0.50, tufos=0.55, comp=0.75, extra=0,   verde=0.55, mist=0.18, tom=(0.44, 0.36, 0.29), prata=0.0),
    "Adulto":    None,
    "Anciao":    dict(it=16, quanto=1.55, tufos=1.0,  comp=1.55, extra=170, verde=1.5, mist=0.0, tom=(0.5, 0.5, 0.5), prata=0.8),
}
PELO = {"JubaE": 1, "JubaD": 1, "PeloJubaD1": 1, "PeloJubaD2": 1, "PeloJubaE1": 1, "PeloJubaE2": 1, "PeloNuca1": 1, "PeloNuca2": 1, "PeloBochechaE": 1, "PeloBochechaD": 1,
        "PeloPeito1": 1, "PeloPeito2": 1, "JubaPeito": 1, "PeloDorso1": 0.9, "PeloDorso2": 0.9, "PeloBarriga": 0.9, "Pescoco1": 1, "Pescoco2": 0.9, "Peito": 0.5, "EscapulaE": 0.6, "EscapulaD": 0.6}
PELO.update({"Cauda%d" % i: 0.9 for i in range(1, 8)})
TUFO = ("JubaPeito", "PeloPeito1", "PeloPeito2", "EscapulaE", "EscapulaD", "BracoE", "BracoD", "AntebracoE", "AntebracoD")

def ilhas(bm):
    vis, saida = set(), []
    for v in bm.verts:
        if v in vis: continue
        pilha, c = [v], []; vis.add(v)
        while pilha:
            x = pilha.pop(); c.append(x)
            for e in x.link_edges:
                y = e.other_vert(x)
                if y not in vis: vis.add(y); pilha.append(y)
        saida.append(c)
    return sorted(saida, key=len, reverse=True)

def pelo(ob, idade):
    r = R[idade]
    if not r: return {}
    random.seed(7); gi = {g.index: g.name for g in ob.vertex_groups}; me = ob.data
    bm = bmesh.new(); bm.from_mesh(me); dl = bm.verts.layers.deform.verify(); isl = ilhas(bm); corpo = isl[0]; n = len(corpo); ix = {v: i for i, v in enumerate(corpo)}
    P = np.array([v.co[:] for v in corpo]); M = np.zeros(n); CAB = np.zeros(n)
    for v, i in ix.items():
        for g, w in v[dl].items():
            nm = gi[g]; k = PELO.get(nm, 0)
            if idade == "Anciao" and nm.startswith("PeloDorso"): k = 0                 # a sela assenta no dorso: nao engrossa ali
            M[i] += w * k
            if nm in ("Cabeca", "Mandibula") or nm.startswith(("Orelha", "Palp")): CAB[i] += w
    M = np.clip(M * (1 - CAB), 0, 1)
    A = np.array([(ix[e.verts[0]], ix[e.verts[1]]) for v in corpo for e in v.link_edges if e.verts[0] is v]); grau = np.zeros(n); np.add.at(grau, A[:, 0], 1); np.add.at(grau, A[:, 1], 1)
    def media(X):
        s = np.zeros_like(X); np.add.at(s, A[:, 0], X[A[:, 1]]); np.add.at(s, A[:, 1], X[A[:, 0]]); return s / grau.reshape(-1, *([1] * (X.ndim - 1)))
    for _ in range(2): M = 0.5 * M + 0.5 * media(M)                                    # borda macia
    S = P.copy()
    for _ in range(r["it"]):
        S += M[:, None] * 0.62 * (media(S) - S); S += M[:, None] * -r.get("mu", 0.50) * (media(S) - S)   # Taubin: tira as pontas sem murchar o corpo
    novo = S + r["quanto"] * (P - S)
    if idade == "Anciao":
        d = novo - P; c = np.linalg.norm(d, axis=1, keepdims=True); novo = P + d * np.minimum(1, 0.75 / np.maximum(c, 1e-6))
    for v, i in ix.items(): v.co = V(novo[i])
    kd = kdtree.KDTree(n); [kd.insert(V(P[i]), i) for i in range(n)]; kd.balance()
    cf = [f for f in bm.faces if all(v in ix for v in f.verts)]; casca = BVHTree.FromPolygons([V(p) for p in novo], [[ix[v] for v in f.verts] for f in cf]); tufos = []
    for c in isl[1:]:
        if len(c) > 9: continue
        w = {}
        for v in c:
            for g, x in v[dl].items(): w[gi[g]] = w.get(gi[g], 0) + x
        if w and max(w, key=w.get) in TUFO: tufos.append(c)
    fica = [c for c in tufos if random.random() < r["tufos"]]; sai = [v for c in tufos if c not in fica for v in c]; raiz = []
    for c in fica:
        perto = sorted(((kd.find(v.co)[2], v) for v in c), key=lambda t: t[0])[:2]; o = sum((v.co for _, v in perto), V()) / 2; i = kd.find(o)[1]; d = V(novo[i] - P[i]); pe, nn = casca.find_nearest(o + d)[:2]; d = pe - nn * 0.05 - o     # raiz sempre enterrada na pele nova
        for v in c: v.co = o + d + (v.co - o) * r["comp"]
        raiz.append((c, o + d))
    if sai: bmesh.ops.delete(bm, geom=list(set(sai)), context="VERTS")
    tri = lambda: sum(len(f.verts) - 2 for f in bm.faces)
    feitos = 0
    for c, o in random.sample(raiz, min(r["extra"], len(raiz))):
        fs = list({f for v in c for f in v.link_faces})
        if tri() + sum(len(f.verts) - 2 for f in fs) > 19900: break
        g = bmesh.ops.duplicate(bm, geom=list(c) + list({e for v in c for e in v.link_edges}) + fs); nv = [x for x in g["geom"] if isinstance(x, bmesh.types.BMVert)]
        G = Matrix.Rotation(random.uniform(-0.4, 0.4), 3, "X") @ Matrix.Rotation(random.uniform(-0.35, 0.35), 3, "Y"); dd = V((random.uniform(-0.12, 0.12), random.uniform(-0.05, 0.12), random.uniform(-0.3, 0.05)))
        k = random.uniform(0.85, 1.2)
        for v in nv: v.co = o + dd + G @ ((v.co - o) * k)
        feitos += 1
    bm.to_mesh(me); bm.free(); me.update()
    if me.attributes.get("custom_normal"): me.attributes.remove(me.attributes["custom_normal"])
    me.shade_smooth() if hasattr(me, "shade_smooth") else None
    return {"tufos": len(tufos), "ficaram": len(fica), "extra": feitos}

def mapa_uv(ob, val, N):                                                               # valor por vertice -> textura (N x N x k)
    me = ob.data; me.calc_loop_triangles(); uv = me.uv_layers.active.data; k = val.shape[1]; T = np.zeros((N, N, k), np.float32); ok = np.zeros((N, N), bool)
    for t in me.loop_triangles:
        q = np.array([uv[l].uv[:] for l in t.loops]) * N; a = val[list(t.vertices)]
        x0, y0 = np.floor(q.min(0)).astype(int) - 1; x1, y1 = np.ceil(q.max(0)).astype(int) + 1; x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, N - 1), min(y1, N - 1)
        if x1 < x0 or y1 < y0: continue
        X, Y = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5); d = (q[1, 1] - q[2, 1]) * (q[0, 0] - q[2, 0]) + (q[2, 0] - q[1, 0]) * (q[0, 1] - q[2, 1])
        if abs(d) < 1e-9: continue
        l0 = ((q[1, 1] - q[2, 1]) * (X - q[2, 0]) + (q[2, 0] - q[1, 0]) * (Y - q[2, 1])) / d; l1 = ((q[2, 1] - q[0, 1]) * (X - q[2, 0]) + (q[0, 0] - q[2, 0]) * (Y - q[2, 1])) / d; l2 = 1 - l0 - l1
        m = (l0 > -0.15) & (l1 > -0.15) & (l2 > -0.15); s = T[y0:y1 + 1, x0:x1 + 1]; s[m] = (l0[m, None] * a[0] + l1[m, None] * a[1] + l2[m, None] * a[2]); ok[y0:y1 + 1, x0:x1 + 1] |= m
    return np.clip(T, 0, 1), ok

def cor(ob, idade, pasta):
    r = R[idade]
    if not r: return
    mat = ob.data.materials[0]; no = [n for n in mat.node_tree.nodes if n.type == "TEX_IMAGE" and n.image and "Cor" in n.image.name][0]; im = no.image; N = im.size[0]
    px = np.array(im.pixels[:], np.float32).reshape(N, N, 4); C = px[:, :, :3]; L = (C @ np.array([0.3, 0.59, 0.11], np.float32))[..., None]
    gi = {g.index: g.name for g in ob.vertex_groups}; val = np.zeros((len(ob.data.vertices), 3), np.float32)      # 0 rosto, 1 juba/pelo, 2 olho/boca (nao pintar)
    for v in ob.data.vertices:
        for g in v.groups:
            nm = gi[g.group]
            if nm in ("Cabeca", "Mandibula"): val[v.index, 0] += g.weight
            if nm.startswith(("Juba", "PeloJuba", "PeloNuca", "PeloPeito", "PeloBochecha", "Pescoco", "PeloDorso")): val[v.index, 1] += g.weight
    T, _ = mapa_uv(ob, val, N); rosto, juba = T[..., :1], T[..., 1:2]
    sat = C.max(2, keepdims=True) - C.min(2, keepdims=True); verde = np.clip((C[..., 1:2] - np.maximum(C[..., :1], C[..., 2:3])) * 14, 0, 1)
    cinza = L * np.array([1.04, 1.0, 0.95], np.float32)
    quente = np.clip((C[..., :1] - C[..., 2:3] * 1.9 - 0.12) * 9, 0, 1) * np.clip((L - 0.3) * 6, 0, 1) * rosto      # olho dourado e lingua: ficam
    B = C * (1 - verde * max(0, 1 - r["verde"])) + cinza * verde * max(0, 1 - r["verde"])
    if r["verde"] > 1: B = B + verde * (r["verde"] - 1) * np.array([0.02, 0.22, 0.10], np.float32)
    alvo = np.array(r["tom"], np.float32) * (0.42 + 1.15 * L); B = B * (1 - r["mist"]) + alvo * r["mist"]
    if r["prata"]:
        p = np.clip(0.95 * rosto + 0.85 * juba + 0.28, 0, 1) * r["prata"] * (1 - verde); pr = np.clip(L * 0.85 + 0.27, 0, 0.93) * np.array([1.0, 0.985, 0.95], np.float32)
        escuro = np.clip((0.10 - L) * 14, 0, 1); B = B * (1 - p * (1 - escuro)) + pr * p * (1 - escuro)
    B = B * (1 - quente) + C * quente
    rr = ROSTO.get(idade)
    if rr and rr.get("pupila"):                                                             # pupila maior, de filhote
        Mw = np.array(ob.matrix_world); X = np.array([v.co[:] for v in ob.data.vertices]) @ Mw[:3, :3].T + Mw[:3, 3]; off, tam = np.array([3, 11, 1]), np.array([6, 16, 14]); Tp, okp = mapa_uv(ob, (X + off) / tam, N); Q = Tp * tam - off; Q[..., 0] = np.abs(Q[..., 0])
        q = np.exp(-((Q - rr["centro"]) ** 2).sum(2) / (2 * rr["pupila"] ** 2)) * okp; q = np.clip(q * 1.25, 0, 1)[..., None]; B = B * (1 - q) + np.array([0.02, 0.015, 0.01]) * q
    px = px.copy(); px[:, :, :3] = np.clip(B, 0, 1); ni = bpy.data.images.new("T_Lobo_%s_Cor" % idade, N, N); ni.pixels = px.ravel().tolist(); ni.filepath_raw = os.path.join(pasta, "T_Lobo_%s_Cor.png" % idade); ni.file_format = "PNG"; ni.save()
    mat = mat.copy(); ob.data.materials[0] = mat; [x for x in mat.node_tree.nodes if x.name == no.name][0].image = ni

ROSTO = {"Filhote": dict(foc=0.62, olho=(1.40, 1.62), gira=0.30, testa=0.17, dente=0.45, macio=14, bochecha=0.10, abre=0, sobe=0.11, raio=(0.165, 0.145), fecha=41.2, fundo=0.46, olho_z=0.0, olho_x=0.0)}
def rosto(ob, arm, idade):                                                              # r4: cabeca proporcional + escultura suave (o r3 espremia so o focinho e entortava boca e olhos)
    import math
    r = ROSTO.get(idade)
    if not r: return
    gi = {g.index: g.name for g in ob.vertex_groups}; me = ob.data; n = len(me.vertices); P = np.array([v.co[:] for v in me.vertices])
    K = np.zeros(n); OR = np.zeros(n); LE = np.zeros(n, bool)
    for v in me.vertices:
        for g in v.groups:
            nm = gi[g.group]
            if nm in ("Cabeca", "Mandibula", "PalpebraE", "PalpebraD"): K[v.index] += g.weight
            if nm.startswith("Orelha"): OR[v.index] += g.weight
            if nm == "PalpebraE" and g.weight > 0.5: LE[v.index] = True
    Mw = np.array(ob.matrix_world); P = P @ Mw[:3, :3].T + Mw[:3, 3]
    K = np.clip(K, 0, 1); lar = np.ptp(P[LE][:, 0]); k = lar / 0.34      # tamanho da cabeca contra o Adulto
    hb = arm.matrix_world @ arm.data.bones["PalpebraE"].head_local; ol = np.array([abs(hb.x) + 0.108 * k, hb.y - 0.22 * k, hb.z + (0.04 + r["sobe"]) * k])      # centro do olho medido na textura do Adulto
    yn = P[K > 0.9][:, 1].min(); comp = ol[1] - yn
    for nm in ("PalpebraE", "PalpebraD"):                                              # palpebra um pouco mais aberta (fechar = -41 graus no X do osso)
        B = np.array(arm.matrix_world @ arm.data.bones[nm].matrix_local); ids = [v.index for v in me.vertices if any(gi[g.group] == nm and g.weight > 0.5 for g in v.groups)]
        G = B @ np.array(Matrix.Rotation(math.radians(r["abre"]), 4, "X")) @ np.linalg.inv(B); P[ids] = P[ids] @ G[:3, :3].T + G[:3, 3]
    # dentes de leite: encolhem em direcao a gengiva (ilhas de 10 vertices)
    bm = bmesh.new(); bm.from_mesh(me)
    for c in ilhas(bm)[1:]:
        ids = [v.index for v in c]
        if len(ids) == 10 and K[ids].min() > 0.9:
            q = P[ids]; baixo = sum(w.weight for w in me.vertices[ids[0]].groups if gi[w.group] == "Mandibula") > 0.5
            o = np.array([q[:, 0].mean(), q[:, 1].mean(), q[:, 2].min() if baixo else q[:, 2].max()]); P[ids] = o + (q - o) * r["dente"]
    A = np.array([[e.verts[0].index, e.verts[1].index] for e in bm.edges]); bm.free()
    grau = np.zeros(n); np.add.at(grau, A[:, 0], 1); np.add.at(grau, A[:, 1], 1)
    tras = np.clip((P[:, 1] - ol[1] - 0.10) / 0.45, 0, 1) * K * (1 - np.clip(OR * 3, 0, 1)) * np.clip((P[:, 2] - ol[2] + 2.2), 0, 1)
    for _ in range(r["macio"]):                                                          # pontas de pelo atras dos olhos ficam redondas
        s = np.zeros_like(P); np.add.at(s, A[:, 0], P[A[:, 1]]); np.add.at(s, A[:, 1], P[A[:, 0]]); P += tras[:, None] * 0.5 * (s / np.maximum(grau, 1)[:, None] - P)
    def f(X):
        X = X.copy()
        for l in (1, -1):                                                                # olhos maiores, redondos e sem o franzido
            c = np.array([l * ol[0], ol[1], ol[2]]); d = X - c; q = np.exp(-((d[:, 0] / (lar * 0.95)) ** 2 + (d[:, 2] / (lar * 0.85)) ** 2) ** 1.5) * (np.abs(d[:, 1]) < lar * 2.2)
            a = l * r["gira"] * q; dx = d[:, 0] * (1 + (r["olho"][0] - 1) * q); dz = d[:, 2] * (1 + (r["olho"][1] - 1) * q)
            X[:, 0] = c[0] + dx * np.cos(a) - dz * np.sin(a) * -1; X[:, 2] = c[2] - dx * np.sin(a) * 1 + dz * np.cos(a)
        t = np.clip((ol[1] - X[:, 1]) / comp, 0, 2); e = t * t * (3 - 2 * np.clip(t, 0, 1)) if False else t
        X[:, 1] += comp * (1 - r["foc"]) * np.where(t < 0.5, t * t, t - 0.25)               # focinho encurta sem quina
        g = np.exp(-((X[:, 0] / (ol[0] * 1.5)) ** 2 + ((X[:, 1] - ol[1] - 0.55) / 0.75) ** 2 + ((X[:, 2] - ol[2] - 0.95) / 0.75) ** 2))
        X[:, 2] += r["testa"] * g; X[:, 1] -= r["testa"] * 0.5 * g                         # testa redonda
        b = np.exp(-(((X[:, 1] - ol[1] - 0.15) / 0.6) ** 2 + ((X[:, 2] - ol[2] + 0.7) / 0.55) ** 2)); X[:, 0] *= 1 + r["bochecha"] * b
        return X
    r["k"] = k; r["centro"] = f((ol - np.array([0, 0, r["sobe"] * k]))[None])[0]; P = P + K[:, None] * (f(P) - P); Mi = np.linalg.inv(Mw); P = P @ Mi[:3, :3].T + Mi[:3, 3]
    for v in me.vertices: v.co = V(P[v.index])
    me.update()
    bpy.context.view_layer.objects.active = arm; bpy.ops.object.mode_set(mode="EDIT"); W = arm.matrix_world; Wi = W.inverted()
    for nm in ("Mandibula", "PalpebraE", "PalpebraD"):
        eb = arm.data.edit_bones[nm]; eb.use_connect = False; h = W @ eb.head; d = Wi.to_3x3() @ V(f(np.array([h[:]]))[0] - np.array(h[:])); eb.head += d; eb.tail += d
    bpy.ops.object.mode_set(mode="OBJECT")

def olhos(ob, arm, idade, pasta):                                                       # peca propria: nitida e igual em qualquer pelagem (a textura do corpo tem ~5 pontos por olho)
    r = ROSTO.get(idade)
    if not r: return None
    N = 128; y, x = np.mgrid[0:N, 0:N]; x = (x + 0.5) / N * 2 - 1; y = (y + 0.5) / N * 2 - 1; R_ = np.hypot(x, y); lim = lambda a, b: np.clip((R_ - a) / (b - a), 0, 1)[..., None]
    iris = np.array([0.86, 0.55, 0.15]) * (0.80 + 0.28 * np.clip(-y, -1, 1))[..., None]; fundo = np.array([0.07, 0.05, 0.04])
    I = iris * (1 - 0.45 * lim(0.50, 0.74)); I = np.array([0.015, 0.012, 0.01]) * (1 - lim(0.44, 0.52)) + I * lim(0.44, 0.52); I = I * (1 - lim(0.74, 0.84)) + fundo * lim(0.74, 0.84)
    for cx, cy, t, f_ in ((0.20, 0.26, 0.12, 0.95),):
        q = np.clip((t - np.hypot(x - cx, y - cy)) / 0.05 + 0.5, 0, 1)[..., None] * f_; I = I * (1 - q) + q * np.array([1, 0.98, 0.94])
    P_ = np.ones((N, N, 3)) * np.array([0.36, 0.285, 0.225]) * (1 - 0.88 * np.clip(1 - np.abs(y + 0.50 - 0.35 * x * x) / 0.16, 0, 1) ** 0.6)[..., None] * (1 - 0.35 * np.clip((R_ - 0.6) / 0.4, 0, 1))[..., None]      # metade direita: palpebra, com a borda de baixo escura
    I = np.concatenate([I, P_], 1); im = bpy.data.images.new("T_Lobo_%s_Olho" % idade, 2 * N, N); im.pixels = np.dstack([np.clip(I, 0, 1), np.ones((N, 2 * N))]).astype(np.float32).ravel().tolist(); im.filepath_raw = os.path.join(pasta, "T_Lobo_%s_Olho.png" % idade); im.file_format = "PNG"; im.save()
    mat = bpy.data.materials.new("M_Lobo_Olho"); mat.use_nodes = True; nt = mat.node_tree; tx = nt.nodes.new("ShaderNodeTexImage"); tx.image = im
    bs = [k for k in nt.nodes if k.type == "BSDF_PRINCIPLED"][0]; bs.inputs["Roughness"].default_value = 0.8; nt.links.new(tx.outputs["Color"], bs.inputs["Base Color"])
    Mw = ob.matrix_world; gi = {g.index: g.name for g in ob.vertex_groups}; me = ob.data; me.calc_loop_triangles()
    pal = {v.index for v in me.vertices if any(gi[g.group].startswith("Palpebra") and g.weight > 0.3 for g in v.groups)}
    casca = BVHTree.FromPolygons([Mw @ v.co for v in me.vertices], [tuple(t.vertices) for t in me.loop_triangles if not any(i in pal for i in t.vertices)])
    gc = ob.vertex_groups["Cabeca"].index                                                # a palpebra antiga vira so a borda fixa do olho
    for nm in ("PalpebraE", "PalpebraD"):
        g = ob.vertex_groups[nm]
        for v in me.vertices:
            w = next((x.weight for x in v.groups if x.group == g.index), 0)
            if w: ob.vertex_groups[gc].add([v.index], w, "ADD"); g.remove([v.index])
    k = r["k"]; vs, fs, uvs, donos = [], [], [], []
    for l in (1, -1):
        c = V(r["centro"]); c.x *= l; c.z += r["olho_z"] * k; c.x += l * r["olho_x"] * k; p, nn = casca.ray_cast(c + V((l * 0.25, -2, 0.0)), V((-l * 0.05, 1, 0)))[:2] if False else casca.find_nearest(c)[:2]
        n0 = nn.copy(); n0 = -n0 if n0.y > 0 else n0; lado = V((0, 0, 1)).cross(n0).normalized(); cima = n0.cross(lado).normalized(); b0 = len(vs); AN, SEG = 6, 20
        corte = lambda a: 1 - 0.34 * max(0.0, math.sin(a)) ** 0.8                          # topo coberto pela palpebra (corta, nao achata)
        def pt(a, rr):
            rr = rr * corte(a)
            q = p + lado * math.cos(a) * rr * r["raio"][0] * k + cima * math.sin(a) * rr * r["raio"][1] * k; h = casca.ray_cast(q + n0 * 0.5, -n0, 1.0)[0]; z = (h - p).dot(n0) if h else 0.0
            return q, z
        ps = [pt(0, 0)] + [pt(2 * math.pi * s / SEG, (i + 1) / AN) for i in range(AN) for s in range(SEG)]; rs = [0] + [(i + 1) / AN for i in range(AN) for _ in range(SEG)]; an = [0] + [2 * math.pi * s / SEG for _ in range(AN) for s in range(SEG)]
        base = max(z for _, z in ps[:1 + SEG * 3])
        for (q, z), rr, a in zip(ps, rs, an):
            alto = base + 0.008 + 0.028 * k * (1 - rr * rr); z2 = alto * (1 - rr ** 4) + (z - 0.05) * rr ** 4      # borda entra na pele
            vs.append(q + n0 * z2); donos.append("Cabeca"); uvs.append((0.25 + 0.25 * rr * corte(a) * math.cos(a), 0.5 + 0.5 * rr * corte(a) * math.sin(a)))
        for s in range(SEG): fs.append((b0, b0 + 1 + s, b0 + 1 + (s + 1) % SEG))
        for i in range(AN - 1):
            for s in range(SEG):
                A_, B_ = b0 + 1 + i * SEG, b0 + 1 + (i + 1) * SEG; s2 = (s + 1) % SEG; fs.append((A_ + s, B_ + s, B_ + s2, A_ + s2))
        # palpebra: casca um pouco maior que o olho; guarda-se aberta (girada ao contrario) e o osso da palpebra a fecha (-41 graus no X)
        nv = len(vs) - b0; b1 = len(vs); nb = "Palpebra" + ("E" if l > 0 else "D")
        ex = -lado * l; ey = n0.copy(); ez = ex.cross(ey).normalized(); B = Matrix((ex, ey, ez)).transposed().to_4x4(); B.translation = p - n0 * r["fundo"] * k      # osso atras do olho, girando reto para cima
        bpy.context.view_layer.objects.active = arm; bpy.ops.object.mode_set(mode="EDIT"); eb = arm.data.edit_bones[nb]; eb.use_connect = False; tam = eb.length; eb.matrix = arm.matrix_world.inverted() @ B; eb.length = tam; bpy.ops.object.mode_set(mode="OBJECT")
        B = arm.matrix_world @ arm.data.bones[nb].matrix_local
        G = B @ Matrix.Rotation(math.radians(r["fecha"] * l), 4, "X") @ B.inverted()
        for j in range(nv):
            q = vs[b0 + j]; rr, a = rs[j], an[j]; c0 = p + (q - p) * 1.10 + n0 * (0.016 * k * (1 - 0.6 * rr ** 4)); vs.append(G @ c0); donos.append("Palpebra" + ("E" if l > 0 else "D")); uvs.append((0.75 + 0.23 * rr * math.cos(a), 0.5 + 0.48 * rr * math.sin(a)))
        fs += [tuple(i - b0 + b1 for i in f_) for f_ in fs if min(f_) >= b0]
    m = bpy.data.meshes.new("Lobo_Ancestral_Olhos"); Mi = Mw.inverted(); m.from_pydata([Mi @ v for v in vs], [], fs); m.update(); uvl = m.uv_layers.new(name="UVMap")
    for lo in m.loops: uvl.data[lo.index].uv = uvs[lo.vertex_index]
    m.materials.append(mat); m.shade_smooth(); o = bpy.data.objects.new("Lobo_Ancestral_Olhos", m); bpy.context.scene.collection.objects.link(o); o.matrix_world = Mw; o.parent = arm; o.matrix_parent_inverse = arm.matrix_world.inverted()
    [o.vertex_groups.new(name=g).add([i for i, x_ in enumerate(donos) if x_ == g], 1.0, "REPLACE") for g in ("Cabeca", "PalpebraE", "PalpebraD")]; o.modifiers.new("Armature", "ARMATURE").object = arm
    return o
