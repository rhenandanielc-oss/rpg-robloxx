"""SO PARA COMPARACAO: vira a cabeca de volta para a pose da foto (inversa aproximada do 09) num arquivo temporario,
para comparar na camera Cam_Ref casada com a referencia. O modelo neutro nao muda.
Uso: blender -b <neutro.blend> -P 17_pose_ref.py -- <E1_cabeca.json> <saida_temp.blend>"""
import bpy, sys, json, math, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; J = json.load(open(A[0])); SAIDA = A[1]
PIV = np.array(J["pivo"], np.float32); yaw, rol, dx = -math.radians(J["yaw_graus"]), -math.radians(J["rolagem_graus"]), -J["dx"]
Y_INI, Y_FIM = J["Y_CAB"], J["Y_FIM"]
Rz = np.array([[math.cos(yaw), -math.sin(yaw), 0], [math.sin(yaw), math.cos(yaw), 0], [0, 0, 1]], np.float32)
Ry = np.array([[math.cos(rol), 0, math.sin(rol)], [0, 1, 0], [-math.sin(rol), 0, math.cos(rol)]], np.float32)
# inversa: desfaz o deslocamento e depois a rotacao
def virar(me):
  n = len(me.vertices); C = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
  P = C.copy(); P[:, 0] += dx; Q = (P - PIV) @ (Ry @ Rz).T + PIV
  t = np.clip((Y_FIM - C[:, 1]) / (Y_FIM - Y_INI), 0, 1); w = t * t * (3 - 2 * t)
  lat = np.sqrt(C[:, 0] ** 2 + (C[:, 2] - PIV[2]) ** 2); radial = np.clip((7.0 - lat) / 3.0, 0, 1); radial = radial * radial * (3 - 2 * radial)
  w = np.where(C[:, 1] < Y_INI, 1.0, w * radial).astype(np.float32)
  me.vertices.foreach_set("co", (C + (Q - C) * w[:, None]).ravel()); me.update()
for nome in ("Bufalo_Meshy", "Bufalo_HIGH_fonte", "Bufalo_Colossal", "Bufalo_Colossal_Rigidos"):
  if nome in bpy.data.objects: virar(bpy.data.objects[nome].data)
bpy.ops.wm.save_as_mainfile(filepath=SAIDA); print("POSE_REF_OK", SAIDA)
