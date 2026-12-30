-- Contato_Cliente (28/12): a mordida, a garra, a pinca, o ferrao e a cauda encostam de verdade em quem levam. So imagem, so nesta tela e so de perto: alcance, dano e tempos sao do servidor e nao mudam.
-- Como: quando um golpe comeca, escolhe quem esta na frente dele e, ate o instante do golpe, vira os ossos do pescoco (ou do braco, ou da cauda) para a ponta chegar no corpo da pessoa; se faltar, o tronco avanca um pouco. Depois volta sozinho.
local Run, CS, RS, Players, UIS = game:GetService("RunService"), game:GetService("CollectionService"), game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("UserInputService")
local D = require(RS:WaitForChild("Contato_Dados")); local LONGE = UIS.TouchEnabled and not UIS.MouseEnabled and 70 or 130
local V = Vector3.new; local XZ = V(1, 0, 1); local vivos, golpes, toque = {}, {}, {}; local tronco = setmetatable({}, { __mode = "k" })
local function solto(b, raiz) if b == raiz or b:IsA("BasePart") then return b.CFrame end; return solto(b.Parent, raiz) * b.CFrame end
local function mundo(b) return b:IsA("Bone") and b.TransformedWorldCFrame or b.CFrame end
local function suave(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end

-- ------------------------------------------------------------------ montar
local function armaDe(s, nome)
	local a = s.armas[nome]; if a ~= nil then return a end; local A = s.C.armas[nome]; local m, r = s.m, s.r; local K = m:GetScale(); s.armas[nome] = false; local z = { cad = {}, corpo = {}, pts = {}, K = K, avanca = A.avanca * K, lim = math.rad(A.lim), giro = A.giro and m:FindFirstChild(A.giro, true), giroMax = A.giroMax or math.pi, est = A.est or 0.16 }
	for i, n in ipairs(A.cad) do local b = m:FindFirstChild(n, true); if not b or i > 1 and b.Parent ~= z.cad[i - 1] then return false end; z.cad[i] = b end; for _, n in ipairs(A.corpo or {}) do local b = m:FindFirstChild(n, true); if not b then return false end; table.insert(z.corpo, b) end
	local function pt(x) local b = m:FindFirstChild(x[1], true); return b and { b, x[2] and solto(b, r):PointToObjectSpace(r.CFrame * (x[2] * K)) or V() } end; for i, x in ipairs(A.pts) do z.pts[i] = pt(x); if not z.pts[i] then return false end end; if A.outros then z.outros = {}; for i, x in ipairs(A.outros) do z.outros[i] = pt(x) end end
	local L = 0; for i = 2, #z.cad do L += z.cad[i].CFrame.Position.Magnitude end; z.compr = L; s.armas[nome] = z; return z
end
local function ponta(z) local p = V(); for _, x in ipairs(z.pts) do p += x[1].TransformedWorldCFrame * x[2] end; return p / #z.pts end

-- ------------------------------------------------------------------ quem leva
local function noCorpo(a, p)                                              -- o ponto do corpo de 'a' mais perto de p
	local h = a:FindFirstChildOfClass("Humanoid"); if h then local r = a:FindFirstChild("HumanoidRootPart"); if not r then return nil end; local q = r.CFrame:PointToObjectSpace(p); return r.CFrame * V(math.clamp(q.X, -0.75, 0.75), math.clamp(q.Y, -1.6, 1.3), math.clamp(q.Z, -0.35, 0.35)) end
	if a:GetAttribute("Especie") == "LoboAncestral" then local e = tronco[a]; if not e then e = {}; for i, n in ipairs({ "Pelve", "Peito", "Pescoco1" }) do e[i] = a:FindFirstChild(n, true) end; tronco[a] = e end      -- o Lobo nao tem caixas: vale o tronco (anca, peito, pescoco)
		if e[1] and e[2] and e[3] then local mq, mm; for i = 1, 2 do local u, v = e[i].TransformedWorldCFrame.Position, e[i + 1].TransformedWorldCFrame.Position; local w = v - u; local c = u + w * math.clamp((p - u):Dot(w) / math.max(w:Dot(w), 0.01), 0, 1); local d = (p - c).Magnitude; if not mm or d < mm then mq, mm = c, d end end; local R = 1.05 * a:GetScale(); return mm > R and mq + (p - mq) * (R / mm) or p end end
	local mel, md; for _, x in ipairs(a:GetChildren()) do if x:IsA("BasePart") and x.Name:find("^Corpo%d") then local q, t = x.CFrame:PointToObjectSpace(p), x.Size * 0.42; local w = x.CFrame * V(math.clamp(q.X, -t.X, t.X), math.clamp(q.Y, -t.Y, t.Y), math.clamp(q.Z, -t.Z, t.Z)); local d = (w - p).Magnitude; if not md or d < md then mel, md = w, d end end end
	if mel then return mel end; local cf, t = a:GetBoundingBox(); t *= 0.33; local q = cf:PointToObjectSpace(p); return cf * V(math.clamp(q.X, -t.X, t.X), math.clamp(q.Y, -t.Y, t.Y), math.clamp(q.Z, -t.Z, t.Z))
end
local function raizDe(a) return a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart end
local function escolher(s, g)
	local cf, K = s.r.CFrame, s.m:GetScale(); local f = cf.LookVector * XZ; f = f.Magnitude > 0.1 and f.Unit or V(0, 0, -1); local dono = s.m:GetAttribute("DonoUserId"); local mel, md; local alc = g.alc * K + 3.5
	local function ver(a) local r = raizDe(a); if not r then return end; local p = noCorpo(a, cf.Position + f * g.alc * 0.6 * K + V(0, 3 * K, 0)); if not p then return end; local v = (p - cf.Position) * XZ; local d = v.Magnitude; if d > alc or math.abs(p.Y - cf.Position.Y) > 14 * K + 4 then return end; local c = d > 1 and v.Unit:Dot(f) or 1; if not g.volta and c < 0.3 then return end; local n = d + (g.volta and 0 or (1 - c) * 14 * K); if not md or n < md then mel, md = a, n end end
	for _, q in ipairs(Players:GetPlayers()) do local c = q.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); if h and h.Health > 0 and not h.Sit and q.UserId ~= dono then ver(c) end end
	for _, tag in ipairs({ "ArmasCriatura", "FaunaAnimal" }) do for _, a in ipairs(CS:GetTagged(tag)) do if a ~= s.m and a:IsDescendantOf(workspace) and a:IsA("Model") and (a:GetAttribute("Vida") or 1) > 0 and (dono == 0 or dono == nil or a:GetAttribute("DonoUserId") ~= dono) and a.PrimaryPart and (a.PrimaryPart.Position - cf.Position).Magnitude < alc + 26 then ver(a) end end end
	return mel
