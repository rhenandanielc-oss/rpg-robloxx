-- Escorpiao_Mundo/Efeitos (27/12): o que os poderes do Escorpiao fazem em quem e atingido. So servidor; a tela so desenha pelos atributos daqui.
-- Peconha: +1 por ferroada (o Ferrao Perfurante poe 2), ate 4, 4 s; cada uma tira 1,5 de vida por s e 2% da velocidade. Nunca mata sozinha (para em 1 de vida).
-- Nuvem de Areia: raio 20, altura 50, 6 s; quem esta dentro erra 20% dos golpes contra o Escorpiao e anda 15% mais devagar. Queimadura leve: 3 s (pincas quentes de sol).
-- Atributos: Peconha (1..4), QueimaAreiaAte, NaNuvemAte (hora em que acaba). Etiquetas: EfeitoEscorpiao, NuvemDeAreia.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local SS = game:GetService("ServerStorage"); local Lighting = game:GetService("Lighting")
local C = require(script.Parent.Config); local V = Vector3.new; local M = {}; local F, Q, bichos, nuvens = {}, {}, {}, {}
local function agora() return workspace:GetServerTimeNow() end
local function vivo(a) local h = a:FindFirstChildOfClass("Humanoid"); if h then return h.Health > 0 end; return a.Parent ~= nil and not a:GetAttribute("Incapacitado") and a:GetAttribute("Estado") ~= "Morto" and (a:GetAttribute("Vida") or 1) > 0 end
local function armas(ch, tipo, valor, m) local p = Players:GetPlayerFromCharacter(ch); local g = p and SS:FindFirstChild("Golpe_Especial"); if g then pcall(g.Invoke, g, p, tipo, m or ch, valor) end end      -- "atordoa" (s), "veneno" (dano que nao e golpe)
local function ficha(ch) local h = ch:FindFirstChildOfClass("Humanoid"); if not h or h.Health <= 0 then return nil end; local f = F[ch]; if not f then f = { ch = ch, h = h, lento = {}, n = 0 }; F[ch] = f; CS:AddTag(ch, "EfeitoEscorpiao") end; return f end
local function passo(f)                                                  -- a velocidade do momento; so mexe na velocidade que ele mesmo pos
	local k = 1 - C.peconha.lento * f.n; for _, x in pairs(f.lento) do k = math.min(k, x[1]) end; local h = f.h
	if k >= 0.999 then if f.pus and math.abs(h.WalkSpeed - f.pus) < 0.02 then h.WalkSpeed = f.era or 16 end; f.pus = nil return end
	if f.pus and math.abs(h.WalkSpeed - f.pus) > 0.02 then if h.WalkSpeed < f.pus then f.pus = nil return end; f.era = nil end      -- outro efeito mais forte (gelo, pedra) esta mandando
	f.era = f.era or h.WalkSpeed; local v = f.era * k; if h.WalkSpeed ~= v then h.WalkSpeed = v end; f.pus = v
end
local function acabou(ch, f) F[ch] = nil; if ch.Parent then ch:SetAttribute("Peconha", nil); f.n = 0; f.lento = {}; CS:RemoveTag(ch, "EfeitoEscorpiao"); if f.h.Health > 0 then passo(f) end end end
function M.devagar(a, chave, k, seg)                                       -- k = fator (0,85 = 15% mais devagar)
	if a:FindFirstChildOfClass("Humanoid") then local f = ficha(a); if f then f.lento[chave] = { k, os.clock() + seg }; passo(f) end return end
	local ate = a:GetAttribute("LentidaoAte"); local tem = ate and ate > agora() and a:GetAttribute("LentidaoControle") or 0; if 1 - k >= tem then a:SetAttribute("LentidaoControle", 1 - k); a:SetAttribute("LentidaoAte", agora() + seg) end
end
function M.tonto(a, seg, m) M.devagar(a, "tonto", 0.12, seg); if a:FindFirstChildOfClass("Humanoid") then armas(a, "atordoa", seg, m) end end
function M.peconha(a, m, quantas)
	local T = C.peconha; if a:FindFirstChildOfClass("Humanoid") then local f = ficha(a); if not f or a:GetAttribute("Petrificado") then return end; f.n = math.min(T.max, f.n + (quantas or 1)); f.ate = os.clock() + T.dur; f.prox = f.prox or os.clock() + 1; a:SetAttribute("Peconha", f.n); passo(f) return end
	local b = bichos[a] or { n = 0, t = os.clock() + 2 }; b.n = math.min(T.max, b.n + (quantas or 1)); b.ate = os.clock() + T.dur; b.m = m; bichos[a] = b; M.devagar(a, "peconha", 1 - T.lento * b.n, T.dur); a:SetAttribute("Peconha", b.n); CS:AddTag(a, "EfeitoEscorpiao")
end
-- lugar quente e de dia: Deserto, Floresta, Planicies e Terras Corrompidas. O bioma e o do territorio de fauna mais perto
local marcos; local QUENTE = { Deserto_de_Cristal = true, Floresta_Blender = true, Planicies_Douradas = true, Terras_Corrompidas = true }
local function lerMarcos() marcos = {}; for _, n in ipairs({ "Floresta_Blender", "Montanhas_Altas", "Pantano_Nebuloso", "Planicies_Douradas", "Tundra_Congelada", "Deserto_de_Cristal", "Costas_Selvagens", "Terras_Corrompidas" }) do local b = workspace:FindFirstChild(n); local h = b and b:FindFirstChild("Habitats"); if h then for _, x in ipairs(h:GetDescendants()) do if x:IsA("BasePart") and x.Name:sub(1, 10) == "Territorio" then table.insert(marcos, { x.Position, QUENTE[n] == true }) end end end end end
local Hora = require(game:GetService("ReplicatedStorage"):WaitForChild("HoraDoMundo"))
function M.quente(p)
	local h = Hora(); if h < C.quente.de or h > C.quente.ate or p.Y > 700 then return false end; if not marcos then lerMarcos() end; local mel, md; for _, x in ipairs(marcos) do local d = ((x[1] - p) * V(1, 0, 1)).Magnitude; if not md or d < md then mel, md = x, d end end; return mel ~= nil and mel[2]
