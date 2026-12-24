-- AuraPelagem_Cliente (LocalScript em StarterPlayerScripts) — 18/12/2026 lote "Skins do lobo e do urso" [PROVISORIO]
-- Decisao do usuario (18/12): a 3a skin de cada animal e a lendaria, com aura do elemento: Lobo = ar, Urso = terra.
-- So visual: nao muda elemento, poder nem atributo. Sempre presente, discreta parado e mais forte ao correr.
-- 18/12 r2 (pedido do usuario): aura mais forte e aparente, nas cores da pelagem lendaria nova (vento verde-agua; obsidiana com veio de ouro, escolha do usuario).
-- O servidor (modulo Pelagens) poe a tag "AuraPelagem" e o atributo "AuraTipo" ("ar" | "terra") no modelo;
-- aqui cada cliente desenha so as auras perto da camera. Nada colide, nada tem sombra, nenhuma textura nova.
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local CFG = {
	distCheia = 90, distMax = 170, maxAuras = 4,                            -- alem de distMax some; no maximo 4 auras desenhadas
	velCheia = 28,                                                          -- studs/s em que a aura chega ao maximo
	ar = {fitas = 6, folhas = 9, giroParado = 1.4, giroCorrendo = 3.4, cor = Color3.fromRGB(70, 225, 215), forcaLuz = 0.6, luz = Color3.fromRGB(110, 235, 225), corFolha = Color3.fromRGB(122, 168, 92)},
	terra = {pedras = 12, fitas = 3, cor = Color3.fromRGB(255, 170, 30), forcaLuz = 0.35, giroParado = 0.6, giroCorrendo = 1.4, luz = Color3.fromRGB(255, 190, 70), cores = {Color3.fromRGB(42, 45, 56), Color3.fromRGB(30, 32, 40), Color3.fromRGB(56, 60, 74)}, corPo = Color3.fromRGB(96, 98, 110)},
}

-- 24/12 revisao [PROVISORIO]: no celular (toque sem teclado) so as 2 auras mais perto, ate 90 studs; o PC fica igual
do
	local UIS = game:GetService("UserInputService"); local cel = UIS.TouchEnabled and not UIS.KeyboardEnabled
	if workspace:GetAttribute("TesteCelular") ~= nil then cel = workspace:GetAttribute("TesteCelular") == true end
	if cel then CFG.maxAuras = 2; CFG.distMax = 90; CFG.distCheia = 45 end
end
local pasta = Instance.new("Folder"); pasta.Name = "AurasPelagem_Local"; pasta.Parent = workspace
local auras = {}                                                            -- [modelo] = estado

-- mede o animal inteiro (o urso tem varias pecas; a sela nao conta): peca maior + centro, altura, comprimento e frente no espaco dela
local function medir(modelo)
	local pecas, corpo, vol = {}, nil, 0
	for _, x in ipairs(modelo:GetDescendants()) do
		if x:IsA("MeshPart") and x.Transparency < 1 and not x.Name:find("Sela") then
			table.insert(pecas, x)
			local v = x.Size.X * x.Size.Y * x.Size.Z; if v > vol then corpo, vol = x, v end
		end
	end
	if not corpo then return nil end
	local mn, mx = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, x in ipairs(pecas) do
		for i = 0, 7 do
			local c = Vector3.new(i % 2 - 0.5, math.floor(i / 2) % 2 - 0.5, math.floor(i / 4) - 0.5) * x.Size
			local q = corpo.CFrame:PointToObjectSpace(x.CFrame:PointToWorldSpace(c)); mn = mn:Min(q); mx = mx:Max(q)
		end
	end
	local tam = mx - mn
	local eixos = {{v = Vector3.xAxis, t = tam.X}, {v = Vector3.yAxis, t = tam.Y}, {v = Vector3.zAxis, t = tam.Z}}
	table.sort(eixos, function(p, q) return math.abs(corpo.CFrame:VectorToWorldSpace(p.v).Y) > math.abs(corpo.CFrame:VectorToWorldSpace(q.v).Y) end)
	local frente = eixos[2].t > eixos[3].t and eixos[2] or eixos[3]          -- eixos[1] e o vertical
	return corpo, (mn + mx) / 2, eixos[1].t, frente.t, frente.v
end

local function parte(nome, tam, cor, mat)
	local p = Instance.new("Part"); p.Name = nome; p.Size = tam; p.Color = cor; p.Material = mat
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.Parent = pasta
	return p
end

