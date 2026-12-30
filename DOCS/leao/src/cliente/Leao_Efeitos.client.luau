-- Leao_Efeitos (27/12): poeira, pegadas, o clarao do Salto Solar, a meia-lua da Garra Solar, o vento do Rugido e a marca do Foco. So imagem; quem decide tudo e o servidor
-- (Leao_Mundo), pelos atributos. Leao comum: efeito natural (poeira, terra, vento) e a luz bem fraca, so o bastante para ver o golpe. Pele lendaria (Skin = "lendario"): luz forte.
-- No animal: Preparando, EmAtaque, Golpe, Saltou, Pousou, Garrando, Garrou, GarraDir, GarraAlc, Rugiu, Arrancada, FocoAlvo. Em quem e atingido: OfuscadoAte, QueimaLuzAte, RugidoAte.
local CS, Run, RS, Players, UIS = game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("UserInputService")
local V, CF = Vector3.new, CFrame.new; local XZ = V(1, 0, 1); local eu = Players.LocalPlayer; local T = workspace.Terrain
local IMG = require(RS:WaitForChild("Leao_Imagens")); local CEL = UIS.TouchEnabled and (not UIS.MouseEnabled or workspace:GetAttribute("TesteCelular") == true); local PO = CEL and 0.5 or 1
local FUMO, BRILHO = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"; local OURO, AMBAR = Color3.fromRGB(255, 206, 116), Color3.fromRGB(214, 172, 108)
local function agora() return workspace:GetServerTimeNow() end
local pasta = Instance.new("Folder"); pasta.Name = "Leao_NaTela"; pasta.Parent = workspace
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

-- ------------------------------------------------------------------ marcas no chao: pegadas e a queimadura leve da luz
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
-- ------------------------------------------------------------------ luz: clarao com raios e a meia-lua que corre pelo chao
local ondas, claroes = {}, {}
local function clarao(p, tam, forca, seg)                                     -- raios de sol que abrem e somem; mais luz so na pele lendaria
	local q = peca({ CFrame = CF(p), Size = Vector3.one }); local g = nova("BillboardGui", q, { Size = UDim2.fromScale(tam, tam), LightInfluence = 0, Brightness = 1 + 1.6 * forca, MaxDistance = 260, AlwaysOnTop = false }); local i = nova("ImageLabel", g, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = IMG.raios, ImageTransparency = 1, Rotation = sorte(0, 360) })
	local l = nova("PointLight", q, { Color = OURO, Range = math.clamp(tam * 1.6, 8, 48), Brightness = 0, Shadows = false }); q.Parent = pasta; table.insert(claroes, { p = q, g = g, i = i, l = l, t = 0, seg = seg or 0.55, tam = tam, f = forca })
