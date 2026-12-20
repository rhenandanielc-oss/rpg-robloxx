"""Idades do Lobo Ancestral (20/12/2026, lote "Finalizar o Lobo Ancestral") [PROVISORIO ate o usuario ver].
Oficial: 5 modelos (Bebe/Filhote, Jovem, Pre-adulto, Adulto, Anciao). Metodo do Lobo Artico (exportar_idades_v1.py, aprovado la):
escala por osso assada no repouso, MESMOS ossos, pesos e UV (os clipes e as pelagens do Adulto servem em todas as idades).
Pernas com o comprimento do Adulto no modelo normalizado (licao r3 do Artico: perna diferente afunda/flutua nos clipes);
o tamanho da idade e Model:ScaleTo no jogo. Nada do Adulto e alterado.
Uso: blender -b rig18/Lobo_Ancestral_Anim_v31.blend --factory-startup -P idades/idades_lobo.py -- <Idade> [render]"""
import bpy, bmesh, sys, os, json, math
from mathutils import Vector as V
a = sys.argv[sys.argv.index("--") + 1:]; IDADE = a[0]; REND = "render" in a
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.dirname(AQUI); OUT = os.path.join(AQUI, "export_r3"); sys.path.insert(0, AQUI); import pelo_idades; os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene
ARM = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
LOBO = [o for o in bpy.data.objects if o.type == "MESH" and o.find_armature() == ARM and "LOW" in o.name][0]
def prop(cab=1, foc=1, orelha=1, pata=1, cauda=1, corpo=1, corpo_y=1, pesc=1, pesc_y=1, juba=1, perna_xz=1, perna=1, cauda_xz=None, coxa=1, frente=None):
    s = {"Cabeca": (cab, cab * foc, cab), "Mandibula": (cab, cab * foc, cab)}
    for n in ("PeloBochechaE", "PeloBochechaD", "PalpebraE", "PalpebraD"): s[n] = (cab, cab * foc if "Palp" in n else cab, cab)
    for n in ("OrelhaE", "OrelhaD"): s[n] = orelha if isinstance(orelha, tuple) else (orelha,) * 3
    for i in range(1, 8): s["Cauda%d" % i] = (cauda_xz or cauda ** 0.5, cauda, cauda_xz or cauda ** 0.5)
    for n in ("Coluna1", "Coluna2", "Peito", "PeloBarriga", "PeloDorso1", "PeloDorso2", "PeloPeito1", "PeloPeito2", "JubaPeito"): s[n] = (corpo, corpo_y, corpo)
    s["Pelve"] = (corpo, 1, corpo)
    for n in ("Pescoco1", "Pescoco2"): s[n] = (pesc, pesc_y, pesc)
    for n in ("JubaE", "JubaD", "PeloJubaD1", "PeloJubaD2", "PeloJubaE1", "PeloJubaE2", "PeloNuca1", "PeloNuca2"): s[n] = (juba,) * 3
    for l in "ED":
        for n in ("Braco", "Antebraco", "Canela", "Metatarso"): s[n + l] = (perna_xz, perna, perna_xz)
        s["Coxa" + l] = (coxa, perna, coxa)
        for n in ("Mao", "Dedos", "Pe", "Carpo"): s[n + l] = (pata, perna, pata)
    if frente:                                                    # Filhote: perna da frente fina ate o punho, pata so um pouco maior que ela
        for l in "ED":
            for n, e in (("Braco", frente * 1.12), ("Antebraco", frente), ("Carpo", frente), ("Mao", pata * 0.86), ("Dedos", pata * 0.92)): s[n + l] = (e, perna, e)
    if cab > 1.3: s["PeloBochechaE"] = s["PeloBochechaD"] = (cab * 0.72,) * 3      # bochecha do filhote sem pontas
    return s
IDADES = {
    "Filhote":   prop(cab=1.34, foc=1.0, orelha=(1.42, 1.10, 1.30), pata=1.17, cauda=0.48, cauda_xz=0.62, corpo=1.16, corpo_y=0.82, pesc=1.02, pesc_y=0.70, juba=0.62, perna_xz=0.87, perna=1.0, coxa=0.90, frente=0.77),
    "Jovem":     prop(cab=1.16, foc=0.92, orelha=1.24, pata=1.18, cauda=0.80, cauda_xz=0.66, corpo=0.84, corpo_y=0.94, pesc=0.93, pesc_y=0.94, juba=0.82, perna_xz=0.97),
    "PreAdulto": prop(cab=1.05, foc=0.98, orelha=1.06, pata=1.05, cauda=0.93, cauda_xz=0.84, corpo=0.93, corpo_y=0.98, pesc=0.96, juba=0.92),
    "Adulto":    {},
    "Anciao":    prop(cab=1.02, foc=1.0, orelha=0.94, pata=1.04, cauda=1.06, cauda_xz=1.22, corpo=1.05, pesc=1.17, juba=1.38, perna_xz=1.06),
}
ESCALA = {"Filhote": 0.40, "Jovem": 0.65, "PreAdulto": 0.85, "Adulto": 1.0, "Anciao": 1.10}
ESC = IDADES[IDADE]
if ARM.animation_data: ARM.animation_data.action = None
for pb in ARM.pose.bones:
    for c in list(pb.constraints): pb.constraints.remove(c)
    pb.matrix_basis.identity()
