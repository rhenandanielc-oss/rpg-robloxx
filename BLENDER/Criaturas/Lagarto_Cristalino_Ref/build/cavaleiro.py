"""boneco de 5,2 studs sentado na sela, pernas abertas, preso no osso Coluna1; poe(rg) devolve [sela]+pecas"""
import bpy, math, os; from mathutils import Matrix as M, Vector as V
SEAT=(0,-.50,None)
def poe(rg,arma='Coluna1'):
    sc=bpy.context.scene; r=[]
    if 'Lagarto_Sela' not in bpy.data.objects:
        with bpy.data.libraries.load(os.path.abspath('sela/Lagarto_Sela.blend')) as (x,y): y.objects=['Lagarto_Sela']
        s=bpy.data.objects['Lagarto_Sela']; sc.collection.objects.link(s); s.modifiers.new('R','ARMATURE').object=rg
    s=bpy.data.objects['Lagarto_Sela']; r.append(s); z=max(v.co.z for v in s.data.vertices if abs(v.co.x)<.5 and abs(v.co.y+.5)<.35); y=-.45; print('ASSENTO',z)
    mc=bpy.data.materials.new('cav'); mc.use_nodes=True; mc.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.10,.22,.42,1); mp=bpy.data.materials.new('pel'); mp.use_nodes=True; mp.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.62,.42,.30,1)
    def cx(c,t,rot=(0,0,0),m=mc):
        bpy.ops.mesh.primitive_cube_add(size=1,location=c,rotation=[math.radians(q) for q in rot]); o=bpy.context.object; o.scale=t; o.data.materials.append(m); b=o.modifiers.new('b','BEVEL'); b.width=.10; b.segments=3; r.append(o); mw=M.Translation(o.location)@o.rotation_euler.to_matrix().to_4x4()@M.Diagonal((*o.scale,1)); o.parent=rg; o.parent_type='BONE'; o.parent_bone=arma; bpy.context.view_layer.update(); o.matrix_world=mw
    cx((0,y,z+1.0),(1.7,.85,1.95)); cx((0,y-.05,z+2.55),(1.0,1.0,1.1),m=mp)          # tronco e cabeca: 5,2 em pe = 2 pernas + 2 tronco + 1,2 cabeca
    for l in(1,-1):
        a=V((l*.55,y-.05,z+.10)); k=V((l*1.72,y-1.25,z-.35)); f=V((l*2.35,y-1.35,z-1.85)); 
        for p,q,t in((a,k,.72),(k,f,.62)): d=q-p; e=d.to_track_quat('Z','Y').to_euler(); cx((p+q)/2,(t,t,d.length+.25),[math.degrees(x) for x in e])
        cx((l*2.42,y-1.55,z-2.0),(.55,.95,.35))
        o_=V((l*1.05,y-.05,z+1.65)); h=V((l*.62,y-1.35,z+.62)); d=h-o_; cx((o_+h)/2,(.5,.5,d.length+.2),[math.degrees(x) for x in d.to_track_quat('Z','Y').to_euler()],mp)
    return r
