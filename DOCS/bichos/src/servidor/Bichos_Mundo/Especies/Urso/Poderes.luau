-- Poderes do Urso (28/12): Golpe Colossal (as patas descem e o chao racha em volta), Rugido Protetor (fortalece quem ele guarda), Carga Selvagem (corre e joga longe) e Fortaleza Viva (cupula que absorve
-- os golpes, dividida com o dono). Passivas: Furia do Protetor (dono com pouca vida perto) e Faro do Protetor (mostra ao dono quem se esconde).
local CS = game:GetService("CollectionService"); local V = Vector3.new; local XZ = V(1, 0, 1)
return function(X)
local C, Est = X.C, X.Est; local G = C.poderes; local IA = X.pega("IA"); local U = IA.util; local W = {}; local agora = U.agora
local function dono(s) local h = s.comp and s:raizDono(); return h and h.Parent, h end
local function golpe(s)
	s:lancar("golpe", "GolpeColossal", false, { clipe = "GolpeColossal", bate = G.golpe.bate, vel = 1.12, solta = 0.4 }, function()
		local c, K = s.c, G.golpe; local o = c.pos; local R = K.raio * math.min(1, c.k / 1.15); s.m:SetAttribute("Impacto", agora()); s.m:SetAttribute("Colossal", agora())
		for _, x in ipairs(s:emArea(o, R, { alto = K.alto, baixo = 5 })) do local f = 1 - (1 - K.minimo) * math.clamp((x[2] - K.cheio) / (K.raio - K.cheio), 0, 1); local res = s:ferir(x[1], C.golpe * K.fator * f, o, {}); if res == "acertou" then Est.devagar(x[1], "abalo", 0.25, 1.5) end end
		task.delay(0.75, function() if s.montada and s.c.acao and s.c.acao.nome == "GolpeColossal" then s.c:largar(0.4) end end)      -- montado: depois do impacto ja pode andar
	end)
end
local function rugido(s)
	s:lancar("rugido", "RugidoProtetor", false, { clipe = "RugidoProtetor", bate = 1, vel = 1.35, solta = 0.35 }, function()
		local K, m = G.rugido, s.m; m:SetAttribute("Rugiu", agora()); m:SetAttribute("ProtegidoAte", agora() + K.dura); s:impulsionar("rugido", 1 + K.vel, K.dura); s.duro = { K.res, os.clock() + K.dura }
		local ch, h = dono(s); if ch and s:longe(h.Position) < K.raio then Est.animar(ch, "Rugido", K.vel, K.dura); Est.proteger(ch, "Rugido", K.dura, K.res) end
		if s.H then for _, o in ipairs(s.H.membros) do if o ~= s and o.papel == "filhote" and s:longe(o.c.pos) < K.raio then o:impulsionar("rugido", 1 + K.vel, K.dura); o.duro = { K.res, os.clock() + K.dura }; o.m:SetAttribute("ProtegidoAte", agora() + K.dura) end end end
	end)
end
local function carga(s, a, dir, alc)                                         -- recua o peso, raspa o chao e parte
	local c = s.c; s.m:SetAttribute("Preparando", "CargaSelvagem"); if a then c:parar(U.raizDe(a).Position) else c:parar(c.pos + (dir or c:frente()) * 40) end; local m = s.montada
	c:agir("CargaInicio", { trava = true, vira = true, vel = m and 1.7 or 1.05, mistura = 0.12, solta = 0.1, tAo = 0.96, ao = function()
		s.m:SetAttribute("Preparando", nil); if not U.vivo(s.m) or s.presoDe or not (s.est == "luta" or s.est == "montado") then return end; local alvo = a and U.vivo(a) and a or nil; local d = alvo and (U.raizDe(alvo).Position - c.pos) * XZ or dir or c:frente(); d = d.Magnitude > 0.5 and d.Unit or c:frente()
		s:investir("carga", alvo, d, { nome = "CargaSelvagem", alcance = alc, impacto = function(x, res) if res == "acertou" and x.Parent and U.raioDe(x) < 2.6 and not x:FindFirstChildOfClass("Humanoid") then Est.empurra(x, c:frente() * 42) end end })
	end })
end
local function largaForte(s, quebrou)
	local F = s.fort; if not F then return end; s.fort = nil; s.c.forte = nil; s.escudo = nil; s.impulsos.fort = nil; s.m:SetAttribute("FortalezaAte", nil); s.m:SetAttribute("Fortaleza", nil); if F.ch then Est.desproteger(F.ch, "Fortaleza") end; if quebrou then s.m:SetAttribute("FortalezaQuebrou", agora()) end
	if U.vivo(s.m) and s.c:livre() then s.c:agir("FortalezaFim", { mistura = 0.2, solta = 0.3 }) end
