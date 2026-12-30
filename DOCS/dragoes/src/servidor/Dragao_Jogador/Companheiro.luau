-- Companheiro (26/12): o dragao do jogador fora da montaria. Segue o dono, defende (regra 19), descansa, recebe carinho e cresce.
-- O corpo usa o mesmo Locomotor/EstadosDragao da montaria (IA_Dragao.Compartilhado); os golpes sao os do Dragoes_Combate.
local SSS, RS, SS, CS = game:GetService("ServerScriptService"), game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("CollectionService")
local Locomotor = require(SSS:WaitForChild("IA_Dragao"):WaitForChild("Locomotor")); local comum = require(SSS.IA_Dragao:WaitForChild("Compartilhado"))
local CfgIA = require(SSS.IA_Dragao:WaitForChild("Config")); local Estados = require(RS:WaitForChild("Comportamento_Dragoes"):WaitForChild("EstadosDragao"))
local A = require(SSS:WaitForChild("Dragoes_Combate"):WaitForChild("Alvos"))
local Terr = require(SSS.IA_Dragao:WaitForChild("Territorio"))
local Voo = require(script.Parent:WaitForChild("VooFilhote"))      -- 26/12: filhote segue o dono voando
local V = Vector3.new; local PLANO = V(1, 0, 1)
local function plano(v) return v * PLANO end
local function yawDe(v) return math.atan2(v.X, v.Z) end
local C = {}; C.__index = C

-- agua e corpos vivos a frente: nao entra (nada entra em nada)
local function evita(self)
	local agua = RaycastParams.new(); agua.FilterType = Enum.RaycastFilterType.Include; agua.FilterDescendantsInstances = { workspace.Terrain }
	return function(L, p, dir, g)
		local q = p + dir * (L.apoioC * 1.6 + 4 * L.k); local h = workspace:Raycast(V(q.X, math.max(p.Y, g) + 12, q.Z), V(0, -60, 0), agua)
		if h and h.Material == Enum.Material.Water then return "agua" end
		local r0 = (self.m:GetAttribute("CorpoRaio") or 8) * 0.8
		local function bate(m)
			if m == self.m or m == self.alvo then return false end
			local r = A.raiz(m); if not r then return false end
			local d = plano(r.Position - q); return d.Magnitude < r0 + A.corpo(m) + 1.5 and math.abs(r.Position.Y - p.Y) < 24 and plano(r.Position - p):Dot(dir) > 0
		end
		for _, pl in ipairs(game.Players:GetPlayers()) do if pl.Character and self.m:GetAttribute("Cavaleiro") ~= pl.UserId and bate(pl.Character) then return "corpo" end end
		for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m:IsDescendantOf(workspace) and bate(m) then return "corpo" end end
		return nil
	end
end

function C.novo(m, plr, est, S, altura)                                       -- m ja no Workspace, com os pes no chao
	local self = setmetatable({ m = m, plr = plr, est = est, ligado = true, ultAtaque = 0, falhas = 0 }, C)
	local F = CfgIA.formas and CfgIA.formas[m:GetAttribute("FormaRegional") or ""]      -- 28/12: velocidades da Wyvern
	self.cfg = setmetatable({ distPreferirVoo = est.voa and 110 or math.huge }, { __index = F and setmetatable(F, { __index = CfgIA }) or CfgIA })
	self.E = Estados.novo(m); comum.estados[m] = self.E
	self.L = Locomotor.novo(m, self.E, self.cfg); comum.locos[m] = self.L
	self.L.evita = evita(self); self.S = S; if altura then self.L.alturaPivo = altura end      -- altura medida nos pes, nao no que estiver embaixo ao nascer
	self.E:Mudar("Idle")
	task.spawn(function() self:rodar() end)
	return self
end
function C:parar() self.ligado = false; self.quebra = true end
function C:raizDono() local c = self.plr.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); return h and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") or nil, h end
function C:livre() local m = self.m; return self.ligado and m.Parent ~= nil and not m:GetAttribute("Controlador") and not m:GetAttribute("Incapacitado") end
function C:vivo(seg) local fim = seg and os.clock() + seg; return function() return self:livre() and not self.quebra and (not fim or os.clock() < fim) end end

