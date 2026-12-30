-- Escorpiao_Cliente (27/12): baixa os movimentos antes da hora e desenha o escorpiao entre os dois ultimos passos do servidor (sem isso ele anda "picado" na tela).
-- So a imagem: dano, distancia e colisao sao do servidor.
local CS, Run, RS = game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("ReplicatedStorage")
task.spawn(function() local L = RS:WaitForChild("Escorpiao_Clipes", 60); if not L then return end; local a = {}; for n, t in pairs(require(L)) do if t.id ~= "" then local x = Instance.new("Animation"); x.Name = n; x.AnimationId = t.id; table.insert(a, x) end end; game:GetService("ContentProvider"):PreloadAsync(a) end)
local vivos = {}; local DIST = 320
local function por(m) if not m:IsDescendantOf(workspace) then return end; local r = m.PrimaryPart or m:WaitForChild("RootPart", 10); if r and m.Parent then vivos[m] = { r = r, L = {}, meio = 0.04 } end end
for _, m in ipairs(CS:GetTagged("EscorpiaoSelvagem")) do task.spawn(por, m) end; CS:GetInstanceAddedSignal("EscorpiaoSelvagem"):Connect(por); CS:GetInstanceRemovedSignal("EscorpiaoSelvagem"):Connect(function(m) vivos[m] = nil end)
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
