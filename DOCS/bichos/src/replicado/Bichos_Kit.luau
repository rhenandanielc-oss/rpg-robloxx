-- Bichos_Kit (28/12): pecas de efeito que os animais da base Bichos_Mundo usam na tela: poeira da cor do chao, pegadas, torroes, tremor, clarao, pedras que brotam, ondas e tiros. So imagem.
-- Tirado dos efeitos ja prontos do Leao e do Bufalo, sem mudar o jeito deles. Cada animal desenha o que e seu em Bichos_Visual.
local CS, Run, RS, Players, UIS = game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("UserInputService")
local V, CF = Vector3.new, CFrame.new; local eu = Players.LocalPlayer; local T = workspace.Terrain; local M = {}
local CEL = UIS.TouchEnabled and (not UIS.MouseEnabled or workspace:GetAttribute("TesteCelular") == true); local PO = CEL and 0.5 or 1
M.CEL, M.PO = CEL, PO; M.FUMO, M.BRILHO, M.FOGO, M.FAISCA = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds", "rbxasset://textures/particles/fire_main.dds", "rbxasset://textures/particles/fire_sparks_main.dds"
M.RAIOS = "rbxassetid://104677993132599"      -- clarao com raios (pintura do Leao)
M.RACHA, M.RACHALUZ = "rbxassetid://88154360972748", "rbxassetid://73254629839838"      -- chao rachado e o mesmo desenho em luz (Bufalo)
local OURO, BRASA = Color3.fromRGB(255, 206, 116), Color3.fromRGB(255, 160, 60)
function M.agora() return workspace:GetServerTimeNow() end
local pasta = Instance.new("Folder"); pasta.Name = "Bichos_NaTela"; pasta.Parent = workspace; M.pasta = pasta
local function longe(p) local c = workspace.CurrentCamera; return c and (c.CFrame.Position - p).Magnitude or 1e9 end
local function nova(c, pai, t) local x = Instance.new(c); for k, v in pairs(t) do x[k] = v end; x.Parent = pai; return x end
local function seq(...) local t = {}; for i, p in ipairs({ ... }) do t[i] = NumberSequenceKeypoint.new(p[1], p[2]) end; return NumberSequence.new(t) end
local function sorte(a, b) return a + math.random() * (b - a) end
local FIXA = { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1 }
local function peca(t) local p = Instance.new("Part"); for k, v in pairs(FIXA) do p[k] = v end; for k, v in pairs(t) do p[k] = v end; return p end
M.longe, M.nova, M.seq, M.sorte, M.peca = longe, nova, seq, sorte, peca
function M.po(pai, t) local e = { Texture = M.FUMO, Enabled = false, LightInfluence = 1, LightEmission = 0, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-24, 24), Drag = 2.2 }; for n, v in pairs(t) do e[n] = v end; return nova("ParticleEmitter", pai, e) end
function M.luz(pai, t) local e = { Texture = M.BRILHO, Enabled = false, LightInfluence = 0, LightEmission = 1, Rotation = NumberRange.new(0, 360), Drag = 1 }; for n, v in pairs(t) do e[n] = v end; return nova("ParticleEmitter", pai, e) end
function M.cor(r, g, b) return Color3.fromRGB(r, g, b) end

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
-- ------------------------------------------------------------------ clarao que abre e some
local claroes = {}
local function clarao(p, tam, forca, seg, cor)                                    -- raios de sol que abrem e somem; mais luz so na pele lendaria
	local q = peca({ CFrame = CF(p), Size = Vector3.one }); local g = nova("BillboardGui", q, { Size = UDim2.fromScale(tam, tam), LightInfluence = 0, Brightness = 1 + 1.6 * forca, MaxDistance = 700, AlwaysOnTop = false }); local i = nova("ImageLabel", g, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = M.RAIOS, ImageColor3 = cor or Color3.new(1, 1, 1), ImageTransparency = 1, Rotation = sorte(0, 360) })
	local l = nova("PointLight", q, { Color = cor or OURO, Range = math.clamp(tam * 1.6, 8, 48), Brightness = 0, Shadows = false }); q.Parent = pasta; table.insert(claroes, { p = q, g = g, i = i, l = l, t = 0, seg = seg or 0.55, tam = tam, f = forca })