end
local function moverClaroes(dt) for n = #claroes, 1, -1 do local x = claroes[n]; x.t += dt; local u = x.t / x.seg; if u >= 1 then x.p:Destroy(); table.remove(claroes, n) else local k = 0.35 + 0.65 * (1 - (1 - math.min(1, u * 2.4)) ^ 3); x.g.Size = UDim2.fromScale(x.tam * k, x.tam * k); x.i.Rotation += dt * 14; x.i.ImageTransparency = 1 - x.f * (u < 0.12 and u / 0.12 or 1 - ((u - 0.12) / 0.88) ^ 1.6); x.l.Brightness = 3.4 * x.f * (1 - u) end end end
local function folha(tam, forca) local q = peca({ Size = V(tam, 0.05, tam) }); local I = {}; for _, f in ipairs({ Enum.NormalId.Top, Enum.NormalId.Bottom }) do local g = nova("SurfaceGui", q, { Face = f, LightInfluence = 0, Brightness = 1 + 1.8 * forca, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(512, 512), MaxDistance = 240 }); I[#I + 1] = nova("ImageLabel", g, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = IMG.meialua, ImageTransparency = 1, Rotation = f == Enum.NormalId.Bottom and 0 or 0 }) end; q.Parent = pasta; return { p = q, I = I } end
local function lancar(s)                                                      -- a onda sai da pata e corre rente ao chao
	local m = s.m; local d = m:GetAttribute("GarraDir"); if typeof(d) ~= "Vector3" or longe(s.r.Position) > 220 then return end; local k, forte = s.k, m:GetAttribute("Skin") == "lendario"; local f = forte and 1 or 0.62; local L = {}; for i = 1, CEL and 1 or 2 do L[i] = folha((i == 1 and 14.5 or 11.5) * k, f) end
	local q = peca({ Size = V(8 * k, 0.4, 1) }); q.Parent = pasta; local e = nova("ParticleEmitter", q, { Texture = BRILHO, Rate = (forte and 150 or 46) * PO, Color = ColorSequence.new(OURO), LightEmission = 1, LightInfluence = 0, Brightness = forte and 2.6 or 1.3, Lifetime = NumberRange.new(0.25, 0.7), Speed = NumberRange.new(2, 9), Drag = 2, Acceleration = V(0, -9, 0), SpreadAngle = Vector2.new(50, 50), EmissionDirection = Enum.NormalId.Back, Size = seq({ 0, 0.42 * k }, { 1, 0 }) })
	local po = nova("ParticleEmitter", q, { Texture = FUMO, Rate = 46 * PO, Color = ColorSequence.new(s.cor or TERRA), LightInfluence = 1, Lifetime = NumberRange.new(0.5, 1.1), Speed = NumberRange.new(2, 7), Drag = 2.5, SpreadAngle = Vector2.new(70, 30), EmissionDirection = Enum.NormalId.Top, RotSpeed = NumberRange.new(-30, 30), Rotation = NumberRange.new(0, 360), Size = seq({ 0, 1.2 * k }, { 1, 5 * k }), Transparency = seq({ 0, 0.5 }, { 1, 1 }) })
	local l = nova("PointLight", q, { Color = OURO, Range = 20 * k, Brightness = forte and 3 or 1, Shadows = false }); table.insert(ondas, { L = L, q = q, e = e, po = po, l = l, d = d.Unit, o = s.r.Position + d.Unit * 10.5 * k, alc = m:GetAttribute("GarraAlc") or 18, x = 0, k = k, f = f, forte = forte, marcas = 0, cor = s.cor or TERRA })
end
local function moverOndas(dt)
	for n = #ondas, 1, -1 do local w = ondas[n]; if w.fim then w.fim += dt; w.l.Brightness *= math.exp(-dt * 12); if w.fim > 1.2 then w.q:Destroy(); table.remove(ondas, n) end continue end
		w.x += 44 * dt; local u = math.min(1, w.x / w.alc); local p = w.o + w.d * w.x; local h = chao(p + V(0, 2, 0)); local y = h and h.Position.Y or p.Y; w.y = w.y and w.y + (y - w.y) * math.min(1, 14 * dt) or y; local c = V(p.X, w.y, p.Z); local al = CFrame.lookAt(c, c + w.d); w.q.CFrame = al * CF(0, 0.6, 0); local tr = 1 - w.f * (u < 0.12 and u / 0.12 or u > 0.7 and (1 - u) / 0.3 or 1); local g = 0.75 + 0.35 * u
		for i, x in ipairs(w.L) do local t = (i == 1 and 14.5 or 11.5) * w.k * g; x.p.Size = V(t, 0.05, t); x.p.CFrame = al * CF(0, (i == 1 and 2.6 or 3.4) * w.k, 0) * CFrame.Angles(i == 1 and 0.16 or -0.3, 0, i == 1 and -0.42 or 0.5) * CF(0, 0, t * 0.12); for _, z in ipairs(x.I) do z.ImageTransparency = tr end end
		if h and h.Material ~= Enum.Material.Water and w.x > w.marcas then w.marcas = w.x + 4.4 * w.k; marca(h, w.d, 7.5 * w.k, 7.5 * w.k, IMG.meialua, w.forte and OURO or w.cor:Lerp(Color3.new(), 0.55), w.forte and 2.6 or 5, { alto = 0.08, luz = w.forte or nil, tr = w.forte and 0.35 or 0.62 }) end
		if u >= 1 then w.fim = 0; w.e.Enabled = false; w.po.Enabled = false; for _, x in ipairs(w.L) do x.p:Destroy() end end
	end
end

-- tremor curto da tela perto do impacto
local treme = 0
local function tremer(p, f) local h = eu.Character and eu.Character:FindFirstChild("HumanoidRootPart"); local d = h and (h.Position - p).Magnitude or 99; treme = math.max(treme, f * math.clamp(1 - d / 55, 0, 1)) end
Run:BindToRenderStep("Leao_Tremor", Enum.RenderPriority.Camera.Value + 3, function(dt) if treme < 0.01 then return end; local t = os.clock() * 31; local c = workspace.CurrentCamera; c.CFrame *= CFrame.Angles(math.noise(t, 1) * treme * 0.028, math.noise(t, 7) * treme * 0.02, math.noise(t, 13) * treme * 0.022); treme *= math.exp(-dt * 6) end)

-- ------------------------------------------------------------------ cada leao
local B = {}
local function lend(m) return m:GetAttribute("Skin") == "lendario" end
local function ligar(s)                                                       -- so perto da camera
	s.cor = nil; local k = s.k; local p = peca({ Name = "Po", Size = Vector3.one, CFrame = s.r.CFrame }); p.Parent = pasta; s.p = p; for _, n in ipairs({ "aT", "aA", "aB", "aV", "aP", "aQ" }) do s[n] = nova("Attachment", p, {}) end
	local function po(a, t) local e = { Texture = FUMO, Enabled = false, LightInfluence = 1, LightEmission = 0, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-24, 24), Drag = 2.2 }; for n, v in pairs(t) do e[n] = v end; return nova("ParticleEmitter", a, e) end
	s.rastro = po(s.aT, { Lifetime = NumberRange.new(0.7, 1.4), Speed = NumberRange.new(1.2, 4), Acceleration = V(0, 1, 0), SpreadAngle = Vector2.new(70, 70), EmissionDirection = Enum.NormalId.Top, Size = seq({ 0, 1.6 * k }, { 1, 7 * k }), Transparency = seq({ 0, 0.9 }, { 0.1, 0.5 }, { 0.55, 0.78 }, { 1, 1 }) })
	s.anel = po(s.aA, { Lifetime = NumberRange.new(0.8, 1.7), Speed = NumberRange.new(12, 34), Drag = 3.2, SpreadAngle = Vector2.new(180, 9), EmissionDirection = Enum.NormalId.Front, Size = seq({ 0, 2.2 * k }, { 0.3, 6 * k }, { 1, 11 * k }), Transparency = seq({ 0, 0.24 }, { 0.4, 0.56 }, { 1, 1 }) })
	-- sopro do rugido: riscos finos de vento que saem da boca; dourados
	s.sopro = nova("ParticleEmitter", s.aB, { Texture = BRILHO, Enabled = false, Rate = 90 * PO, Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = seq({ 0, 2.6 }, { 1, 2.2 }), Lifetime = NumberRange.new(0.35, 0.75), Speed = NumberRange.new(34, 62), Drag = 1.6, SpreadAngle = Vector2.new(17, 15), EmissionDirection = Enum.NormalId.Front, LightEmission = 1, LightInfluence = 0, Brightness = lend(s.m) and 2.4 or 0.9, Color = ColorSequence.new(lend(s.m) and OURO or Color3.fromRGB(226, 208, 176)), Size = seq({ 0, 0.2 * k }, { 0.3, 0.85 * k }, { 1, 0.3 * k }), Transparency = seq({ 0, 0.6 }, { 0.4, lend(s.m) and 0.25 or 0.62 }, { 1, 1 }) })
	s.bafo = po(s.aB, { Color = ColorSequence.new(Color3.fromRGB(232, 222, 204)), Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(9, 20), Drag = 2.4, SpreadAngle = Vector2.new(14, 12), EmissionDirection = Enum.NormalId.Front, Size = seq({ 0, 0.5 * k }, { 1, 4.4 * k }), Transparency = seq({ 0, 0.68 }, { 0.5, 0.86 }, { 1, 1 }) })
	-- arrancada e salto: vento em linhas rente ao corpo
	s.vento = nova("ParticleEmitter", s.aV, { Texture = BRILHO, Enabled = false, Rate = 0, Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = seq({ 0, 3 }, { 1, 3 }), Lifetime = NumberRange.new(0.25, 0.5), Speed = NumberRange.new(10, 20), SpreadAngle = Vector2.new(4, 4), EmissionDirection = Enum.NormalId.Back, LightEmission = 0.9, LightInfluence = 0, Brightness = lend(s.m) and 2 or 0.7, Color = ColorSequence.new(lend(s.m) and OURO or Color3.fromRGB(232, 220, 196)), Size = seq({ 0, 0 }, { 0.3, 0.6 * k }, { 1, 0.1 }), Transparency = seq({ 0, 0.8 }, { 0.4, lend(s.m) and 0.35 or 0.7 }, { 1, 1 }) })
	-- a pata riscando o ar: fita fina; na Garra Solar, chama dourada em volta dela
	s.fita = nova("Trail", p, { Attachment0 = s.aP, Attachment1 = s.aQ, Enabled = false, Lifetime = 0.2, MinLength = 0.05, LightEmission = 0.8, LightInfluence = 0.2, FaceCamera = false, Color = ColorSequence.new(Color3.fromRGB(255, 244, 220), AMBAR), Transparency = seq({ 0, lend(s.m) and 0.45 or 0.72 }, { 1, 1 }) })
	s.chama = nova("ParticleEmitter", s.aP, { Texture = lend(s.m) and FUMO or "rbxasset://textures/particles/fire_main.dds", Enabled = false, Rate = (lend(s.m) and 80 or 26) * PO, LightEmission = 0.95, LightInfluence = 0, Brightness = lend(s.m) and 2.2 or 1, Color = lend(s.m) and ColorSequence.new(Color3.fromRGB(255, 248, 220), Color3.fromRGB(255, 214, 128)) or ColorSequence.new(Color3.fromRGB(255, 226, 150), Color3.fromRGB(255, 150, 40)), Lifetime = NumberRange.new(0.2, 0.42), Speed = NumberRange.new(1, 4), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-90, 90), SpreadAngle = Vector2.new(180, 180), Size = seq({ 0, 1.1 * k }, { 0.4, 1.9 * k }, { 1, 0.3 }), Transparency = seq({ 0, 0.4 }, { 1, 1 }) }); s.luzP = nova("PointLight", s.aP, { Color = OURO, Range = 13 * k, Brightness = 0, Shadows = false })
	s.motes = nova("ParticleEmitter", s.aV, { Texture = BRILHO, Enabled = false, Rate = 14 * PO, Color = ColorSequence.new(OURO), LightEmission = 1, LightInfluence = 0, Brightness = 1.4, Lifetime = NumberRange.new(0.8, 1.7), Speed = NumberRange.new(0.6, 2.4), Acceleration = V(0, 2.2, 0), SpreadAngle = Vector2.new(180, 180), Size = seq({ 0, 0 }, { 0.3, 0.22 }, { 1, 0 }) })
