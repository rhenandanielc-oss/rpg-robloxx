# Sem mira travada = ataque a frente, tambem nos dragoes/Wyvern e no salto/investida do Lobo. Gera os pares para o Studio (json).
import json
R={}
def ap(p,nome,pares):
    s=open(p,encoding='utf-8',newline='').read()
    for a,b in pares: assert s.count(a)==1,(nome,s.count(a),a[:70]); s=s.replace(a,b)
    open(p,'w',encoding='utf-8',newline='').write(s); R[nome]=pares
CAM='travaAtual() and dirMira() or workspace.CurrentCamera.CFrame.LookVector'
ap('DOCS/dragoes/src/cliente/Montaria_Cliente.client.luau','drag',[
 ('"Mordida", '+CAM,'"Mordida", dirMira()'),('"Garra", '+CAM,'"Garra", dirMira()'),('"Rugido", '+CAM,'"Rugido", dirMira()'),
 ('	local alvo = pontoMira(); local v = alvo - bocaPos()\n	return v.Magnitude > 1 and v.Unit or workspace.CurrentCamera.CFrame.LookVector\nend',
'''	-- 29/12 (regra do usuario): sem alvo travado o ataque sai para a FRENTE do corpo; o cursor so escolhe quem travar.
	-- No chao a boca fica alta: aponta para o chao a frente, para pegar quem esta diante dele.
	local pv = m:GetPivot(); local f = pv.LookVector
	if m:GetAttribute("MontariaModo") ~= "chao" then return f end
	f = Vector3.new(f.X, 0, f.Z); f = f.Magnitude > 0.01 and f.Unit or Vector3.zAxis
	local p = pv.Position + f * 60; rpMira.FilterDescendantsInstances = { workspace.Terrain }; rpMira.FilterType = Enum.RaycastFilterType.Include
	local h = workspace:Raycast(p + Vector3.new(0, 30, 0), Vector3.new(0, -90, 0), rpMira); rpMira.FilterType = Enum.RaycastFilterType.Exclude
	local v = (h and h.Position or p) + Vector3.new(0, 4, 0) - bocaPos()
	return v.Magnitude > 1 and v.Unit or f
end'''),
])
ap('BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/LoboKit_Cliente.luau','lobo',[
 ('''	local p
	if UIS.MouseEnabled and not ehToque() then p = mouse.Hit.Position
	else
		local cam = workspace.CurrentCamera; local f = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
		p = m:GetPivot().Position + (f.Magnitude > 0.01 and f.Unit or m:GetPivot().LookVector) * 30
	end
''','''	local p = m:GetPivot().Position + m:GetPivot().LookVector * Vector3.new(1, 0, 1) * 30   -- 29/12: sem alvo travado = a frente do lobo
'''),
 ('''	for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Model") and ehCriaturaCli(x) then add(x) end end
	return lista
end
''','''	for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Model") and ehCriaturaCli(x) then add(x) end end
	for _, x in ipairs(game:GetService("CollectionService"):GetTagged("ArmasCriatura")) do if x:IsA("Model") and x:IsDescendantOf(workspace) and (x:GetPivot().Position - workspace.CurrentCamera.CFrame.Position).Magnitude < 160 then add(x) end end   -- 29/12: todos os animais
	return lista
end
local function quemAFrente(m)                          -- 29/12: sem alvo travado, o primeiro corpo na frente do lobo (cone de 20 graus)
	local pv = m:GetPivot(); local f = pv.LookVector * Vector3.new(1, 0, 1); local mel, md
	for _, a in ipairs(candidatosMira()) do
		local d = (centroCli(a) - pv.Position) * Vector3.new(1, 0, 1)
		if d.Magnitude > 0.1 and d.Magnitude <= MIRA_RAIO and d.Unit:Dot(f.Unit) > 0.94 and (not md or d.Magnitude < md) then mel, md = a, d.Magnitude end
	end
	return mel
end
'''),
 ('''	if UIS.MouseEnabled and not semMouse then return alvoSobMouse() or mouse.Hit.Position end
	local cam = workspace.CurrentCamera                                       -- celular/controle: para onde a camera olha
	local f = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
	return m:GetPivot().Position + (f.Magnitude > 0.01 and f.Unit or m:GetPivot().LookVector) * 30
end''','''	return quemAFrente(m) or m:GetPivot().Position + m:GetPivot().LookVector * Vector3.new(1, 0, 1) * 30   -- 29/12 (regra do usuario): sem mira = a frente
end'''),
])
json.dump(R,open('DOCS/mira/patch_2912b.json','w',encoding='utf-8'))
