-- Basilisco_Aura (27/12): aura de VENENO da pele lendaria (atributo Skin = "lendario" no animal). So imagem e so nesta tela; nada muda na luta.
-- Regra do usuario para as lendarias (18/12): aura do elemento sempre ligada, suave parado, forte ao correr e nos poderes; some na Emboscada para nao entregar o ataque.
-- Para o Basilisco: vapor verde que sobe do corpo, nevoa baixa e esporos acesos. NADA de gota ou baba (correcao do usuario em 26/12: "nao deixar nada escorrido dele").
local Players, Run, UIS, CS = game:GetService("Players"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("CollectionService")
local eu = Players.LocalPlayer; local V = Vector3.new; local XZ = V(1, 0, 1)
local CEL = UIS.TouchEnabled and (not UIS.MouseEnabled or workspace:GetAttribute("TesteCelular") == true); local N, ALCANCE = CEL and 5 or 9, CEL and 85 or 150
local FUMO, BRILHO = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local CLARO, MEIO, FUNDO = Color3.fromRGB(150, 214, 74), Color3.fromRGB(78, 132, 40), Color3.fromRGB(26, 48, 22)
local EIXO = { { "Cabeca", 1.5, 1.5 }, { "Peito", 2.7, 2.4 }, { "Coluna1", 2.4, 2.3 }, { "Pelve", 2.3, 2.2 }, { "Cauda3", 1.6, 1.6 }, { "Cauda5", 1.1, 1.1 }, { "Cauda7", 0.7, 0.8 } }      -- osso, raio para o lado, raio para cima
local pasta = Instance.new("Folder"); pasta.Name = "Basilisco_Aura"; pasta.Parent = workspace; local L = {}
local function nova(c, pai, t) local x = Instance.new(c); for k, v in pairs(t) do x[k] = v end; x.Parent = pai; return x end
local function seq(...) local t = {}; for i, p in ipairs({ ... }) do t[i] = NumberSequenceKeypoint.new(p[1], p[2]) end; return NumberSequence.new(t) end
local function sorte(a, b) return a + math.random() * (b - a) end
local function escalar(s, k) s.K = k
	s.nevoa.Size = seq({ 0, 2.2 * k }, { 1, 6.5 * k }); s.esporo.Size = seq({ 0, 0 }, { 0.2, 0.2 * math.max(k, 0.45) }, { 0.7, 0.14 * math.max(k, 0.45) }, { 1, 0 }); s.sopro.Size = seq({ 0, 0.7 * k }, { 1, 5.2 * k }); s.vapor.Size = seq({ 0, 1.1 * k }, { 1, 4.4 * k }); s.nuvem.Size = seq({ 0, 2.4 * k }, { 1, 7.5 * k }) end
local function ligar(m)
	if L[m] then return end; local ossos = {}; for i, e in ipairs(EIXO) do local b = m:FindFirstChild(e[1], true); if not b then return end; ossos[i] = b end
	local p = nova("Part", pasta, { Name = "Aura", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one, CFrame = m:GetPivot() }); local s = { m = m, ossos = ossos, p = p, F = {}, q = {}, forca = 0, vel = 0, ang = 0 }
	for i = 1, N do                                                       -- fitas de veneno da Espiral
		local a, b = nova("Attachment", p, {}), nova("Attachment", p, {}); local t = nova("Trail", p, { Attachment0 = a, Attachment1 = b, Enabled = false, FaceCamera = true, LightEmission = 0.4, LightInfluence = 0.4, Lifetime = 0.95, MinLength = 0.08, Color = ColorSequence.new(CLARO, FUNDO), WidthScale = seq({ 0, 0.05 }, { 0.3, 0.26 }, { 0.7, 0.5 }, { 1, 0.75 }) }); s.F[i] = { a = a, b = b, t = t }
	end
	s.an = nova("Attachment", p, {}); s.ae = nova("Attachment", p, {}); s.ac = nova("Attachment", p, {})
	s.nevoa = nova("ParticleEmitter", s.an, { Texture = FUMO, Rate = 0, Color = ColorSequence.new(MEIO, FUNDO), LightEmission = 0.18, LightInfluence = 0.8, Lifetime = NumberRange.new(1.8, 2.8), Speed = NumberRange.new(1.5, 3.6), Drag = 1, SpreadAngle = Vector2.new(180, 5), EmissionDirection = Enum.NormalId.Front, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-16, 16), Transparency = seq({ 0, 1 }, { 0.25, 0.5 }, { 1, 1 }) })
	s.esporo = nova("ParticleEmitter", s.ae, { Texture = BRILHO, Rate = 0, Color = ColorSequence.new(CLARO), LightEmission = 1, LightInfluence = 0, Brightness = 2, Lifetime = NumberRange.new(1.2, 2.4), Speed = NumberRange.new(0.8, 3), Drag = 0.6, Acceleration = V(0, 1.6, 0), SpreadAngle = Vector2.new(180, 180) })
	s.vapor = nova("ParticleEmitter", s.ae, { Texture = FUMO, Rate = 0, Color = ColorSequence.new(CLARO, MEIO), LightEmission = 0.42, LightInfluence = 0.4, Lifetime = NumberRange.new(1.1, 1.9), Speed = NumberRange.new(0.6, 2), Drag = 0.4, Acceleration = V(0, 2.6, 0), SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), Transparency = seq({ 0, 1 }, { 0.2, 0.45 }, { 0.6, 0.68 }, { 1, 1 }) })
	s.nuvem = nova("ParticleEmitter", s.ae, { Texture = FUMO, Enabled = false, Rate = 0, Color = ColorSequence.new(CLARO, FUNDO), LightEmission = 0.35, LightInfluence = 0.5, Lifetime = NumberRange.new(0.7, 1.4), Speed = NumberRange.new(7, 16), Drag = 3.2, SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-50, 50), Transparency = seq({ 0, 0.35 }, { 0.5, 0.62 }, { 1, 1 }) })
	s.sopro = nova("ParticleEmitter", s.ac, { Texture = FUMO, Rate = 0, Color = ColorSequence.new(CLARO, MEIO), LightEmission = 0.4, LightInfluence = 0.4, Lifetime = NumberRange.new(0.5, 0.95), Speed = NumberRange.new(13, 21), Drag = 1.6, SpreadAngle = Vector2.new(9, 9), EmissionDirection = Enum.NormalId.Front, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60), Transparency = seq({ 0, 0.4 }, { 0.6, 0.7 }, { 1, 1 }) })
	escalar(s, m:GetAttribute("Escala") or 1); s.pos = m:GetPivot().Position; s.C = {
		m:GetAttributeChangedSignal("Escala"):Connect(function() escalar(s, m:GetAttribute("Escala") or 1) end),
		m:GetAttributeChangedSignal("Invisivel"):Connect(function() if not m:GetAttribute("Invisivel") and s.perto then s.forca = 1; s.nuvem:Emit(CEL and 10 or 22); s.esporo:Emit(CEL and 14 or 34) end end),      -- sai da Emboscada numa nuvem de veneno
		m:GetAttributeChangedSignal("Contragolpe"):Connect(function() if s.perto then s.nuvem:Emit(CEL and 5 or 12) end end),
		m:GetAttributeChangedSignal("EmAtaque"):Connect(function() local a = m:GetAttribute("EmAtaque"); if a and a:find("Mordida") and s.perto then task.delay(0.14, function() if L[m] == s then s.sopro:Emit(CEL and 3 or 6) end end) end end) }; L[m] = s
