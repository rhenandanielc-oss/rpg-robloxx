"""02/12: exporta os 14 icones de gerar_icones.py como PNG 128x128 (branco, alfa = mascara) para envio como imagens.
Nao regrava o IconesCrocodilo.luau (executa so as funcoes de desenho)."""
import os
from PIL import Image
AQUI = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(AQUI, "gerar_icones.py"), encoding="utf-8").read()
ns = {"__file__": os.path.join(AQUI, "gerar_icones.py")}
exec(src[:src.index("def rle(")], ns)
out = os.path.join(AQUI, "png_icones")
for nome, f in ns["ICONES"].items():
    m = f().resize((ns["OUT"], ns["OUT"]), Image.LANCZOS)
    branco = Image.new("L", m.size, 255)
    Image.merge("RGBA", (branco, branco, branco, m)).save(os.path.join(out, "croc_icone_%s.png" % nome), optimize=True)
print(sorted(os.listdir(out)))
