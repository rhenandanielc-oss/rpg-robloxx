"""pinta cada vertice pela mistura das cores dos ossos (confere pesos). blender -b -P build/cores.py -- nomes -> review/q/c_nome{0,1,2}.png"""
import bpy,sys,os,colorsys,math
from mathutils import Vector as V
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..'))
for n in sys.argv[sys.argv.index('--')+1:]:
    bpy.ops.wm.open_mainfile(filepath=f'{R}/rig/{n}.blend'); s=bpy.context.scene; C=bpy.data.objects['Corpo']; me=C.data; g=[x.name for x in C.vertex_groups]; cor=[colorsys.hsv_to_rgb((i*.381966)%1,.75+.25*(i%2),.45+.55*((i*7)%5)/4) for i in range(len(g))]
    a=me.color_attributes.new('pz','FLOAT_COLOR','POINT')
    for v in me.vertices:
        c=[0,0,0]
        for x in v.groups:
            for k in range(3): c[k]+=cor[x.group][k]*x.weight
        a.data[v.index].color=(*c,1)
    m=bpy.data.materials.new('pz'); m.use_nodes=True; nt=m.node_tree; e=nt.nodes['Principled BSDF']; at=nt.nodes.new('ShaderNodeVertexColor'); at.layer_name='pz'; nt.links.new(at.outputs['Color'],e.inputs['Base Color']); e.inputs['Roughness'].default_value=1; me.materials.clear(); me.materials.append(m); [setattr(p,'material_index',0) for p in me.polygons]
    bb=[v.co for v in me.vertices]; mn=V([min(b[i] for b in bb) for i in range(3)]); mx=V([max(b[i] for b in bb) for i in range(3)]); c=(mn+mx)/2; T=max(mx-mn)*1.05; s.render.engine='BLENDER_EEVEE'; s.view_settings.view_transform='Standard'; w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.8,.8,.82,1)
    cam=bpy.data.objects.new('C',bpy.data.cameras.new('C')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=T; s.render.resolution_x=s.render.resolution_y=640
    for i,d in enumerate(((0,0,-1),(1,-.6,-.15),(0,0,1))): d=V(d).normalized(); cam.location=c+d*T*3; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); s.render.filepath=f'{R}/review/q/c_{n}{i}.png'; bpy.ops.render.render(write_still=True)