end
local function desligar(s) if s.p then s.p:Destroy(); s.p = nil end; if s.foco then s.foco:Destroy(); s.foco = nil end end
local function osso(s, n) local b = s.os[n]; if b == nil then b = s.m:FindFirstChild(n, true) or false; s.os[n] = b end; return b and b.TransformedWorldCFrame end
local function tinge(s, r) local c, agua = cores(r); s.agua = agua; if s.cor ~= c then s.cor = c; for _, e in ipairs({ s.rastro, s.anel }) do e.Color = ColorSequence.new(c:Lerp(Color3.new(1, 1, 1), 0.08), c:Lerp(Color3.new(1, 1, 1), 0.3)) end end; return c end
local function anel(s, atras, n) if not s.p then return end; local r = chao((s.r.CFrame * CF(0, 0, atras * s.k)).Position); if not r then return end; local c = tinge(s, r); s.aA.WorldPosition = r.Position + V(0, 0.7, 0); s.anel:Emit(math.ceil(n * PO)); return r, c end
local function saltou(s) if longe(s.r.Position) > 240 then return end; if not s.p then ligar(s) end; local r, c = anel(s, 6, 20); if r and not s.agua then jogar(r.Position, c, 7, 13 * s.k, 2 * s.k) end end
local function pousou(s)
	if longe(s.r.Position) > 260 then return end; if not s.p then ligar(s) end; local r, c = anel(s, -8, 58); if not r then return end; tremer(r.Position, 0.9); if not s.agua then jogar(r.Position, c, 15, 19 * s.k, 5 * s.k) end; local L = lend(s.m)
	clarao(r.Position + V(0, 2.4 * s.k, 0), (L and 30 or 19) * math.max(s.k, 0.6), L and 1 or 0.55, L and 0.75 or 0.5); if not s.agua then marca(r, s.r.CFrame.LookVector, (L and 27 or 19) * s.k, (L and 27 or 19) * s.k, IMG.raios, L and OURO or c:Lerp(Color3.new(), 0.5), L and 3.4 or 5, { cresce = 0.2, alto = 0.09, luz = L or nil, tr = L and 0.1 or 0.7 }) end
	if L then local e = nova("ParticleEmitter", s.aA, { Texture = BRILHO, Enabled = false, Color = ColorSequence.new(OURO), LightEmission = 1, LightInfluence = 0, Brightness = 3, Lifetime = NumberRange.new(0.5, 1.4), Speed = NumberRange.new(14, 38), Drag = 2.6, Acceleration = V(0, -16, 0), SpreadAngle = Vector2.new(180, 60), EmissionDirection = Enum.NormalId.Top, Size = seq({ 0, 0.55 * s.k }, { 1, 0 }) }); e:Emit(math.ceil(70 * PO)); task.delay(1.6, e.Destroy, e) end