function C:por(pos, olhar)                                             -- poe os pes em 'pos' olhando para 'olhar'
	local L = self.L; local d = plano(olhar); if d.Magnitude > 0.05 then L.psi = yawDe(d) - yawDe(L.f0) end
	L.noAr, L.alturaVoo, L.pitch, L.roll = false, 0, 0, 0; self.m:SetAttribute("NoAr", nil); L:_filtro()
	local p = V(pos.X, pos.Y + L.alturaPivo, pos.Z); local y = L:_assentar(p, L:frente(), 1); L:_aplicar(V(p.X, y or p.Y, p.Z)); L:soltar(); self.E:Mudar("Idle")
end
-- lugar livre e plano perto do dono (atras e dos lados primeiro); nil = nao cabe aqui
function C.lugar(hrp, k, ignora)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = ignora
	local tr = -hrp.CFrame.LookVector * PLANO; tr = tr.Magnitude > 0.05 and tr.Unit or Vector3.zAxis; local melhor, nota
	for _, raio in ipairs({ 9 + 24 * k, 14 + 34 * k, 22 + 46 * k }) do
		for i = 0, 11 do
			local a = (i % 2 == 0 and 1 or -1) * math.ceil(i / 2) * math.pi / 6; local q = hrp.Position + CFrame.Angles(0, a, 0):VectorToWorldSpace(tr) * raio
			local h = workspace:Raycast(q + V(0, 12 + 10 * k, 0), V(0, -40 - 20 * k, 0), rp)
			if h and h.Material ~= Enum.Material.Water and h.Normal.Y > 0.75 then
				local mn, mx, ok = h.Position.Y, h.Position.Y, true; local alto = h.Position + V(0, 3 + 7 * k, 0)
				for j = 0, 7 do
					local w = CFrame.Angles(0, j * math.pi / 4, 0):VectorToWorldSpace(Vector3.zAxis)
					local g = workspace:Raycast(alto + w * (2 + 13 * k) + V(0, 4, 0), V(0, -14 - 16 * k, 0), rp)
					if not g or g.Material == Enum.Material.Water or workspace:Raycast(alto, w * (3 + 16 * k), rp) then ok = false; break end
					mn, mx = math.min(mn, g.Position.Y), math.max(mx, g.Position.Y)
				end
				if ok and workspace:Raycast(alto, V(0, 4 + 12 * k, 0), rp) then ok = false end
				if ok then local n = (mx - mn) + math.abs(a) * 0.8 + raio * 0.05; if not nota or n < nota then melhor, nota = h.Position, n end end
			end
		end
		if melhor then return melhor end
	end
	return nil
end
function C:juntoDoDono()
	local hrp = self:raizDono(); if not hrp then return false end
	local q = C.lugar(hrp, self.S, A.corpos(self.m, true))
	if not q then                                                          -- filhote voador: sem chao livre, aparece no ar, acima do ombro
		if not self.est.sempreVoa or workspace:Raycast(hrp.Position, V(0, 9 + 6 * self.S, 0), self.L.params) then return false end
		self.L:clipe("Pairar", true, 1.5, 0.1); self.L.noAr = true; self.m:SetAttribute("NoAr", true); self.L:_aplicar(hrp.Position + V(0, 6 + 4 * self.S, 0)); self.vooV = nil; self.falhas = 0; return true
	end
	self.vooV, self.vooLado = nil, nil; self:por(q, hrp.Position - q); self.falhas = 0; self.travado = nil; return true
end
-- cresce sem trocar de corpo (so tranquilo): ajusta as medidas no lugar
function C:tamanho(S)
	local m, L = self.m, self.L; if not self:livre() or L.noAr and not self.est.sempreVoa or m:GetAttribute("EmAtaque") or self.alvo or self.E.postura ~= "pe" then return false end
	local r = S / self.S; if math.abs(r - 1) < 0.002 then return true end
	local p = L:pos(); local g = p.Y - L.alturaPivo
	m:ScaleTo((m:GetAttribute("EscalaBase") or 17.5) * S); self.S = S; L.k = S
	for _, c in ipairs({ "alturaPivo", "distBoca", "apoioC", "apoioL", "apoioOff" }) do L[c] *= r end
	C.medidas(m, self.est, S); L:_aplicar(V(p.X, g + L.alturaPivo, p.Z)); return true
