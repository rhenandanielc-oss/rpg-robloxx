# Pelagens (skins) do Lobo Ancestral e do Urso Silvestre — lote 17/12/2026 "Skins do lobo e do urso" [PROVISORIO]
# Decisao do usuario (17/12): 3 por animal, cores naturais + lendario brilhante; so textura (malha, ossos, clipes e IA nao mudam).
# Uso: blender -b --factory-startup -P pintar_pelagens.py -- <saida>
# Le as texturas aprovadas (lobo l04/T_Lobo_Cor.png; urso v2/low/T_Urso_Corpo_Cor.png e T_Urso_Cabeca_Cor.png),
# [18/12: as LENDARIAS agora vem de pintar_lendarias.py; rode-o depois deste]
# gera as cores novas e as mascaras de brilho das lendarias (lobo: marcas desenhadas no corpo e assadas na UV; urso: o musgo).
import bpy, sys, os, math
import numpy as np

AQUI = os.path.dirname(os.path.abspath(__file__))
CRI = os.path.normpath(os.path.join(AQUI, "..", ".."))
OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.path.join(AQUI, "saida")
os.makedirs(OUT, exist_ok=True)
LOBO_BLEND = os.path.join(CRI, "Lobo_Ancestral_Ref", "low", "l04", "Lobo_Ancestral_LOW_repouso.blend")
URSO_BLEND = os.path.join(CRI, "Urso_Silvestre_Ref", "v2", "low", "CR_Urso_v2_LOW.blend")
LOBO_COR = os.path.join(CRI, "Lobo_Ancestral_Ref", "low", "l04", "T_Lobo_Cor.png")
URSO_CORPO = os.path.join(CRI, "Urso_Silvestre_Ref", "v2", "low", "T_Urso_Corpo_Cor.png")
URSO_CABECA = os.path.join(CRI, "Urso_Silvestre_Ref", "v2", "low", "T_Urso_Cabeca_Cor.png")

# ---------------------------------------------------------------- imagens <-> numpy (sRGB 0..1, origem embaixo como o Blender)
def ler(p):
    im = bpy.data.images.load(p, check_existing=False)
    w, h = im.size
    a = np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4)[:, :, :3].copy()
    bpy.data.images.remove(im)
    return a

def gravar(a, p, cinza=False):
    h, w = a.shape[:2]
    im = bpy.data.images.new(os.path.basename(p), w, h, alpha=False)
    rgba = np.ones((h, w, 4), dtype=np.float32)
    rgba[:, :, :3] = np.clip(a if not cinza else a[:, :, None], 0, 1)
    im.pixels[:] = rgba.ravel()
    im.filepath_raw = p; im.file_format = "PNG"; im.save()
    return im

def lum(a): return a[:, :, 0] * 0.299 + a[:, :, 1] * 0.587 + a[:, :, 2] * 0.114

def hsv(a):
    mx = a.max(2); mn = a.min(2); d = mx - mn + 1e-6
    r, g, b = a[:, :, 0], a[:, :, 1], a[:, :, 2]
    hue = np.where(mx == r, ((g - b) / d) % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) / 6.0
    return hue, d / (mx + 1e-6), mx

