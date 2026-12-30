-- VentoAsas_Cliente (28/12): so imagem, so nesta tela.
--  * pele lendaria (Skin = "lendario") planando, mergulhando ou na arrancada: um fio de luz da cor do elemento sai da ponta de cada asa (dragoes e Wyvern);
--  * Wyvern de qualquer cor: poeira do chao de verdade ao decolar, ao pousar e ao passar rente ao chao (os dragoes ja tem a deles em EfeitosAsas).
local RS, Run, CS, UIS, Debris = game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("CollectionService"), game:GetService("UserInputService"), game:GetService("Debris")
local Dados = require(RS:WaitForChild("Dragoes_Aparencia")); local V = Vector3.new
local CEL = UIS.TouchEnabled and not UIS.MouseEnabled; local ALCANCE = CEL and 160 or 300
local pasta = Instance.new("Folder"); pasta.Name = "VentoAsas"; pasta.Parent = workspace; local L = {}
local function nova(c, pai, t) local x = Instance.new(c); for k, v in pairs(t) do x[k] = v end; x.Parent = pai; return x end
local function cor(m, p)                                               -- cor do chao logo abaixo; na agua, respingo claro
	local rp = RaycastParams.new(); rp.FilterDescendantsInstances = { m, pasta }; local h = workspace:Raycast(p + V(0, 3, 0), V(0, -40, 0), rp); if not h then return nil end
	if h.Material == Enum.Material.Water then return Color3.fromRGB(214, 234, 240), h.Position, true end
	local c = h.Instance == workspace.Terrain and workspace.Terrain:GetMaterialColor(h.Material) or h.Instance.Color; return c:Lerp(Color3.fromRGB(196, 178, 150), 0.45), h.Position, false
end
local function poeira(s, forca)
	local m = s.m; local c, q, agua = cor(m, m:GetPivot().Position); if not c then return end; local k = m:GetAttribute("Escala") or 1
	local p = nova("Part", pasta, { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V(12, 0.4, 12) * k, CFrame = CFrame.new(q + V(0, 0.4, 0)) })
	local e = nova("ParticleEmitter", p, { Texture = "rbxasset://textures/particles/smoke_main.dds", Rate = 0, Color = ColorSequence.new(c), LightInfluence = 1, Lifetime = NumberRange.new(0.9, 1.8), Speed = NumberRange.new(8 * k, 20 * k), Drag = 2.6, SpreadAngle = Vector2.new(82, 82), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30), Acceleration = V(0, agua and -8 or 1.2, 0),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6 * k), NumberSequenceKeypoint.new(1, 7 * k) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.4, 0.72), NumberSequenceKeypoint.new(1, 1) }) })
	e:Emit(math.floor((CEL and 10 or 26) * forca)); Debris:AddItem(p, 2.4)
end
local function ligar(m, D)
	if not m:IsDescendantOf(workspace) then return end; if L[m] then return end; local s = { m = m, D = D, pontas = {}, pos = m:GetPivot().Position, vel = 0, noAr = m:GetAttribute("NoAr") == true, tP = 0 }
	for _, n in ipairs(D.pontas) do
		local p = nova("Part", pasta, { Name = "Ponta", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V(0.2, 0.2, 0.2), CFrame = m:GetPivot() })
		local a0, a1 = nova("Attachment", p, {}), nova("Attachment", p, {}); local A = D.aura
		local t = nova("Trail", p, { Attachment0 = a0, Attachment1 = a1, Enabled = false, FaceCamera = true, Lifetime = CEL and 0.4 or 0.75, MinLength = 0.15, LightEmission = 0.5, LightInfluence = 0, Color = ColorSequence.new(A.claro, A.meio), WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.3, 1), NumberSequenceKeypoint.new(1, 0) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.2, 0.4), NumberSequenceKeypoint.new(1, 1) }) })
		table.insert(s.pontas, { nome = n, p = p, a0 = a0, a1 = a1, t = t })
	end
	if D.po then s.c = m:GetAttributeChangedSignal("NoAr"):Connect(function() local ar = m:GetAttribute("NoAr") == true; if ar ~= s.noAr then s.noAr = ar; if s.perto then poeira(s, 1) end end end) end
	L[m] = s
end
local function desligar(m) local s = L[m]; if not s then return end; L[m] = nil; if s.c then s.c:Disconnect() end; for _, x in ipairs(s.pontas) do x.p:Destroy() end end
Run.RenderStepped:Connect(function(dt)
	dt = math.min(dt, 0.1); local cam = workspace.CurrentCamera.CFrame.Position
	for m, s in pairs(L) do
		if not m:IsDescendantOf(workspace) then desligar(m) continue end
		local pv = m:GetPivot(); local d = (pv.Position - s.pos).Magnitude; s.pos = pv.Position; if d < 30 then s.vel += (d / math.max(dt, 1 / 240) - s.vel) * math.min(1, dt * 5) end
		s.perto = (pv.Position - cam).Magnitude < ALCANCE; local ar = m:GetAttribute("NoAr") == true; local k = m:GetAttribute("Escala") or 1
		local on = s.perto and ar and s.vel > 16 * math.max(k, 0.4) and m:GetAttribute("Skin") == "lendario" and not m:GetAttribute("Incapacitado") and (m:GetAttribute("PassoInvisivel") or 0) < workspace:GetServerTimeNow()
		for _, x in ipairs(s.pontas) do
			if on then
				local b = x.b; if not (b and b.Parent) then b = m:FindFirstChild(x.nome, true); x.b = b end      -- com streaming o osso pode voltar outro
				if b then
					local q = pv:PointToObjectSpace(b.TransformedWorldCFrame.Position); local vy = x.q and math.abs(q.Y - x.q.Y) / math.max(dt, 1 / 240) or 99; x.q = q; x.bate = math.max(vy, (x.bate or 99) * math.exp(-dt * 5))
					x.p.CFrame = CFrame.new(pv * (q * V(s.D.estica or 1, 1, 1))); x.a0.Position = V(0, 0.2 * k, 0); x.a1.Position = V(0, -0.2 * k, 0)
				end
			end
			local lig = on and (x.bate or 99) < 9 * k                       -- so com a asa firme (planando, mergulhando, na arrancada): batendo, o fio viraria zigue-zague
			if x.t.Enabled ~= lig then if lig then x.t:Clear() end; x.t.Enabled = lig end
		end
		if s.D.po and s.perto and ar and s.vel > 24 and os.clock() - s.tP > 0.3 then s.tP = os.clock(); local _, q = cor(m, pv.Position); if q and pv.Position.Y - q.Y < 13 * k then poeira(s, 0.22) end end      -- rente ao chao
	end
end)
for id, D in pairs(Dados) do
	local tag = id .. "Selvagem"; for _, m in ipairs(CS:GetTagged(tag)) do ligar(m, D) end
	CS:GetInstanceAddedSignal(tag):Connect(function(m) ligar(m, D) end); CS:GetInstanceRemovedSignal(tag):Connect(desligar)
end
