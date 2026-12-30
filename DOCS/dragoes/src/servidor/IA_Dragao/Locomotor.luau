-- PATCH_IA_CORRIDA_TAREFA: lacos conferem vivo() apos cada quadro
-- IA_Dragao/Locomotor — move o dragao (modelo ancorado, PivotTo) casando velocidade e giro com os clipes aprovados.
-- Chao: segue o terreno por raycast, inclina pela rampa, para diante de parede/rampa ingreme; caminho por
-- PathfindingService. Ar: Decolagem -> Voo/Voo_Rapido/Planeio/Subida/Descida/Curva_Aerea -> Pouso, altitude acima
-- do relevo da rota e desvio por spherecast; nunca voa onde nao ha ceu livre (cavernas).
-- Todas as funcoes de movimento recebem 'vivo' (function -> bool): quando a tarefa e cancelada, param na hora.
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local Alvos = require(game:GetService("ServerScriptService"):WaitForChild("Dragoes_Combate"):WaitForChild("Alvos"))
local L = {}
L.__index = L

local function yawDe(v) return math.atan2(v.X, v.Z) end
local function plano(v) return Vector3.new(v.X, 0, v.Z) end
local function difAng(a, b) local d = (b - a) % (2 * math.pi); if d > math.pi then d -= 2 * math.pi end; return d end

function L.novo(modelo, estados, cfg)
	local self = setmetatable({}, L)
	self.m, self.E, self.cfg = modelo, estados, cfg
	local root = modelo.PrimaryPart
	local cab = root:FindFirstChild("Cabeca", true); local quad = root:FindFirstChild("Quadril", true)
	local piv = modelo:GetPivot()
	self.f0 = plano(cab.WorldPosition - quad.WorldPosition).Unit
	self.R0 = piv.Rotation
	local k = modelo:GetAttribute("Escala") or 1; self.k = k                 -- 26/12: filhote e jovem usam as mesmas medidas, no tamanho deles
	self.psi, self.pitch = 0, 0
	self.params = RaycastParams.new(); self.params.FilterType = Enum.RaycastFilterType.Exclude
	self.visao = RaycastParams.new(); self.visao.FilterType = Enum.RaycastFilterType.Exclude      -- olhos: o ninho nunca esconde ninguem
	self:_filtro()
	local chao = self:chaoLocal(piv.Position) or (piv.Position.Y - 26 * k)
	self.alturaPivo = piv.Position.Y - chao
	self.distBoca = (cab.WorldPosition - piv.Position):Dot(self.f0) + 6 * k
	-- PATCH_IA_PES_ENCOSTA (12/11): apoio pelos pes. Mede no rig (repouso) o meio-comprimento entre patas dianteiras e
	-- traseiras, a meia-largura e o centro dos apoios em relacao ao pivo; sem esses ossos usa 20 x 8 no pivo.
	self.roll = 0
	local function osso(n) local b = modelo:FindFirstChild(n, true); return b and b:IsA("Bone") and b.WorldPosition end
	local fl, fr, bl, br = osso("front_foot_l"), osso("front_foot_r"), osso("back_foot_l"), osso("back_foot_r")
	local lado0 = self.f0:Cross(Vector3.yAxis).Unit
	if fl and fr and bl and br then
		local fm, bm = (fl + fr) / 2, (bl + br) / 2
		self.apoioC = math.max(plano(fm - bm).Magnitude / 2, 6 * k)
		self.apoioL = math.max(math.abs((fl - fr):Dot(lado0)) / 2, math.abs((bl - br):Dot(lado0)) / 2, 3 * k)
		self.apoioOff = ((fm + bm) / 2 - piv.Position):Dot(self.f0)
	else
		local tl, tr = osso("toes_tip_l"), osso("toes_tip_r")
		if tl and tr then                                                  -- 28/12: Wyvern, bipede: apoia nas duas patas de tras, embaixo do corpo
			self.apoioC, self.apoioL, self.apoioOff = 5 * k, math.max(math.abs((tl - tr):Dot(lado0)) / 2, 2.4 * k), ((tl + tr) / 2 - piv.Position):Dot(self.f0)
		else self.apoioC, self.apoioL, self.apoioOff = 20, 8, 0 end
	end
	local ct = modelo:GetAttribute("Contorno"); self.cT, self.cF, self.cL = 19, 20, 26      -- cauda, focinho e lado, a partir do pivo
	if typeof(ct) == "Vector3" then self.cT, self.cF, self.cL = ct.Z, ct.X, ct.Y end
	self.noAr, self.alturaVoo = false, 0
	self.atual = nil
	return self
end

function L:_filtro()
	-- 26/12 (rpg): pessoas, outros animais e efeitos nunca sao chao nem parede; o proprio ninho tambem nao (NinhoRef + Visual)
	local lista = Alvos.corpos(self.m, true)
	local ref = self.m:FindFirstChild("NinhoRef"); local ninho = ref and ref.Value
	local visual = ninho and ninho:FindFirstChild("Visual"); visual = visual and visual:IsA("ObjectValue") and visual.Value or nil
	if ninho then table.insert(lista, ninho) end
	-- ninho grande de galhos (Cume do Vento) e obstaculo para o corpo: o dragao passa por fora
	if visual and not self.cfg.ninhoGrande then table.insert(lista, visual) end
	self.params.FilterDescendantsInstances = lista
	if visual and self.cfg.ninhoGrande then table.insert(lista, visual) end
	self.visao.FilterDescendantsInstances = lista