end
function M.queimar(a, dano, seg, de, contra)                                  -- dano por segundo; nao soma com outra igual
	local x = Q[a]; if x then x.n = seg; a:SetAttribute("QueimaAreiaAte", agora() + seg) return end; x = { n = seg }; Q[a] = x; a:SetAttribute("QueimaAreiaAte", agora() + seg); CS:AddTag(a, "EfeitoEscorpiao")
	task.spawn(function()
		while x.n > 0 do task.wait(1); x.n -= 1; if not a.Parent or not vivo(a) then break end; local h = a:FindFirstChildOfClass("Humanoid")
			if h then armas(a, "veneno", dano, de); h:TakeDamage(dano) else local f = a:FindFirstChild("ReceberDano"); if f then pcall(f.Invoke, f, dano * contra, "fogo", de) end end end
		Q[a] = nil; if a.Parent then a:SetAttribute("QueimaAreiaAte", nil) end
	end)
end
-- nuvem de areia: uma marca invisivel no chao (a tela desenha a poeira nela) e a conta de quem esta dentro
function M.nuvem(pos, m, pasta, k)
	local N = C.cava.nuvem; local p = Instance.new("Part"); p.Name = "NuvemDeAreia"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Transparency = 1; p.Size = V(1, 1, 1); p.CFrame = CFrame.new(pos); local r = N.raio * math.max(0.6, k)
	p:SetAttribute("Raio", r); p:SetAttribute("Alto", N.alto * math.max(0.6, k)); p:SetAttribute("Ate", agora() + N.dura); p:SetAttribute("Skin", m:GetAttribute("Skin")); p:SetAttribute("Dono", m:GetAttribute("DonoUserId")); CS:AddTag(p, "NuvemDeAreia"); p.Parent = pasta; table.insert(nuvens, { p = p, pos = pos, r = r, a = N.alto * k, ate = os.clock() + N.dura, m = m, dono = (m:GetAttribute("DonoUserId") or 0) ~= 0 and m:GetAttribute("DonoUserId") or nil }); game:GetService("Debris"):AddItem(p, N.dura + 3)
end
local function naNuvem(n, p) local d = p - n.pos; return d.Y > -8 and d.Y < n.a and (d * V(1, 0, 1)).Magnitude < n.r end
local function pega(n, a) local d = a:GetAttribute("DonoUserId"); if d == 0 then d = nil end; if n.dono then return d == nil or d ~= n.dono and workspace:GetAttribute("PvPAtivo") == true end; return d ~= nil or a:GetAttribute("Especie") ~= C.especie end      -- do jogador: nao pega os dele; do selvagem: nao pega outro escorpiao selvagem
task.spawn(function()
	while true do
		task.wait(0.1); local t = os.clock()
		for i = #nuvens, 1, -1 do local n = nuvens[i]; if t > n.ate or not n.m.Parent then table.remove(nuvens, i) elseif t > (n.prox or 0) then n.prox = t + 0.3; local lento = 1 - C.cava.nuvem.lento
			for _, q in ipairs(Players:GetPlayers()) do local ch = q.Character; local r = ch and ch:FindFirstChild("HumanoidRootPart"); if r and (not n.dono or q.UserId ~= n.dono and workspace:GetAttribute("PvPAtivo") == true) and naNuvem(n, r.Position) and vivo(ch) then ch:SetAttribute("NaNuvemAte", agora() + 0.6); if not ch:GetAttribute("Protegido") then M.devagar(ch, "nuvem", lento, 0.6) end end end
			for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a ~= n.m and a:IsDescendantOf(workspace) and pega(n, a) and naNuvem(n, a:GetPivot().Position) then a:SetAttribute("NaNuvemAte", agora() + 0.6); M.devagar(a, "nuvem", lento, 0.6) end end
		end end
		for ch, f in pairs(F) do
			if not ch.Parent or f.h.Health <= 0 then acabou(ch, f) continue end; local tem = false; for n, x in pairs(f.lento) do if t > x[2] then f.lento[n] = nil else tem = true end end
			if f.n > 0 then
				if t > f.ate then f.n = 0; f.prox = nil; ch:SetAttribute("Peconha", nil)
				elseif t >= f.prox then f.prox += 1; local d = math.min(f.n * C.peconha.dano, f.h.Health - 1); if d > 0 and not ch:GetAttribute("Petrificado") then armas(ch, "veneno", d); f.h:TakeDamage(d) end end
			end
			passo(f); if f.n == 0 and not tem and not Q[ch] then acabou(ch, f) end
		end
		for a, b in pairs(bichos) do
			if not a.Parent or t > b.ate or not vivo(a) then bichos[a] = nil; if a.Parent then a:SetAttribute("Peconha", nil) end
			elseif t >= b.t then b.t = t + 2; local v = a:GetAttribute("Vida") or 0; local d = math.min(b.n * C.peconha.dano * 2, v - 1); local fn = a:FindFirstChild("ReceberDano"); if d > 0.5 and fn then task.spawn(pcall, fn.Invoke, fn, d, "veneno", b.m) end end
		end
	end
end)
return M
