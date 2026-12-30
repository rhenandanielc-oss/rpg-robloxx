-- Bufalo_Aura (27/12): aura de TERRA da pele lendaria (atributo Skin = "lendario" no animal). So imagem e so nesta tela; nada muda na luta.
-- Regra do usuario para as lendarias (18/12): aura do elemento sempre ligada, suave parado, forte ao correr e nos poderes; apagada quando cai. Quem esta montado ve mais fraca.
-- Para o Bufalo: as fendas da pele acendem, poeira de ouro sobe do corpo, e lascas de pedra saltam do chao em volta dos cascos e caem de novo (nada fica parado no ar).
local Players, Run, UIS, CS = game:GetService("Players"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("CollectionService")
local eu = Players.LocalPlayer; local V = Vector3.new; local XZ = V(1, 0, 1)
local CEL = UIS.TouchEnabled and (not UIS.MouseEnabled or workspace:GetAttribute("TesteCelular") == true); local N, ALCANCE = CEL and 7 or 16, CEL and 85 or 150
local FUMO, BRILHO = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local CLARO, MEIO, FUNDO = Color3.fromRGB(255, 206, 110), Color3.fromRGB(206, 150, 70), Color3.fromRGB(110, 78, 46)
local EIXO = { { "Cabeca", 2.6 }, { "Corcova", 3.6 }, { "Coluna3", 5 }, { "Coluna1", 4 }, { "Pelve", 3.6 } }      -- osso, raio para o lado
local pasta = Instance.new("Folder"); pasta.Name = "Bufalo_Aura"; pasta.Parent = workspace; local L = {}
local function nova(c, pai, t) local x = Instance.new(c); for k, v in pairs(t) do x[k] = v end; x.Parent = pai; return x end
local function seq(...) local t = {}; for i, p in ipairs({ ... }) do t[i] = NumberSequenceKeypoint.new(p[1], p[2]) end; return NumberSequence.new(t) end
local function sorte(a, b) return a + math.random() * (b - a) end
local raio = RaycastParams.new(); raio.FilterType = Enum.RaycastFilterType.Include; raio.FilterDescendantsInstances = { workspace.Terrain }; raio.IgnoreWater = true
local function escalar(s, k) s.K = k; s.nevoa.Size = seq({ 0, 2.4 * k }, { 1, 7 * k }); s.ouro.Size = seq({ 0, 0 }, { 0.2, 0.24 * math.max(k, 0.45) }, { 0.7, 0.16 * math.max(k, 0.45) }, { 1, 0 }); s.nuvem.Size = seq({ 0, 2.2 * k }, { 1, 7 * k }) end
local function peles(s) s.sa = {}; for _, x in ipairs(s.m:GetDescendants()) do if x:IsA("SurfaceAppearance") and x.Parent.Name ~= "Bufalo_Colossal_Sela" then table.insert(s.sa, x) end end end
local function ligar(m)
	if L[m] then peles(L[m]) return end; local ossos = {}; for i, e in ipairs(EIXO) do local b = m:FindFirstChild(e[1], true); if not b then return end; ossos[i] = b end
	local p = nova("Part", pasta, { Name = "Aura", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one, CFrame = m:GetPivot() }); local s = { m = m, ossos = ossos, p = p, P = {}, forca = 0, vel = 0, luz = 0, dito = -1 }
	for i = 1, N do local t = sorte(0.28, 0.75) * (i % 4 == 0 and 0.5 or 1); s.P[i] = { t = t, p = nova("Part", pasta, { Name = "Lasca", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Material = i % 4 == 0 and Enum.Material.Neon or Enum.Material.Slate, Color = i % 4 == 0 and Color3.fromRGB(232, 108, 20) or Color3.fromRGB(104, 84, 62):Lerp(Color3.fromRGB(148, 122, 88), math.random()), Size = Vector3.one * 0.3 }), espera = sorte(0, 1.6) } end
	s.an = nova("Attachment", p, {}); s.ae = nova("Attachment", p, {})
	s.nevoa = nova("ParticleEmitter", s.an, { Texture = FUMO, Rate = 0, Color = ColorSequence.new(MEIO, FUNDO), LightEmission = 0.2, LightInfluence = 0.8, Lifetime = NumberRange.new(1.4, 2.4), Speed = NumberRange.new(1.5, 4), Drag = 1.2, SpreadAngle = Vector2.new(180, 5), EmissionDirection = Enum.NormalId.Front, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-16, 16), Transparency = seq({ 0, 1 }, { 0.25, 0.56 }, { 1, 1 }) })
	s.ouro = nova("ParticleEmitter", s.ae, { Texture = BRILHO, Rate = 0, ZOffset = -1.5, Color = ColorSequence.new(CLARO), LightEmission = 1, LightInfluence = 0, Brightness = 2, Lifetime = NumberRange.new(1.2, 2.6), Speed = NumberRange.new(0.8, 3), Drag = 0.6, Acceleration = V(0, 1.9, 0), SpreadAngle = Vector2.new(180, 180) })
	s.nuvem = nova("ParticleEmitter", s.ae, { Texture = FUMO, Enabled = false, Rate = 0, Color = ColorSequence.new(CLARO, FUNDO), LightEmission = 0.35, LightInfluence = 0.5, Lifetime = NumberRange.new(0.7, 1.4), Speed = NumberRange.new(7, 16), Drag = 3.2, SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-50, 50), Transparency = seq({ 0, 0.4 }, { 0.5, 0.66 }, { 1, 1 }) })
	escalar(s, m:GetAttribute("Escala") or 1); peles(s); s.pos = m:GetPivot().Position; s.C = {
		m:GetAttributeChangedSignal("Escala"):Connect(function() escalar(s, m:GetAttribute("Escala") or 1) end),
		m:GetAttributeChangedSignal("Pisou"):Connect(function() if s.perto then s.clarao = 1; s.nuvem:Emit(CEL and 8 or 18); s.ouro:Emit(CEL and 14 or 36); for _, x in ipairs(s.P) do x.espera = 0; x.forte = true end end end),
		m:GetAttributeChangedSignal("Guardou"):Connect(function() if s.perto then s.clarao = 1; s.ouro:Emit(CEL and 12 or 30) end end),
		m:GetAttributeChangedSignal("Impacto"):Connect(function() if s.perto then s.clarao = 0.8; s.nuvem:Emit(CEL and 5 or 12) end end) }; L[m] = s
