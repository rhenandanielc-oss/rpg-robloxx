"""11/12 (lote Acertos pendentes): remonta CR_Crocodilo_Anim_P1.blend a partir dos JSON do jogo (clipes_P1/), uma acao
Croc_<clipe> por arquivo (matrix_basis: qx qy qz qw tx ty tz), sem rodar os geradores (garante = dados do jogo).
Uso: blender -b <copia do rig P1>.blend -P remontar_anim.py -- <dir clipes_P1> <saida.blend>"""
import bpy, sys, os, json, glob
A = sys.argv[sys.argv.index("--") + 1:]; D, OUT = A[0], A[1]
arm = bpy.data.objects["CR_Croc_Rig"]
if not arm.animation_data: arm.animation_data_create()
for pb in arm.pose.bones:
    pb.rotation_mode = "QUATERNION"
    for c in pb.constraints: c.mute = True
n = 0
for f in sorted(glob.glob(os.path.join(D, "Crocodilo_*.json"))):
    d = json.load(open(f, encoding="utf-8")); nome = d["nome"].replace("Crocodilo_", ""); Q = d["quadros"]
    act = bpy.data.actions.get("Croc_" + nome) or bpy.data.actions.new("Croc_" + nome)
    arm.animation_data.action = act
    for o, s in d["ossos"].items():
        if o not in arm.pose.bones: continue
        for path, idxs in (("rotation_quaternion", (3, 0, 1, 2)), ("location", (4, 5, 6))):
            for i, k in enumerate(idxs):
                fc = act.fcurve_ensure_for_datablock(arm, 'pose.bones["%s"].%s' % (o, path), index=i)
                fc.keyframe_points.clear(); fc.keyframe_points.add(Q)
                co = []
                for q in range(Q): co += [q + 1, s[q * 7 + k]]
                fc.keyframe_points.foreach_set("co", co); fc.update()
    act["fps"] = d["fps"]; act["loop"] = bool(d["loop"]); act.use_fake_user = True; n += 1
arm.animation_data.action = None
for pb in arm.pose.bones:
    for c in pb.constraints: c.mute = False
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(OUT))
print("REMONTADO", n, "acoes")
