from PIL import Image; import sys
P=sys.argv[1]; I=["Filhote","Jovem","PreAdulto","Adulto","Anciao"]; V=["perfil","34","rosto","fila"]
s=Image.new("RGB",(5*400,4*300))
for i,n in enumerate(I):
    for j,v in enumerate(V): s.paste(Image.open(f"{P}/{n}_{v}.png").convert("RGB").resize((400,300)),(i*400,j*300))
s.save(f"{P}/{sys.argv[2]}",quality=90)
