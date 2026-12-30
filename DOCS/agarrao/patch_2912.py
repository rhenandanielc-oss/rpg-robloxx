import json,sys,io
R='DOCS/'; C='BLENDER/Criaturas/Crocodilo_Primordial_Ref/studio/PoderesTeste.luau'
REQ='require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho"))'
P=[]
def add(nome,arq,studio,trocas): P.append((nome,arq,studio,trocas))
for a,B in(('leao','Leao'),('bufalo','Bufalo'),('escorpiao','Escorpiao'),('basilisco','Basilisco')):
    add(B+'_Corpo',f'{R}{a}/src/servidor/{B}_Mundo/Corpo.luau',f'{B}_Mundo/Corpo',[('FIM','\nreturn M',f'\n{REQ}.envolver(M)      -- 29/12: preso por outro animal nao sai do lugar\nreturn M')])
add('Bichos_Corpo',f'{R}bichos/src/servidor/Bichos_Mundo/Base/Corpo.luau','Bichos_Mundo/Base/Corpo',[('FIM','\nreturn M\nend',f'\n{REQ}.envolver(M)      -- 29/12: preso por outro animal nao sai do lugar\nreturn M\nend')])
for n,q in (('Bichos_CorpoMar','Base/CorpoMar'),('Lagarto_Corpo','Especies/Lagarto/Corpo')):
    add(n,f'{R}bichos/src/servidor/Bichos_Mundo/{q}.luau','Bichos_Mundo/'+q,[('FIM','\nreturn M\nend',f'\n{REQ}.envolver(M)      -- 29/12: preso por outro animal nao sai do lugar\nreturn M\nend')])
add('Fauna_Corpo',f'{R}fauna/src/servidor/Fauna_Mundo/Corpo.luau','Fauna_Mundo/Corpo',[('FIM','\nM.Obst = Obst; return M',f'\n{REQ}.envolver(M)      -- 29/12: preso por outro animal nao sai do lugar\nM.Obst = Obst; return M')])
add('Bichos_IA',f'{R}bichos/src/servidor/Bichos_Mundo/Base/IA.luau','Bichos_Mundo/Base/IA',[
 ('U','''		local P = Com.porte(a, B.comprimento * c.k); local lento = ({ pequeno = 0.95, medio = 0.95, grande = 0.6, colossal = 0.25 })[P]; local fn = (P == "pequeno" or P == "medio") and a:FindFirstChild("SerPreso"); if fn and fn:IsA("BindableFunction") then pcall(fn.Invoke, fn, self.m, n) end; Est.devagar(a, "preso", lento, n + 0.3); a:SetAttribute("PresoPorBicho", agora() + n)''',
 f'''		local AG = {REQ}; local P, seg = AG.prender(self.m, a, "bicho", n + 0.3)      -- 29/12: regra unica de tamanho
		if seg == 0 then self:ferir(a, C.golpe * op.passos[1], c:lugar(B.pega * 0.8), {{ livre = true, el = op.el }}); return false end
		if P == "parecido" then n = math.max(1, math.ceil(n * AG.efeito.parecido.parte)) end
		local fn = P ~= "maior" and a:FindFirstChild("SerPreso"); if fn and fn:IsA("BindableFunction") then pcall(fn.Invoke, fn, self.m, n) end; a:SetAttribute("PresoPorBicho", agora() + n)'''),
 ('U','''	else local fn = a.Parent and a:FindFirstChild("SerPreso")''',f'''	else {REQ}.soltar(a, "bicho"); local fn = a.Parent and a:FindFirstChild("SerPreso")''')])
