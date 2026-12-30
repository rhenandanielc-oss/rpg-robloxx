-- Leao_Aura (27/12): aura de LUZ da pele lendaria (atributo Skin = "lendario" no animal). So imagem e so nesta tela; nada muda na luta.
-- Regra do usuario para as lendarias (18/12): aura do elemento sempre ligada, suave parado, forte ao correr e nos poderes; apagada quando cai. Quem esta montado ve mais fraca.
-- Para o Leao: a juba e os veus de luz da pele acendem, raios de sol ficam atras da juba e pontinhos de luz sobem do corpo; correndo, eles ficam para tras como um rastro.
local Players, Run, UIS, CS = game:GetService("Players"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("CollectionService")
local eu = Players.LocalPlayer; local V = Vector3.new; local XZ = V(1, 0, 1)
local CEL = UIS.TouchEnabled and (not UIS.MouseEnabled or workspace:GetAttribute("TesteCelular") == true); local ALCANCE = CEL and 85 or 150; local RAIOS = require(game:GetService("ReplicatedStorage"):WaitForChild("Leao_Imagens")).raios
local FUMO, BRILHO = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local CLARO, MEIO, FUNDO = Color3.fromRGB(255, 242, 200), Color3.fromRGB(255, 220, 150), Color3.fromRGB(255, 196, 110)
local EIXO = { { "Cabeca", 3 }, { "Pescoco2", 5 }, { "Pescoco1", 5 }, { "Coluna2", 3.6 }, { "Quadril", 3.6 } }      -- osso, raio para o lado
local pasta = Instance.new("Folder"); pasta.Name = "Leao_Aura"; pasta.Parent = workspace; local L = {}
local function nova(c, pai, t) local x = Instance.new(c); for k, v in pairs(t) do x[k] = v end; x.Parent = pai; return x end
local function seq(...) local t = {}; for i, p in ipairs({ ... }) do t[i] = NumberSequenceKeypoint.new(p[1], p[2]) end; return NumberSequence.new(t) end
local function sorte(a, b) return a + math.random() * (b - a) end
local raio = RaycastParams.new(); raio.FilterType = Enum.RaycastFilterType.Include; raio.FilterDescendantsInstances = { workspace.Terrain }; raio.IgnoreWater = true
local function escalar(s, k) s.K = k; s.nevoa.Size = seq({ 0, 2.6 * k }, { 1, 6.5 * k }); s.halo.Size = UDim2.fromScale(38 * k, 38 * k); s.luzJ.Range = 22 * k; s.ouro.Size = seq({ 0, 0 }, { 0.2, 0.24 * math.max(k, 0.45) }, { 0.7, 0.16 * math.max(k, 0.45) }, { 1, 0 }); s.nuvem.Size = seq({ 0, 2.2 * k }, { 1, 7 * k }) end
local function peles(s) s.sa = {}; for _, x in ipairs(s.m:GetDescendants()) do if x:IsA("SurfaceAppearance") and x.Parent.Name ~= "Leao_Solar_Sela" then table.insert(s.sa, x) end end end
local function ligar(m)
	if L[m] then peles(L[m]) return end; local ossos = {}; for i, e in ipairs(EIXO) do local b = m:FindFirstChild(e[1], true); if not b then return end; ossos[i] = b end
	local p = nova("Part", pasta, { Name = "Aura", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one, CFrame = m:GetPivot() }); local s = { m = m, ossos = ossos, p = p, forca = 0, vel = 0, luz = 0, dito = -1 }
	s.an = nova("Attachment", p, {}); s.ae = nova("Attachment", p, {}); s.aj = nova("Attachment", p, {}); s.halo = nova("BillboardGui", s.aj, { LightInfluence = 0, Brightness = 1.6, MaxDistance = 170, Size = UDim2.fromScale(20, 20) }); s.raios = nova("ImageLabel", s.halo, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = RAIOS, ImageTransparency = 1, ImageColor3 = Color3.fromRGB(255, 232, 176) }); s.luzJ = nova("PointLight", s.aj, { Color = MEIO, Brightness = 0, Range = 22, Shadows = false })
	s.nevoa = nova("ParticleEmitter", s.an, { Texture = FUMO, Rate = 0, Color = ColorSequence.new(MEIO, FUNDO), LightEmission = 0.75, LightInfluence = 0.2, Lifetime = NumberRange.new(1, 1.9), Speed = NumberRange.new(1.5, 4), Drag = 1.2, SpreadAngle = Vector2.new(180, 5), EmissionDirection = Enum.NormalId.Front, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-16, 16), Transparency = seq({ 0, 1 }, { 0.25, 0.86 }, { 1, 1 }) })
	s.ouro = nova("ParticleEmitter", s.ae, { Texture = BRILHO, Rate = 0, ZOffset = -1.5, Color = ColorSequence.new(CLARO), LightEmission = 1, LightInfluence = 0, Brightness = 2, Lifetime = NumberRange.new(1.2, 2.6), Speed = NumberRange.new(0.8, 3), Drag = 0.6, Acceleration = V(0, 1.9, 0), SpreadAngle = Vector2.new(180, 180) })
	s.nuvem = nova("ParticleEmitter", s.ae, { Texture = FUMO, Enabled = false, Rate = 0, Color = ColorSequence.new(CLARO, FUNDO), LightEmission = 0.35, LightInfluence = 0.5, Lifetime = NumberRange.new(0.7, 1.4), Speed = NumberRange.new(7, 16), Drag = 3.2, SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-50, 50), Transparency = seq({ 0, 0.4 }, { 0.5, 0.66 }, { 1, 1 }) })
	escalar(s, m:GetAttribute("Escala") or 1); peles(s); s.pos = m:GetPivot().Position; s.C = {
		m:GetAttributeChangedSignal("Escala"):Connect(function() escalar(s, m:GetAttribute("Escala") or 1) end),
		m:GetAttributeChangedSignal("Pousou"):Connect(function() if s.perto then s.clarao = 1; s.nuvem:Emit(CEL and 6 or 14); s.ouro:Emit(CEL and 14 or 40) end end),
		m:GetAttributeChangedSignal("Rugiu"):Connect(function() if s.perto then s.clarao = 1.2; s.pulsa = os.clock() + 1.4; s.ouro:Emit(CEL and 12 or 34) end end),
		m:GetAttributeChangedSignal("Garrou"):Connect(function() if s.perto then s.clarao = 0.8; s.ouro:Emit(CEL and 6 or 16) end end) }; L[m] = s
