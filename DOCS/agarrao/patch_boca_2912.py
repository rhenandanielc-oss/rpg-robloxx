p='BLENDER/Criaturas/Crocodilo_Primordial_Ref/studio/PoderesTeste.luau'
s=open(p,encoding='utf8',newline='').read(); nl='\r\n' if '\r\n' in s else '\n'; s=s.replace('\r\n','\n')
i=s.index('function M.segurarPorTamanho'); j=s.index('\nend\n',i); b=s[i:j]
def t(a,n):
    global b
    assert b.count(a)==1,a; b=b.replace(a,n)
t("\t\tlocal t, tk = 0, 0\n","\t\tlocal t, tk, tb, andou = 0, 0, 0, 0\n")
t("\t\t\tgirarSeguro(base","""\t\t\ttb += dt; if tb >= 0.06 and cena ~= "agua" and andou < 4 then tb = 0   -- 29/12: o animal preso ainda vira o corpo; a boca vai junto para nao abrir vao
\t\t\t\tlocal dd, mp = bocaNoCorpo(alvo); local c = centro(alvo); local v = mp and c and (c - mp) * Vector3.new(1, 0, 1)
\t\t\t\tif v and dd > CFG.Agarrao.contato_raio and v.Magnitude > 0.05 then
\t\t\t\t\tlocal passo = math.min(dd, 0.35, 4 - andou); local novo = base + v.Unit * passo; andou += passo
\t\t\t\t\tif girarSeguro(novo) then base = novo; BASE = novo else andou = 4 end
\t\t\t\tend
\t\t\tend
\t\t\tgirarSeguro(base""")
s=s[:i]+b+s[j:]; open(p,'w',encoding='utf8',newline='').write(s.replace('\n',nl)); print('ok')
