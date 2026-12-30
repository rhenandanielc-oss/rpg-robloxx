-- Bufalo_Efeitos (27/12): poeira, sulco da carga, chao rachado do Pisoteio e a Guarda da Manada. So imagem; quem decide tudo e o servidor (Bufalo_Mundo), pelos atributos.
-- Bufalo comum: so efeito natural (poeira e terra da cor do chao, rachadura). Pele lendaria (Skin = "lendario"): rachadura com brilho dourado e casca de terra em volta de quem a Guarda protege.
-- No animal: Preparando, EmAtaque, Impacto, Pisou, Guardou, GuardaBufalo, FimCarga, Avisou. Nas pessoas: GuardaBufalo, LentoBufalo.
local CS, Run, RS, Players, UIS = game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("UserInputService")
local V, CF = Vector3.new, CFrame.new; local XZ = V(1, 0, 1); local eu = Players.LocalPlayer; local T = workspace.Terrain
local IMG = require(RS:WaitForChild("Bufalo_Imagens")); local CLIPES = require(RS:WaitForChild("Bufalo_Clipes")); local CEL = UIS.TouchEnabled and (not UIS.MouseEnabled or workspace:GetAttribute("TesteCelular") == true); local PO = CEL and 0.5 or 1
local FUMO, BRILHO = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"; local OURO, BRASA = Color3.fromRGB(255, 196, 92), Color3.fromRGB(232, 108, 20)      -- BRASA: o Neon clareia a cor; com o dourado puro ele fica cor de limao
local function agora() return workspace:GetServerTimeNow() end
local pasta = Instance.new("Folder"); pasta.Name = "Bufalo_NaTela"; pasta.Parent = workspace
local function longe(p) local c = workspace.CurrentCamera; return c and (c.CFrame.Position - p).Magnitude or 1e9 end
local function nova(c, pai, t) local x = Instance.new(c); for k, v in pairs(t) do x[k] = v end; x.Parent = pai; return x end
local function seq(...) local t = {}; for i, p in ipairs({ ... }) do t[i] = NumberSequenceKeypoint.new(p[1], p[2]) end; return NumberSequence.new(t) end
local function sorte(a, b) return a + math.random() * (b - a) end
local FIXA = { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1 }
local function peca(t) local p = Instance.new("Part"); for k, v in pairs(FIXA) do p[k] = v end; for k, v in pairs(t) do p[k] = v end; return p end

-- ------------------------------------------------------------------ chao embaixo: altura, inclinacao e cor da terra
local raio = RaycastParams.new(); raio.FilterType = Enum.RaycastFilterType.Exclude; raio.IgnoreWater = false; local fora, tFora = {}, -9
local function chao(p)
	if os.clock() - tFora > 1 then tFora = os.clock(); fora = { pasta }; for _, q in ipairs(Players:GetPlayers()) do if q.Character then table.insert(fora, q.Character) end end; for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Folder") and (x.Name:sub(1, 6) == "Fauna_" or x.Name:find("_NaTela")) then table.insert(fora, x) end end; for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do table.insert(fora, m) end; raio.FilterDescendantsInstances = fora end
	return workspace:Raycast(p + V(0, 6, 0), V(0, -16, 0), raio)
end
local TERRA = Color3.fromRGB(126, 98, 66)
local function cores(r)                                                       -- cor da poeira: a do solo, puxada para a terra (capim levanta terra, nao folha)
	if r.Material == Enum.Material.Water then return Color3.fromRGB(206, 220, 224), true end; local c = r.Instance == T and T:GetMaterialColor(r.Material) or r.Instance.Color; if r.Material == Enum.Material.Grass or r.Material == Enum.Material.LeafyGrass then c = TERRA:Lerp(c, 0.18) end; local claro = (r.Material == Enum.Material.Snow or r.Material == Enum.Material.Glacier or r.Material == Enum.Material.Ice or r.Material == Enum.Material.Salt) and 0 or math.clamp((math.min(c.R, c.G, c.B) - 0.4) / 0.3, 0, 1); return c:Lerp(TERRA, 0.35 + 0.5 * claro), false      -- chao com pintura propria devolve branco: a poeira puxa para terra