end
local function desligar(m) local s = L[m]; if not s then return end; L[m] = nil; for _, c in ipairs(s.C) do c:Disconnect() end; for _, x in ipairs(s.P) do x.p:Destroy() end; s.p:Destroy() end
local function alvo(m, s)
	if m:GetAttribute("Incapacitado") or m:GetAttribute("Estado") == "Morto" or m:GetAttribute("Nadando") then return 0 end; if m:GetAttribute("EmAtaque") or (m:GetAttribute("GuardaBufalo") or 0) > workspace:GetServerTimeNow() then return 1 end; return 0.42 + 0.5 * math.clamp((s.vel / s.K - 9) / 13, 0, 1)
end
task.spawn(function() local r = game:GetService("ReplicatedStorage"):WaitForChild("Bufalo_Retrato", 60); r = r and r:WaitForChild("lendario", 10); if not r then return end; local g = r.Parent:FindFirstChild("Peles"); local function tem() return workspace:FindFirstChild("Bufalo_J" .. eu.UserId) or eu:GetAttribute("OvoBufalo") ~= nil end; if CEL then repeat task.wait(1.5) until tem() end; game:GetService("ContentProvider"):PreloadAsync({ r }); if g then game:GetService("ContentProvider"):PreloadAsync(g:GetChildren()) end end)      -- sem isto a troca de aparencia pisca branco
local ms, qd, rel = 0, 0, os.clock()
Run.RenderStepped:Connect(function(dt)
	local c0 = os.clock(); dt = math.min(dt, 0.1); local cam = workspace.CurrentCamera.CFrame.Position
	for m, s in pairs(L) do
		if not m:IsDescendantOf(workspace) then desligar(m) continue end; local pv = m:GetPivot(); local d = ((pv.Position - s.pos) * XZ).Magnitude; s.pos = pv.Position; if d < 20 then s.vel += (d / math.max(dt, 1 / 240) - s.vel) * math.min(1, dt * 4) end
		s.perto = (pv.Position - cam).Magnitude < ALCANCE; local a = s.perto and alvo(m, s) or 0; s.forca += (a - s.forca) * (1 - math.exp(-dt * (a == 0 and 10 or 3.5))); if a == 0 and s.forca < 0.02 then s.forca = 0 end; local f = s.forca; local K = s.K; s.clarao = math.max(0, (s.clarao or 0) - dt / 0.8)
		local morto = m:GetAttribute("Estado") == "Morto" or m:GetAttribute("Incapacitado"); local luz = morto and 0.1 or 0.55 + 0.25 * math.sin(os.clock() * 1.4) + 1.5 * f + 2.4 * s.clarao; if math.abs(luz - s.luz) > 0.02 then s.luz = luz; for _, x in ipairs(s.sa) do x.EmissiveStrength = luz end end      -- as fendas da pele respiram
		local eu_ = m:GetAttribute("CavaleiroUserId") == eu.UserId and 0.55 or 1; local rn = math.floor((CEL and 4 or 10) * f * eu_ + 0.5); if s.nevoa.Rate ~= rn then s.nevoa.Rate = rn end; local ro = math.floor((CEL and 8 or 24) * f * eu_ + 0.5); if s.ouro.Rate ~= ro then s.ouro.Rate = ro end
		if f > 0 then local i = math.random(1, #EIXO); local q = s.ossos[i].TransformedWorldCFrame.Position; s.ae.WorldPosition = q + V(sorte(-1, 1), sorte(-0.6, 0.8), sorte(-1, 1)) * EIXO[i][2] * K; s.an.WorldPosition = pv * V(sorte(-4, 4) * K, 0.7 * K, sorte(-8, 8) * K) end
		for _, x in ipairs(s.P) do                                             -- a lasca pula do chao perto dos cascos, gira e cai
			if x.v then x.v -= V(0, 34 * dt, 0); x.pos += x.v * dt; x.p.CFrame = CFrame.new(x.pos) * CFrame.Angles(x.g.X * os.clock(), x.g.Y * os.clock(), 0); if x.v.Y < 0 and x.pos.Y <= x.y then x.v = nil; x.p.Transparency = 1; x.espera = sorte(0.1, 1.5) / math.max(0.25, f) end
			elseif f > 0 then x.espera -= dt; if x.espera <= 0 then local an = sorte(0, 6.28); local q = pv * V(math.cos(an) * sorte(4.4, 6.6) * K, 0, math.sin(an) * sorte(6, 11) * K); local h = workspace:Raycast(q + V(0, 6, 0), V(0, -14, 0), raio); if h then local t = x.t * math.max(K, 0.5) * 1.1; x.p.Size = V(t, t * 0.6, t * 0.8); x.y = h.Position.Y - 0.1; x.pos = h.Position; x.v = V(math.cos(an) * 1.5, (x.forte and 21 or 9 + 7 * f) * math.sqrt(math.max(K, 0.5)) * sorte(0.75, 1.1), math.sin(an) * 1.5) + pv.LookVector * s.vel * 0.45; x.g = V(sorte(-7, 7), sorte(-7, 7), 0); x.forte = nil; x.p.Transparency = 0 else x.espera = 0.5 end end end
		end
	end
	ms += os.clock() - c0; qd += 1; if os.clock() - rel >= 1 then eu:SetAttribute("AuraBufMs", math.floor(ms / qd * 1e5) / 100); ms, qd, rel = 0, 0, os.clock() end
end)
local function ver(m) if not m:IsDescendantOf(workspace) then return end; local function confere() if m:GetAttribute("Skin") == "lendario" and m:IsDescendantOf(workspace) then ligar(m) else desligar(m) end end; m:GetAttributeChangedSignal("Skin"):Connect(confere); task.defer(confere); m.DescendantAdded:Connect(function(x) if L[m] and x:IsA("SurfaceAppearance") then peles(L[m]) end end) end
for _, m in ipairs(CS:GetTagged("BufaloSelvagem")) do ver(m) end; CS:GetInstanceAddedSignal("BufaloSelvagem"):Connect(ver); CS:GetInstanceRemovedSignal("BufaloSelvagem"):Connect(desligar)