end
local function rugiu(s)
	if longe(s.r.Position) > 260 then return end; if not s.p then ligar(s) end; local L = lend(s.m); s.ruge = os.clock() + (s.m:GetAttribute("EmAtaque") and 1.5 or 1.2); tremer(s.r.Position, 0.55); for i = 0, 2 do task.delay(i * 0.42, function() if s.p then anel(s, -4, 12); if L then clarao(s.r.Position + V(0, 9 * s.k, 0), 15 * s.k, 0.35, 0.5) end end end) end
end
local function porB(m)
	if not m:IsDescendantOf(workspace) then return end; local r = m.PrimaryPart or m:WaitForChild("RootPart", 10); if not r then return end; local s = { m = m, r = r, os = {}, k = m:GetAttribute("Escala") or 1, pos = r.Position, vel = 0, and_ = 0 }; B[m] = s; local function ao(n, f) m:GetAttributeChangedSignal(n):Connect(function() if m:GetAttribute(n) ~= nil then f() end end) end
	m:GetAttributeChangedSignal("Escala"):Connect(function() s.k = m:GetAttribute("Escala") or 1; if s.p then desligar(s) end end); m:GetAttributeChangedSignal("Skin"):Connect(function() if s.p then desligar(s) end end)
	ao("Saltou", function() saltou(s) end); ao("Pousou", function() pousou(s) end); ao("Rugiu", function() rugiu(s) end); ao("Garrou", function() lancar(s) end); ao("Garrando", function() s.tGarra = os.clock() + 0.95; s.pata = "Mao_DE" end)
	ao("EmAtaque", function() local g = m:GetAttribute("Golpe"); if m:GetAttribute("EmAtaque") == "Mordida" and g and g:sub(1, 6) == "Patada" then s.tPata = os.clock() + (g:find("Mov") and 0.65 or 0.9); s.pata = g:sub(7, 7) == "E" and "Mao_DD" or "Mao_DE" end end)
	ao("Avisou", function() s.ruge = os.clock() + 1.6 end); ao("Estado", function() if m:GetAttribute("Estado") == "Morto" then task.delay(1.62, function() if s.p then anel(s, 0, 26); tremer(r.Position, 0.4) end end) end end)
