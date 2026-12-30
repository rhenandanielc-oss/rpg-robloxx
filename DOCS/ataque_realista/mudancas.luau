-- 29/12 lote Ataque realista: {script, trecho antigo, trecho novo}
return {
{"Leao_Mundo.Config","	luta = 0.8, esquiva = 0.15,","	luta = 0.72, esquiva = 0.15,"},
{"Leao_Mundo.Bando",[[if n >= (a:FindFirstChildOfClass("Humanoid") and 1 or 2) or t < (s.tVez or 0)]],[[if n >= 2 or t < (s.tVez or 0)]]},
{"Leao_Mundo.Bando",[[self:investir(a, 2, w) end      -- insistiu: vao dois]],[[self:investir(a, 9, w) end      -- insistiu: 29/12 vai o bando todo (cercam; dois golpeiam de cada vez)]]},
{"Leao_Mundo.Bando",[[function H:solta(s)]],[[-- 29/12 (usuario: "atacar em bando", como na vida real): espalha quem luta em volta do alvo. Devolve para onde ir, quanto falta girar e se este e o da frente
function H:cerco(s, a, R)
	local r = U.raizDe(a); if not r then return nil end; local o0; for _, x in ipairs(self.vezes) do if x.a == a and x.s.est == "luta" and x.s.alvo == a and x.s.m.Parent then o0 = x.s break end end
	local L = {}; for _, o in ipairs(self.membros) do if o.est == "luta" and o.alvo == a then table.insert(L, o) end end; if #L < 2 then return nil end; o0 = o0 or L[1]
	local function ang(o) local q = o.c.pos - r.Position; return math.atan2(q.X, q.Z) end; local a0 = ang(o0); local rel = {}; for _, o in ipairs(L) do rel[o] = o == o0 and 0 or (ang(o) - a0) % (2 * math.pi) end
	table.sort(L, function(x, y) return rel[x] < rel[y] end); local j = table.find(L, s); if not j then return nil end; local g = ((j - 1) / #L * 2 * math.pi - rel[s] + math.pi) % (2 * math.pi) - math.pi; local y = ang(s) + math.clamp(g, -0.8, 0.8)
	return r.Position + V(math.sin(y), 0, math.cos(y)) * R, math.abs(g), s == o0
end
function H:solta(s)]]},
{"Leao_Mundo.IA",[[if d < 44 then local R = 25 * k + 5; c:ir(r.Position + CFrame.Angles(0, 0.7 * s.ladoRod, 0):VectorToWorldSpace(-n) * R, d < R * 0.75 and C.trotar or 9.5) return end end]],[[if d < 44 then local R = 25 * k + 5; local p, g; if H then p, g = H:cerco(s, a, R) end; if p and g < 0.3 and math.abs(d - R) < 6 then c:parar(r.Position) else c:ir(p or r.Position + CFrame.Angles(0, 0.7 * s.ladoRod, 0):VectorToWorldSpace(-n) * R, (p and g > 0.6 or d < R * 0.75) and C.trotar or 9.5) end return end end]]},
{"Leao_Mundo.IA",[[	if vez and s.sub ~= "sai" and solto then]],[[	if H and vez and not caca and s.sub == "vai" and d < 46 and t > (s.tFlanco or 0) then      -- 29/12: um vem pela frente, o outro da a volta
		local p, g, frente = H:cerco(s, a, 20 * k + 6); if p and not frente and g > 0.7 then s.iniFl = s.iniFl or t; if t - s.iniFl < 3 then s.tPerto = t; c:ir(p, C.trotar * 1.25) return end; s.tFlanco = t + 4 end; s.iniFl = nil
	end
	if vez and s.sub ~= "sai" and solto and (not H or H.quemBote == s or t > (H.tBote or 0)) then      -- nunca dois golpes juntos: da tempo de escapar]]},
{"Leao_Mundo.IA",[[if s.comp and s.aoSaltar then s.aoSaltar() end; s:saltar(p, a)]],[[if s.comp and s.aoSaltar then s.aoSaltar() end; if H then H.quemBote, H.tBote = s, t + 1.6 end; s:saltar(p, a)]]},
{"Leao_Mundo.IA",[[s.tPerto = t; s:garrar(mov, a) return end]],[[s.tPerto = t; if H then H.quemBote, H.tBote = s, t + 1.2 end; s:garrar(mov, a) return end]]},
{"Leao_Mundo.IA",[[then s.nSeg += 1; s:golpear(]],[[then s.nSeg += 1; if H then H.quemBote, H.tBote = s, t + 0.9 end; s:golpear(]]},
{"Bufalo_Mundo.Config","	defende = 0.94, defensores = 3,","	defende = 0.87, defensores = 3,"},
{"Bufalo_Mundo.Manada",[[local p; local max = self.ninho and { 70, 50 } or { 135, 105, 75, 50 }]],[[
	do      -- 29/12 (usuario: como na vida real): os novos vao para tras e o adulto que sobra fica entre eles e a ameaca, de frente
		local D = self:defensores(); local guarda; for _, s in ipairs(self.membros) do if s.papel == "comum" and s.est ~= "luta" and not table.find(D, s) then guarda = s end end
		if guarda then
			local function lugar(d) for _, g in ipairs({ 0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2 }) do local q = m + CFrame.Angles(0, g, 0):VectorToWorldSpace(v) * d; local k = self.mapa:perto(q, 12); if k then return self.mapa:pos(k), CFrame.Angles(0, g, 0):VectorToWorldSpace(v) end end end
			local p, u = lugar(46); if p then local i = 0; for _, s in ipairs(self.membros) do if s.est ~= "luta" and not table.find(D, s) then if s == guarda then s:fugir(self:cabe(p - u * 21, 6, s) or p - u * 21, 17) else i += 1; local q = p + V(-u.Z, 0, u.X) * (i % 2 == 0 and 7 or -7); s:fugir(self:cabe(q, 4, s) or q, 16 + 5 * s.op.k) end end end return end
		end
	end
	local p; local max = self.ninho and { 70, 50 } or { 135, 105, 75, 50 }]]},
{"Bufalo_Mundo.IA",[[function E.foge(s)
]],[[function E.foge(s)
	if s.papel == "comum" and s.H and s.H.est == "defesa" and s.H.alvo and s:pode(s.H.alvo) and s:longe(raizDe(s.H.alvo).Position) < 27 then s:atacar(s.H.alvo, true) return end      -- 29/12: chegaram perto dos filhotes
]]},
{"Bichos_Mundo.Base.Territorio",[[if n >= (a:FindFirstChildOfClass("Humanoid") and 1 or 2) or t < (s.tVez or 0)]],[[if n >= (a:FindFirstChildOfClass("Humanoid") and not C.matilha and 1 or 2) or t < (s.tVez or 0)]]},
{"Bichos_Mundo.Base.Territorio",[[function H:solta(s)]],[[-- 29/12 (usuario: "atacar em bando", como na vida real). Config.matilha: vivem juntos, cercam e dois golpeiam (um pela frente, outro da a volta)
function H:cerco(s, a, R)
	local r = U.raizDe(a); if not r then return nil end; local o0; for _, x in ipairs(self.vezes) do if x.a == a and x.s.est == "luta" and x.s.alvo == a and x.s.m.Parent then o0 = x.s break end end
	local L = {}; for _, o in ipairs(self.membros) do if o.est == "luta" and o.alvo == a then table.insert(L, o) end end; if #L < 2 then return nil end; o0 = o0 or L[1]
	local function ang(o) local q = o.c.pos - r.Position; return math.atan2(q.X, q.Z) end; local a0 = ang(o0); local rel = {}; for _, o in ipairs(L) do rel[o] = o == o0 and 0 or (ang(o) - a0) % (2 * math.pi) end
	table.sort(L, function(x, y) return rel[x] < rel[y] end); local j = table.find(L, s); if not j then return nil end; local g = ((j - 1) / #L * 2 * math.pi - rel[s] + math.pi) % (2 * math.pi) - math.pi; local y = ang(s) + math.clamp(g, -0.8, 0.8)
	return r.Position + V(math.sin(y), 0, math.cos(y)) * R, math.abs(g), s == o0
end
function H:chama(a, s) if not C.matilha then return end; for _, o in ipairs(self:adultos()) do if o ~= s and o.est ~= "luta" and o.est ~= "segura" and o.est ~= "morto" and plano(o.c.pos, s.c.pos) < 130 and o:pode(a) then o.raiva[a] = os.clock() + 30; o:atacar(a) end end end      -- um foi, vao todos
function H:solta(s)]]},
{"Bichos_Mundo.Base.Territorio",[[self.tPessoa = t; s:atacar(a, true) return end      -- encarava]],[[self.tPessoa = t; s:atacar(a, true); self:chama(a, s) return end      -- encarava]]},
{"Bichos_Mundo.Base.Territorio",[[self.tPessoa = t; s:atacar(x, true) elseif]],[[self.tPessoa = t; s:atacar(x, true); self:chama(x, s) elseif]]},
{"Bichos_Mundo.Base.Territorio",[[	if not fonte then return end; if U.vivo(s.m) then if novo(s)]],[[	if not fonte or s.est == "recua" and s.t < 1.2 then return end; if U.vivo(s.m) then if novo(s)]]},
{"Bichos_Mundo.Base.Territorio",[[plano(o.c.pos, s.c.pos) < 110 and (C.unidos or novo(s) and o.papel == "mae" or self.ninho and (o.papel == "mae" or o.papel == "macho") and s.papel ~= "comum")]],[[plano(o.c.pos, s.c.pos) < (C.matilha and 170 or 110) and (C.unidos or novo(s) and o.papel == "mae" or (o.papel == "mae" or o.papel == "macho") and s.papel ~= "comum")]]},
{"Bichos_Mundo.Base.Territorio",[[function H:passeio(s) for _ = 1, 40 do]],[[function H:passeio(s)
	local l = C.matilha and s.papel ~= "mae" and self:lider(); if l and l ~= s and U.vivo(l.m) then local q = l.plano and l.plano.p or l.c.pos; for _ = 1, 60 do local p = self.mapa:sorteio(rng, q, 48); if p and plano(p, q) > 13 and Corpo.livreEm(p, 0.1) and not alguem(p, 20) then local ok = true; for _, o in ipairs(self.membros) do if o ~= s and plano(o.c.pos, p) < 14 then ok = false end end; if ok then return p end end end end      -- a matilha anda junto do lider
	for _ = 1, 40 do]]},
{"Bichos_Mundo.Base.Territorio",[[vel = rng:NextNumber() < 0.3 and C.trotar or C.andar } end; return]],[[vel = (rng:NextNumber() < 0.3 or C.matilha and plano(p, s.c.pos) > 60) and C.trotar or C.andar } end; return]]},
{"Bichos_Mundo.Base.Territorio",[[s.presa = a; s.dispara = nil; s.tCorre = t return end end end]],[[s.presa = a; s.dispara = nil; s.tCorre = t
		if C.matilha then for _, o in ipairs(self:adultos()) do if o ~= s and o.est == "vida" and not (self.ninho and o.papel == "mae") and plano(o.c.pos, s.c.pos) < 110 and o:pode(a) then o.tFome = t + 120; o:desperta(); o:postura(nil); o:estado("caca"); o.plano = nil; o.presa = a; o.dispara = nil; o.tCorre = t end end end return end end end]]},
{"Bichos_Mundo.Base.IA",[[	if vez and s.sub ~= "sai" and solto then]],[[	if C.recuo and H and not fuga and not s.comp and q.vida < C.recuo and t > (s.tRecuo or 0) and s:podeRecuar() then s.tRecuo = t + 90; s:estado("recua"); s.alvo = a; s.gRec = 0 return end      -- 29/12: cacador sozinho muito ferido, longe do ninho
	local junto = C.matilha and H; if junto and vez and not fuga and s.sub == "vai" and d < 46 and t > (s.tFlanco or 0) then local p, g, frente = H:cerco(s, a, (B.pega * 1.7) * k + raioDe(a) + 2); if p and not frente and g > 0.7 then s.iniFl = s.iniFl or t; if t - s.iniFl < 3 then s.tPerto = t; c:ir(p, C.trotar * 1.4) return end; s.tFlanco = t + 4 end; s.iniFl = nil end
	if vez and s.sub ~= "sai" and solto and (not junto or H.quemBote == s or t > (H.tBote or 0)) then]]},
{"Bichos_Mundo.Base.IA",[[		if X.Poderes.luta(s, q) then s.tPerto = t; return end]],[[		if X.Poderes.luta(s, q) then s.tPerto = t; if junto then H.quemBote, H.tBote = s, t + 1.6 end return end]]},
{"Bichos_Mundo.Base.IA",[[and f > 0.66 then s.nSeg += 1; s:golpear(]],[[and f > 0.66 then s.nSeg += 1; if junto then H.quemBote, H.tBote = s, t + 0.9 end; s:golpear(]]},
{"Bichos_Mundo.Base.IA",[[* k + raioDe(a) + 3; local ang = math.atan2(-n.X, -n.Z)]],[[* k + raioDe(a) + 3; if junto and s.sub ~= "sai" then local p, g = H:cerco(s, a, raio + 3); if p then if g < 0.3 and math.abs(d - raio - 3) < 4 then c:parar(r.Position) else c:ir(p, g > 0.6 and C.trotar or C.velRonda or C.andar * 1.8) end return end end; local ang = math.atan2(-n.X, -n.Z)]]},
{"Bichos_Mundo.Base.IA",[[function E.esconde(s) ]],[[function M:podeRecuar() local H = self.H; if self.papel ~= "mae" then return true end; if H.ninho and self:longe(H.ninho.c0) < 130 then return false end; for _, o in ipairs(H.membros) do if o.papel == "filhote" and vivo(o.m) then return false end end; return true end
function E.recua(s)                                                          -- 29/12: ferido, afasta-se para se recuperar; seguido, vira e luta
	local a, c = s.alvo, s.c; if not c:livre() and c.acao.trava then return end; if not s:pode(a) or s.t > 22 then s:voltar(); s.tCalma = os.clock() + 25 return end
	local v = (c.pos - raizDe(a).Position) * XZ; local d = v.Magnitude; if s.t > 3 and d < 24 then s:atacar(a) return end; if d > 95 then s:voltar(); s.tCalma = os.clock() + 25 return end
	if c.preso > 1.2 then c.preso = 0; s.gRec = s.gRec > 0 and -1.1 or 1.1 end; v = d > 0.5 and v.Unit or c:frente(); c:ir(c.pos + CFrame.Angles(0, s.gRec or 0, 0):VectorToWorldSpace(v) * 34, C.correr * 0.9)
end
function E.esconde(s) ]]},
{"Bichos_Mundo.Especies.LoboArtico.Config",[[	grupo = { { corpo = "Adulto", k = 1.1, papel = "mae", vida = 400, dano = 1, res = 0.05 } },]],[[	matilha = true, unidos = true,      -- 29/12 (usuario: como na vida real): alcateia de 4 por toca (antes um so)
	grupo = { { corpo = "Adulto", k = 1.1, papel = "mae", vida = 400, dano = 1, res = 0.05 }, { corpo = "Adulto", k = 1.05, papel = "comum", vida = 400, dano = 1, res = 0.05 }, { corpo = "Adulto", k = 1.01, papel = "comum", vida = 400, dano = 1, res = 0.05 }, { corpo = "Adulto", k = 0.97, papel = "comum", vida = 400, dano = 1, res = 0.05 } },]]},
{"Bichos_Mundo.Especies.Urso.Config","	luta = 0.9, esquiva = 0,","	recuo = 0.25, luta = 0.9, esquiva = 0,"},
{"Bichos_Mundo.Especies.Cerbero.Config","	grupo = { { corpo","	recuo = 0.25, grupo = { { corpo"},
{"Escorpiao_Mundo.Territorio",[[	if self.ninho and (s.papel == "mae" or s.papel == "macho") then for]],[[	if s.papel == "mae" or s.papel == "macho" then for]]},
{"Basilisco_Mundo.IA",[[	if longe or c.boia and not c.nada then s:voltar() return end;]],[[	if not s.mae and not caca and not s.comp and not s.some and s.m:GetAttribute("Vida") < s.m:GetAttribute("VidaMax") * 0.25 and t > (s.tRecuo or 0) then s.tRecuo = t + 90; s:estado("recua"); s.alvo = a; s.gRec = 0 return end      -- 29/12: muito ferido, afasta-se
	if longe or c.boia and not c.nada then s:voltar() return end;]]},
{"Basilisco_Mundo.IA",[[function E.luta(s, dt)]],[[function E.recua(s)                                                          -- 29/12: ferido, afasta-se para se recuperar; seguido, vira e luta
	local a, c = s.alvo, s.c; if not c:livre() and c.acao.trava then return end; if not (a and s:pode(a)) or s.t > 22 then s:voltar() return end
	local v = (c.pos - raizDe(a).Position) * XZ; local d = v.Magnitude; if s.t > 3 and d < 20 then s:atacar(a) return end; if d > 85 then s:voltar() return end
	if c.preso > 1.2 then c.preso = 0; s.gRec = s.gRec > 0 and -1.1 or 1.1 end; v = d > 0.5 and v.Unit or c:frente(); c:ir(c.pos + CFrame.Angles(0, s.gRec or 0, 0):VectorToWorldSpace(v) * 30, 20)
end
function E.luta(s, dt)]]},
{"Basilisco_Mundo.IA",[[	if self.est ~= "luta" and fonte and self:pode(fonte) then if]],[[	if self.est ~= "luta" and not (self.est == "recua" and self.t < 1.2) and fonte and self:pode(fonte) then if]]},
{"Basilisco_Mundo.IA",[[	if e ~= "luta" and t > (self.tVe or 0) then]],[[	if e ~= "luta" and e ~= "recua" and t > (self.tVe or 0) then]]},
{"IA_Dragao.Luta",[[			local dentroNinho = self.cfg.ninhoGrande]],[[			if not ladrao and dDN > (self.cfg.soNinho and (self.cfg.pertoNinho or 150) or 120) and os.clock() > (self.tRecuo or 0) and (self.m:GetAttribute("Vida") or 1) < (self.m:GetAttribute("VidaMax") or 1) * 0.25 then      -- 29/12: muito ferido e longe do ninho: vai embora se recuperar
				self.tRecuo = os.clock() + 90; self.ameacas[alvo] = nil; self.habituado = self.habituado or {}; self.habituado[alvo] = os.clock(); self.aposConfronto = os.clock(); self.recuperado = false; self:registrar("ferido: recua"); break
			end
			local dentroNinho = self.cfg.ninhoGrande]]},
{"CrocodiloMapa_Servidor",[[local function passo()]],[[-- 29/12 (usuario: como na vida real): briga na agua atrai ate 2 crocodilos de perto
local function atrai(m)
	local nome = m:GetAttribute("IAAlvo"); local ch; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character and pl.Character:GetFullName() == nome then ch = pl.Character end end; local h = ch and ch:FindFirstChild("HumanoidRootPart"); if not h or ch:GetAttribute("Protegido") then return end
	local n = 0; for x in pairs(crocs) do if x ~= m and x:GetAttribute("IAAlvo") == nome then n += 1 end end
	for x, o in pairs(crocs) do
		if n >= 2 then return end
		if x ~= m and x.Parent and not o.dorme and not x:GetAttribute("Incapacitado") and not x:GetAttribute("IAAlvo") and x:GetAttribute("EstadoChao") == "agua" and not o.raiz.Name:find("Ninho") and os.clock() > (o.tAjuda or 0) and ((x:GetPivot().Position - h.Position) * Vector3.new(1, 0, 1)).Magnitude < 90 and o.M.IA and o.M.IA.alarme then
			o.tAjuda = os.clock() + 40; if o.M.IA.alarme(ch, h.Position, 14) == "ok" then n += 1 end
		end
	end
end
local function passo()]]},
{"CrocodiloMapa_Servidor",[[			c.dorme = false; m:SetAttribute("Dormindo", nil); c.M.IA.retomar()
		end
	end]],[[			c.dorme = false; m:SetAttribute("Dormindo", nil); c.M.IA.retomar()
		end
		if not c.dorme and m:GetAttribute("IAAlvo") and m:GetAttribute("EstadoChao") == "agua" then atrai(m) end
	end]]},
}