def suave(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def borrar(m, r=2):                                                      # caixa simples (sem scipy)
    out = m.copy()
    for _ in range(r):
        out = (out + np.roll(out, 1, 0) + np.roll(out, -1, 0) + np.roll(out, 1, 1) + np.roll(out, -1, 1)) / 5.0
    return out

# ---------------------------------------------------------------- receitas das cores (detalhe = luminancia relativa do original)
def pelo_de(a, alvo_med, cor, contraste=1.0, mistura=0.0):
    L = lum(a); vivo = L > 0.02                                          # 0 = fundo vazio da UV
    med = float(np.median(L[vivo])) if vivo.any() else 0.3
    rel = np.clip((L / med) ** contraste, 0, 4)
    novo = np.clip(rel[:, :, None] * alvo_med * np.array(cor, dtype=np.float32), 0, 1)
    if mistura: novo = novo * (1 - mistura) + a * mistura
    return np.where(vivo[:, :, None], novo, a)

def protegido_lobo(a):                                                   # amostras de cor do focinho/olhos/boca (canto direito de baixo)
    h, w = a.shape[:2]; m = np.zeros((h, w), bool)
    m[int(h * 0.0):int(h * 0.22), int(w * 0.955):] = True                # origem embaixo: o canto de baixo na imagem = linhas baixas
    return m

# ---------------------------------------------------------------- mascara do lobo: marcas desenhadas no corpo (espaco do objeto) e assadas na UV
def assar_marcas_lobo(obj, tam):
    # o bake do Cycles recusa este modelo ("No valid selected objects"); entao rasteriza a UV em numpy:
    # cada pixel recebe a posicao 3D interpolada do triangulo e o desenho (faixas onduladas no dorso) e calculado nela
    me = obj.data; me.calc_loop_triangles()
    nt_ = len(me.loop_triangles)
    tri = np.empty(nt_ * 3, dtype=np.int32); me.loop_triangles.foreach_get("loops", tri); tri = tri.reshape(-1, 3)
    uv = np.empty(len(me.loops) * 2, dtype=np.float32); me.uv_layers.active.data.foreach_get("uv", uv); uv = uv.reshape(-1, 2)
    vi = np.empty(len(me.loops), dtype=np.int32); me.loops.foreach_get("vertex_index", vi)
    co = np.empty(len(me.vertices) * 3, dtype=np.float32); me.vertices.foreach_get("co", co); co = co.reshape(-1, 3)
    zmin, zmax = co[:, 2].min(), co[:, 2].max(); alt = zmax - zmin
    def desenho(P):
        x, y, z = P[:, 0], P[:, 1], P[:, 2]
        dist = 1.6 * np.sin(x * 1.3 + 0.7) + 1.1 * np.sin(z * 0.9 + y * 0.35) + 0.6 * np.sin(y * 1.7 + x * 0.8)
        onda = (np.sin(y * 3.0 + dist) + 1) * 0.5
        faixa = suave(onda, 0.955, 0.99)                                 # r2: linhas finas
        dorso = suave((z - zmin) / alt, 0.50, 0.66)
        return faixa * dorso
    m = np.zeros((tam, tam), np.float32); cob = np.zeros((tam, tam), bool)
    for t in tri:
        u = uv[t] * tam; P = co[vi[t]]
        x0, y0 = np.floor(u.min(0)).astype(int); x1, y1 = np.ceil(u.max(0)).astype(int)
        x0, y0 = max(x0, 0), max(y0, 0); x1, y1 = min(x1, tam - 1), min(y1, tam - 1)
        if x1 < x0 or y1 < y0: continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        (ax, ay), (bx, by), (cx, cy) = u
        den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(den) < 1e-9: continue
        w0 = ((by - cy) * (gx - cx) + (cx - bx) * (gy - cy)) / den
        w1 = ((cy - ay) * (gx - cx) + (ax - cx) * (gy - cy)) / den
        w2 = 1 - w0 - w1
        dentro = (w0 >= -0.02) & (w1 >= -0.02) & (w2 >= -0.02)
        if not dentro.any(): continue
        Pp = w0[dentro, None] * P[0] + w1[dentro, None] * P[1] + w2[dentro, None] * P[2]
        yy, xx = gy[dentro].astype(int), gx[dentro].astype(int)
        m[yy, xx] = desenho(Pp); cob[yy, xx] = True
    for _ in range(4):                                                   # margem nas costuras da UV
        viz = np.maximum.reduce([np.roll(m, 1, 0), np.roll(m, -1, 0), np.roll(m, 1, 1), np.roll(m, -1, 1)])
        m = np.where(cob, m, viz); cob = cob | (viz > 0)
    print("MASCARA cobertura", float(cob.mean()), "marcas", float((m > 0.5).mean()))
    return m

# ---------------------------------------------------------------- previa (Eevee): troca a textura de cor e acende a mascara
def previa(objs_mats, nome, cam_dist, alvo_z, brilho=None, angulos=(35, 145)):
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"; sc.render.resolution_x = 900; sc.render.resolution_y = 700
    sc.view_settings.view_transform = "Standard"
    if not sc.world: sc.world = bpy.data.worlds.new("W")
    sc.world.use_nodes = True; bg = sc.world.node_tree.nodes.get("Background")
    if bg: bg.inputs[0].default_value = (0.55, 0.62, 0.70, 1); bg.inputs[1].default_value = 0.9
    for o in list(sc.objects):
        if o.type in ("LIGHT", "CAMERA"): bpy.data.objects.remove(o)
    sol = bpy.data.objects.new("Sol", bpy.data.lights.new("Sol", "SUN")); sol.data.energy = 3.2; sol.rotation_euler = (math.radians(50), 0, math.radians(30)); sc.collection.objects.link(sol)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 45
    for mat, cor_img, msk_img, cor_glow in objs_mats:
        nt = mat.node_tree
        bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
        tex = next(l.from_node for l in nt.links if l.to_socket == bsdf.inputs["Base Color"])
        tex.image = cor_img
        if msk_img is not None:
            mt = nt.nodes.new("ShaderNodeTexImage"); mt.image = msk_img; mt.image.colorspace_settings.name = "Non-Color"
            uv = next((l.from_socket for l in nt.links if l.to_node == tex and l.to_socket.name == "Vector"), None)
            if uv: nt.links.new(uv, mt.inputs["Vector"])
            nt.links.new(mt.outputs["Color"], bsdf.inputs["Emission Strength"])
            bsdf.inputs["Emission Color"].default_value = (*cor_glow, 1)
        else:
            bsdf.inputs["Emission Strength"].default_value = 0.0
    arqs = []
    for i, ang in enumerate(angulos):
        a = math.radians(ang)
        cam.location = (math.sin(a) * cam_dist, -math.cos(a) * cam_dist, alvo_z + cam_dist * 0.25)
        d = np.array((0, 0, alvo_z)) - np.array(cam.location)
        cam.rotation_euler = (math.atan2(math.hypot(d[0], d[1]), -d[2]), 0, math.atan2(d[1], d[0]) - math.pi / 2)
        p = os.path.join(OUT, f"previa_{nome}_{i}.png"); sc.render.filepath = p
        bpy.ops.render.render(write_still=True); arqs.append(p)
    return arqs

def esconder_meshy():
    for o in bpy.data.objects:
        if "Meshy" in o.name or o.name == "Plane": o.hide_render = True

# ================================================================ LOBO
bpy.ops.wm.open_mainfile(filepath=LOBO_BLEND)
esconder_meshy()
lobo = bpy.data.objects["Lobo_Ancestral_LOW"]
A = ler(LOBO_COR); H = A.shape[0]
prot = protegido_lobo(A)
def manter(novo): return np.where(prot[:, :, None], A, novo)
v_cinza = manter(pelo_de(A, 0.17, (0.93, 0.96, 1.04), contraste=1.15, mistura=0.08))
v_neve = manter(np.clip(1 - (1 - pelo_de(A, 0.62, (1.0, 0.985, 0.955), contraste=0.75)) * 0.92, 0, 1) * np.where(lum(A)[:, :, None] > 0.02, 1, 0))
mascara = assar_marcas_lobo(lobo, H)
mascara = np.clip(borrar(mascara, 1) * 1.1, 0, 1) * (lum(A) > 0.02) * (~prot)
GLOW_LOBO = np.array((0.30, 0.95, 0.85), dtype=np.float32)               # verde-agua ancestral
base_lend = manter(pelo_de(A, 0.10, (0.85, 0.92, 1.08), contraste=1.2))
v_lend = np.clip(base_lend * (1 - mascara[:, :, None]) + mascara[:, :, None] * GLOW_LOBO * 0.85, 0, 1)
arqs = {}
for nome, a in (("lobo_cinza", v_cinza), ("lobo_neve", v_neve), ("lobo_lendario", v_lend)):
    arqs[nome] = gravar(a, os.path.join(OUT, f"T_{nome}_Cor.png"))
arqs["lobo_lendario_mascara"] = gravar(mascara, os.path.join(OUT, "T_lobo_lendario_Brilho.png"), cinza=True)
mat = lobo.data.materials[0]
z = lobo.dimensions.z * 0.55
for nome in ("lobo_cinza", "lobo_neve", "lobo_lendario"):
    msk = arqs["lobo_lendario_mascara"] if nome == "lobo_lendario" else None
    previa([(mat, arqs[nome], msk, tuple(GLOW_LOBO * 1.6))], nome, 24, z)
print("LOBO_OK")

# ================================================================ URSO
bpy.ops.wm.open_mainfile(filepath=URSO_BLEND)
esconder_meshy()
mats_urso = {}
for o in bpy.data.objects:
    if o.type == "MESH" and o.name in ("Urso_Corpo_Frente", "Urso_Corpo_Tras", "Urso_Cabeca"):
        mats_urso[o.data.materials[0].name] = o.data.materials[0]
GLOW_URSO = np.array((0.55, 1.0, 0.35), dtype=np.float32)                # musgo vivo
saidas = {}
for parte, caminho in (("Corpo", URSO_CORPO), ("Cabeca", URSO_CABECA)):
    U = ler(caminho)
    hue, sat, val = hsv(U)
    musgo = suave(sat, 0.28, 0.45) * suave(val, 0.15, 0.25) * ((hue > 0.13) & (hue < 0.40))
    musgo = np.clip(borrar(musgo, 1), 0, 1)
    garra = suave(val, 0.50, 0.62) * (1 - suave(sat, 0.30, 0.45)) * (1 - musgo)   # r2: garras e dentes claros ficam na cor original
    def com_musgo(novo, k=0.9):
        novo = novo * (1 - musgo[:, :, None]) + U * k * musgo[:, :, None]
        return novo * (1 - garra[:, :, None]) + U * garra[:, :, None]
    negro = com_musgo(pelo_de(U, 0.07, (1.0, 0.92, 0.84), contraste=1.1), 0.75)
    ruivo = com_musgo(pelo_de(U, 0.27, (1.18, 0.74, 0.50), contraste=1.05, mistura=0.10), 0.85)   # r2: castanho-avermelhado natural
    lend_base = pelo_de(U, 0.06, (0.92, 0.95, 1.02), contraste=1.15)
    lend = np.clip(lend_base * (1 - musgo[:, :, None]) + musgo[:, :, None] * GLOW_URSO * 0.65, 0, 1)
    lend = lend * (1 - garra[:, :, None]) + U * garra[:, :, None]          # garras na cor original; musgo com a cor do brilho
    for nome, a in (("urso_negro", negro), ("urso_ruivo", ruivo), ("urso_lendario", lend)):
        saidas[(nome, parte)] = gravar(a, os.path.join(OUT, f"T_{nome}_{parte}_Cor.png"))
    saidas[("urso_lendario_mascara", parte)] = gravar(musgo, os.path.join(OUT, f"T_urso_lendario_{parte}_Brilho.png"), cinza=True)
for nome in ("urso_negro", "urso_ruivo", "urso_lendario"):
    bpy.ops.wm.open_mainfile(filepath=URSO_BLEND); esconder_meshy()
    lista = []
    for o in bpy.data.objects:
        if o.type == "MESH" and o.name in ("Urso_Corpo_Frente", "Urso_Cabeca"):
            parte = "Cabeca" if o.name == "Urso_Cabeca" else "Corpo"
            img = bpy.data.images.load(os.path.join(OUT, f"T_{nome}_{parte}_Cor.png"))
            msk = bpy.data.images.load(os.path.join(OUT, f"T_urso_lendario_{parte}_Brilho.png")) if nome == "urso_lendario" else None
            lista.append((o.data.materials[0], img, msk, tuple(GLOW_URSO * 1.2)))
    previa(lista, nome, 22, 4.5)
print("URSO_OK")