end
function L:chaoEm(p)
	local r = workspace:Raycast(Vector3.new(p.X, p.Y + 250, p.Z), Vector3.new(0, -800, 0), self.params)
	return r and r.Position.Y or nil
end
-- 28/12: chao de quem ja esta no ar = o que esta embaixo do corpo. Copa, galho ou arco ACIMA nao conta (o voo montado pulava 170 studs para cima da arvore).
-- Se o que esta acima e a propria encosta (sem vao entre ela e o corpo), vale a encosta
function L:chaoVoo(p)
	local s = 14 * math.max(self.k, 0.4); local r = workspace:Raycast(Vector3.new(p.X, p.Y + s, p.Z), Vector3.new(0, -800, 0), self.params); local g = r and r.Position.Y
	local t = workspace:Raycast(Vector3.new(p.X, p.Y + s + 60, p.Z), Vector3.new(0, -60, 0), self.params)
	if t and t.Instance:IsA("Terrain") and not workspace:Raycast(Vector3.new(p.X, p.Y + s, p.Z), Vector3.new(0, t.Position.Y - p.Y - s + 0.5, 0), self.params) then g = t.Position.Y end
	return g
end
-- 28/12: passo no ar sem entrar em tronco, pedra ou parede: tira do movimento a parte que entra e desliza de lado. Folhagem deixa passar
function L:deslizaVoo(p, np, hC, rC, fr, cF, dt, asa)
	local d = np - p
	local par = self.parVoo; if not par or os.clock() - (self.tParVoo or 0) > 1 then
		par = RaycastParams.new(); par.FilterType = Enum.RaycastFilterType.Exclude; par.FilterDescendantsInstances = self.params.FilterDescendantsInstances; self.parVoo = par; self.tParVoo = os.clock()
	end
	-- pescoco e focinho: o que estiver entre o corpo e a ponta do focinho empurra o corpo para tras
	if fr and cF and cF > rC then
		for _ = 1, 3 do
			local h = workspace:Spherecast(p + Vector3.new(0, hC, 0), rC * 0.6, fr * (cF - rC * 0.6), par); if not h then break end
			local nome = h.Instance.Name; if nome:find("Copa") or nome:find("Folh") or nome:find("Galho") then par:AddToFilter(h.Instance); continue end
			if h.Normal.Y > 0.6 then break end
			local entra = cF - rC * 0.6 - h.Distance; local n = Vector3.new(h.Normal.X, 0, h.Normal.Z); n = n.Magnitude > 0.05 and n.Unit or -fr
			local e = d:Dot(n); if e < 0 then d -= n * e end
			d += n * math.min(entra, 24 * (dt or 1 / 60)); np = p + d; break
		end
	end
	-- asas: tronco ou parede ao alcance da ponta de uma asa afasta o corpo para o outro lado, aos poucos
	if fr and asa then
		local lado = fr:Cross(Vector3.yAxis).Unit; local leva = Vector3.zero
		for _, s in ipairs({ 1, -1 }) do for _ = 1, 4 do
			local h = workspace:Spherecast(p + Vector3.new(0, hC, 0), 2, lado * s * asa, par); if not h then break end
			local nome = h.Instance.Name; if nome:find("Copa") or nome:find("Folh") or nome:find("Galho") then par:AddToFilter(h.Instance); continue end
			if h.Normal.Y < 0.6 then leva -= lado * s * math.min((asa - h.Distance) * 1.6, 20) end; break
		end end
		d += leva * (dt or 1 / 60); np = p + d
	end
	if d.Magnitude < 1e-3 then return p, false end
	for _ = 1, 4 do
		local h = workspace:Spherecast(p + Vector3.new(0, hC, 0), rC, d.Unit * (d.Magnitude + 2.5), par); if not h then return p + d, d.Magnitude < (np - p).Magnitude * 0.7 end
		local nome = h.Instance.Name; if nome:find("Copa") or nome:find("Folh") or nome:find("Galho") then par:AddToFilter(h.Instance); continue end
		local n = h.Normal; if n.Y > 0.6 then return p + d, false end; n = Vector3.new(n.X, 0, n.Z); if n.Magnitude < 0.05 then return p + d, false end; n = n.Unit
		local e = d:Dot(n); if e >= 0 then return p + d, false end; d -= n * (e * 1.02); if d.Magnitude < 1e-3 then return p, true end
	end
	return p, true
end
-- chao proximo do corpo (funciona sob tetos de caverna): raio parte 45 studs acima do pivo atual
function L:chaoLocal(p)
	local r = workspace:Raycast(Vector3.new(p.X, p.Y + 12 + 33 * math.min(self.k, 1), p.Z), Vector3.new(0, -260, 0), self.params)
	if r and r.Position.Y > p.Y + 2 then                                 -- 26/12: acima do corpo pode ser o arco da boca da caverna: se ha vao embaixo, o chao e o de baixo (antes subia no arco)
		local b = workspace:Raycast(Vector3.new(p.X, p.Y + 2, p.Z), Vector3.new(0, -60, 0), self.params)
		local t = b and workspace:Raycast(b.Position + Vector3.new(0, 1, 0), Vector3.new(0, r.Position.Y - b.Position.Y + 2, 0), self.params)
		if t and t.Position.Y - b.Position.Y > 22 * math.min(self.k, 1) then return b.Position.Y end
	end
	return r and r.Position.Y or nil
