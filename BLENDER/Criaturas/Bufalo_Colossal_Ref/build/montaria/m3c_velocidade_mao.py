"""M3c: continuidade das maos/pes do cavaleiro de teste (so leitura): velocidade e aceleracao por quadro (stud/quadro) das
pontas das maos e dos pes num intervalo. Uso: blender -b <cena.blend> -P m3c_velocidade_mao.py -- <clipe> <q0> <q1>"""
import bpy, sys
import numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; CL = A[0]; Q0, Q1 = int(A[1]), int(A[2]); sc = bpy.context.scene
ra = bpy.data.objects["TESTE_Manequim_R15aprox_Rig"]; ra.animation_data.action = bpy.data.actions["DEMO_Cav_" + CL]
P = {k: [] for k in ("LeftHand", "RightHand", "LeftFoot", "RightFoot")}
for f in range(Q0, Q1 + 1):
    sc.frame_set(f); bpy.context.view_layer.update()
    for k in P: P[k].append(list(ra.matrix_world @ ra.pose.bones[k].tail))
for k, v in P.items():
    v = np.array(v); vel = np.linalg.norm(np.diff(v, axis=0), axis=1); ac = np.linalg.norm(np.diff(v, 2, axis=0), axis=1)
    print("VEL", CL, k, "vel_max", round(float(vel.max()), 3), "q", Q0 + int(vel.argmax()), "acel_max", round(float(ac.max()), 3), "q", Q0 + 1 + int(ac.argmax()))
