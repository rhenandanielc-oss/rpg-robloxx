"""Revisao da reacao do alvo (28/11/2026). Simula o jogo: a reacao e PARCIAL (so os ossos da lista REACAO_OSSOS de
clipes_reacao.py) e substitui esses ossos por cima do que o lobo faz (Repouso ou Trote da base v31); o resto do corpo
segue a base. Montado: sela + manequim do cavaleiro (de LA_M2_montaria.blend) presos ao dorso, com o balanco PROPOSTO
para o cliente do jogo (inclina para longe do golpe e volta, com 0,03 s de atraso). Mede o deslize das patas
(composto x base) e o deslocamento da cabeca no Pico. Quadros PNG por vista; o video e montado fora (ffmpeg).
Uso: blender -b rig18/Lobo_Ancestral_Anim_Reacao.blend -P habilidades/render_reacao.py -- <saida> [res_x=560]"""
import bpy, sys, os, math, json
from mathutils import Vector as V, Matrix
A = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(A[0]); os.makedirs(OUT, exist_ok=True)
RX = int(A[1]) if len(A) > 1 else 560
AQ = os.path.dirname(os.path.abspath(__file__)); BASE = os.path.abspath(os.path.join(AQ, ".."))
sc = bpy.context.scene; FPS = 30; sc.render.fps = FPS
arm = bpy.data.objects["Lobo_Ancestral_Rig"]; LO = bpy.data.objects["Lobo_Ancestral_LOW"]
for pb in arm.pose.bones:
    for c in pb.constraints: c.mute = True
for o in bpy.data.objects:
    if o.name == "Lobo_Meshy": o.hide_render = True
# base v31 (Repouso e Trote aprovados)
with bpy.data.libraries.load(os.path.join(BASE, "rig18", "Lobo_Ancestral_Anim_v31.blend")) as (src, dst):
    dst.actions = [n for n in src.actions if n in ("Lobo_Repouso", "Lobo_Trote")]
REP, TRO = dst.actions
# sela + cavaleiro de teste
with bpy.data.libraries.load(os.path.join(BASE, "montaria", "LA_M2_montaria.blend")) as (src, dst):
    dst.objects = [n for n in src.objects if n in ("Lobo_Ancestral_Sela", "TESTE_Manequim_R15aprox", "TESTE_Manequim_R15aprox_Rig")
                   or n.startswith("IK_Cav_") or n.startswith("Polo_Cav_")]
    dst.actions = [n for n in src.actions if n == "DEMO_Cav_Sentado"]
sela = man = mrig = None; alvos_cav = []
for o in dst.objects:
    sc.collection.objects.link(o)
    if o.name.startswith("Lobo_Ancestral_Sela"): sela = o
    elif o.type == "ARMATURE": mrig = o
    elif o.type == "EMPTY": alvos_cav.append(o)
    else: man = o
mw = sela.matrix_world.copy(); sela.parent = arm; sela.matrix_world = mw
for m in sela.modifiers:
    if m.type == "ARMATURE": m.object = arm
for o in list(bpy.data.objects):                       # rig duplicado trazido como pai da sela
    if o.type == "ARMATURE" and o.name.startswith("Lobo_Ancestral_Rig") and o != arm: bpy.data.objects.remove(o)
mrig.animation_data_create(); mrig.animation_data.action = bpy.data.actions["DEMO_Cav_Sentado"]
try: mrig.animation_data.action_slot = mrig.animation_data.action.slots[0]
except Exception: pass
sc.frame_set(1); bpy.context.view_layer.update()
SENTADO = {pb.name: pb.matrix.copy() for pb in mrig.pose.bones}   # pose sentada avaliada (IK) -> fixada nos ossos
mrig.animation_data.action = None
for pb in mrig.pose.bones:
    for c in pb.constraints: c.mute = True
def _prof(pb): return 0 if not pb.parent else 1 + _prof(pb.parent)
for pb in sorted(mrig.pose.bones, key=_prof):
    pb.matrix = SENTADO[pb.name]; bpy.context.view_layer.update()
