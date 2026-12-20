-- AuraCrocodilo_Cliente (StarterPlayerScripts) — 18/12/2026 lote "Skin lendaria do Crocodilo" [PROVISORIO]
-- Aura de AGUA da skin lendaria (Config: skins[].aura = true). So visual e so neste cliente; nada e pedido ao servidor.
-- Decisoes do usuario (18/12): correntes de agua girando soltas no corpo, gotas e nevoa baixa; suave parado/andando, forte ao
-- correr e nos poderes; APAGA submerso (nao entregar a emboscada). Brilho permitido so nesta skin; os poderes seguem naturais.
--   * Le o atributo "Skin" do modelo (posto pelo SkinsCrocodilo_Servidor) e os estados ja existentes (Submerso, EmAtaque, PoderAtivo...).
--   * Conjunto fixo de fitas por crocodilo (reaproveitadas, nada e criado por quadro). Celular: menos fitas e gotas; longe: desliga.
--   * Quem esta montado nele ve a aura mais fraca e sem faixas altas (nao atrapalha a visao).
--   * Custo em atributos do jogador: AuraCrocMs (ms por quadro) e AuraCrocN (fitas acesas).
-- RETORNO: apagar este script.

local RS = game:GetService("ReplicatedStorage"); local RunService = game:GetService("RunService"); local UIS = game:GetService("UserInputService")
local eu = game:GetService("Players").LocalPlayer
local CFG = require(RS:WaitForChild("SkinsCrocodilo"):WaitForChild("Config"))
local COM_AURA = {}; for _, s in ipairs(CFG.skins) do if s.aura then COM_AURA[s.id] = true end end

local CELULAR = UIS.TouchEnabled and not UIS.KeyboardEnabled
if workspace:GetAttribute("TesteCelular") ~= nil then CELULAR = workspace:GetAttribute("TesteCelular") == true end
local N_FITAS = CELULAR and 6 or 9
local ALCANCE = CELULAR and 80 or 130
local SUAVE, FORTE = 0.6, 1.0                     -- forca parado/andando e correndo/poder
local V_TERRA, V_AGUA = {4, 8.5}, {8.3, 10.2}     -- studs/s: de suave a forte (anda 2,8 / corre 8,75 em terra; nada 8 / rapido 10,4)
local BRILHO = 1.6                                -- EmissiveStrength das linhas com forca total
local TEX = "rbxasset://textures/particles/smoke_main.dds"
local AGUA, FUNDA, CRISTA = Color3.fromRGB(74, 156, 210), Color3.fromRGB(38, 96, 165), Color3.fromRGB(214, 240, 250)

-- eixo do corpo: osso, raio para os lados, raio para cima
local EIXO = {{"Pescoco", 2.5, 2.1}, {"Coluna2", 3.5, 2.7}, {"Coluna1", 3.7, 2.9}, {"Pelve", 3.4, 2.7}, {"Cauda2", 2.6, 2.2}, {"Cauda4", 1.9, 1.7}, {"Cauda6", 1.4, 1.3}}

local pasta = Instance.new("Folder"); pasta.Name = "FX_AuraCrocodilo"; pasta.Parent = workspace
local ativos = {}                                 -- [modelo] = estado
local function seq(...) local t = {}; for i, p in ipairs({...}) do t[i] = NumberSequenceKeypoint.new(p[1], p[2]) end; return NumberSequence.new(t) end
local function sorteio(a, b) return a + math.random() * (b - a) end