end
local PATAS = { { -2.2, -8.6 }, { 2.1, 5.5 }, { 2.2, -8.6 }, { -2.1, 5.5 } }
local function passoB(m, s, dt)
	local r = s.r; if not r.Parent then return end; local cf = r.CFrame; local d = longe(cf.Position); if d > 180 or CEL and d > 110 then if s.p then desligar(s) end; s.pos = cf.Position; return end; if not s.p then ligar(s) end
	local v = ((cf.Position - s.pos) * XZ).Magnitude; s.pos = cf.Position; if v < 12 then s.vel += (v / math.max(dt, 1 / 240) - s.vel) * math.min(1, dt * 6); s.and_ += v end; local k, t = s.k, os.clock(); local ar = m:GetAttribute("NoAr"); local nada = m:GetAttribute("Nadando"); local arr = m:GetAttribute("Arrancada")
	local f = (nada or ar) and 0 or math.clamp((s.vel / math.max(k, 0.5) - 9) / 16, 0, 1); local taxa = math.floor(f * (arr and 26 or 15) * PO); if s.rastro.Rate ~= taxa then s.rastro.Rate = taxa; s.rastro.Enabled = taxa > 0 end
	if not ar and not nada and s.vel > 1.5 and s.and_ > (f > 0 and 8 or 4.6) * k then s.and_ = 0; s.pe = (s.pe or 0) % 4 + 1; local q = PATAS[s.pe]; local h = chao((cf * CF(q[1] * k, 0, q[2] * k)).Position); if h then local c = tinge(s, h); s.aT.WorldPosition = h.Position + V(0, 0.4, 0); if not s.agua and d < 90 and k > 0.3 then marca(h, cf.LookVector, 2.2 * k, 2.2 * k, IMG.pata, c:Lerp(Color3.new(), 0.5), 8, { tr = f > 0 and 0.35 or 0.55 }) end end end
	local vv = (arr or ar) and s.vel > 15; if s.vento.Enabled ~= vv then s.vento.Enabled = vv; s.vento.Rate = vv and (lend(m) and 60 or 26) * PO or 0 end; if vv then local a = sorte(0, 6.28); s.aV.WorldCFrame = cf * CF(math.cos(a) * 5 * k, (8 + (ar and 5 or 0) + math.sin(a) * 4.5) * k, sorte(-9, 4) * k) end
	local ru = (m:GetAttribute("RugidoAte") or 0) > agora(); if s.motes.Enabled ~= ru then s.motes.Enabled = ru end; if ru and not vv then s.aV.WorldPosition = (cf * CF(sorte(-4, 4) * k, sorte(4, 13) * k, sorte(-12, 6) * k)).Position end
	local b = osso(s, "Mandibula"); if b then s.aB.WorldCFrame = CFrame.lookAt(b.Position + cf.LookVector * 2 * k, b.Position + cf.LookVector * 8 * k - V(0, 0.6 * k, 0)) end; local rug = t < (s.ruge or 0); if s.sopro.Enabled ~= rug then s.sopro.Enabled = rug; s.bafo.Enabled = rug; s.bafo.Rate = 22 * PO end
	local ga, pa = t < (s.tGarra or 0), t < (s.tPata or 0); if (ga or pa) and s.pata then local h = osso(s, s.pata); if h then local p = h.Position; s.aP.WorldPosition = p + V(0, 0.9 * k, 0); s.aQ.WorldPosition = p - V(0, 0.9 * k, 0) + cf.LookVector * 1.2 * k end end
	if s.fita.Enabled ~= (ga or pa) then s.fita.Enabled = ga or pa end; if s.chama.Enabled ~= ga then s.chama.Enabled = ga; s.luzP.Brightness = ga and (lend(m) and 4 or 1.4) or 0 end
	-- Foco do Predador: contorno dourado no alvo marcado, so na tela do dono
	if m:GetAttribute("DonoUserId") == eu.UserId then local a = m:FindFirstChild("FocoAlvo"); a = a and a.Value; if a and not a.Parent then a = nil end; if a and not s.foco then s.foco = nova("Highlight", pasta, { FillTransparency = 1, OutlineColor = Color3.fromRGB(255, 208, 116), OutlineTransparency = 0.25, DepthMode = Enum.HighlightDepthMode.Occluded }) end; if s.foco then if a then if s.foco.Adornee ~= a then s.foco.Adornee = a end else s.foco:Destroy(); s.foco = nil end end end