end
function L:pos() return self.m:GetPivot().Position end
-- 26/12: beira do proprio ninho. O dragao adulto luta por fora e enfia so o pescoco: nunca pisa nos galhos nem nos ovos (o ninho gigante ja e obstaculo)
function L:raioNinho()
	if self.cfg.ninhoGrande or self.k < 0.8 then return nil end
	local ref = self.m:FindFirstChild("NinhoRef"); local n = ref and ref.Value; if not (n and n.Parent) then return nil end
	return (n:GetAttribute("Raio") or 12) + 8, n:GetPivot().Position
end
-- 26/12 (usuario: "os dragoes estao quase dentro do ninho"): fora da luta o CORPO INTEIRO, do focinho a cauda, fica do lado de fora da coroa.
-- Antes a distancia era contada pelo meio do corpo, e o pescoco e as patas da frente passavam por cima dos ovos.
function L:beira()
	if not self.calmo or self.k < 0.8 then return nil end
	local ref = self.m:FindFirstChild("NinhoRef"); local n = ref and ref.Value; if not (n and n.Parent) then return nil end
	return n:GetAttribute("Beira") or (n:GetAttribute("Raio") or 16) + 3, n:GetAttribute("Centro") or n:GetPivot().Position
end
-- contorno medido nos clipes: cauda a focinho -19 a 20; as asas nunca fecham de todo e chegam a 26 de cada lado
function L:foraCalmo(np, dt)
	local B, c = self:beira(); if not B or self.noAr or math.abs(np.Y - c.Y) > 60 then return np, false end
	local k = self.k; local f = self:frente(); local lado = f:Cross(Vector3.yAxis); local w = plano(c - np)
	local v1 = np + f * math.clamp(w:Dot(f), -self.cT * k, self.cF * k) - c; local v2 = np + f * 4 * k + lado * math.clamp(w:Dot(lado), -self.cL * k, self.cL * k) - c
	v1, v2 = plano(v1), plano(v2); local f1, f2 = B + 4 * k - v1.Magnitude, B + 6 * k - v2.Magnitude; local falta = math.max(f1, f2); if falta <= 0 then return np, false end
	local u = plano(np - c); u = u.Magnitude > 0.5 and u.Unit or -f
	local h = workspace:Raycast(np + Vector3.new(0, 4, 0), u * 15 * k, self.params); if h and h.Normal.Y < 0.5 then return np, false end      -- parede da caverna atras: nao entra nela
	local q = np + u * math.min(falta, 14 * dt); local g0, g1 = self:chaoLocal(np), self:chaoLocal(q)
	if not g1 or (g0 and (g1 - g0 > 3 or g0 - g1 > 14)) then return np, false end      -- subida brusca ou penhasco; descer da coroa pode
	return q, true
end
-- fora da luta, o caminho que cruzaria o ninho passa por fora dele (reta que encosta no circulo do ninho)
function L:rodeia(p, d)
	local B, c = self:beira(); self.rodeando = false; if not B then return d end
	local R = B + 29 * self.k; local v = plano(p - c); local dist, dl = v.Magnitude, d.Magnitude
	if dl < 1 or dist < 1 or plano(p + d - c).Magnitude < R - 0.5 then return d end
	local u = d.Unit; local s = math.min(-v:Dot(u), dl); if s <= 0 or (v + u * s).Magnitude >= R then self.ladoNinho = nil; return d end
	self.rodeando = true; local w = -v.Unit; local lado = self.ladoNinho or (w:Cross(u).Y >= 0 and 1 or -1); self.ladoNinho = lado
	local a = dist > R + 0.5 and math.asin(R / dist) or math.rad(100)
	return CFrame.Angles(0, a * lado, 0):VectorToWorldSpace(w) * dl
end
function L:foraDoNinho(np, dt)
	if self.calmo then return self:foraCalmo(np, dt) end
	local R, c = self:raioNinho(); if not R or self.noAr then return np, false end
	local v = plano(np - c); if v.Magnitude >= R or math.abs(np.Y - c.Y) > 60 then return np, false end
	local p = self:pos(); local vp = plano(p - c); local u = v.Magnitude > 0.5 and v.Unit or -self:frente(); local alvo = c + u * R
	if vp.Magnitude < R - 0.5 then alvo = p + (vp.Magnitude > 0.5 and vp.Unit or u) * math.min(24 * dt, R - vp.Magnitude) end      -- ja estava dentro: sai aos poucos
	return Vector3.new(alvo.X, np.Y, alvo.Z), true
end
function L:frente() return CFrame.Angles(0, self.psi, 0):VectorToWorldSpace(self.f0) end
function L:_aplicar(pos)
	if self.m:GetAttribute("EmAtaque") == "Arremetida" or self.m:GetAttribute("CorpoElevado") then return end   -- o combate move o corpo
	local pf = self.m:GetAttribute("PresoFator")                           -- PATCH_CORRENTES_AR: preso pelas Correntes da Noite
	if pf then local atual = self:pos(); pos = atual + (pos - atual) * math.clamp(pf, 0, 1) end
	local giro = CFrame.Angles(0, self.psi, 0)
	local dir = giro:VectorToWorldSpace(self.f0); local direita = dir:Cross(Vector3.yAxis).Unit
	self.m:PivotTo(CFrame.new(pos) * CFrame.fromAxisAngle(dir, self.roll or 0) * CFrame.fromAxisAngle(direita, self.pitch) * giro * self.R0)