end

-- ------------------------------------------------------------------ marcas no chao: casco, sulco e rachadura
local marcas = {}
local function marca(r, frente, larg, comp, img, cor, seg, op)                   -- uma folha fina deitada no chao, da inclinacao do solo
	if #marcas > (CEL and 60 or 130) then marcas[1].p:Destroy(); table.remove(marcas, 1) end; local n = r.Normal; local f = frente - n * frente:Dot(n); if f.Magnitude < 0.05 then return end; op = op or {}
	local p = peca({ Size = V(larg, 0.05, comp), CFrame = CFrame.lookAt(r.Position + n * (op.alto or 0.05), r.Position + n * (op.alto or 0.05) + f.Unit, n) }); local x = { p = p, t = os.clock(), seg = seg, cresce = op.cresce, larg = larg, comp = comp, tr = op.tr or 0 }
	if op.luz then local g = nova("SurfaceGui", p, { Face = Enum.NormalId.Top, LightInfluence = 0, Brightness = 2.2, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(256, 256), MaxDistance = 220 }); x.d = nova("ImageLabel", g, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = img, ImageColor3 = cor, ImageTransparency = x.tr }); x.luz = true else x.d = nova("Decal", p, { Face = Enum.NormalId.Top, Texture = img, Color3 = cor, Transparency = x.tr }) end
	p.Parent = pasta; table.insert(marcas, x); return x
end
local function apagarMarcas()
	local t = os.clock(); for i = #marcas, 1, -1 do local x = marcas[i]; local a = t - x.t; if a > x.seg then x.p:Destroy(); table.remove(marcas, i) else
		if x.cresce and a < x.cresce + 0.05 then local k = 0.25 + 0.75 * (1 - (1 - math.min(1, a / x.cresce)) ^ 3); x.p.Size = V(x.larg * k, 0.05, x.comp * k) end; local v = x.tr + (1 - x.tr) * math.clamp((a - x.seg * 0.55) / (x.seg * 0.45), 0, 1); if x.luz then x.d.ImageTransparency = v else x.d.Transparency = v end end end
end
-- torroes de terra jogados para cima (poucos, reaproveitados)
local torroes, soltos = {}, {}
local function jogar(p, cor, n, forca, raioJ)
	for _ = 1, math.floor(n * PO + 0.5) do if #soltos > 60 then return end; local q = table.remove(torroes) or peca({ Transparency = 0, Material = Enum.Material.Ground }); local s = sorte(0.18, 0.62); q.Size = V(s, s * sorte(0.5, 0.9), s * sorte(0.7, 1.2)); q.Color = cor:Lerp(Color3.new(), sorte(0.05, 0.4)); q.Transparency = 0; local a, r = sorte(0, 6.28), sorte(0.2, 1) * raioJ; q.CFrame = CF(p + V(math.cos(a) * r, 0.2, math.sin(a) * r)); q.Parent = pasta; table.insert(soltos, { p = q, y = p.Y + 0.1, v = V(math.cos(a) * forca * 0.45, forca * sorte(0.5, 1), math.sin(a) * forca * 0.45), g = V(sorte(-9, 9), sorte(-9, 9), sorte(-9, 9)), t = 0 }) end
