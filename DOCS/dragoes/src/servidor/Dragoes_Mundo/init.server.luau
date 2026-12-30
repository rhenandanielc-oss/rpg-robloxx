-- Dragoes_Mundo (servidor) - 26/12: poe no mapa o ninho, o ovo e o guardiao de cada dragao, e troca de lugar depois que o ovo e pego.
local SS, RS, SSS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService")
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService")
local C = require(script.Config); local Cerebro = require(SSS:WaitForChild("IA_Dragao"):WaitForChild("Cerebro")); local _ = Cerebro
local Terr = require(SSS.IA_Dragao.Territorio); local PLANO = Vector3.new(1, 0, 1)
if not C.ligado then return end
local pacote = SS:WaitForChild(C.pacote, 20); if not pacote then warn("[Dragoes] pacote ausente"); return end
local rng = Random.new(); local ativos, ultimo = {}, {}                              -- ativos[ninhoModel] = {forma, sitio, guardiao, some}
local function achar(raiz, cam) local o = raiz; for p in cam:gmatch("[^%.]+") do o = o and o:FindFirstChild(p) end; return o end
local function peca(sit, cam) local f = achar(workspace, sit.pasta); return f and cam and achar(f, cam) end
local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = { workspace.Terrain }
local function chao(p, sobe) local r = workspace:Raycast(p + Vector3.new(0, sobe or 14, 0), Vector3.new(0, -60, 0), rp); return r and r.Position end

local Pecas = require(script.Pecas); Pecas.pacote = pacote; local ovo, ninhoNatural, alturaPe = Pecas.ovo, Pecas.ninhoNatural, Pecas.alturaPe; local Cores = require(script.Cores); Cores.caixas(pacote)

-- lugar do guardiao: em volta do ninho, o ponto mais plano e livre (sem parede a 13 studs, sem teto baixo), de preferencia do lado da saida
local function lugarGuarda(g, R, d, ignora)
	local lv = RaycastParams.new(); lv.FilterType = Enum.RaycastFilterType.Exclude; lv.FilterDescendantsInstances = ignora
	local melhor, nota
	for _, folga in ipairs({ 17, 24, 11 }) do
		for i = 0, 23 do
			local a = i / 24 * math.pi * 2; local v = CFrame.Angles(0, a, 0):VectorToWorldSpace(d); local c = g + v * (R + folga)
			local q = workspace:Raycast(c + Vector3.new(0, 24, 0), Vector3.new(0, -60, 0), lv)
			if q then
				local mn, mx, ok = q.Position.Y, q.Position.Y, true; local alto = q.Position + Vector3.new(0, 9, 0)
				for k = 0, 9 do
					local w = CFrame.Angles(0, k / 10 * math.pi * 2, 0):VectorToWorldSpace(Vector3.zAxis)
					local h = workspace:Raycast(alto + w * 11 + Vector3.new(0, 6, 0), Vector3.new(0, -34, 0), lv)
					if not h or workspace:Raycast(alto, w * 14, lv) then ok = false; break end
					mn, mx = math.min(mn, h.Position.Y), math.max(mx, h.Position.Y)
				end
				if ok and not workspace:Raycast(alto, Vector3.new(0, 14, 0), lv) then
					local n = (mx - mn) + math.min(a, math.pi * 2 - a) * 1.6 + math.abs(q.Position.Y - g.Y) * 0.25 + (folga == 11 and 4 or 0)
					if not nota or n < nota then melhor, nota = q.Position, n end
				end
			end
		end
	end
	return melhor, nota
end
-- 26/12: posto de descanso: o dragao fica DE GUARDA fora do ninho, de costas para os ovos, com o corpo inteiro (cauda, asas abertas e focinho) fora da coroa.
-- Escolhe, em volta do ninho, a faixa de chao mais plana e livre, de preferencia do lado da saida
local function centroNinho(visual, n, g)
	local a, b, c, d = math.huge, -math.huge, math.huge, -math.huge
	for _, p in ipairs((visual or n:FindFirstChild("Ninho_Natural") or n):GetDescendants()) do if p:IsA("BasePart") and p.Transparency < 1 and p.Name ~= "Ovo_Dragao" and p.Name ~= "Ovo" and p.Name ~= "OvoVisual" then
		a, b, c, d = math.min(a, p.Position.X), math.max(b, p.Position.X), math.min(c, p.Position.Z), math.max(d, p.Position.Z) end end
	return a < math.huge and Vector3.new((a + b) / 2, g.Y, (c + d) / 2) or g
