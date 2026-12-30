import bpy,os,sys
B=os.getcwd(); a=sys.argv[sys.argv.index("--")+1:]; f=float(a[-1]); esc=float(a[-2]); sys.argv=sys.argv[:sys.argv.index("--")+1]+a[:-2]
def im(p,nc=False): i=bpy.data.images.load(B+"/export/tex/"+p); i.colorspace_settings.name="Non-Color" if nc else "sRGB"; return i
for m in bpy.data.materials:
    if not m.use_nodes: continue
    t=m.node_tree; ps=[n for n in t.nodes if n.type=="BSDF_PRINCIPLED"]
    if not ps: continue
    p=ps[0]; L=p.inputs["Base Color"].links; nm=m.name; print("MAT",nm,[n.image.name for n in t.nodes if n.type=="TEX_IMAGE" and n.image])
    if nm=="M_Basilisco":
        L[0].from_node.image=im("T_lend_cor.png") if L[0].from_node.type=="TEX_IMAGE" else None
        i=t.nodes.new("ShaderNodeTexImage"); i.image=im("T_lend_brilho.png",True); mu=t.nodes.new("ShaderNodeMix"); mu.data_type="RGBA"; mu.blend_type="MULTIPLY"; mu.inputs[0].default_value=1; mu.inputs[7].default_value=(.30,.85,.05,1); t.links.new(i.outputs[0],mu.inputs[6]); t.links.new(mu.outputs[2],p.inputs["Emission Color"]); p.inputs["Emission Strength"].default_value=f
    elif nm=="M_Olho":
        p.inputs["Emission Color"].default_value=(.55,1,.08,1); 
        s=L[0].from_socket; hs=t.nodes.new("ShaderNodeHueSaturation"); hs.inputs["Hue"].default_value=.62; hs.inputs["Saturation"].default_value=1.2; t.links.new(s,hs.inputs["Color"]); t.links.new(hs.outputs[0],p.inputs["Base Color"]); t.links.new(hs.outputs[0],p.inputs["Emission Color"]); p.inputs["Emission Strength"].default_value=f*2
    elif "usgo" in nm and L:
        s=L[0].from_socket; mu=t.nodes.new("ShaderNodeMix"); mu.data_type="RGBA"; mu.blend_type="MULTIPLY"; mu.inputs[0].default_value=1; mu.inputs[7].default_value=(.16,.42,.20,1); t.links.new(s,mu.inputs[6]); t.links.new(mu.outputs[2],p.inputs["Base Color"])
for x in bpy.data.objects:
    if x.type=="LIGHT": x.data.energy*=esc
w=bpy.context.scene.world
if w and w.use_nodes:
    for n in w.node_tree.nodes:
        if n.type=="BACKGROUND": n.inputs[1].default_value*=esc
exec(open(B+"/build/v_clipe.py",encoding="utf-8").read())