local function novaFita(suporte)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment"); a0.Parent = suporte; a1.Parent = suporte
	local corpo = Instance.new("Trail"); corpo.Name = "Corrente"; corpo.Attachment0 = a0; corpo.Attachment1 = a1; corpo.Enabled = false
	corpo.Color = ColorSequence.new(AGUA, FUNDA); corpo.FaceCamera = true                 -- lamina de agua lisa e translucida (sem cara de laser)
	corpo.LightEmission = 0.1; corpo.LightInfluence = 0.7; corpo.Lifetime = 0.85; corpo.MinLength = 0.05
	corpo.WidthScale = seq({0, 0.3}, {0.15, 0.9}, {0.4, 0.6}, {0.65, 0.75}, {1, 0.05}); corpo.Parent = suporte
	local b0, b1 = Instance.new("Attachment"), Instance.new("Attachment"); b0.Parent = suporte; b1.Parent = suporte
	local crista = Instance.new("Trail"); crista.Name = "Crista"; crista.Attachment0 = b0; crista.Attachment1 = b1; crista.Enabled = false   -- espuma: tranca com a lamina
	crista.Color = ColorSequence.new(CRISTA, AGUA); crista.FaceCamera = true; crista.LightEmission = 0.15; crista.LightInfluence = 0.7
	crista.Lifetime = 0.7; crista.MinLength = 0.05; crista.WidthScale = seq({0, 0.1}, {0.2, 0.26}, {0.5, 0.12}, {0.7, 0.2}, {1, 0.02}); crista.Parent = suporte
	local gota = Instance.new("ParticleEmitter"); gota.Name = "Gotas"; gota.Texture = TEX; gota.Color = ColorSequence.new(CRISTA)
	gota.LightEmission = 0.3; gota.LightInfluence = 0.6; gota.Size = seq({0, 0.36}, {1, 0.12}); gota.Transparency = seq({0, 0.1}, {0.7, 0.35}, {1, 1})
	gota.Lifetime = NumberRange.new(0.4, 0.8); gota.Speed = NumberRange.new(1.5, 5); gota.SpreadAngle = Vector2.new(180, 180)
	gota.Acceleration = Vector3.new(0, -26, 0); gota.Rate = 0; gota.Parent = a0
	return {a0 = a0, a1 = a1, b0 = b0, b1 = b1, corpo = corpo, crista = crista, gota = gota, espera = math.random() * 0.8, t = 0, dur = 0, on = false, ult = -1}
end

local function ligar(m)
	if ativos[m] then return end
	local ossos = {}
	for i, e in ipairs(EIXO) do local b = m:FindFirstChild(e[1], true); if not b then return end; ossos[i] = b end
	local corpo = m:FindFirstChild("Crocodilo_Corpo"); if not corpo then return end
	local suporte = Instance.new("Part"); suporte.Name = "SuporteAura"; suporte.Anchored = true; suporte.Transparency = 1; suporte.Size = Vector3.one
	suporte.CanCollide = false; suporte.CanQuery = false; suporte.CanTouch = false; suporte.CastShadow = false; suporte.CFrame = m:GetPivot(); suporte.Parent = pasta
	local e = {m = m, corpo = corpo, ossos = ossos, suporte = suporte, fitas = {}, nevoas = {}, forca = 0, vel = 0, pos = m:GetPivot().Position, p = {}, S = m:GetAttribute("Escala") or 1}   -- 20/12 Idades: aura do tamanho do corpo
	m:GetAttributeChangedSignal("Escala"):Connect(function()   -- 20/12 lote "Crescer devagar": o corpo cresce aos poucos; a aura acompanha
		e.S = m:GetAttribute("Escala") or 1; for _, nv in ipairs(e.nevoas) do nv.n.Size = seq({0, 1.6 * e.S}, {1, 4.2 * e.S}) end
	end)
	for i = 1, N_FITAS do e.fitas[i] = novaFita(suporte) end
	for i = 1, CELULAR and 1 or 2 do
		local a = Instance.new("Attachment"); a.Parent = suporte
		local n = Instance.new("ParticleEmitter"); n.Name = "Nevoa"; n.Texture = TEX; n.Color = ColorSequence.new(Color3.fromRGB(176, 214, 230))
		n.LightEmission = 0.1; n.LightInfluence = 0.9; n.Size = seq({0, 1.6 * e.S}, {1, 4.2 * e.S}); n.Transparency = seq({0, 1}, {0.25, 0.74}, {1, 1})
		n.Lifetime = NumberRange.new(1.4, 2.2); n.Speed = NumberRange.new(2, 4.5); n.Drag = 1.2; n.SpreadAngle = Vector2.new(180, 6)
		n.EmissionDirection = Enum.NormalId.Front; n.Rotation = NumberRange.new(0, 360); n.RotSpeed = NumberRange.new(-20, 20); n.Rate = 0; n.Parent = a
		e.nevoas[i] = {a = a, n = n}
	end
	ativos[m] = e
end

local function desligar(m)
	local e = ativos[m]; if not e then return end
	ativos[m] = nil; e.suporte:Destroy()
end