end
local function lugarPosto(c0, B, d, ignora, fechado, ct)                     -- ct = contorno do corpo (focinho, lado, cauda); sem ele, o do dragao
	local cF, cL, cT = ct and ct.X or 20, ct and ct.Y or 27, ct and ct.Z or 20; local curto = ct and cT + 3 or 25
	local lv = RaycastParams.new(); lv.FilterType = Enum.RaycastFilterType.Exclude; lv.FilterDescendantsInstances = ignora
	local function piso(q, y) local r = workspace:Raycast(Vector3.new(q.X, y + 13, q.Z), Vector3.new(0, -40, 0), lv); return r and r.Position end
	local melhor, nota, dirM
	for _, folga in ipairs(ct and { cT + 7, cT + 12, curto } or { 30, 35, 25 }) do for i = 0, 31 do for _, vira in ipairs(fechado and { 0 } or folga == curto and { 0 } or { 0, 45, -45, 85, -85 }) do      -- ao ar livre pode ficar de lado, se o chao for mais plano assim
		local a = i / 32 * math.pi * 2; local r = CFrame.Angles(0, a, 0):VectorToWorldSpace(d); local v = CFrame.Angles(0, math.rad(vira), 0):VectorToWorldSpace(r); local t = v:Cross(Vector3.yAxis).Unit
		local m = piso(c0 + r * (B + folga), c0.Y)
		if m then
			local ok, soma, k, ant = true, 0, 0, nil
			for s = -cT, cF, 5 do                                            -- da cauda ao focinho, e 6 para cada lado
				for _, l in ipairs({ 0, 6, -6 }) do
					local h = piso(m + v * s + t * l, ant or m.Y); if not h then ok = false; break end
					if l == 0 then if ant and math.abs(h.Y - ant) > 3.2 then ok = false; break end; ant = h.Y end
					local dv = h.Y - m.Y; soma += dv * dv; k += 1
				end
				if not ok then break end
			end
			if ok then for _, l in ipairs(cL < 20 and { cL * 0.8, -cL * 0.8 } or { 14, -14, 24, -24 }) do local h = piso(m + v * 5 + t * l, m.Y); if not h or math.abs(h.Y - m.Y) > 9 then ok = false; break end; local dv = (h.Y - m.Y) * 0.6; soma += dv * dv; k += 1 end end      -- embaixo das asas
			if ok then
				local alto = m + Vector3.new(0, 9, 0); ok = not workspace:Raycast(alto, Vector3.new(0, 12, 0), lv) and not workspace:Raycast(alto, v * (cF + 5), lv)
				for _, w in ipairs({ t * cL, t * -cL }) do for _, o in ipairs({ 0, 9 }) do if ok and workspace:Raycast(alto + v * o, w, lv) then ok = false end end end
			end
			if ok then
				local n = math.sqrt(soma / k) * (fechado and 1.5 or 2.4) + math.min(a, math.pi * 2 - a) * (fechado and 1.6 or 0.15) + math.abs(vira) * 0.008 + math.abs(m.Y - c0.Y) * 0.25 + (folga == curto and 3 or folga >= 33 and 1 or 0)
				if not nota or n < nota then melhor, nota, dirM = m, n, v end
			end
		end
	end end end
	return melhor, dirM, nota
