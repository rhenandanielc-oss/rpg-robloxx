import bpy, json, glob, os, sys, random
D = sys.argv[sys.argv.index("--") + 1]
arm = bpy.data.objects["CR_Croc_Rig"]; pior = 0; n = 0; falta = []
for f in sorted(glob.glob(os.path.join(D, "Crocodilo_*.json"))):
    d = json.load(open(f)); act = bpy.data.actions.get("Croc_" + d["nome"].replace("Crocodilo_", ""))
    if not act: falta.append(d["nome"]); continue
    arm.animation_data.action = act
    for q in random.sample(range(d["quadros"]), min(4, d["quadros"])):
        bpy.context.scene.frame_set(q + 1)
        for o, s in d["ossos"].items():
            if o not in arm.pose.bones: continue
            pb = arm.pose.bones[o]; v = list(pb.rotation_quaternion) + list(pb.location); e = [s[q*7+3], s[q*7], s[q*7+1], s[q*7+2], s[q*7+4], s[q*7+5], s[q*7+6]]
            pior = max(pior, max(abs(a - b) for a, b in zip(v, e)))
    n += 1
open(D + "/../review/bramido_1112/conferencia_anim.txt", "w").write(str(("CONFERE", n, pior, falta, len(bpy.data.actions))))
print("CONFERE", n, "acoes; diferenca maxima", pior, "faltando", falta, "total acoes no arquivo", len(bpy.data.actions))
