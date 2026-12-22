-- Vento da Floresta Ancestral (cliente) V4 - 22/12/2026, aprovado pelo usuario. Mesma conta e mesmo visual da V3; muda so COMO acha o
-- que esta perto: o mapa e dividido em quadrados (grade), em vez de percorrer as ~66 mil plantas a cada 0,6 s (travada de ~50 ms) e as
-- ~7,8 mil arvores 20 vezes por segundo. V3 guardada em ServerStorage.Backup_Floresta_Vento_V3_2212.
-- Perto do jogador: samambaias, capins, flores e plantas balancam (fase propria por fronde); copas oscilam de leve. Nada anima ao longe.
local RS = game:GetService("RunService")
local CS = game:GetService("CollectionService")
local FCH = Enum.BulkMoveMode.FireCFrameChanged
local PLANT_RANGE, MAX_ACTIVE = 75, 450
local CEL_P, CEL_A = 80, 130                       -- lado do quadrado: plantas e arvores
local ALC_MONT, ALC = 520, 300                     -- alcance das copas (montanha/pantano/tundra e demais)
local gradeP, gradeA, plantas, arvores = {}, {}, {}, {}

local function chave(x, z) return x * 100003 + z end
local function poe(g, lado, m, d)
	d.k = chave(d.pos.X // lado, d.pos.Z // lado)
	local c = g[d.k]; if not c then c = {}; g[d.k] = c end
	c[m] = d
end
local function tira(g, reg, m)
	local d = reg[m]; if not d then return end
	local c = g[d.k]; if c then c[m] = nil; if not next(c) then g[d.k] = nil end end
	reg[m] = nil
end
local function regArvore(m)
	if arvores[m] then return end
	local pv = m:GetPivot(); local pos = pv.Position; local bio = m:GetAttribute("Bioma")
	-- Montanhas: vento mais forte com a altitude; Tundra: coniferas balancam pouco nos vales; Costas: gira no topo; Corrompidas: pouco
	local alt = bio == "Montanhas" and math.clamp((pos.Y - 150) / 650, 0, 1) or bio == "Tundra" and math.clamp((pos.Y - 40) / 240, 0, 1) or 0
	local amp = (0.8 + math.random() * 0.7) * (1 + 1.2 * alt) * (bio == "Costas" and 1.35 or bio == "Corrompidas" and 0.8 or 1)
	local mont = bio == "Montanhas" or bio == "Pantano" or bio == "Tundra"
	local d = {pivot = pv, phase = math.random() * 6.28, amp = amp, pos = pos, mont = mont, alc = mont and ALC_MONT or ALC, topo = bio == "Costas"}
	arvores[m] = d; poe(gradeA, CEL_A, m, d)
end
local function regPlanta(m)
	if plantas[m] then return end
	local nm = m.Name; local pv = m:GetPivot(); local pos = pv.Position
	local kind = nm:find("Samambaia") and 1 or (nm:find("Flor") or nm:find("Capim") or nm:find("Grama")) and 1.25 or 0.7
	if m:GetAttribute("Bioma") == "Montanhas" then kind *= 1 + 1.2 * math.clamp((pos.Y - 150) / 650, 0, 1) end
	local d = {pivot = pv, phase = math.random() * 6.28, kind = kind, pos = pos}
	plantas[m] = d; poe(gradeP, CEL_P, m, d)
end
-- peca = {MeshPart, CFrame original, CFrame relativo ao pivo}
local function montaPlanta(m, d)
	d.parts = {}; local inv = d.pivot:Inverse()
	for _, p in m:GetDescendants() do if p:IsA("MeshPart") then table.insert(d.parts, {p, p.CFrame, inv * p.CFrame}) end end
end
local function montaArvore(m, d)
	d.parts = {}; local copa
	for _, p in m:GetDescendants() do if p:IsA("MeshPart") and p.Name:find("_Copa") then table.insert(d.parts, {p, p.CFrame}); copa = p end end
	-- nas montanhas a copa gira em torno da propria base (topo do tronco): tronco e raizes nao se deformam
	if copa and d.mont then d.pivot = CFrame.new(m:GetPivot().Position:Lerp(copa.Position, 0.35)) end
	if copa and d.topo then d.pivot = CFrame.new(copa.Position - Vector3.new(0, copa.Size.Y * 0.4, 0)) end
	local inv = d.pivot:Inverse()
	for _, e in d.parts do e[3] = inv * e[2] end
end
local function volta(d)
	local ps, cf = {}, {}
	for _, e in d.parts or {} do if e[1].Parent then table.insert(ps, e[1]); table.insert(cf, e[2]) end end
	if #ps > 0 then workspace:BulkMoveTo(ps, cf, FCH) end
end

CS:GetInstanceAddedSignal("ArvoreBlender"):Connect(regArvore)
CS:GetInstanceAddedSignal("PlantaBlender"):Connect(regPlanta)
CS:GetInstanceRemovedSignal("ArvoreBlender"):Connect(function(m) tira(gradeA, arvores, m) end)
CS:GetInstanceRemovedSignal("PlantaBlender"):Connect(function(m) tira(gradeP, plantas, m) end)
task.spawn(function()                                -- registro inicial em partes, sem travar a entrada
	for i, m in CS:GetTagged("ArvoreBlender") do if m.Parent then regArvore(m) end; if i % 1000 == 0 then task.wait() end end
	for i, m in CS:GetTagged("PlantaBlender") do if m.Parent then regPlanta(m) end; if i % 1000 == 0 then task.wait() end end
end)

local plAtivas, plSet, arAtivas, arSet = {}, {}, {}, {}
local function escolhePlantas(cp)
	local cand = {}; local a, b = cp.X // CEL_P, cp.Z // CEL_P
	for i = a - 1, a + 1 do for j = b - 1, b + 1 do
		for m, d in gradeP[chave(i, j)] or {} do
			if m.Parent then
				local v = d.pos - cp; local q = v:Dot(v)
				if q < PLANT_RANGE * PLANT_RANGE then table.insert(cand, {m, d, q}) end
			end
		end
	end end
	if #cand > MAX_ACTIVE then table.sort(cand, function(x, y) return x[3] < y[3] end) end
	local ns, nl = {}, {}
	for i = 1, math.min(#cand, MAX_ACTIVE) do
		local d = cand[i][2]; ns[d] = true; nl[i] = d
		if not d.parts then montaPlanta(cand[i][1], d) end
	end
	for d in plSet do if not ns[d] then volta(d) end end
	plSet, plAtivas = ns, nl
end
local function escolheArvores(cp)
	local ns, nl = {}, {}; local n = math.ceil(ALC_MONT / CEL_A); local a, b = cp.X // CEL_A, cp.Z // CEL_A
	for i = a - n, a + n do for j = b - n, b + n do
		for m, d in gradeA[chave(i, j)] or {} do
			if m.Parent and (d.pos - cp).Magnitude < d.alc then
				if not d.parts or #d.parts == 0 then montaArvore(m, d) end
				ns[d] = true; table.insert(nl, d)
			end
		end
	end end
	for d in arSet do if not ns[d] then volta(d) end end
	arSet, arAtivas = ns, nl
end

local acc, scan = 0, 1
RS.Heartbeat:Connect(function(dt)
	acc += dt; scan += dt
	local cam = workspace.CurrentCamera; if not cam then return end
	local t = os.clock(); local cp = cam.CFrame.Position
	if scan > 0.6 then scan = 0; escolhePlantas(cp); escolheArvores(cp) end
	if acc < 0.05 then return end
	acc = 0
	local gust = 0.65 + 0.35 * math.sin(t * 0.13) * math.sin(t * 0.07 + 1.3) + 0.25 * math.sin(t * 0.9) * math.sin(t * 0.31)
	local ps, cf, n = {}, {}, 0
	for _, d in plAtivas do
		local k = d.kind * math.clamp((PLANT_RANGE - (d.pos - cp).Magnitude) / 25, 0, 1)
		for i, e in d.parts do
			if e[1].Parent then
				local ph = d.phase + i * 0.85
				local a = gust * (1 + 0.4 * math.sin(t * 1.9 + ph))
				local rot = CFrame.Angles(math.rad(5.5) * k * a * math.sin(t * 1.5 + ph), math.rad(1.2) * k * a * math.sin(t * 0.8 + ph * 1.7), math.rad(6.2) * k * a * math.sin(t * 1.2 + ph * 0.7))
				n += 1; ps[n] = e[1]; cf[n] = d.pivot * rot * e[3]
			end
		end
	end
	for _, d in arAtivas do
		local a = d.amp * gust
		local ax = math.rad(1.4) * a * math.sin(t * 0.9 + d.phase)
		local az = math.rad(1.8) * a * (math.sin(t * 0.6 + d.phase * 1.3) + 0.4 * math.sin(t * 1.7 + d.phase))
		local rot = d.pivot * CFrame.Angles(ax, 0, az)
		for _, e in d.parts do if e[1].Parent then n += 1; ps[n] = e[1]; cf[n] = rot * e[3] end end
	end
	if n > 0 then workspace:BulkMoveTo(ps, cf, FCH) end
end)