end
-- 26/12: ninho ao ar livre vai para o pedaco de chao mais plano e livre perto do marcador (na crista a beira da coroa ficava descolada do chao)
local rTerra = RaycastParams.new(); rTerra.FilterType = Enum.RaycastFilterType.Include; rTerra.FilterDescendantsInstances = { workspace.Terrain }; rTerra.IgnoreWater = true
local planos = {}
local function lugarPlano(id, g)
	if planos[id] then return planos[id] end
	local function H(x, z) local r = workspace:Raycast(Vector3.new(x, g.Y + 25, z), Vector3.new(0, -90, 0), rTerra); return r and r.Position.Y or g.Y - 60 end
	local melhor, nota = g, math.huge
	for dx = -20, 20, 4 do for dz = -20, 20, 4 do
		local cx, cz = g.X + dx, g.Z + dz; local c0 = H(cx, cz)
		if math.abs(c0 - g.Y) < 10 and dx * dx + dz * dz <= 400 then
			local R, n, sx, sz, med, hs = 11.5, 20, 0, 0, 0, {}
			for i = 1, n do local a = i / n * math.pi * 2; local h = H(cx + math.cos(a) * R, cz + math.sin(a) * R) - c0; hs[i] = h; sx += h * math.cos(a); sz += h * math.sin(a); med += h / (n + 1) end
			local gx, gz = sx * 2 / n / R, sz * 2 / n / R; local vao, sobra = 0, 0
			for i = 1, n do local a = i / n * math.pi * 2; local d = med + (gx * math.cos(a) + gz * math.sin(a)) * R - hs[i]; vao = math.max(vao, d); sobra = math.max(sobra, -d) end
			local v = vao * 1.4 + sobra + math.sqrt(gx * gx + gz * gz) * 4 + math.sqrt(dx * dx + dz * dz) * 0.03
			if v < nota then
				local livre = true; for _, p in ipairs(workspace:GetPartBoundsInRadius(Vector3.new(cx, c0 + 2, cz), 14)) do if p.CanCollide and p.Transparency < 1 and math.max(p.Size.X, p.Size.Y, p.Size.Z) > 5 and not p:IsA("Terrain") and not p:FindFirstAncestorWhichIsA("Humanoid") then livre = false; break end end
				if livre then melhor, nota = Vector3.new(cx, c0, cz), v end
			end
		end
	end end
	planos[id] = melhor; return melhor
