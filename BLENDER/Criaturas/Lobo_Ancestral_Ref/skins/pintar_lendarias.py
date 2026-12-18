# Pelagens LENDARIAS que combinam com a aura — 18/12/2026 (pedido do usuario: aura mais forte + skin que combine) [PROVISORIO]
# Lobo = vento: pelo azul-tempestade, pontas prateadas, correntes e espirais de vento acesas (cor das fitas da aura).
# Urso = terra: pelo em placas de pedra com rachaduras verdes acesas (cor do veio das pedras da aura); musgo vivo.
# Uso: blender -b --factory-startup -P pintar_lendarias.py -- <saida>. Reaproveita as funcoes de pintar_pelagens.py.
import os
_src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "pintar_pelagens.py"), encoding="utf-8").read()
_src = _src.split("# ================================================================ LOBO")[0]
_src = _src.replace("(0.55, 0.62, 0.70, 1)", "(0.16, 0.20, 0.26, 1)").replace("sol.data.energy = 3.2", "sol.data.energy = 2.6")
exec(_src)

def mapa_pos(objs, tam):                                                 # posicao no mundo de cada pixel da UV
    P = np.zeros((tam, tam, 3), np.float32); cob = np.zeros((tam, tam), bool)
    for obj in objs:
        me = obj.data; me.calc_loop_triangles(); M = np.array(obj.matrix_world, dtype=np.float32)
        n = len(me.loop_triangles)
        tri = np.empty(n * 3, np.int32); me.loop_triangles.foreach_get("loops", tri); tri = tri.reshape(-1, 3)
        uv = np.empty(len(me.loops) * 2, np.float32); me.uv_layers.active.data.foreach_get("uv", uv); uv = uv.reshape(-1, 2) * tam
        vi = np.empty(len(me.loops), np.int32); me.loops.foreach_get("vertex_index", vi)
        co = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", co); co = co.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]
        for t in tri:
            u = uv[t]; C = co[vi[t]]
            x0, y0 = np.maximum(np.floor(u.min(0)).astype(int) - 1, 0); x1, y1 = np.minimum(np.ceil(u.max(0)).astype(int) + 1, tam - 1)
            if x1 < x0 or y1 < y0: continue
            gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
            (ax, ay), (bx, by), (cx, cy) = u
            den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
            if abs(den) < 1e-9: continue
            w0 = ((by - cy) * (gx - cx) + (cx - bx) * (gy - cy)) / den; w1 = ((cy - ay) * (gx - cx) + (ax - cx) * (gy - cy)) / den
            w = np.stack([w0, w1, 1 - w0 - w1], -1); d = w.min(-1) >= -0.02
            if d.any():
                yy, xx = gy[d].astype(int), gx[d].astype(int); P[yy, xx] = w[d] @ C; cob[yy, xx] = True
    for _ in range(4):                                                   # margem nas costuras
        for ax_, s in ((0, 1), (0, -1), (1, 1), (1, -1)):
            viz = np.roll(cob, s, ax_) & ~cob; P[viz] = np.roll(P, s, ax_)[viz]; cob = cob | viz
    return P, cob

def linha(dist, larg): return 1 - suave(np.abs(dist), larg * 0.45, larg)
def mix(a, b, k): return a * (1 - k[:, :, None]) + np.asarray(b, np.float32) * k[:, :, None]

