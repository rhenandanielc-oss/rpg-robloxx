"""Plano da fenda de cada casco pela imagem da sola: render de baixo (ortografico, cor da textura), mascara das
almofadas claras; a fenda e a reta que cruza a sola com a maior fracao de pixels escuros (vao). Grava JSON com
centro, normal (horizontal) e ponto do plano por casco + imagem de conferencia.
Uso: blender -b E1c.blend -P 29_fendas.py -- <saida.json> <saida.png>"""
import bpy, sys, os, json, math, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; JS, PNG = os.path.abspath(A[0]), os.path.abspath(A[1])
sc = bpy.context.scene; sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "FLAT"; sh.color_type = "TEXTURE"
sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("C"); w.color = (0, 0, 0); sc.world = w
me = bpy.data.objects["Bufalo_Meshy"].data; C = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
sola = C[C[:, 2] < 0.06]
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.type = "ORTHO"
S, E = 300, 3.0; cd.ortho_scale = E; cd.clip_start = 0.01; cd.clip_end = 1.2    # so ve a parte de baixo (z < ~0,7)
sc.render.resolution_x = sc.render.resolution_y = S
res = []; tiras = []
for sx in (-1, 1):
    for sy in (-1, 1):
        c = sola[(np.sign(sola[:, 0]) == sx) & (np.sign(sola[:, 1]) == sy)][:, :2].mean(0)
        cam.location = (c[0], c[1], -0.5); cam.rotation_euler = (math.pi, 0, 0)       # olhando +Z; direita = +X, cima = -Y
        f = os.path.join(bpy.app.tempdir or os.environ["TEMP"], "_sola.png"); sc.render.filepath = f; bpy.ops.render.render(write_still=True)
        im = bpy.data.images.load(f, check_existing=False); px = np.array(im.pixels[:], np.float32).reshape(S, S, 4)[::-1, :, :3]; bpy.data.images.remove(im)
        v = px.max(-1); sat = (v - px.min(-1)) / np.maximum(v, 1e-4)
        claro = (v > 0.35) & (sat < 0.35)                                              # almofadas da sola (cinza claro)
        ys, xs = np.nonzero(claro); cx, cy = xs.mean(), ys.mean()
        melhor = None
        for ang in np.radians(np.arange(0, 180, 2)):
            dx, dy = math.cos(ang), math.sin(ang)          # direcao da reta na imagem
            for off in np.arange(-40, 41, 2):
                nx, ny = -dy, dx; pts = [(cx + nx * off + dx * t, cy + ny * off + dy * t) for t in np.arange(-150, 150, 1.0)]
                pts = [(int(a), int(b)) for a, b in pts if 0 <= a < S and 0 <= b < S]
                lin = np.array([claro[b, a] for a, b in pts]); dentro = np.nonzero(lin)[0]
                if len(dentro) < 10: continue
                trecho = lin[dentro[0]:dentro[-1] + 1]
                if len(trecho) < 60: continue                                          # tem de cruzar a sola (>= 0,6 stud)
                sc_ = 1 - trecho.mean()
                if melhor is None or sc_ > melhor[0]: melhor = (sc_, ang, off, len(trecho))
        sc_, ang, off, comp = melhor; dx, dy = math.cos(ang), math.sin(ang); nx, ny = -dy, dx
        # imagem -> mundo: x_img = (X - c.x)*S/E + S/2 ; y_img (de cima) = (Y - c.y)*S/E + S/2  (cima = -Y)
        p_img = (cx + nx * off, cy + ny * off); P = (c[0] + (p_img[0] - S / 2) * E / S, c[1] + (p_img[1] - S / 2) * E / S)
        n_w = (nx, ny); res.append({"quadrante": [sx, sy], "centro": [float(c[0]), float(c[1])], "p": [float(P[0]), float(P[1])], "n": [float(n_w[0]), float(n_w[1])],
                                    "fracao_escura_na_reta": round(float(sc_), 3), "comprimento_px": comp})
        print("FENDA", sx, sy, res[-1], flush=True)
        vis = (px * 255).astype(np.uint8).copy()
        for t in np.arange(-150, 150, 0.5):
            a, b = int(p_img[0] + dx * t), int(p_img[1] + dy * t)
            if 0 <= a < S and 0 <= b < S: vis[b, a] = (0, 255, 255)
        tiras.append(vis)
json.dump(res, open(JS, "w"), indent=1)
np.save(PNG.replace(".png", ".npy"), np.concatenate(tiras, 1)); print("FENDAS_OK")