end
-- PATCH_IA_PES_ENCOSTA: assenta o corpo no plano dos 4 apoios (frente/tras e esquerda/direita): pitch ate 20 graus,
-- roll ate 18 graus, altura pela media dos apoios (sem deixar a barriga mais de 3 studs dentro de uma crista).
-- 'suave' (0..1) mistura com o quadro anterior para nao tremer em terreno irregular. Devolve a altura do pivo.
function L:_assentar(p, f, suave)
	f = plano(f).Unit; local lado = f:Cross(Vector3.yAxis).Unit
	local c = p + f * self.apoioOff
	local function h(q) return self:chaoLocal(q) end
	local gC = h(c); if not gC then return nil end
	local af, al = f * self.apoioC, lado * self.apoioL      -- 26/12: mede o chao embaixo de cada pata (antes media em cruz, entre elas, e na crista sobrava ar)
	local fd, fe, td, te = h(c + af + al) or gC, h(c + af - al) or gC, h(c - af + al) or gC, h(c - af - al) or gC
	local hF, hT, hD, hE = (fd + fe) / 2, (td + te) / 2, (fd + td) / 2, (fe + te) / 2
	local pitchAlvo = math.clamp(math.atan2(hF - hT, 2 * self.apoioC), math.rad(-20), math.rad(20))      -- 26/12: positivo levanta a frente (o sinal estava trocado: na descida o dragao empinava e as patas da frente ficavam no ar)
	-- roll positivo (eixo da frente) BAIXA o lado direito -> chao mais alto a direita pede roll negativo (medido no Play)
	local rollAlvo = -math.clamp(math.atan2(hD - hE, 2 * self.apoioL), math.rad(-18), math.rad(18))
	local hm = math.max((hF + hT + hD + hE) / 4, gC - 3)
	local a = suave or 1
	self.pitch = self.pitch + (pitchAlvo - self.pitch) * a
	self.roll = (self.roll or 0) + (rollAlvo - (self.roll or 0)) * a
	-- 26/12: o apoio fica a frente do pivo; com o corpo inclinado as patas sobem ou descem com ele (sem isto sobravam 2 studs de ar na encosta)
	return hm + self.alturaPivo * math.cos(self.pitch) * math.cos(self.roll) - self.apoioOff * math.sin(self.pitch)
end
-- inclinacao do chao num ponto (maior desnivel entre apoios opostos, em studs); usado para escolher onde pousar
function L:desnivel(p, f)
	f = plano(f or self:frente()).Unit; local lado = f:Cross(Vector3.yAxis).Unit
	local c = p + f * self.apoioOff; local gC = self:chaoEm(c); if not gC then return math.huge end
	local function h(q) return self:chaoEm(q) or gC end
	local a = math.abs(h(c + f * self.apoioC) - h(c - f * self.apoioC))
	local b = math.abs(h(c + lado * self.apoioL) - h(c - lado * self.apoioL))
	local m = math.max(math.abs(h(c + f * self.apoioC) - gC), math.abs(h(c - f * self.apoioC) - gC))
	return math.max(a, b * (self.apoioC / self.apoioL), m * 2)
end
-- ponto de pouso: se o chao em 'q' for torto demais para o corpo, procura em aneis de 12/24/36 studs o mais plano
-- com ceu livre (o dragao depois anda o resto a pe)
function L:pousoPlano(q)
	local limite = 2 * self.apoioC * math.tan(math.rad(10))
	local melhor, nota = q, self:desnivel(q)
	if nota <= limite then return q end
	for _, r in ipairs({ 12, 24, 36 }) do
		for k = 0, 7 do
			local a = k * math.pi / 4; local c = q + Vector3.new(math.cos(a), 0, math.sin(a)) * r
			if self:ceuLivre(c) then
				local n = self:desnivel(c) + r * 0.05
				if n < nota then melhor, nota = c, n end
			end
		end
		if nota <= limite then break end
	end
	return melhor
end
function L:_girarPara(dir, taxaGraus, dt)
	-- direcao nula/NaN (ex.: ja exatamente sobre o destino, ainda subindo): mantem o rumo. Sem isto o psi virava NaN e
	-- o PivotTo jogava o modelo para y = -1e6.
	if dir.X ~= dir.X or dir.Z ~= dir.Z or Vector3.new(dir.X, 0, dir.Z).Magnitude < 1e-3 then return 0 end
	local alvo = yawDe(dir) - yawDe(self.f0)
	local d = difAng(self.psi, alvo); local passo = math.rad(taxaGraus) * dt
	self.psi += math.clamp(d, -passo, passo)
	return math.abs(d)
end

-- animacao: assume o controle das trilhas do EstadosDragao (cancela as tarefas dele)
function L:clipe(nome, loop, ritmo, fade)
	if self.atual ~= nome then
		self.E.geracao += 1; self.E.estado = nil; self.E.postura = "pe"
		local t = self.E:_tocar(nome, loop ~= false, fade or 0.3)
		self.trilha = t; self.atual = nome
	end
	if ritmo and self.trilha then self.trilha:AdjustSpeed(ritmo) end
	return self.trilha
end
-- 26/12: um quadro de corpo durante a luta: vira para 'dir' e, se der, avanca. Devolve o quanto falta virar (rad)
function L:quadro(dir, vel, giro, dt, clipe)
	local erro = self:_girarPara(dir, giro, dt); if clipe then self:clipe(clipe, true) end
	local p = self:pos(); local f = self:frente(); local np = p; self:_vel(vel)
	if vel > 0 and erro < math.rad(70) then
		self.olhar = 21; local ok = self:podePassar(f); self.olhar = nil; if ok then np = p + f * vel * dt * math.clamp(1 - erro / math.rad(80), 0.25, 1) end
	end
	np = self:foraDoNinho(np, dt); local g = self:chaoLocal(np); if not g then return erro end
	local y = self:_assentar(np, f, math.min(1, dt * 8)) or (g + self.alturaPivo); self:_aplicar(Vector3.new(np.X, y, np.Z)); return erro
