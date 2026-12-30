p='BLENDER/Criaturas/Crocodilo_Primordial_Ref/studio/PoderesTeste.luau'; s=open(p,encoding='utf-8',newline='').read()
P=[('return math.deg(math.abs(math.atan2(-l.X, -l.Z))), math.sqrt(l.X * l.X + l.Z * l.Z) end','local a = math.deg(math.abs(math.atan2(-l.X, -l.Z))); return nome == "cauda" and 180 - a or a, math.sqrt(l.X * l.X + l.Z * l.Z) end   -- a cauda bate atras: ele vira ate o alvo ficar no arco dela'),
('ang > MC.poder_cone * 0.6 then local lim = os.clock() + 2.5; mont.miraGiro = T0','ang > (nome == "cauda" and 40 or MC.poder_cone * 0.6) then local lim = os.clock() + 3.2; mont.miraGiro = T0; mont.miraCauda = nome == "cauda"'),
('if fora() <= MC.poder_cone * 0.6 then break end','if fora() <= (nome == "cauda" and 40 or MC.poder_cone * 0.6) then break end'),
('if v.Magnitude > 1 then dir = v.Unit end end   -- 29/12 mira travada\n','if v.Magnitude > 1 then dir = v.Unit * (mont.miraCauda and -1 or 1); mont.miraPara = mont.miraCauda or v.Magnitude < 24 end else mont.miraPara = nil end   -- 29/12 mira travada: vira no lugar quando o alvo esta perto\n'),
('	if dir then alvoV = naAgua and','	if dir and not mont.miraPara then alvoV = naAgua and')]
for a,b in P:
    assert s.count(a)==1,(s.count(a),a); s=s.replace(a,b)
open(p,'w',encoding='utf-8',newline='').write(s)
