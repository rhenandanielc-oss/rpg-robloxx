-- Bichos_Cliente (28/12): baixa os movimentos antes da hora e desenha cada animal da base Bichos_Mundo entre os dois ultimos passos do servidor (sem isso ele anda "picado" na tela).
-- So a imagem: dano, distancia e colisao sao do servidor.
local CS, Run, RS = game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("ReplicatedStorage")
local Dados = require(RS:WaitForChild("Bichos_Dados"))
for ID in pairs(Dados) do task.spawn(function() local L = RS:FindFirstChild(ID .. "_Clipes"); if not L then return end; local a = {}; for n, t in pairs(require(L)) do if t.id ~= "" then local x = Instance.new("Animation"); x.Name = n; x.AnimationId = t.id; table.insert(a, x) end end; game:GetService("ContentProvider"):PreloadAsync(a) end) end
local vivos = {}; local DIST = 320
local function por(m) if not m:IsDescendantOf(workspace) then return end; local r = m.PrimaryPart or m:WaitForChild("RootPart", 10); if r and m.Parent then vivos[m] = { r = r, L = {}, meio = 0.04 } end end
for ID in pairs(Dados) do local TAG = ID .. "Selvagem"; for _, m in ipairs(CS:GetTagged(TAG)) do task.spawn(por, m) end; CS:GetInstanceAddedSignal(TAG):Connect(por); CS:GetInstanceRemovedSignal(TAG):Connect(function(m) vivos[m] = nil end) end
local function guarda(s, cf, t0) local L = s.L; local u = L[#L]; if u then s.meio += (math.clamp(t0 - u.t, 0.012, 0.12) - s.meio) * 0.12; if (u.cf.Position - cf.Position).Magnitude > 24 then table.clear(L) end end; table.insert(L, { t = t0, cf = cf }); if #L > 8 then table.remove(L, 1) end end
-- o passo novo do servidor chega DEPOIS do desenho: guarda e devolve na hora a posicao desenhada, para camera, sons, pegadas e efeitos lerem sempre a mesma (28/12)
Run.PreAnimation:Connect(function() for _, s in pairs(vivos) do local q, r = s.posto, s.r; if q and r.Parent then local cf = r.CFrame; if cf ~= q then guarda(s, cf, os.clock()); if #s.L == 1 then s.posto = cf else r.CFrame = q; s.posto = r.CFrame end end end end end)
Run.PreRender:Connect(function()
	local t0 = os.clock(); local cp = workspace.CurrentCamera.CFrame.Position
	for m, s in pairs(vivos) do
		local r = s.r; if not r.Parent then if not m.Parent then vivos[m] = nil end; continue end
		local cf = r.CFrame; local L = s.L; if (cf.Position - cp).Magnitude > DIST then table.clear(L); s.posto = nil; continue end
		if cf ~= s.posto then guarda(s, cf, t0) end
		local n = #L; if n < 2 then if n == 1 and L[1].cf ~= cf then r.CFrame = L[1].cf end; s.posto = r.CFrame; continue end; local t = t0 - math.clamp(s.meio * 1.7, 0.03, 0.13); local al = L[n].cf
		if t <= L[1].t then al = L[1].cf else for i = 1, n - 1 do local a, b = L[i], L[i + 1]; if t >= a.t and t < b.t then al = a.cf:Lerp(b.cf, (t - a.t) / math.max(1e-3, b.t - a.t)); break end end end
		if al ~= cf then r.CFrame = al end; s.posto = r.CFrame
	end
end)

-- empurrao que um animal da base deu nesta pessoa: a propria tela move o corpo dela (o servidor ja decidiu)
RS:WaitForChild("BichosEfeito").OnClientEvent:Connect(function(tipo, v)
	if tipo ~= "empurra" or typeof(v) ~= "Vector3" then return end; local ch = game:GetService("Players").LocalPlayer.Character; local h, hu = ch and ch:FindFirstChild("HumanoidRootPart"), ch and ch:FindFirstChildOfClass("Humanoid"); if not (h and hu) or hu.Sit or hu.Health <= 0 or h.Anchored then return end
	local a = Instance.new("Attachment"); a.Parent = h; local l = Instance.new("LinearVelocity"); l.Attachment0 = a; l.MaxForce = 1e5; l.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane; l.PrimaryTangentAxis = Vector3.xAxis; l.SecondaryTangentAxis = Vector3.zAxis; l.PlaneVelocity = Vector2.new(v.X, v.Z); l.Parent = h
	if v.Y > 1 then h.AssemblyLinearVelocity += Vector3.new(0, v.Y, 0) end; local t0 = os.clock(); while os.clock() - t0 < 0.28 and h.Parent do local k = 1 - (os.clock() - t0) / 0.28; l.PlaneVelocity = Vector2.new(v.X, v.Z) * k; Run.Heartbeat:Wait() end; l:Destroy(); a:Destroy()
end)