for o in alvos_cav: o.hide_render = True
RO = set(["Pescoco1", "Pescoco2", "Cabeca", "Mandibula", "OrelhaE", "OrelhaD", "PalpebraE", "PalpebraD", "JubaE", "JubaD",
          "PeloNuca1", "PeloNuca2", "PeloJubaE1", "PeloJubaE2", "PeloJubaD1", "PeloJubaD2", "PeloBochechaE", "PeloBochechaD",
          "JubaPeito"] + [b.name for b in arm.data.bones if b.name.startswith("Cauda")])
def ler(act, f):
    """pose local de todos os ossos da acao no quadro f (1..n)"""
    d = {}
    for fc in act.fcurves if hasattr(act, "fcurves") and len(act.fcurves) else [c for l in act.layers for s in l.strips for cb in s.channelbags for c in cb.fcurves]:
        nm = fc.data_path.split('"')[1]; pr = fc.data_path.rsplit(".", 1)[1]
        d.setdefault(nm, {"rotation_quaternion": [1, 0, 0, 0], "location": [0, 0, 0]})[pr][fc.array_index] = fc.evaluate(f)
    return d
CACHE = {}
def pose_de(act, f):
    k = (act.name, f)
    if k not in CACHE: CACHE[k] = ler(act, f)
    return CACHE[k]
arm.animation_data_create(); arm.animation_data.action = None
def compor(base, fb, reac=None, fr=None):
    pb_ = pose_de(base, fb); pr_ = pose_de(reac, fr) if reac else {}
    for pb in arm.pose.bones:
        src = pr_ if (reac and pb.name in RO and pb.name in pr_) else pb_
        v = src.get(pb.name)
        if v: pb.rotation_quaternion = v["rotation_quaternion"]; pb.location = v["location"]
        else: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
    bpy.context.view_layer.update()
# cavaleiro preso ao Coluna2 no ponto do assento (como m4_montado.py)
BL = arm.data.bones["Coluna2"].matrix_local
def osso(): return arm.matrix_world @ arm.pose.bones["Coluna2"].matrix @ BL.inverted()
compor(REP, 1); sc.frame_set(1); REL = osso().inverted() @ mrig.matrix_world
_hip = next((pb for pb in mrig.pose.bones if "LowerTorso" in pb.name or "Hip" in pb.name), mrig.pose.bones[0])
QUADRIL = mrig.matrix_world @ _hip.head                 # pivo do balanco = quadril do cavaleiro sentado 
HIP_LOCAL = mrig.matrix_world.inverted() @ QUADRIL
print("PIVO_CAV", _hip.name, tuple(round(x, 2) for x in QUADRIL))
def curva_cav(t):
    """balanco PROPOSTO do cavaleiro (cliente): atraso 0,03; pico 0,12; rebote -30% em 0,28; zero em 0,50"""
    ks = [(0.0, 0.0), (0.03, 0.0), (0.12, 1.0), (0.28, -0.3), (0.50, 0.0)]
    if t <= 0 or t >= 0.5: return 0.0
    for (t0, a), (t1, b) in zip(ks, ks[1:]):
        if t0 <= t <= t1:
            s = (t - t0) / (t1 - t0); s = s * s * (3 - 2 * s); return a + (b - a) * s
    return 0.0
CAV = {"ReacaoFrente": ("X", -8.0), "ReacaoE": ("Y", -9.0), "ReacaoD": ("Y", 9.0)}   # graus no pico (recua / tomba para longe do golpe)
def cavaleiro(montado, reac, tr):
    for o in (sela, man): o.hide_render = not montado
    if not montado: return
    M = osso() @ REL
    if reac and tr is not None:
        eixo, g = CAV[reac.name.replace("Lobo_", "")]; a = math.radians(g * curva_cav(tr))
        piv = M @ HIP_LOCAL
        R = Matrix.Translation(piv) @ Matrix.Rotation(a, 4, eixo) @ Matrix.Translation(-piv)
        M = R @ M
    mrig.matrix_world = M
