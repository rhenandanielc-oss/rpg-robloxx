"""Ajusta a camera em perspectiva para casar a silhueta do modelo com a mascara da referencia (3/4 frente-direita).
Busca por coordenadas (azimute, elevacao, distancia, lente, alvo, rolagem) maximizando o IoU em baixa resolucao.
So mexe na camera; o modelo nao e deformado. Salva a camera como objeto 'Cam_Ref' no .blend e em JSON.
Uso: blender -b <arquivo.blend> -P 03_ajustar_camera.py -- <mascara_ref.png> <saida_camera.json> [inicial.json]"""
import bpy, sys, os, math, json
import numpy as np
from mathutils import Vector
A = sys.argv[sys.argv.index("--") + 1:]
MASC, SAIDA = A[0], A[1]; INI = A[2] if len(A) > 2 else None
sc = bpy.context.scene
W, H = 384, 256
ref = bpy.data.images.load(os.path.abspath(MASC)); rw, rh = ref.size
rp = np.array(ref.pixels[:], dtype=np.float32).reshape(rh, rw, 4)[:, :, 0]
# reduz a mascara para W x H (media de blocos)
fy, fx = rh // H, rw // W
alvo = rp[:H * fy, :W * fx].reshape(H, fy, W, fx).mean((1, 3)) > 0.5
sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.light = "FLAT"; sc.display.shading.color_type = "SINGLE"
sc.display.shading.single_color = (1, 1, 1); sc.render.film_transparent = False
w = bpy.data.worlds.new("Preto"); sc.world = w; w.color = (0, 0, 0)
sc.view_settings.view_transform = "Standard"
sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = W, H, 100
cd = bpy.data.cameras.get("Cam_Ref") or bpy.data.cameras.new("Cam_Ref")
cam = bpy.data.objects.get("Cam_Ref") or bpy.data.objects.new("Cam_Ref", cd)
if cam.name not in sc.collection.objects: sc.collection.objects.link(cam)
sc.camera = cam; cd.sensor_fit = "HORIZONTAL"; cd.sensor_width = 36
malhas = [o for o in sc.objects if o.type == "MESH" and o.visible_get()]
mn = Vector((min((o.matrix_world @ Vector(c)).x for o in malhas for c in o.bound_box), min((o.matrix_world @ Vector(c)).y for o in malhas for c in o.bound_box), 0))
mx = Vector((max((o.matrix_world @ Vector(c)).x for o in malhas for c in o.bound_box), max((o.matrix_world @ Vector(c)).y for o in malhas for c in o.bound_box), max((o.matrix_world @ Vector(c)).z for o in malhas for c in o.bound_box)))
centro = (mn + mx) / 2; centro.z = mx.z * 0.45; tam = (mx - mn).length
TMP = os.path.join(bpy.app.tempdir or os.environ.get("TEMP", "."), "bufalo_sil.png")
def aplicar(p):
    az, el, dist, lens, tx, ty, tz, rol = p
    alvo_ = centro + Vector((tx, ty, tz))
    # az = 0: camera no lado direito do animal (-X) olhando +X; az > 0 gira para a frente (-Y)
    d = Vector((-math.cos(math.radians(az)) * math.cos(math.radians(el)), -math.sin(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(el))))
    cam.location = alvo_ + d * dist
    q = (alvo_ - cam.location).to_track_quat("-Z", "Y"); cam.rotation_euler = q.to_euler()
    cam.rotation_euler.rotate_axis("Z", math.radians(rol)); cd.lens = lens
def iou(p):
    aplicar(p); sc.render.filepath = TMP; bpy.ops.render.render(write_still=True)
    im = bpy.data.images.load(TMP, check_existing=False)
    px = np.array(im.pixels[:], dtype=np.float32).reshape(H, W, 4)[:, :, 0] > 0.5; bpy.data.images.remove(im)
    px = px[:H, :W]
    return float((px & alvo).sum()) / max(1.0, float((px | alvo).sum())), px
# mascara e render sao lidos pelo Blender (linhas de baixo para cima): mesma orientacao, sem inverter
p = [35.0, 8.0, tam * 1.6, 50.0, 0.0, 0.0, 0.0, 0.0]
if INI and os.path.exists(INI): p = json.load(open(INI))["parametros"]
melhor, _ = iou(p); print("INICIAL", round(melhor, 4), p, flush=True)
passos = [6.0, 3.0, tam * 0.12, 8.0, tam * 0.04, tam * 0.04, tam * 0.04, 2.0]
for rodada in range(7):
    melhorou = False
    for i in range(len(p)):
        for s in (1, -1):
            q = list(p); q[i] += s * passos[i]
            if q[3] < 18 or q[3] > 120: continue
            v, _ = iou(q)
            if v > melhor: melhor, p, melhorou = v, q, True
    print("RODADA", rodada, round(melhor, 4), [round(x, 3) for x in p], flush=True)
    if not melhorou: passos = [x * 0.5 for x in passos]
aplicar(p)
json.dump({"parametros": p, "iou_baixa_res": melhor, "resolucao": [W, H], "centro": list(centro)}, open(SAIDA, "w"), indent=1)
bpy.ops.wm.save_mainfile()
print("CAMERA_OK", round(melhor, 4), p)