end
function C.medidas(m, est, S)
	m:SetAttribute("Escala", S); m:SetAttribute("CorpoRaio", math.max(1.5, (m:GetAttribute("Raio0") or 8) * S)); m:SetAttribute("CorpoAltura", (m:GetAttribute("Altura0") or 6) * S)
	m:SetAttribute("RitmoAndarBase", (m:GetAttribute("RitmoAndar0") or 4.8) * S); m:SetAttribute("RitmoCorrerBase", (m:GetAttribute("RitmoCorrer0") or 18.94) * S)
	m:SetAttribute("VelCorrer", est.vel * (m:GetAttribute("Corre0") or 1)); m:SetAttribute("VelAndar", math.max(5, 10 * S)); m:SetAttribute("VelAndarIA", math.max(4.5, (m:GetAttribute("RitmoAndar0") or 4.8) * S))
	m:SetAttribute("AssentoAcima", (m:GetAttribute("Assento0") or 2.7) * S); if m:GetAttribute("AssentoFrente0") then m:SetAttribute("AssentoFrente", m:GetAttribute("AssentoFrente0") * S) end
end

-- ---------------------------------------------------------------- defesa
function C:defender(alvo)
	if not self.est.luta or not alvo or alvo == self.m or not self:livre() or os.clock() < (self.ignoraAte or 0) or not A.pode(self.m, alvo) then return false end
	if self.alvo and A.pode(self.m, self.alvo) and self.alvo ~= alvo and os.clock() - (self.alvoEm or 0) < 4 then return true end      -- nao fica trocando de alvo
	if self.alvo ~= alvo then self.quebra = true end
	self.alvo, self.alvoEm, self.descansa = alvo, os.clock(), false; self.m:SetAttribute("Defendendo", true); return true
end
function C:esquecer(seg) self.alvo = nil; self.m:SetAttribute("Defendendo", nil); if seg then self.ignoraAte = os.clock() + seg end; self.quebra = true end
function C:lutar()
	local m, L, alvo = self.m, self.L, self.alvo; local hrp = self:raizDono(); local r = A.raiz(alvo)
	if not (hrp and r and A.pode(m, alvo)) or (r.Position - hrp.Position).Magnitude > 170 or (L:pos() - hrp.Position).Magnitude > 230 or os.clock() - self.alvoEm > 45 then self:esquecer(); return end
	if m:GetAttribute("EmAtaque") then task.wait(0.1); return end
	if self.E.postura ~= "pe" then self:levantar("AlertaNinho"); task.wait(0.15); return end
	local d = plano(r.Position - L:pos()); local alcance = self.S >= 0.9 and 140 or L.distBoca + 7 * self.S + 4 + A.corpo(alvo)
	if L.noAr then L:pousar(self:vivo(), true); return end
	if d.Magnitude > alcance then L:passoChao(r.Position, true, self:vivo(0.5), alcance * 0.85); return end
	local ang = d.Magnitude > 1 and math.acos(math.clamp(L:frente():Dot(d.Unit), -1, 1)) or 0
	if ang > math.rad(50) then L:virarPara(r.Position, self:vivo(1.1)) end
	if os.clock() - self.ultAtaque > 2.3 and not self.quebra then
		self.ultAtaque = os.clock(); L:soltar(); Terr.Eventos.AtaqueSolicitado:Fire(m, alvo); task.wait(0.3)
		if not m:GetAttribute("EmAtaque") then self.ultAtaque -= 1.6; if d.Magnitude > 30 * self.S then L:passoChao(r.Position, true, self:vivo(0.8), L.distBoca + 4) end end
	else if self.E.estado ~= "Alerta" and L.atual ~= nil then L:soltar(); self.E:Mudar("Idle") end; task.wait(0.1) end
end

-- ---------------------------------------------------------------- pedidos do dono
function C:descansar() if not self:livre() or self.L.noAr and not self.est.sempreVoa then return end; self.descansa = not self.descansa; self:esquecer(8); if not self.descansa then self:levantar() end end
-- levanta uma vez so: pedir de novo a cada passo reiniciava o clipe e ele nunca ficava de pe (26/12)
function C:levantar(como) if self.E.postura == "pe" then return true end; if os.clock() > (self.levantaAte or 0) then self.levantaAte = os.clock() + 9; self.L:soltar(); self.E:Mudar(como or "Idle") end; return false end
function C:carinho()
	local hrp = self:raizDono(); if not (hrp and self:livre()) or self.L.noAr and not self.est.sempreVoa or self.alvo or self.E.postura ~= "pe" or plano(hrp.Position - self.L:pos()).Magnitude > 16 + 26 * self.S then return false end
	self.quebra = true; self.afagoAte = os.clock() + 7; return true
end