# seta do golpe (esfera vermelha do lado de onde veio)
bpy.ops.mesh.primitive_uv_sphere_add(radius=0.45, location=(0, 0, -50)); seta = bpy.context.active_object; seta.name = "TESTE_Golpe"
mat = bpy.data.materials.new("TESTE_Golpe_mat"); mat.diffuse_color = (0.95, 0.1, 0.05, 1); seta.data.materials.append(mat)
mat.use_nodes = True; _bs = mat.node_tree.nodes.get("Principled BSDF")
if _bs:
    _bs.inputs["Base Color"].default_value = (0.95, 0.08, 0.03, 1)
    for _n in ("Emission Color", "Emission"):
        if _n in _bs.inputs: _bs.inputs[_n].default_value = (0.95, 0.08, 0.03, 1)
    if "Emission Strength" in _bs.inputs: _bs.inputs["Emission Strength"].default_value = 2.0
ORIG = {"ReacaoFrente": V((0, -8.2, 7.4)), "ReacaoE": V((3.4, -5.0, 7.4)), "ReacaoD": V((-3.4, -5.0, 7.4))}
sc.render.engine = "BLENDER_EEVEE"; sc.eevee.taa_render_samples = 8          # como os videos aprovados (video_clipes.py)
sc.render.resolution_x, sc.render.resolution_y = RX, int(RX * 0.62)
cam = bpy.data.objects.new("CamR", bpy.data.cameras.new("CamR")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 40
alvo = V((0, -1.0, 4.6))
VIS = {"frente": V((0, -21, 3.0)), "ladoE": V((21, -2, 3.0)), "tres_quartosD": V((-14, -15, 6.0))}
# roteiro: (nome, base, reacao, montado); 45 quadros cada, reacao comeca no quadro 13 (0,40 s)
ROT = [("parado_frente", REP, "ReacaoFrente", False), ("parado_E", REP, "ReacaoE", False), ("parado_D", REP, "ReacaoD", False),
       ("trote_E", TRO, "ReacaoE", False), ("trote_frente", TRO, "ReacaoFrente", False),
       ("montado_E", REP, "ReacaoE", True), ("montado_D", REP, "ReacaoD", True), ("montado_frente", REP, "ReacaoFrente", True),
       ("montado_trote_D", TRO, "ReacaoD", True)]
I0, NQ = 13, 45
SO = A[2].split(",") if len(A) > 2 else None   # teste rapido: so estes roteiros, quadros 12/15/19
if SO: ROT = [r for r in ROT if r[0] in SO]
nb = {REP.name: int(REP.frame_range[1]), TRO.name: int(TRO.frame_range[1])}
PES = ("MaoE", "MaoD", "MetatarsoE", "MetatarsoD")
rel = {}
for nome, base, rn, mont in ROT:
    reac = bpy.data.actions["Lobo_" + rn]; nr = int(reac.frame_range[1])
    desl = 0.0; cab = 0.0; d_cab = None
    for q in ([12, 15, 19] if SO else range(NQ)):
        fb = 1 + (q % (nb[base.name] - (0 if base == REP else 1)))
        fr = q - I0 + 1 if 0 <= q - I0 < nr else None
        compor(base, fb)
        ref = {k: arm.pose.bones[k].tail.copy() for k in PES}; c0 = arm.pose.bones["Cabeca"].head.copy()
        compor(base, fb, reac if fr else None, fr)
        desl = max(desl, max((arm.pose.bones[k].tail - ref[k]).length for k in PES))
        dc = arm.pose.bones["Cabeca"].head - c0
        if dc.length > cab: cab = dc.length; d_cab = dc
        tr = (q - I0) / FPS if fr else None
        cavaleiro(mont, reac if fr else None, tr)
        seta.location = ORIG[rn] if (fr is not None and fr <= 4) else V((0, 0, -50))
        sc.frame_set(1)
        compor(base, fb, reac if fr else None, fr); cavaleiro(mont, reac if fr else None, tr)
        for vis, pos in VIS.items():
            cam.location = alvo + pos; cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler()
            sc.render.filepath = os.path.join(OUT, vis, "%s_%03d.png" % (nome, q)); bpy.ops.render.render(write_still=True)
    rel[nome] = {"deslize_patas_max": round(desl, 5), "cabeca_desloc_max": round(cab, 3),
                 "cabeca_vetor": [round(x, 3) for x in d_cab] if d_cab else None}
    print("REACAO", nome, json.dumps(rel[nome]), flush=True)
json.dump(rel, open(os.path.join(OUT, "medidas.json"), "w"), indent=1)
print("RENDER_OK")