end
-- o combate moveu o corpo (Arremetida): o rumo guardado volta a ser o do modelo
function L:sincronizar()
	local v = plano((self.m:GetPivot().Rotation * self.R0:Inverse()):VectorToWorldSpace(self.f0)); if v.Magnitude > 0.05 then self.psi = yawDe(v) - yawDe(self.f0) end
end
function L:_vel(v) v = math.floor(v + 0.5); if self.m:GetAttribute("Velocidade") ~= v then self.m:SetAttribute("Velocidade", v) end end      -- a mordida andando e o rastro do Sombrio leem isto
function L:soltar() self:_vel(0); self.atual = nil end      -- a proxima animacao vem do EstadosDragao (comportamentos)

local function esperarClipe(self, nome, vivo, ritmo)
	local t = self:clipe(nome, false, ritmo, 0.25)
	local lim = os.clock() + 5
	while t.Length <= 0 and os.clock() < lim do task.wait(0.05) end
	local fim = os.clock() + t.Length / (ritmo or 1) - 0.25
	while os.clock() < fim do if not vivo() then return false end; task.wait(0.05) end
	return true
end

-- ===== chao ===================================================================================================
function L:podePassar(dir)
	local p = self:pos(); local g0 = self:chaoLocal(p)
	local k = self.k; local olhar = (self.olhar or 40) * k                                       -- tunel de caverna: olha mais curto (ver irAPe)
	local frente = p + dir * math.min(28 * k, olhar)
	local g1 = self:chaoLocal(frente)
	if not (g0 and g1) then return false, "sem chao" end
	if (g1 - g0) / math.min(28 * k, olhar) > self.cfg.inclinacaoMax then return false, "rampa" end
	if g0 - g1 > 40 * math.max(k, 0.3) then return false, "queda" end
	-- corpo largo: raio central + dois nas laterais (largura do corpo com asas recolhidas) + um baixo (rochas no peito)
	local lado = dir:Cross(Vector3.yAxis).Unit * ((self.m:GetAttribute("CorpoRaio") or 8) + 4 * k)
	for _, o in ipairs({Vector3.zero, lado, -lado, Vector3.new(0, -12 * k, 0)}) do
		local r = workspace:Raycast(Vector3.new(p.X, g0 + 22 * k, p.Z) + o, dir * olhar, self.params)
		if r and r.Normal.Y < 0.5 then return false, "parede" end
	end
	if self.evita then local m = self.evita(self, p, dir, g1); if m then return false, m end end
	return true
end

-- anda/corre em linha reta ate 'alvo' (Vector3, no plano). Retorna true (chegou), false+motivo (bloqueado/cancelado)
function L:passoChao(alvo, correr, vivo, tol)
	tol = tol or 6
	local cfg = self.cfg
	-- outro rig informa as proprias velocidades: anda no ritmo natural do clipe (RitmoAndarBase), corre em VelCorrer
	local vel = correr and (self.m:GetAttribute("VelCorrer") or cfg.correrVel * cfg.correrRitmo)
		or self.m:GetAttribute("VelAndarIA") or (self.m:GetAttribute("RitmoAndarBase") or cfg.andarVel * cfg.andarRitmo)
	if self.velForca then vel = self.velForca end                           -- 26/12: luta e cacada mandam na velocidade
	vel *= 1 + (self.m:GetAttribute("PassoBonus") or 0)                  -- PATCH_IA_KIT_SOMBRA: Passo Sombrio da IA
	local fator = (not correr and self.fatorPasso) or 1                  -- PATCH_IA_CACA: espreita (passo lento, clipe no mesmo ritmo)
	vel *= fator
	local giro = self.giroForca or (correr and cfg.giroCorrer or cfg.giroAndar)
	local ultimoTeste, virando = 0, false
	while vivo() do
		local dt = RunService.Heartbeat:Wait(); if not vivo() then break end
		local p = self:pos(); local d = plano(alvo - p)
		if d.Magnitude <= tol then return true end
		if self.calmo then d = self:rodeia(p, d) end
		local erro = self:_girarPara(d.Unit, giro, dt)
		if virando and erro < math.rad(8) then virando = false end
		if virando or erro > math.rad(correr and 80 or 70) then             -- muito fora: gira no lugar com passos
			self:clipe(difAng(self.psi, yawDe(d) - yawDe(self.f0)) > 0 and "Giro_E" or "Giro_D", true)
			self:_girarPara(d.Unit, self.giroForca or cfg.giroParado * (correr and 1.9 or 1), dt)      -- 26/12: correndo tambem vira no lugar (antes fazia uma curva enorme e dava as costas)
			local np = self:foraDoNinho(p, dt); self:_aplicar(Vector3.new(np.X, self:_assentar(np, self:frente(), math.min(1, dt * 8)) or p.Y, np.Z))      -- 26/12: o corpo gira junto com o clipe (antes so virava de uma vez quando comecava a andar)
		else
			-- ritmo do clipe casado com a velocidade; outro rig informa a velocidade do proprio clipe (RitmoAndarBase)
			local base = self.m:GetAttribute(correr and "RitmoCorrerBase" or "RitmoAndarBase")
			self:clipe(correr and "Correr" or "Andar", true, base and math.min(vel / base, 2.6) or (correr and cfg.correrRitmo or cfg.andarRitmo) * fator)
			local f = self:frente()
			if os.clock() - ultimoTeste > 0.15 then
				ultimoTeste = os.clock()
				local ok, motivo = self:podePassar(f)
				if not ok then
					-- 26/12: de cara para a parede, mas o rumo esta livre: termina de virar (antes desistia a cada quadro e ficava preso no tunel)
					if erro > math.rad(8) and self:podePassar(d.Unit) then virando = true; continue end
					if self.rodeando then self.ladoNinho = -(self.ladoNinho or 1) end      -- parede desse lado do ninho: da a volta pelo outro
					return false, motivo
				end
			end
			local passo = math.min(vel * dt * math.clamp(1 - erro / math.rad(90), 0.3, 1), d.Magnitude); self:_vel(vel)
			local np = self:foraDoNinho(p + f * passo, dt)
			local g = self:chaoLocal(np)
			if not g then return false, "sem chao" end
			local y = self:_assentar(np, f, math.min(1, dt * 8)) or (g + self.alturaPivo)   -- PATCH_IA_PES_ENCOSTA
			self:_aplicar(Vector3.new(np.X, y, np.Z))
		end
	end
	return false, "cancelado"
