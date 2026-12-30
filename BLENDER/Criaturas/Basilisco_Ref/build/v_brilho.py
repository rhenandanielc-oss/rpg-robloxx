import bpy,os,sys
B=os.getcwd(); a=sys.argv[sys.argv.index("--")+1:]; f=float(a[-1]); sys.argv=sys.argv[:sys.argv.index("--")+1]+a[:-1]
m=bpy.data.materials["M_Basilisco"]; t=m.node_tree; p=[n for n in t.nodes if n.type=="BSDF_PRINCIPLED"][0]; i=t.nodes.new("ShaderNodeTexImage"); i.image=bpy.data.images.load(B+"/export/tex/T_brilho_corpo.png"); i.image.colorspace_settings.name="Non-Color"
mu=t.nodes.new("ShaderNodeMix"); mu.data_type="RGBA"; mu.blend_type="MULTIPLY"; mu.inputs[0].default_value=1; mu.inputs[7].default_value=(.085,.27,.018,1); t.links.new(i.outputs[0],mu.inputs[6]); t.links.new(mu.outputs[2],p.inputs["Emission Color"]); p.inputs["Emission Strength"].default_value=f
o=bpy.data.materials["M_Olho"]; q=[n for n in o.node_tree.nodes if n.type=="BSDF_PRINCIPLED"][0]; l=q.inputs["Base Color"].links[0].from_socket; o.node_tree.links.new(l,q.inputs["Emission Color"]); q.inputs["Emission Strength"].default_value=f*1.4
for x in bpy.data.objects:
    if x.type=="LIGHT": x.data.energy*=.35
w=bpy.context.scene.world
if w and w.use_nodes: 
    for n in w.node_tree.nodes:
        if n.type=="BACKGROUND": n.inputs[1].default_value*=.35
exec(open(B+"/build/v_clipe.py",encoding="utf-8").read())
