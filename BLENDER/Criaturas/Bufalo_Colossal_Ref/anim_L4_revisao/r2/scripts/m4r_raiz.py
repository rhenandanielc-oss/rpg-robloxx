"""L4 revisao: continuidade da raiz e da cabeca num clipe (so leitura): posicao por quadro, velocidade e aceleracao (stud/quadro).
Uso: blender -b <clipes.blend> -P m4r_raiz.py -- <clipe>"""
import bpy, sys
import numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; arm.animation_data_create()
act = bpy.data.actions["Bufalo_" + A[0]]; arm.animation_data.action = act; P = {"Raiz": [], "Pelve_cab": [], "Cabeca_ponta": []}
for f in range(int(act.frame_range[0]), int(act.frame_range[1]) + 1):
    sc.frame_set(f); W = arm.matrix_world; B = arm.pose.bones
    P["Raiz"].append(list(W @ B["Raiz"].head)); P["Pelve_cab"].append(list(W @ B["Pelve"].head)); P["Cabeca_ponta"].append(list(W @ B["Cabeca"].tail))
for k, v in P.items():
    v = np.array(v); vel = np.linalg.norm(np.diff(v, axis=0), axis=1); ac = np.linalg.norm(np.diff(v, 2, axis=0), axis=1)
    print("RAIZ", A[0], k, "vel_max", round(float(vel.max()), 3), "q", int(vel.argmax()), "acel_max", round(float(ac.max()), 3), "q", int(ac.argmax()) + 1, "acel_p99", round(float(np.percentile(ac, 99)), 3))