add('Escorpiao_IA',f'{R}escorpiao/src/servidor/Escorpiao_Mundo/IA.luau','Escorpiao_Mundo/IA',[
 ('U','''		local ate = agora() + n; local fn = tipo == "medio" and a:FindFirstChild("SerPreso"); if fn and fn:IsA("BindableFunction") then pcall(fn.Invoke, fn, self.m, n) end; Ef.devagar(a, "pinca", 1 - (a:GetAttribute("Fauna") and 1 or P.lento[tipo]), n + 0.3); a:SetAttribute''',
 f'''		local AG = {REQ}; local cl, seg = AG.prender(self.m, a, "pinca", n + 0.3)      -- 29/12: regra unica de tamanho
		if seg == 0 then self:ferir(a, C.golpe * P.passos[1], c:lugar(12), {{ livre = true }}); return false end
		if cl == "parecido" then n = math.max(1, math.ceil(n * AG.efeito.parecido.parte)) end
		local ate = agora() + n; local fn = cl ~= "maior" and a:FindFirstChild("SerPreso"); if fn and fn:IsA("BindableFunction") then pcall(fn.Invoke, fn, self.m, n) end; a:SetAttribute'''),
 ('U','''	else local fn = a.Parent and a:FindFirstChild("SerPreso")''',f'''	else {REQ}.soltar(a, "pinca"); local fn = a.Parent and a:FindFirstChild("SerPreso")''')])
D=f'{R}dragoes/src/servidor/Dragoes_Combate/'
add('Dragoes_Nucleo',D+'Nucleo.luau','Dragoes_Combate/Nucleo',[
 ('U','''a:SetAttribute("PresoCorrentes", nil); a:SetAttribute("PresoFator", nil) end''',f'''a:SetAttribute("PresoCorrentes", nil); if not h then {REQ}.soltar(a, "correntes") end end'''),
 ('U','''		if vivo and (resistente[a] or 0) < os.clock() and not presos[a] then
''',f'''		if vivo and not h and (resistente[a] or 0) < os.clock() and not presos[a] then                                                      -- 29/12: animal segue a regra unica de tamanho
			local _, seg = {REQ}.prender(m, a, "correntes", preso, def.aperta); if seg == 0 then vivo = false else preso = seg end
		end
		if vivo and (resistente[a] or 0) < os.clock() and not presos[a] then
'''),
 ('U','''				else
					a:SetAttribute("PresoFator", k)                                   -- IA/montaria freiam por este fator
				end''','''				end                                                                   -- animal: o AgarraoPorTamanho freia o corpo dele''')])
add('Dragoes_Passivas',D+'Passivas.luau','Dragoes_Combate/Passivas',[
 ('U','''		f.congeladoAte = os.clock() + F.congelaDur; f.imuneAte = f.congeladoAte + F.imuneCongelarPor
		alvo:SetAttribute("Congelado", agora() + F.congelaDur)
		if N then''',f'''		local dur = F.congelaDur
		if not alvo:FindFirstChildOfClass("Humanoid") then                                                      -- 29/12: animal segue a regra unica de tamanho; maior so fica lento, colossal nao congela
			local c, seg = {REQ}.prender(fonte, alvo, "congelar", dur, 0.1); dur = (c == "menor" or c == "parecido") and seg or 0
		end
		if dur == 0 then f.v = F.aposCongelar; f.imuneAte = os.clock() + F.imuneCongelarPor; alvo:SetAttribute("Frostbite", math.floor(f.v)); return true end
		f.congeladoAte = os.clock() + dur; f.imuneAte = f.congeladoAte + F.imuneCongelarPor
		alvo:SetAttribute("Congelado", agora() + dur)
		if N then'''),
 ('U','alvo = alvo, duracao = F.congelaDur, el = "Gelo"','alvo = alvo, duracao = dur, el = "Gelo"')])
