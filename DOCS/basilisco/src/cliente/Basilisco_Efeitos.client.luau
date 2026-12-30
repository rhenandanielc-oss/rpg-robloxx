-- Basilisco_Efeitos (26/12): desenha os poderes do Basilisco. So imagem; quem decide tudo e o servidor (Basilisco_Mundo/IA e Efeitos), pelos atributos.
-- No animal: Invisivel (some em 0,6 s e so as pegadas no chao entregam), EmAtaque = OlharPetrificante (olhos acendem), Espiral (escamas endurecem). Nas pessoas: Toxina, PedraDesde, Petrificado, PedraQuebrou.
local CS, Run, RS, Players = game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("ReplicatedStorage"), game:GetService("Players")
local V, CF = Vector3.new, CFrame.new; local eu = Players.LocalPlayer
local IMG = require(RS:WaitForChild("Basilisco_Imagens")); local PEDRA = Color3.fromRGB(214, 212, 202)
local function agora() return workspace:GetServerTimeNow() end
local pasta = Instance.new("Folder"); pasta.Name = "Basilisco_NaTela"; pasta.Parent = workspace
local function perto(p, d) local c = workspace.CurrentCamera; return c and (c.CFrame.Position - p).Magnitude < d end

-- ------------------------------------------------------------------ pegadas na lama (e ondas na agua): 4 s
local ping = Instance.new("Part"); ping.Anchored = true; ping.CanCollide = false; ping.CanQuery = false; ping.CanTouch = false; ping.Transparency = 1; ping.Size = V(1.6, 0.1, 1.6); ping.Parent = pasta      -- respingo de cada passo: uma peca so, que muda de lugar
local resp = Instance.new("ParticleEmitter"); resp.Enabled = false; resp.Texture = "rbxasset://textures/particles/smoke_main.dds"; resp.EmissionDirection = Enum.NormalId.Top; resp.SpreadAngle = Vector2.new(48, 48); resp.Speed = NumberRange.new(5, 10); resp.Acceleration = V(0, -34, 0); resp.Lifetime = NumberRange.new(0.3, 0.6); resp.Size = NumberSequence.new(0.34, 0.12); resp.LightInfluence = 1; resp.Parent = ping
local livres, usadas = {}, {}; local raio = RaycastParams.new(); raio.FilterType = Enum.RaycastFilterType.Exclude; raio.IgnoreWater = false
local function marca(p, frente, m, lado)
	raio.FilterDescendantsInstances = { m, pasta, eu.Character }; local r = workspace:Raycast(p + V(0, 5, 0), V(0, -14, 0), raio); if not r then return end; local agua = r.Material == Enum.Material.Water
	local q = table.remove(livres); if not q then if #usadas > 70 then return end; q = Instance.new("Part"); q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false; q.CastShadow = false; q.Transparency = 1; q.Material = Enum.Material.Mud; local d = Instance.new("Decal"); d.Face = Enum.NormalId.Top; d.Parent = q end
	local d = q.Decal; d.Texture = agua and IMG.onda or IMG.pegada; d.Color3 = agua and Color3.new(1, 1, 1) or Color3.new(0.3, 0.24, 0.18); local n = r.Normal; local f = (frente - n * frente:Dot(n)).Unit; q.Size = agua and V(1.5, 0.05, 1.5) or V(3.7, 0.05, 3.7); q.CFrame = CFrame.lookAt(r.Position + n * 0.03, r.Position + n * 0.03 + f, n) * CFrame.Angles(0, -0.16 * lado, 0); q.Parent = pasta; table.insert(usadas, { q = q, d = d, t = os.clock(), agua = agua })
	ping.CFrame = CF(r.Position + n * 0.15); resp.Color = ColorSequence.new(agua and Color3.fromRGB(196, 210, 200) or Color3.fromRGB(58, 42, 28)); resp:Emit(agua and 12 or 9)
end
local function apagarMarcas()
	local t = os.clock(); for i = #usadas, 1, -1 do local x = usadas[i]; local k = (t - x.t) / (x.agua and 1.6 or 4); if k >= 1 then x.q.Parent = nil; table.insert(livres, x.q); table.remove(usadas, i) else x.d.Transparency = x.agua and k or math.max(0, k * 2 - 1); if x.agua then local s = 1.5 + 5 * k; x.q.Size = V(s, 0.05, s) end end end
end