end

-- ------------------------------------------------------------------ virar os ossos
local function por(b, T, novo) b.Transform = novo; toque[b] = { base = T, pus = b.Transform } end
local function base(b) local x = toque[b]; local T = b.Transform; if x and T == x.pus then return x.base end; return T end      -- pose da animacao: quando ela nao atualiza, a correcao nao se soma
local function guiar(z, alvo, w)                                           -- leva a ponta ate 'alvo' (w = quanto)
	local n = #z.cad; local ult = z.cad[n]; for _, b in ipairs(z.corpo) do local x = toque[b]; if x and b.Transform == x.pus then b.Transform = x.base end end; for _, b in ipairs(z.cad) do local x = toque[b]; if x and b.Transform == x.pus then b.Transform = x.base end end
	local gi = z.giro; if gi then local x = toque[gi]; if x and gi.Transform == x.pus then gi.Transform = x.base end end
	local antes = ponta(z); local era = antes
	if gi then local T = gi.Transform; local M = mundo(gi.Parent) * gi.CFrame; local c = (M * T).Position; local a, b = (antes - c) * XZ, (alvo - c) * XZ      -- golpe que varre em volta: o corpo gira ate a cauda ficar do lado de quem leva
		if a.Magnitude > 0.5 and b.Magnitude > 0.5 then local g = math.atan2(a.Z, a.X) - math.atan2(b.Z, b.X); g = math.clamp((g + math.pi) % (2 * math.pi) - math.pi, -z.giroMax, z.giroMax); por(gi, T, M:Inverse() * (CFrame.new(c) * CFrame.Angles(0, g * w, 0) * CFrame.new(-c) * (M * T))); antes = ponta(z) end end
	local rel = ult.TransformedWorldCFrame:PointToObjectSpace(antes); local W, L0 = {}, {}; for i, b in ipairs(z.cad) do W[i] = b.TransformedWorldCFrame; L0[i] = W[i] end; local meta = antes + (alvo - antes) * w; local ang = {}
	local function resolver() for _ = 1, 4 do for i = n, 1, -1 do local e = W[n] * rel; local p = W[i].Position; local a, b = e - p, meta - p; if a.Magnitude > 0.05 and b.Magnitude > 0.05 then a, b = a.Unit, b.Unit; local ex = a:Cross(b); if ex.Magnitude > 1e-4 then local g = math.min(math.acos(math.clamp(a:Dot(b), -1, 1)) * 0.7, math.max(0, z.lim - (ang[i] or 0))); if g > 1e-3 then ang[i] = (ang[i] or 0) + g; local R = CFrame.new(p) * CFrame.fromAxisAngle(ex.Unit, g) * CFrame.new(-p); for k = i, n do W[k] = R * W[k] end end end end end; if (W[n] * rel - meta).Magnitude < 0.05 then break end end end
	resolver(); local falta = meta - W[n] * rel; local anda = V()
	if #z.corpo > 0 and falta.Magnitude > 0.1 then anda = falta.Magnitude > z.avanca and falta.Unit * z.avanca or falta; anda = V(anda.X, math.max(anda.Y, -0.45 * z.avanca), anda.Z); for k = 1, n do W[k] = W[k] + anda end; resolver(); falta = meta - W[n] * rel end
	local estica = z.est * z.compr; if falta.Magnitude > 0.05 then local e = falta.Magnitude > estica and falta.Unit * estica or falta; for k = 2, n do W[k] = W[k] + e * ((k - 1) / (n - 1)) end; falta -= e end
	if anda.Magnitude > 0.01 then local q = anda / #z.corpo; for _, b in ipairs(z.corpo) do local T = b.Transform; local M = mundo(b.Parent) * b.CFrame; por(b, base(b), M:Inverse() * (CFrame.new(q) * (M * T))) end end
	local pai = mundo(z.cad[1].Parent); for i, b in ipairs(z.cad) do local T = b.Transform; por(b, T, (pai * b.CFrame):Inverse() * W[i]); pai = W[i] end
	return (alvo - era).Magnitude, (alvo - W[n] * rel).Magnitude