end

function L:caminho(destino)
	local p = self:pos(); local g = self:chaoLocal(p) or p.Y
	local path = PathfindingService:CreatePath({AgentRadius = 16, AgentHeight = 40, AgentCanJump = false, AgentCanClimb = false, WaypointSpacing = 16})
	-- 26/12: neste mapa o primeiro calculo leva dezenas de segundos; quem espera fica parado levando golpe. Limite de 1,5 s
	local ok, pronto = false, false; local fim = os.clock() + 1.5
	task.spawn(function() ok = pcall(function() path:ComputeAsync(Vector3.new(p.X, g + 3, p.Z), destino) end); pronto = true end)
	while not pronto and os.clock() < fim do task.wait(0.05) end
	if not pronto or not ok or path.Status ~= Enum.PathStatus.Success then return nil end
	return path:GetWaypoints()
end

-- a pe por caminho calculado; retorna true, ou false+motivo (sem caminho / bloqueado / cancelado)
function L:irAPe(destino, correr, vivo, tol)
	if self.noAr then                                                     -- nunca anda no ar: pousa onde houver ceu livre
		if not self:ceuLivre() then return false, "no ar sem ceu livre" end
		if not self:pousar(vivo, correr) then return false, "cancelado" end
	end
	-- 26/12: linha reta primeiro (com parede/rampa/queda conferidas a cada passo); bloqueado: caminho calculado; sem caminho: contorna
	local tentouRota, motivo = false, nil; self.olhar = nil
	for _ = 1, 9 do
		local ok; ok, motivo = self:passoChao(destino, correr, vivo, tol)
		if ok or motivo == "cancelado" then self.olhar = nil; return ok, motivo end
		local wps = not tentouRota and self:caminho(destino) or nil; tentouRota = true
		if wps then
			local B, c = self:beira()
			for i = 2, #wps do
				if B and i < #wps and plano(wps[i].Position - c).Magnitude < B + 26 * self.k then continue end      -- fora da luta a rota nunca corta o ninho
				ok, motivo = self:passoChao(wps[i].Position, correr, vivo, i == #wps and (tol or 6) or 8)
				if not ok then break end
			end
			if ok or motivo == "cancelado" then return ok, motivo end
		end
		if not self:contornar(destino, correr, vivo) then
			if self.olhar then self.olhar = nil; return false, motivo end
			self.olhar = 21                                                -- passagem apertada: so conta o que esta na frente do corpo
		end
	end
	self.olhar = nil; return false, motivo or "bloqueado"
end
-- desvia do obstaculo: anda ~26 studs pelo lado livre mais perto do rumo (mantem o lado escolhido para nao ficar indo e voltando)
function L:contornar(destino, correr, vivo)
	local p = self:pos(); local d = plano(destino - p); if d.Magnitude < 1 then return false end; d = d.Unit
	local lado = self.ladoDesvio or 1
	for _, a in ipairs({ 40, -40, 75, -75, 110, -110 }) do
		local v = CFrame.Angles(0, math.rad(a * lado), 0):VectorToWorldSpace(d)
		if self:podePassar(v) then
			self.ladoDesvio = a > 0 and lado or -lado
			local ok, m = self:passoChao(p + v * 26 * self.k, correr, vivo, 5 * self.k); return ok or m ~= "cancelado"
		end
	end
	return false
end

-- termina de assentar as quatro patas no chao, parado
function L:firmar(vivo)
	local fim = os.clock() + 0.7
	while vivo() and not self.noAr and os.clock() < fim do local dt = RunService.Heartbeat:Wait(); local p = self:pos(); local y = self:_assentar(p, self:frente(), math.min(1, dt * 8)); if y then self:_aplicar(Vector3.new(p.X, p.Y + (y - p.Y) * math.min(1, dt * 8), p.Z)) end end
end
function L:virarPara(alvo, vivo)
	while vivo() do
		local dt = RunService.Heartbeat:Wait(); if not vivo() then break end
		local d = plano(alvo - self:pos()); if d.Magnitude < 1 then return true end
		local alvoPsi = yawDe(d) - yawDe(self.f0); local erro = difAng(self.psi, alvoPsi)
		if math.abs(erro) < math.rad(6) then return true end
		self:clipe(erro > 0 and "Giro_E" or "Giro_D", true)
		self:_girarPara(d.Unit, self.giroForca or self.cfg.giroParado, dt); local p = self:pos(); local np = p; if self.calmo then np = self:foraDoNinho(p, dt) end
		self:_aplicar(Vector3.new(np.X, not self.noAr and self:_assentar(np, self:frente(), math.min(1, dt * 8)) or p.Y, np.Z))      -- perto do ninho recua o bastante para nada passar por cima; na encosta o corpo acompanha o chao enquanto gira (antes ficava com a inclinacao do rumo antigo e as patas no ar)
	end
	return false
end

-- ===== ar =====================================================================================================
function L:ceuLivre(p)
	p = p or self:pos()
	local r = workspace:Raycast(p + Vector3.new(0, 30, 0), Vector3.new(0, self.cfg.tetoMinVoo, 0), self.params)
	return r == nil
end

function L:decolar(vivo)
	if self.noAr then return true end
	if not self:ceuLivre() then return false, "sem ceu" end
	self.pitch = 0; self.roll = 0; self:_aplicar(self:pos())
	if not esperarClipe(self, "Decolagem", vivo) then return false, "cancelado" end
	self.noAr, self.alturaVoo = true, 0; self.m:SetAttribute("NoAr", true)
	self:clipe("Voo", true)
	return true
end

-- desce o pivo ate o chao (altura 0) e pousa
function L:pousar(vivo, rapido)
	if not self.noAr then return true end
	while vivo() do
		local dt = RunService.Heartbeat:Wait(); if not vivo() then break end
		local p = self:pos(); local g = (self:ceuLivre(p) and self:chaoEm(p) or self:chaoLocal(p)) or (p.Y - self.alturaPivo)
		local alvoY = g + self.alturaPivo
		if p.Y - alvoY < 15 then                                          -- PATCH_IA_PES_ENCOSTA: perto do chao assenta nos apoios
			alvoY = self:_assentar(p, self:frente(), math.min(1, dt * 4)) or alvoY
		end
		if p.Y - alvoY <= 0.5 then break end
		self:clipe("Descida", true)
		self:_aplicar(Vector3.new(p.X, math.max(alvoY, p.Y - (rapido and (self.descida and p.Y - alvoY > 12 and 46 or 20) or 12) * dt), p.Z))
	end
	if not vivo() then return false end
	do local p = self:pos(); local y = self:_assentar(p, self:frente(), 1); if y then self:_aplicar(Vector3.new(p.X, y, p.Z)) end end
	local ok = esperarClipe(self, "Pouso", vivo)
	self.noAr = false; self.m:SetAttribute("NoAr", false)
	return ok
end

-- voa ate ficar sobre 'destino' (plano). Altitude: relevo da rota + cruzeiro; sobe se o spherecast acusar obstaculo.
function L:voarAte(destino, rapido, vivo, tol)
	tol = tol or 10
	local cfg = self.cfg
	local ok, motivo = self:decolar(vivo); if not ok then return false, motivo end
	local ultimoTeste, extra = 0, 0
	while vivo() do
		local dt = RunService.Heartbeat:Wait(); if not vivo() then break end
		local p = self:pos(); local d = plano(destino - p); local dist = d.Magnitude
		if dist <= tol and p.Y >= (self.altAlvo or p.Y) - 10 then return true end      -- so chega acima do relevo do destino
		local erro = self:_girarPara(d.Unit, cfg.giroVoo, dt)
		local f = self:frente()
		-- altitude desejada: maior chao entre aqui, 60/140 studs a frente e o destino
		if os.clock() - ultimoTeste > 0.25 then
			ultimoTeste = os.clock()
			local gmax = -math.huge
			for _, k in ipairs({0, 60, 140}) do local g = self:chaoEm(p + f * math.min(k, dist)); if g then gmax = math.max(gmax, g) end end
			local gd = self:chaoEm(destino); if gd and dist < 200 then gmax = math.max(gmax, gd) end
			local corpo = p + Vector3.new(0, 14 + 20, 0)
			local hit = workspace:Spherecast(corpo, 26 * math.max(self.k, 0.4), f * 90, self.params)
			extra = hit and math.min(extra + 25, 150) or math.max(extra - 5, 0); self.bloqueadoVoo = hit ~= nil
			self.altAlvo = gmax + self.alturaPivo + (dist < 120 and cfg.folgaVoo or cfg.alturaCruzeiro) + extra
		end
		local dy = math.clamp((self.altAlvo or p.Y) - p.Y, -cfg.vSubida * dt, cfg.vSubida * dt)
		local vel = (rapido and cfg.vooRapidoVel or cfg.vooVel) * (1 + (self.m:GetAttribute("PassoBonus") or 0))   -- PATCH_IA_KIT_SOMBRA
		local falta = (self.altAlvo or p.Y) - p.Y
		if self.bloqueadoVoo or falta > 40 then vel *= 0.25 end                 -- rocha a frente ou muito abaixo: sobe antes de avancar
		if self.chegadaSuave and dist < 90 then vel *= math.clamp(dist / 90, 0.35, 1) end   -- PATCH_IA_PATRULHA_MIRANTES: freia antes do pouso
		if erro > math.rad(35) then self:clipe(difAng(self.psi, yawDe(d) - yawDe(self.f0)) > 0 and "Curva_Aerea_E" or "Curva_Aerea_D", true); vel *= dist < 120 and 0.25 or 0.7      -- 26/12: perto do destino fecha a curva (antes ficava dando voltas)
		elseif dy > cfg.vSubida * dt * 0.6 then self:clipe("Subida", true)
		elseif dy < -cfg.vSubida * dt * 0.6 then self:clipe(self.planar and "Planeio" or "Descida", true)
		elseif self.planar then self:clipe("Planeio", true)
		else self:clipe(rapido and "Voo_Rapido" or "Voo", true) end
		self.pitch = 0; self.roll = 0
		self:_aplicar(Vector3.new(p.X, p.Y + dy, p.Z) + f * math.min(vel * dt, dist))
	end
	return false, "cancelado"
end

-- COMBATE AEREO (30/10): persegue um alvo no ar mantendo 'distIdeal' (plano) e a altura dele (nunca abaixo da folga
-- sobre o relevo); paira quando esta na distancia; obstaculo a frente -> sobe em vez de avancar. Roda enquanto vivo().
function L:perseguirAr(alvoPos, vivo, distIdeal, velLonge)
	local cfg = self.cfg
	if not self.noAr then local ok, m = self:decolar(vivo); if not ok then return false, m end end
	while vivo() do
		local dt = RunService.Heartbeat:Wait(); if not vivo() then break end
		local alvo = alvoPos(); if not alvo then return false, "sem alvo" end
		local p = self:pos(); local d = plano(alvo - p); local dist = d.Magnitude
		local erro = dist > 1 and self:_girarPara(d.Unit, cfg.giroVoo * 1.4, dt) or 0
		local f = self:frente()
		local g = self:chaoVoo(p) or (p.Y - 200)
		local alvoY = math.max(alvo.Y + 4, g + self.alturaPivo + cfg.folgaVoo * 0.6)
		local dy = math.clamp(alvoY - p.Y, -(p.Y - alvoY > 45 and self.descida or cfg.vSubida) * dt, cfg.vSubida * dt)      -- cacando: despenca de penhasco abaixo atras de quem foge
		local avanco = 0
		if dist > distIdeal + 10 then avanco = math.min((dist > 70 and (velLonge or cfg.vooRapidoVel) or cfg.vooVel) * dt, dist - distIdeal)      -- longe: voo rapido, para alcancar quem foge
		elseif dist < distIdeal - 12 then avanco = -cfg.vooVel * 0.4 * dt end
		-- 26/12: 13 de raio (corpo, sem as pontas das asas) e 42 a frente: na boca da caverna o dragao ficava subindo sem sair do lugar
		if avanco > 0 and workspace:Spherecast(p + Vector3.new(0, 10 * self.k, 0), 13 * self.k, f * 42, self.params) then avanco = 0; dy = cfg.vSubida * 1.6 * dt end
		if math.abs(avanco) < 1e-3 and math.abs(dy) < cfg.vSubida * dt * 0.5 then self:clipe("Pairar", true)
		elseif erro > math.rad(35) then self:clipe(difAng(self.psi, yawDe(d) - yawDe(self.f0)) > 0 and "Curva_Aerea_E" or "Curva_Aerea_D", true)
		elseif dy > cfg.vSubida * dt * 0.6 then self:clipe("Subida", true)
		elseif dy < -cfg.vSubida * dt * 0.6 then self:clipe("Descida", true)
		else self:clipe("Voo", true) end
		self.pitch = 0; self.roll = 0; self:_vel(math.abs(avanco) / dt)
		self:_aplicar(Vector3.new(p.X, p.Y + dy, p.Z) + f * avanco)
	end
	return true
end

-- melhor meio para chegar: a pe se houver caminho e nao for longe; senao voando (se houver ceu)
function L:irPara(destino, urgente, vivo, tol)
	local p = self:pos(); local dist = plano(destino - p).Magnitude
	local podeVoar = self:ceuLivre() and self:ceuLivre(destino)
	if self.noAr then
		local ok, m = self:voarAte(self:pousoPlano(self:ultimoCeuLivre(destino)), urgente, vivo, tol); if not ok then return false, m end
		if not self:pousar(vivo, urgente) then return false, "cancelado" end
		if plano(destino - self:pos()).Magnitude > (tol or 6) then return self:irAPe(destino, urgente, vivo, tol) end
		return true
	end
	if not (dist > self.cfg.distPreferirVoo and podeVoar) then
		local ok, m = self:irAPe(destino, urgente, vivo, tol)
		if ok then return true end
		if m == "cancelado" then return false, m end
		if not (self:ceuLivre() and self:ceuLivre(destino)) then return false, m end
	end
	local pouso = self:pousoPlano(self:ultimoCeuLivre(destino))           -- PATCH_IA_PES_ENCOSTA: nao pousa em encosta torta
	local ok, m = self:voarAte(pouso, urgente, vivo, tol); if not ok then return false, m end
	if not self:pousar(vivo, urgente) then return false, "cancelado" end
	if plano(destino - self:pos()).Magnitude > (tol or 6) then return self:irAPe(destino, urgente, vivo, tol) end
	return true
end

-- ponto mais proximo do destino, na linha vinda do dragao, que ainda tem ceu livre (ex.: antes da borda da caverna)
function L:ultimoCeuLivre(destino)
	if self:ceuLivre(destino) then return destino end
	local p = self:pos(); local d = plano(destino - p); local n = math.ceil(d.Magnitude / 15)
	for i = 1, n do
		local q = destino - d.Unit * (15 * i)
		if self:ceuLivre(q) then return q - d.Unit * 25 end            -- margem para as asas
	end
	return p
end
return L