-- ------------------------------------------------------------------ o Basilisco
local B = {}; local BRANCO, DURO = Color3.new(1, 1, 1), Color3.fromRGB(214, 214, 204)
local function porB(m)
	local s = { m = m, some = 0, luz = 0, olho = 0, duro = 0, clarao = 0, pe = 0, L = {}, sa = {}, os = {} }; B[m] = s
	local function peca(x) if x:IsA("BasePart") and x.Name ~= "RootPart" and not x.Name:match("^Corpo%d") then table.insert(s.L, x) elseif x:IsA("SurfaceAppearance") and x.Parent then table.insert(x.Parent.Name:find("Olho") and s.os or x.Parent.Name:find("Corpo") and s.sa or {}, x) end end
	for _, x in ipairs(m:GetDescendants()) do peca(x) end; m.DescendantAdded:Connect(peca)
	m:GetAttributeChangedSignal("Invisivel"):Connect(function() if not m:GetAttribute("Invisivel") then s.some = 0; s.clarao = 1 end end)       -- aparece de uma vez, com um clarao rapido nas linhas
	m:GetAttributeChangedSignal("Contragolpe"):Connect(function() s.clarao = math.max(s.clarao, 0.5) end)
end
local function vai(a, b, k) return a + (b - a) * k end
local function passoB(m, s, dt)
	local r = m.PrimaryPart; if not r or not perto(r.Position, 260) then return end; local t = os.clock()
	local inv = m:GetAttribute("Invisivel"); s.some = inv and math.min(1, s.some + dt / 0.6) or 0; if s.some ~= s.posto then s.posto = s.some; for _, p in ipairs(s.L) do p.LocalTransparencyModifier = s.some * (m:GetAttribute("DonoUserId") == eu.UserId and 0.72 or 1) end end
	local morto = m:GetAttribute("Estado") == "Morto"; local olha = m:GetAttribute("EmAtaque") == "OlharPetrificante"; local esp = m:GetAttribute("Espiral") ~= nil; local lend = m:GetAttribute("Skin") == "lendario"
	s.clarao = math.max(0, s.clarao - dt / 0.45); local pulso = 0.5 + 0.5 * math.sin(t * 1.5); s.luz = vai(s.luz, morto and 0 or olha and 2.1 or esp and 1.7 or lend and 0.07 + 0.09 * pulso + 0.3 * (m:GetAttribute("AuraForca") or 0.4) or 0.16 + 0.2 * pulso, 1 - math.exp(-dt * 6)); s.olho = vai(s.olho, morto and 0 or olha and 5 or 0.55, 1 - math.exp(-dt * 8)); s.duro = vai(s.duro, esp and 1 or 0, 1 - math.exp(-dt * 5))
	local cor = m:GetAttribute("PadraoCor") or BRANCO; for _, x in ipairs(s.sa) do x.EmissiveStrength = (s.luz + s.clarao * 2.6) * 5; if math.abs((s.durA or 0) - s.duro) > 0.01 or s.corA ~= cor or s.saN ~= #s.sa then x.Color = cor:Lerp(DURO, s.duro * 0.8) end end; s.durA = s.duro; s.corA = cor; s.saN = #s.sa
	for _, x in ipairs(s.os) do x.EmissiveStrength = s.olho end
	-- pegadas: um passo a cada 1,5 stud, alternando as quatro patas
	if inv and not morto then
		local cf = r.CFrame; local d = s.pos and ((cf.Position - s.pos) * V(1, 0, 1)).Magnitude or 0; s.pos = cf.Position; if d < 8 then s.and_ = (s.and_ or 0) + d end
		local K = m:GetAttribute("Escala") or 1; if (s.and_ or 0) > 1.5 * K then s.and_ = 0; s.pe = s.pe % 4 + 1; local a = ({ { 8.4, 3.1 }, { -0.8, -3.2 }, { 8.4, -3.1 }, { -0.8, 3.2 } })[s.pe]; marca((cf * CF(a[2] * K, 0, -a[1] * K)).Position, cf.LookVector, m, math.sign(a[2])) end
	else s.pos = nil; s.and_ = 0 end
end
for _, m in ipairs(CS:GetTagged("BasiliscoSelvagem")) do porB(m) end; CS:GetInstanceAddedSignal("BasiliscoSelvagem"):Connect(porB); CS:GetInstanceRemovedSignal("BasiliscoSelvagem"):Connect(function(m) B[m] = nil end)