for o in list(bpy.data.objects):
    if o not in (ARM, LOBO): bpy.data.objects.remove(o)
obs = [LOBO]
if IDADE == "Anciao":                                            # sela leve: so Adulto e Anciao sao montaveis (oficial)
    with bpy.data.libraries.load(os.path.join(RAIZ, "montaria", "export_sela_v28", "Lobo_Ancestral_Sela_Jogo_v28.blend"), link=False) as (src, dst):
        dst.objects = [n for n in src.objects if "Sela" in n and "Rig" not in n]
    for o in dst.objects:
        if o and o.type == "MESH":
            sc.collection.objects.link(o)
            for m in o.modifiers:
                if m.type == "ARMATURE": m.object = ARM
            o.parent = ARM; o.matrix_parent_inverse = ARM.matrix_world.inverted(); obs.append(o)
bpy.context.view_layer.update()
antes = [v.co.copy() for v in LOBO.data.vertices]
def patas_ids(): return {n: [v.index for v in LOBO.data.vertices if any(g.group == LOBO.vertex_groups[n].index and g.weight > 0.3 for g in v.groups)] for n in ("MaoE", "MaoD", "PeE", "PeD") if n in LOBO.vertex_groups}
PATAS = patas_ids()
def chao(ob):
    dg = bpy.context.evaluated_depsgraph_get(); ev = ob.evaluated_get(dg); me = ev.to_mesh()
    zs = [(ev.matrix_world @ v.co).z for v in me.vertices]; r = {"min": min(zs)}
    for n, ids in PATAS.items(): r[n] = min(zs[i] for i in ids) if ids else None
    ev.to_mesh_clear(); return r
