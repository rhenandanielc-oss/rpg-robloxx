import bpy,sys,os
B=os.getcwd()
for ID in("Adulto","Jovem","Filhote"):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=B+"/export/envio/Leao_%s.glb"%ID,bone_heuristic="BLENDER"); arm=next(o for o in bpy.data.objects if o.type=="ARMATURE")
    print("OS",ID,{b:tuple(round(x,1) for x in arm.matrix_world@arm.data.bones[b].head_local) for b in("Quadril","Coluna1","Coluna2","Peito","Pescoco1","Pescoco2","Cabeca","Escapula_DD","Umero_DD","Radio_DD","Mao_DD","Dedos_DD","Femur_TD","Tibia_TD","Metatarso_TD","Dedos_TD","Cauda1") if b in arm.data.bones}); print([b.name for b in arm.data.bones][:63]) if ID=="Adulto" else 0
