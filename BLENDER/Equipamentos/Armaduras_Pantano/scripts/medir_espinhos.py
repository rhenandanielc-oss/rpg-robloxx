# Mede a folga da base de cada espinho/lamina/presa (ver pontas_assentar.py). Uso: blender -b X.blend --python medir_espinhos.py -- basilisco
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pontas_assentar
pontas_assentar.medir(sys.argv[sys.argv.index('--') + 1])
