# ve a idade ainda no .blend: blender -b Leao_Solar_Ref_E5_rig.blend -P build/k_ver_idade.py -- <ID> <prefixo> <vistas> [largura] [cor.png]
import sys,os
_arg=sys.argv[sys.argv.index("--")+1:]; sys.argv=["x","--",_arg[0],"-"]; exec(open("build/k2_idades.py",encoding="utf-8").read()); sys.argv=["x","--"]+_arg[1:]; exec(open("build/k_ver.py",encoding="utf-8").read())
