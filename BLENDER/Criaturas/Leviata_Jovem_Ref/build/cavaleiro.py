"""boneco de 5,2 studs sentado na sela (pernas abertas para os estribos)"""
import bpy, math; from mathutils import Matrix as M
AS=(0,-9.35,10.35)
def poe(rg,mat,assento=None):
    ax,y,z=assento or AS; L=[]
    def cx(c,t,rx=0,ry=0,rz=0):
        bpy.ops.mesh.primitive_cube_add(size=1,location=c,rotation=(math.radians(rx),math.radians(ry),math.radians(rz))); o=bpy.context.object; o.scale=t; o.data.materials.append(mat); L.append(o)
    cx((0,y+.05,z+1.02),(2.0,.95,2.0),-4); cx((0,y-.02,z+2.65),(1.15,1.1,1.15))
    for l in(1,-1): cx((l*1.02,y-.85,z+.02),(.88,1.9,.86),12,0,l*22); cx((l*1.62,y-1.72,z-.85),(.80,.85,1.5),8,l*-14); cx((l*1.25,y-.85,z+1.35),(.62,1.9,.62),24)
    for o in L:
        b=o.modifiers.new('b','BEVEL'); b.width=.12; b.segments=3; mw=M.Translation(o.location)@o.rotation_euler.to_matrix().to_4x4()@M.Diagonal((*o.scale,1)); o.parent=rg; o.parent_type='BONE'; o.parent_bone='Corpo'; bpy.context.view_layer.update(); o.matrix_world=mw
    return L