-- nascimento: deitado na casca, acorda, olha para o dono, solta o primeiro rugido (com um sopro pequeno do elemento) e levanta voo
local SOPRO = {
	Montanhas = { cor = Color3.fromRGB(255, 150, 50), tex = "rbxassetid://81072138040568", grade = true, luz = 1 },
	Glacial = { cor = Color3.fromRGB(196, 236, 255), tex = "rbxassetid://105424368956403", luz = 0.5 },
	Sombrio = { cor = Color3.fromRGB(150, 84, 230), tex = "rbxassetid://105424368956403", luz = 0.35 },
	Wyvern = { cor = Color3.fromRGB(226, 244, 240), tex = "rbxassetid://105424368956403", luz = 0.2 },
}
local function soprinho(m, forma, S)
	local K = SOPRO[forma]; local b = K and m:FindFirstChild("mouth_upper_tip", true); if not (b and b:IsA("Bone")) then return end
	local e = Instance.new("ParticleEmitter"); e.Name = "PrimeiroSopro"; e.Texture = K.tex; e.Color = ColorSequence.new(K.cor); e.LightEmission = K.luz; e.LightInfluence = 1 - K.luz; e.Rate = 34; e.Lifetime = NumberRange.new(0.4, 0.75); e.Speed = NumberRange.new(5 * S, 14 * S); e.SpreadAngle = Vector2.new(180, 180); e.Acceleration = V(0, 5, 0)
	if K.grade then e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8; e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot end; e.Rotation = NumberRange.new(0, 360)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2 * S), NumberSequenceKeypoint.new(0.5, 6.5 * S), NumberSequenceKeypoint.new(1, 9 * S) }); e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.5, 0.4), NumberSequenceKeypoint.new(1, 1) }); e.Parent = b
	task.delay(0.55, function() e.Enabled = false end); task.delay(2, function() e:Destroy() end)
end
function C:nascer(forma)
	local m, L = self.m, self.L; self.nascendo = true; self.E:Mudar("Descanso")
	task.spawn(function()
		local ok, er = pcall(function()
			local function ate(seg) local f = os.clock() + seg; while os.clock() < f do if not self:livre() then return false end; local h = self:raizDono(); if h then m:SetAttribute("AlvoOlhar", h.Position + V(0, 1.6, 0)) end; task.wait(0.05) end; return true end
			local function clipe(nome, ritmo, parte) local t = L:clipe(nome, false, ritmo, 0.35); local lim = os.clock() + 3; while t.Length <= 0 and os.clock() < lim do task.wait() end; return ate(math.max(0.4, t.Length / ritmo * parte)), t end
			if not ate(1.9) or not clipe("Acordar", 1.5, 0.92) then return end
			local h = self:raizDono(); if h then L:virarPara(h.Position, self:vivo(1.2)) end
			local t = L:clipe("Rugido_Territorial", false, 1.7, 0.3); local lim = os.clock() + 3; while t.Length <= 0 and os.clock() < lim do task.wait() end; local d = t.Length / 1.7
			if not ate(d * 0.36) then return end; soprinho(m, forma, self.S); ate(d * 0.5)
		end); if not ok then warn("[Companheiro] nascer: " .. tostring(er)) end
		m:SetAttribute("AlvoOlhar", nil); L:soltar(); self.nascendo = nil; self.vooT = nil
	end)
end

-- dono longe e ceu aberto: voa atras dele (o alvo anda junto) e pousa perto quando alcanca
function C:voarJunto(hrp, perto)
	local L = self.L; local function dist() return plano(hrp.Position - L:pos()).Magnitude end; local fim = os.clock() + 25
	local v = self:vivo(); if dist() > perto + 26 then L:perseguirAr(function() return hrp.Parent and hrp.Position end, function() return v() and hrp.Parent ~= nil and dist() > perto + 26 and dist() < 330 and os.clock() < fim end, perto) end
	if not v() then return true end; if not L.noAr then return dist() < perto + 40 end
	if hrp.Parent and dist() > 260 then return self:juntoDoDono() end
	local q = hrp.Parent and C.lugar(hrp, self.S, A.corpos(self.m, true)); if not q then q = L:pousoPlano(L:ultimoCeuLivre(hrp.Parent and hrp.Position or L:pos())) end
	L:voarAte(q, false, v, 10 * self.S + 5); L:soltar(); return L:pousar(function() return self:livre() end, true)
end

