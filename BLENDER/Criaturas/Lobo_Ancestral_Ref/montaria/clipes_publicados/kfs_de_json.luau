-- kfs_de_json.luau (Lune, 20/12/2026): KeyframeSequence direto do JSON do Blender (mesma conta do AdaptadorLobo.montar, convencao
-- nova), com a arvore de ossos copiada de um clipe ja publicado. "conferir" compara com um rbxm publicado.
-- uso: lune run kfs_de_json.luau gerar <Nome=arquivo.json> ...   |   conferir <Nome=arquivo.json> ...
local roblox = require("@lune/roblox"); local fs = require("@lune/fs"); local serde = require("@lune/serde"); local process = require("@lune/process")
local Instance, CFrame, Enum = roblox.Instance, roblox.CFrame, roblox.Enum
local AQUI = "montaria/clipes_publicados/rbxm/"
local IDLE = {Repouso = true, Sentado = true, Deitado = true, Descanso = true, DormirEnrolado = true, Farejar = true}
local MOV = {Andar = true, Trote = true, Corrida = true, Espreita = true, FarejarAndando = true, Nadar = true, Boiar = true}
local molde = roblox.deserializeModel(fs.readFile(AQUI .. "Lobo_VirarD.rbxm"))[1]:GetChildren()[1]
local function poses(i) local r = {}; for _, d in ipairs(i:GetDescendants()) do if d.ClassName == "Pose" then r[d.Name] = d end end return r end
local modo = process.args[1]
for k = 2, #process.args do
	local nome, arq = process.args[k]:match("^(.-)=(.+)$"); local c = serde.decode("json", fs.readFile(arq))
	local kfs = Instance.new("KeyframeSequence"); kfs.Name = "Lobo_LoboAncestral_" .. nome; kfs.Loop = c.loop
	kfs.Priority = Enum.AnimationPriority[IDLE[nome] and "Idle" or MOV[nome] and "Movement" or "Action"]
	kfs:SetAttribute("Velocidade", c.velocidade or 0)
	local ult = c.loop and c.quadros or c.quadros - 1; local marc = {}
	for _, m in ipairs(c.marcadores) do marc[math.clamp(math.floor(m.t * c.fps + 0.5), 0, ult)] = m end
	for i = 0, ult do
		local kf = Instance.new("Keyframe"); kf.Time = i / c.fps; kf.Name = "Keyframe"
		for _, p in ipairs(molde:GetChildren()) do if p.ClassName == "Pose" then p:Clone().Parent = kf end end
		for n, p in pairs(poses(kf)) do
			local ch = c.ossos[n]; local j = (i % c.quadros) * 7
			if ch then p.CFrame = CFrame.new(-ch[j + 5], ch[j + 6], -ch[j + 7], -ch[j + 1], ch[j + 2], -ch[j + 3], ch[j + 4]); p.Weight = 1 else p.Weight = 0 end
		end
		local m = marc[i]; if m then local mk = Instance.new("KeyframeMarker"); mk.Name = m.nome; mk.Value = string.format("%.3f", m.t); mk.Parent = kf end
		kf.Parent = kfs
	end
	if modo == "conferir" then
		local pub = roblox.deserializeModel(fs.readFile(AQUI .. "Lobo_" .. nome .. ".rbxm"))[1]; local A, B = kfs:GetChildren(), pub:GetChildren(); local pior, n = 0, 0
		table.sort(A, function(a, b) return a.Time < b.Time end); table.sort(B, function(a, b) return a.Time < b.Time end)
		for i = 1, math.min(#A, #B), 5 do local pa, pb = poses(A[i]), poses(B[i]); for nm, q in pairs(pb) do local x, y = {pa[nm].CFrame:GetComponents()}, {q.CFrame:GetComponents()}; n += 1
			if q.Weight ~= pa[nm].Weight then print("PESO", nm, q.Weight, pa[nm].Weight) end
			for z = 1, 12 do pior = math.max(pior, math.abs(x[z] - y[z])) end end end
		print("CONFERE", nome, #A, #B, "poses", n, "pior", pior, pub.Name, kfs.Name, pub.Priority, kfs.Priority, pub.Loop, kfs.Loop)
	else fs.writeFile(AQUI .. "Lobo_" .. nome .. ".rbxm", roblox.serializeModel({kfs})); print("GERADO", nome, ult + 1) end
end