end
local function desligar(m) local s = L[m]; if not s then return end; L[m] = nil; for _, c in ipairs(s.C) do c:Disconnect() end; s.p:Destroy() end
local function alvo(m, s)
	if m:GetAttribute("Incapacitado") or m:GetAttribute("Estado") == "Morto" or m:GetAttribute("Nadando") then return 0 end; if m:GetAttribute("EmAtaque") or (m:GetAttribute("RugidoAte") or 0) > workspace:GetServerTimeNow() then return 1 end; return 0.42 + 0.5 * math.clamp((s.vel / s.K - 9) / 13, 0, 1)
end
task.spawn(function() local r = game:GetService("ReplicatedStorage"):WaitForChild("Leao_Retrato", 60); r = r and r:WaitForChild("lendario", 10); if not r then return end; local g = r.Parent:FindFirstChild("Peles"); local function tem() return workspace:FindFirstChild("Leao_J" .. eu.UserId) or eu:GetAttribute("OvoLeao") ~= nil end; if CEL then repeat task.wait(1.5) until tem() end; game:GetService("ContentProvider"):PreloadAsync({ r }); if g then game:GetService("ContentProvider"):PreloadAsync(g:GetChildren()) end end)      -- sem isto a troca de aparencia pisca branco
local ms, qd, rel = 0, 0, os.clock()
Run.RenderStepped:Connect(function(dt)
	local c0 = os.clock(); dt = math.min(dt, 0.1); local cam = workspace.CurrentCamera.CFrame.Position
	for m, s in pairs(L) do
		if not m:IsDescendantOf(workspace) then desligar(m) continue end; local pv = m:GetPivot(); local d = ((pv.Position - s.pos) * XZ).Magnitude; s.pos = pv.Position; if d < 20 then s.vel += (d / math.max(dt, 1 / 240) - s.vel) * math.min(1, dt * 4) end
		s.perto = (pv.Position - cam).Magnitude < ALCANCE; local a = s.perto and alvo(m, s) or 0; s.forca += (a - s.forca) * (1 - math.exp(-dt * (a == 0 and 10 or 3.5))); if a == 0 and s.forca < 0.02 then s.forca = 0 end; local f = s.forca; local K = s.K; s.clarao = math.max(0, (s.clarao or 0) - dt / 0.8)
		local morto = m:GetAttribute("Estado") == "Morto" or m:GetAttribute("Incapacitado"); local luz = morto and 0.1 or 0.55 + 0.25 * math.sin(os.clock() * 1.4) + 1.5 * f + 2.4 * s.clarao; if math.abs(luz - s.luz) > 0.02 then s.luz = luz; for _, x in ipairs(s.sa) do x.EmissiveStrength = luz end end      -- os veios da pele respiram
		local eu_ = m:GetAttribute("CavaleiroUserId") == eu.UserId and 0.55 or 1; local rn = math.floor((CEL and 4 or 10) * f * eu_ + 0.5); if s.nevoa.Rate ~= rn then s.nevoa.Rate = rn end; local ro = math.floor((CEL and 8 or 24) * f * eu_ + 0.5); if s.ouro.Rate ~= ro then s.ouro.Rate = ro end
		if f > 0 then local i = math.random(1, #EIXO); local q = s.ossos[i].TransformedWorldCFrame.Position; s.ae.WorldPosition = q + V(sorte(-1, 1), sorte(-0.6, 0.8), sorte(-1, 1)) * EIXO[i][2] * K; s.an.WorldPosition = pv * V(sorte(-4, 4) * K, 0.7 * K, sorte(-8, 8) * K) end
		local pu = os.clock() < (s.pulsa or 0) and 0.5 + 0.5 * math.sin(os.clock() * 15) or 0; local j = s.ossos[3].TransformedWorldCFrame.Position; s.aj.WorldPosition = j - (cam - j).Unit * 3.4 * K; s.raios.Rotation += dt * (4 + 16 * f); s.raios.ImageTransparency = 1 - eu_ * math.min(0.8, f * (0.9 - 0.2 * f) * (0.88 + 0.12 * math.sin(os.clock() * 0.9)) + 0.3 * s.clarao + 0.22 * pu); s.luzJ.Brightness = f * 1.5 * eu_ + 1.6 * s.clarao + pu      -- halo atras da juba, como o sol nascendo
	end
	ms += os.clock() - c0; qd += 1; if os.clock() - rel >= 1 then eu:SetAttribute("AuraLeaoMs", math.floor(ms / qd * 1e5) / 100); ms, qd, rel = 0, 0, os.clock() end
end)
local function ver(m) if not m:IsDescendantOf(workspace) then return end; local function confere() if m:GetAttribute("Skin") == "lendario" and m:IsDescendantOf(workspace) then ligar(m) else desligar(m) end end; m:GetAttributeChangedSignal("Skin"):Connect(confere); task.defer(confere); m.DescendantAdded:Connect(function(x) if L[m] and x:IsA("SurfaceAppearance") then peles(L[m]) end end) end
for _, m in ipairs(CS:GetTagged("LeaoSelvagem")) do ver(m) end; CS:GetInstanceAddedSignal("LeaoSelvagem"):Connect(ver); CS:GetInstanceRemovedSignal("LeaoSelvagem"):Connect(desligar)
