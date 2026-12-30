-- Fauna_Cliente (27/12): a fauna na tela do jogador. Suaviza o andar (desenha entre os dois ultimos passos do servidor), mostra a coleta so para quem ajudou a abater,
-- apaga o corpo aos poucos e faz os efeitos pequenos de cada especie (clarao, poeira, geada, cristal, terra, espinhos). So imagem: quem decide e o servidor.
local CS, Run, RS, TS, Players, Luz, CP = game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("ReplicatedStorage"), game:GetService("TweenService"), game:GetService("Players"), game:GetService("Lighting"), game:GetService("ContentProvider")
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB; local eu = Players.LocalPlayer; local uid = tostring(eu.UserId); local DIST = 260
local Clipes = require(RS:WaitForChild("Fauna_Clipes")); local pasta = Instance.new("Folder"); pasta.Name = "Fauna_NaTela"; pasta.Parent = workspace
local FUMO, BRILHO = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"

local baixado = {}                                                        -- os movimentos da especie descem quando o primeiro animal dela aparece por perto
local function baixar(id) if baixado[id] or not Clipes[id] then return end; baixado[id] = true; task.spawn(function() local L = {}; for _, n in ipairs({ id, id .. "_voo" }) do for k, t in pairs(Clipes[n] or {}) do if t.id ~= "" then local a = Instance.new("Animation"); a.Name = k; a.AnimationId = t.id; table.insert(L, a) end end end; if #L > 0 then CP:PreloadAsync(L) end end) end

-- ------------------------------------------------------------------ efeitos
local function sopro(p, op)                                               -- um punhado de particulas em um lugar
	local a = Instance.new("Attachment"); a.WorldPosition = p; a.Parent = workspace.Terrain; local e = Instance.new("ParticleEmitter"); e.Enabled = false; e.Texture = op.tex or FUMO; e.Color = ColorSequence.new(op.cor, op.cor2 or op.cor)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, op.t0 or 0.5), NumberSequenceKeypoint.new(1, op.t1 or 1.6) }); e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, op.op or 0.45), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new((op.vida or 0.8) * 0.7, op.vida or 0.8); e.Speed = NumberRange.new((op.vel or 4) * 0.5, op.vel or 4); e.SpreadAngle = Vector2.new(op.abre or 180, op.abre or 180); e.Acceleration = V(0, op.g or -3, 0); e.Drag = op.freio or 2.5; e.Rotation = NumberRange.new(0, 360); e.RotSpeed = NumberRange.new(-60, 60); e.LightEmission = op.luz or 0; e.LightInfluence = op.luz and 1 - op.luz or 1; e.Parent = a; e:Emit(op.n or 10); task.delay((op.vida or 0.8) + 0.2, a.Destroy, a)
