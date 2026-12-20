#!/bin/bash
# cena.sh NOME SEGUNDOS : captura a janela do Studio (hwnd 854150) por N segundos
D="$PWD/review/${LOTE:-idades_2012}/video/$1"; rm -rf "$D"; mkdir -p "$D"; (sleep $2; touch "$D/PARAR") &
python studio/video/capturar_um.py 854150 "$(cygpath -w "$D")" 20 588,441,1140,721; wait
ls "$D" | wc -l
python - "$D" <<'P'
import sys,glob
from PIL import Image
f=sorted(glob.glob(sys.argv[1]+"/f*.jpg")); n=12; s=[Image.open(f[int(i*(len(f)-1)/(n-1))]).resize((368,187)) for i in range(n)]
o=Image.new("RGB",(368*4,187*3)); [o.paste(m,(368*(i%4),187*(i//4))) for i,m in enumerate(s)]; o.save(sys.argv[1]+"_folha.jpg",quality=85)
P