end
local function fortaleza(s)
	local K, c, m = G.fortaleza, s.c, s.m; s:gasta("fortaleza"); s.rec.fortaleza += K.dura; if s.comp then m:SetAttribute("Pronto_fortaleza", agora() + K.recarga * s.fRec + K.dura) end      -- a recarga conta do fim
	local e = { v = K.reserva * math.min(1, c.k / 1.15), ate = os.clock() + K.dura }; e.mudou = function() m:SetAttribute("Fortaleza", math.max(0, math.ceil(e.v))); local v = m:FindFirstChild("UltimoAgressor") or Instance.new("ObjectValue"); v.Name = "UltimoAgressor"; v.Value = s.ultBateu; v.Parent = m; m:SetAttribute("FortalezaGolpe", agora()); if e.v <= 0.5 then task.defer(largaForte, s, true) end end
	s.fort = { ate = e.ate, e = e }; s.escudo = e; c.forte = true; s:impulsionar("fort", 0.3, K.dura); m:SetAttribute("Fortaleza", math.ceil(e.v)); m:SetAttribute("FortalezaAte", agora() + K.dura); m:SetAttribute("Poder", "FortalezaViva#" .. math.floor(agora() * 10)); c:agir("FortalezaInicio", { trava = true, mistura = 0.2, solta = 0.25, vel = 1.2 })
end
function W.largar(s) if s.est == "morto" or s.est == "caido" or not U.vivo(s.m) then largaForte(s) end end
function W.bater(s, a, dano) return s.furia and os.clock() < s.furia and dano * (1 + C.furia.forca) or dano end
function W.pensar(s, dt)
	local t = os.clock(); if s.fort then if t > s.fort.ate then largaForte(s) else local ch, h = dono(s); if ch and not s.fort.ch and s:longe(h.Position) < G.fortaleza.raio then s.fort.ch = ch; Est.proteger(ch, "Fortaleza", s.fort.ate - t, 0, s.fort.e) end end end
	if not s.comp or t < (s.tPas or 0) then return end; s.tPas = t + 0.5; local ch, h = dono(s); if not ch or s.est == "caido" then return end; local F, hu = C.furia, ch:FindFirstChildOfClass("Humanoid")
	if t > (s.tFuria or 0) and hu and hu.Health > 0 and hu.Health / hu.MaxHealth <= F.limiar and (s:longe(h.Position) < F.alcance or s.montada) then s.tFuria = t + F.recarga; s.furia = t + F.dura; s:impulsionar("furia", 1 + F.vel, F.dura); s.m:SetAttribute("FuriaAte", agora() + F.dura) end
	if t > (s.tFaro or 0) then for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a ~= s.m and a:IsDescendantOf(workspace) and (a:GetAttribute("Invisivel") or a:GetAttribute("Escondido") or a:GetAttribute("Enterrado")) and U.dono(a) ~= s.plr.UserId and s:longe(a:GetPivot().Position) < C.faro.raio + 6 then
		s.tFaro = t + C.faro.recarga; local v = s.m:FindFirstChild("FaroAlvo") or Instance.new("ObjectValue"); v.Name = "FaroAlvo"; v.Value = a; v.Parent = s.m; s.m:SetAttribute("FaroAte", agora() + C.faro.marca); break end end end
end
function W.luta(s, q)                                                        -- o que o selvagem (e o companheiro defendendo) escolhe
	local k = q.k; if s.fort then return false end; local r = U.rng:NextNumber()
	if q.vida < 0.4 and q.db < 22 and not q.caca and s:pronto("fortaleza") then fortaleza(s) return true end
	if q.vida < 0.75 and q.db > 7 and q.db < 30 and not q.caca and r < 0.12 and s:pronto("rugido") then rugido(s) return true end
	if q.db < 7 * k and s:pronto("golpe") and r < (q.caca and 0.08 or 0.3) then golpe(s) return true end
	if q.ve and q.d > (G.carga.de + 6) * k and q.d < G.carga.ate and s:pronto("carga") and q.f > 0.5 and q.t > (s.tLinha or 0) then s.tLinha = q.t + 0.4; if s.c:linhaLivre(q.r.Position) then carga(s, q.a) return true end end
	return false
end
function W.poder(s, n, dir, mov)
	if s.fort and (n == "golpe" or n == "carga") then return false end
	if n == "golpe" then golpe(s) elseif n == "rugido" then rugido(s) elseif n == "fortaleza" then if s.fort then return false end; fortaleza(s)
	elseif n == "carga" then local d, a = s:mira(dir, G.carga.ate, 80); carga(s, a, d, G.carga.alcance) else return false end; return true
end
return W
end