end
local raio = RaycastParams.new(); raio.FilterType = Enum.RaycastFilterType.Include; raio.FilterDescendantsInstances = { workspace.Terrain }; raio.IgnoreWater = true
local function corChao(p) local r = workspace:Raycast(p + V(0, 3, 0), V(0, -8, 0), raio); if not r then return C3(120, 104, 84) end; local ok, c = pcall(function() return workspace.Terrain:GetMaterialColor(r.Material) end); return ok and c or C3(120, 104, 84) end
local function clarao(s, cor, forca, alc, seg) local l = Instance.new("PointLight"); l.Color = cor; l.Range = alc; l.Brightness = forca; l.Shadows = false; l.Parent = s.r; TS:Create(l, TweenInfo.new(seg, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play(); task.delay(seg + 0.1, l.Destroy, l) end
local EF = {}
function EF.clarao(s, p) clarao(s, C3(150, 255, 190), 9, 24, 1.1); sopro(p + V(0, 0.8, 0), { tex = BRILHO, cor = C3(170, 255, 200), t0 = 0.5, t1 = 0.1, n = 18, vel = 9, vida = 0.9, luz = 1, op = 0.1 }) end
function EF.brilho(s, p) clarao(s, C3(190, 230, 255), 4, 14, 0.7); sopro(p + V(0, 1, 0), { tex = BRILHO, cor = C3(210, 240, 255), cor2 = C3(255, 220, 250), t0 = 0.45, t1 = 0.05, n = 16, vel = 7, vida = 0.8, luz = 1, op = 0.1 }) end
function EF.poeira(_, p) sopro(p + V(0, 1, 0), { cor = C3(70, 66, 64), cor2 = C3(110, 104, 100), t0 = 1.2, t1 = 4.5, n = 22, vel = 9, vida = 2.2, g = 0.6, op = 0.35 }) end
function EF.frio(_, p) sopro(p, { cor = C3(226, 242, 255), t0 = 0.8, t1 = 3, n = 14, vel = 7, vida = 1.6, g = -1, op = 0.45, luz = 0.3 }); sopro(p, { tex = BRILHO, cor = C3(220, 244, 255), t0 = 0.3, t1 = 0.05, n = 14, vel = 9, vida = 1.2, luz = 1, op = 0.1 }) end
function EF.casco(_, p) sopro(p + V(0, 0.8, 0), { cor = C3(190, 176, 150), t0 = 0.3, t1 = 0.9, n = 7, vel = 6, vida = 0.45, op = 0.4 }) end
function EF.enterra(_, p) for i = 0, 3 do task.delay(i * 0.25, sopro, p + V(0, 0.2, 0), { cor = corChao(p), t0 = 0.4, t1 = 1.5, n = 9, vel = 7, vida = 0.8, abre = 60, g = -14, op = 0.25 }) end end
function EF.raspa(s, p) for i = 0, 1 do task.delay(i * 0.28, sopro, p - s.r.CFrame.LookVector * 1.4, { cor = corChao(p), t0 = 0.5, t1 = 2, n = 9, vel = 7, vida = 0.9, abre = 70, g = -4, op = 0.4 }) end end
function EF.decola(_, p) sopro(p + V(0, 0.4, 0), { cor = corChao(p), t0 = 0.4, t1 = 1.6, n = 8, vel = 6, vida = 0.7, op = 0.55 }) end
function EF.pousa(_, p) sopro(p + V(0, 0.2, 0), { cor = corChao(p), t0 = 0.3, t1 = 1, n = 5, vel = 3.5, vida = 0.6, op = 0.6 }) end
function EF.tomba(_, p) sopro(p + V(0, 0.2, 0), { cor = corChao(p), t0 = 0.5, t1 = 1.9, n = 10, vel = 6, vida = 0.9, op = 0.45 }) end
function EF.espinho(s, p)                                                 -- farpas curtas em volta do corpo, no instante em que os espinhos se armam
	task.wait(0.22); if not s.r.Parent then return end
	for i = 1, 14 do local g = i / 14 * 6.283 + math.random() * 0.3; local d = V(math.cos(g), 0.35 + math.random() * 0.8, math.sin(g)).Unit; local x = Instance.new("Part"); x.Anchored = true; x.CanCollide = false; x.CanQuery = false; x.CanTouch = false; x.CastShadow = false; x.Color = C3(66, 54, 48); x.Material = Enum.Material.SmoothPlastic; x.Size = V(0.07, 0.07, 0.9); local o = p + V(0, 1.4, 0) + d * 1.3; x.CFrame = CFrame.lookAt(o, o + d); x.Parent = pasta; TS:Create(x, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = x.CFrame * CF(0, 0, -2.8), Transparency = 1 }):Play(); task.delay(0.4, x.Destroy, x) end
end

-- ------------------------------------------------------------------ cada animal
local vivos = {}
local function pele(s) local L = {}; for _, x in ipairs(s.m:GetDescendants()) do if x:IsA("BasePart") and (x:IsA("MeshPart") or x.Name == "Corpo") then table.insert(L, x) end end; return L end
local function sumindo(s) s.some = s.some or os.clock() end
local function meu(s) local pr = s.r:FindFirstChild("Coletar"); if pr then local pode = false; for u in (s.m:GetAttribute("Coletores") or ""):gmatch("%d+") do if u == uid then pode = true end end; pr.Enabled = pode and not s.some end end
local function por(m)
	local r = m.PrimaryPart or m:WaitForChild("Raiz", 10); if not r or not m.Parent then return end; local id = m:GetAttribute("FaunaId") or ""; local s = { m = m, r = r, L = {}, meio = 0.07, id = id }; vivos[m] = s; baixar(id)
	m:GetAttributeChangedSignal("Efeito"):Connect(function() local n = (m:GetAttribute("Efeito") or ""):match("^(%a+)#"); local f = n and EF[n]; local c = workspace.CurrentCamera; if f and c and (c.CFrame.Position - r.Position).Magnitude < 170 then task.spawn(f, s, r.Position) end end)
	m:GetAttributeChangedSignal("Coletores"):Connect(function() meu(s) end); r.ChildAdded:Connect(function(x) if x.Name == "Coletar" then meu(s) end end); meu(s)
	m:GetAttributeChangedSignal("Sumindo"):Connect(function() if m:GetAttribute("Sumindo") then sumindo(s); meu(s) end end)
	if id == "besouro_luminoso" then local l = Instance.new("PointLight"); l.Name = "Lanterna"; l.Color = C3(140, 255, 180); l.Range = 9; l.Brightness = 0; l.Shadows = false; l.Parent = r; s.lanterna = l
	elseif id == "mariposa" or id == "escaravelho" then local a = Instance.new("Attachment"); a.Position = V(0, 0.7, 0); a.Parent = r; local e = Instance.new("ParticleEmitter"); e.Texture = BRILHO; e.Color = ColorSequence.new(id == "mariposa" and C3(214, 240, 255) or C3(255, 226, 250)); e.Size = NumberSequence.new(0.16, 0); e.Lifetime = NumberRange.new(0.8, 1.4); e.Rate = id == "mariposa" and 7 or 2.5; e.Speed = NumberRange.new(0.3, 0.8); e.SpreadAngle = Vector2.new(180, 180); e.Acceleration = V(0, id == "mariposa" and -1.2 or 0.2, 0); e.LightEmission = 0.8; e.Parent = a; s.po = e end
end
for _, m in ipairs(CS:GetTagged("FaunaAnimal")) do task.spawn(por, m) end; CS:GetInstanceAddedSignal("FaunaAnimal"):Connect(por); CS:GetInstanceRemovedSignal("FaunaAnimal"):Connect(function(m) vivos[m] = nil end)

local tDevagar = 0
local function guarda(s, cf, t0) local L = s.L; local u = L[#L]; if u then s.meio += (math.clamp(t0 - u.t, 0.012, 0.25) - s.meio) * 0.14; if (u.cf.Position - cf.Position).Magnitude > 16 then table.clear(L) elseif t0 - u.t > 0.4 then u.t = t0 - s.meio end end; table.insert(L, { t = t0, cf = cf }); if #L > 6 then table.remove(L, 1) end end
-- o passo novo do servidor chega DEPOIS do desenho: guarda e devolve na hora a posicao desenhada, para sons, pegadas e efeitos lerem sempre a mesma (28/12)
Run.PreAnimation:Connect(function() for _, s in pairs(vivos) do local q, r = s.posto, s.r; if q and r.Parent then local cf = r.CFrame; if cf ~= q then guarda(s, cf, os.clock()); if #s.L == 1 then s.posto = cf else r.CFrame = q; s.posto = r.CFrame end end end end end)
Run.PreRender:Connect(function(dt)
	local t0 = os.clock(); local cam = workspace.CurrentCamera; if not cam then return end; local cp = cam.CFrame.Position; tDevagar += dt; local devagar = tDevagar > 0.25; if devagar then tDevagar = 0 end
	for m, s in pairs(vivos) do
		local r = s.r; if not r.Parent then if not m.Parent then vivos[m] = nil end; continue end
		if s.some then local k = math.clamp((t0 - s.some) / 1.2, 0, 1); for _, p in ipairs(s.pele or pele(s)) do p.LocalTransparencyModifier = k end end
		local cf = r.CFrame; local L = s.L; local longe = (cf.Position - cp).Magnitude
		if devagar then
			if s.lanterna then local h = _G.HORA and _G.HORA() or Luz.ClockTime; local noite = (h < 6.5 or h > 17.8) and 1 or 0.25; s.lanterna.Brightness = (m:GetAttribute("Estado") == "Morto" or longe > 140) and 0 or noite * (1.1 + 0.35 * math.sin(t0 * 1.7 + r.Position.X)) end
			if s.po then s.po.Enabled = longe < 110 and m:GetAttribute("Estado") ~= "Morto" end
			local sub = m:GetAttribute("Submerso") and 1 or 0; if sub ~= (s.sub or 0) then s.sub = sub; for _, p in ipairs(pele(s)) do p.LocalTransparencyModifier = sub * 0.55 end end
			if sub == 1 and longe < 90 and math.random() < 0.35 then sopro(r.Position + V(0, 1, 0), { cor = C3(220, 236, 240), t0 = 0.12, t1 = 0.25, n = 3, vel = 1.5, vida = 1.4, g = 3, op = 0.3 }) end
		end
		if longe > DIST then table.clear(L); s.posto = nil; continue end
		if cf ~= s.posto then guarda(s, cf, t0) end
		local n = #L; if n < 2 then if n == 1 and L[1].cf ~= cf then r.CFrame = L[1].cf end; s.posto = r.CFrame; continue end; local t = t0 - math.clamp(s.meio * 1.6, 0.03, 0.32); local al = L[n].cf
		if t <= L[1].t then al = L[1].cf else for i = 1, n - 1 do local a, b = L[i], L[i + 1]; if t >= a.t and t < b.t then al = a.cf:Lerp(b.cf, (t - a.t) / math.max(1e-3, b.t - a.t)); break end end end
		if al ~= cf then r.CFrame = al end; s.posto = r.CFrame
	end
end)