add('Croc_Poderes',C,'CROC',[
 ('U','''	local fn = alvo:FindFirstChild("SerPreso"); if not (fn and fn:IsA("BindableFunction")) or (CFG.Idade and not CFG.Idade.poderes.Agarrao) then return false end
''','''	local fn = alvo:FindFirstChild("SerPreso"); if CFG.Idade and not CFG.Idade.poderes.Agarrao then return false end
	if not (fn and fn:IsA("BindableFunction")) then return M.segurarPorTamanho(g, alvo, cena) end
'''),
 ('U','''-- 26/12 (decisao do usuario de 21/12, "So lobos pequenos"): animal de outro sistema que expoe SerPreso''',f'''-- 29/12 regra unica de tamanho: os outros animais ficam presos na mordida, no proprio lugar (menor o tempo todo, parecido escapa antes); maior so fica lento e colossal so leva a mordida
function M.segurarPorTamanho(g, alvo, cena)
	local im = alvo:GetAttribute("ImuneAgarraoAte"); if im and agora() < im then return false end
	local AG = {REQ}; local c, dur = AG.prender(modelo, alvo, "crocodilo", CFG.Agarrao.animal_seg or 3); if c == "colossal" or c == "maior" then return false end
	est.prendeAnimal = g; est.fase = "segurando_animal"; local base = modelo:GetPivot()
	tocarPar(cena == "agua" and "Crocodilo_SegurarPresaAgua" or "Crocodilo_SegurarPresa", 0.5, 0.15); log("PRENDEU %s (%s) por %.1f s", alvo.Name, c, dur)
	task.spawn(function()
		local t, tk = 0, 0
		while est.gen == g and t < dur and alvo.Parent and alvoValido(alvo) do
			local dt = RS.Heartbeat:Wait(); if est.gen ~= g or not alvo.Parent then break end
			t += dt; tk += dt; if tk >= 0.5 then tk -= 0.5; ferir(alvo, CFG.Agarrao.dano_por_segundo * 0.5, "MordidaAgarrao") end
			girarSeguro(base * CFrame.Angles(0, math.rad(CFG.Agarrao.luta.croc_forte_graus * 0.5) * math.sin(t * 6.5), 0))
		end
		AG.soltar(alvo, "crocodilo"); if alvo.Parent then alvo:SetAttribute("ImuneAgarraoAte", agora() + 8) end
		if est.gen == g then est.prendeAnimal = nil; modelo:PivotTo(base); M.cancelar("soltou_animal") end
	end)
	return true
end
-- 26/12 (decisao do usuario de 21/12, "So lobos pequenos"): animal de outro sistema que expoe SerPreso'''),
 ('U','''	local novo = pos + rot.LookVector * mont.v * dt
''',f'''	do local fs = {REQ}.fator(modelo); if fs < 1 then mont.v *= fs end end      -- 29/12: preso por outro animal
	local novo = pos + rot.LookVector * mont.v * dt
'''),
 ('U','''		local passo = math.min(v * dt, maxDist - andou)
		local novo = cf.Position''',f'''		local passo = math.min(v * dt, maxDist - andou) * {REQ}.fator(modelo)
		local novo = cf.Position'''),
 ('U','''cf = naAltura(cf + cf.LookVector * v * dt, yy); modelo:PivotTo(cf)''',f'''cf = naAltura(cf + cf.LookVector * v * {REQ}.fator(modelo) * dt, yy); modelo:PivotTo(cf)''')])
def h(s):
    x=0
    for b in s.encode('utf8'): x=(x*31+b)%1000000007
    return x
out=[];ok=True
for nome,arq,st,tr in P:
    s=open(arq,encoding='utf8',newline='').read().replace('\r\n','\n'); a=s
    ed=[]
    for t,x,y in tr:
        if t=='FIM':
            i=s.rstrip().rfind(x); n=1 if i>=0 and s.rstrip().endswith(x) else 0
        else: n=s.count(x); i=s.find(x)
        if n!=1: print('ANCORA',nome,n,x[:70]); ok=False; continue
        s=s[:i]+y+s[i+len(x):]; ed.append(1)
    out.append((nome,arq,st,a,s)); print(nome,h(a),'->',h(s))
if ok and '--grava' in sys.argv:
    import os
    for nome,arq,st,a,s in out:
        b='DOCS/agarrao/antes_2912/'+nome+'.luau'
        if not os.path.exists(b): open(b,'w',encoding='utf8',newline='').write(a)
        open(arq,'w',encoding='utf8',newline='').write(s)
    json.dump([[n,st,h(a),h(s),s] for n,arq,st,a,s in out],open('DOCS/agarrao/patch_2912.json','w'))
    print('gravado')