C0 = chao(LOBO)
if ESC:
    bpy.context.view_layer.objects.active = ARM; bpy.ops.object.mode_set(mode="EDIT")
    for n in ("CoxaE", "CoxaD"): ARM.data.edit_bones[n].use_connect = False
    bpy.ops.object.mode_set(mode="OBJECT")
    for bo in ARM.data.bones: bo.inherit_scale = "NONE"
    for pb in ARM.pose.bones: pb.scale = ESC.get(pb.name, (1, 1, 1))
    bpy.context.view_layer.update()
    # r2: pelve/coluna em escala mudam a altura do quadril; desce/sobe as pernas de tras ate a mesma diferenca frente-tras do Adulto
    c = chao(LOBO); sobe = (c["PeE"] - c["MaoE"]) - (C0["PeE"] - C0["MaoE"])
    for n in ("CoxaE", "CoxaD"):
        pb = ARM.pose.bones[n]; Mx = pb.matrix.copy(); Mx.translation.z -= sobe; pb.matrix = Mx
    bpy.context.view_layer.update()
    dz = C0["min"] - chao(LOBO)["min"]; dg = bpy.context.evaluated_depsgraph_get()
    for o in obs:
        nova = bpy.data.meshes.new_from_object(o.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
        M = o.matrix_world.inverted() @ o.evaluated_get(dg).matrix_world
        for v in nova.vertices: v.co = M @ v.co; v.co.z += dz
        nova.name = o.data.name + "_" + IDADE; o.data = nova
    bpy.context.view_layer.objects.active = ARM
    for x in sc.objects: x.select_set(False)
    ARM.select_set(True); bpy.ops.object.mode_set(mode="POSE"); bpy.ops.pose.armature_apply(selected=False); bpy.ops.object.mode_set(mode="EDIT")
    for eb in ARM.data.edit_bones: eb.head.z += dz; eb.tail.z += dz
    bpy.ops.object.mode_set(mode="OBJECT")
    for bo in ARM.data.bones: bo.inherit_scale = "FULL"
    bpy.context.view_layer.update()
PL = pelo_idades.pelo(LOBO, IDADE); pelo_idades.rosto(LOBO, ARM, IDADE); pelo_idades.cor(LOBO, IDADE, OUT); OL = pelo_idades.olhos(LOBO, ARM, IDADE, OUT); obs[:0] = [OL] if OL else []               # r3: mais/menos pelo e cor por idade
PATAS = patas_ids()
C1 = chao(LOBO)
# osso sem peso some no import: 1 triangulo degenerado por osso sem peso
usados = set()
for o in obs:
    gn = {g.index: g.name for g in o.vertex_groups}
    for v in o.data.vertices:
        for e in v.groups:
            if e.weight > 0.001: usados.add(gn[e.group])
alvo = obs[-1] if len(obs) > 1 else LOBO; garant = [b.name for b in ARM.data.bones if b.name not in usados]
me = alvo.data; bm = bmesh.new(); bm.from_mesh(me); base = len(bm.verts); inv = alvo.matrix_world.inverted() @ ARM.matrix_world
for n in garant:
    c = inv @ (ARM.data.bones["Pelve"].head_local if n == "Raiz" else ARM.data.bones[n].head_local); bm.faces.new([bm.verts.new(c) for _ in range(3)])
bm.to_mesh(me); bm.free()
for i, n in enumerate(garant): (alvo.vertex_groups.get(n) or alvo.vertex_groups.new(name=n)).add(list(range(base + 3 * i, base + 3 * i + 3)), 1.0, "REPLACE")
tris = {o.name: sum(len(p.vertices) - 2 for p in o.data.polygons) for o in obs}; assert all(t <= 20000 for t in tris.values()), tris
rel = {"idade": IDADE, "escala_jogo": ESCALA[IDADE], "tris": tris, "pelo": PL, "ossos": len(ARM.data.bones), "garantidos": garant, "chao_antes": C0, "chao_depois": C1,
       "repouso": {b.name: [round(x, 5) for x in b.head_local] for b in ARM.data.bones}}
if IDADE != "Adulto" and "glb" in a:
    for o in sc.objects: o.select_set(False)
    for o in [ARM] + obs: o.hide_viewport = False; o.hide_set(False); o.select_set(True)
    bpy.context.view_layer.objects.active = ARM; glb = os.path.join(OUT, "Lobo_Ancestral_%s.glb" % IDADE)
    bpy.ops.export_scene.gltf(filepath=glb, use_selection=True, export_format="GLB", export_yup=True, export_apply=False, export_animations=False,
                              export_def_bones=False, export_skins=True, export_image_format="AUTO", export_tangents=True, export_reset_pose_bones=True)
    rel["MB"] = round(os.path.getsize(glb) / 1e6, 2)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "Lobo_Ancestral_%s.blend" % IDADE), copy=True)
json.dump(rel, open(os.path.join(OUT, "idade_%s.json" % IDADE), "w"), indent=0)
if REND:
    RV = os.path.join(RAIZ, "review", "idades_r3"); os.makedirs(RV, exist_ok=True)
    sc.render.engine = "BLENDER_EEVEE"; sc.render.resolution_x, sc.render.resolution_y = 560, 420; sc.view_settings.view_transform = "Standard"
    w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.5, 0.56, 0.62, 1)
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, C1["min"])); ch = bpy.context.object
    mc = bpy.data.materials.new("Ch"); mc.use_nodes = True; mc.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.22, 0.3, 0.16, 1); ch.data.materials.append(mc)
    s = bpy.data.objects.new("S", bpy.data.lights.new("S", "SUN")); s.data.energy = 3; s.rotation_euler = (math.radians(48), 0, math.radians(35)); sc.collection.objects.link(s)
    cd = bpy.data.cameras.new("C"); cam = bpy.data.objects.new("C", cd); sc.collection.objects.link(cam); sc.camera = cam
    def foto(p, t, n, l=50):
        cam.location = p; cam.rotation_euler = (V(t) - V(p)).to_track_quat("-Z", "Y").to_euler(); cd.lens = l; sc.render.filepath = os.path.join(RV, "%s_%s.png" % (IDADE, n)); bpy.ops.render.render(write_still=True)
    foto((24, -1, 5), (0, -0.6, 4), "perfil"); foto((11, -19, 7), (0, -1, 4), "34"); foto((5.5, -13, 8.2), (0, -5, 6.6), "rosto", 60)
    ARM.scale = (ESCALA[IDADE],) * 3; bpy.context.view_layer.update(); ch.location.z = C1["min"] * ESCALA[IDADE]; foto((24, -1, 5), (0, -0.6, 4), "fila")
print("IDADE_OK", IDADE, json.dumps({k: rel[k] for k in rel if k != "repouso"}))