end

-- ------------------------------------------------------------------ os golpes em andamento
local function comecar(s, f, L)
	if (s.r.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > LONGE or (s.m:GetAttribute("Corpo") == "Filhote" or s.m:GetAttribute("Idade") == "Filhote") then return end; if type(L[1]) ~= "table" then L = { L } end
	for i, x in ipairs(L) do table.insert(golpes, { s = s, f = f, t = x[1], arma = x[2], alc = x[3], volta = x.volta, de = i > 1 and L[i - 1][1] ~= x[1] and L[i - 1][1] + 0.12 or 0 }) end
end
local function noTempo(g)                                                 -- quanto da correcao vale agora
	local p = g.f.TimePosition; local vel = math.max(0.3, math.abs(g.f.Speed)); local sobe = math.clamp(g.t - g.de, 0.05, 0.3); return suave((p - (g.t - sobe)) / sobe) * (1 - suave((p - g.t - 0.09 * vel) / (0.26 * vel))), p > g.t + 0.36 * vel
end
local function passo()
	if #golpes == 0 and not next(vivos) then return end; local mede = workspace:GetAttribute("MedeContato"); local usados = {}
	for i = #golpes, 1, -1 do
		local g = golpes[i]; local s = g.s; if not s.r.Parent or not s.m:IsDescendantOf(workspace) then table.remove(golpes, i) continue end; if not g.f.IsPlaying then g.para = g.para or os.clock() end
		local w, fim = noTempo(g); if fim or g.para and os.clock() - g.para > 0.12 then table.remove(golpes, i) continue end; if g.para then w *= 1 - (os.clock() - g.para) / 0.12 end; if w < 0.02 then continue end
		local z = armaDe(s, g.arma); if not z then table.remove(golpes, i) continue end; if not g.alvo then if g.semAlvo then continue end; g.alvo = escolher(s, g); if not g.alvo then g.semAlvo = true continue end; g.vale = 1 end; if not g.alvo.Parent then table.remove(golpes, i) continue end
		if usados[z.cad[1]] then continue end; usados[z.cad[1]] = true; local q = noCorpo(g.alvo, ponta(z)); if not q then continue end; local d = ((q - s.r.Position) * XZ).Magnitude; local quer = d < g.alc * z.K + 5 and (not s.C.max or (q - ponta(z)).Magnitude < s.C.max * z.K) and 1 or 0; if s.C.max and not g.mediu then g.mediu = true; g.vale = quer end; g.vale += (quer - g.vale) * 0.35      -- quem saiu do alcance (dash) escapa tambem na imagem
		if g.lado then q = g.lado end; local a, b = guiar(z, q, w * g.vale); if mede and g.f.TimePosition >= g.t - 0.02 and not g.medi then g.medi = true; s.m:SetAttribute("ContatoErro", ("%s antes %.1f depois %.1f"):format(g.arma, a, b)) end
	end
	for m, s in pairs(vivos) do                                           -- quem esta preso nas pincas: as duas ficam encostadas, uma de cada lado
		local C = s.C.segura; if C and m:GetAttribute("Segurando") and s.r.Parent then s.wS = math.min(1, (s.wS or 0) + 0.12) elseif s.wS then s.wS -= 0.1; if s.wS <= 0 then s.wS = nil; s.preso = nil end end
		if s.wS and (s.r.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < LONGE then
			if not s.preso or not s.preso.Parent then local mel, md; for _, q in ipairs(Players:GetPlayers()) do local c = q.Character; if c and c:GetAttribute("PresoNaPinca") then local d = (c:GetPivot().Position - s.r.Position).Magnitude; if d < 30 * m:GetScale() + 4 and (not md or d < md) then mel, md = c, d end end end; for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a ~= m and a:GetAttribute("PresoNaPinca") and a:IsDescendantOf(workspace) then local d = (a:GetPivot().Position - s.r.Position).Magnitude; if d < 44 * m:GetScale() + 6 and (not md or d < md) then mel, md = a, d end end end; s.preso = mel end
			if s.preso then for _, n in ipairs(C) do local z = armaDe(s, n); if z and not usados[z.cad[1]] then local pt = ponta(z); local lt = s.r.CFrame.RightVector; local c = raizDe(s.preso).Position; local lado = (z.cad[1].TransformedWorldCFrame.Position - s.r.Position):Dot(lt) > 0 and 1 or -1; local q = noCorpo(s.preso, V(c.X, c.Y + 0.3, c.Z) + lt * lado * 8 * z.K); if q then local a, b = guiar(z, q, s.wS); if mede and s.wS >= 1 then m:SetAttribute("ContatoErro", ("preso %s antes %.1f depois %.1f"):format(n, a, b)) end end end end end
		end
	end
end
Run.PreSimulation:Connect(passo)

-- ------------------------------------------------------------------ ligar os animais
local function ligar(m, C, nomeDe)
	if vivos[m] then return end; local r = m.PrimaryPart or m:WaitForChild("RootPart", 10); if not r or not m.Parent then return end; local s = { m = m, r = r, C = C, armas = {} }; vivos[m] = s; local K = m:GetScale()
	local function ouvir(an) an.AnimationPlayed:Connect(function(f) local n = nomeDe(f); local L = n and C.clipes[n]; if L then if m:GetScale() ~= K then K = m:GetScale(); s.armas = {} end; comecar(s, f, L) end end) end
	for _, x in ipairs(m:GetDescendants()) do if x:IsA("Animator") then ouvir(x) end end; m.DescendantAdded:Connect(function(x) if x:IsA("Animator") then ouvir(x) end end)
end
for ID, C in pairs(D) do if C.dragao or C.lobo then continue end; task.spawn(function()
	local nomes = {}; local c = RS:WaitForChild(ID .. "_Clipes", 60); if not c then return end; for n, t in pairs(require(c)) do if t.id ~= "" then nomes[t.id:match("%d+")] = n end end; local function nomeDe(f) return nomes[((f.Animation and f.Animation.AnimationId) or ""):match("%d+") or ""] end
	local tag = ID .. "Selvagem"; for _, m in ipairs(CS:GetTagged(tag)) do task.spawn(ligar, m, C, nomeDe) end; CS:GetInstanceAddedSignal(tag):Connect(function(m) ligar(m, C, nomeDe) end); CS:GetInstanceRemovedSignal(tag):Connect(function(m) vivos[m] = nil end)
end) end
task.spawn(function()                                                    -- Lobo Ancestral: clipes publicados do kit dele (29/12)
	local P = RS:WaitForChild("LoboAncestral", 60); local pub = P and P:WaitForChild("ClipesPublicadosLobo", 20); if not pub then return end; local nomes = {}; for n, i in pairs(require(pub)) do nomes[tostring(i)] = n end
	local function ver(m) if m:GetAttribute("Especie") == "LoboAncestral" and m:IsDescendantOf(workspace) then
		m.DescendantAdded:Connect(function(x) local s = vivos[m]; if s and x.Name == "RootPart" then s.r = x; s.armas = {}; tronco[m] = nil end end)      -- de longe o modelo chega sem corpo; ele vem e vai com a distancia
		while m:IsDescendantOf(workspace) and not m.PrimaryPart do task.wait(0.5) end; ligar(m, D.LoboAncestral, function(f) return nomes[((f.Animation and f.Animation.AnimationId) or ""):match("%d+") or ""] end) end end
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do task.spawn(ver, m) end; CS:GetInstanceAddedSignal("ArmasCriatura"):Connect(ver); CS:GetInstanceRemovedSignal("ArmasCriatura"):Connect(function(m) if m:GetAttribute("Especie") == "LoboAncestral" then vivos[m] = nil end end)
end)
local nomesD = {}
local function dragao(m)                                                 -- os dragoes tocam Animations da pasta da forma
	task.spawn(function() local fr; for _ = 1, 20 do fr = m:GetAttribute("FormaRegional"); if fr or not m.Parent then break end; if m:GetAttribute("Especie") then return end; task.wait(0.25) end; local C = fr and (D[fr] or fr == "Montanhas" and D.Silverwing); if not C or not C.dragao then return end
		ligar(m, C, function(f) local id = ((f.Animation and f.Animation.AnimationId) or ""):match("%d+") or ""; if nomesD[id] == nil then local q = fr == "Montanhas" and "Silverwing" or fr; nomesD[id] = false; local p = RS:FindFirstChild("Animacoes_" .. q); for _, x in ipairs(p and p:GetChildren() or {}) do if x:IsA("Animation") and x.AnimationId:match("%d+") == id then local n = x.Name:sub(#q + 2); if C.clipes[n] then nomesD[id] = n break end end end end; return nomesD[id] end) end)
end
for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do dragao(m) end; CS:GetInstanceAddedSignal("ArmasCriatura"):Connect(dragao); CS:GetInstanceRemovedSignal("ArmasCriatura"):Connect(function(m) if m:GetAttribute("FormaRegional") then vivos[m] = nil end end)
task.spawn(function() while true do task.wait(15); for b in pairs(toque) do if not b:IsDescendantOf(workspace) then toque[b] = nil end end end end)