local function criar(modelo)
	local tipo = modelo:GetAttribute("AuraTipo"); local C = CFG[tipo]
	if not C then return nil end
	local corpo, centro, alt, comp, frente = medir(modelo); if not corpo then return nil end
	local k = math.clamp(alt / 6, 0.3, 1)                                  -- 20/12: animal pequeno (Filhote) = aura menor e mais fina
	local a = {k = k, tipo = tipo, corpo = corpo, fase = math.random() * 6, forca = 0, pos = corpo.CFrame:PointToWorldSpace(centro), centro = centro, frente = frente, pecas = {}, fitas = {}, soltas = {}, emissores = {},
		alt = math.clamp(alt, 4 * k, 11), comp = math.clamp(comp, 6 * k, 14)}
	local base = parte("Base", Vector3.new(0.2, 0.2, 0.2), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
	base.Transparency = 1; a.base = base; table.insert(a.pecas, base)
	base.Size = Vector3.new(a.alt * 0.95, 0.4, a.comp * 1.1)               -- poeira, nevoa e faiscas nascem em volta das patas, nao no meio do corpo
	local centroLuz = Instance.new("Attachment"); centroLuz.Position = Vector3.new(0, a.alt * 0.35, 0); centroLuz.Parent = base
	a.luz = Instance.new("PointLight"); a.luz.Color = C.luz; a.luz.Range = a.alt * 1.9; a.luz.Brightness = 0; a.luz.Shadows = false; a.luz.Parent = centroLuz
	local function emissor(tex, cor, t0, t1, transp, vida, vel, min, max)
		local e = Instance.new("ParticleEmitter"); e.Texture = tex; e.Color = ColorSequence.new(cor); e.Size = NumberSequence.new(t0 * k, t1 * k)
		e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, transp), NumberSequenceKeypoint.new(1, 1)})
		e.Lifetime = NumberRange.new(vida * 0.7, vida); e.Speed = NumberRange.new(vel * k * 0.5, vel * k); e.SpreadAngle = Vector2.new(25, 25); e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(-60, 60); e.LightEmission = 0.8; e.LightInfluence = 0; e.EmissionDirection = Enum.NormalId.Top; e.Rate = 0; e.Parent = base
		table.insert(a.emissores, {e = e, min = min, max = max})
	end
	emissor("rbxasset://textures/particles/sparkles_main.dds", C.luz, 0.45, 0.1, 0, 2.2, 4, 12, 30)      -- faiscas subindo
	if tipo == "ar" then emissor("rbxasset://textures/particles/smoke_main.dds", C.cor, 1.6, 3.6, 0.72, 1.8, 3, 9, 24) end   -- nevoa do vento
	do
		for i = 1, C.fitas do
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment"); a0.Parent = base; a1.Parent = base
			local t = Instance.new("Trail"); t.Attachment0 = a0; t.Attachment1 = a1; t.Color = ColorSequence.new(C.cor)
			t.LightEmission = 0.45; t.LightInfluence = 0; t.Brightness = 1.15; t.FaceCamera = true; t.Lifetime = 1.5; t.MinLength = 0.05
			t.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.25, 1), NumberSequenceKeypoint.new(1, 0)})
			t.Enabled = false; t.Parent = base
			table.insert(a.fitas, {a0 = a0, a1 = a1, t = t, i = i})
		end
	end
	if tipo == "ar" then
		for i = 1, C.folhas do table.insert(a.soltas, {p = parte("Folha", Vector3.new(0.5, 0.05, 0.28) * k, C.corFolha, Enum.Material.SmoothPlastic), i = i}) end
	else
		for i = 1, C.pedras do
			local s = 0.60 + (i % 3) * 0.30
			local cor = C.cores[(i % #C.cores) + 1]
			local o = {p = parte("Pedra", Vector3.new(s, s * 0.7, s * 1.2), cor, Enum.Material.Slate), i = i}
			-- pedra lascada: 2o bloco torto + um veio dourado aceso (cor das rachaduras da skin)
			o.q = parte("Lasca", Vector3.new(s * 0.85, s * 0.85, s * 0.8), cor, Enum.Material.Slate); o.qc = CFrame.Angles(0.7, 0.5 + i, 0.6)
			table.insert(a.pecas, o.q)
			do
				o.n = parte("Veio", Vector3.new(s * 1.05, s * 0.2, s * 1.25), Color3.fromRGB(230, 130, 10), Enum.Material.Neon); o.nc = CFrame.Angles(0.14, 0, 0.18)
				table.insert(a.pecas, o.n)
			end
			table.insert(a.soltas, o)
		end
				local e = Instance.new("ParticleEmitter"); e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Color = ColorSequence.new(C.corPo)
		e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 4)})
		e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.35), NumberSequenceKeypoint.new(1, 1)})
		e.Lifetime = NumberRange.new(1.2, 2); e.Speed = NumberRange.new(1, 2.4); e.SpreadAngle = Vector2.new(80, 80)
		e.LightInfluence = 1; e.EmissionDirection = Enum.NormalId.Top; e.Rate = 0; e.Parent = base; table.insert(a.emissores, {e = e, min = 22, max = 48})
	end
	for _, s in ipairs(a.soltas) do table.insert(a.pecas, s.p) end
	return a
end

local function apagar(modelo) local a = auras[modelo]; if a then for _, p in ipairs(a.pecas) do p:Destroy() end; auras[modelo] = nil end end