local function alvoForca(m, e)
	if m:GetAttribute("Submerso") or m:GetAttribute("Incapacitado") or m:GetAttribute("RefugioDesde") then return 0 end
	if e.corpo.Transparency > 0.5 then return 0 end
	if m:GetAttribute("PoderAtivo") == "Submersao" then return SUAVE end   -- descendo/emergindo: sem reforco, para nao chamar atencao
	if m:GetAttribute("EmAtaque") or m:GetAttribute("PoderAtivo") or m:GetAttribute("Giro") or m:GetAttribute("CaudaVarre") then return FORTE end
	local v = m:GetAttribute("EstadoChao") == "agua" and V_AGUA or V_TERRA
	return SUAVE + (FORTE - SUAVE) * math.clamp((e.vel - v[1]) / (v[2] - v[1]), 0, 1)
end

-- ponto em volta do corpo: s = lugar no eixo (1..#EIXO), a = angulo da volta
local function ponto(e, s, a, folga)
	local i = math.clamp(math.floor(s), 1, #EIXO - 1); local u = math.clamp(s - i, 0, 1)
	local p0, p1 = e.p[i], e.p[i + 1]; local c = p0:Lerp(p1, u)
	local dir = p1 - p0; dir = dir.Magnitude > 0.01 and dir.Unit or Vector3.zAxis
	local lado = dir:Cross(Vector3.yAxis); lado = lado.Magnitude > 0.01 and lado.Unit or Vector3.xAxis
	local rl = EIXO[i][2] + (EIXO[i + 1][2] - EIXO[i][2]) * u + folga; local rv = EIXO[i][3] + (EIXO[i + 1][3] - EIXO[i][3]) * u + folga * 0.6; rl *= e.S; rv *= e.S
	local y = math.sin(a) * rv; if y < 0 then y *= 0.55 end            -- por baixo passa rente, sem entrar no chao
	return c + lado * (math.cos(a) * rl) + Vector3.yAxis * y
end

local function apagarFita(f) if f.on then f.on = false; f.corpo.Enabled = false; f.crista.Enabled = false; f.gota.Rate = 0 end end

local custo, quadros, relogio = 0, 0, os.clock()
RunService.RenderStepped:Connect(function(dt)
	local c0 = os.clock(); local acesas = 0
	local cam = workspace.CurrentCamera.CFrame.Position
	for m, e in pairs(ativos) do
		if not m:IsDescendantOf(workspace) then desligar(m); continue end
		local pv = m:GetPivot(); local passo = (pv.Position - e.pos).Magnitude; e.pos = pv.Position
		if passo < 30 then e.vel += (passo / math.max(dt, 1 / 240) - e.vel) * math.min(1, dt * 5) end
		local longe = (pv.Position - cam).Magnitude > ALCANCE
		local alvo = longe and 0 or alvoForca(m, e)
		e.forca += (alvo - e.forca) * math.min(1, dt * (alvo < e.forca and alvo == 0 and 8 or 3))
		if alvo == 0 and e.forca < 0.02 then e.forca = 0 end
		local f0 = e.forca
		local sa = e.corpo:FindFirstChildOfClass("SurfaceAppearance")       -- linhas do corpo respiram; de longe continuam acesas
		if sa then
			local bl = BRILHO * (longe and SUAVE or f0) * (0.88 + 0.12 * math.sin(c0 * 1.8))
			if math.abs(sa.EmissiveStrength - bl) > 0.03 or (bl == 0 and sa.EmissiveStrength ~= 0) then sa.EmissiveStrength = bl end
		end
		if f0 == 0 then
			for _, f in ipairs(e.fitas) do apagarFita(f) end; for _, n in ipairs(e.nevoas) do if n.n.Rate ~= 0 then n.n.Rate = 0 end end
			continue
		end
		local montadoEu = m:GetAttribute("CavaleiroUserId") == eu.UserId
		local visao = montadoEu and 0.6 or 1
		for i, b in ipairs(e.ossos) do e.p[i] = b.TransformedWorldCFrame.Position end
		e.suporte.CFrame = CFrame.new(pv.Position)
		for _, f in ipairs(e.fitas) do
			if not f.on then
				f.espera -= dt * (0.5 + f0)
				if f.espera <= 0 then                                           -- nova volta: lugar, sentido e tamanho sorteados
					f.on = true; f.t = 0; f.dur = sorteio(1.2, 1.9) / (0.7 + 0.5 * f0)
					f.fase = math.random() * 6.28; f.s = sorteio(1.1, #EIXO - 0.6); f.anda = sorteio(1.4, 3.4) * (math.random() < 0.75 and 1 or -1)
					f.giro = math.rad(sorteio(220, 460)) * (math.random() < 0.5 and -1 or 1); f.folga = sorteio(0.5, 1.5)
					f.a = montadoEu and math.rad(sorteio(170, 370)) or math.random() * 6.28
					if montadoEu then f.giro = math.rad(sorteio(60, 110)) * math.sign(f.giro) end   -- quem monta: so voltas baixas, dos lados
					f.larg = sorteio(0.6, 1.15) * e.S; f.ult = -1; if f.s + f.anda > #EIXO or f.s + f.anda < 1 then f.anda = -f.anda end
					local p = ponto(e, f.s, f.a, f.folga); f.a0.WorldPosition = p; f.a1.WorldPosition = p + Vector3.yAxis * f.larg; f.b0.WorldPosition = p; f.b1.WorldPosition = p + Vector3.yAxis * f.larg
					f.corpo:Clear(); f.crista:Clear(); f.corpo.Enabled = true; f.crista.Enabled = true
				end
			end
			if f.on then
				f.t += dt; local u = f.t / f.dur
				if u >= 1 then apagarFita(f); f.espera = sorteio(0.05, 0.4)
				else
					acesas += 1
					local s = math.clamp(f.s + f.anda * u, 1, #EIXO); local a = f.a + f.giro * u
					local p = ponto(e, s, a, f.folga + 0.3 * math.sin(f.t * 11 + f.fase) + 0.15 * math.sin(f.t * 23))
					f.a0.WorldPosition = p; f.a1.WorldPosition = p + Vector3.yAxis * f.larg
					local q = ponto(e, s, a, f.folga + 0.45 * math.sin(f.t * 9 + f.fase + 2)) + Vector3.yAxis * (0.35 * math.cos(f.t * 13 + f.fase))
					f.b0.WorldPosition = q; f.b1.WorldPosition = q + Vector3.yAxis * f.larg
					local vis = math.floor(math.sin(u * math.pi) ^ 0.6 * f0 * visao * 16 + 0.5) / 16   -- em degraus: nao refaz a sequencia todo quadro
					if vis ~= f.ult then
						f.ult = vis
						f.corpo.Transparency = seq({0, 1 - 0.62 * vis}, {0.6, 1 - 0.4 * vis}, {1, 1}); f.crista.Transparency = seq({0, 1 - 0.8 * vis}, {0.6, 1 - 0.5 * vis}, {1, 1})
						f.gota.Rate = (CELULAR and 8 or 26) * vis * (0.4 + 0.6 * f0)
					end
				end
			end
		end
		for i, n in ipairs(e.nevoas) do
			local q = e.p[i == 1 and 3 or 5]; n.a.WorldPosition = Vector3.new(q.X, q.Y - 1.6 * e.S, q.Z)
			local r = math.floor((CELULAR and 3 or 5) * f0 * visao + 0.5); if n.n.Rate ~= r then n.n.Rate = r end
		end
	end
	custo += os.clock() - c0; quadros += 1
	if os.clock() - relogio >= 1 then
		eu:SetAttribute("AuraCrocMs", math.floor(custo / math.max(quadros, 1) * 1e5) / 100); eu:SetAttribute("AuraCrocN", acesas)
		custo, quadros, relogio = 0, 0, os.clock()
	end
end)

local vistos = setmetatable({}, {__mode = "k"})
local function ver(corpo)
	local m = corpo.Parent; if not m or not m:IsA("Model") or vistos[m] then return end
	vistos[m] = true
	local function conferir()
		if COM_AURA[m:GetAttribute("Skin") or ""] and m:IsDescendantOf(workspace) then ligar(m) else desligar(m) end
	end
	m:GetAttributeChangedSignal("Skin"):Connect(conferir)
	m.AncestryChanged:Connect(function() task.defer(conferir) end)
	task.defer(conferir)
end
for _, d in ipairs(workspace:GetDescendants()) do if d.Name == "Crocodilo_Corpo" then ver(d) end end
workspace.DescendantAdded:Connect(function(d) if d.Name == "Crocodilo_Corpo" then task.defer(ver, d) end end)