-- ------------------------------------------------------------------ as pessoas atingidas
local P = {}
local function capa(p, k)                                                      -- copia da peca, um pouco maior, sem nada dentro
	if p.Name == "Head" and p:FindFirstChildOfClass("FaceControls") then           -- cabeca com rosto animado: a copia mostraria a boca por cima da pedra
		local c = Instance.new("Part"); c.Name = "Casca"; c.Shape = Enum.PartType.Cylinder; c.Size = V(p.Size.Y * 1.01, p.Size.X * 1.06, p.Size.Z * 1.06); c.CanCollide = false; c.CanQuery = false; c.CanTouch = false; c.Massless = true; c.CastShadow = false; local w = Instance.new("Weld"); w.Part0 = p; w.Part1 = c; w.C0 = CFrame.Angles(0, 0, math.pi / 2); w.Parent = c; return c
	end
	local c = p:Clone(); for _, x in ipairs(c:GetChildren()) do if not x:IsA("SpecialMesh") then x:Destroy() end end; c.Name = "Casca"; c.CanCollide = false; c.CanQuery = false; c.CanTouch = false; c.Massless = true; c.Anchored = false; c.CastShadow = false; c.LocalTransparencyModifier = 0; for _, tag in ipairs(c:GetTags()) do c:RemoveTag(tag) end
	if c:IsA("MeshPart") then c.TextureID = "" end; local g = V(0.1, 0.1, 0.1); c.Size = p.Size * k + (k > 1.03 and g or V(0.02, 0.02, 0.02)); local w = Instance.new("Weld"); w.Part0 = p; w.Part1 = c; w.Parent = c; return c
end
local function pecas(ch) local L = {}; for _, x in ipairs(ch:GetDescendants()) do if x:IsA("BasePart") and x.Name ~= "HumanoidRootPart" and x.Name ~= "Casca" and x.Transparency < 0.6 and x.Size.Magnitude > 0.25 then table.insert(L, x) end end; return L end
local function tirarPedra(s, quebra)
	local L = s.pedra; if not L then return end; s.pedra = nil
	for _, c in ipairs(L) do if quebra and c.p.Transparency < 0.9 and c.p.Parent then local cf = c.p.CFrame; c.p:ClearAllChildren(); c.p.Anchored = true; c.p.Parent = pasta; c.v = (cf.Position - (s.r and s.r.Position or cf.Position)) * V(1, 0, 1); c.v = (c.v.Magnitude > 0.1 and c.v.Unit or V(math.random() - 0.5, 0, math.random() - 0.5).Unit) * (4 + math.random() * 5) + V(0, 3 + math.random() * 4, 0); c.g = V(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 9 else c.p:Destroy() end end
	if quebra then task.spawn(function() local t = 0; while t < 0.75 do local dt = Run.PreRender:Wait(); t += dt; for _, c in ipairs(L) do if c.v and c.p.Parent then c.v -= V(0, 42 * dt, 0); c.p.CFrame = (c.p.CFrame + c.v * dt) * CFrame.Angles(c.g.X * dt, c.g.Y * dt, c.g.Z * dt); c.p.Transparency = math.max(c.p.Transparency, (t - 0.3) / 0.45) end end end; for _, c in ipairs(L) do c.p:Destroy() end end) end
end
local function congelar(s, sim)
	local h = s.ch:FindFirstChildOfClass("Humanoid"); local an = h and h:FindFirstChildOfClass("Animator"); if sim then s.parou = s.parou or {}; if an then for _, tr in ipairs(an:GetPlayingAnimationTracks()) do if tr.Speed ~= 0 then s.parou[tr] = tr.Speed; tr:AdjustSpeed(0) end end end
	elseif s.parou then for tr, v in pairs(s.parou) do pcall(tr.AdjustSpeed, tr, v) end; s.parou = nil end
end
local cor                                                                       -- a tela de quem esta virando pedra perde a cor
local function telaCinza(k) if k <= 0.01 then if cor then cor:Destroy(); cor = nil end return end; if not cor then cor = Instance.new("ColorCorrectionEffect"); cor.Name = "BasiliscoPedra"; cor.Parent = workspace.CurrentCamera end; cor.Saturation = -0.7 * k; cor.Brightness = 0.03 * k; cor.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(236, 238, 230), k) end
local function porP(ch) if P[ch] then return end; P[ch] = { ch = ch, r = ch:FindFirstChild("HumanoidRootPart"), cinza = 0 } end
local function tirarP(ch) local s = P[ch]; if not s then return end; P[ch] = nil; tirarPedra(s, ch.Parent ~= nil); congelar(s, false); if s.veias then for _, c in ipairs(s.veias) do c.p:Destroy() end end; if ch == eu.Character then telaCinza(0) end end
local function passoP(ch, s, dt)
	if not s.r or not s.r.Parent then s.r = ch:FindFirstChild("HumanoidRootPart"); if not s.r then return end end; local longe = not perto(s.r.Position, 160)
	-- pedra: sobe dos pes a cabeca em 1,5 s
	local desde, pet = ch:GetAttribute("PedraDesde"), ch:GetAttribute("Petrificado")
	if desde and not longe then
		if not s.pedra then s.pedra = {}; local base = s.r.Position.Y - 3; for _, p in ipairs(pecas(ch)) do local c = capa(p, 1.045); c.Material = Enum.Material.Slate; c.Color = PEDRA:Lerp(Color3.fromRGB(176, 176, 164), math.random()); c.Transparency = 1; c.Parent = p; table.insert(s.pedra, { p = c, y = math.clamp((p.Position.Y - p.Size.Y * 0.3 - base) / 5, 0, 1) }) end end
		local k = pet and 1.3 or math.clamp((agora() - desde) / 1.5, 0, 1) * 1.15; for _, c in ipairs(s.pedra) do c.p.Transparency = 1 - math.clamp((k - c.y) / 0.16, 0, 1) end
		if pet then congelar(s, true) end; if ch:GetAttribute("PedraQuebrou") and not s.quebrou then s.quebrou = true; tirarPedra(s, true); s.pedra = {} end
	elseif s.pedra then tirarPedra(s, s.foi == true); congelar(s, false); s.quebrou = nil end
	if desde then s.foi = pet ~= nil elseif s.foi then s.foi = nil end
	if ch == eu.Character then local alvo = desde and (pet and 1 or math.clamp((agora() - desde) / 1.5, 0, 1) * 0.8) or 0; s.cinza = vai(s.cinza, alvo, 1 - math.exp(-dt * 9)); telaCinza(s.cinza) end
	-- veias do veneno: mais fortes a cada acerto
	local tox = not longe and ch:GetAttribute("Toxina") or 0; s.tox = vai(s.tox or 0, tox, 1 - math.exp(-dt * 5))
	if s.tox > 0.05 and IMG.veias ~= "" then
		if not s.veias then s.veias = {}; for _, p in ipairs(pecas(ch)) do if p:IsA("MeshPart") and p.Size.Magnitude > 0.7 then for _, f in ipairs({ "Front", "Back", "Left", "Right" }) do local d = Instance.new("Texture"); d.Name = "Casca"; d.Face = Enum.NormalId[f]; d.Texture = IMG.veias; d.StudsPerTileU = 2.3; d.StudsPerTileV = 2.3; d.OffsetStudsU = math.random() * 2.3; d.OffsetStudsV = math.random() * 2.3; d.Transparency = 1; d.ZIndex = 5; d.Parent = p; table.insert(s.veias, { p = d }) end end end end
		local k = math.clamp(0.22 + s.tox * 0.155, 0, 1) * math.min(1, s.tox) * (0.86 + 0.14 * math.sin(os.clock() * 4)); for _, c in ipairs(s.veias) do c.p.Transparency = 1 - k end
	elseif s.veias then for _, c in ipairs(s.veias) do c.p:Destroy() end; s.veias = nil end