-- quem esta perto da camera (revisto 2x por segundo)
local function escolher()
	local cam = workspace.CurrentCamera; if not cam then return end
	local l = {}
	for _, m in ipairs(CS:GetTagged("AuraPelagem")) do
		if m:IsDescendantOf(workspace) then
			local d = (m:GetPivot().Position - cam.CFrame.Position).Magnitude
			if d < CFG.distMax then table.insert(l, {m = m, d = d}) end
		end
	end
	table.sort(l, function(x, y) return x.d < y.d end)
	local ficam = {}
	for i = 1, math.min(#l, CFG.maxAuras) do
		local m = l[i].m; ficam[m] = true
		if auras[m] and (auras[m].tipo ~= m:GetAttribute("AuraTipo") or not auras[m].corpo:IsDescendantOf(m) or auras[m].corpo.Transparency >= 1) then apagar(m) end   -- 24/12 revisao: animal que sumiu (foi ao Refugio) nao deixa a aura girando sozinha
		if not auras[m] then auras[m] = criar(m) end
		if auras[m] then auras[m].longe = l[i].d > CFG.distCheia end
	end
	for m in pairs(auras) do if not ficam[m] then apagar(m) end end
end
task.spawn(function() while true do escolher(); task.wait(0.5) end end)

RunService.Heartbeat:Connect(function(dt)
	for _, a in pairs(auras) do
		if a.corpo.Parent then
			local C = CFG[a.tipo]
			local p = a.corpo.CFrame:PointToWorldSpace(a.centro)
			local v = (p - a.pos).Magnitude / math.max(dt, 1 / 240); a.pos = p
			if v > 200 then v = 0; for _, f in ipairs(a.fitas) do f.t:Clear() end end   -- teleporte (portal/Chamar): nao risca o mapa
			a.forca += (math.clamp(v / CFG.velCheia, 0, 1) - a.forca) * math.min(1, dt * 3)
			a.fase += dt * (C.giroParado + (C.giroCorrendo - C.giroParado) * a.forca)
			local chao = p.Y - a.alt * 0.5
			local eixo = a.corpo.CFrame:VectorToWorldSpace(a.frente)             -- frente do animal deitada no chao
			eixo = Vector3.new(eixo.X, 0, eixo.Z); eixo = eixo.Magnitude > 0.1 and eixo.Unit or Vector3.zAxis
			local lado = Vector3.new(-eixo.Z, 0, eixo.X)
			a.base.CFrame = CFrame.lookAlong(Vector3.new(p.X, chao + 0.9, p.Z), eixo)
			local function orbita(ang, rc, rl, h) return Vector3.new(p.X, chao + h, p.Z) + eixo * (math.cos(ang) * rc) + lado * (math.sin(ang) * rl) end
			local novaT = nil                                                    -- 24/12 revisao: so refaz a transparencia quando a forca muda de verdade
			if math.abs(a.forca - (a.forcaT or -1)) > 0.02 then a.forcaT = a.forca; novaT = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.22 - 0.20 * a.forca), NumberSequenceKeypoint.new(1, 1)}) end
			for _, f in ipairs(a.fitas) do
				local ang = a.fase * (1.3 + 0.12 * f.i) + f.i * 1.05
				local pos = orbita(ang, a.comp * 0.55, a.alt * 0.42, a.alt * (0.08 + 0.15 * f.i + 0.10 * math.sin(a.fase * 0.9 + f.i * 1.7)))
				local larg = (0.36 + 0.26 * a.forca) * a.k
				f.a0.WorldPosition = pos + Vector3.new(0, larg, 0); f.a1.WorldPosition = pos - Vector3.new(0, larg, 0)
				if novaT then f.t.Transparency = novaT end
				f.t.Enabled = not (a.longe and f.i > 3)
			end
			for _, o in ipairs(a.soltas) do
				local vis = not (a.longe and o.i % 2 == 0)
				if a.tipo == "ar" then
					local ang = -a.fase * 1.25 + o.i * 1.05
					local pos = orbita(ang, a.comp * 0.6, a.alt * 0.5, a.alt * (0.25 + 0.5 * ((o.i * 0.37 + a.fase * 0.05) % 1)))
					o.p.CFrame = CFrame.new(pos) * CFrame.Angles(a.fase * 2 + o.i, ang, a.fase * 1.4)
					o.p.Transparency = vis and (0.2 - 0.2 * a.forca) or 1
				else
					local ang = a.fase + o.i * math.pi * 2 / C.pedras
					local h = a.alt * (0.26 + 0.17 * (o.i % 3)) + 0.35 * math.sin(a.fase * 2.2 + o.i * 1.7) + a.forca * 0.8
					o.p.CFrame = CFrame.new(orbita(ang, a.comp * 0.58, a.alt * 0.52, math.max(0.3, h))) * CFrame.Angles(a.fase + o.i, a.fase * 0.7, o.i)
					o.p.Transparency = vis and 0 or 1
					o.q.CFrame = o.p.CFrame * o.qc; o.q.Transparency = o.p.Transparency
					if o.n then o.n.CFrame = o.p.CFrame * o.nc; o.n.Transparency = o.p.Transparency end
				end
			end
			for _, m in ipairs(a.emissores) do m.e.Rate = (a.longe and 0.5 or 1) * (m.min + (m.max - m.min) * a.forca) end
			a.luz.Brightness = a.longe and 0 or C.forcaLuz * (1 + a.forca + 0.2 * math.sin(a.fase * 2))
		end
	end
end)