end
local function moverClaroes(dt) for n = #claroes, 1, -1 do local x = claroes[n]; x.t += dt; local u = x.t / x.seg; if u >= 1 then x.p:Destroy(); table.remove(claroes, n) else local k = 0.35 + 0.65 * (1 - (1 - math.min(1, u * 2.4)) ^ 3); x.g.Size = UDim2.fromScale(x.tam * k, x.tam * k); x.i.Rotation += dt * 14; x.i.ImageTransparency = 1 - x.f * (u < 0.12 and u / 0.12 or 1 - ((u - 0.12) / 0.88) ^ 1.6); x.l.Brightness = 3.4 * x.f * (1 - u) end end end
-- ------------------------------------------------------------------ pedras que brotam do chao (so nas lendarias de terra)
local MOLDES; local function molde() if not MOLDES then MOLDES = {}; local A = RS:FindFirstChild("Agua_Moldes"); for _, c in ipairs({ { "costas_terra", "rocha_costa" }, { "tundra_terra", "rocha_neve" }, { "floresta_terra", "pedra_hera" } }) do local f = A and A:FindFirstChild(c[1]); local x = f and f:FindFirstChild(c[2]); if x and x:IsA("MeshPart") then table.insert(MOLDES, x) end end end; return MOLDES[math.random(math.max(1, #MOLDES))] end
local FIXO = { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false }
local function pedra(t, cor, nome, brasa)                                          -- pedra bruta com brasa por dentro, que aparece so nas frestas. t = largura, altura, fundura; devolve as duas partes e o giro que poe a pedra em pe
	local x = molde(); local L = {}; for i = 1, 2 do local q = x and x:Clone() or nova("Part", nil, {}); q:ClearAllChildren(); if x then q.TextureID = "" end; for k, v in pairs(FIXO) do q[k] = v end; q.Name = nome; q.Material = i == 1 and Enum.Material.Basalt or Enum.Material.Neon; q.Color = i == 1 and cor or brasa or BRASA; q.CastShadow = i == 1; q.Size = V(t.Y, t.X, t.Z) * (i == 1 and 1 or 0.935); L[i] = q end; return L
end
local EMPE, DENTRO = CFrame.Angles(0, 0, math.pi / 2), CFrame.Angles(0.17, 0.03, 0.03)
local pontas = {}
local function ponta(p, n, fora_, alt, larg, espera, seg, cor, brasa)
	if #pontas > (CEL and 16 or 52) then return end; cor = cor or Color3.fromRGB(58, 48, 40):Lerp(Color3.fromRGB(92, 76, 58), math.random()); alt *= 1.35
	local L = pedra(V(larg * sorte(0.6, 0.85), alt, larg), cor, "Ponta", brasa); for _, x in ipairs(L) do x.CFrame = CF(0, -900, 0); x.Parent = pasta end; local eixo = (n + fora_ * sorte(0.25, 0.6)).Unit; local lado = eixo:Cross(fora_); lado = lado.Magnitude > 0.05 and lado.Unit or V(1, 0, 0); table.insert(pontas, { L = L, base = CFrame.fromMatrix(p, lado, eixo, lado:Cross(eixo).Unit) * CFrame.Angles(0, sorte(-3, 3), 0), alt = alt, t = -(espera or 0), seg = seg or 1.2 })
end
local function moverPontas(dt)
	for i = #pontas, 1, -1 do local x = pontas[i]; x.t += dt; local t = x.t; if t > x.seg + 0.6 then for _, q in ipairs(x.L) do q:Destroy() end; table.remove(pontas, i) elseif t >= 0 then
		local s = t < 0.16 and 1.12 * (1 - (1 - t / 0.16) ^ 3) or t < 0.26 and 1.12 - 1.2 * (t - 0.16) or t < x.seg and 1 or 1 - ((t - x.seg) / 0.6) ^ 2; local b = x.base * CF(0, x.alt * (s - 0.72), 0) * EMPE; x.L[1].CFrame = b; x.L[2].CFrame = b * DENTRO end end
end
M.chao, M.cores, M.marca, M.jogar, M.clarao, M.pedra, M.ponta, M.TERRA, M.EMPE, M.DENTRO = chao, cores, marca, jogar, clarao, pedra, ponta, TERRA, EMPE, DENTRO
-- ------------------------------------------------------------------ cristais/gelo que brotam: uma ponta lisa e facetada
local lascas = {}
function M.lasca(p, eixo, alt, larg, cor, op)                                 -- op: espera, seg, brilho, tr
	op = op or {}; if #lascas > (CEL and 30 or 130) then return end; local q = nova("Part", pasta, { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = op.brilho and Enum.Material.Neon or Enum.Material.Glass, Color = cor, Transparency = op.tr or 0.15, Reflectance = op.brilho and 0 or 0.08, Size = Vector3.one, CFrame = CF(0, -900, 0) })
	local mesh = nova("SpecialMesh", q, { MeshType = Enum.MeshType.FileMesh, MeshId = "rbxassetid://9756362", Scale = Vector3.zero }); local lado = eixo:Cross(V(0.3, 0, 1)); lado = lado.Magnitude > 0.05 and lado.Unit or V(1, 0, 0); table.insert(lascas, { q = q, mesh = mesh, b = CFrame.fromMatrix(p, lado, eixo.Unit, lado:Cross(eixo.Unit).Unit) * CFrame.Angles(0, sorte(-3, 3), 0), alt = alt, larg = larg, t = -(op.espera or 0), seg = op.seg or 1.2, tr = op.tr or 0.15 })
end
local function moverLascas(dt)
	for i = #lascas, 1, -1 do local x = lascas[i]; x.t += dt; local t = x.t; if t > x.seg + 0.5 then x.q:Destroy(); table.remove(lascas, i) elseif t >= 0 then local s = t < 0.14 and 1.1 * (1 - (1 - t / 0.14) ^ 3) or t < 0.24 and 1.1 - (t - 0.14) or 1; local f = math.clamp((t - x.seg) / 0.5, 0, 1); x.mesh.Scale = V(x.larg, x.alt * s, x.larg); x.q.CFrame = x.b * CF(0, x.alt * s * 0.42, 0); x.q.Transparency = x.tr + (1 - x.tr) * f end end
end
-- ------------------------------------------------------------------ anel que se abre rente ao chao (onda de choque) e estouro num ponto
local aneis = {}
function M.anel(p, n, r0, r1, seg, cor, op)                                  -- op: img, brilho, tr, alto
	op = op or {}; local q = peca({ Size = V(1, 0.05, 1), CFrame = CFrame.fromMatrix(p + n * (op.alto or 0.12), n:Cross(V(0, 0, 1)).Unit, n) }); local I = {}; for _, f in ipairs({ Enum.NormalId.Top, Enum.NormalId.Bottom }) do local g = nova("SurfaceGui", q, { Face = f, LightInfluence = op.brilho and 0 or 1, Brightness = op.brilho or 1, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(512, 512), MaxDistance = op.vista or 520 })
		if op.img then I[#I + 1] = nova("ImageLabel", g, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = op.img, ImageColor3 = cor, ImageTransparency = 1 }) else local fr = nova("Frame", g, { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.94, 0.94) }); nova("UICorner", fr, { CornerRadius = UDim.new(0.5, 0) }); I[#I + 1] = nova("UIStroke", fr, { Color = cor, Thickness = 14, Transparency = 1 }) end end
	q.Parent = pasta; table.insert(aneis, { q = q, I = I, t = 0, seg = seg, r0 = r0, r1 = r1, tr = op.tr or 0.2 })
end
local function moverAneis(dt) for i = #aneis, 1, -1 do local x = aneis[i]; x.t += dt; local u = x.t / x.seg; if u >= 1 then x.q:Destroy(); table.remove(aneis, i) else local r = x.r0 + (x.r1 - x.r0) * (1 - (1 - u) ^ 2.4); x.q.Size = V(r * 2, 0.05, r * 2); local tr = x.tr + (1 - x.tr) * u ^ 1.5; for _, z in ipairs(x.I) do if z:IsA("ImageLabel") then z.ImageTransparency = tr else z.Transparency = tr; z.Thickness = 14 * (1 - 0.7 * u) end end end end end
function M.solta(p, n, t, eluz) if longe(p) > 520 then return end; local a = nova("Attachment", T, { WorldPosition = p }); local e = (eluz and M.luz or M.po)(a, t); e:Emit(math.ceil(n * PO)); game:GetService("Debris"):AddItem(a, (t.Lifetime and t.Lifetime.Max or 1) + 0.6); return e end
-- ------------------------------------------------------------------ tiros: o servidor manda de onde sai, para onde e a que velocidade; a tela repete a conta
M.tiro = {}; local tiros = {}                                                 -- tiro[tipo] = { faz = f(t) -> objeto com .p (peca), bate = f(pos, t) , some = s }
function M.atira(t) local E = M.tiro[t.tipo]; if not E or longe(t.de) > 520 then return end; local x = E.faz(t); x.t = t; x.pos = t.de; x.dir = t.dir.Unit; x.x = 0; x.E = E; tiros[t.id] = x end
local function fimTiro(id, pos) local x = tiros[id]; if not x then return end; tiros[id] = nil; if x.E.bate then x.E.bate(pos or x.pos, x.t, x) end; for _, e in ipairs(x.p:GetDescendants()) do if e:IsA("ParticleEmitter") or e:IsA("Trail") then e.Enabled = false elseif e:IsA("PointLight") then e.Enabled = false end end; if x.corpo then x.corpo:Destroy() end; x.p.Transparency = 1; task.delay(x.E.some or 0.8, x.p.Destroy, x.p) end
function M.bateu(t) if tiros[t.id] then fimTiro(t.id, t.pos) end end
local function moverTiros(dt)
	for id, x in pairs(tiros) do local t = x.t; local a = t.alvo; if a and t.giro and a.Parent then local d = a.Position - x.pos; if d.Magnitude > 0.5 then local ang = x.dir:Angle(d.Unit); if ang > 1e-3 then x.dir = x.dir:Lerp(d.Unit, math.min(1, math.rad(t.giro) * dt / ang)); x.dir = x.dir.Magnitude > 0.01 and x.dir.Unit or d.Unit end end end
		x.pos += x.dir * t.vel * dt; x.x += t.vel * dt; x.p.CFrame = CFrame.lookAt(x.pos, x.pos + x.dir); if x.E.move then x.E.move(x, dt) end; if x.x > t.alc + 6 then fimTiro(id) end end
end
-- ------------------------------------------------------------------ tremor curto da tela perto do impacto
local treme = 0
function M.tremer(p, f) local h = eu and eu.Character and eu.Character:FindFirstChild("HumanoidRootPart"); local d = h and (h.Position - p).Magnitude or 99; treme = math.max(treme, f * math.clamp(1 - d / 55, 0, 1)) end
Run:BindToRenderStep("Bichos_Tremor", Enum.RenderPriority.Camera.Value + 3, function(dt) if treme < 0.01 then return end; local t = os.clock() * 31; local c = workspace.CurrentCamera; c.CFrame *= CFrame.Angles(math.noise(t, 1) * treme * 0.028, math.noise(t, 7) * treme * 0.02, math.noise(t, 13) * treme * 0.022); treme *= math.exp(-dt * 6) end)
-- osso do animal na pose deste quadro
function M.osso(s, n) local b = s.os[n]; if b == nil then b = s.m:FindFirstChild(n, true) or false; s.os[n] = b end; return b and b.TransformedWorldCFrame end
function M.lend(m) return m:GetAttribute("Skin") == "lendario" end
-- ------------------------------------------------------------------ raio: um fio de luz quebrado entre dois pontos, que some depressa
local fios = {}
function M.fio(a, b, cor, larg, seg, op)                                       -- op: partes, torto (studs), brilho
	op = op or {}; local d = b - a; if d.Magnitude < 0.2 or #fios > (CEL and 30 or 150) or longe(a) > 480 then return end; local n = op.partes or math.clamp(math.floor(d.Magnitude / 1.1), 3, 9); local q = a; local torto = op.torto or math.min(1.1, d.Magnitude * 0.15)
	for i = 1, n do local w = i == n and b or a + d * (i / n) + V(sorte(-1, 1), sorte(-1, 1), sorte(-1, 1)) * torto; local v = w - q
		for j, z in ipairs({ { larg, Color3.new(1, 1, 1), 0.02 }, { larg * 2.6, cor, op.brilho and 0.62 or 0.78 } }) do if v.Magnitude > 0.05 then local x = peca({ Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon, Color = z[2], Transparency = z[3], Size = V(v.Magnitude + larg, z[1], z[1]), CFrame = CFrame.lookAt((q + w) / 2, w) * CFrame.Angles(0, math.pi / 2, 0) }); x.Parent = pasta; table.insert(fios, { q = x, t = 0, seg = seg * (j == 1 and 0.8 or 1), tr = z[3], c = v.Magnitude + larg, w = z[1] }) end end; q = w end
end
local function moverFios(dt) for i = #fios, 1, -1 do local x = fios[i]; x.t += dt; local u = x.t / x.seg; if u >= 1 then x.q:Destroy(); table.remove(fios, i) else local p = u < 0.55 and (math.floor(u * 14) % 3 == 1 and 0.5 or 0) or u; x.q.Transparency = x.tr + (1 - x.tr) * p; x.q.Size = V(x.c, x.w * (1 - 0.5 * u), x.w * (1 - 0.5 * u)) end end end
-- ------------------------------------------------------------------ agua do mar: onde esta a superficie, respingo e espuma
local rMar = RaycastParams.new(); rMar.FilterType = Enum.RaycastFilterType.Include; rMar.FilterDescendantsInstances = { T }; rMar.IgnoreWater = false
function M.mar(p, y) local r = workspace:Raycast(V(p.X, (y or 8) + 6, p.Z), V(0, -12, 0), rMar); return r and r.Material == Enum.Material.Water and r.Position or nil end
local ESPUMA = ColorSequence.new(Color3.fromRGB(236, 244, 246), Color3.fromRGB(196, 220, 228))
function M.respingo(p, n, forca, k, op)                                        -- gotas que sobem e caem + nevoa branca
	M.solta(p, n, { Texture = M.BRILHO, Color = ESPUMA, LightInfluence = 0.8, LightEmission = 0.25, Lifetime = NumberRange.new(0.6, 1.2), Speed = NumberRange.new(forca * 0.5, forca), Acceleration = V(0, -46, 0), Drag = 0.3, SpreadAngle = Vector2.new((op and op.abre) or 34, (op and op.abre) or 34), Size = seq({ 0, 0.55 * k }, { 1, 0.2 * k }), Transparency = seq({ 0, 0.1 }, { 0.8, 0.35 }, { 1, 1 }) })
	M.solta(p, n * 0.4, { Color = ESPUMA, LightEmission = 0.1, Lifetime = NumberRange.new(0.6, 1.3), Speed = NumberRange.new(forca * 0.2, forca * 0.55), Acceleration = V(0, -14, 0), Drag = 1.6, SpreadAngle = Vector2.new(50, 50), Size = seq({ 0, 1.2 * k }, { 1, 4.4 * k }), Transparency = seq({ 0, 0.42 }, { 0.5, 0.68 }, { 1, 1 }) })
end
function M.espuma(p, r0, r1, seg, k) for _, z in ipairs({ { 0, 0.35 }, { 0.45, 0.6 } }) do M.anel(p, V(0, 1, 0), r0, r1 * (1 - z[1] * 0.4), seg * (1 + z[1]), Color3.fromRGB(232, 242, 246), { tr = z[2], alto = 0.18 }) end; M.solta(p + V(0, 0.3, 0), 14 * k, { Color = ESPUMA, Lifetime = NumberRange.new(0.8, 1.6), Speed = NumberRange.new(r1 * 0.5, r1 * 1.1), Drag = 2.6, SpreadAngle = Vector2.new(180, 6), EmissionDirection = Enum.NormalId.Front, Size = seq({ 0, 1.2 * k }, { 1, 5 * k }), Transparency = seq({ 0, 0.5 }, { 1, 1 }) }) end
-- faixa deitada na agua ou no chao com uma textura que corre (corrente, rastro). Devolve a Beam; quem chama apaga com faixa:Destroy() (os encaixes vao junto)
function M.faixa(cf, comp, larg, tex, op)                                     -- cf: comeco, olhando para onde corre
	if not tex or tex == "" then return nil end; op = op or {}; local d, r = cf.LookVector, cf.RightVector; local h = peca({ Size = V(0.2, 0.2, 0.2), CFrame = cf }); h.Parent = pasta; local a, b = nova("Attachment", h, {}), nova("Attachment", h, {}); local n = d:Cross(r); a.WorldCFrame = CFrame.fromMatrix(cf.Position, d, r:Cross(d), r); b.WorldCFrame = CFrame.fromMatrix(cf.Position + d * comp, d, r:Cross(d), r); local _ = n
	return nova("Beam", h, { Attachment0 = a, Attachment1 = b, FaceCamera = false, Width0 = larg * (op.fino or 0.85), Width1 = larg, Texture = tex, TextureLength = op.passo or 8, TextureMode = Enum.TextureMode.Wrap, TextureSpeed = op.vel or 1.5, Segments = 1, LightInfluence = op.brilho and 0 or 0.8, LightEmission = op.brilho and 0.8 or 0.1, Brightness = op.brilho or 1, Color = ColorSequence.new(op.cor or Color3.fromRGB(236, 246, 250)), Transparency = seq({ 0, 1 }, { 0.12, op.tr or 0.25 }, { 0.75, (op.tr or 0.25) + 0.1 }, { 1, 1 }) }), h
end
function M.passo(dt)
	if #fios > 0 then moverFios(dt) end
	if #marcas > 0 then apagarMarcas() end; if #soltos > 0 then moverTorroes(dt) end; if #claroes > 0 then moverClaroes(dt) end; if #pontas > 0 then moverPontas(dt) end; if #lascas > 0 then moverLascas(dt) end; if #aneis > 0 then moverAneis(dt) end; if next(tiros) then moverTiros(dt) end
end
return M