end
local function nascer(forma, sit)
	local F = C.formas[forma]; local marca = peca(sit, sit.ninho); if not marca then return nil, "sem marcador " .. sit.id end
	local visual = peca(sit, sit.visual); local p = marca.Position; local g = chao(p, 10) or p
	local n = Instance.new("Model"); n.Name = "NinhoDragao_" .. forma; n:SetAttribute("NinhoId", sit.id); n:SetAttribute("NinhoForma", forma); n:SetAttribute("Ativo", true)
	n.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	if visual then local o = Instance.new("ObjectValue"); o.Name = "Visual"; o.Value = visual; o.Parent = n; local r = workspace:Raycast(p + Vector3.new(0, 9, 0), Vector3.new(0, -26, 0)); if r then g = r.Position end      -- o ovo fica sobre o ninho que ja existe
	else g = lugarPlano(sit.id, g); ninhoNatural(forma, g, n) end
	local base = CFrame.new(g) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	-- 26/12: os tres ovos ficam em roda no meio do ninho e cada um assenta na altura do fundo embaixo dele (antes ficavam todos de um lado)
	local function assentado(q)
		local w = base * q; local ys = {}
		for _, d in ipairs({ Vector3.zero, Vector3.new(1.2, 0, 0), Vector3.new(-1.2, 0, 0), Vector3.new(0, 0, 1.2), Vector3.new(0, 0, -1.2) }) do      -- cinco pontos: um galho solto nao levanta o ovo
			local r = workspace:Raycast(Vector3.new(w.X, g.Y + 5, w.Z) + d, Vector3.new(0, -12, 0)); if r and math.abs(r.Position.Y - g.Y) < 4 then table.insert(ys, r.Position.Y) end
		end
		table.sort(ys); return w + Vector3.new(0, (ys[2] or ys[1] or g.Y) - w.Y, 0)
	end
	ovo(forma, assentado(CFrame.new(-1, 0, -2.2) * CFrame.Angles(0.05, 0, 0.06)), 6.6, "Ovo").Parent = n
	for i, q in ipairs({ CFrame.new(3.7, 0, -0.6) * CFrame.Angles(0.1, 0, -0.14), CFrame.new(-2.4, 0, 2.9) * CFrame.Angles(-0.14, 0, 0.1) }) do ovo(forma, assentado(q), 4.9 + i * 0.3, "OvoVisual").Parent = n end
	n.PrimaryPart = n.Ovo
	local ent = peca(sit, sit.entrada); if ent then n:SetAttribute("Entrada", ent.Position) end
	local pois = Instance.new("Folder"); pois.Name = "POIs"; pois.Parent = n
	for _, nome in ipairs({ "Pouso", "Decolagem", "Plataforma_Pouso", "Poleiro" }) do local f = achar(workspace, sit.pasta); local x = f and (f:FindFirstChild(nome) or f:FindFirstChild("Marcadores_V8") and f.Marcadores_V8:FindFirstChild(nome))
		if x and x:IsA("BasePart") then local q = Instance.new("Part"); q.Name = nome; q.Size = Vector3.one; q.Anchored = true; q.Transparency = 1; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false; q.Position = x.Position; q:SetAttribute("Tipo", nome == "Poleiro" and "Poleiro" or "Observacao"); q.Parent = pois end end
	n.Parent = workspace
	-- guardiao: entre o ninho e a saida, com os pes no chao
	local m = pacote[F.modelo]:Clone(); m.Name = F.modelo .. "_" .. sit.id; m:SetAttribute("Corpo", "Adulto"); Cores.pintar(m, forma, Cores.sorteia(forma))      -- 28/12: cada selvagem nasce com uma das 3 cores naturais
	for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") then x.Anchored = true; if x.Name:find("Sela") then x:Destroy() end end end                 -- selvagem nao usa sela
	local T = F.porte or 1; if T ~= 1 then m:ScaleTo(m:GetScale() * T); m:SetAttribute("Escala", T); for _, a in ipairs({ "CorpoRaio", "CorpoAltura", "RitmoAndarBase", "RitmoCorrerBase" }) do local v = m:GetAttribute(a); if v then m:SetAttribute(a, v * T) end end end      -- 29/12: adulto maior (usuario)
	for _, a in ipairs({ "TesteSomente", "TesteScriptsMontanhas", "VooDesbloqueado", "VooLivre", "Estagio" }) do m:SetAttribute(a, nil) end
	m:SetAttribute("GuardiaoNinho", n.Name); m:SetAttribute("GuardiaoId", F.modelo .. "_" .. sit.id); m:SetAttribute("NomeExibicao", F.nome); m:SetAttribute("DanoMult", C.danoGuardiao); m:SetAttribute("Porte", "colossal"); m:SetAttribute("MordidaEmMovimento", forma ~= "Glacial" or nil); m:SetAttribute("VidaMax", nil); m:SetAttribute("Vida", nil)
	local ref = Instance.new("ObjectValue"); ref.Name = "NinhoRef"; ref.Value = n; ref.Parent = m
	local saida = ent and ent.Position or (peca(sit, sit.pouso) and peca(sit, sit.pouso).Position) or (g + Vector3.new(30, 0, 0)); local d = (saida - g) * PLANO; d = d.Magnitude > 1 and d.Unit or Vector3.zAxis
	local tam = visual and select(2, visual:GetBoundingBox()) or Vector3.new(32, 0, 32); local R = math.max(tam.X, tam.Z) / 2; n:SetAttribute("Raio", R); n:SetAttribute("DistGuarda", R + 17)      -- o guardiao fica do lado de fora do ninho
	local pos = g + d * (R + 17); local gc, plano = lugarGuarda(g, R, d, { n, visual }); gc = gc or chao(pos, 40) or pos
	n:SetAttribute("Plano", plano); n:SetAttribute("DistGuarda", math.max(18, ((gc - g) * PLANO).Magnitude)); d = ((gc - g) * PLANO).Magnitude > 1 and ((gc - g) * PLANO).Unit or d
	local cab, quad = m.PrimaryPart:FindFirstChild("Cabeca", true), m.PrimaryPart:FindFirstChild("Quadril", true); local f0 = ((cab.WorldPosition - quad.WorldPosition) * PLANO).Unit
	local pv = m:GetPivot(); local giro = CFrame.Angles(0, math.atan2(d.X, d.Z) - math.atan2(f0.X, f0.Z), 0)
	-- DistGuarda (luta) continua medida pelo lugar de guarda; o descanso usa o posto
	local cn = centroNinho(visual, n, g); local B = R + (visual and 2 or 3); n:SetAttribute("Centro", cn); n:SetAttribute("Beira", B)
	local ct = m:GetAttribute("Contorno"); local posto, dirP = lugarPosto(cn, B, d, { n, visual, m }, ent ~= nil, (ct or Vector3.new(20, 27, 20)) * T); if not posto then posto, dirP = lugarPosto(cn, B, d, { n, visual, m }, ent ~= nil, ct) end
	if posto then n:SetAttribute("Posto", posto); n:SetAttribute("PostoDir", dirP); gc = posto; giro = CFrame.Angles(0, math.atan2(dirP.X, dirP.Z) - math.atan2(f0.X, f0.Z), 0)
	else warn("[Dragoes] " .. sit.id .. ": sem posto ao lado do ninho") end
	m:PivotTo(CFrame.new(gc.X, gc.Y + alturaPe(m), gc.Z) * giro * pv.Rotation); m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent; m.Parent = workspace
	ativos[n] = { forma = forma, sitio = sit.id, guardiao = m, t = os.clock() }; ultimo[forma] = sit.id
	return n, m
