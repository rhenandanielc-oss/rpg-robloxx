-- Escorpiao_Patas (27/12): em ladeira de areia cada pata procura o chao sozinha: nenhuma ponta fica no ar nem enfiada na duna. So imagem, so nesta tela e so de perto; nada muda na luta.
-- Como: mede a areia embaixo de cada ponta, compara com o plano do corpo e gira so a coxa daquela pata o bastante para subir ou descer a diferenca. O passo da animacao continua igual por cima.
local Run, CS, UIS = game:GetService("RunService"), game:GetService("CollectionService"), game:GetService("UserInputService")
local CEL = UIS.TouchEnabled and not UIS.MouseEnabled; local ALCANCE = CEL and 60 or 110; local LISTA = { "1D", "2E", "3D", "4E", "1E", "2D", "3E", "4D" }
local V = Vector3.new; local XZ = V(1, 0, 1); local L = {}
local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = { workspace.Terrain }; rp.IgnoreWater = true
local function solto(b, raiz) if b == raiz or b:IsA("BasePart") then return b.CFrame end; return solto(b.Parent, raiz) * b.CFrame end      -- posicao do osso sem animacao
local function ligar(m)
	if L[m] then return end; local r = m.PrimaryPart; if not r then return end; local e = m:GetAttribute("Escala") or 1; local P = {}
	for i, n in ipairs(LISTA) do local pe, coxa = m:FindFirstChild("Pe" .. n, true), m:FindFirstChild("Coxa" .. n, true); if not pe or not coxa then return end; local q = r.CFrame:ToObjectSpace(solto(pe, r)); local desce = -q.YVector.Y; if desce < 0.3 then return end; P[i] = { pe = pe, coxa = coxa, off = q.Position.Y / desce / e, d = 0, alvo = 0 } end      -- a ponta fica onde o osso do pe encosta no chao
	L[m] = { r = r, P = P, vez = 0, f = 0 }
end
local function plano(cf, p) local n = cf.UpVector; local d = p - cf.Position; return cf.Position.Y - (n.X * d.X + n.Z * d.Z) / math.max(n.Y, 0.4) end
local function passo(dt)
	local cam = workspace.CurrentCamera.CFrame.Position
	for m, s in pairs(L) do
		if not m:IsDescendantOf(workspace) or not s.r.Parent then L[m] = nil continue end; local cf = s.r.CFrame; if (cf.Position - cam).Magnitude > ALCANCE then s.f = 0 continue end
		local K = m:GetAttribute("Escala") or 1; local fora = m:GetAttribute("Enterrado") or m:GetAttribute("Nadando") or m:GetAttribute("Incapacitado") or m:GetAttribute("Estado") == "Morto"; s.f += ((fora and 0 or 1) - s.f) * (1 - math.exp(-dt * 5))
		for v = 1, 2 do s.vez = s.vez % 8 + 1; local x = s.P[s.vez]; local q = x.pe.TransformedWorldCFrame * V(0, x.off * K, 0); local y0 = plano(cf, q); local h = workspace:Raycast(V(q.X, y0 + 4 * K, q.Z), V(0, -8 * K, 0), rp); x.alvo = h and math.clamp(h.Position.Y - y0, -2 * K, 2 * K) or 0 end      -- duas patas por quadro: 8 medidas a cada 4 quadros
		for _, x in ipairs(s.P) do
			x.d += (x.alvo - x.d) * (1 - math.exp(-dt * 14)); local d = x.d * s.f; local b = x.coxa; local T = b.Transform; if T == x.pus then T = x.base end; if math.abs(d) < 0.03 then if x.pus then b.Transform = T; x.pus = nil end continue end      -- guarda a pose da animacao: quando ela nao atualiza, a correcao nao se soma
			local W = b.TransformedWorldCFrame; local q = x.pe.TransformedWorldCFrame * V(0, x.off * K, 0); local rd = (q - W.Position) * XZ; local dist = rd.Magnitude; if dist < 0.5 * K then continue end
			local eixo = (rd / dist):Cross(Vector3.yAxis); local C0 = (W * b.Transform:Inverse()).Rotation; local novo = C0:Inverse() * CFrame.fromAxisAngle(eixo, math.atan2(d, dist)) * C0 * T; b.Transform = novo; x.base = T; x.pus = b.Transform
		end
	end
end
Run.PreSimulation:Connect(passo)
local function ver(m) if not m:IsDescendantOf(workspace) then return end; task.spawn(function() for _ = 1, 20 do if not m:IsDescendantOf(workspace) then return end; ligar(m); if L[m] then return end; task.wait(0.5) end end) end
for _, m in ipairs(CS:GetTagged("EscorpiaoSelvagem")) do ver(m) end; CS:GetInstanceAddedSignal("EscorpiaoSelvagem"):Connect(ver); CS:GetInstanceRemovedSignal("EscorpiaoSelvagem"):Connect(function(m) L[m] = nil end)
