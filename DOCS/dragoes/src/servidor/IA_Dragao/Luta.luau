-- IA_Dragao/Luta - luta e cacada do guardiao (refeita em 26/12 a pedido do usuario: "foi muito facil e o dragao nem foi atras").
-- Ideias: 1) tres fases pela vida (calmo, bravo, furia): sequencias maiores, pausas menores, poderes mais vezes; 2) o corpo acompanha o golpe
-- (bote na mordida e na garra, vira enquanto sopra); 3) entre as sequencias ele cerca, nao espera; 4) quem leva o ovo e cacado ate escapar
-- de verdade: segue o cheiro pela caverna, alcanca correndo, levanta voo, mergulha e pousa na frente para cortar o caminho.
-- Sem relogio novo no jogador: bloqueio perfeito abre o dragao por um instante (N.ferir poe AbertoAte) e o dash tira da frente. Numeros em Config.luta e Config.caca.
local RunService = game:GetService("RunService")
return function(C, U)
	local raizDe, plano, zonaSegura, eImportante = U.raizDe, U.plano, U.zonaSegura, U.eImportante
	local Alvos, Territorio, Estados, Nucleo = U.Alvos, U.Territorio, U.Estados, U.Nucleo
	Estados.ESTADOS.RugidoFuria = Estados.ESTADOS.RugidoFuria or { postura = "pe", entrada = "Rugido_Combate", loop = { "Preparar_Combate" } }
	local function faixa(t) return t[1] + math.random() * (t[2] - t[1]) end
	local function agora() return os.clock() end
	local COR = { Fogo = Color3.fromRGB(255, 110, 40), Gelo = Color3.fromRGB(150, 220, 255), Sombra = Color3.fromRGB(150, 80, 230), Ar = Color3.fromRGB(206, 240, 232) }

	-- ---------------------------------------------------------------- fases
	function C:fase() return self.cfg.luta.fases[self.nFase or 1] end
	function C:porFase(n)
		self.nFase = n; local f = self:fase(); self.danoBase = self.danoBase or self.m:GetAttribute("DanoMult") or 1
		self.m:SetAttribute("IA_Fase", n); self.m:SetAttribute("RecargaMult", f.recarga); self.m:SetAttribute("DanoMult", self.danoBase * f.dano)
		if n >= 3 and not self.brasa then                                       -- furia: o corpo solta brasa, gelo ou sombra
			local e = Instance.new("ParticleEmitter"); e.Name = "Furia"; e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(COR[self.m:GetAttribute("ElementoAtivo") or ""] or COR.Fogo)
			e.LightEmission = 1; e.Rate = 46; e.Lifetime = NumberRange.new(0.9, 1.7); e.Speed = NumberRange.new(2, 7); e.SpreadAngle = Vector2.new(180, 180); e.Acceleration = Vector3.new(0, 7, 0)
			e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.75), NumberSequenceKeypoint.new(1, 0) }); e.Parent = self.m.PrimaryPart; self.brasa = e
		elseif n < 3 and self.brasa then self.brasa:Destroy(); self.brasa = nil end
	end
	function C:conferirFase(inicio)
		local v = (self.m:GetAttribute("Vida") or 1) / math.max(1, self.m:GetAttribute("VidaMax") or 1); local n = 1
		for i, f in ipairs(self.cfg.luta.fases) do if v <= f.ate then n = i end end
		if n <= (self.nFase or 1) and (n == (self.nFase or 1) or not inicio) then return false end      -- a furia nao passa no meio da luta
		local subiu = n > (self.nFase or 1); self:porFase(n); return subiu
	end
	-- rugido que empurra quem esta colado (sem dano)
	function C:rugirFase(S, vivo)
		local reg = Nucleo and Nucleo.registro and Nucleo.registro[self.m]; self:registrar("fase " .. self.nFase); self:definir("Attack")
		self.L:soltar(); self.E:Mudar("RugidoFuria")
		if reg then Nucleo.FX:FireAllClients({ d = self.m, hab = "Rugido", fase = "preparo", el = self.m:GetAttribute("ElementoAtivo"), noAr = false }) end
		local t0, bateu = agora(), false
		while vivo() and agora() - t0 < 1.9 do
			if not bateu and agora() - t0 > 0.6 then bateu = true
				if reg then
					Nucleo.FX:FireAllClients({ d = self.m, hab = "Rugido", fase = "emissao", el = self.m:GetAttribute("ElementoAtivo"), tipo = "combate" })
					local p, L = self.L:pos(), {}; for _, a in ipairs(reg:alvosValidos()) do if (raizDe(a).Position - p).Magnitude < 52 then table.insert(L, a) end end
					reg:empurrar(L, p, 58, 20, "Tempestade")
				end
			end
			task.wait(0.05)
		end
		S.combo = 0; S.tam = 3; S.livre = agora() + 0.15
	end

	-- ---------------------------------------------------------------- golpes
	-- pede um golpe ao combate (la se escolhe qual); devolve true se saiu
	function C:golpear(alvo, S)
		if agora() < S.livre or workspace:GetServerTimeNow() < (self.m:GetAttribute("AbertoAte") or 0) or not self:podeAtacar(alvo) then return false end
		self:focar(alvo); S.golpeT = agora(); Territorio.Eventos.AtaqueSolicitado:Fire(self.m, alvo)
		task.wait(); if not self.m:GetAttribute("EmAtaque") then task.wait() end
		if self.m:GetAttribute("EmAtaque") then self:definir("Attack"); S.combo += 1; S.batendo = true; S.semGolpe = nil; return true end
		S.livre = agora() + 0.22; S.semGolpe = S.semGolpe or agora(); return false
	end
	local function fimDoGolpe(self, S)
		S.batendo = false; self.L:sincronizar(); local f = self:fase()
		if S.combo >= S.tam then S.combo = 0; S.tam = math.random(f.combo[1], f.combo[2]); S.livre = agora() + faixa(f.pausa); S.lado = math.random() < 0.5 and 1 or -1; S.cerca = math.random() < 0.6
		else S.livre = agora() + faixa(self.cfg.luta.entre) end
	end
	-- um quadro do corpo enquanto o golpe acontece: bote ate o alvo, vira junto, anda soprando
	local function durante(self, alvo, S, vivo)
		local L, m = self.L, self.m; local tipo = m:GetAttribute("EmAtaque"); local cfg = self.cfg; local f = self:fase()
		local dt = RunService.Heartbeat:Wait(); if not vivo() then return end
		if tipo == "Arremetida" or m:GetAttribute("CorpoElevado") or not m:GetAttribute("EmAtaque") then return end
		local r = raizDe(alvo); if not r then return end
		local d = plano(r.Position - L:pos()); if d.Magnitude < 1 then return end; local dist, k = d.Magnitude, agora() - (S.golpeT or 0)
		if L.noAr then
			-- no ar ele nao para para atacar: continua em cima de quem foge
			local p = L:pos(); local anda = dist > 58 and tipo ~= "MordidaAerea"; local falta = L:_girarPara(d.Unit, cfg.giroVoo * 1.6, dt); local g = L:chaoEm(p) or r.Position.Y
			if anda and (falta > math.rad(50) or workspace:Spherecast(p + Vector3.new(0, 10, 0), 13, L:frente() * 40, L.params)) then anda = false end
			local dy = math.clamp(math.max(r.Position.Y + 4, g + L.alturaPivo + cfg.folgaVoo * 0.6) - p.Y, -30, 24); local v = anda and math.min(dist > 90 and 52 or 34, (dist - 50) * 2) or 0      -- longe: nao deixa o ladrao abrir distancia enquanto lanca o poder
			L:clipe(anda and "Voo" or "Pairar", true); L:_vel(v); L:_aplicar(p + L:frente() * v * dt + Vector3.new(0, dy * dt, 0)); return
		end
		if tipo:sub(1, 5) == "Sopro" then
			local anda = dist > L.distBoca + 24; L:quadro(d.Unit, anda and 13 or 0, f.giro * 0.75, dt, anda and "Andar" or "Preparar_Combate")
		elseif tipo == "Mordida" or tipo == "Garra" then
			if k < 0.72 then                                                    -- bote: ate o contato acompanha; depois fica exposto (hora do revide)
				local falta = dist - (tipo == "Mordida" and L.distBoca + 5 or L.distBoca * 0.62)
				L:quadro(d.Unit, falta > 1 and math.min(cfg.luta.bote, falta / 0.22) or 0, k < 0.45 and f.giro or f.giro * 0.4, dt)
			end
		elseif tipo == "Ferroada" then                                           -- Wyvern: avanca ate o ferrao alcancar; quem mira e a cauda
			local falta = dist - 15; L:quadro(d.Unit, k < 0.6 and falta > 1 and math.min(cfg.luta.bote * 0.8, falta / 0.25) or 0, f.giro * 0.35, dt)
		elseif tipo == "Rajadas" or tipo == "Correntes" or tipo == "Rugido" or tipo == "LaminaVento" then L:quadro(d.Unit, 0, f.giro * 0.5, dt) end
	end

	-- ---------------------------------------------------------------- quem esta com o ovo e o rastro dele
	function C:comOvo(alvo) local p = self.T.ladrao; return p ~= nil and p.Parent ~= nil and p.Character == alvo and not self.T:ovoPresente() end
	local function farejar(S, alvo, p)
		if S.dono ~= alvo then S.dono = alvo; S.rastro = {} end
		local R = S.rastro; local u = R[#R]; if not u or (u - p).Magnitude > 6 then table.insert(R, p); if #R > 90 then table.remove(R, 1) end end
	end
	local function limpo(self, de, ate) return workspace:Raycast(de, ate - de, self.L.visao) == nil end
	local function cabeca(self) return self.m.PrimaryPart:FindFirstChild("Cabeca", true).WorldPosition end
	-- para onde correr: direto, se enxerga; senao, o ponto mais novo do rastro que ele alcanca com os olhos
	-- 'sair' = o dragao esta dentro da caverna e o ladrao ja esta la fora: ele conhece a boca do proprio covil e vai por ela
	local function boca(self)
		local e = self.entrada; local d = plano(e - self.casa); if plano(e - self.L:pos()).Magnitude < 16 and d.Magnitude > 1 then return e + d.Unit * 24 end
		return e
	end
	local function rumo(self, S, pI, sair)
		local cab = cabeca(self); if limpo(self, cab, pI) then S.viu = agora(); return pI, true end
		local R = S.rastro; local b = sair and boca(self)
		if b and limpo(self, cab, b + Vector3.new(0, 6, 0)) then return b, false end
		for i = #R, 1, -1 do
			if limpo(self, cab, R[i] + Vector3.new(0, 4, 0)) then
				if plano(R[i] - self.L:pos()).Magnitude < 14 and R[i + 1] then return R[i + 1], false end
				return R[i], false
			end
		end
		return b or R[1] or pI, false
	end

	-- ---------------------------------------------------------------- mergulho: passa rasante por cima do alvo e bate com as patas
	local function rasante(self, alvo, S, vivo)
		local L, m = self.L, self.m; local K = self.cfg.caca.rasante; local reg = Nucleo.registro[m]; if not reg then return end
		self:definir("Attack"); m:SetAttribute("EmAtaque", "MordidaAerea"); local t0, passou, bateu, fim = agora(), nil, {}, nil
		L:clipe("Subida", true)
		while vivo() and agora() - t0 < K.aviso do                                 -- aviso: sobe, encara e so entao desce
			local dt = RunService.Heartbeat:Wait(); local r = raizDe(alvo); if not r then break end
			L:_girarPara(plano(r.Position - L:pos()).Unit, 120, dt); L.pitch = 0; L:_aplicar(L:pos() + Vector3.new(0, 16 * dt, 0))
		end
		L:clipe("Mergulho", true, nil, 0.18); local t1 = agora()
		while vivo() and agora() - t1 < 4 do
			local dt = RunService.Heartbeat:Wait(); local r = raizDe(alvo); if not r then break end
			local p = L:pos(); local d = plano(r.Position - p); local f = L:frente()
			if not passou and (d.Magnitude < 8 or d.Unit:Dot(f) < 0.1) then passou = agora(); L:clipe("Mergulho_Saida", true, nil, 0.2) end
			if not passou then L:_girarPara(d.Unit, K.giro, dt); f = L:frente() end
			local g = L:chaoVoo(p + f * 8) or (r.Position.Y - 3); local baixo = math.max(g, r.Position.Y - 6) + L.alturaPivo * 0.8
			local vy = passou and 26 or math.clamp((baixo - p.Y) / math.max(d.Magnitude / K.vel, 0.12), -70, 24)
			if workspace:Spherecast(p + Vector3.new(0, 10, 0), 9, f * 34, L.params) then self:registrar("mergulho desviou"); break end
			L.pitch = passou and 0 or math.clamp(vy / K.vel, -0.5, 0.2); L:_aplicar(p + f * K.vel * dt + Vector3.new(0, vy * dt, 0))
			for _, a in ipairs(reg:alvosValidos()) do
				local ra = raizDe(a).Position; local c = p + f * L.distBoca * 0.45
				if not bateu[a] and plano(ra - c).Magnitude < K.raio + Alvos.corpo(a) and p.Y - ra.Y < L.alturaPivo + 6 and p.Y - ra.Y > -10 then bateu[a] = true
					Nucleo.ferir(m, a, K.dano, m:GetAttribute("ElementoAtivo"), "Arremetida", "pesado")
				end
			end
			if passou and agora() - passou > 0.7 then break end
		end
		L.pitch = 0; m:SetAttribute("EmAtaque", nil); fim = agora(); S.livre = fim + faixa(self.cfg.luta.entre); S.rasanteEm = fim + faixa(K.cada); S.passadas = (S.passadas or 0) + 1
		self:registrar("mergulho " .. (next(bateu) and "acertou" or "passou"))
	end
	-- pousa na frente de quem foge
	local function cortarCaminho(self, alvo, S, vivo)
		local r = raizDe(alvo); if not r then return false end; local v = plano(r.AssemblyLinearVelocity); if v.Magnitude < 6 then return false end
		local L = self.L; local q = r.Position + v.Unit * 52; if not L:ceuLivre(q) or not L:chaoEm(q) or math.abs(L:chaoEm(q) - r.Position.Y) > 26 or L:desnivel(q) > 26 then return false end
		self:registrar("corta o caminho"); self:definir("ChaseIntruder"); local t0 = agora()
		L:voarAte(q, true, function() local rr = raizDe(alvo); return vivo() and agora() - t0 < 3.4 and rr ~= nil and (rr.Position - q).Magnitude < 110 end, 14)
		if not vivo() then return true end
		L:pousar(vivo, true); local rr = raizDe(alvo); if rr then L.giroForca = 150; L:virarPara(rr.Position, function() return vivo() and agora() - t0 < 6 end); L.giroForca = nil end
		S.livre = agora(); S.combo = 0; S.tam = self:fase().combo[2]; S.noChaoAte = agora() + 7; return true
	end

	-- a pessoa se encostou no pe de um paredao e o dragao ficou sobre a beira la em cima: procura um lado aberto para descer ate ela
	local function ladoLivre(self, pI)
		local L = self.L; local de = plano(L:pos() - pI); local base = math.atan2(de.X, de.Z)
		for _, raio in ipairs({ 46, 30, 18 }) do
			for i = 0, 11 do
				local ang = base + math.rad(30) * math.ceil(i / 2) * (i % 2 == 0 and 1 or -1); local q = pI + Vector3.new(math.sin(ang), 0, math.cos(ang)) * raio; local g = L:chaoEm(q)
				if g and math.abs(g - pI.Y) < 28 and workspace:Raycast(q + Vector3.new(0, 14, 0), pI + Vector3.new(0, 3, 0) - q - Vector3.new(0, 14, 0), L.visao) == nil
					and workspace:Spherecast(Vector3.new(q.X, pI.Y + 150, q.Z), 11, Vector3.new(0, -118, 0), L.params) == nil then return Vector3.new(q.X, math.max(g, pI.Y) + 6, q.Z) end
			end
		end
	end

	-- ---------------------------------------------------------------- cacada (ladrao do ovo ou quem feriu e fugiu)
	local function cacar(self, alvo, a, S, vivo, ladrao)
		local L, cfg = self.L, self.cfg; local K = cfg.caca; local r = raizDe(alvo); local pI = r.Position; farejar(S, alvo, pI)
		self.m:SetAttribute("IA_Caca", true); self:definir("ChaseIntruder"); self:focar(alvo)
		if ladrao and S.furto ~= alvo then                                         -- percebeu o roubo: um rugido curto e vai
			S.furto = alvo; if self.E.postura ~= "pe" then self:emPe(vivo) end; self:registrar("CACADA: levaram o ovo")
			if not L.noAr then L:soltar(); self.E:Mudar("RugidoFuria"); if Nucleo and Nucleo.FX then local el = self.m:GetAttribute("ElementoAtivo"); Nucleo.FX:FireAllClients({ d = self.m, hab = "Rugido", fase = "preparo", el = el }); task.delay(0.4, function() Nucleo.FX:FireAllClients({ d = self.m, hab = "Rugido", fase = "emissao", el = el, tipo = "combate" }) end) end
				local t0 = agora(); while vivo() and agora() - t0 < K.rugido do task.wait(0.05); local x = raizDe(alvo); if x then farejar(S, alvo, x.Position) end end end
			S.livre = agora(); return
		end
		local dist = plano(pI - L:pos()).Magnitude; local ceuAqui, ceuLa = L:ceuLivre(), L:ceuLivre(pI)
		if L.noAr then
			if not ceuLa then                                                        -- entrou em lugar fechado: pousa perto e entra atras
				local q = L:ultimoCeuLivre(pI); local t0 = agora()
				if plano(q - L:pos()).Magnitude > 26 then L:voarAte(q, true, function() return vivo() and agora() - t0 < 1.2 end, 18) else L:pousar(vivo, true); S.noChaoAte = agora() + 5 end
				return
			end
			local gA = L:chaoEm(L:pos())
			if dist < 140 and gA and gA > pI.Y + 30 then                             -- em cima da beira do paredao: da a volta e desce pelo lado aberto
				if agora() > (S.lateralAte or 0) or (S.lateralDe - pI).Magnitude > 25 then S.lateral = ladoLivre(self, pI); S.lateralDe = pI; S.lateralAte = agora() + 2.5 end
				local q = S.lateral; local t1 = agora(); L.descida = 80
				L:perseguirAr(function() local x = raizDe(alvo); return x and (q or x.Position) end, function() return vivo() and agora() - t1 < 0.3 end, 4, K.velVoo)
				if vivo() then self:golpear(alvo, S) end; return
			end
			local alto = L:pos().Y - pI.Y; local mergulha = agora() > (S.rasanteEm or 0) and dist > 34 and dist < K.rasante.ate and alto < 85
			if mergulha and agora() > S.livre then
				if (S.passadas or 0) >= 2 and cortarCaminho(self, alvo, S, vivo) then S.passadas = 0; return end
				rasante(self, alvo, S, vivo); return
			end
			local t0 = agora(); L.descida = 80
			L:perseguirAr(function() local x = raizDe(alvo); return x and x.Position end, function() return vivo() and agora() - t0 < 0.35 end, 46, K.velVoo * (dist > 110 and 1.35 or 1))
			if vivo() and not mergulha and alto < 110 then self:golpear(alvo, S) end; return
		end
		if self.E.postura ~= "pe" then self:emPe(vivo) end
		if ceuAqui and ceuLa and dist > K.voarDe and agora() > (S.noChaoAte or 0) then S.passadas = 0; S.rasanteEm = 0; L:decolar(vivo); return end
		if self:golpear(alvo, S) then return end
		-- corre atras: mais rapido que qualquer pessoa a pe
		local sair = not ceuAqui and ceuLa and self.entrada ~= nil; local destino, ve = rumo(self, S, pI, sair); local t0 = agora(); local de = L:pos()
		L.velForca = K.vel * (self.nFase == 3 and 1.08 or 1); L.giroForca = K.giro; L.olhar = not ceuAqui and 21 or nil
		local ok, por = L:passoChao(destino, true, function() return vivo() and agora() - t0 < 0.3 and not self.m:GetAttribute("EmAtaque") end, ve and L.distBoca * 0.7 or 7)
		if not ok and por ~= "cancelado" then
			S.preso = (S.preso or 0) + 1; if S.preso == 1 or S.preso % 6 == 0 then self:registrar(("cacada travou %d: %s"):format(S.preso, tostring(por))) end
			if ceuAqui and ceuLa and S.preso >= 2 then L:decolar(vivo); S.preso = 0
			elseif not L:contornar(destino, true, function() return vivo() and agora() - t0 < 1.2 end) then
				task.wait(0.1)
				-- parede no meio e ninguem olhando: reaparece no rastro, atras de quem foge (nunca a vista)
				if S.preso >= 5 and not self:alguemVe() then
					local R = S.rastro; local n
					for i = #R, 1, -1 do if (R[i] - pI).Magnitude > 60 and (R[i] - pI).Magnitude < 170 and not limpo(self, pI + Vector3.new(0, 3, 0), R[i] + Vector3.new(0, 12, 0)) then n = R[i]; break end end
					if not n and sair then n = boca(self) end                       -- sem rastro (o ladrao sumiu do covil): sai pela boca da caverna
					local g = n and L:chaoLocal(Vector3.new(n.X, n.Y + L.alturaPivo, n.Z)); if g then L:soltar(); L:_aplicar(Vector3.new(n.X, g + L.alturaPivo, n.Z)); S.preso = 0; self:registrar("seguiu o rastro (sem testemunha)") end
				end
			end
		elseif plano(L:pos() - de).Magnitude > 3 then S.preso = 0 end
		L.velForca, L.giroForca, L.olhar = nil, nil, nil
	end

	-- ---------------------------------------------------------------- luta no chao, perto do ninho
	local function cercar(self, alvo, S, vivo)                                   -- entre as sequencias: anda em volta (e fica entre a pessoa e o ovo) ou encara
		local L = self.L; local r = raizDe(alvo); local d = plano(L:pos() - r.Position); local dist = d.Magnitude; local f = self:fase(); local t0 = agora()
		if S.cerca and self.nFase ~= 3 and not self.cfg.ninhoGrande and dist > 12 and S.livre - agora() > 0.45 then
			local alvoR = math.clamp(dist, L.distBoca + 12, L.distBoca + 34); local v = CFrame.Angles(0, math.rad(38) * S.lado, 0):VectorToWorldSpace(d.Unit)
			local q = r.Position + v * alvoR; L.velForca = 15; L.giroForca = f.giro
			local ok = L:passoChao(q, false, function() return vivo() and agora() - t0 < 0.3 and agora() < S.livre end, 5); L.velForca, L.giroForca = nil, nil
			if not ok and agora() - t0 < 0.1 then S.cerca = false end
		else
			while vivo() and agora() - t0 < 0.25 do local dt = RunService.Heartbeat:Wait(); local x = raizDe(alvo); if not x then return end; local dd = plano(x.Position - L:pos()); if dd.Magnitude > 1 then L:quadro(dd.Unit, 0, f.giro, dt, "Preparar_Combate") end end
		end
	end
	local lutarNoAr
	local function lutarNoChao(self, alvo, a, S, vivo)
		local L, cfg = self.L, self.cfg; self:definir("DefendNest"); local r = raizDe(alvo); local pI = r.Position; local f = self:fase()
		local dir = plano(pI - self.casa); local dIN = dir.Magnitude; dir = dIN > 1 and dir.Unit or L:frente(); local G = cfg.distGuarda
		-- 28/12: a Wyvern luta do ar e do chao: levanta voo, mergulha uma ou duas vezes, sopra e volta a pousar
		if cfg.voaNaLuta and S.avisou then
			if L.noAr and agora() < (S.noArAte or 0) and (S.passadas or 0) < (S.mergulhos or 1) and L:ceuLivre(pI) then lutarNoAr(self, alvo, S, vivo); return end
			if L.noAr then self:definir("DefendNest"); S.subirEm = agora() + faixa(cfg.voaNaLuta.espera) / (self.nFase or 1) ^ 0.4
			elseif S.combo == 0 and agora() > (S.subirEm or 0) and L:ceuLivre() and L:ceuLivre(pI) then
				if not S.subirEm then S.subirEm = agora() + 3 + math.random() * 3
				else S.passadas, S.rasanteEm, S.mergulhos, S.noArAte = 0, 0, math.random(1, (self.nFase or 1) >= 2 and 3 or 2), agora() + 14; self:registrar("sobe para mergulhar"); if self.E.postura ~= "pe" then self:emPe(vivo) end; if L:decolar(vivo) then return end; S.subirEm = agora() + 8 end
			end
		end
		if L.noAr then
			if cfg.ninhoGrande and plano(L:pos() - self.casa).Magnitude < G - 4 then
				local t0 = agora(); L:voarAte(self.casa + dir * (G + 6), true, function() return vivo() and agora() - t0 < 5 and raizDe(alvo) ~= nil end, 14); if not vivo() then return end
			end
			L:pousar(vivo, true); return
		end
		if self.E.postura ~= "pe" then self:emPe(vivo) end
		-- primeiro aviso: encara e ruge. Quem mexeu no ovo ou ja bateu nele nao ganha aviso
		if not S.avisou then
			S.avisou = true
			if not (a.motivo == "coleta" or a.motivo == "coletou" or a.motivo == "ataque") then
				L.giroForca = f.giro; L:virarPara(pI, function() return vivo() end); L.giroForca = nil; self:focar(alvo)
				if self:temClipe("Rugido_Ameaca") then self:comportamento("RugidoAmeaca", 2.4, vivo) else self:comportamento("AmeacaNinho", 2.6, vivo) end; S.livre = agora(); return
			end
		end
		if self:golpear(alvo, S) then return end
		local d = plano(pI - L:pos()); local dist = d.Magnitude; local ideal = L.distBoca + 9; local cab = cabeca(self); local ve = limpo(self, cab, pI)
		if agora() < S.livre and S.combo == 0 and dist < ideal + 40 and ve then cercar(self, alvo, S, vivo); return end
		-- ninho gigante de galhos: da a volta por fora, sem pisar nos ovos
		local alvoP = pI
		if cfg.ninhoGrande then
			local de = plano(L:pos() - self.casa); de = de.Magnitude > 1 and de.Unit or dir; local ang = math.atan2(de:Cross(dir).Y, de:Dot(dir))
			alvoP = math.abs(ang) > math.rad(32) and self.casa + CFrame.Angles(0, math.clamp(ang, -math.rad(30), math.rad(30)), 0):VectorToWorldSpace(de) * (G + 4) or self.casa + dir * math.max(G, dIN - ideal)
		end
		local falta = plano(alvoP - L:pos()).Magnitude
		local Rn = L:raioNinho(); local naBeira = Rn ~= nil and ve and dIN < Rn - 2 and plano(L:pos() - self.casa).Magnitude < Rn + 2      -- a pessoa esta no ninho: espera na beira e bate de la
		if not naBeira and ((cfg.ninhoGrande and falta > 9) or (not cfg.ninhoGrande and (dist > ideal + 5 or not ve))) then
			local t0 = agora(); L.velForca = f.vel; L.giroForca = f.giro; farejar(S, alvo, pI)
			local q = (cfg.ninhoGrande or ve) and alvoP or rumo(self, S, pI)
			local ok, por = L:passoChao(q, true, function() return vivo() and agora() - t0 < 0.28 end, cfg.ninhoGrande and 7 or ve and ideal or 7)
			if not ok and por ~= "cancelado" then S.preso = (S.preso or 0) + 1; if not L:contornar(q, true, function() return vivo() and agora() - t0 < 1 end) then task.wait(0.1) end else S.preso = 0 end
			L.velForca, L.giroForca = nil, nil
		else
			local t0 = agora(); while vivo() and agora() - t0 < 0.12 do local dt = RunService.Heartbeat:Wait(); if L:quadro(d.Unit, 0, f.giro, dt, "Preparar_Combate") < 0.1 then break end end
		end
	end
	-- alvo voando, ou dentro do ninho gigante: luta de cima
	-- 28/12 (Wyvern): antes de mergulhar da a volta, abre distancia e ganha altura; voa sempre para a frente
	local function tomarDistancia(self, alvo, S, vivo)
		local L, cfg = self.L, self.cfg; local r = raizDe(alvo); if not r then return end; local V = cfg.voaNaLuta
		local u = plano(L:pos() - r.Position); u = u.Magnitude > 1 and u.Unit or L:frente(); if u:Dot(L:frente()) < -0.6 then u = (u + L:frente():Cross(Vector3.yAxis) * (math.random() < 0.5 and 1 or -1)).Unit end
		local q = r.Position + u * V.longe; local t0 = agora()
		while vivo() and agora() - t0 < 5 do
			local dt = RunService.Heartbeat:Wait(); r = raizDe(alvo); if not r then return end
			local p = L:pos(); local d = plano(q - p); if d.Magnitude < 12 or plano(r.Position - p).Magnitude > V.longe + 10 then break end
			L:_girarPara(d.Unit, cfg.giroVoo * 2, dt); local f = L:frente(); local livre = not workspace:Spherecast(p + Vector3.new(0, 10 * L.k, 0), 11 * L.k, f * 32, L.params)
			local y = math.max(r.Position.Y + V.alto, (L:chaoVoo(p + f * 12) or -1e4) + L.alturaPivo + 14); local vy = livre and math.clamp((y - p.Y) * 1.6, -14, cfg.vSubida) or cfg.vSubida
			local v = livre and cfg.vooVel * math.clamp(0.35 + d.Unit:Dot(f), 0.35, 1) or 0
			L:clipe(vy > 9 and "Subida" or "Voo", true); L.pitch = 0; L:_vel(v); L:_aplicar(p + f * v * dt + Vector3.new(0, vy * dt, 0))
		end
	end
	function lutarNoAr(self, alvo, S, vivo)
		local L = self.L; self:definir("AirCombat"); if not L.noAr then self:emPe(vivo); if not L:decolar(vivo) then task.wait(0.2) end; return end
		local r = raizDe(alvo); local dist = plano(r.Position - L:pos()).Magnitude
		if agora() > (S.rasanteEm or 0) and agora() > S.livre and dist > 30 and dist < self.cfg.caca.rasante.ate and not self:alvoNoAr(alvo) and not self.cfg.ninhoGrande then rasante(self, alvo, S, vivo); return end
		if self.cfg.voaNaLuta and agora() > (S.rasanteEm or 0) and dist <= 40 and not self:alvoNoAr(alvo) and not self.cfg.ninhoGrande then tomarDistancia(self, alvo, S, vivo); return end
		local t0 = agora(); local semSopro = (self.m:GetAttribute("RecargaFim_Sopro") or 0) > workspace:GetServerTimeNow()
		L:perseguirAr(function() local x = raizDe(alvo); return x and x.Position end, function() return vivo() and agora() - t0 < 0.4 end, semSopro and 20 or self.cfg.distCombateAr, self.cfg.caca.velVoo)
		if vivo() then self:golpear(alvo, S) end
	end
	-- longe do ninho sem motivo para cacar: volta, mas batendo em quem esta ao alcance
	local function voltarLutando(self, alvo, a, S, vivo)
		if self:golpear(alvo, S) then return end
		self:definir("ReturnToNest"); if self.E.postura ~= "pe" then self:emPe(vivo) end; local t0 = agora(); self.L.velForca = self:fase().vel
		local ok, por = self:irAoNinho(true, function() return vivo() and not (agora() - t0 > 2 and self:podeAtacar(alvo)) end, self.cfg.distGuarda + 10); self.L.velForca = nil
		if ok or por == "cancelado" then return end
		S.falhas = (S.falhas or 0) + 1; self:registrar(("retorno falhou (%d): %s"):format(S.falhas, tostring(por)))
		if S.falhas >= 3 then S.falhas = 0; if self:semTestemunha() then self:paraCasa() else self:comportamento("AmeacaNinho", 2, vivo) end end
		task.wait(0.3)
	end

	function C:_DefendNest(vivo)
		local S = { combo = 0, tam = 2, livre = 0, rastro = {}, lado = 1 }; self.luta = S
		self:conferirFase(true)
		if self.estadoAnterior == "Sleep" and self.E.postura == "deitado" then      -- acordado por um invasor: ergue a cabeca antes de reagir
			local alvo0 = self:maiorAmeaca(); self.L:soltar(); self.E:Mudar("Descanso"); self:focar(alvo0); local fim = agora() + 0.7
			while agora() < fim do if not vivo() then return end; task.wait(0.1) end
		end
		local ultimoAlvo, ultimoImportante
		while vivo() do
			local alvo, a = self:maiorAmeaca(); if not alvo or a.nivel < 2 then break end
			if alvo ~= ultimoAlvo then ultimoAlvo = alvo; ultimoImportante = eImportante(alvo) end
			local r = raizDe(alvo); if not r then break end
			if self.m:GetAttribute("EmAtaque") then S.batendo = true; durante(self, alvo, S, vivo); continue end
			if S.batendo then fimDoGolpe(self, S) end
			if self:conferirFase() and not self.L.noAr then if self.E.postura ~= "pe" then self:emPe(vivo) end; self:rugirFase(S, vivo); continue end
			local ladrao = self:comOvo(alvo); local pI = r.Position; local dIN, dDN = plano(pI - self.casa).Magnitude, plano(self.L:pos() - self.casa).Magnitude
			local perto = math.max(self.cfg.critica, self.cfg.distGuarda + 12); local cacando = ladrao or (a.persegue and dIN > perto)
			self.m:SetAttribute("IA_Caca", cacando or nil)
			if not ladrao and dIN > (a.pessoal and self.cfg.territorio or self.cfg.perseguicaoMax) + 40 or zonaSegura(pI) then self.ameacas[alvo] = nil; self:registrar("perseguicao interrompida (limite)"); break end
			if not ladrao and dDN > (self.cfg.soNinho and (self.cfg.pertoNinho or 150) or 120) and os.clock() > (self.tRecuo or 0) and (self.m:GetAttribute("Vida") or 1) < (self.m:GetAttribute("VidaMax") or 1) * 0.25 then      -- 29/12: muito ferido e longe do ninho: vai embora se recuperar
				self.tRecuo = os.clock() + 90; self.recua = os.clock() + 12; self.ameacas[alvo] = nil; self.habituado = self.habituado or {}; self.habituado[alvo] = os.clock(); self.aposConfronto = os.clock(); self.recuperado = false; self:registrar("ferido: recua"); break
			end
			local dentroNinho = self.cfg.ninhoGrande and dIN < self.cfg.distGuarda - (self.L.noAr and 4 or 12)
			if (self:alvoNoAr(alvo) or dentroNinho) and (self.L.noAr or self.L:ceuLivre()) then lutarNoAr(self, alvo, S, vivo)
			elseif cacando then cacar(self, alvo, a, S, vivo, ladrao)
			elseif dDN > self.cfg.distGuarda + 95 then voltarLutando(self, alvo, a, S, vivo)
			else lutarNoChao(self, alvo, a, S, vivo) end
			task.wait()
		end
		self.m:SetAttribute("IA_Caca", nil); self.L.velForca, self.L.giroForca, self.L.olhar, self.L.descida = nil, nil, nil, nil
		self.aposConfronto = agora(); self.recuperado = false; self:focar(nil)
		self:talvezVitoria(ultimoAlvo, vivo, ultimoImportante)
	end
end