end
-- ovos que so enfeitavam o ninho do mapa: somem (o ovo de verdade aparece so onde ha guardiao)
for _, F in pairs(C.formas) do for _, sit in ipairs(F.sitios) do
	local v = peca(sit, sit.visual); if v then for _, x in ipairs(v:GetDescendants()) do if x:IsA("BasePart") and x.Name == "Ovo_Dragao" then x.Transparency = 1; x.CanCollide = false; x.CanQuery = false; x.CastShadow = false end end end
end end
local function sortear(forma)
	local L = {}; for _, s in ipairs(C.formas[forma].sitios) do local usado = s.id == ultimo[forma] and #C.formas[forma].sitios > 1; for _, a in pairs(ativos) do if a.sitio == s.id then usado = true end end
		local mp = not usado and peca(s, s.ninho); if mp then for n in pairs(ativos) do if n.PrimaryPart and ((n.PrimaryPart.Position - mp.Position) * PLANO).Magnitude < C.longeDe then usado = true end end end; if not usado then table.insert(L, s) end end
	return #L > 0 and L[rng:NextInteger(1, #L)] or nil
end
local function perto(p, dist) for _, q in ipairs(Players:GetPlayers()) do local r = q.Character and q.Character:FindFirstChild("HumanoidRootPart"); if r and (r.Position - p).Magnitude < dist then return true end end return false end
local function contar(forma) local k = 0; for _, a in pairs(ativos) do if a.forma == forma then k += 1 end end return k end

Terr.Eventos.OvoColetado.Event:Connect(function(_, _, _, ninho)
	local a = ativos[ninho]; if a then a.some = os.clock() + rng:NextNumber(C.voltaMin, C.voltaMax) end
end)
Terr.Eventos.OvoDevolvido.Event:Connect(function(ninho) local a = ativos[ninho]; if a then a.some = nil end end)      -- o ladrao caiu antes de escapar: o ovo volta
local function limpar(n) local a = ativos[n]; ativos[n] = nil; if a and a.guardiao and a.guardiao.Parent then a.guardiao:Destroy() end; n:Destroy() end
task.spawn(function()
	task.wait(2); local t0 = os.clock()
	while true do
		for n, a in pairs(ativos) do
			if a.some and os.clock() > a.some and not perto(n.PrimaryPart.Position, C.limpaDist) and not perto(a.guardiao:GetPivot().Position, C.limpaDist) then limpar(n) end
		end
		for forma in pairs(C.formas) do
			local alvo = 1 + math.floor(math.max(0, #Players:GetPlayers() - 1) / C.jogadoresPorNinho)
			if contar(forma) < alvo then
				local s = sortear(forma); local marca = s and peca(s, s.ninho); local inicio = os.clock() - t0 < 60
				if marca and (inicio or not perto(marca.Position, 260)) then local ok, x, y = pcall(nascer, forma, s); if not ok or not x then warn("[Dragoes] " .. forma .. ": " .. tostring(ok and y or x)) end end
			end
		end
		task.wait(5)
	end
end)
-- testes (so servidor)
local bf = Instance.new("BindableFunction"); bf.Name = "Dragoes_Teste"; bf.Parent = SS
bf.OnInvoke = function(cmd, a, b)
	if cmd == "lista" then local r = {}; for n, x in pairs(ativos) do table.insert(r, { forma = x.forma, sitio = x.sitio, ninho = n, guardiao = x.guardiao, some = x.some and x.some - os.clock() }) end; return r end
	if cmd == "nascer" then for n, x in pairs(ativos) do if x.forma == a then limpar(n) end end; for _, s in ipairs(C.formas[a].sitios) do if s.id == b then return nascer(a, s) end end end
	if cmd == "sumir" then for _, x in pairs(ativos) do if x.some then x.some = 0 end end end
end
