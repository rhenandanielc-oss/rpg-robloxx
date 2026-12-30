"""Renders dos clipes (Blender): o modelo ANDA no mundo a v (PROPOSTA) sobre um chao xadrez de 1 stud (escorregao visivel),
camera acompanha; vistas lado direito, 3/4 frente e frente. Tambem mede, quadro a quadro, o estiramento da pele
(comprimento posado/repouso) e o ponto mais baixo dos cascos. Saida: quadros PNG por clipe/vista + metricas JSON.
Uso: blender -b anim_L1/Bufalo_Clipes_L1.blend -P 61_render_clipes.py -- <dir_saida> <clipe> [passo_quadros=1]"""
import bpy, sys, os, math, json
import numpy as np
from mathutils import Vector as V
A = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(A[0]); CLIPE = A[1]; PASSO = int(A[2]) if len(A) > 2 else 1
sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; PELE = bpy.data.objects["Bufalo_Colossal"]; RIG = bpy.data.objects["Bufalo_Colossal_Rigidos"]
act = bpy.data.actions["Bufalo_" + CLIPE]; arm.animation_data_create(); arm.animation_data.action = act
vel = float(act.get("velocidade_PROPOSTA", 0.0)); nq = int(act.frame_range[1] - act.frame_range[0]) + 1; FPS = 30
VP = list(act["v_perfil"]) if "v_perfil" in act else [vel] * nq          # lote 2: velocidade variavel (arrancada/frenagem)
GIRO = math.radians(float(act.get("giro_graus_s_PROPOSTA", 0.0))); PIVO = arm.data.bones["Raiz"].head_local.copy()
REPETE = int(A[3]) if len(A) > 3 else 1                                    # loops curtos: repetir para mostrar a curva
from mathutils import Matrix
def mundo(qi):
    """pose do modelo no mundo no quadro qi: integra v(t) na direcao do focinho e gira a GIRO em torno da Raiz"""
    pos = V((0, 0, 0)); h = 0.0
    for i in range(qi):
        v_ = 0.5 * (VP[i % nq] + VP[(i + 1) % nq]) if "v_perfil" in act else vel
        h_m = h + 0.5 * GIRO / FPS; pos += V((math.sin(h_m), -math.cos(h_m), 0)) * v_ / FPS; h += GIRO / FPS
    return pos, h
for o in sc.objects:
    if o.type == "MESH" and o.name not in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos"): o.hide_render = True
for o in (PELE, RIG): o.parent = arm                                        # malhas andam com a armature
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
try: sc.eevee.taa_render_samples = 16
except Exception: pass
w = bpy.data.worlds.new("C"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.6, 0.58, 0.55, 1); sc.world = w
sol = bpy.data.lights.new("S", "SUN"); sol.energy = 2.6; so = bpy.data.objects.new("S", sol); sc.collection.objects.link(so); so.rotation_euler = (math.radians(40), 0, math.radians(-55))
bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, 0)); ch = bpy.context.active_object; ch.name = "ChaoXadrez"
m = bpy.data.materials.new("Xadrez"); m.use_nodes = True; nt = m.node_tree; ck = nt.nodes.new("ShaderNodeTexChecker"); ck.inputs["Scale"].default_value = 100
ck.inputs["Color1"].default_value = (0.42, 0.40, 0.37, 1); ck.inputs["Color2"].default_value = (0.55, 0.53, 0.49, 1)
nt.links.new(ck.outputs["Color"], nt.nodes["Principled BSDF"].inputs["Base Color"]); nt.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1; ch.data.materials.append(m)
if os.environ.get("BUFALO_AGUA"):                                            # L6 nado: superficie da agua translucida em z = BUFALO_AGUA
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, float(os.environ["BUFALO_AGUA"]))); ag = bpy.context.active_object; ag.name = "Agua"
    ma = bpy.data.materials.new("Agua"); ma.use_nodes = True; bs = ma.node_tree.nodes["Principled BSDF"]
    bs.inputs["Base Color"].default_value = (0.10, 0.28, 0.36, 1); bs.inputs["Alpha"].default_value = 0.62; bs.inputs["Roughness"].default_value = 0.15
    for at_, vl_ in (("surface_render_method", "BLENDED"), ("blend_method", "BLEND")):
        try: setattr(ma, at_, vl_)
        except Exception: pass
    ag.data.materials.append(ma)
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.lens = 40
VISTAS = {"lado": (0, 4, 44), "34": (40, 10, 44), "frente": (88, 6, 42)}
if os.environ.get("BUFALO_VISTAS"):                                          # ex.: ladoE:180:4:44,34E:140:10:44
    VISTAS = {x.split(":")[0]: tuple(float(y) for y in x.split(":")[1:]) for x in os.environ["BUFALO_VISTAS"].split(",")}
