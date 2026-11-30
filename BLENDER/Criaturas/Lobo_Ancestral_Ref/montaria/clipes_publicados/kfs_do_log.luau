-- kfs_do_log.luau (Lune, 27/11/2026): reconstroi os KeyframeSequence do Lobo Ancestral a partir do despejo "KFS*" que o
-- Studio grava no log (prefixo KF2, linhas <= 640 caracteres: o log corta em ~1000) (AdaptadorLobo.montar no Testes-loboancestral, convencao forcada = a mesma do jogo) e salva um .rbxm
-- por clipe em rbxm/. Nada e recalculado: tempo, ossos, CFrame (12 componentes, %.9g = float32 exato), peso, easing,
-- Loop, Priority, marcadores e atributos (Fonte, Velocidade) vem do Studio como estao.
-- uso: lune run kfs_do_log.luau <arquivo de log do Studio> [prefixo: KF2 (piloto) | KF3 (lote 2 da montaria)]
local roblox = require("@lune/roblox"); local fs = require("@lune/fs"); local process = require("@lune/process")
local Instance, CFrame, Enum = roblox.Instance, roblox.CFrame, roblox.Enum
local log = fs.readFile(process.args[1])
local PRE = process.args[2] or "KF2"
local clipes, ordem = {}, {}
for linha in string.gmatch((string.gsub(log, "\r", "")), "[^\n]+") do
	local i = string.find(linha, PRE .. "[HKP]|")
	if i then
		local l = string.sub(linha, i)
		local tipo = string.sub(l, 1, 4)
		local campos = string.split(l, "|")
		if tipo == PRE .. "H" then
			local c = {nome = campos[2], kfsNome = campos[3], loop = campos[4] == "true", prio = campos[5], fonte = campos[6], vel = tonumber(campos[7]), n = tonumber(campos[8]), kf = {}}
			clipes[c.nome] = c; table.insert(ordem, c.nome)
		elseif tipo == PRE .. "K" then
			local c = clipes[campos[2]]; local i2 = tonumber(campos[3])
			c.kf[i2] = {t = tonumber(campos[4]), marcadores = campos[5] or "", poses = {}}
		elseif tipo == PRE .. "P" then
			local c = clipes[campos[2]]; local kf = c.kf[tonumber(campos[3])]; local k0 = tonumber(campos[4])
			for j = 5, #campos do
				local p = string.split(campos[j], ":")
				local comps = {}; for _, x in ipairs(string.split(p[6], ",")) do table.insert(comps, tonumber(x)) end
				kf.poses[k0 + j - 5] = {nome = p[1], pai = tonumber(p[2]), w = tonumber(p[3]), estilo = p[4], dir = p[5], cf = comps}
			end
		end
	end
end
local resumo = {}
for _, nome in ipairs(ordem) do
	local c = clipes[nome]
	local kfs = Instance.new("KeyframeSequence"); kfs.Name = c.kfsNome; kfs.Loop = c.loop; kfs.Priority = Enum.AnimationPriority[c.prio]
	kfs:SetAttribute("Fonte", c.fonte); kfs:SetAttribute("Velocidade", c.vel)
	local nP, soma = 0, 0
	for i = 1, c.n do
		local d = c.kf[i]; assert(d, nome .. ": falta keyframe " .. i)
		local kf = Instance.new("Keyframe"); kf.Name = "Keyframe"; kf.Time = d.t
		if d.marcadores ~= "" then
			for _, m in ipairs(string.split(d.marcadores, ";")) do
				local nv = string.split(m, "="); local mk = Instance.new("KeyframeMarker"); mk.Name = nv[1]; mk.Value = nv[2]; mk.Parent = kf
			end
		end
		local inst = {}
		for k = 1, #d.poses do
			local p = d.poses[k]; assert(p, nome .. ": falta pose " .. k .. " no keyframe " .. i)
			local po = Instance.new("Pose"); po.Name = p.nome; po.Weight = p.w
			po.EasingStyle = Enum.PoseEasingStyle[p.estilo]; po.EasingDirection = Enum.PoseEasingDirection[p.dir]
			po.CFrame = CFrame.new(table.unpack(p.cf))
			po.Parent = (p.pai == 0) and kf or inst[p.pai]; inst[k] = po
			nP += 1; for _, x in ipairs(p.cf) do soma += math.abs(x) end
		end
		kf.Parent = kfs
	end
	local arq = "rbxm/Lobo_" .. nome .. ".rbxm"
	fs.writeFile(arq, roblox.serializeModel({kfs}))
	table.insert(resumo, string.format("%s|%d|%d|%.3f|%s|%s|%.4f|%s", nome, c.n, nP, c.kf[c.n].t, tostring(c.loop), c.prio, soma, arq))
end
print(table.concat(resumo, "\n"))