# 18/12 r7: o usuario aprovou o lobo e reprovou a cor do urso (cinza-marrom + verde nao combinaram). Versoes: URSO_VAR = obsidiana | marmore | ametista
VARS = {  # pelo escuro/claro (alvo, tom), brilho, folhas (tom sobre a luminancia do musgo)
    "obsidiana": dict(alvo=0.085, tom=(0.80, 0.92, 1.30), contraste=1.15, brilho=(1.0, 0.62, 0.10), folha=(0.42, 0.50, 0.68)),
    "marmore": dict(alvo=0.66, tom=(1.0, 1.0, 1.0), contraste=0.70, brilho=(1.0, 0.62, 0.10), folha=(0.36, 0.39, 0.46)),
    "ametista": dict(alvo=0.11, tom=(0.95, 0.88, 1.30), contraste=1.10, brilho=(0.66, 0.30, 1.0), folha=(0.98, 0.84, 1.40)),
}
VAR = os.environ.get("URSO_VAR", "obsidiana"); V = VARS[VAR]
if not os.environ.get('SO_URSO'):
    bpy.ops.wm.open_mainfile(filepath=LOBO_BLEND); esconder_meshy()
    lobo = bpy.data.objects["Lobo_Ancestral_LOW"]
    A = ler(LOBO_COR); prot = protegido_lobo(A); P, cob = mapa_pos([lobo], A.shape[0])
    Q = P[cob]; mn, mx = Q.min(0), Q.max(0); tam = mx - mn
    cabeca = 1 if Q[Q[:, 2] > mn[2] + tam[2] * 0.95][:, 1].mean() > (mn[1] + mx[1]) / 2 else -1
    t = (P[:, :, 1] - mn[1]) / tam[1]; t = t if cabeca > 0 else 1 - t         # 0 = cauda, 1 = focinho
    h = (P[:, :, 2] - mn[2]) / tam[2]; x = P[:, :, 0] / (tam[0] / 2)
    print("LOBO medidas", tam, "cabeca", cabeca)
    prop = tam[1] / tam[2]                                                   # comprimento em unidades de altura
    m = np.zeros_like(t)
    for h0, amp, f, fa, t0, t1, lg in ((0.80, 0.035, 1.6, 0.0, 0.30, 0.86, 0.017), (0.70, 0.045, 1.5, 1.1, 0.02, 0.62, 0.015), (0.60, 0.040, 1.9, 2.4, 0.36, 0.80, 0.014), (0.50, 0.040, 1.7, 0.6, 0.00, 0.46, 0.014)):
        janela = suave(t, t0, t0 + 0.10) * (1 - suave(t, t1 - 0.14, t1))      # a corrente nasce e morre fina
        m = np.maximum(m, linha(h - h0 - amp * np.sin(6.283 * f * t + fa), lg * (0.35 + 0.65 * janela)) * (janela > 0.03))
    m = m * suave(np.abs(x), 0.16, 0.30)                                      # r5: nada no topo chato do dorso (virava mancha)
    for tc, hc, R in ((0.66, 0.56, 0.17), (0.455, 0.50, 0.135)):               # espirais no ombro e na anca
        dy, dz = (t - tc) * prop, h - hc; r = np.hypot(dy, dz); ang = np.arctan2(dz, dy) / 6.2832
        passo = R / 2.1; fr = ((r / passo - ang) + 0.5) % 1 - 0.5
        esp = linha(fr, 0.17) * (1 - suave(r, R * 0.86, R)) * (np.abs(x) > 0.22)
        dentro = (1 - suave(r, R * 0.95, R * 1.15)) * (np.abs(x) > 0.22)
        m = np.maximum(m * (1 - dentro), esp)
    for hp in (0.10, 0.16):                                                  # argolas de vento nas patas
        m = np.maximum(m, linha(h - hp - 0.012 * np.sin(P[:, :, 0] * 5 + P[:, :, 1] * 4), 0.011) * (t > 0.40))        # a ponta da cauda fica na mesma altura: sem argola nela
    rosto = suave(t, 0.84, 0.90) * suave(h, 0.5, 0.6)
    m = m * (1 - rosto)                                                      # rosto limpo: olhos e focinho sem risco
    vivo = (lum(A) > 0.02) & cob & ~prot
    m = np.clip(borrar(m, 1) * 1.1, 0, 1) * vivo
    GL = np.array((0.36, 0.95, 0.92), np.float32)                            # mesma cor das fitas da aura
    esc = pelo_de(A, 0.15, (0.72, 0.95, 1.22), contraste=1.15)               # azul-tempestade
    cla = pelo_de(A, 0.62, (0.90, 1.0, 1.06), contraste=0.8)                 # prata
    prata = np.clip(suave(lum(A), 0.42, 0.72) * 0.8 + (1 - suave(h, 0.05, 0.20)) * 0.75 + (1 - suave(t, 0.0, 0.20)) * 0.8 + suave(h, 0.86, 1.0) * 0.25, 0, 1)
    halo = np.clip(borrar(m, 10) * 1.2, 0, 1) * 0.35                         # o pelo em volta da linha pega a luz
    cor = mix(esc * (1 - prata[:, :, None]) + cla * prata[:, :, None], GL * 0.75, halo * vivo)
    cor = np.where(prot[:, :, None], A, np.clip(mix(cor, GL * 0.95, m), 0, 1))
    ic = gravar(cor, os.path.join(OUT, "T_lobo_lendario_Cor.png")); im = gravar(m, os.path.join(OUT, "T_lobo_lendario_Brilho.png"), cinza=True)
    print("marcas lobo", float((m > 0.5).sum() / vivo.sum()))
    previa([(lobo.data.materials[0], ic, im, tuple(GL * 1.5))], "lobo_lendario", 21, lobo.dimensions.z * 0.5, angulos=(60, 120))
    print("LOBO_OK")