APOIO = json.loads(act.get("apoio_json", "{}"))                              # marca vermelha sob o casco em apoio (lote 3 revisado)
MARC = {}
if APOIO:
    mk = bpy.data.materials.new("Apoio"); mk.use_nodes = True; mk.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.9, 0.08, 0.05, 1)
    for k in APOIO:
        bpy.ops.mesh.primitive_cylinder_add(radius=0.9, depth=0.04); o_ = bpy.context.active_object; o_.data.materials.append(mk); MARC[k] = o_
ED = np.array([tuple(e.vertices) for e in PELE.data.edges])
def malha(o):
    dg = bpy.context.evaluated_depsgraph_get(); ev = o.evaluated_get(dg); mm = ev.to_mesh(); c = np.array([tuple(o.matrix_world @ v.co) for v in mm.vertices]); ev.to_mesh_clear(); return c
arm.animation_data.action = None; arm.location = (0, 0, 0)
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
bpy.context.view_layer.update(); C0 = malha(PELE); L0 = np.linalg.norm(C0[ED[:, 0]] - C0[ED[:, 1]], axis=1)
arm.animation_data.action = act
met = []
for qi in range(0, nq * REPETE, PASSO):
    sc.frame_set(int(act.frame_range[0]) + qi % nq); t = qi / FPS; pos, h = mundo(qi)
    arm.matrix_world = Matrix.Translation(pos + PIVO) @ Matrix.Rotation(h, 4, "Z") @ Matrix.Translation(-PIVO); bpy.context.view_layer.update()
    for k, o_ in MARC.items():
        h_ = arm.matrix_world @ arm.pose.bones[k].tail; o_.location = (h_.x, h_.y, 0.02); o_.hide_render = not APOIO[k][min(qi % nq, len(APOIO[k]) - 1)]
    C = malha(PELE); ra = np.linalg.norm(C[ED[:, 0]] - C[ED[:, 1]], axis=1) / np.maximum(L0, 1e-6); zc = float(malha(RIG)[:, 2].min())
    met.append({"q": qi, "estica_max": round(float(ra.max()), 3), "estica_p99": round(float(np.percentile(ra, 99)), 3), "arestas_>2x": int((ra > 2).sum()), "casco_z_min": round(zc, 3)})
    for vista, (az, el, dist) in VISTAS.items():
        alvo = pos + PIVO + V((0, 0, 6.5)) - V((PIVO.x, PIVO.y, 0)); a_ = math.radians(az) + h      # camera gira com o rumo
        d = V((-math.cos(a_) * math.cos(math.radians(el)), -math.sin(a_) * math.cos(math.radians(el)), math.sin(math.radians(el))))
        cam.location = alvo + d * dist; cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler()
        pasta = os.path.join(OUT, CLIPE, vista); os.makedirs(pasta, exist_ok=True)
        sc.render.resolution_x, sc.render.resolution_y = 480, 340; sc.render.filepath = os.path.join(pasta, "q%03d.png" % qi); bpy.ops.render.render(write_still=True)
res = {"clipe": CLIPE, "velocidade_PROPOSTA": vel, "quadros": nq, "estica_max": max(x["estica_max"] for x in met), "estica_p99_max": max(x["estica_p99"] for x in met),
       "arestas_>2x_max": max(x["arestas_>2x"] for x in met), "casco_z_min": min(x["casco_z_min"] for x in met), "por_quadro": met}
json.dump(res, open(os.path.join(OUT, CLIPE, "metricas.json"), "w"), indent=1)
print("RENDER_CLIPE", CLIPE, {k: v for k, v in res.items() if k != "por_quadro"})
