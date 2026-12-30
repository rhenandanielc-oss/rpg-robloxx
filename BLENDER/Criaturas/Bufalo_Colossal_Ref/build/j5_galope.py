"""Galope de passada longa (27/12): MESMO gerador aprovado, so muda T, passada e apoio da corrida para 22 studs/s (56 km/h, bisao real). Saida em anim_J_galope/ com nomes novos; os aprovados nao mudam.
BUFALO_L4=1 BUFALO_L5=1 blender -b rig4/Bufalo_R4_rig.blend -P build/j5_galope.py -- anim_J_galope Corrida,Investida,ImpactoInvestida"""
import os
P=os.path.join(os.path.dirname(os.path.abspath(__file__)),"60_clipes.py"); s=open(P,encoding="utf-8").read()
q="T_GAL, L_GAL, AP_GAL, ALT_GAL = 0.60, 3.6, 0.38, 0.85"; assert q in s
T,L,A,H=[float(x) for x in os.environ.get("GAL","0.5666667,4.0,0.32,0.95").split(",")]
s=s.replace(q,"T_GAL, L_GAL, AP_GAL, ALT_GAL = %r, %r, %r, %r"%(T,L,A,H)); __file__=P
m='QUAIS = ARGS[1].split(",")'; assert m in s; s=s.replace(m,"exec(open(os.path.join(os.path.dirname(__file__),'lote7_pisoteio.py'),encoding='utf-8').read())\n"+m)
exec(compile(s,P,"exec"),globals())