end
for _, ch in ipairs(CS:GetTagged("EfeitoBasilisco")) do porP(ch) end; CS:GetInstanceAddedSignal("EfeitoBasilisco"):Connect(porP); CS:GetInstanceRemovedSignal("EfeitoBasilisco"):Connect(tirarP)

-- animais olhados pelo basilisco de um jogador: a pedra cobre o corpo
local A = {}
local function porA(a) if A[a] then return end; local h = Instance.new("Highlight"); h.Name = "PedraBasilisco"; h.FillColor = Color3.fromRGB(150, 150, 142); h.OutlineTransparency = 1; h.FillTransparency = 1; h.DepthMode = Enum.HighlightDepthMode.Occluded; h.Adornee = a; h.Parent = pasta; A[a] = h end
local function tirarA(a) if A[a] then A[a]:Destroy(); A[a] = nil end end
for _, a in ipairs(CS:GetTagged("EfeitoBasiliscoAnimal")) do porA(a) end; CS:GetInstanceAddedSignal("EfeitoBasiliscoAnimal"):Connect(porA); CS:GetInstanceRemovedSignal("EfeitoBasiliscoAnimal"):Connect(tirarA)
Run.PreRender:Connect(function(dt) for a, h in pairs(A) do local d = a:GetAttribute("PedraDesde"); h.FillTransparency = a:GetAttribute("Petrificado") and 0.12 or d and 1 - 0.7 * math.clamp((agora() - d) / 1.5, 0, 1) or 1 end; dt = math.min(dt, 0.1); for m, s in pairs(B) do if m.Parent then passoB(m, s, dt) else B[m] = nil end end; if #usadas > 0 then apagarMarcas() end; for ch, s in pairs(P) do if ch.Parent then passoP(ch, s, dt) else tirarP(ch) end end end)