end
local function desligar(m) local s = L[m]; if not s then return end; L[m] = nil; for _, c in ipairs(s.C) do c:Disconnect() end; s.p:Destroy(); m:SetAttribute("AuraForca", nil) end
local function alvo(m, s)
	if m:GetAttribute("Invisivel") or m:GetAttribute("Incapacitado") or m:GetAttribute("Estado") == "Morto" then return 0 end
	if m:GetAttribute("Espiral") ~= nil or m:GetAttribute("EmAtaque") then return 1 end; return 0.5 + 0.45 * math.clamp((s.vel / s.K - 9) / 12, 0, 1)
end
local function apagar(f) f.on = false; f.t.Enabled = false end
task.spawn(function() local r = game:GetService("ReplicatedStorage"):WaitForChild("Basilisco_Retrato", 60); r = r and r:WaitForChild("Basilisco_lendario", 10); if r then game:GetService("ContentProvider"):PreloadAsync({ r }) end end)      -- sem isto a troca de aparencia pisca branco
local ms, qd, rel = 0, 0, os.clock()
Run.RenderStepped:Connect(function(dt)
	local c0 = os.clock(); dt = math.min(dt, 0.1); local cam = workspace.CurrentCamera.CFrame.Position
	for m, s in pairs(L) do
		if not m:IsDescendantOf(workspace) then desligar(m) continue end; local pv = m:GetPivot(); local d = ((pv.Position - s.pos) * XZ).Magnitude; s.pos = pv.Position; if d < 20 then s.vel += (d / math.max(dt, 1 / 240) - s.vel) * math.min(1, dt * 4) end
		s.perto = (pv.Position - cam).Magnitude < ALCANCE; local a = s.perto and alvo(m, s) or 0; s.forca += (a - s.forca) * (1 - math.exp(-dt * (a == 0 and 12 or 3.5))); if a == 0 and s.forca < 0.02 then s.forca = 0 end; local f0 = s.forca
		if math.abs((s.dito or -1) - f0) > 0.02 or f0 == 0 and s.dito ~= 0 then s.dito = f0; m:SetAttribute("AuraForca", f0) end      -- o Basilisco_Efeitos usa esta forca para acender as linhas do corpo
		local r = math.floor((CEL and 3 or 7) * f0 + 0.5); if s.nevoa.Rate ~= r then s.nevoa.Rate = r end; local rv = math.floor((CEL and 12 or 36) * f0 * (1 + 0.5 * math.clamp((s.vel / s.K - 9) / 12, 0, 1)) * (m:GetAttribute("CavaleiroUserId") == eu.UserId and 0.55 or 1) + 0.5); if s.vapor.Rate ~= rv then s.vapor.Rate = rv end; local re = math.floor((CEL and 5 or 15) * f0 + 0.5); if s.esporo.Rate ~= re then s.esporo.Rate = re end
		local olha = f0 > 0 and m:GetAttribute("EmAtaque") == "OlharPetrificante" and (CEL and 14 or 34) or 0; if s.sopro.Rate ~= olha then s.sopro.Rate = olha end
		if f0 == 0 then for _, f in ipairs(s.F) do if f.on then apagar(f) end end continue end
		local K = s.K; for i, b in ipairs(s.ossos) do s.q[i] = b.TransformedWorldCFrame.Position end; s.p.CFrame = CFrame.new(pv.Position); local i = math.random(2, 6); s.ae.WorldPosition = s.q[i] + V(sorte(-1, 1), sorte(0, 1), sorte(-1, 1)) * EIXO[i][2] * K; local j = math.random(2, 5); s.an.WorldPosition = V(s.q[j].X, pv.Position.Y + 0.7 * K, s.q[j].Z)
		local cab = s.ossos[1].TransformedWorldCFrame.Position; local fr = (cab - s.q[2]) * XZ; fr = fr.Magnitude > 0.1 and fr.Unit or pv.LookVector; s.ac.WorldCFrame = CFrame.lookAt(cab + fr * 3.4 * K, cab + fr * 9 * K - V(0, 0.8 * K, 0)); local esp = m:GetAttribute("Espiral") ~= nil; s.ang += dt * 3.6
		local meio = (s.q[2] + s.q[4]) * 0.5
		for n, f in ipairs(s.F) do                                             -- fitas so na Espiral, girando em volta dele (correndo, pareciam tiras rasgadas: la o rastro e a fumaca)
			if not esp then if f.on then apagar(f) end continue end
			if not f.on then f.on = true; f.u = 0; f.dur = sorte(0.95, 1.5); f.larg = sorte(1.3, 2.4) * K; f.fase = math.random() * 6.28; f.vis = -1; f.novo = true end
			f.u += dt / f.dur; if f.u >= 1 then apagar(f) continue end; local u = f.u; local an = s.ang + n / N * 6.28; local p = meio + V(math.cos(an), 0, math.sin(an)) * (6.2 + 0.8 * math.sin(u * 9 + f.fase)) * K + V(0, (-2.6 + 5.6 * u) * K, 0)
			f.a.WorldPosition = p; f.b.WorldPosition = p + V(0, f.larg, 0); if f.novo then f.novo = nil; f.t:Clear(); f.t.Enabled = true end
			local v = math.floor(math.sin(math.pi * u) ^ 0.7 * f0 * 12 + 0.5) / 12; if v ~= f.vis then f.vis = v; f.t.Transparency = seq({ 0, 1 }, { 0.2, 1 - 0.36 * v }, { 0.55, 1 - 0.24 * v }, { 1, 1 }) end
		end
	end
	ms += os.clock() - c0; qd += 1; if os.clock() - rel >= 1 then eu:SetAttribute("AuraBasMs", math.floor(ms / qd * 1e5) / 100); ms, qd, rel = 0, 0, os.clock() end
end)
local function ver(m) local function confere() if m:GetAttribute("Skin") == "lendario" and m:IsDescendantOf(workspace) then ligar(m) else desligar(m) end end; m:GetAttributeChangedSignal("Skin"):Connect(confere); task.defer(confere) end
for _, m in ipairs(CS:GetTagged("BasiliscoSelvagem")) do ver(m) end; CS:GetInstanceAddedSignal("BasiliscoSelvagem"):Connect(ver); CS:GetInstanceRemovedSignal("BasiliscoSelvagem"):Connect(desligar)