# ================================================================ URSO DE PEDRA
bpy.ops.wm.open_mainfile(filepath=URSO_BLEND); esconder_meshy()
O = bpy.data.objects; GU = np.array(V['brilho'], np.float32); rng = np.random.default_rng(18)
partes = {"Corpo": (URSO_CORPO, [O["Urso_Corpo_Frente"], O["Urso_Corpo_Tras"]]), "Cabeca": (URSO_CABECA, [O["Urso_Cabeca"]])}
mapas = {k: (ler(c), *mapa_pos(os_, 1024)) for k, (c, os_) in partes.items()}
tudo = np.concatenate([v[1][v[2]] for v in mapas.values()]); mn, mx = tudo.min(0), tudo.max(0)
print("URSO medidas", mx - mn)
sem = rng.uniform(mn, mx, (170, 3)).astype(np.float32); tons = rng.uniform(0.72, 1.30, 170).astype(np.float32)
for parte, (U, P, cob) in mapas.items():
    q = P[cob]; q = q + 0.22 * np.stack([np.sin(q[:, 1] * 2.3 + q[:, 2]), np.sin(q[:, 2] * 2.1 + q[:, 0]), np.sin(q[:, 0] * 2.6 + q[:, 1])], -1)
    racha = np.zeros(cob.shape, np.float32); tom = np.ones(cob.shape, np.float32); br, bt = [], []
    for i in range(0, len(q), 40000):                                    # em blocos para nao estourar a memoria
        d = np.sqrt(((q[i:i + 40000, None] - sem[None]) ** 2).sum(-1)); o2 = np.argpartition(d, 1, 1)[:, :2]
        dd = np.take_along_axis(d, o2, 1); tr = dd[:, 0] > dd[:, 1]; a0 = np.where(tr, o2[:, 1], o2[:, 0])
        br.append(np.abs(dd[:, 1] - dd[:, 0])); bt.append(tons[a0])
    f = np.concatenate(br); manchas = 0.5 + 0.5 * np.sin(q[:, 0] * 0.9 + 1.2) * np.sin(q[:, 1] * 0.7 + 0.4) + 0.25 * np.sin(q[:, 2] * 1.3)
    larg = 0.022 + 0.060 * np.clip(manchas, 0, 1)                          # rachadura mais grossa em umas areas, fina em outras
    racha[cob] = (1 - suave(f, larg * 0.5, larg)) * suave(manchas, 0.10, 0.45); tom[cob] = np.concatenate(bt)
    hue, sat, val = hsv(U)
    musgo = np.clip(borrar(suave(sat, 0.28, 0.45) * suave(val, 0.15, 0.25) * ((hue > 0.13) & (hue < 0.40)), 1), 0, 1)
    garra = suave(val, 0.50, 0.62) * (1 - suave(sat, 0.30, 0.45)) * (1 - musgo)
    if parte == "Cabeca":                                                # rosto limpo: so a nuca racha
        yc = P[:, :, 1]; ys = yc[cob]; corpo_y = mapas["Corpo"][1][mapas["Corpo"][2]][:, 1].mean()
        frente = (yc - ys.min()) / (ys.max() - ys.min()); frente = frente if ys.mean() > corpo_y else 1 - frente
        racha *= 1 - suave(frente, 0.30, 0.48)
    vivo = (lum(U) > 0.02) & cob
    racha = np.clip(borrar(racha * (1 - garra) * (1 - musgo * 0.8), 1) * 1.1, 0, 1) * vivo
    pedra = pelo_de(U, V['alvo'], V['tom'], contraste=V['contraste']) * (1 + (tom[:, :, None] - 1) * 0.6)
    sombra = np.clip(borrar(racha, 5) * 1.3, 0, 1) * 0.55
    cor = mix(pedra * (1 - sombra[:, :, None]), GU * 0.35, np.clip(borrar(racha, 6), 0, 1) * 0.35 * vivo)
    cor = cor * (1 - musgo[:, :, None]) + np.clip(lum(U)[:, :, None] * np.array(V['folha'], np.float32) * 1.25, 0, 1) * musgo[:, :, None]
    cor = cor * (1 - garra[:, :, None]) + U * 0.8 * garra[:, :, None]
    cor = np.where((lum(U) > 0.02)[:, :, None], np.clip(mix(cor, GU * 0.9, racha), 0, 1), U)
    brilho = np.clip(racha + musgo * 0.0, 0, 1)                  # rachadura forte; musgo so um brilho leve
    gravar(cor, os.path.join(OUT, f"T_urso_lendario_{parte}_Cor.png")); gravar(brilho, os.path.join(OUT, f"T_urso_lendario_{parte}_Brilho.png"), cinza=True)
    print("rachaduras", parte, float((racha > 0.5).sum() / max(vivo.sum(), 1)))
lista = []
for n, parte in (("Urso_Corpo_Frente", "Corpo"), ("Urso_Cabeca", "Cabeca")):
    lista.append((O[n].data.materials[0], bpy.data.images.load(os.path.join(OUT, f"T_urso_lendario_{parte}_Cor.png")), bpy.data.images.load(os.path.join(OUT, f"T_urso_lendario_{parte}_Brilho.png")), tuple(GU * 1.1)))
previa(lista, "urso_lendario", 19, 4.5, angulos=(50, 130))
print("URSO_OK")