-- ---------------------------------------------------------------- vida do companheiro
function C:rodar()
	local m, L = self.m, self.L; local tFiltro, parado = 0, false
	while self.ligado and m.Parent do
		task.wait(0.05); self.quebra = false
		if not self.ligado or not m.Parent then break end
		if self.nascendo then parado = false; continue end
		if m:GetAttribute("Controlador") then self.montado = true; self.alvo = nil; self.descansa = false; m:SetAttribute("Defendendo", nil); task.wait(0.2); continue end
		if self.montado then self.montado = false; L.cfg = self.cfg; L.noAr = m:GetAttribute("NoAr") == true; L.atual = nil; parado = false; self.falhas = 0 end
		if m:GetAttribute("Incapacitado") then
			self.alvo = nil; m:SetAttribute("Defendendo", nil); if L.noAr then L:pousar(function() return self.ligado and m.Parent ~= nil end, true) end
			if self.E.estado ~= "Descanso" then L:soltar(); self.E:Mudar("Descanso") end; task.wait(0.3); continue
		end
		if os.clock() - tFiltro > 1 then tFiltro = os.clock(); L:_filtro() end
		local hrp, h = self:raizDono()
		if self.alvo then parado = false; self:lutar(); continue end
		if m:GetAttribute("EmAtaque") then task.wait(0.1); continue end
		if L.noAr and self.est.sempreVoa and (not hrp or self.afagoAte or self.descansa) then      -- carinho, descanso ou dono caido: pousa
			local ok = Voo.pousar(self, hrp, C.lugar); if ok then if self.afagoAte then self.afagoAte = os.clock() + 6 end elseif self:livre() then self.afagoAte = nil; self.descansa = false end; continue
		end
		if not hrp then if not parado then parado = true; L:soltar(); self.E:Mudar("Idle") end; task.wait(0.3); continue end
		if self.afagoAte then                                              -- carinho: vira para o dono e reconhece
			L:virarPara(hrp.Position, self:vivo(1.5)); if self:livre() and not self.alvo then L:soltar(); self.E:Mudar("InteracaoAmigavel"); local v = self:vivo(self.afagoAte - os.clock()); while v() do task.wait(0.1) end end
			self.afagoAte = nil; if self:livre() then self.E:Mudar("Idle") end; parado = true; continue
		end
		local v = hrp.Position - L:pos(); local d = plano(v).Magnitude; local perto = 7 + 25 * self.S; local folga = 4 + 9 * self.S
		if d > (self.est.voa and 260 or 100) or math.abs(v.Y) > 220 then                  -- longe demais (viagem, Refugio, caverna): aparece perto
			self.descansa = false; if not self:juntoDoDono() then task.wait(1.5) end; continue
		end
		if self.descansa then if d > 90 then self.descansa = false elseif self.E.estado ~= "Descanso" then self.levantaAte = nil; L:soltar(); self.E:Mudar("Descanso") end; parado = false; task.wait(0.3); continue end
		if not L.noAr and self.E.postura ~= "pe" then self:levantar(); parado = true; task.wait(0.15); continue end
		if self.est.sempreVoa and self.falhas < 6 and Voo.seguir(self, hrp) then parado = false; continue end
		if d > perto + folga or L.noAr then
			parado = false; local dest = hrp.Position - plano(v).Unit * perto
			if self.est.voa and (d > 110 or L.noAr) and L:ceuLivre() and L:ceuLivre(dest) then
				if not self:voarJunto(hrp, perto) and self:livre() and not self.quebra then self.falhas += 2 end
			else
				local corre = d > perto + folga + 12 or (h and h.MoveDirection.Magnitude > 0.1 and hrp.AssemblyLinearVelocity.Magnitude > 9)
				local ok, por = L:passoChao(dest, corre, self:vivo(0.6), 3 + 3 * self.S)
				if ok then self.falhas = 0
				elseif por == "corpo" then L:soltar(); self.E:Mudar("Idle"); task.wait(0.35); self.falhas += 0.3
				elseif por ~= "cancelado" then self.falhas += 1; L:contornar(dest, corre, self:vivo(1.4)) end
			end
			if self.falhas >= 6 then self.falhas = 3; if not self:juntoDoDono() then L:soltar(); self.E:Mudar("Idle"); task.wait(1.2) end end
		elseif not parado then parado = true; self.falhas = 0; L:soltar(); self.E:Mudar("Idle") else task.wait(0.15) end
	end
end
return C
