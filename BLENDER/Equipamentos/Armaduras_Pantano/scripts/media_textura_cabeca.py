import bpy
o=bpy.data.objects['crocodilo_capuz_E2_cabeca']
for m in o.data.materials:
    for n in m.node_tree.nodes:
        if n.type=='TEX_IMAGE' and n.image:
            im=n.image; px=list(im.pixels); w=4; N=len(px)//4
            s=[0,0,0]; c=0
            for i in range(0,N,37):
                if px[i*4+3]>0.5: s[0]+=px[i*4]; s[1]+=px[i*4+1]; s[2]+=px[i*4+2]; c+=1
            print('MED', im.name, im.colorspace_settings.name, [round(x/c,3) for x in s])
