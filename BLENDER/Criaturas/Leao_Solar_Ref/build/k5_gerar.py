"""Gera os clipes novos com o MESMO gerador aprovado (e5_20), sem alterar os arquivos dele.
blender -b <r11.blend> -P build/k5_gerar.py -- <saida_dir> <clipe1,clipe2|novos> 0"""
import os,sys
D=os.path.dirname(os.path.abspath(__file__)); P=os.path.join(D,"e5","e5_20_clipes.py"); s=open(P,encoding="utf-8").read(); m="# ------------------------------------------------------------------ simulacao de um clipe"; assert m in s
s=s.replace(m,"exec(open(r'%s',encoding='utf-8').read())\n"%os.path.join(D,"k5_novos.py")+m,1); __file__=P
q="nomes = list(CLIPES) if SO == [\"todos\"] else SO"; assert q in s; s=s.replace(q,q+"\nif SO == ['novos']: nomes = [n for n in CLIPES if n.startswith('J_')]")
s=s.replace('json.dump(rel, open(os.path.join(OUT, "clipes_%s.json" % "_".join(nomes)[:60]), "w"), indent=1)','json.dump(rel, open(os.path.join(OUT, "qa_%s.json" % os.environ.get("ARQ","novos")), "w"), indent=1)')
s=s.replace('bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "Leao_Solar_E5_clipes_%s.blend" % "_".join(nomes)[:60]))','bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "%s.blend" % os.environ.get("ARQ","novos")))')
exec(compile(s,P,"exec"),globals())
