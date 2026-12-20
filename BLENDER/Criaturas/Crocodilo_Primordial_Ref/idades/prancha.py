import sys
from PIL import Image, ImageDraw, ImageFont
R = sys.argv[1]; V = ["Filhote", "Jovem", "PreAdulto", "Adulto", "Anciao"]; T = sys.argv[3:] or ["perfil", "34", "rosto"]; w, h = 600, 333
im = Image.new("RGB", (w * len(T), h * 5)); f = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 26)
for j, n in enumerate(V):
    for i, t in enumerate(T): im.paste(Image.open(f"{R}/{n}_{t}.png").convert("RGB").resize((w, h)), (i * w, j * h))
    ImageDraw.Draw(im).text((12, j * h + 8), n, font=f, fill="white", stroke_width=2, stroke_fill="black")
im.save(sys.argv[2], quality=90)