end
for _, m in ipairs(CS:GetTagged("LeaoSelvagem")) do task.spawn(porB, m) end; CS:GetInstanceAddedSignal("LeaoSelvagem"):Connect(porB); CS:GetInstanceRemovedSignal("LeaoSelvagem"):Connect(function(m) if B[m] then desligar(B[m]); B[m] = nil end end)

-- ------------------------------------------------------------------ em quem foi atingido ou ajudado: brasas de luz (queimadura), luz subindo (rugido) e o clarao na tela de quem ficou ofuscado
local Q, R = {}, {}
local function marcados()
	local function ver(x, r, pe) local q = (x:GetAttribute("QueimaLuzAte") or 0) > agora(); if q and not Q[x] and longe(r.Position) < 170 then local a = nova("Attachment", r, { Name = "BrasaDeLuz", Position = V(0, pe, 0) }); local z = x:FindFirstChildOfClass("Humanoid") and 1 or 2.6
			nova("ParticleEmitter", a, { Texture = "rbxasset://textures/particles/fire_main.dds", Rate = 16 * PO, LightEmission = 0.9, LightInfluence = 0, Color = ColorSequence.new(Color3.fromRGB(255, 224, 150), Color3.fromRGB(255, 146, 44)), Lifetime = NumberRange.new(0.35, 0.7), Speed = NumberRange.new(1, 3.4) , Acceleration = V(0, 5, 0), SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360), Size = seq({ 0, 0.5 * z }, { 0.4, 0.9 * z }, { 1, 0.1 }), Transparency = seq({ 0, 0.55 }, { 1, 1 }) }); nova("PointLight", a, { Color = OURO, Range = 9 * z, Brightness = 1, Shadows = false }); Q[x] = a elseif Q[x] and (not q or not x.Parent) then Q[x]:Destroy(); Q[x] = nil end end
	for _, p in ipairs(Players:GetPlayers()) do local ch = p.Character; local h = ch and ch:FindFirstChild("HumanoidRootPart"); if h then ver(ch, h, 0); local ru = (ch:GetAttribute("RugidoAte") or 0) > agora()
		if ru and not R[ch] then local a = nova("Attachment", h, { Name = "ForcaDoRugido", Position = V(0, -1.6, 0) }); nova("ParticleEmitter", a, { Texture = BRILHO, Rate = 9 * PO, Color = ColorSequence.new(OURO), LightEmission = 1, LightInfluence = 0, Brightness = 1.3, Lifetime = NumberRange.new(0.7, 1.3), Speed = NumberRange.new(0.4, 1.6), Acceleration = V(0, 3, 0), SpreadAngle = Vector2.new(180, 30), Size = seq({ 0, 0 }, { 0.3, 0.18 }, { 1, 0 }) }); R[ch] = a elseif not ru and R[ch] then R[ch]:Destroy(); R[ch] = nil end end end
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m.PrimaryPart and (m:GetAttribute("QueimaLuzAte") or Q[m]) then ver(m, m.PrimaryPart, 6) end end; for x, a in pairs(Q) do if not x.Parent then a:Destroy(); Q[x] = nil end end; for x in pairs(R) do if not x.Parent then R[x] = nil end end
end
do local gui = nova("ScreenGui", eu:WaitForChild("PlayerGui"), { Name = "LeaoOfuscado", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 40, Enabled = false }); local f = nova("Frame", gui, { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(255, 236, 190), BackgroundTransparency = 1 }); local vez = 0
	local function vigia(ch) ch:GetAttributeChangedSignal("OfuscadoAte"):Connect(function() local ate = ch:GetAttribute("OfuscadoAte"); if not ate or ate < agora() then return end; vez += 1; local n = vez; gui.Enabled = true; local dur = ate - agora(); local t0 = os.clock(); while n == vez and os.clock() - t0 < dur do local u = (os.clock() - t0) / dur; f.BackgroundTransparency = 0.12 + 0.88 * math.clamp((u - 0.12) / 0.88, 0, 1) ^ 0.8; Run.RenderStepped:Wait() end; if n == vez then gui.Enabled = false end end) end
	eu.CharacterAdded:Connect(vigia); if eu.Character then vigia(eu.Character) end
end
task.spawn(function() local L = {}; for _, id in pairs(IMG) do table.insert(L, nova("Decal", nil, { Texture = id })) end; game:GetService("ContentProvider"):PreloadAsync(L) end)
local tL = 0
Run.PreRender:Connect(function(dt) dt = math.min(dt, 0.1); for m, s in pairs(B) do if m.Parent then passoB(m, s, dt) else desligar(s); B[m] = nil end end; if #marcas > 0 then apagarMarcas() end; if #soltos > 0 then moverTorroes(dt) end; if #ondas > 0 then moverOndas(dt) end; if #claroes > 0 then moverClaroes(dt) end; tL -= dt; if tL < 0 then tL = 0.2; marcados() end end)