end
local function moverTorroes(dt) for i = #soltos, 1, -1 do local x = soltos[i]; x.t += dt; if x.p.Position.Y > x.y or x.v.Y > 0 then x.v -= V(0, 62 * dt, 0); x.p.CFrame = (x.p.CFrame + x.v * dt) * CFrame.Angles(x.g.X * dt, x.g.Y * dt, x.g.Z * dt) elseif not x.no then x.no = x.t; local c = x.p.Position; x.p.CFrame = CF(c.X, x.y, c.Z) * x.p.CFrame.Rotation end; if x.no then x.p.Transparency = math.clamp((x.t - x.no - 1.2) / 0.8, 0, 1) end; if x.no and x.t - x.no > 2 or x.t > 6 then x.p.Parent = nil; table.insert(torroes, x.p); table.remove(soltos, i) end end end
-- pele lendaria: pontas de pedra com veio de ouro que brotam do chao e afundam de novo (so imagem, ninguem esbarra nelas)
local MOLDES; local function molde() if not MOLDES then MOLDES = {}; local A = RS:FindFirstChild("Agua_Moldes"); for _, c in ipairs({ { "costas_terra", "rocha_costa" }, { "tundra_terra", "rocha_neve" }, { "floresta_terra", "pedra_hera" } }) do local f = A and A:FindFirstChild(c[1]); local x = f and f:FindFirstChild(c[2]); if x and x:IsA("MeshPart") then table.insert(MOLDES, x) end end end; return MOLDES[math.random(math.max(1, #MOLDES))] end
local FIXO = { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false }
local function pedra(t, cor, nome)                                            -- pedra bruta com brasa por dentro, que aparece so nas frestas. t = largura, altura, fundura; devolve as duas partes e o giro que poe a pedra em pe
	local x = molde(); local L = {}; for i = 1, 2 do local q = x and x:Clone() or nova("Part", nil, {}); q:ClearAllChildren(); if x then q.TextureID = "" end; for k, v in pairs(FIXO) do q[k] = v end; q.Name = nome; q.Material = i == 1 and Enum.Material.Basalt or Enum.Material.Neon; q.Color = i == 1 and cor or BRASA; q.CastShadow = i == 1; q.Size = V(t.Y, t.X, t.Z) * (i == 1 and 1 or 0.935); L[i] = q end; return L
end
local EMPE, DENTRO = CFrame.Angles(0, 0, math.pi / 2), CFrame.Angles(0.17, 0.03, 0.03)
local pontas = {}
local function ponta(p, n, fora_, alt, larg, espera, seg)
	if #pontas > (CEL and 14 or 36) then return end; local cor = Color3.fromRGB(58, 48, 40):Lerp(Color3.fromRGB(92, 76, 58), math.random()); alt *= 1.35
	local L = pedra(V(larg * sorte(0.6, 0.85), alt, larg), cor, "Ponta"); for _, x in ipairs(L) do x.CFrame = CF(0, -900, 0); x.Parent = pasta end; local eixo = (n + fora_ * sorte(0.25, 0.6)).Unit; local lado = eixo:Cross(fora_); lado = lado.Magnitude > 0.05 and lado.Unit or V(1, 0, 0); table.insert(pontas, { L = L, base = CFrame.fromMatrix(p, lado, eixo, lado:Cross(eixo).Unit) * CFrame.Angles(0, sorte(-3, 3), 0), alt = alt, t = -(espera or 0), seg = seg or 1.2 })
end
local function moverPontas(dt)
	for i = #pontas, 1, -1 do local x = pontas[i]; x.t += dt; local t = x.t; if t > x.seg + 0.6 then for _, q in ipairs(x.L) do q:Destroy() end; table.remove(pontas, i) elseif t >= 0 then
		local s = t < 0.16 and 1.12 * (1 - (1 - t / 0.16) ^ 3) or t < 0.26 and 1.12 - 1.2 * (t - 0.16) or t < x.seg and 1 or 1 - ((t - x.seg) / 0.6) ^ 2; local b = x.base * CF(0, x.alt * (s - 0.72), 0) * EMPE; x.L[1].CFrame = b; x.L[2].CFrame = b * DENTRO end end
end
-- tremor curto da tela perto do impacto
local treme = 0
local function tremer(p, f) local h = eu.Character and eu.Character:FindFirstChild("HumanoidRootPart"); local d = h and (h.Position - p).Magnitude or 99; treme = math.max(treme, f * math.clamp(1 - d / 55, 0, 1)) end
Run:BindToRenderStep("Bufalo_Tremor", Enum.RenderPriority.Camera.Value + 3, function(dt) if treme < 0.01 then return end; local t = os.clock() * 31; local c = workspace.CurrentCamera; c.CFrame *= CFrame.Angles(math.noise(t, 1) * treme * 0.028, math.noise(t, 7) * treme * 0.02, math.noise(t, 13) * treme * 0.022); treme *= math.exp(-dt * 6) end)

-- ------------------------------------------------------------------ cada bufalo
local B = {}
local function ligar(s)                                                       -- so perto da camera
	s.cor = nil; local k = s.k; local p = peca({ Name = "Po", Size = Vector3.one, CFrame = s.r.CFrame }); p.Parent = pasta; s.p = p; s.aT = nova("Attachment", p, {}); s.aF = nova("Attachment", p, {}); s.aN = nova("Attachment", p, {}); s.aA = nova("Attachment", p, {})
	local function po(a, t) local e = { Texture = FUMO, Enabled = false, LightInfluence = 1, LightEmission = 0, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-24, 24), Drag = 2.2 }; for n, v in pairs(t) do e[n] = v end; return nova("ParticleEmitter", a, e) end
	s.rastro = po(s.aT, { Lifetime = NumberRange.new(0.9, 1.7), Speed = NumberRange.new(1.5, 5), Acceleration = V(0, 1.2, 0), SpreadAngle = Vector2.new(70, 70), EmissionDirection = Enum.NormalId.Top, Size = seq({ 0, 2.4 * k }, { 1, 10.5 * k }), Transparency = seq({ 0, 0.9 }, { 0.1, 0.4 }, { 0.55, 0.7 }, { 1, 1 }) })
	s.chute = po(s.aF, { Lifetime = NumberRange.new(0.5, 1.1), Speed = NumberRange.new(5, 12), Acceleration = V(0, -3, 0), SpreadAngle = Vector2.new(24, 24), EmissionDirection = Enum.NormalId.Back, Size = seq({ 0, 1 * k }, { 1, 5.6 * k }), Transparency = seq({ 0, 0.22 }, { 0.5, 0.58 }, { 1, 1 }) })
	s.bafo = po(s.aN, { Color = ColorSequence.new(Color3.fromRGB(226, 224, 218)), Lifetime = NumberRange.new(0.5, 0.95), Speed = NumberRange.new(6, 11), Drag = 3, SpreadAngle = Vector2.new(11, 11), EmissionDirection = Enum.NormalId.Front, Size = seq({ 0, 0.35 * k }, { 1, 2.7 * k }), Transparency = seq({ 0, 0.55 }, { 0.5, 0.78 }, { 1, 1 }) })
	s.novo = true; s.anel = po(s.aA, { Lifetime = NumberRange.new(0.9, 2), Speed = NumberRange.new(16, 44), Drag = 3.2, SpreadAngle = Vector2.new(180, 9), EmissionDirection = Enum.NormalId.Front, Size = seq({ 0, 3 * k }, { 0.3, 8 * k }, { 1, 14 * k }), Transparency = seq({ 0, 0.2 }, { 0.4, 0.5 }, { 1, 1 }) })
end
local function desligar(s) if s.p then s.p:Destroy(); s.p = nil end; if s.casca then s.casca:Destroy(); s.casca = nil end; s.tri = nil end
local function osso(s, n) local b = s.os[n]; if b == nil then b = s.m:FindFirstChild(n, true) or false; s.os[n] = b end; return b and b.TransformedWorldCFrame end
local function lend(m) return m:GetAttribute("Skin") == "lendario" end
local function tinge(s, r) local c, agua = cores(r); s.agua = agua; if s.cor ~= c then s.cor = c; for _, e in ipairs({ s.rastro, s.chute, s.anel }) do e.Color = ColorSequence.new(c:Lerp(Color3.new(1, 1, 1), 0.08), c:Lerp(Color3.new(1, 1, 1), 0.3)) end end; return c end
local function soprar(s, n) if s.p then s.bafo:Emit(math.ceil(n * PO)) end end
local function raspar(s)                                                      -- a pata da frente cava a terra e joga para tras
	if not s.p then return end; local cf = s.r.CFrame; local r = chao((cf * CF(-3.6 * s.k, 0, -6 * s.k)).Position); if not r then return end; local c = tinge(s, r); s.aF.WorldCFrame = CFrame.lookAt(r.Position + V(0, 0.3, 0), r.Position + V(0, 0.3, 0) + cf.LookVector - V(0, 0.35, 0)); s.chute:Emit(math.ceil(12 * PO)); jogar(r.Position, c, 4, 9 * s.k, 0.8); marca(r, cf.LookVector, 1.9 * s.k, 3.6 * s.k, IMG.sulco, c:Lerp(Color3.new(), 0.45), 9, { tr = 0.25 })
end
local function pisou(s)
	local o = s.r.CFrame * CF(0, 0, -5 * s.k); local r = chao(o.Position); if not r then return end; local d = longe(r.Position); if d > 260 then return end; if not s.p then ligar(s) end; local c = tinge(s, r); local L = 24 * math.max(s.k, 0.6); tremer(r.Position, 1.2)
	s.aA.WorldPosition = r.Position + V(0, 0.8, 0); s.anel:Emit(math.ceil(84 * PO)); if s.agua then return end; jogar(r.Position, c, 20, 24 * s.k, 7 * s.k); marca(r, s.r.CFrame.LookVector, L, L, IMG.racha, c:Lerp(Color3.new(), 0.62), 6.5, { cresce = 0.22, alto = 0.07 }); if lend(s.m) then marca(r, s.r.CFrame.LookVector, L, L, IMG.rachaOuro, OURO, 5, { cresce = 0.22, alto = 0.1, luz = true }); local n = CEL and 7 or 15; for i = 1, n do local a = i / n * 6.2832 * 2 + sorte(-0.2, 0.2); local d = V(math.cos(a), 0, math.sin(a)); local q = (i % 2 == 0 and 6 or 10.4) * math.max(s.k, 0.6) * sorte(0.92, 1.08); local h = chao(r.Position + d * q); if h and h.Material ~= Enum.Material.Water then ponta(h.Position, h.Normal, d, (i % 2 == 0 and 3.1 or 4.8) * s.k * sorte(0.8, 1.2), 2.6 * s.k * sorte(0.8, 1.15), q * 0.016, 1.15) end end end
end
local function bateu(s, n) if s.p then local b = osso(s, "Cabeca"); local p = b and b.Position or s.r.Position + V(0, 6 * s.k, 0); s.aA.WorldPosition = p + s.r.CFrame.LookVector * 2 * s.k; s.anel:Emit(math.ceil(n * PO)) end end
local function guardou(s)
	if not s.p then return end; local r = chao(s.r.Position); if r then tinge(s, r); s.aA.WorldPosition = r.Position + V(0, 0.7, 0); s.anel:Emit(math.ceil(34 * PO)) end
end
local function porB(m)
	if not m:IsDescendantOf(workspace) then return end; local r = m.PrimaryPart or m:WaitForChild("RootPart", 10); if not r then return end; local s = { m = m, r = r, os = {}, k = m:GetAttribute("Escala") or 1, pos = r.Position, vel = 0, and_ = 0, tr = {} }; B[m] = s
	m:GetAttributeChangedSignal("Escala"):Connect(function() s.k = m:GetAttribute("Escala") or 1; if s.p then desligar(s) end end)
	m:GetAttributeChangedSignal("Preparando"):Connect(function() if m:GetAttribute("Preparando") then for _, t in ipairs({ 0.5, 0.72 }) do task.delay(t, raspar, s) end; for _, t in ipairs({ 0.3, 0.66, 1.1 }) do task.delay(t, soprar, s, 9) end end end)
	m:GetAttributeChangedSignal("Avisou"):Connect(function() for _, t in ipairs({ 0.95, 1.3 }) do task.delay(t, raspar, s) end; for _, t in ipairs({ 0.2, 1.15, 2.05 }) do task.delay(t, soprar, s, 10) end end)
	m:GetAttributeChangedSignal("EmAtaque"):Connect(function() if m:GetAttribute("EmAtaque") == "Chifrada" then s.tChifra = os.clock() + 0.95 end end); m:GetAttributeChangedSignal("Pisou"):Connect(function() pisou(s) end); m:GetAttributeChangedSignal("Guardou"):Connect(function() guardou(s) end); m:GetAttributeChangedSignal("Impacto"):Connect(function() bateu(s, 14); tremer(r.Position, 0.7) end)
	m:GetAttributeChangedSignal("FimCarga"):Connect(function() local f = m:GetAttribute("FimCarga"); if f and f:find("trombou") then bateu(s, 24); tremer(r.Position, 0.9) end end)
	m:GetAttributeChangedSignal("Estado"):Connect(function() if m:GetAttribute("Estado") == "Morto" then task.delay(2.1, function() if s.p then local q = chao(r.Position); if q then tinge(s, q); s.aA.WorldPosition = q.Position + V(0, 0.8, 0); s.anel:Emit(math.ceil(30 * PO)); tremer(q.Position, 0.5) end end end) end end)
end
local ESPOJA = CLIPES.Espojar and CLIPES.Espojar.id or "?"
local function passoB(m, s, dt)
	local r = s.r; if not r.Parent then return end; local cf = r.CFrame; local d = longe(cf.Position); if d > 170 or CEL and d > 110 then if s.p then desligar(s) end; s.pos = cf.Position; return end; if not s.p then ligar(s) end
	local v = ((cf.Position - s.pos) * XZ).Magnitude; s.pos = cf.Position; if v < 12 then s.vel += (v / math.max(dt, 1 / 240) - s.vel) * math.min(1, dt * 6); s.and_ += v end; local k = s.k; local carga = m:GetAttribute("EmAtaque") == "CargaDeChifres"; local nada = m:GetAttribute("Nadando")
	local f = nada and 0 or math.clamp((s.vel / math.max(k, 0.5) - 7) / 15, 0, 1); local taxa = math.floor(f * (carga and 78 or 24) * PO); if s.rastro.Rate ~= taxa then s.rastro.Rate = taxa; s.rastro.Enabled = taxa > 0 end
	-- cada passada de corrida: poeira no ponto, casco marcado no chao; na carga, o sulco
	if f > 0 or carga then
		local passo = carga and 3.4 * k or 6.5 * k
		if s.and_ > passo then s.and_ = 0; s.pe = (s.pe or 0) % 4 + 1; local q = ({ { -3.6, -6 }, { 2.9, 7.6 }, { 3.6, -6 }, { -2.9, 7.6 } })[s.pe]; local h = chao((cf * CF(q[1] * k, 0, q[2] * k)).Position)
			if h then local c = tinge(s, h); s.aT.WorldPosition = h.Position + V(0, 0.5, 0); if not s.agua and d < 110 then marca(h, cf.LookVector, 2.1 * k, 2.1 * k, IMG.casco, c:Lerp(Color3.new(), 0.5), 7, { tr = 0.35 }); if carga then jogar(h.Position, c, 3, 16 * k, 0.8) end end end
			if carga and not s.agua then local h2 = chao(cf.Position); if h2 then local c = s.cor; for _, l in ipairs({ -1, 1 }) do local h3 = chao((cf * CF(l * 3.2 * k, 0, 1)).Position); if h3 then marca(h3, cf.LookVector, 2.2 * k, 4.2 * k, IMG.sulco, lend(m) and c:Lerp(OURO, 0.35) or c:Lerp(Color3.new(), 0.5), 6, { tr = 0.2 }); if lend(m) and (s.nCarga or 0) % 2 == (l > 0 and 1 or 0) then local d = (cf.RightVector * l - cf.LookVector * 0.5).Unit; ponta(h3.Position + d * sorte(1.4, 2.4) * k, h3.Normal, d, sorte(1.8, 3.6) * k, sorte(1.5, 2.4) * k, 0.02, 0.7) end end end; s.nCarga = (s.nCarga or 0) + 1; if lend(m) and s.nCarga % 3 == 1 then marca(h2, (cf * CFrame.Angles(0, sorte(-3, 3), 0)).LookVector, 10.5 * k, 10.5 * k, IMG.rachaOuro, OURO, 1.9, { cresce = 0.12, alto = 0.12, luz = true, tr = 0.2 }) end end end
		end
	end
	
	local b = osso(s, "Mandibula"); if b then s.aN.WorldCFrame = CFrame.lookAt(b.Position + cf.LookVector * 1.7 * k, b.Position + cf.LookVector * 5 * k - V(0, 2.2 * k, 0)) end
	-- rolando na terra (Espojar)
	if os.clock() > (s.tEsp or 0) then s.tEsp = os.clock() + 0.4; s.rola = nil; if s.vel < 0.5 and d < 120 then s.an = s.an or m:FindFirstChildWhichIsA("Animator", true); if s.an then for _, t in ipairs(s.an:GetPlayingAnimationTracks()) do if t.Animation and t.Animation.AnimationId == ESPOJA and t.TimePosition > 3.6 and t.TimePosition < 12 then s.rola = true end end end end; if s.rola then local h = chao((cf * CF(sorte(-5, 5) * k, 0, sorte(-7, 7) * k)).Position); if h then tinge(s, h); s.aF.WorldCFrame = CFrame.lookAt(h.Position + V(0, 0.4, 0), h.Position + V(sorte(-1, 1), -1.5, sorte(-1, 1))); s.chute:Emit(math.ceil(9 * PO)) end end end
end
for _, m in ipairs(CS:GetTagged("BufaloSelvagem")) do task.spawn(porB, m) end; CS:GetInstanceAddedSignal("BufaloSelvagem"):Connect(porB); CS:GetInstanceRemovedSignal("BufaloSelvagem"):Connect(function(m) if B[m] then desligar(B[m]); B[m] = nil end end)

-- ------------------------------------------------------------------ Guarda da Manada: quem esta protegido tem graos de terra subindo em volta; na lendaria, uma casca de terra translucida
local G = {}
local function alvosDe() local L = {}; for _, q in ipairs(Players:GetPlayers()) do local ch = q.Character; if ch and ch:GetAttribute("GuardaBufalo") then L[ch] = true end end; for m in pairs(B) do if m:GetAttribute("GuardaBufalo") then L[m] = true end end; return L end
local function lendPerto(p) for m, s in pairs(B) do if lend(m) and (m:GetAttribute("GuardaBufalo") or 0) > agora() and (s.r.Position - p).Magnitude < 34 then return true end end return false end
local tG = 0
local function guardas(dt)
	tG -= dt; if tG <= 0 then tG = 0.2; for x in pairs(alvosDe()) do local r = x.PrimaryPart or x:FindFirstChild("HumanoidRootPart"); if not G[x] and r and (x:GetAttribute("GuardaBufalo") or 0) > agora() and longe(r.Position) < 150 then
		local bicho = B[x]; local k = bicho and bicho.k or 0; local tam = bicho and V(15, 18, 29) * k or V(5.4, 7, 5.4); local g = { r = r, y = bicho and 7.6 * k or 0, t = os.clock(), k = 0, tam = tam }; g.p = peca({ Name = "Guarda", Size = bicho and V(9, 1, 20) * k or V(4, 1, 4), CFrame = r.CFrame }); g.p.Parent = pasta
		g.e = nova("ParticleEmitter", g.p, { Texture = FUMO, Rate = (bicho and 16 or 7) * PO, Color = ColorSequence.new(Color3.fromRGB(196, 160, 108), Color3.fromRGB(150, 118, 78)), LightInfluence = 0.9, Lifetime = NumberRange.new(0.9, 1.6), Speed = NumberRange.new(2, 4.5), Acceleration = V(0, 2.4, 0), SpreadAngle = Vector2.new(20, 20), RotSpeed = NumberRange.new(-60, 60), Rotation = NumberRange.new(0, 360), Size = seq({ 0, 0.15 }, { 0.3, bicho and 1.1 * k or 0.5 }, { 1, bicho and 1.8 * k or 0.8 }), Transparency = seq({ 0, 1 }, { 0.25, 0.6 }, { 1, 1 }) })
		if lendPerto(r.Position) then g.casca = nova("Part", pasta, { Name = "CascaDeTerra", Shape = Enum.PartType.Ball, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.ForceField, Color = Color3.fromRGB(222, 164, 82), Transparency = 1, Size = Vector3.one }); g.mesh = nova("SpecialMesh", g.casca, { MeshType = Enum.MeshType.Sphere, Scale = tam }); g.pl = {}; for i = 1, (CEL and 4 or bicho and 9 or 4) do local z = bicho and k or 0.34; local tq = V(sorte(1, 1.5), sorte(2.6, 4.4), sorte(1.5, 2.6)) * z; local x = { t = tq, g = sorte(-0.35, 0.35), p = pedra(tq, Color3.fromRGB(62, 52, 43):Lerp(Color3.fromRGB(96, 80, 62), math.random()), "Placa") }; for _, q in ipairs(x.p) do q.Transparency = 1; q.Parent = pasta end; g.pl[i] = x end end; G[x] = g
	end end end
	for x, g in pairs(G) do
		local ate = x.Parent and g.r.Parent and x:GetAttribute("GuardaBufalo") or 0; local vivo = ate > agora(); g.k = vivo and math.min(1, g.k + dt / 0.3) or math.max(0, g.k - dt / 0.5); if g.k <= 0 and not vivo then g.p:Destroy(); if g.casca then g.casca:Destroy() end; for _, q in ipairs(g.pl or {}) do for _, y in ipairs(q.p) do y:Destroy() end end; G[x] = nil continue end
		if g.r.Parent then local pe = B[x] and g.r.Position or g.r.Position - V(0, 2.8, 0); g.p.CFrame = CF(pe + V(0, 0.6, 0)) * g.r.CFrame.Rotation; if g.casca then g.casca.CFrame = CF(g.r.Position + V(0, g.y, 0)) * g.r.CFrame.Rotation * CFrame.Angles(0, os.clock() * 0.25, 0); g.casca.Transparency = 1 - g.k * (0.36 + 0.08 * math.sin(os.clock() * 3)); g.mesh.Scale = g.tam * (0.8 + 0.2 * g.k) end; for i, q in ipairs(g.pl or {}) do local a = i / #g.pl * 6.2832 + os.clock() * 0.9; local e = g.r.CFrame * CF(math.cos(a) * g.tam.X * 0.53, 0, math.sin(a) * g.tam.Z * 0.53); local b = CFrame.lookAt(e.Position, g.r.Position) * CF(0, (B[x] and g.tam.Y * 0.3 or 0) + math.sin(os.clock() * 2 + i * 1.7) * g.tam.Y * 0.05 - (1 - g.k) * g.tam.Y * 0.55, 0) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(q.g, 0, 0.18); q.p[1].CFrame = b * EMPE; q.p[2].CFrame = b * EMPE * DENTRO; local tr = 1 - math.min(1, g.k * 1.4); q.p[1].Transparency = tr; q.p[2].Transparency = tr > 0 and 1 or 0 end end; g.e.Enabled = vivo
	end
end
-- quem foi atingido pelo Pisoteio anda pesado: terra presa nos pes
local LENTO = {}
local function lentos() for _, q in ipairs(Players:GetPlayers()) do local ch = q.Character; local h = ch and ch:FindFirstChild("HumanoidRootPart"); local sim = h and (ch:GetAttribute("LentoBufalo") or 0) > agora(); if sim and not LENTO[ch] then local e = nova("ParticleEmitter", nova("Attachment", h, { Name = "PeDeTerra", Position = V(0, -2.7, 0) }), { Texture = FUMO, Rate = 9 * PO, Color = ColorSequence.new(TERRA), LightInfluence = 1, Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(0.5, 2), SpreadAngle = Vector2.new(180, 20), Size = seq({ 0, 0.6 }, { 1, 1.7 }), Transparency = seq({ 0, 0.5 }, { 1, 1 }) }); LENTO[ch] = e.Parent elseif not sim and ch and LENTO[ch] then LENTO[ch]:Destroy(); LENTO[ch] = nil end end end
task.spawn(function() local L = {}; for _, id in pairs(IMG) do table.insert(L, nova("Decal", nil, { Texture = id })) end; game:GetService("ContentProvider"):PreloadAsync(L) end)
local tL = 0
Run.PreRender:Connect(function(dt) dt = math.min(dt, 0.1); for m, s in pairs(B) do if m.Parent then passoB(m, s, dt) else desligar(s); B[m] = nil end end; if #marcas > 0 then apagarMarcas() end; if #soltos > 0 then moverTorroes(dt) end; if #pontas > 0 then moverPontas(dt) end; guardas(dt); tL -= dt; if tL < 0 then tL = 0.25; lentos() end end)
