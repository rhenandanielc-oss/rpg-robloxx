"""Sequencia continua (lote 3 revisado): Repouso (fim do loop) -> Deitar -> Deitado x2 -> Levantar -> Repouso.
Mede, por osso (cabeca e cauda de cada osso, mundo), a continuidade de POSICAO e VELOCIDADE nas emendas: salto de
posicao e 'salto de aceleracao' (2a diferenca) na emenda comparados ao p99 dentro dos clipes. Quadros repetidos na
emenda (ultimo = primeiro do seguinte) sao contados uma vez. Opcional: renderiza a sequencia (passo N) com marcas de apoio.
Uso: blender -b <clipes.blend> -P 67_sequencia.py -- <dir_saida> [passo_render=0 (sem render)] [vistas=ladoE,34E]"""
import bpy, sys, os, math, json
import numpy as np
from mathutils import Vector as V
A = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(A[0]); PASSO = int(A[1]) if len(A) > 1 else 0
VIS = (A[2] if len(A) > 2 else "ladoE,34E").split(","); os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; arm.animation_data_create(); PB = arm.pose.bones
def n_(c): a = bpy.data.actions["Bufalo_" + c]; return int(a.frame_range[1] - a.frame_range[0]) + 1
SEQ = [("Repouso", list(range(n_("Repouso") - 30, n_("Repouso")))), ("Deitar", list(range(n_("Deitar")))), ("Deitado", list(range(n_("Deitado")))),
       ("Deitado", list(range(n_("Deitado")))), ("Levantar", list(range(n_("Levantar")))), ("Repouso", list(range(0, 31)))]
quad = []
for ci, (c, qs) in enumerate(SEQ):
    for qi, q in enumerate(qs): quad.append((ci, c, q, qi == 0))
def pose(c, q):
    act = bpy.data.actions["Bufalo_" + c]; arm.animation_data.action = act; sc.frame_set(int(act.frame_range[0]) + q)
    return np.array([list(arm.matrix_world @ pb.head) + list(arm.matrix_world @ pb.tail) for pb in PB]).reshape(-1, 3)
P = []; ini = []; rot = []
for (ci, c, q, primeiro) in quad:
    p = pose(c, q)
    if primeiro and P and np.abs(p - P[-1]).max() < 1e-4: continue       # quadro repetido na emenda
    if primeiro and P: ini.append((len(P), c))
    P.append(p); rot.append((c, q))
P = np.array(P); v = np.diff(P, axis=0); a = np.diff(v, axis=0)
mv = np.linalg.norm(v, axis=2).max(1); ma = np.linalg.norm(a, axis=2).max(1)
emendas = set(); res = []
for i, c in ini:
    emendas.update(range(i - 2, i + 2))
dentro_v = np.percentile([mv[i] for i in range(len(mv)) if i not in emendas], 99); dentro_a = np.percentile([ma[i] for i in range(len(ma)) if i not in emendas], 99)
nomes = [pb.name + s for pb in PB for s in ("_cab", "_cauda")]
for i, c in ini:
    jv = float(mv[i - 1]); ja = float(max(ma[i - 2], ma[i - 1])); k = int(np.argmax(np.linalg.norm(a[i - 2], axis=1)))
    res.append({"emenda_para": c, "indice": i, "vel_max_na_emenda_studs_quadro": round(jv, 4), "acel_max_na_emenda": round(ja, 4), "ponto_pior": nomes[k],
                "p99_vel_dentro": round(float(dentro_v), 4), "p99_acel_dentro": round(float(dentro_a), 4)})
    print("EMENDA", res[-1])
json.dump({"quadros": len(P), "emendas": res, "max_vel_total": round(float(mv.max()), 4), "max_acel_total": round(float(ma.max()), 4)}, open(os.path.join(OUT, "sequencia_continuidade.json"), "w"), indent=1)
if PASSO > 0:
    for o in sc.objects:
        if o.type == "MESH" and o.name not in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos"): o.hide_render = True
    sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
    w = bpy.data.worlds.new("C"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.6, 0.58, 0.55, 1); sc.world = w
    sol = bpy.data.lights.new("S", "SUN"); sol.energy = 2.6; so = bpy.data.objects.new("S", sol); sc.collection.objects.link(so); so.rotation_euler = (math.radians(40), 0, math.radians(-55))
    bpy.ops.mesh.primitive_plane_add(size=200); ch = bpy.context.active_object; m = bpy.data.materials.new("Ch"); m.use_nodes = True
    ck = m.node_tree.nodes.new("ShaderNodeTexChecker"); ck.inputs["Scale"].default_value = 100; ck.inputs["Color1"].default_value = (0.42, 0.40, 0.37, 1); ck.inputs["Color2"].default_value = (0.55, 0.53, 0.49, 1)
    m.node_tree.links.new(ck.outputs["Color"], m.node_tree.nodes["Principled BSDF"].inputs["Base Color"]); ch.data.materials.append(m)
    mk = bpy.data.materials.new("Apoio"); mk.use_nodes = True; mk.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.9, 0.08, 0.05, 1)
    MARC = {}
    for k in ("QuartelaE", "QuartelaD", "QuartelaTrasE", "QuartelaTrasD"):
        bpy.ops.mesh.primitive_cylinder_add(radius=0.9, depth=0.04); o = bpy.context.active_object; o.data.materials.append(mk); MARC[k] = o
    cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.lens = 40
    AZ = {"ladoE": (180, 4), "34E": (140, 10), "lado": (0, 4)}
    for j, (c, q) in enumerate(rot):
        if j % PASSO: continue
        act = bpy.data.actions["Bufalo_" + c]; arm.animation_data.action = act; sc.frame_set(int(act.frame_range[0]) + q)
        ap = json.loads(act.get("apoio_json", "{}"))
        for k, o in MARC.items():
            h = arm.matrix_world @ PB[k].tail; o.location = (h.x, h.y, 0.02); o.hide_render = not (ap.get(k) and ap[k][min(q, len(ap[k]) - 1)])
        for vv in VIS:
            az, el = AZ[vv]; alvo = V((0, 0, 4.5)); d = V((-math.cos(math.radians(az)) * math.cos(math.radians(el)), -math.sin(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(el))))
            cam.location = alvo + d * 46; cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler()
            pasta = os.path.join(OUT, "seq", vv); os.makedirs(pasta, exist_ok=True)
            sc.render.resolution_x, sc.render.resolution_y = 480, 320; sc.render.filepath = os.path.join(pasta, "q%04d.png" % j); bpy.ops.render.render(write_still=True)
top = np.argsort(mv)[-6:]; print("TOPVEL", [(int(i), rot[i], round(float(mv[i]), 3), nomes[int(np.argmax(np.linalg.norm(v[i], axis=1)))]) for i in top]); print("SEQ_OK", len(P))
