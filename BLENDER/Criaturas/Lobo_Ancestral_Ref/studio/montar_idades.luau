-- montar_idades.luau (EDIT, rpg_roblox, 20/12/2026) - prepara os corpos por idade do Lobo Ancestral depois do Import 3D.
-- Antes: o usuario importa os 4 GLB de idades/export_r3 (Filhote, Jovem, PreAdulto, Anciao). Nao apaga os imports nem muda o lobo atual.
-- Cria ServerStorage.LoboAncestral_Idades.<Idade> com a malha, os olhos (Filhote), a posicao contra a RootPart e o repouso dos ossos.
-- A sela que vem no GLB do Anciao e ignorada: o lobo do jogo ja tem a dele. Rodar de novo troca so a pasta da idade.
local SS = game:GetService("ServerStorage")
local modelo = SS.LoboAncestral_Modelo
local P = SS:FindFirstChild("LoboAncestral_Idades") or Instance.new("Folder"); P.Name = "LoboAncestral_Idades"; P.Parent = SS
local out = {}
local function ossos(m) local t, n = {}, 0; for _, b in ipairs(m:GetDescendants()) do if b:IsA("Bone") and not t[b.Name] then t[b.Name] = b; n += 1 end end return t, n end
local ref, nref = ossos(modelo)
local function montar(idade, m)
	local low, olhos
	for _, x in ipairs(m:GetDescendants()) do if x:IsA("MeshPart") then if x.Name:find("Olho") then olhos = x elseif x.Name:find("LOW") then low = x end end end
	local raiz = m:FindFirstChild("RootPart", true); local os_, n = ossos(m)
	if not (low and os_.Raiz) then table.insert(out, idade .. ": faltou malha ou o osso Raiz"); return end
	-- GLB com uma malha so: o Import 3D usa a propria malha como raiz, sem RootPart. A RootPart fica na origem do arquivo: no chao da malha, com o osso Raiz na mesma distancia do adulto.
	local w = os_.Raiz.WorldCFrame; local origem = CFrame.new(w.X - ref.Raiz.CFrame.X, low.Position.Y - low.Size.Y / 2, w.Z - ref.Raiz.CFrame.Z)
	local desvio = raiz and (raiz.Position - origem.Position).Magnitude or 0
	if desvio > 0.05 then table.insert(out, string.format("%s: RECUSADO, RootPart a %.3f da origem esperada", idade, desvio)); return end
	raiz = raiz and raiz.CFrame or origem
	local function cf(b) return b.Parent:IsA("Bone") and b.CFrame or raiz:ToObjectSpace(b.WorldCFrame) end   -- osso solto: sempre no espaco da RootPart
	local falta, giro = {}, 0
	for nome, b in pairs(ref) do local c = os_[nome]; if not c then table.insert(falta, nome) elseif not nome:find("Palpebra") then
		local _, a = (b.CFrame.Rotation:Inverse() * cf(c).Rotation):ToAxisAngle(); giro = math.max(giro, math.deg(a)) end end
	-- O repouso muda com a idade (Filhote ate 30 graus, Jovem 15); em 20/12 os 4 imports bateram com o GLB em 0,03 grau. 45 so barra osso invertido pelo importador.
	if #falta > 0 or giro > 45 then table.insert(out, string.format("%s: RECUSADO (ossos %d/%d, faltam %s, giro maximo %.1f graus)", idade, n, nref, table.concat(falta, ","), giro)); return end
	if idade == "Filhote" and not olhos then table.insert(out, "Filhote: RECUSADO, sem a peca dos olhos"); return end
	local v = P:FindFirstChild(idade); if v then v:Destroy() end
	local g = Instance.new("Folder"); g.Name = idade
	for nome, x in pairs({Lobo_Ancestral_LOW = low, Lobo_Ancestral_Olhos = olhos}) do
		local c = x:Clone(); c.Name = nome; c:SetAttribute("RelRaiz", raiz:ToObjectSpace(x.CFrame))
		for _, y in ipairs(c:GetDescendants()) do if y:IsA("Bone") or y:IsA("JointInstance") then y:Destroy() end end
		c.Anchored = true; c.CanCollide = false; c.Parent = g
	end
	local r = Instance.new("Folder"); r.Name = "Repouso"; for nome, b in pairs(os_) do r:SetAttribute(nome, cf(b)) end; r.Parent = g
	g.Parent = P
	table.insert(out, string.format("%s: ok (ossos %d, giro %.2f, altura da malha %.2f, textura %s%s)", idade, n, giro, low.Size.Y, tostring(low:FindFirstChildOfClass("SurfaceAppearance") ~= nil), olhos and ", olhos" or ""))
end
montar("Adulto", modelo)
for _, idade in ipairs({"Filhote", "Jovem", "PreAdulto", "Anciao"}) do
	local m = workspace:FindFirstChild("Lobo_Ancestral_" .. idade) or SS:FindFirstChild("Import_Lobo_Ancestral_" .. idade)
	if m then montar(idade, m) else table.insert(out, idade .. ": import nao achado") end
end
return table.concat(out, "\n")
