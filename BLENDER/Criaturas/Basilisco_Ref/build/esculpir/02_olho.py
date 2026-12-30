# olho separado (esfera) encaixado na orbita + palpebras esculpidas em volta
def olho():
    w,a,r=ctx(); o=bpy.data.objects["Basilisco_Cabeca"]
    dg=bpy.context.evaluated_depsgraph_get(); x,_,z=p(487,210)
    ok,loc,_n,_i=o.ray_cast(V((x,-4,z)),V((0,1,0))); R=0.2
    for n in ("Olho_E","Olho_D"):
        v=bpy.data.objects.get(n)
        if v: bpy.data.objects.remove(v)
    import bmesh
    for n,s in (("Olho_E",1),("Olho_D",-1)):
        me=bpy.data.meshes.new(n); bm=bmesh.new(); bmesh.ops.create_uvsphere(bm,u_segments=48,v_segments=32,radius=R); bm.to_mesh(me); bm.free()
        for f in me.polygons: f.use_smooth=True
        e=bpy.data.objects.new(n,me); e.location=(x,(loc.y+R*0.52)*s,z); bpy.context.scene.collection.objects.link(e)
faz(olho); faz(None)
vista("FRONT", zoom=2.4, centro=p(480,215,0))
# palpebra de cima pesada (desce sobre o olho), de baixo em bolsa
pincel("argila", 90, 0.5)
for i in range(4): traco([p(446,206),p(465,186),p(492,180),p(520,186),p(540,204)])
for i in range(3): traco([p(448,226),p(468,242),p(494,248),p(520,241),p(540,226)])
pincel("vinco", 60, 0.45, True)
traco([p(425,206),p(452,172),p(495,160),p(540,174),p(566,212)])
traco([p(430,240),p(460,268),p(498,278),p(536,266),p(562,238)])
pincel("alisar", 80, 0.35)
traco([p(446,204),p(465,184),p(492,178),p(520,184),p(540,202)]); traco([p(448,228),p(468,244),p(494,250),p(520,243),p(540,228)])
foto("b2_olho.png")
vista("FRONT", zoom=5.2, centro=(-0.1,0,-0.1)); foto("b2.png")
vista(giro=(78,0,-42), zoom=5.2, centro=(-0.3,0,-0.1)); foto("b2_34.png")
vista(giro=(84,0,-90), zoom=3.6, centro=(0,0,-0.1)); foto("b2_frente.png")
vista(giro=(0,0,0), zoom=5.2, centro=(-0.1,0,0)); foto("b2_topo.png")
