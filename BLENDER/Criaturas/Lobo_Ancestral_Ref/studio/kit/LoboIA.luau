-- LoboIA (ModuleScript filho de ServerScriptService.LoboAncestral_Kit.LoboKit_Servidor) - IA ESTRATEGICA do Lobo Ancestral,
-- PROTOTIPO no place isolado Testes-loboancestral (19/11/2026). Fonte: BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/LoboIA.luau.
-- NAO integrada ao jogo principal. Todos os numeros em ConfigKitLobo.IA_Lobo sao [PROPOSTA]/[A TESTAR].
--
-- Principios adaptados da IA dos dragoes (src/ServerScriptService/IA_Dragao/Cerebro, Locomotor; Combate_Dragao_Servidor;
-- duelo tatico de teste 09/11), SEM copiar voo, distancias nem regras de ninho:
--   * memoria de ameaca por alvo (nivel, motivo, ultima posicao, tempo) com esquecimento (lembrar) e investigacao da ultima
--     posicao de quem sumiu; troca de alvo so com vantagem clara (histerese);
--   * planos com tempo minimo (sem tremer entre planos); interrupcao imediata so por motivo urgente (ataque anunciado,
--     vida critica, alvo invalido/protegido);
--   * escolha de golpe por condicoes REAIS (alcance ate a superficie, cone, linha de visao, corredor livre, chao do pouso,
--     energia, recarga), com peso + pequena variacao REGISTRADA; todo bloqueio vai para o log com o motivo;
--   * locomocao ancorada por PivotTo na velocidade de cada clipe (sem patinar), sempre para a FRENTE com giro limitado por
--     marcha (sem deslizar de lado); giro grande parado = clipes VirarE/D; desvio de obstaculo por sondas;
--   * frequencia de decisao menor sem jogador por perto.
-- Separacao: PERCEPCAO/AMEACA -> PLANO -> LOCOMOCAO (Heartbeat) -> EXECUCAO (mesmas funcoes do jogador: K.acaoIA ->
-- ACOES do kit, com podeUsar/energia/recarga/alcance/protecoes validados no servidor, inclusive no impacto).
-- Lobo do DONO: nao usa esta IA (comportamento de seguir inalterado). Liga com L.ia = {v2 = true, posto = Vector3}.
local RS = game:GetService("RunService")
local Players = game:GetService("Players")

local M = {}
local A, CFG, P, G               -- api do kit, config, IA_Lobo, IA_Guardiao (gatilhos/coleira ja documentados)
local V                          -- 10/12: VidaSelvagem
local AL                         -- 11/12: Alcateia
local SV, DF, PS                 -- 14/12: Selvagem, Defesa, Passeio (lote "Lobos vivos na floresta e ovo")
local RV                          -- 14/12: vida no Refugio (lote "Refugio da Floresta r160")
local function livreMov(L) return L.estado == "Livre" or (L.estado == "Refugio" and L.vidaRefugio ~= nil) end   -- guardado e vivo no Refugio
local function vivoIA(L) return A.vivo(L) and livreMov(L) end
local VIDACLIPE = {Beber = true, UivoEmPe = true, Comer = true, Observar = true, OlharTras = true, Uivo = true, UivoSentado = true, Sentar = true, LevantarSentado = true, Cavar = true, Bote = true,
	Saudacao = true, ConviteBrincar = true, PulinhoBrincar = true, PerseguirRabo = true, RolarBarriga = true}   -- 20/12
local O_CURVA = CFrame.new(0, 0, -2.196)   -- gira em volta do meio do corpo (mesmo centro das curvas do Blender)

local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local folgaCapsulas
local function angAssinado(de, para)      -- + = para a esquerda
	if de.Magnitude < 1e-3 or para.Magnitude < 1e-3 then return 0 end
	de, para = de.Unit, para.Unit
	return math.atan2(de:Cross(para).Y, de:Dot(para))
end
local function entre2(f) return f[1] + math.random() * (f[2] - f[1]) end
local function girar(v, ang) return CFrame.Angles(0, ang, 0):VectorToWorldSpace(v) end

-- ------------------------------------------------------------------ utilidades de log
local function rc(L, n) local r = L.recargas[n]; local s = r and (r - os.clock()) or 0; return s > 0 and string.format("%.1f", s) or "0" end
local function status(L)
	return string.format("vida %.0f en %.0f rc[S %s I %s U %s M %s G %s]", L.vida, L.energia, rc(L, "SaltoPredatorio"), rc(L, "Investida"),
		rc(L, "UivoAncestral"), rc(L, "Mordida"), rc(L, "Garra"))
end
local function logIA(L, s) A.logc("IA", L, s) end

-- ------------------------------------------------------------------ PERCEPCAO / AMEACA
-- Gatilhos = os do guardiao ja documentados (IA_Guardiao): perto (<= raioAmeaca), aproximando (>= aproximacao studs/s ate
-- raioAlerta) ou atacou o lobo. Percebido ate raioAlerta sem gatilho = so ALERTA (olha, rosna; nao ataca).
-- [PROPOSTA] lobo sem dono ignora outro lobo sem dono (mesma especie) a menos que seja atacado por ele: nao ha regra de
-- alcateia; evita agressao gratuita entre guardioes.
local function ehLoboSelvagem(m) local x = A.lobos[m]; return x ~= nil and x.dono == nil end
-- 11/12: presas (so fogem; regra 19). Nunca sao ameaca: viram alvo so pela caca da alcateia.
local PRESAS = {Cervo = true, CervoDoBosque = true, Lebre = true, JavaliSilvestre = true}
local function ehPresa(m) return m:GetAttribute("Presa") == true or (PRESAS[m:GetAttribute("Especie") or ""] == true and (m:GetAttribute("DonoUserId") or 0) == 0) end
M.ehPresa = ehPresa
local cavaleiroDe                         -- 23/12: definida mais abaixo (lote montado)
-- 26/12 lote "Ninhos dificeis": alarme do ninho (I.alarme = {alvo, ate, lim}): quem levou o ovo e cacado mais longe e sem precisar ser visto
local function alarmeDe(I) local x = I.alarme; if x and os.clock() < x.ate and x.alvo.Parent then return x end; I.alarme = nil; return nil end
-- ladrao correndo: a alcateia toda corre atras como atras de uma presa (sem esperar a vez nem frear); alcancou, luta normal
local function cacaLadrao(I, a, dist) local x = alarmeDe(I); return x ~= nil and x.alvo == a and (dist > 14 or A.velAlvo(a).Magnitude > 7) end
local function limiteDe(I) local x = alarmeDe(I); return x and x.lim or (I.lim or (G.coleira + G.raioAmeaca)) end
local function ameacaDe(L, I, a, agora, piv)
	if not A.alvoPermitido(L, a) then return nil end
	-- 23/12 lote equilibrio: o golpe do lobo montado conta como ataque do CAVALEIRO (antes o selvagem mordido "desistia")
	local atacou = L.atacadoPor and (L.atacadoPor.alvo == a or (L.atacadoPor.alvo and cavaleiroDe(L.atacadoPor.alvo) == a)) and agora < L.atacadoPor.ate
	-- ameaca PESSOAL (quem atacou o lobo): continua inimiga enquanto for vista e estiver no territorio (como "pessoal" no
	-- Cerebro dos dragoes); antes expirava 6 s apos o ultimo golpe e o lobo "esquecia" um rival a 4 studs (duelo 19/11)
	local pessoal = I.ameacas[a] and I.ameacas[a].pessoal
	if ehLoboSelvagem(a) and not L.dono then return nil end                      -- 10/12 (regra 19): lobos selvagens nao brigam entre si
	if not L.dono and A.ehLobo(a) and not atacou and not pessoal then return nil end   -- lobo de jogador: so revida
	if ehPresa(a) and not L.dono and not atacou then return nil end              -- 11/12
	if not A.visao(L, a) then return nil end
	local _, dPosto = A.pontoProximo(a, I.posto)
	if dPosto > limiteDe(I) then return nil end          -- fora do territorio: nao vira ameaca (nem pisca no log)
	local c, dist = A.pontoProximo(a, piv)
	local aprox = dist > 0.1 and A.velAlvo(a):Dot(flat(piv - c).Unit) or 0
	if atacou then return 3, "atacou o lobo", c, dist, true end
	if pessoal then return 3, "rival em luta", c, dist, true end
	-- 14/12 (decisao do usuario): selvagem ve um JOGADOR ate ataqueRaio -> corre e morde, sem aviso
	if SV and SV.ligado and not L.dono and dist <= SV.ataqueRaio and Players:GetPlayerFromCharacter(a) then return 2, string.format("viu jogador a %.1f", dist), c, dist end
	-- 23/12 (decisao do usuario, regra 19): animal de OUTRA especie no territorio e atacado como uma pessoa (selvagem ou de jogador;
	-- lobos e presas ja sairam acima)
	if SV and SV.ligado and not L.dono and dist <= SV.ataqueRaio and a:GetAttribute("Criatura") == true and not A.ehLobo(a) then return 2, string.format("viu %s (outra especie) a %.1f", tostring(a:GetAttribute("Especie") or a.Name), dist), c, dist, true end   -- 23/12 r2: PESSOAL = a alcateia toda ajuda e nao esquece enquanto estiver no territorio (antes so 1 lobo lutava e "sumiu" em 8 s)
	if dist <= G.raioAmeaca then return 2, string.format("perto %.1f", dist), c, dist end
	if dist <= G.raioAlerta and aprox >= G.aproximacao then return 2, string.format("aproximando %.1f studs/s a %.1f", aprox, dist), c, dist end
	if dist <= G.raioAlerta then return 1, string.format("observado a %.1f", dist), c, dist end
	return nil
end
-- 23/12 lote "Alcateia contra quem esta montado": cavaleiro + lobo montado = UM alvo so (o cavaleiro). Antes cada selvagem
-- trocava de alvo entre os dois (viu/perdeu alternando) e a alcateia nao se coordenava. O golpe continua indo no lobo
-- montado quando ele esta ao alcance (regra aprovada em 07/12: montariaPrioritaria no servidor).
cavaleiroDe = function(a)
	if not A.lobos[a] then return a end
	local f = a:GetAttribute("FaseMontaria"); if f ~= "montado" and f ~= "subindo" then return a end
	local plr = Players:GetPlayerByUserId(a:GetAttribute("CavaleiroUserId") or 0)
	local ch = plr and plr.Character
	return (ch and ch.Parent and ch:FindFirstChildOfClass("Humanoid")) and ch or a
end
local function montariaDoCav(a)            -- personagem montado -> o lobo em que ele esta (corpo de verdade do alvo)
	local plr = a and Players:GetPlayerFromCharacter(a); if not plr then return nil end
	for m in pairs(A.lobos) do if m:GetAttribute("CavaleiroUserId") == plr.UserId and cavaleiroDe(m) == a then return m end end
end
local function atualizarAmeacas(L, I, agora, piv)
	-- atacante fora da percepcao (atras): vira ALERTA na posicao dele (investiga), nao ataque cego
	if L.atacadoPor and agora < L.atacadoPor.ate and L.atacadoPor.alvo and L.atacadoPor.alvo.Parent and not L.percebidos[L.atacadoPor.alvo] and not L.percebidos[cavaleiroDe(L.atacadoPor.alvo)] then
		local a = cavaleiroDe(L.atacadoPor.alvo)   -- 23/12: lobo montado -> o cavaleiro
		if A.alvoPermitido(L, a) then
			local c = A.centro(a)
			local e = I.ameacas[a] or {nivel = 0, inicio = agora}; I.ameacas[a] = e
			if c then e.ultimaPos = c end
			if e.nivel < 1 or agora - (e.t or 0) > 1 then e.nivel = math.max(e.nivel, 1); e.motivo = "atacou fora da visao"; e.t = agora end
		end
	end
	do local x = alarmeDe(I)
		if x and A.alvoValido(x.alvo) and A.alvoPermitido(L, x.alvo) then
			local a = cavaleiroDe(x.alvo); local e = I.ameacas[a] or {nivel = 0, inicio = agora}; I.ameacas[a] = e
			local c = A.pontoProximo(a, piv); if e.nivel < 3 then logIA(L, "ALARME DO NINHO: persegue " .. a.Name) end
			e.nivel, e.motivo, e.pessoal, e.autorizado, e.t, e.visto = 3, "levou o ovo", true, true, agora, agora
			e.ultimaPos = c or e.ultimaPos; e.dist = c and flat(piv - c).Magnitude or e.dist
		end
	end
	local vistosC = {}
	for a0 in pairs(L.percebidos) do
		local a = cavaleiroDe(a0)
		if vistosC[a] then continue end
		vistosC[a] = true
		local nivel, motivo, c, dist, pessoal = ameacaDe(L, I, a, agora, piv)
		if nivel then
			local e = I.ameacas[a]
			if not e then e = {nivel = 0, inicio = agora}; I.ameacas[a] = e end
			if pessoal then e.pessoal = true end
			if nivel > e.nivel then logIA(L, string.format("AMEACA %s nivel %d (%s)", a.Name, nivel, motivo)) end
			-- 10/12: com o aviso, quem ainda nao insistiu e sai de perto volta a ser so observado (deixado em paz)
			if V.aviso and not e.pessoal and not e.autorizado and dist > G.raioAmeaca + V.avisoFolga then nivel = 1; e.nivel = math.min(e.nivel, 1) end
			e.nivel = math.max(e.nivel, nivel); e.motivo = (nivel >= e.nivel) and motivo or e.motivo
			e.t = agora; e.visto = agora; e.ultimaPos = c; e.dist = dist
		end
	end
	-- esquecimento / invalidacao
	local passar = {}                       -- 23/12: ameaca no lobo montado passa para o cavaleiro (antes: esquecia e desistia)
	for a, e in pairs(I.ameacas) do
		local motivo = nil
		if not a.Parent or not A.alvoValido(a) then motivo = "morto/removido"
		else
			local pr = A.protegido(L, a); if pr then motivo = "protegido (" .. pr .. ")" end
			local _, dPosto = A.pontoProximo(a, I.posto)                 -- coleira medida ate a SUPERFICIE (alvo grande)
			if not motivo and dPosto > limiteDe(I) then motivo = "saiu da coleira"; if I.alarme and I.alarme.alvo == a then I.alarme = nil end end
			if not motivo and cavaleiroDe(a) ~= a then table.insert(passar, {a, e}); continue end
			-- 23/12 lote "Alcateia contra quem foge": o que um da alcateia ve, os outros sabem (quem corta pela frente fica de costas)
			if not motivo and I.bando and AL and AL.ligado and agora - (e.t or 0) > 1 then
				local mont = montariaDoCav(a)
				for _, x in ipairs(I.bando.m) do if x ~= L and A.vivo(x) and x.percebidos and (x.percebidos[a] or mont and x.percebidos[mont]) then e.t = agora; e.ultimaPos = A.centro(a) or e.ultimaPos; break end end
			end
			if not motivo and agora - (e.t or 0) > P.lembrarSeg then motivo = "sumiu (sem ver ha " .. P.lembrarSeg .. " s)" end
		end
		if motivo then
			I.ameacas[a] = nil
			logIA(L, string.format("esqueceu %s: %s", a.Name or "?", motivo))
			if motivo:find("sumiu") and e.ultimaPos and e.nivel >= 1 then I.investigar = {pos = e.ultimaPos, ate = agora + P.investigarJanela, nome = a.Name} end
			if I.alvo == a then I.alvo = nil; I.perdeuPor = motivo end
		end
	end
	for _, p in ipairs(passar) do
		local a, e = p[1], p[2]; local cav = cavaleiroDe(a); I.ameacas[a] = nil
		local ec = I.ameacas[cav]
		if ec then ec.nivel = math.max(ec.nivel, e.nivel); ec.pessoal = ec.pessoal or e.pessoal; ec.t = math.max(ec.t or 0, e.t or 0); ec.ultimaPos = ec.ultimaPos or e.ultimaPos
		else I.ameacas[cav] = e end
		if I.alvo == a then I.alvo = cav end
		logIA(L, string.format("ameaca em %s passa para o cavaleiro %s (nivel %d)", a.Name, cav.Name, e.nivel))
	end
end
-- alvo = maior nivel; empate -> mais perto. Histerese: so troca com vantagem (nivel maior ou 6 studs mais perto).
local function escolherAlvo(L, I)
	local melhor, ms = nil, -math.huge
	for a, e in pairs(I.ameacas) do
		if e.nivel >= 2 then
			local s = e.nivel * 100 - (e.dist or 50)
			if I.multi then                                                       -- 23/12 lote "Lobo contra alcateia": quem morde o dono; senao, o mesmo ate cair
				local MU = P.multi; local t = L.mordeuDono and L.mordeuDono[a]; local x = A.lobos[a]
				if t and os.clock() - t < MU.mordeuSeg then s += MU.pesoDono end
				if a == I.evita and os.clock() < I.evitaAte then s -= 250 end
				-- 24/12 revisao: derrubado e fraco (o lobo do dono so vigia, nao morde quem esta no chao): vai nos que ainda lutam
				if a:GetAttribute("Caido") and (a:GetAttribute("CaidoAte") or 0) > workspace:GetServerTimeNow()
					and (a:GetAttribute("Vida") or 0) / math.max(a:GetAttribute("VidaMax") or CFG.Vida, 1) <= CFG.Controle.finalizar.vidaAlvoMax then s -= 500 end
				if a == I.alvo then s += MU.pesoMesmo + (os.clock() - (I.alvoDesde or 0) < MU.seguraSeg and 100 or 0) end
				if x and x.ia and x.ia.plano == "Desistir" and (e.dist or 0) > 10 then s -= 150 end      -- ja fugiu: antes os que ainda lutam
			elseif a == I.alvo then s += 6 end
			if s > ms then melhor, ms = a, s end
		end
	end
	if melhor ~= I.alvo then
		logIA(L, melhor and string.format("alvo -> %s (%s)", melhor.Name, I.ameacas[melhor].motivo) or "sem alvo de combate")
		I.alvo = melhor; I.golpesTrocados = 0; I.alvoDesde = os.clock()
	end
	return melhor
end

-- ------------------------------------------------------------------ ataque ANUNCIADO do alvo (para esquivar/recuar)
-- Fontes: (1) outro lobo do kit (estado do servidor); (2) atributo EmAtaque (convencao do combate dos dragoes; o kit do
-- Lobo tambem publica EmAtaque nos proprios golpes). So conta se o alvo estiver de frente para o lobo e perto.
local GOLPES = {Mordida = true, Garra = true, Investida = true, SaltoPredatorio = true}
local function ataqueAnunciado(L, a, dist)
	local x = A.lobos[a]
	local anun = nil
	if x then
		if GOLPES[x.estado] then anun = x.estado elseif x.basicoAte and os.clock() < x.basicoAte then anun = "golpe andando" end
	end
	local em = a:GetAttribute("EmAtaque"); if not anun and em and em ~= "" and em ~= false then anun = tostring(em) end
	if not anun then return nil end
	local cf = a:IsA("Model") and a:GetPivot(); if not cf then return nil end
	local paraMim = flat(L.modelo:GetPivot().Position - cf.Position)
	if paraMim.Magnitude < 0.1 then return anun end
	if flat(cf.LookVector).Unit:Dot(paraMim.Unit) < P.esquiva.frente then return nil end
	if dist > P.esquiva.dist then return nil end
	return anun
end

-- ------------------------------------------------------------------ LOCOMOCAO (Heartbeat; so vale com L.estado Livre)
-- I.mov = {marcha, ponto, parar, olhar?}. Anda sempre para a frente; giro limitado por marcha (P.giro, graus/s) em volta do
-- meio do corpo; Andar usa a mistura reta+curva aprovada (AndarCurvaE/D). Erro > P.virarParado com o lobo parado = VirarE/D.
-- Chao: raycast por quadro (altura do pivo mantida) com desnivel maximo por passo. Obstaculo: sondas a frente (+-35, +-70 graus).
-- capsula do corpo no plano: da anca (pivo - P.capsula.tras) ao focinho (pivo + P.capsula.frente), raio P.capsula.raio
local function segCorpo(cf, e) local f = flat(cf.LookVector).Unit; local o = flat(cf.Position); return o - f * P.capsula.tras * e, o + f * P.capsula.frente * e end
local function distMin(L) return P.distMin * (L.esc or 1) end                  -- 20/12: focinho no tamanho da idade (antes o Jovem parava longe e nao mordia)
-- 26/12 lote "Pedras novas e ninhos certos": lobo CALMO nao passa por dentro do ninho (na briga sobe na coroa: ver CanQuery no LoboKit_Servidor)
local NIN = {c = {t = -math.huge}}
NIN.em = function()
	local c = NIN.c
	if os.clock() - c.t > 5 then c.t = os.clock(); local n = workspace:FindFirstChild("Ninho_LoboAncestral"); c.p = nil; if n then local cf, s = n:GetBoundingBox(); c.p = flat(cf.Position); c.r = math.max(s.X, s.Z) / 2 end end
	return c.p, c.r
end
NIN.fora = function(p, e)                               -- destino dentro do ninho vai para a borda, com o focinho do lado de fora
	local np, nr = NIN.em(); if not np then return p end
	local o = flat(p) - np; local lim = nr + (P.capsula.frente + P.capsula.raio) * e + 0.4
	if o.Magnitude >= lim then return p end
	local q = np + (o.Magnitude > 0.1 and o.Unit or Vector3.xAxis) * lim; return Vector3.new(q.X, p.Y, q.Z)
end
local function distPS(p, a, b) local ab = b - a; local t = math.clamp((p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1); return (p - (a + ab * t)).Magnitude end
folgaCapsulas = function(cfA, cfB, eA, eB)
	local a0, a1 = segCorpo(cfA, eA); local b0, b1 = segCorpo(cfB, eB); local m = math.huge
	for i = 0, 6 do local u = i / 6; m = math.min(m, distPS(a0:Lerp(a1, u), b0, b1), distPS(b0:Lerp(b1, u), a0, a1)) end
	return m - (eA + eB) * P.capsula.raio
end
-- 23/12 lote "Alcateia contra pessoa": dois da mesma alcateia EM BRIGA um dentro do outro (parado rosnando, girando, golpe):
-- afasta os dois pela metade a cada quadro (fora do bote); antes um entrava no outro e ficavam ate 3 s assim
local function separarAlcateia(dt)
	for _, L in pairs(A.lobos) do
		local I = L.ia; local B = I and I.bando
		if B and I.alvo and not L.dono and not L.montada and A.vivo(L) then
			local iL = table.find(B.m, L) or 0
			local boteL = L.estado == "Investida" or L.estado == "SaltoPredatorio"
			for k, x in ipairs(B.m) do
				local boteX = x.estado == "Investida" or x.estado == "SaltoPredatorio"
				if k > iL and A.vivo(x) and x.ia and x.ia.alvo and not (boteL and boteX) then      -- no bote: so o OUTRO sai do caminho
					local cA, cB = L.modelo:GetPivot(), x.modelo:GetPivot(); local eA, eB = L.esc or 1, x.esc or 1
					local f = folgaCapsulas(cA, cB, eA, eB)
					if f < -P.folgaPiso then
						local sep = flat(cA.Position + flat(cA.LookVector).Unit * 2.6 * eA - cB.Position - flat(cB.LookVector).Unit * 2.6 * eB)
						if sep.Magnitude < 0.1 then sep = Vector3.new(-cA.LookVector.Z, 0, cA.LookVector.X) end
						local d = sep.Unit * math.min(-f / 2 + 0.05, AL.separaVel * dt)
						if boteX then d *= 2; L.modelo:PivotTo(cA + d) elseif boteL then d *= 2; x.modelo:PivotTo(cB - d)
						else L.modelo:PivotTo(cA + d); x.modelo:PivotTo(cB - d) end
					end
				end
			end
		end
	end
end
local function folgaAlvo(cfA, a, eA)       -- 22/12 lote "Selvagem contra pessoa": pessoa = coluna de raio 1; lobo = capsula
	local x = A.lobos[a]; if x then return folgaCapsulas(cfA, a:GetPivot(), eA, x.esc or 1) end
	local m = montariaDoCav(a); local xm = m and A.lobos[m]; if xm then return folgaCapsulas(cfA, m:GetPivot(), eA, xm.esc or 1) end   -- 23/12 r2: montado = o corpo do lobo dele
	local a0, a1 = segCorpo(cfA, eA)
	if not Players:GetPlayerFromCharacter(a) then return distPS(flat(A.pontoProximo(a, cfA.Position)), a0, a1) - eA * P.capsula.raio - 0.3 end   -- 23/12 lote "outra especie": bicho grande (urso) = SUPERFICIE, nao coluna no pivo
	return distPS(flat(a:GetPivot().Position), a0, a1) - eA * P.capsula.raio - 1
end
local function bloqueado(L, pos, dir, alcance)
	local o = pos + Vector3.new(0, L.nadando and CFG.Nado.calado + 1 or 3.2, 0)      -- 10/12: nadando olha por cima da agua
	local alvoM = L.ia and L.ia.alvo; local montM = alvoM and montariaDoCav(alvoM)    -- 23/12 r2: o lobo em que o alvo esta montado tambem e "corpo do alvo" (antes travava a roda e o selvagem mordia parado)
	local hit = workspace:Raycast(o, dir * alcance, A.filtroMov(L, alvoM and (montM and {alvoM, montM} or {alvoM}) or nil))   -- o alvo nao e obstaculo
	if hit then return true, hit.Instance.Name end
	-- o proprio alvo tambem e obstaculo, mas so a curta distancia (sonda menor que distMin): o lobo encosta o focinho
	-- e nao atravessa o corpo ao contornar/flanquear
	local alvo = L.ia and L.ia.alvo
	-- 19/11: a sonda do corpo do alvo so vale indo NA DIRECAO dele (antes travava ate as saidas: impasse encostado)
	if alvo and alvo.Parent and not (not L.dono and (ehPresa(alvo) or cacaLadrao(L.ia, alvo, 0)) and A.velAlvo(alvo).Magnitude > 3) and dir:Dot(flat(alvo:GetPivot().Position - pos).Unit) > 0.2 then
		local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Include; p.FilterDescendantsInstances = montM and {alvo, montM} or {alvo}
		local h2 = workspace:Raycast(o, dir * math.min(alcance, P.sondaAlvo), p)
		if h2 then return true, "corpo do alvo" end
	end
	local p2 = pos + dir * math.min(alcance, 6)
	local y0 = A.chaoY(L, pos); local y1 = A.chaoY(L, p2)
	if not y1 then return true, "sem chao" end
	if y0 and ((y1 - y0) > (L.nadando and CFG.Nado.calado + CFG.Nado.degrauMargem or P.degrauMax) or (y0 - y1) > CFG.SaltoPredatorio.desnivelMax) then return true, string.format("desnivel %.1f", y1 - y0) end
	return false
end
local function direcaoLivre(L, I, pos, dir)
	local b, por = bloqueado(L, pos, dir, P.sonda)
	if not b then return dir, nil end
	local lado = I.ladoDesvio or 1
	for _, g in ipairs({35, -35, 70, -70, 105, -105}) do
		local d2 = girar(dir, math.rad(g * lado))
		if not bloqueado(L, pos, d2, P.sonda) then
			if g * lado < 0 then I.ladoDesvio = -lado end      -- mantem o lado que funcionou (nao oscila)
			return d2, por
		end
	end
	return nil, por
end
local function pararMov(L, I, base)
	if I.andando then I.andando = false end
	I.mov = nil
	A.pararCurvas(L, 0.3)
	L.C.base(base or "Repouso", 0.35)
end
M.pararMov = pararMov
M.folgaCapsulas = function(a, b, eA, eB) return folgaCapsulas(a, b, eA, eB) end      -- 23/12: a montaria usa a mesma silhueta (nada entra em nada)
M.pisoCorpo = function() return P.folgaCorpo - P.folgaPiso end
-- 21/12 lote "Briga entre lobos": passo da briga lobo x lobo. O corpo fica virado para o rival (mov.ponto): gira pisando no lugar, avanca
-- reto (mov.v > 0) ou recua de frente (mov.v < 0, passada ao contrario). Nunca entra na silhueta do rival: tenta girar abrindo espaco.
local function mordendo(Y)                -- do comeco da mordida ate o contato (~0,5 s); depois o corpo ja pode sair, a boca termina o clipe andando
	if not Y then return false end                -- 22/12: contra pessoa nao ha lobo rival
	local t = Y.ia and Y.ia.ultimoGolpe and Y.ia.ultimoGolpe.t
	return Y.basicoAte and os.clock() < Y.basicoAte and (not t or os.clock() - t < P.duelo.sai + 0.06)
end
local function passoDuelo(L, I, dt, mov, piv)
	local D = P.duelo; local fr = flat(piv.LookVector).Unit
	local ang = angAssinado(fr, flat(mov.ponto - piv.Position)); local graus = math.deg(math.abs(ang))
	mov.gira = graus > (mov.gira and 4 or D.encara)
	local giro = (mov.gira or mov.v ~= 0) and math.clamp(ang, -math.rad(mov.rapido and D.giroAtaque or D.giro) * dt, math.rad(mov.rapido and D.giroAtaque or D.giro) * dt) or 0
	if (L.basicoAte and os.clock() < L.basicoAte) and graus > 60 then giro = 0 end
	local a = I.alvo
	if I.revide and os.clock() < I.revideAte and I.revide.Parent then            -- 23/12: mordendo outro que encostou: o corpo acompanha ESSE
		a = I.revide; ang = angAssinado(fr, flat(a:GetPivot().Position - piv.Position)); graus = math.deg(math.abs(ang)); giro = math.clamp(ang, -math.rad(D.giroAtaque) * dt, math.rad(D.giroAtaque) * dt)
	end
	a = a and montariaDoCav(a) or a          -- 23/12: alvo montado = o corpo e o do lobo (antes media so o cavaleiro e entrava no lobo)
	local x = a and A.lobos[a]
	local eA, eB = L.esc or 1, x and x.esc or 1; local cfB = a and a:GetPivot()
	local antes = cfB and folgaAlvo(piv, a, eA) or 9
	local piso = P.folgaCorpo - P.folgaPiso
	local passo = P.velocidades.Andar * L.velMult * dt
	local cf, foi
	-- mordendo: da o bote ate a boca encostar no pelo (antes freava ou recuava no meio e errava por 0,1 a 0,4)
	local bote = mordendo(L) and a
	if bote then piso = x and -D.bote * math.max(eA, eB) - 1 + math.min(1, eA, eB) or -0.2;    -- 22/12: na pessoa o bote para no corpo dela
		
		local dc = A.contato(a, A.pontosGolpe(L, I.ultimoGolpe and I.ultimoGolpe.nome or "Mordida"))
		mov.v = math.clamp((dc - 0.3) * 8, 0, D.veloBote)
	end
	local vAnda = mov.v; if not bote and vAnda > 0 and antes < 9 then vAnda = math.min(vAnda, math.max(P.velocidades.Andar * 1.4, antes * 5)) end    -- freia antes de encostar
	if vAnda < 0 and x and mordendo(x) then vAnda = 0 end                    -- o rival esta mordendo: aguenta no lugar
	for _, o in ipairs(bote and {{1, mov.v * L.velMult * dt}, {1, 0}} or {{1, vAnda * L.velMult * dt}, {1, -passo}, {0, -passo}, {1, passo}, {0, passo}}) do
		if o[2] == 0 or not bloqueado(L, piv.Position, fr * math.sign(o[2]), 3) then
			local t = piv * O_CURVA * CFrame.Angles(0, giro * o[1], 0) * O_CURVA:Inverse()
			t = t + flat(t.LookVector).Unit * o[2]
			local f = cfB and folgaAlvo(t, a, eA) or 9
			if f >= piso or f >= antes then cf, foi = t, o[2]; break end
		end
	end
	if cfB and not bote and antes < piso - 0.3 and not game:GetService("Players"):GetPlayerFromCharacter(a) then                                -- um dentro do outro (depois de salto ou queda): separa ja
		local meio = x and flat(piv.Position + fr * 2.196 * eA - (cfB.Position + flat(cfB.LookVector).Unit * 2.196 * eB)) or flat(piv.Position - cfB.Position)
		local fora = meio.Magnitude > 0.1 and meio.Unit or -fr
		cf = piv + fora * passo * 2; foi = (fora:Dot(fr) < 0 and -1 or 1) * passo
	end
	if cf and (math.abs(giro) > 1e-4 or foi ~= 0) then
		local yc = A.chaoY(L, cf.Position)
		if yc and I.offPiv then
			local dy = yc + I.offPiv - piv.Position.Y
			if math.abs(dy) > P.degrauMax or A.agua.funda(L, cf.Position + fr * math.sign(foi) * 3) and not L.nadando then cf = nil
			else cf = cf + Vector3.new(0, dy * math.min(1, dt * 10), 0) end
		end
	else cf = nil end
	if not cf then
		if mov.v ~= 0 then I.duelTravado = I.duelTravado or os.clock() end   -- 23/12: tentou andar e nao achou passo (ex.: o dono no caminho)
		if I.andando then I.andando = false; A.pararCurvas(L, 0.25); L.C.base("Repouso", 0.3) end
		return
	end
	I.duelTravado = nil
	local vel = foi / dt
	if vel > P.velocidades.Trote * L.velMult * 1.5 then
		A.pararCurvas(L, 0.2); L.C.base("Corrida", 0.15, vel / P.velocidades.Corrida); I.marcha = "Corrida"
	elseif vel > P.velocidades.Andar * L.velMult * 1.5 then
		A.pararCurvas(L, 0.2); L.C.base("Trote", 0.2, vel / P.velocidades.Trote); I.marcha = "Trote"
	else
		L.C.base("Andar", 0.2, (vel < 0 and -1 or 1) * L.velMult * (foi == 0 and (mov.rapido and 2 or 1.2) or math.max(1, math.abs(vel) / P.velocidades.Andar))); I.marcha = "Andar"
		if vel < 0 then A.pararCurvas(L, 0.2)
		else
			local pc = math.abs(giro) > 1e-4 and math.clamp(ang / math.rad(30), -1, 1) or 0
			L.pc = (L.pc or 0) + math.clamp(pc - (L.pc or 0), -4 * dt, 4 * dt); A.misturarCurva(L, L.pc)
		end
	end
	I.andando = true; I.dueloV = vel
	L.modelo:PivotTo(cf)
end
-- 23/12 r2 (usuario: "a luta esta muito parada"): na luta, travado numa borda/desnivel (ex.: barranco de ~20 perto da toca),
-- o lobo pede um caminho ao PathfindingService e contorna por ele (antes ficava parado na borda esperando)
local PFS = game:GetService("PathfindingService")
local function pedirDesvio(L, I, de, ate)
	if I.desvioPedido then return end
	I.desvioPedido = true
	task.spawn(function()
		local path = PFS:CreatePath({AgentRadius = 2, AgentHeight = 4, AgentCanJump = false, WaypointSpacing = 4})
		local ok = pcall(function() path:ComputeAsync(de, ate) end)
		I.desvioPedido = nil
		if ok and path.Status == Enum.PathStatus.Success then
			local wp = path:GetWaypoints()
			if #wp >= 2 then I.desvio = {pts = wp, i = 2, ate = os.clock() + 6, destino = ate}; logIA(L, string.format("desvio: contorna o obstaculo por %d pontos", #wp)) end
		else logIA(L, "desvio: sem caminho (" .. (ok and tostring(path.Status) or "erro") .. ")") end
	end)
end
local function passoMov(L, I, dt)
	local mov = I.mov
	if not mov or not livreMov(L) or L.virando or L.dashando or (L.sacodeAte and os.clock() < L.sacodeAte) then
		if I.andando and not livreMov(L) then I.andando = false end
		return
	end
	local piv = L.modelo:GetPivot(); local pos = piv.Position
	local d = flat(mov.ponto - pos); local dist = d.Magnitude
	local dv = I.desvio                                                    -- 23/12 r2: seguindo um desvio de borda
	if dv and (os.clock() > dv.ate or not mov.combate or mov.duelo or flat(dv.destino - mov.ponto).Magnitude > 14) then I.desvio = nil; dv = nil end
	if dv then
		local w = dv.pts[dv.i]
		while w and flat(w.Position - pos).Magnitude < 2.5 do dv.i += 1; w = dv.pts[dv.i] end
		if not w then I.desvio = nil else d = flat(w.Position - pos); dist = math.max(d.Magnitude, (mov.parar or 1.5) + 0.1) end
	end
	if mov.duelo then return passoDuelo(L, I, dt, mov, piv) end
	if dist <= (mov.parar or 1.5) then
		if I.andando then I.andando = false; A.pararCurvas(L, 0.3); L.C.base(mov.base or "Repouso", 0.35) end
		mov.chegou = true
		return
	end
	mov.chegou = false
	-- 01/12: trecho RETO da ordem do dono (so I.mov.reta): anda em linha reta ate o ponto no ritmo do Andar e gira o corpo
	-- para a barriga (ate 90 graus/s); sem curva larga, sem passar do ponto. Altura: mesma regra de chao dos outros passos.
	if mov.reta then
		local frR = flat(piv.LookVector).Unit
		local giro = math.clamp(angAssinado(frR, mov.face), -math.rad(90) * dt, math.rad(90) * dt)
		local novo = pos + d.Unit * math.min(P.velocidades.Andar * L.velMult * dt, dist)
		local yc = A.chaoY(L, novo); if yc and I.offPiv then novo = Vector3.new(novo.X, yc + I.offPiv, novo.Z) end
		local olhar = CFrame.Angles(0, giro, 0):VectorToWorldSpace(frR)
		A.pararCurvas(L, 0.2); L.C.base("Andar", 0.25, L.velMult); I.andando = true; I.marcha = "Andar"
		L.modelo:PivotTo(CFrame.lookAt(novo, novo + olhar))
		return
	end
	local fr = flat(piv.LookVector).Unit
	local desejo = d.Unit
	-- separacao entre lobos com IA (nao se atravessam)
	local meu = pos + fr * 2.196                          -- meio do corpo (o pivo fica na traseira)
	for m, x in pairs(A.lobos) do
		if x ~= L and x.ia then
			local pm = m:GetPivot(); local o = flat(meu - (pm.Position + flat(pm.LookVector).Unit * 2.196))
			local sep = mov.vida and I.bando and x.ia.bando == I.bando and AL.separacao or P.separacao       -- 11/12: passeando, a alcateia anda mais aberta
			if o.Magnitude > 0.1 and o.Magnitude < sep then desejo = (desejo + o.Unit * (sep - o.Magnitude) / sep * 1.2).Unit end
		end
	end
	if mov.vida then                                        -- 26/12: calmo, contorna o ninho
		local np, nr = NIN.em()
		if np then
			local o = flat(meu) - np
			if o.Magnitude > 0.1 and o.Magnitude < nr + 5 * (L.esc or 1) and desejo:Dot(o.Unit) < 0.25 then
				local u = o.Unit; local t = Vector3.new(-u.Z, 0, u.X); if t:Dot(desejo) < 0 then t = -t end
				desejo = (t + u * 0.35).Unit
			end
		end
	end
	local livre, por = direcaoLivre(L, I, pos, desejo)
	if not livre then
		I.travadoDesde = I.travadoDesde or os.clock()
		if not I.logTravado then I.logTravado = true; logIA(L, "caminho bloqueado (" .. tostring(por) .. ")") end
		if mov.combate and os.clock() - I.travadoDesde > 0.8 and os.clock() > (I.desvioProx or 0) then I.desvioProx = os.clock() + 1.5; pedirDesvio(L, I, pos, mov.ponto) end   -- 23/12 r2
		if I.andando then I.andando = false; A.pararCurvas(L, 0.2); L.C.base("Repouso", 0.3) end
		return
	end
	I.travadoDesde = nil; I.logTravado = false
	local ang = angAssinado(fr, livre)
	local marcha = mov.marcha
	-- calmo/alerta: parado com o ponto atras = vira com o clipe (patas giram junto), nao gira deslizando.
	-- combate (mov.combate): vira EM MOVIMENTO (trote em arco fechado, passo reduzido), como o lobo real que gira sobre as patas
	-- 10/12 (vida calma): ponto dentro do circulo de giro do Andar (raio ~5,8) = nunca chegaria; vira no lugar ou fecha a curva
	local dentro = mov.vida and dist < 12 * math.abs(math.sin(math.clamp(ang, -1.57, 1.57)))
	if not mov.combate and (not I.andando or dentro) and math.abs(ang) > math.rad(P.virarParado) then
		if I.andando then I.andando = false; A.pararCurvas(L, 0.3); L.C.base("Repouso", 0.35); L.pc = 0 end
		A.virarNoLugar(L, ang > 0 and 1 or -1)
		return
	end
	-- curva fechada demais na corrida: cai para o trote (raio menor); no trote/andar segue com giro limitado
	if marcha == "Corrida" and math.abs(ang) > math.rad(I.cacando and I.alarme and 100 or 60) then marcha = "Trote" end
	if mov.combate and marcha == "Andar" and math.abs(ang) > math.rad(45) then marcha = "Trote" end   -- Andar so gira 30 graus/s
	local vel = P.velocidades[marcha] * L.velMult
	-- chegada: nao passa do ponto (desacelera para a marcha de baixo quando perto)
	if marcha == "Corrida" and dist < P.corridaFreia then marcha = "Trote"; vel = P.velocidades.Trote * L.velMult end
	if marcha == "Trote" and dist < 3 and mov.parar < 3 then marcha = "Andar"; vel = P.velocidades.Andar * L.velMult end
	-- curva fechada = passo menor (como o Locomotor) e a passada do clipe desacelera junto (sem patinar)
	if L.nadando then vel = math.min(vel, CFG.Nado.vel * L.velMult) end              -- 10/12: nada devagar
	local fator = (marcha ~= "Andar") and math.clamp(1 - math.abs(ang) / math.rad(120), I.cacando and I.alarme and 0.75 or 0.45, 1) or 1
	local ritmo = L.velMult
	if I.cacando and I.alarme and I.alvo and marcha ~= "Andar" and not L.nadando then      -- 26/12: alcancou o ladrao: corre no passo dele, com a boca encostada (nao ultrapassa)
		local vA = A.velAlvo(I.alvo); local rel = flat(I.alvo:GetPivot().Position - pos)
		if rel.Magnitude < 14 and vA.Magnitude > 7 then
			vel = math.clamp(vA:Dot(fr) + (rel:Dot(fr) - 5.2 * (L.esc or 1)) * 3, 6, P.velocidades.Corrida * L.velMult); marcha = vel > 11 and "Corrida" or "Trote"; ritmo = vel / P.velocidades[marcha]
		end
	end
	L.C.base(marcha, 0.25, ritmo * fator)
	I.andando = true; I.marcha = marcha
	local giroMax = math.rad(I.plano == "Perseguir" and I.cacando and marcha == "Corrida" and AL.giroCaca or P.giro[marcha] or 60) * L.velMult
	local cf
	if marcha == "Andar" then
		local alvoPc = math.clamp(1.6 * ang / math.rad(30), -1, 1)
		L.pc = (L.pc or 0) + math.clamp(alvoPc - (L.pc or 0), -3 * dt, 3 * dt)
		A.misturarCurva(L, L.pc)
		cf = piv + fr * (vel * dt)
		cf = cf * O_CURVA * CFrame.Angles(0, L.pc * math.rad(dentro and 54 or 30) * L.velMult * dt, 0) * O_CURVA:Inverse()
	else
		A.pararCurvas(L, 0.2)
		local passo = math.clamp(ang, -giroMax * dt, giroMax * dt)
		cf = piv * O_CURVA * CFrame.Angles(0, passo, 0) * O_CURVA:Inverse()
		cf = cf + flat(cf.LookVector).Unit * math.min(vel * fator * dt, dist)
	end
	-- chao: mantem a altura do pivo acima do chao (suave); nunca sobe/desce mais que degrauMax por passo
	local yc = A.chaoY(L, cf.Position)
	if yc and I.offPiv then
		local yAlvo = yc + I.offPiv
		-- 19/11: degrau maior que degrauMax NESTE passo = parede/borda: recusa o passo (antes a suavizacao por quadro
		-- deixava subir qualquer altura aos poucos - visto no ensaio 7, lobo em cima de parede de 20)
		-- subir: ate degrauMax; descer (pular de uma borda, ex.: depois de pousar do Salto num bloco): ate o desnivel do Salto
		local dy = yAlvo - piv.Position.Y
		if dy > (L.nadando and CFG.Nado.calado + CFG.Nado.degrauMargem or P.degrauMax) or -dy > CFG.SaltoPredatorio.desnivelMax then
			if not I.logDegrau then I.logDegrau = true; logIA(L, string.format("passo recusado: degrau %.1f", yAlvo - piv.Position.Y)) end
			if mov.combate then I.degrauDesde = I.degrauDesde or os.clock(); if os.clock() - I.degrauDesde > 0.8 and os.clock() > (I.desvioProx or 0) then I.desvioProx = os.clock() + 1.5; pedirDesvio(L, I, piv.Position, mov.ponto) end end   -- 23/12 r2
			if I.andando then I.andando = false; A.pararCurvas(L, 0.2); L.C.base("Repouso", 0.3) end
			return
		end
		I.logDegrau = nil; I.degrauDesde = nil
		local y = cf.Position.Y + math.clamp(yAlvo - cf.Position.Y, -CFG.SaltoPredatorio.desnivelMax, P.degrauMax) * math.min(1, dt * 10)
		cf = CFrame.lookAt(Vector3.new(cf.Position.X, y, cf.Position.Z), Vector3.new(cf.Position.X, y, cf.Position.Z) + flat(cf.LookVector))
	end
	-- 19/11 separacao DURA pela SILHUETA: cada lobo e uma capsula da anca ao focinho (P.capsula). Passo que deixa a folga
	-- entre as capsulas abaixo de P.folgaCorpo E menor que antes e cancelado: focinho, peito e patas nao entram no outro;
	-- passos que afastam (ou mantem) sempre podem. A medicao anterior (meio a meio) deixava o focinho atravessar.
	for m, x in pairs(A.lobos) do
		if x ~= L and m.Parent and flat(m:GetPivot().Position - pos).Magnitude > 9 * ((L.esc or 1) + (x.esc or 1)) then      -- 24/12 revisao: longe demais para encostar (silhueta <= 6,6 + 1 por lobo)
			if I.preso == x then I.preso = nil end
		elseif x ~= L and m.Parent then
			local eA, eB = L.esc or 1, x.esc or 1; local fAntes = folgaCapsulas(piv, m:GetPivot(), eA, eB); local fNovo = folgaCapsulas(cf, m:GetPivot(), eA, eB)
			-- encostado, deslizar ao longo do rival (folga quase igual) e permitido; entrar nele (folga caindo) nao
			-- so cancela passo que PIORA a folga: dentro do limite, perder mais que folgaTol; abaixo do piso, qualquer piora
			-- r4: encostar (folga ate -folgaPiso, pelo de um no do outro) e permitido; abaixo disso, so passos que melhoram
			-- r6 (20/11): a capsula do CAIDO e a de um lobo em pe (pivo->focinho); o flanco real fica dentro dela. Abordando o
			-- flanco para finalizar, aceita sobrepor ate -1,2 dessa capsula (o encaixe real e medido pela boca no tronco)
			local abordando = I.plano == "Finalizar" and m:GetAttribute("Caido") and I.queda and I.queda.alvo == m
			local piso = mov.vida and I.bando and x.ia and x.ia.bando == I.bando and AL.folgaCalma or abordando and -1.2 or (P.folgaCorpo - P.folgaPiso)
			-- 01/12: ORDEM DO DONO abordando o PROPRIO caido: a capsula dele e a de um lobo em pe e o flanco real fica dentro dela;
			-- barrar o passo aqui disparava o giro lento "sair do contato" (2,4 s) e o alvo levantava. O contato real e medido pela
			-- boca no tronco na mordida. So na ordem do dono (a IA da v171 nao muda).
			-- 11/12: dois da mesma alcateia enroscados ha mais de 1,5 s: o primeiro da lista sai andando (antes giravam 30 s no lugar)
			local passa = false
			if I.bando and x.ia and x.ia.bando == I.bando then
				if fNovo >= piso + 0.2 then if I.preso == x then I.preso = nil end
				elseif fNovo < piso and fNovo < fAntes then
					if I.preso ~= x then I.preso = x; I.presoEm = os.clock() end
					passa = (mov.vida and os.clock() - I.presoEm > 1.5 or I.cacando and os.clock() - I.presoEm > 0.35) and (table.find(I.bando.m, L) or 9) < (table.find(I.bando.m, x) or 0)   -- 23/12: so fora da briga (Codex)
				end
				-- 23/12 lote "Alcateia contra pessoa": JA enroscado com o companheiro na briga: desliza para fora dele em vez de travar
				-- (antes os dois ficavam ate 3 s um dentro do outro, virando no lugar)
				if not mov.vida and fAntes < piso and fNovo < piso and fNovo < fAntes + 0.05 then
					local cB = m:GetPivot(); local sep = flat(piv.Position + flat(piv.LookVector).Unit * 2.6 * eA - (cB.Position + flat(cB.LookVector).Unit * 2.6 * eB))
					if sep.Magnitude < 0.1 then sep = Vector3.new(-piv.LookVector.Z, 0, piv.LookVector.X) end
					local novo = piv + sep.Unit * math.min(piso - fAntes + 0.1, (AL.separaVel or 5) * dt)
					if folgaCapsulas(novo, cB, eA, eB) > fAntes then cf = novo; passa = true; I.preso = nil end
				end
			end
			if fNovo < piso and fNovo < fAntes and not passa and not (abordando and I.ordem) then
				if not I.logCorpo then I.logCorpo = true; logIA(L, string.format("passo cancelado: silhueta entraria em %s (folga %.2f)", m.Name, fNovo)) end
				I.encostou = os.clock()                   -- a decisao abre espaco em vez de insistir
				-- saida do contato: o passo para a frente entraria no rival; vira NO LUGAR com o clipe (patas giram junto,
				-- sem patinar) para o lado que afasta o focinho do rival; depois o trote sai normalmente
				if not L.virando and not (L.basicoAte and os.clock() < L.basicoAte) and os.clock() - (I.ultimoVirarContato or 0) > P.virarContatoIntervalo then
					local rel = flat(m:GetPivot().Position - piv.Position)
					local lado = angAssinado(flat(piv.LookVector), rel) > 0 and -1 or 1      -- rival a esquerda -> vira a direita
					I.ultimoVirarContato = os.clock()
					logIA(L, "vira no lugar para sair do contato com " .. m.Name)
					A.virarNoLugar(L, lado)
				end
				return
			end
		end
	end
	I.logCorpo = nil
	if mov.vida then                                        -- 26/12: o corpo do lobo calmo nao entra na coroa do ninho
		local np, nr = NIN.em()
		if np and (flat(cf.Position) - np).Magnitude < nr + 12 then
			local e = L.esc or 1; local a0, a1 = segCorpo(cf, e); local f = distPS(np, a0, a1) - e * P.capsula.raio - nr
			if f < 0.1 then
				local ab = a1 - a0; local pt = a0 + ab * math.clamp((np - a0):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1); local s = pt - np
				if s.Magnitude > 0.05 then cf = cf + s.Unit * math.min(0.1 - f, 6 * dt) end
			end
		end
	end
	L.modelo:PivotTo(cf)
end

local function irPara(L, I, ponto, marcha, parar, base, combate)
	local m = I.mov
	if m and m.marcha == marcha and m.parar == (parar or 1.5) and m.combate == combate then m.ponto = ponto; return end
	I.mov = {ponto = ponto, marcha = marcha, parar = parar or 1.5, base = base, combate = combate}
end
-- ponto limitado ao territorio (coleira + raioAmeaca em volta do posto): o lobo nunca sai dele
local function noTerritorio(I, p)
	local d = flat(p - I.posto); local lim = limiteDe(I) - 2
	if d.Magnitude > lim then p = I.posto + d.Unit * lim end
	return Vector3.new(p.X, p.Y, p.Z)
end

-- ------------------------------------------------------------------ EXECUCAO de golpes (mesmo caminho do jogador)
local function corredorLivre(L, alvo, dist)
	local piv = L.modelo:GetPivot()
	local c = A.pontoProximo(alvo, piv.Position)
	local dir = flat(c - piv.Position); if dir.Magnitude < 0.5 then return false, "alvo colado" end
	local o = piv.Position + Vector3.new(0, 3.5, 0)
	local hit = workspace:Blockcast(CFrame.lookAt(o, o + dir.Unit), Vector3.new(CFG.Investida.largura, 4, 1), dir.Unit * (dist + 1), A.filtroMov(L, {alvo}))
	if hit then return false, "corredor bloqueado por " .. hit.Instance.Name end
	-- chao ao longo do corredor (sem buraco/degrau grande)
	local y0 = A.chaoY(L, piv.Position)
	for k = 3, math.floor(dist), 3 do
		local y = A.chaoY(L, piv.Position + dir.Unit * k)
		if not y or (y0 and math.abs(y - y0) > P.degrauMax) then return false, "corredor sem chao firme" end
	end
	return true
end
local function golpe(L, I, nome, dados, motivo)
	local ok, por = A.acao(L, nome, dados, motivo .. " | " .. status(L))
	I.ultimoGolpe = {nome = nome, t = os.clock(), ok = ok}
	table.insert(I.historico, 1, nome); if #I.historico > 4 then table.remove(I.historico) end
	-- "golpes trocados" (gatilho do flanco) = so golpes contra o alvo; Uivo e salto de esquiva (sem alvo) nao contam
	if ok then
		if nome ~= "UivoAncestral" and typeof(dados) ~= "Vector3" then I.golpesTrocados += 1 end
		I.seqBasicos = (nome == "Mordida" or nome == "Garra") and (I.seqBasicos or 0) + 1 or 0
		if nome == "Mordida" or nome == "Garra" then I.golpesEntrada = (I.golpesEntrada or 0) + 1 end
		I.contagem[nome] = (I.contagem[nome] or 0) + 1
		if nome == "UivoAncestral" then I.uivouAlvo = I.alvo end
		if nome == "Investida" then I.posHab = "investida" end
	else I.bloqueios[nome] = os.clock() + P.reTentar end
	return ok, por
end
-- candidatos por condicoes reais; devolve o melhor e a lista de descartes (motivo)
-- 23/12 lote "Alcateia contra pessoa": outro da alcateia ja saltando/investindo no mesmo alvo, ou no corredor do bote -> nao salta junto
-- (antes dois pulavam juntos e caiam um dentro do outro)
local function companheiroNoBote(L, I, a)
	local B = I.bando; if not B or L.dono then return nil end
	local piv = L.modelo:GetPivot().Position; local c = A.pontoProximo(a, piv); local d = flat(c - piv); local n = d.Magnitude
	if n < 0.5 then return nil end
	d = d / n
	for _, x in ipairs(B.m) do
		if x ~= L and A.vivo(x) then
			if (x.estado == "Investida" or x.estado == "SaltoPredatorio") and x.ia and x.ia.alvo == a then return x.modelo.Name .. " ja esta no bote" end
			local cf = x.modelo:GetPivot(); local p = flat(cf.Position + flat(cf.LookVector).Unit * 2.6 * (x.esc or 1) - piv); local t = p:Dot(d)
			if t > 0 and t < n + 3 and (p - d * t).Magnitude < (AL.corredorLado or 3.2) then return x.modelo.Name .. " no caminho" end
		end
	end
end
local function escolherGolpe(L, I, a, c, dist, angAlvo)
	local agora = os.clock()
	local E = L.energia
	local reserva = (L.vida / (L.vidaMax or CFG.Vida) < P.recuo.vida) and P.reservaEnergia or 0
	local cand, desc = {}, {}
	local function livre(n) if L.idAcoes and CFG.Idade.ativas[n] and not L.idAcoes[n] then return false, "novo demais para isso" end   -- 20/12: idade
		local r = L.recargas[n]; if r and agora < r then return false, string.format("recarga %.1f", r - agora) end
		if I.bloqueios[n] and agora < I.bloqueios[n] then return false, "recusado ha pouco" end; return true end
	local function rep(n) return (I.historico[1] == n and P.repeticao or 0) + (I.historico[2] == n and P.repeticao / 2 or 0) end
	local function add(n, peso, dados, por)
		local j = math.random() * P.variacao
		table.insert(cand, {n = n, s = peso - rep(n) + j, dados = dados, por = string.format("%s (peso %.0f, rep -%.0f, var +%.1f)", por, peso, rep(n), j)})
	end
	local visto = A.linhaDeVisao(L, a)
	-- Mordida / Garra (andando quando em movimento: r7)
	local exigeAndar = (I.plano == "Pressionar" or I.plano == "Flanquear" or I.plano == "Perseguir") and not I.andando and not (ehPresa(a) and not L.dono)
		and not I.duelo and not I.mordeParado and not cacaLadrao(I, a, dist)    -- 14/12: selvagem contra jogador morde parado
	for _, n in ipairs({"Mordida", "Garra"}) do
		local b = CFG.Basico[n]; local ok, r = livre(n)
		if exigeAndar then desc[n] = "parado: golpe basico so andando na pressao"
		elseif I.mordeParado and I.andando then desc[n] = "morde parado: ainda andando"        -- 14/12 conferencia do Codex
		elseif dist > b.alcance * (I.duelo and math.max(1, L.esc or 1) or 1) + (I.andando and P.pressao.antecipa or 0) then desc[n] = string.format("alcance %.1f > %.1f", dist, b.alcance)
		elseif math.deg(math.abs(angAlvo)) > b.cone / 2 then desc[n] = string.format("fora do cone %.0f", math.deg(math.abs(angAlvo)))
		elseif A.contato and (function()
			-- r3 (20/11, hitbox de contato): so ataca se a BOCA/PATA vai tocar o corpo (bote do clipe + o que anda ate o contato)
			local HBc = CFG.Hitbox
			local pts = A.pontosGolpe(L, n)
			local dc = A.contato(a, pts)
			do local mt = montariaDoCav(a); if mt then dc = math.min(dc, A.contato(mt, pts)) end end   -- 23/12 r2: montado: a boca pode pegar o lobo dele (o servidor ja aceita; antes parava encostado sem morder)
			-- so o avanco EM DIRECAO ao alvo conta (arco lateral nao aproxima), menos o quanto o alvo se afasta
			local vel = I.andando and (I.duelo and math.clamp(I.dueloV or 0, 0, P.velocidades.Andar * 2) or (P.velocidades[I.marcha] or 0) * L.velMult) or 0
			local paraAlvo = flat(c - L.modelo:GetPivot().Position); paraAlvo = paraAlvo.Magnitude > 0.1 and paraAlvo.Unit or flat(L.modelo:GetPivot().LookVector).Unit
			local fecha = vel * math.max(0, math.cos(angAlvo)) - A.velAlvo(a):Dot(paraAlvo)
			local lim = ((n == "Garra") and HBc.preverGarra or HBc.preverMordida) + math.max(0, fecha) * HBc.tContato - (I.duelo and P.duelo.certeza or 0)
			I.ultimoDc = dc
			if dc > lim then desc[n] = string.format("%s a %.1f do corpo > %.1f", n == "Garra" and "pata" or "focinho", dc, lim); return true end
			return false
		end)() then
		elseif not visto then desc[n] = "sem linha de visao"
		elseif not ok then desc[n] = r
		else add(n, n == "Mordida" and 60 or 52, nil, string.format("%s a %.1f (boca/pata a %.1f do corpo)", n == "Mordida" and "mordida" or "garra", dist, I.ultimoDc or -1)) end
	end
	-- Investida: distancia que o clipe cobre (~12,4 + mordida 1,5), de frente e com corredor livre
	local vPresa = ehPresa(a) and not L.dono and A.velAlvo(a).Magnitude or 0     -- 11/12: presa correndo: bote longo so erra
	local cmp = I.bando and AL.ligado and companheiroNoBote(L, I, a)
	do local IV = CFG.Investida; local ok, r = livre("Investida")
		if vPresa > 7 then desc.Investida = "presa correndo"
		elseif dist < P.investida.min or dist > (L.dono and P.investida.maxDono or P.investida.maxSelvagem or P.investida.max) then desc.Investida = string.format("distancia %.1f fora de %d-%d", dist, P.investida.min, L.dono and P.investida.maxDono or P.investida.maxSelvagem or P.investida.max)
		elseif math.deg(math.abs(angAlvo)) > P.investida.cone then desc.Investida = string.format("desalinhado %.0f", math.deg(math.abs(angAlvo)))
		elseif not ok then desc.Investida = r
		elseif cmp then desc.Investida = cmp
		elseif E < IV.energia + reserva then desc.Investida = string.format("energia %.0f < %.0f", E, IV.energia + reserva)
		else
			local cl, por = corredorLivre(L, a, dist)
			if not cl then desc.Investida = por else add("Investida", 56, flat(c - L.modelo:GetPivot().Position), string.format("investida a %.1f, corredor livre", dist)) end
		end
	end
	-- Salto Predatorio: fecha distancia (o kit valida o chao firme do pouso; recusa vira bloqueio temporario)
	do local SP = CFG.SaltoPredatorio; local ok, r = livre("SaltoPredatorio")
		if ehPresa(a) and not L.dono then desc.SaltoPredatorio = "presa correndo"
		elseif dist < G.saltoDesde or dist > SP.alcanceMax then desc.SaltoPredatorio = string.format("distancia %.1f fora de %d-%d", dist, G.saltoDesde, SP.alcanceMax)
		elseif math.deg(math.abs(angAlvo)) > P.salto.cone then desc.SaltoPredatorio = string.format("desalinhado %.0f", math.deg(math.abs(angAlvo)))
		elseif not visto then desc.SaltoPredatorio = "sem linha de visao"
		elseif not ok then desc.SaltoPredatorio = r
		elseif cmp then desc.SaltoPredatorio = cmp
		elseif E < SP.energia + reserva then desc.SaltoPredatorio = string.format("energia %.0f < %.0f", E, SP.energia + reserva)
		else
			local foge = A.velAlvo(a):Dot(flat(c - L.modelo:GetPivot().Position).Unit) > 2
			add("SaltoPredatorio", 48 + (foge and 18 or 0), a, string.format("salto a %.1f%s", dist, foge and ", alvo fugindo" or ""))
		end
	end
	-- Uivo: so quando o bonus serve (perseguir quem foge / esquiva com vida em queda), com energia sobrando para um golpe
	do local UV = CFG.UivoAncestral; local ok, r = livre("UivoAncestral")
		local vRel = A.velAlvo(a):Dot(flat(c - L.modelo:GetPivot().Position).Unit)    -- > 0: o alvo se afasta; < 0: avanca
		local foge = vRel > 2 and dist >= P.uivo.fugaDist
		local util = foge and "alvo fugindo (+velocidade)" or (L.vida / (L.vidaMax or CFG.Vida) < P.uivo.vida and "vida em queda (+esquiva)") or (dist >= P.uivo.distMin and I.golpesTrocados == 0 and "inicio do combate a distancia") or nil
		if ehPresa(a) and not L.dono then desc.UivoAncestral = "presa: cacar em silencio"
		elseif cacaLadrao(I, a, dist) and I.bando and I.bando.lider ~= L then desc.UivoAncestral = "ladrao: so o lider uiva"
		elseif L.mods.UivoAncestral then desc.UivoAncestral = "bonus ja ativo"
		elseif I.uivouAlvo == a then desc.UivoAncestral = "ja uivou para este alvo (um uivo parado por combate)"
		elseif not util then desc.UivoAncestral = "bonus sem utilidade agora"
		elseif dist < P.uivo.distSegura then desc.UivoAncestral = string.format("alvo perto demais (%.1f) para parar e uivar", dist)
		elseif vRel < -P.uivo.avancoMax then desc.UivoAncestral = string.format("alvo avancando %.1f studs/s: uivar parado seria pego", -vRel)
		elseif not ok then desc.UivoAncestral = r
		elseif E < UV.energia + P.uivo.sobra then desc.UivoAncestral = string.format("energia %.0f < %.0f", E, UV.energia + P.uivo.sobra)
		else add("UivoAncestral", 44, nil, util) end
	end
	table.sort(cand, function(x, y) return x.s > y.s end)
	return cand[1], desc
end

-- ------------------------------------------------------------------ PLANOS
-- Calmo, Alerta, Investigar, Perseguir, Pressionar, Flanquear, Esquivar, Recuar, Recuperar, Desistir (= retorno ao posto).
local function mudarPlano(L, I, plano, motivo, agora)
	if I.plano == plano then return end
	logIA(L, string.format("plano %s -> %s (%s) | %s", I.plano or "-", plano, motivo, status(L)))
	I.plano = plano; I.planoDesde = agora; I.planoMotivo = motivo
	I.contPlanos[plano] = (I.contPlanos[plano] or 0) + 1
	I.flanco = nil; I.repos = nil; I.fase = nil; I.abrir = nil; I.golpesEntrada = 0
	L.modelo:SetAttribute("PlanoIA", plano)
end
local URGENTES = {Esquivar = true, Desistir = true, Recuar = true}
local function podeTrocar(I, novo, agora)
	if URGENTES[novo] then return true end
	return agora - (I.planoDesde or 0) >= P.planoMin
end


-- ------------------------------------------------------------------ 19/11 alvo CAIDO: FINALIZAR ou POUPAR (uma decisao por queda)
-- Pesa: ameaca restante (vida x forca do alvo), outros inimigos, propria vida/energia, distancia, linha de visao, coleira,
-- protecao e tempo ate o alvo levantar. Lobo do dono nunca finaliza sozinho. Atributo DecisaoQueda = "finalizar"/"poupar"
-- forca a escolha nos testes (as condicoes duras continuam valendo dentro de A.finalizar).
local function decidirQueda(L, I, a, agora, piv, c, dist, angAlvo)
	local F = CFG.Controle.finalizar
	local caiAte = a:GetAttribute("CaidoAte") or 0
	local resta = caiAte - workspace:GetServerTimeNow()
	local Q = I.queda
	if not Q or Q.alvo ~= a then          -- r3: uma decisao por queda ate o alvo levantar (prolongar a queda nao gera outra)
		local por, fin = {}, true
		local forc = L.modelo:GetAttribute("DecisaoQueda")
		local vidaF = L.vida / (L.vidaMax or CFG.Vida)
		local outros = 0
		for b, e in pairs(I.ameacas) do if b ~= a and e.nivel >= 2 and (e.dist or 99) <= F.ameacaRaio then outros += 1 end end
		local pa, pb = A.classePorte(L.modelo), A.classePorte(a)
		local ameaca = ((a:GetAttribute("Vida") or 0) / math.max(a:GetAttribute("VidaMax") or CFG.Vida, 1)) * (pb.forca / math.max(pa.forca, 1))
		local tempoNec = math.max(0, dist - (F.alcance - 1)) / P.velocidades.Trote + F.anuncio + 0.5 + F.folgaTempo
		local e = I.ameacas[a]
		local function nao(m) fin = false; table.insert(por, m) end
		if L.dono then nao("lobo do dono: sem finalizacao automatica") end
		if not (e and e.pessoal) then nao("alvo nao lutou com o lobo: so afasta") end
		if outros > 0 then nao(outros .. " outro(s) inimigo(s) a menos de " .. F.ameacaRaio) end
		if vidaF < F.vidaMin then nao(string.format("propria vida %.0f%%", vidaF * 100)) end
		if L.energia < F.energiaMin then nao(string.format("energia %.0f", L.energia)) end
		local planoAlvo = a:GetAttribute("PlanoIA")
		if (planoAlvo == "Desistir" or planoAlvo == "Recuar") then nao("alvo ja estava fugindo (" .. planoAlvo .. "): deixa ir") end
		if dist > F.abordarAte then nao(string.format("longe %.1f", dist)) end
		if resta < tempoNec then nao(string.format("levanta em %.1f s (precisa %.1f)", resta, tempoNec)) end
		if not A.linhaDeVisao(L, a) then nao("sem linha de visao") end
		local pr = A.protegido(L, a); if pr then nao("protegido (" .. pr .. ")") end
		local _, dPosto = A.pontoProximo(a, I.posto); if dPosto > G.coleira + G.raioAmeaca then nao("fora da coleira") end
		local motivo
		if forc == "poupar" then fin = false; motivo = "forcado pelo teste: poupar"
		elseif forc == "finalizar" and not L.dono then fin = true; motivo = "forcado pelo teste: finalizar" .. (#por > 0 and (" (ignorando: " .. table.concat(por, "; ") .. ")") or "")
		else motivo = fin and string.format("ameaca restante %.2f, sozinho, vida %.0f%%, levanta em %.1f s", ameaca, vidaF * 100, resta) or table.concat(por, "; ") end
		Q = {alvo = a, caiAte = caiAte, fin = fin, motivo = motivo, t = agora}; I.queda = Q
		I.contDecisao = I.contDecisao or {finalizar = 0, poupar = 0}
		I.contDecisao[fin and "finalizar" or "poupar"] += 1
		logIA(L, string.format("QUEDA de %s (%s x %s) -> %s: %s | %s", a.Name, pa.nome, pb.nome, fin and "FINALIZAR" or "POUPAR", motivo, status(L)))
		mudarPlano(L, I, fin and "Finalizar" or "Vigiar", motivo, agora)
		if not fin and L.estado == "Livre" then pararMov(L, I, "Repouso"); L.C.acao("Rosnar", 0.15) end
	end
	if I.plano ~= "Finalizar" and I.plano ~= "Vigiar" then mudarPlano(L, I, Q.fin and "Finalizar" or "Vigiar", Q.motivo, agora) end
	if L.estado ~= "Livre" then return end
	if Q.fin and not Q.tentou then
		local tempoNec = math.max(0, dist - (F.alcance - 1)) / P.velocidades.Trote + F.anuncio + 0.5
		if resta < tempoNec then
			Q.fin = false; Q.motivo = string.format("nao chega antes de levantar (%.1f s)", resta); logIA(L, string.format("finalizacao abandonada: %s levanta em %.1f s (precisa %.1f; dist %.1f, angulo %.0f)", a.Name, resta, tempoNec, dist, math.deg(angAlvo)))
			mudarPlano(L, I, "Vigiar", "nao chega antes de levantar", agora); return
		end
		-- r4 (20/11, correcao do usuario): finalizacao no FLANCO/barriga. Ponto = meio do tronco (Pelve-Peito); lado = o da barriga
		-- (onde estao as patas) se estiver livre, senao o outro; nenhum livre = cancela com motivo. Contorna o corpo em arco
		-- (cabeca ou cauda) quando esta do outro lado; nunca passa por cima do caido.
		local Est = CFG.Controle.estilo
		if not Q.flanco then
			local pe, pv = a:FindFirstChild("Peito", true), a:FindFirstChild("Pelve", true)
			if not (pe and pv and pe:IsA("Bone") and pv:IsA("Bone")) then
				Q.fin = false; Q.motivo = "alvo sem flanco conhecido"; logIA(L, "finalizacao cancelada: alvo sem ossos de tronco (flanco desconhecido)"); mudarPlano(L, I, "Vigiar", "sem flanco", agora); return
			end
			local P1, P2 = A.posOsso(a, pe), A.posOsso(a, pv)   -- 29/11: pose animada (servidor real)
			local meio = (P1 + P2) / 2; local eixo = flat(P1 - P2); local meia = eixo.Magnitude / 2; eixo = eixo.Unit
			local nrm = Vector3.new(-eixo.Z, 0, eixo.X)
			local patas = Vector3.zero; local np = 0
			for _, nm in ipairs({"MaoE", "MaoD", "PeE", "PeD"}) do local o = a:FindFirstChild(nm, true); if o and o:IsA("Bone") then patas += A.posOsso(a, o); np += 1 end end
			local ladoP = np > 0 and flat(patas / np - meio):Dot(nrm) or 0
			local ladoBarriga = (ladoP < 0) and -1 or 1
			-- r6: deitado sobre o peito (patas sob o corpo) os dois flancos valem: fica do lado em que o lobo ja esta
			if math.abs(ladoP) < 0.4 and not a:GetAttribute("CaidoLado") then ladoBarriga = (flat(piv.Position - meio):Dot(nrm) >= 0) and 1 or -1 end
			-- pontas reais do corpo (cabeca / cauda) para contornar sem encostar
			local extF, extT = meia, -meia
			for _, nm in ipairs({"Cabeca", "Mandibula", "Pescoco2"}) do local o = a:FindFirstChild(nm, true); if o and o:IsA("Bone") then extF = math.max(extF, flat(A.posOsso(a, o) - meio):Dot(eixo)) end end
			for _, nm in ipairs({"Cauda1", "Cauda3", "PeE", "PeD"}) do local o = a:FindFirstChild(nm, true); if o and o:IsA("Bone") then extT = math.min(extT, flat(A.posOsso(a, o) - meio):Dot(eixo)) end end
			local escolha, porque = nil, {}
			-- r3 20/11: alvo deitado DE LADO (CaidoLado): a barriga real fica a (ladoDesloc+ladoRaio) x comprimento do tronco da
			-- coluna, do lado das patas; as costas nao servem para a mordida na barriga (o lado oposto vira "costas" e e recusado)
			local deLado = a:GetAttribute("CaidoLado") ~= nil
			local lenT = (P1 - P2).Magnitude
			for _, s in ipairs({ladoBarriga, -ladoBarriga}) do
				local n = nrm * s
				local sup = meio + n * Est.raioTronco * ((a.GetScale and a:GetScale()) or 1)   -- r9: raio na escala do alvo
				local frente = Est.frenteBoca
				if deLado then sup = meio + n * (Est.ladoDesloc + Est.ladoRaio) * lenT; frente = Est.frenteBocaLado end
				local spot = Vector3.new(sup.X, piv.Position.Y, sup.Z) + n * (frente - 0.1)
				local motivo = nil
				if deLado and s ~= ladoBarriga then motivo = "costas (deitado de lado: a barriga fica do outro lado)" end
				local y = not motivo and A.chaoY(L, spot); if motivo then elseif not y or math.abs(y - (I.offPiv and (piv.Position.Y - I.offPiv) or y)) > 2.5 then motivo = "sem chao" end
				if not motivo then
					local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = {L.modelo, a, (L.dono and L.dono.Character) or L.modelo}   -- 01/12: o proprio dono (a pe, ao lado do lobo) nao e "parede"
					local o0 = Vector3.new(sup.X, piv.Position.Y + 3, sup.Z)
					if workspace:Raycast(o0, (spot + Vector3.new(0, 3, 0)) - o0, rp) then motivo = "parede/obstaculo" end
				end
				if not motivo and not noTerritorio(I, spot):FuzzyEq(spot, 0.5) then motivo = "fora do territorio" end
				if not motivo then escolha = {n = n, spot = spot, meio = meio, eixo = eixo, meia = meia, extF = extF, extT = extT, barriga = (s == ladoBarriga), ambiguo = math.abs(ladoP) < 0.4 and not deLado, deLado = deLado,
					raioSup = deLado and (Est.ladoDesloc + Est.ladoRaio) * lenT or Est.raioTronco * ((a.GetScale and a:GetScale()) or 1), frente = frente}; break end
				table.insert(porque, (s == ladoBarriga and "lado da barriga: " or "outro lado: ") .. motivo)
			end
			if not escolha then
				Q.fin = false; Q.motivo = "sem flanco livre (" .. tostring(porque[1]) .. ")"; logIA(L, "finalizacao cancelada: nenhum flanco livre (" .. table.concat(porque, "; ") .. ")")
				mudarPlano(L, I, "Vigiar", "sem flanco livre", agora); return
			end
			Q.flanco = escolha
			logIA(L, string.format("finalizacao: flanco %s de %s%s", escolha.ambiguo and "(deitado sobre o peito: lado onde o lobo esta)" or (escolha.barriga and "da barriga" or "oposto"), a.Name, #porque > 0 and (" (" .. porque[1] .. ")") or ""))
		end
		-- 30/11 (opcao (c) do usuario): com o flanco escolhido, estima o CAMINHO REAL ate ele (contorno pela cabeca/cauda se
		-- estiver do lado das costas, giros trotando, ultimos studs andando e o alinhamento com a barriga) + anuncio + contato.
		-- Se nao couber no tempo da queda, a IA POUPA logo (vigia, rosna, nao morde) em vez de comecar e abandonar no meio.
		-- caminhoPoupa = false: so registra a estimativa (calibracao).
		if not Q.estimado then
			Q.estimado = true
			local Fe = Q.flanco; local pp0 = piv.Position
			local vT, vA = P.velocidades.Trote, P.velocidades.Andar
			local gT, gA = math.rad(P.giro.Trote or 110), math.rad(P.giro.Andar or 30)
			local pts = {}
			if flat(pp0 - Fe.meio):Dot(Fe.n) < (Fe.raioSup or Est.raioTronco) then
				local ponta = (flat(pp0 - Fe.meio):Dot(Fe.eixo) >= 0) and 1 or -1
				local alem = (ponta > 0) and (Fe.extF + Est.arcoFolga) or (Fe.extT - Est.arcoFolga)
				local w = Fe.meio + Fe.eixo * alem + Fe.n * ((Fe.raioSup or Est.raioTronco) + (Fe.frente or Est.frenteBoca))
				table.insert(pts, Vector3.new(w.X, pp0.Y, w.Z))
			end
			table.insert(pts, Fe.spot)
			local dir, pos, tCam = flat(piv.LookVector), pp0, 0
			for _, q in ipairs(pts) do
				local d = flat(q - pos)
				if d.Magnitude > 0.1 then
					local longe = math.max(0, d.Magnitude - 2.5)
					tCam += math.abs(angAssinado(dir, d)) / gT + longe / vT + math.min(d.Magnitude, 2.5) / vA
					dir = d
				end
				pos = q
			end
			local angCheg = math.abs(angAssinado(dir, -Fe.n))
			local tAlin = math.max(0, angCheg - math.rad(Est.caminhoTolAng or 45)) / gA
			local tTotal = tCam + tAlin + F.anuncio + 0.5 + (Est.caminhoFolga or 0.3)
			-- 02/12 (opcao (b) do usuario): a ORDEM do dono tem margem propria (caminhoMargemOrdem); a IA sozinha segue com caminhoMargem
			-- 02/12: na queda curta (PvP) a ordem nao usa margem: com menos de caminhoMargemOrdemMin s restantes o anuncio + contato
			-- ja quase nao cabem, e com margem ela era aceita e desistia 0,5 s depois. Sem margem: so finaliza se a conta exata couber.
			local margem
			if Q.ordem then
				margem = (resta >= (Est.caminhoMargemOrdemMin or 0)) and (Est.caminhoMargemOrdem or 0) or 0
			else
				margem = Est.caminhoMargem or 0
			end
			local cabe = tTotal <= resta + margem   -- margem calibrada: a estimativa e pessimista
			logIA(L, string.format("finalizacao: caminho estimado %.2f s (trajeto %.2f + alinhar %.2f [chegada %.0f graus] + anuncio/contato) vs levanta em %.2f s -> %s%s",
				tTotal, tCam, tAlin, math.deg(angCheg), resta, cabe and "cabe" or "NAO cabe", #pts > 1 and " (contorna)" or ""))
			if not cabe and Est.caminhoPoupa then
				Q.fin = false; Q.motivo = string.format("caminho ate o flanco nao cabe (%.1f s > %.1f s)", tTotal, resta)
				I.contDecisao.finalizar -= 1; I.contDecisao.poupar += 1
				logIA(L, "QUEDA de " .. a.Name .. " -> POUPAR (revisto ao escolher o flanco): " .. Q.motivo)
				mudarPlano(L, I, "Vigiar", Q.motivo, agora)
				if L.estado == "Livre" then pararMov(L, I, "Repouso"); if not Q.ordem then L.C.acao("Rosnar", 0.15) end end   -- 01/12: ordem do dono recusada nao rosna
				return
			end
		end
		local Fl = Q.flanco
		local pp = piv.Position
		local dSpot = flat(Fl.spot - pp).Magnitude
		-- do outro lado do corpo: contorna pela ponta mais perto (cabeca ou cauda) antes de ir ao flanco
		local ladoAtual = flat(pp - Fl.meio):Dot(Fl.n)
		local alvoMov = Fl.spot
		if ladoAtual < (Fl.raioSup or Est.raioTronco * ((a.GetScale and a:GetScale()) or 1)) then
			local ponta = (flat(pp - Fl.meio):Dot(Fl.eixo) >= 0) and 1 or -1
			local alem = (ponta > 0) and (Fl.extF + Est.arcoFolga) or (Fl.extT - Est.arcoFolga)   -- r6: alem da cabeca/cauda reais
			alvoMov = Fl.meio + Fl.eixo * alem + Fl.n * ((Fl.raioSup or Est.raioTronco) + (Fl.frente or Est.frenteBoca))
			alvoMov = Vector3.new(alvoMov.X, pp.Y, alvoMov.Z)
		end
		local faceAlvo = -Fl.n
		local angF = math.deg(math.abs(angAssinado(flat(piv.LookVector), faceAlvo)))
		if alvoMov == Fl.spot and dSpot <= Est.ajusteMax and angF <= Est.giroMax and dist <= F.alcance + 1 and not L.virando then
			pararMov(L, I, "Repouso"); Q.tentou = true
			local enc = CFrame.lookAt(Vector3.new(Fl.spot.X, pp.Y, Fl.spot.Z), Vector3.new(Fl.spot.X, pp.Y, Fl.spot.Z) + faceAlvo)
			local ok, motivo = A.finalizar(L, a, Q.motivo, enc)
			if not ok then Q.fin = false; Q.motivo = "recusada: " .. tostring(motivo); logIA(L, "finalizacao recusada: " .. tostring(motivo)); mudarPlano(L, I, "Vigiar", "recusada: " .. tostring(motivo), agora) end
		elseif alvoMov ~= Fl.spot then                                      -- contornando a cabeca/cauda
			Q.fase = "pre"
			irPara(L, I, noTerritorio(I, alvoMov), "Trote", 1.0, nil, true)       -- r6: contorna trotando (andando nao dava tempo)
		elseif alvoMov == Fl.spot and dSpot <= Est.ajusteMax and angF > Est.giroMax and not L.virando and resta > 2.6 + 1.5 then
			-- r9: no ponto mas de costas (> giroMax): para e vira no lugar com o clipe (com passos), para o lado do corpo
			pararMov(L, I, "Repouso")
			A.virarNoLugar(L, angAssinado(flat(piv.LookVector), faceAlvo) > 0 and 1 or -1)
			logIA(L, string.format("finalizacao: vira no lugar para o flanco (%.0f graus)", angF))
		elseif not L.virando then
			-- r8: vai DIRETO ao ponto do flanco (trota longe, anda perto); o encaixe do rosnado corrige ate 1,5 studs / 135 graus
			-- 29/11: chegando ao longo do corpo (pela cabeca ou cauda) o lobo parava NO ponto virado para fora (> giroMax) e ficava
			-- preso ate a queda acabar ("abandonada ... angulo -128"). So nesse caso (perto do ponto e de costas) recua um pouco
			-- para fora do flanco (ate 2,5 studs) e entra de frente; longe, vai direto como antes (r2 do ajuste: o preparo largo de
			-- 4 studs gastava a queda inteira em ida e volta).
			local fora = flat(pp - Fl.spot):Dot(Fl.n)
			local prep = math.min(Est.preparo, 2.5)
			if not Q.prepFeito and dSpot < 2.5 and angF > Est.giroMax and fora < prep * 0.6 then
				irPara(L, I, noTerritorio(I, Fl.spot + Fl.n * prep), "Andar", 0.4, nil, true)
			else
				if fora >= prep * 0.6 then Q.prepFeito = true end
				-- 01/12: na ORDEM DO DONO o lobo comeca perto e quase de frente; andando em curva (30 graus/s) ele passava do ponto e
				-- orbitava ate o alvo levantar (rastreio: chegava a 1,65 stud e voltava a abrir). Perto e alinhado: ultimo trecho RETO
				-- andando (passoMov mov.reta), girando o corpo para a barriga; o encaixe do rosnado faz o resto. A IA da v171 nao muda.
				local dirS = flat(Fl.spot - pp)
				if Q.ordem and dSpot <= (Est.ordemReta or 3.5) and (dSpot < 0.3 or math.abs(angAssinado(flat(piv.LookVector), dirS)) <= math.rad(Est.ordemRetaAng or 45)) then
					if not (I.mov and I.mov.reta) then I.mov = {ponto = Fl.spot, marcha = "Andar", parar = 0.15, combate = true, reta = true, face = faceAlvo} end
				else
					irPara(L, I, noTerritorio(I, Fl.spot), dSpot > 2.5 and "Trote" or "Andar", 0.25, nil, true)
				end
			end
		end
		return
	end
	-- POUPAR / VIGIAR: nao morde quem esta no chao; fica a distancia, de frente, e retoma a luta quando ele levantar
	if dist < F.vigiarDist - 1.5 then
		local fora = flat(piv.Position - c); fora = fora.Magnitude > 0.1 and fora.Unit or -flat(piv.LookVector).Unit
		irPara(L, I, noTerritorio(I, c + fora * F.vigiarDist), "Andar", 0.8, nil, true)
	elseif I.mov then pararMov(L, I, "Repouso") end
end
-- 21/12 lote "Briga entre lobos" r2 (usuario: "ta mto parado"): a briga anda em rodadas. X = o rival (lobo a pe com IA).
--   rodear: os dois trotam em volta um do outro; atacar: um entra correndo e morde; contra: as vezes o outro responde na hora; e volta a rodear.
-- Devolve a fase e se e a vez deste lobo.
local function vezDoDuelo(L, I, X, agora)
	local D = P.duelo; local XI = X and X.ia; local ult = I.ultimoGolpe and I.ultimoGolpe.t or 0
	if not XI or XI.alvo ~= L.modelo or not XI.v2 or (L.dono == nil and X.dono == nil) or I.multi or XI.multi then   -- 23/12: contra varios nao ha vez (cada rival roubava a do outro e ninguem atacava). O rival olha para outro: roda em volta dele e ataca no intervalo
		I.vez = nil; I.giroRoda = I.giroRoda or (math.random() < 0.5 and -1 or 1)
		if agora - ult >= (I.multi and P.multi.intervalo or XI and XI.multi and P.multi.intervaloSelvagem or D.intervalo) then return "atacar", true end
		return agora - ult < (I.multi and 0.3 or D.aposGolpe) and "atacar" or "rodear", false
	end
	local V = I.vez
	if not V or V ~= XI.vez or (V.a ~= L and V.b ~= L) then
		V = {a = L, b = X, de = math.random() < 0.5 and L or X, fase = "rodear", desde = agora, espera = entre2(D.estuda), giro = math.random() < 0.5 and -1 or 1, c0 = (L.modelo:GetPivot().Position + X.modelo:GetPivot().Position) / 2}; I.vez = V; XI.vez = V
	end
	local de = V.de; local ug = de.ia and de.ia.ultimoGolpe and de.ia.ultimoGolpe.t or 0
	if V.fase == "rodear" then
		if agora - V.desde > V.espera and de.estado == "Livre" then V.fase = "atacar"; V.desde = agora end
	else
		local bateu = ug > V.desde and agora - ug > D.aposGolpe and de.estado == "Livre"
		local passou = agora - V.desde > (V.fase == "contra" and D.contraMax or D.vezMax) + (ug > V.desde and 2 or 0)
		if bateu or passou then
			local outro = de == V.a and V.b or V.a
			if bateu and V.fase == "atacar" and math.random() < D.contra then V.fase = "contra"; V.de = outro
			else
				if V.fase == "atacar" then V.de = outro end                           -- quem respondeu tambem comeca a proxima
				V.fase = "rodear"; V.espera = entre2(D.estuda); if math.random() < 0.5 then V.giro = -V.giro end
			end
			V.desde = agora
		end
	end
	return V.fase, V.de == L
end
-- 23/12 lote "Alcateia contra quem foge": em grupo atras de quem corre, cada um numa faixa: o mais perto vai direto, o 2o abre
-- para o lado dele e o 3o vai pelo outro lado e corta pela frente (antes todos miravam o mesmo ponto, atras do alvo)
local function faixaAlcateia(L, I, a, pred, vA)
	local B, LQ = I.bando, AL and AL.leque
	if not B or not LQ or not AL.ligado or L.dono or flat(vA).Magnitude < LQ.vel then return pred, false end
	local pa = a:GetPivot().Position
	local meus = {}
	for _, x in ipairs(B.m) do if A.vivo(x) and x.ia and x.ia.alvo == a then meus[#meus + 1] = x end end
	if #meus < 2 then return pred, false end
	table.sort(meus, function(p, q) return flat(p.modelo:GetPivot().Position - pa).Magnitude < flat(q.modelo:GetPivot().Position - pa).Magnitude end)
	local k = table.find(meus, L) or 1
	if k == 1 then return pred, false end
	local u = flat(vA).Unit; local lado = Vector3.new(-u.Z, 0, u.X)
	local s = flat(L.modelo:GetPivot().Position - pa):Dot(lado) >= 0 and 1 or -1
	if k >= 3 then s = flat(meus[2].modelo:GetPivot().Position - pa):Dot(lado) >= 0 and -1 or 1 end      -- o 3o pelo lado oposto ao 2o
	local agora = os.clock()      -- lado ESTAVEL (Codex): troca de faixa no maximo a cada LQ.fixa s, para nao cruzar com o companheiro
	if k >= 3 then
		-- o 3o fica SEMPRE do lado oposto ao lado fixado do 2o (conferencia do Codex: os dois podiam manter o mesmo lado quando a ordem trocava)
		local f2 = meus[2].ia and meus[2].ia.faixaLado
		if f2 and agora - f2.t < LQ.fixa then s = -f2.s end
		I.faixaLado = {s = s, t = agora}
	elseif I.faixaLado and agora - I.faixaLado.t < LQ.fixa then s = I.faixaLado.s else I.faixaLado = {s = s, t = agora} end
	-- ponto de ENCONTRO: onde este lobo chega junto com o alvo (corta a curva por dentro em vez de correr atras)
	local rel, v, sp = flat(pa - L.modelo:GetPivot().Position), flat(vA), P.velocidades.Corrida * 0.9
	local qa, qb, qc = v:Dot(v) - sp * sp, 2 * rel:Dot(v), rel:Dot(rel)
	local t = LQ.tMax
	if qa < -0.01 then t = math.clamp((-qb - math.sqrt(math.max(qb * qb - 4 * qa * qc, 0))) / (2 * qa), 0.3, LQ.tMax) end
	return pa + v * t + lado * s * LQ.lado + u * (k == 2 and LQ.frente2 or LQ.corte), true
end
-- 23/12 lote "Lobo contra alcateia": lado de rodar que foge do selvagem mais perto (fora o alvo): +1/-1, ou nil se ninguem perto
local function ladoVazio(L, I, alvo, centro, rel)
	local dP
	for b, e in pairs(I.ameacas) do
		if b ~= alvo and b.Parent and (e.dist or 99) < 20 then
			local r2 = flat(b:GetPivot().Position - centro)
			if r2.Magnitude > 0.5 then local an = angAssinado(rel, r2); if not dP or math.abs(an) < math.abs(dP) then dP = an end end
		end
	end
	return dP and (dP > 0 and -1 or 1)
end
-- recuo e folego do lobo do dono contra varios: em volta do dono (I.posto), longe dos selvagens
local function pertoDoDono(L, I, piv)
	local rel = flat(piv.Position - I.posto); if rel.Magnitude < 0.5 then rel = -flat(piv.LookVector) end
	local s = ladoVazio(L, I, nil, I.posto, rel) or I.ladoRecuo or 1; I.ladoRecuo = s
	return I.posto + girar(rel.Unit, math.rad(65 * s)) * P.multi.recuoDist     -- roda em volta do dono, sem parar (parado levava mordida)
end
-- revide: outro selvagem encostou na boca (o alvo principal nao esta ao alcance): morde esse e segue no mesmo alvo
local function revidar(L, I, a, agora, piv)
	local MU = P.multi
	if L.estado ~= "Livre" or (L.basicoAte and agora < L.basicoAte) or agora - (I.ultimoGolpe and I.ultimoGolpe.t or 0) < MU.revide then return end
	if I.plano == "Esquivar" or I.plano == "Recuar" then return end
	for b in pairs(I.ameacas) do
		if b ~= a and A.lobos[b] and A.alvoValido(b) then
			local c, dist = A.pontoProximo(b, piv.Position)
			if dist < 9 then
				local g = escolherGolpe(L, I, b, c, dist, angAssinado(flat(piv.LookVector), flat(c - piv.Position)))
				if g and (g.n == "Mordida" or g.n == "Garra") then
					I.revide = b; I.revideAte = agora + 0.6
					golpe(L, I, g.n, g.dados, "revide em " .. b.Name .. ": " .. g.por); return true
				end
			end
		end
	end
end
local function decidirCombate(L, I, a, agora, piv)
	local c, dist = A.pontoProximo(a, piv.Position)
	do local mt = montariaDoCav(a); if mt then local c2, d2 = A.pontoProximo(mt, piv.Position); if d2 and d2 < dist then c, dist = c2, d2 end end end   -- 23/12 r2: montado = distancia ate o corpo do lobo dele (antes "perseguia" o cavaleiro parado atras do lobo)
	local fr = flat(piv.LookVector)
	local angAlvo = angAssinado(fr, flat(c - piv.Position))
	if I.bando and AL.ligado and not ehPresa(a) and not cacaLadrao(I, a, dist) and L.vida / (L.vidaMax or CFG.Vida) > P.desistirVida and not M.temVaga(L, I, agora) then return M.cercar(L, I, a, agora, piv, angAlvo, dist) end   -- 11/12 (vale tambem para finalizar)
	local critico = I.bando and AL.ligado and L.vida / (L.vidaMax or CFG.Vida) <= P.desistirVida       -- 11/12: na alcateia, com vida critica foge antes de finalizar
	if not critico and a:GetAttribute("Caido") and (a:GetAttribute("CaidoAte") or 0) > workspace:GetServerTimeNow() then
		-- so decide finalizar/poupar com o alvo ENFRAQUECIDO; forte, a queda so abre vantagem (golpes normais, sem golpe final)
		local vA = (a:GetAttribute("Vida") or 0) / math.max(a:GetAttribute("VidaMax") or CFG.Vida, 1)
		local caiAte = a:GetAttribute("CaidoAte")
		if vA <= CFG.Controle.finalizar.vidaAlvoMax or L.modelo:GetAttribute("DecisaoQueda") or (I.queda and I.queda.alvo == a) then
			return decidirQueda(L, I, a, agora, piv, c, dist, angAlvo)
		elseif I.quedaAprov ~= caiAte then
			I.quedaAprov = caiAte; I.contDecisao = I.contDecisao or {finalizar = 0, poupar = 0}
			I.contDecisao.aproveitar = (I.contDecisao.aproveitar or 0) + 1
			logIA(L, string.format("QUEDA de %s -> APROVEITA: alvo ainda forte (vida %.0f%% > %.0f%%), golpes normais sem finalizar", a.Name, vA * 100, CFG.Controle.finalizar.vidaAlvoMax * 100))
		end
	elseif I.queda and I.queda.alvo == a then
		logIA(L, string.format("%s levantou: retoma a luta (%s)", a.Name, I.queda.fin and "finalizacao nao concluida" or "poupado")); I.queda = nil
	end
	local vidaF = L.vida / (L.vidaMax or CFG.Vida)
	local anun = ataqueAnunciado(L, a, dist)
	-- 21/12: briga lobo x lobo a pe (selvagem x lobo do jogador): encara, um de cada vez (P.duelo). Jogador, montado e presa: como antes.
	local X = A.lobos[a]
	-- 22/12 lote "Selvagem contra pessoa": o selvagem tambem roda, entra e sai contra o JOGADOR a pe (antes chegava e mordia parado)
	local pessoa = SV and SV.ligado and SV.rodaPessoa and not L.dono and not X and Players:GetPlayerFromCharacter(a) ~= nil
	-- 23/12 lote "Lobo do jogador contra outra especie": defendendo o dono de outra especie (urso...), o lobo do jogador tambem roda, entra, morde e sai
	-- (antes: ciclo entrar/abrir de longe, 0-1 golpe em 25 s). A alcateia selvagem contra outra especie continua como aprovado em 23/12.
	if not pessoa and SV and SV.ligado and SV.rodaPessoa and L.dono and not X and a:GetAttribute("Criatura") == true and not A.ehLobo(a) and not ehPresa(a) and not Players:GetPlayerFromCharacter(a) then pessoa = true end
	local duelo = P.duelo and (X and X.ia and not X.montada and not X.nadando or pessoa) and not L.montada and not L.nadando and dist <= (I.duelo and P.duelo.raioSai or P.duelo.raio)
	if duelo then
		local para = flat(c - piv.Position)
		local bl, por = bloqueado(L, piv.Position, para.Magnitude > 0.1 and para.Unit or fr.Unit, math.min(P.sonda, dist))
		if bl and por ~= "corpo do alvo" then duelo = false end
	end
	-- 23/12 lote "outra especie": o passo da briga nao achou caminho por 0,8 s (tronco ou dono entre o lobo e o alvo): sai da briga por
	-- 2,5 s e contorna pelo andar normal (arco + desvio do PathfindingService); depois volta a rodar/entrar/morder
	--   vigia: contra pessoa/outra especie, 5 s de briga sem tentar golpe (roda indo e voltando junto a um tronco) tambem contorna
	local semGolpe = duelo and pessoa and agora - math.max(I.ultimoGolpe and I.ultimoGolpe.t or 0, I.dueloDesde or agora) > 5
	if duelo and (I.duelTravado and agora - I.duelTravado > 0.8 or I.travadoDesde and os.clock() - I.travadoDesde > 1.5 or semGolpe) then I.semDueloAte = agora + (I.multi and 1.2 or 2.5); I.duelTravado = nil; logIA(L, semGolpe and "briga: 5 s sem golpe (tronco/dono no caminho), contorna e volta" or "briga: travado (tronco/dono no caminho), contorna e volta") end
	if I.semDueloAte and agora < I.semDueloAte then duelo = false end
	if duelo then I.dueloDesde = I.dueloDesde or agora else I.dueloDesde = nil end
	I.duelo = duelo or nil
	local faseD, minhaVez; if duelo then faseD, minhaVez = vezDoDuelo(L, I, X, agora) end
	minhaVez = minhaVez and faseD ~= "rodear"
	if I.multi and duelo then                                                     -- 23/12: encostado sem conseguir morder (ficou 150 s assim num teste): abre e tenta outro
		if minhaVez then
			I.vezDesde = I.vezDesde or agora
			if agora - math.max(I.ultimoGolpe and I.ultimoGolpe.t or 0, I.vezDesde) > P.multi.semMorder then
				I.reAte = agora + 0.8; I.vezDesde = nil; I.giroRoda = -(I.giroRoda or 1); I.evita = a; I.evitaAte = agora + 4
				logIA(L, "contra varios: sem conseguir morder " .. a.Name .. ", abre e troca")
			end
		else I.vezDesde = nil end
		if I.reAte and agora < I.reAte then minhaVez = false; faseD = "rodear" end
	end
	if not duelo then I.vez = nil end
	if I.vidaAnt and L.vida < I.vidaAnt then I.golpesTrocados += 1 end      -- golpe recebido tambem conta como troca
	I.vidaAnt = L.vida
	-- 1) escolha do PLANO (sobreposicoes duras primeiro, como no duelo tatico)
	local novo, motivo
	if vidaF <= P.desistirVida and not I.defesa then novo, motivo = "Desistir", string.format("vida critica %.0f%%", vidaF * 100)
	elseif anun and (not I.esquivouAte or agora > I.esquivouAte + (duelo and P.duelo.esquiva - P.esquiva.intervalo or 0)) then novo, motivo = "Esquivar", "ataque anunciado: " .. anun
	elseif I.plano == "Esquivar" and agora - I.planoDesde < P.esquiva.duracao then novo = "Esquivar"
	elseif I.plano == "Recuperar" and I.multi and agora - I.planoDesde > P.multi.folegoMax and L.energia >= P.recuo.energia then novo, motivo = "Pressionar", "folego recuperado: volta a luta"
	elseif I.plano == "Recuperar" and (L.energia < P.recuo.recuperarAte or agora - I.planoDesde < P.recuo.minSeg) and dist > P.recuo.defenderDentro then novo = "Recuperar"
	elseif I.plano == "Recuar" and dist < P.recuo.dist and agora - I.planoDesde < P.recuo.maxSeg then novo = "Recuar"
	elseif I.plano == "Recuar" then novo, motivo = "Recuperar", string.format("abriu distancia %.1f em %.1f s; recupera folego", dist, agora - I.planoDesde); I.recuoPendente = nil
	elseif vidaF < P.recuo.vida and (not I.recuouVida or I.recuoPendente or I.multi and agora - (I.recuouEm or 0) > P.multi.recuoCada) then   -- recuo interrompido por esquiva continua pendente
		novo, motivo = "Recuar", string.format("vida baixa %.0f%%%s", vidaF * 100, I.recuoPendente and " (retoma o recuo)" or ""); I.recuouVida = true; I.recuoPendente = true; I.recuouEm = agora
	elseif L.energia < P.recuo.energia then novo, motivo = "Recuar", string.format("energia baixa %.0f", L.energia)
	elseif dist > P.perseguirDesde then novo, motivo = "Perseguir", string.format("alvo a %.1f", dist)
	elseif I.plano == "Flanquear" and I.flanco and agora < I.flanco.ate then novo = "Flanquear"
	else
		-- flanquear quando o alvo encara o lobo e ja houve troca de golpes (o espaco do lado e checado ao iniciar)
		local cf = a:GetPivot(); local encarado = flat(cf.LookVector).Unit:Dot(flat(piv.Position - cf.Position).Unit) > math.cos(math.rad(P.flanco.encarado))
		if encarado and I.golpesTrocados >= P.flanco.aposGolpes and dist < P.pressaoAte and (agora - (I.ultimoFlanco or 0)) > P.flanco.intervalo then
			novo, motivo = "Flanquear", string.format("encarado apos %d golpes", I.golpesTrocados)
		else novo, motivo = "Pressionar", string.format("alvo a %.1f", dist) end
	end
	-- 14/12 (decisao do usuario): selvagem contra JOGADOR corre ate ele e morde PARADO (sem rodear nem flanquear)
	I.mordeParado = SV and SV.ligado and SV.mordeParado and not L.dono and not duelo and Players:GetPlayerFromCharacter(a) ~= nil and not cacaLadrao(I, a, dist) or nil   -- 26/12: atras do ladrao de ovo morde correndo
	if I.mordeParado and novo == "Flanquear" then novo, motivo = "Pressionar", "morde parado" end
	if duelo and (novo == "Flanquear" or novo == "Perseguir") then novo, motivo = "Pressionar", "briga de lobos: encara" end
	-- 23/12 lote "Alcateia contra quem foge": alcateia contra PESSOA que corre e ja esta longe: persegue (cada um na sua faixa), nao fica rodando
	if AL and AL.ligado and AL.leque and I.bando and not L.dono and (novo == "Pressionar" or novo == "Flanquear") and dist > AL.leque.perto
		and flat(A.velAlvo(a)).Magnitude > AL.leque.vel and Players:GetPlayerFromCharacter(a) then novo, motivo = "Perseguir", string.format("alcateia: alvo correndo a %.1f", dist) end
	local presa = (ehPresa(a) or cacaLadrao(I, a, dist)) and not L.dono                          -- 11/12: presa so foge: corre atras sem rodear
	if presa and (dist > 7 or A.velAlvo(a).Magnitude > 3) and novo ~= "Desistir" then novo, motivo = "Perseguir", "presa fugindo" end
	I.cacando = presa
	if novo ~= I.plano then
		if podeTrocar(I, novo, agora) or I.plano == "Recuperar" or I.plano == "Esquivar" or I.plano == "Recuar" or I.plano == "Vigiar" or I.plano == "Finalizar" then mudarPlano(L, I, novo, motivo or "continua", agora)
		else novo = I.plano end
	end
	-- 2) LOCOMOCAO do plano (combate: gira em movimento, nunca parado deslizando)
	local alvoCf = a:GetPivot()
	local vA = A.velAlvo(a)
	local plano = I.plano
	if plano == "Perseguir" then
		local t = math.min(dist / P.velocidades.Corrida, P.previsaoMax)       -- breve previsao do alvo
		local pred = c + vA * t
		if presa and vA.Magnitude > 3 then pred += (flat(vA).Unit + fr.Unit).Unit * (ehPresa(a) and 10 or dist > 12 and 10 or 2) end
		if presa and not ehPresa(a) and I.bando and dist > 10 then            -- 26/12: atras do ladrao cada um corre na sua faixa (nao se enroscam)
			local k = (table.find(I.bando.m, L) or 1) - (#I.bando.m + 1) / 2; local v = vA.Magnitude > 3 and flat(vA).Unit or fr.Unit
			pred += Vector3.new(-v.Z, 0, v.X) * k * 9 * math.clamp((dist - 10) / 25, 0, 1)
		end      -- nao freia antes de alcancar
		local faixa = false
		if not presa then pred, faixa = faixaAlcateia(L, I, a, pred, vA) end
		local passou = presa and not ehPresa(a) and dist < 8 and math.abs(angAlvo) > math.rad(35)      -- 26/12: passou do ladrao: segura o passo e volta a ficar com a boca nele
		irPara(L, I, noTerritorio(I, pred), not passou and (dist > P.corridaDesde or faixa or vA.Magnitude > 7 or presa and dist > 9) and "Corrida" or "Trote", presa and vA.Magnitude > 3 and 3 or distMin(L), nil, true)
	elseif plano == "Pressionar" and I.mordeParado then
		-- 14/12: chega de frente e PARA; vira no lugar para alinhar a boca e morde (escolherGolpe abaixo)
		local radial = flat(piv.Position - alvoCf.Position); if radial.Magnitude < 0.1 then radial = -fr end; radial = radial.Unit
		I.fase = nil; I.abrir = nil
		if dist > distMin(L) + 0.9 then
			irPara(L, I, noTerritorio(I, c + radial * (distMin(L) + 0.3) + vA * 0.3), dist > P.pressao.andarAte and "Trote" or "Andar", 0.5, nil, true)
		else
			if I.mov then pararMov(L, I, "Repouso") end
			if math.abs(angAlvo) > math.rad(CFG.Basico.Mordida.cone / 2 - 5) and L.estado == "Livre" and not L.virando and not (L.basicoAte and agora < L.basicoAte) then
				A.virarNoLugar(L, angAlvo > 0 and 1 or -1)
			end
		end
	elseif plano == "Pressionar" and duelo then
		local D, esc = P.duelo, L.esc or 1
		I.fase = nil; I.abrir = nil; I.posHab = nil; I.encostou = nil
		local graus = math.deg(math.abs(angAlvo)); local folga = folgaAlvo(piv, a, esc)
		local alvoP, v, rapido = c, 0, false
		if faseD == "rodear" then
			local V = I.vez
			local meuM = piv.Position + fr.Unit * 2.196 * esc; local delM = X and alvoCf.Position + flat(alvoCf.LookVector).Unit * 2.196 * (X.esc or 1) or alvoCf.Position
			local centro = V and ((meuM + delM) / 2):Lerp(V.c0, D.prende) or delM       -- c0: a briga nao sai andando pelo mapa
			local rel = flat(meuM - centro); if rel.Magnitude < 0.1 then rel = -fr end
			if I.travadoDesde and agora - I.travadoDesde > 0.25 and agora - (I.virouRoda or 0) > 1 then    -- arvore ou borda no caminho: roda para o outro lado
				I.virouRoda = agora; if V then V.giro = -V.giro else I.giroRoda = -(I.giroRoda or 1) end
			end
			local s = V and V.giro or I.giroRoda or 1
			-- 23/12 lote "Alcateia contra pessoa": em grupo contra a pessoa, roda para o lado VAZIO do cerco (longe do companheiro mais perto)
			if pessoa and I.bando and AL.ligado and not V and agora - (I.virouRoda or 0) > 1 then
				local dP
				for _, x in ipairs(I.bando.m) do
					if x ~= L and A.vivo(x) then local r2 = flat(x.modelo:GetPivot().Position - centro); if r2.Magnitude > 0.5 and r2.Magnitude < 30 then local an = angAssinado(rel, r2); if not dP or math.abs(an) < math.abs(dP) then dP = an end end end
				end
				if dP and math.abs(dP) < math.rad(AL.cercoAfasta or 100) then s = dP > 0 and -1 or 1; I.giroRoda = s end
			end
			if I.multi and agora - (I.virouRoda or 0) > 1 then local s2 = ladoVazio(L, I, a, centro, rel); if s2 and s2 ~= I.giroRoda and agora - (I.giroEm or 0) > 0.8 then I.giroRoda = s2; I.giroEm = agora; s = s2 end end   -- sai do meio do cerco
			local p = centro + girar(rel.Unit, math.rad(D.passoRoda * s)) * D.raioRoda * math.clamp((esc + (X and X.esc or esc)) / 2, 0.75, 1.25) * (V and 1 or X and 1.4 or D.rodaPessoa)
			p = noTerritorio(I, p)
			if I.multi and I.travadoDesde and agora - I.travadoDesde > 0.4 then I.reAte = agora + 0.6; I.travadoDesde = nil end   -- 23/12: preso entre os corpos: da um passo para tras e tenta de novo
			local re = I.multi and I.reAte and agora < I.reAte
			if folga >= D.folgaSai and not re then
				if I.mov and I.mov.duelo then I.mov = nil end
				irPara(L, I, p, "Trote", 0.5, nil, true); alvoP = nil
			else                                                                    -- colado: sai recuando e virando para o lado
				alvoP = p; rapido = true
				v = not re and math.deg(math.abs(angAssinado(fr.Unit, flat(p - piv.Position)))) < 60 and P.velocidades.Trote or -D.velRecuo
			end
		elseif faseD == "contra" and not minhaVez or minhaVez and I.vez and (I.ultimoGolpe and I.ultimoGolpe.t or 0) > I.vez.desde and agora - I.ultimoGolpe.t > D.sai then
			if folga < 6 then v = -D.velRecuo; rapido = true end                          -- ja mordeu: sai recuando de frente; quem responde vai atras
		elseif minhaVez then
			rapido = true
			if graus <= D.alinha then v = folga > 5 and P.velocidades.Corrida or folga > 1.5 and P.velocidades.Trote or dist > distMin(L) + 0.1 and P.velocidades.Andar * 1.4 or 0
			elseif folga > 3 and graus < 110 then v = P.velocidades.Trote * 0.6       -- vira ja andando
			elseif I.multi and folga < 3 then v = -D.velDefesa end                     -- 23/12: encostado e torto: abre um passo para conseguir virar
		elseif folga > 1.2 and folga < 5 and not mordendo(X) then v = -D.velDefesa end    -- o outro vem: cede um passo de frente para ele
		if alvoP then
			local m = I.mov
			if m and m.duelo then m.ponto = alvoP; m.v = v; m.rapido = rapido else I.mov = {duelo = true, ponto = alvoP, v = v, rapido = rapido} end
		end
	elseif plano == "Pressionar" then
		-- 19/11 (duelo "parado"): pressao em CICLOS de entrar e abrir, sem estacionar na faixa de alcance.
		--   ENTRAR: arco curto ate a distancia de contato, de um lado (P.pressao.arco), mordendo/arranhando ANDANDO (r7).
		--   ABRIR: depois de N golpes, ou colado sem golpe pronto, ou desalinhado, sai trotando em arco para o lado
		--   (P.pressao.abrirAng/abrirRaio) e reentra por outro angulo. Troca de lado quando o alvo encara o lado atual,
		--   quando o lado esta bloqueado ou a cada entrada alternada. O destino acompanha o alvo a cada decisao.
		local PP = P.pressao
		local ctr = alvoCf.Position
		local radial = flat(piv.Position - ctr); if radial.Magnitude < 0.1 then radial = -fr end; radial = radial.Unit
		local rSup = math.max(0.5, (flat(c - ctr)).Magnitude)          -- raio da superficie do alvo do lado do lobo
		I.fase = I.fase or "entrar"
		-- reentra so com espaco (>= reentrarMin) ou quando o tempo de abrir estoura de vez (evita abrir/reentrar colado)
		if I.fase == "abrir" and I.abrir and ((agora > I.abrir.ate or (I.mov and I.mov.chegou)) and dist >= PP.reentrarMin * (L.esc or 1) or agora > I.abrir.ate + 1.0) then
			I.fase = "entrar"; I.abrir = nil; I.golpesEntrada = 0
			logIA(L, string.format("reentra pela %s (alvo a %.1f)", (I.ladoFlanco or 1) > 0 and "esquerda" or "direita", dist))
		end
		if I.fase == "entrar" then
			local deFrente = math.deg(math.abs(angAlvo)) <= CFG.Basico.Mordida.cone / 2
			local ultimoT = I.ultimoGolpe and I.ultimoGolpe.t or 0
			local colado = dist <= distMin(L) + 0.3
			local motivo = nil
			-- r7: golpe basico em curso (ate o contato) NAO e interrompido por abrir/virar: antes o lobo virava antes do dente chegar
			local golpeEmCurso = (L.basicoAte and agora < L.basicoAte) or (agora - ultimoT < PP.esperaContato)
			if I.posHab and L.estado == "Livre" then motivo = "saida apos " .. I.posHab; I.posHab = nil
			elseif I.encostou and agora - I.encostou < 0.4 and not golpeEmCurso then motivo = "silhueta encostada no rival"; I.encostou = nil
			elseif (I.golpesEntrada or 0) >= I.estilo.golpesPorEntrada and agora - ultimoT > PP.esperaContato then motivo = string.format("%d golpes na entrada", I.golpesEntrada)
			elseif colado and not deFrente and not golpeEmCurso then motivo = string.format("colado e desalinhado %.0f graus", math.deg(math.abs(angAlvo)))
			elseif colado and agora - ultimoT > PP.coladoMax and not (L.basicoAte and agora < L.basicoAte) then motivo = "colado sem golpe pronto" end
			if motivo then
				-- lado de saida: se o alvo encara o lado atual ou se o lado esta bloqueado, troca
				local lado = I.ladoFlanco or 1
				if flat(alvoCf.LookVector).Unit:Dot(radial) > 0.6 then lado = -lado end
				local p2 = ctr + girar(radial, math.rad(I.estilo.abrirAng * lado)) * (rSup + I.estilo.abrirRaio * (L.esc or 1))
				local dp = flat(p2 - piv.Position)
				if dp.Magnitude > 0.5 and bloqueado(L, piv.Position, dp.Unit, math.min(P.sonda, dp.Magnitude)) then
					lado = -lado; p2 = ctr + girar(radial, math.rad(I.estilo.abrirAng * lado)) * (rSup + I.estilo.abrirRaio * (L.esc or 1))
				end
				I.ladoFlanco = lado; I.fase = "abrir"
				I.abrir = {ate = agora + PP.abrirSeg, p = noTerritorio(I, p2)}
				logIA(L, string.format("abre espaco pela %s (%s)", lado > 0 and "esquerda" or "direita", motivo))
			else
				local lado = I.ladoFlanco or 1
				local pEnt
				if dist > PP.retaAte then
					pEnt = ctr + girar(radial, math.rad(I.estilo.arco * lado)) * (rSup + distMin(L)) + vA * 0.4   -- longe: arco curto de um lado
				else
					-- reta final: chega de frente para o ALVO mas pelo lado dele (P.pressao.retaLado graus fora do focinho do
					-- rival), evitando o focinho-com-focinho que travava os dois e pedia giro no lugar
					local lr = I.ladoFlanco or 1
					if PP.retaLado > 0 and flat(alvoCf.LookVector).Unit:Dot(radial) > 0.5 then   -- r5: desligado (retaLado 0) - piorou a precisao
						pEnt = ctr + girar(radial, math.rad(PP.retaLado * lr)) * (rSup + distMin(L) + 0.4) + vA * 0.4
					else
						pEnt = c + radial * (distMin(L) + 0.4) + vA * 0.4                                    -- ja de lado/atras: reto
					end
				end
				irPara(L, I, noTerritorio(I, pEnt), dist > PP.andarAte and "Trote" or "Andar", 0.6, nil, true)
			end
		end
		if I.fase == "abrir" and I.abrir then
			-- o ponto de saida acompanha o alvo (mesmo angulo relativo)
			irPara(L, I, I.abrir.p + vA * 0.3, "Trote", 1.5, nil, true)
		end
	elseif plano == "Flanquear" and I.encostou and agora - I.encostou < 0.4 then
		mudarPlano(L, I, "Pressionar", "silhueta encostada no flanco: abre espaco", agora)
	elseif plano == "Flanquear" then
		if not I.flanco then
			local raio = flat(piv.Position - alvoCf.Position); local r = math.max(raio.Magnitude, dist + 4)
			local lado
			for _, s in ipairs({I.ladoFlanco or 1, -(I.ladoFlanco or 1)}) do
				local p2 = alvoCf.Position + girar(raio.Unit, math.rad(P.flanco.angulo * s)) * r
				local dp = flat(p2 - piv.Position)
				if dp.Magnitude > 0.5 and not bloqueado(L, piv.Position, dp.Unit, math.min(P.sonda, dp.Magnitude)) then lado = s; break end
			end
			if not lado then I.ultimoFlanco = agora; mudarPlano(L, I, "Pressionar", "sem espaco para flanquear", agora)
			else
				I.ladoFlanco = lado; I.ultimoFlanco = agora; I.golpesTrocados = 0
				I.flanco = {ate = agora + P.flanco.duracao, lado = lado, r = r}
				logIA(L, string.format("flanco pela %s (raio %.1f)", lado > 0 and "esquerda" or "direita", r))
			end
		end
		if I.flanco then
			local raio = flat(piv.Position - alvoCf.Position)
			local p2 = alvoCf.Position + girar(raio.Unit, math.rad(40 * I.flanco.lado)) * I.flanco.r
			irPara(L, I, noTerritorio(I, p2), "Trote", 1.5, nil, true)
			-- ao chegar no lado do alvo (fora do olhar dele), volta a pressionar
			local fa = flat(alvoCf.LookVector).Unit:Dot(flat(piv.Position - alvoCf.Position).Unit)
			if fa < math.cos(math.rad(70)) then I.flanco.ate = 0; mudarPlano(L, I, "Pressionar", "chegou ao flanco do alvo", agora) end
		end
	elseif plano == "Esquivar" then
		if not I.esquiva then
			-- sai da linha do golpe: perpendicular a linha alvo-lobo, no lado do flanco, um pouco para longe do alvo.
			-- Salto sem alvo so se essa direcao estiver ate P.esquiva.angulo da frente (o kit alinha o corpo na decolagem:
			-- giro maior seria um estalo); senao trota para o lado girando em movimento.
			local lado = I.ladoFlanco or 1
			local linha = flat(piv.Position - alvoCf.Position); if linha.Magnitude < 0.1 then linha = -fr end
			local rumo = girar(linha.Unit, math.rad((90 - 20) * lado))
			I.esquiva = true; I.esquivouAte = agora + P.esquiva.intervalo
			local angR = math.deg(math.abs(angAssinado(fr, rumo)))
			local feito = A.esquivaDesloc(L, a, "ativa")          -- 19/11: pequeno teleporte lateral (servidor valida)
			if feito then pararMov(L, I, nil); I.planoDesde = agora - P.esquiva.duracao + 0.2 end   -- retoma logo apos o deslocamento
			if not feito and angR <= P.esquiva.angulo and L.energia >= CFG.SaltoPredatorio.energiaSemAlvo + P.reservaEnergia then
				feito = golpe(L, I, "SaltoPredatorio", noTerritorio(I, piv.Position + rumo * P.esquiva.salto), string.format("esquiva lateral (salto sem alvo, %.0f graus da frente)", angR))
			end
			if not feito then
				-- a trote: mais para LONGE do alvo (40 graus da linha), girando em movimento
				local rumoT = girar(linha.Unit, math.rad(40 * lado))
				logIA(L, string.format("esquiva a trote para longe (%.0f graus da frente)", math.deg(math.abs(angAssinado(fr, rumoT)))))
				irPara(L, I, noTerritorio(I, piv.Position + rumoT * 10), "Trote", 1.5, nil, true)
			end
		end
	elseif plano == "Recuar" then
		local fora = flat(piv.Position - alvoCf.Position); if fora.Magnitude < 0.1 then fora = -fr end
		local p2 = noTerritorio(I, alvoCf.Position + fora.Unit * (P.recuo.dist + 4))
		if flat(p2 - piv.Position).Magnitude < 3 then          -- encurralado na coleira: recua contornando para o lado
			p2 = noTerritorio(I, piv.Position + girar(fora.Unit, math.rad(80 * (I.ladoFlanco or 1))) * 10)
		end
		if I.multi then p2 = pertoDoDono(L, I, piv) end
		irPara(L, I, p2, I.multi and flat(p2 - piv.Position).Magnitude > 9 and "Corrida" or "Trote", 1.5, nil, true)   -- contra varios: corre (a trote eles alcancavam)
	elseif plano == "Recuperar" then
		-- ronda andando em arco a distancia (recupera energia; nao fica girando parado)
		local raio = flat(piv.Position - alvoCf.Position); if raio.Magnitude < 1 then raio = -fr end
		local p2 = alvoCf.Position + girar(raio.Unit, math.rad(25 * (I.ladoFlanco or 1))) * math.max(P.recuo.dist, raio.Magnitude)
		if I.multi then p2 = pertoDoDono(L, I, piv) end
		irPara(L, I, noTerritorio(I, p2), I.multi and "Trote" or "Andar", 1.0, nil, true)
		if L.energia >= P.recuo.recuperarAte - 0.5 and agora - I.planoDesde >= P.recuo.minSeg then mudarPlano(L, I, "Pressionar", string.format("folego recuperado (energia %.0f)", L.energia), agora) end
	elseif plano == "Desistir" then
		-- vida critica: volta ao posto; so se defende se o alvo encostar
		irPara(L, I, I.posto, "Trote", G.voltaPostoDist, nil, true)
	end
	if I.plano ~= "Esquivar" then I.esquiva = nil end
	-- 3) GOLPE (planos ofensivos; recuperando/desistindo so se o alvo encostar)
	local defesa = (I.plano == "Recuperar" or I.plano == "Desistir") and dist <= P.recuo.defenderDentro
	if (I.plano == "Pressionar" or I.plano == "Perseguir" or I.plano == "Flanquear" or defesa) and (not duelo or minhaVez)
		and L.estado == "Livre" and not (L.basicoAte and agora < L.basicoAte) and agora - (I.ultimoGolpe and I.ultimoGolpe.t or 0) >= P.intervaloGolpes then
		local melhor, desc = escolherGolpe(L, I, a, c, dist, angAlvo)
		if melhor then
			if melhor.n == "Investida" or melhor.n == "SaltoPredatorio" or melhor.n == "UivoAncestral" then pararMov(L, I, "Repouso") end
			golpe(L, I, melhor.n, melhor.dados, melhor.por)
		else
			-- registra o motivo de nao atacar (so quando muda, para nao inundar)
			local parts = {} for n, r in pairs(desc) do table.insert(parts, n .. ": " .. r) end; table.sort(parts)
			local s = table.concat(parts, "; ")
			if s ~= I.ultimoDesc and agora - (I.ultimoDescT or 0) > 1.5 then I.ultimoDesc = s; I.ultimoDescT = agora; A.logc("IA_BLOQUEIO", L, s) end
		end
	end
	if I.multi then revidar(L, I, a, agora, piv) end
end

local function jogadorPerto(pos)
	for _, pl in ipairs(Players:GetPlayers()) do
		local r = pl.Character and pl.Character.PrimaryPart
		if r and (r.Position - pos).Magnitude <= P.raioJogadorPerto then return true end
	end
	return false
end

-- ------------------------------------------------------------------ 10/12 VIDA CALMA do lobo sem dono ("Lobo selvagem vivo")
-- Atividade (I.rot) = lista de passos; cada passo devolve quantos segundos esperar, "andar" (espera chegar) ou false (desiste).
-- L.deitado = corpo no chao (nao anda, nao luta ate levantar); L.dormindo = dormindo (so acorda com alguem perto ou golpe).
local function entre(f) return f[1] + math.random() * (f[2] - f[1]) end
local DEITADO = {Deitado = true, Descanso = true, DormirEnrolado = true}
local function novinho(L) return L.idade == "Filhote" or L.idade == "Jovem" end     -- 20/12: brinca
local function caminhoLivre(L, de, ate)
	local d = flat(ate - de); if d.Magnitude < 0.5 then return true end
	local u, p = d.Unit, de
	for r = 0, d.Magnitude, 4 do
		local x = de + u * r; local y = A.chaoY(L, x); if not y then return false end
		p = Vector3.new(x.X, y, x.Z)
		if A.agua.funda(L, p) or bloqueado(L, p, u, 6) then return false end
	end
	return not A.agua.funda(L, p + u * 7)
end
local function pontoPatrulha(L, I)
	local pos = L.modelo:GetPivot().Position
	for _ = 1, 8 do
		local a = math.random() * 2 * math.pi
		local p = I.posto + Vector3.new(math.cos(a), 0, math.sin(a)) * entre(V.patrulhaRaio)
		if flat(p - pos).Magnitude > 7 and caminhoLivre(L, pos, p) then return p end
	end
end
-- beira da agua rasa perto do posto: devolve onde o lobo para e a direcao da agua
local function margem(L, I)
	local ini = math.random(16); local mq, mu, mt                          -- melhor: de frente para a agua (os dois lados na mesma altura)
	for i = 1, 16 do
		local a = (ini + i) * math.pi / 8; local u = Vector3.new(math.cos(a), 0, math.sin(a))
		for r = 1, V.aguaRaio, 1 do
			local p = I.posto + u * r; local s = A.agua.superficie(p)
			if s then
				-- para no primeiro ponto (de tras para a frente) em que, com o corpo inclinado na rampa (patas em 0,5 e 5,3), o
				-- focinho chega na altura da agua; as patas da frente podem pisar no raso, nunca na funda
				for d = V.focinho - 0.8, 1.5, -0.5 do
					local q = p - u * d; local y, yF = A.chaoY(L, q + u * 0.5), A.chaoY(L, q + u * 5.3)
					local yB = y and yF and y + (yF - y) / 4.8 * (V.focinho - 0.5)
					if yB and yB - s < V.beberDesnivel and yB - s > -1 then
						if A.agua.funda(L, q) or A.agua.funda(L, q + u * 4) then break end
						local lado = Vector3.new(-u.Z, 0, u.X); local yE, yD = A.chaoY(L, q + u * 3 + lado), A.chaoY(L, q + u * 3 - lado)
						local torto = yE and yD and math.abs(yE - yD) or 9
						for _, x in pairs(A.lobos) do                        -- 11/12: cada lobo da alcateia bebe no seu lugar
							local xi = x ~= L and x.ia; if xi and xi.rot and xi.rot.nome == "beber" and xi.bebeP and flat(xi.bebeP - q).Magnitude < 5 then torto += 9 end
						end
						if not mt or torto < mt - 0.05 then mq, mu, mt = q, u, torto end
						break
					end
				end
				break
			end
		end
	end
	return mq, mu
end
local function tocarVida(L, nome, vel, fade) vel = vel or 1; L.C.acao(nome, fade or 0.4, vel); return A.duracao(nome) / vel - 0.25 end
local function andarAte(L, I, p, marcha, parar) irPara(L, I, NIN.fora(p, L.esc or 1), marcha, parar or 1.5, "Repouso"); I.mov.vida = true; return "andar" end
local function passoDeitar(L, I) return function()
	if I.mov then pararMov(L, I, "Repouso") end
	L.deitado = true; local d = tocarVida(L, "Deitar")
	task.delay(0.6, function() if L.deitado and not I.lev and vivoIA(L) then L.C.base("Deitado", 0.3) end end)
	return d
end end
local function passoOlhar(L, I) return function()
	local n = ({"Observar", "OlharTras", "Farejar", "Observar"})[math.random(4)]
	if n == I.ultimoOlhar then n = "Observar" end; I.ultimoOlhar = n
	if n == "Farejar" then L.C.base("Farejar", 0.4); return 4 end
	return tocarVida(L, n)
end end
local ROTINA = {}
function ROTINA.patrulha(L, I)
	local s = {}
	for _ = 1, math.random(V.patrulhaPontos[1], V.patrulhaPontos[2]) do
		table.insert(s, function()
			local p = pontoPatrulha(L, I); if not p then return false end
			return andarAte(L, I, p, math.random() < 0.3 and "FarejarAndando" or "Andar")
		end)
		table.insert(s, passoOlhar(L, I))
		table.insert(s, function() if L.C.baseNome == "Farejar" then L.C.base("Repouso", 0.5) end; return 0.6 end)
	end
	return s
end
function ROTINA.olhar(L, I) return {passoOlhar(L, I)} end
-- 14/12 lote "Lobos vivos na floresta e ovo" (decisao do usuario): PASSEIO entre os pontos de lobo do mapa. So o lider da
-- alcateia (o grupo acompanha) ou o solitario. Anda em pernas de PS.perna studs; chegando, o ponto vira o posto (base) dele e
-- do grupo. Dormir longe da toca vira "voltar" (casa). Travou no caminho: desiste e fica onde esta.
local function pernas(L, I, dest, fim)
	local s = {}
	local de = L.modelo:GetPivot().Position
	local d = flat(dest - de); local n = math.max(1, math.ceil(d.Magnitude / PS.perna))
	for k = 1, n do
		local p = de + d * (k / n)
		table.insert(s, function() local y = A.chaoY(L, p); if y then p = Vector3.new(p.X, y, p.Z) end
			I.rot.precisaChegar = true; return andarAte(L, I, p, flat(p - L.modelo:GetPivot().Position).Magnitude > 25 and "Trote" or "Andar", 4) end)
	end
	table.insert(s, function() fim(); return 0.5 end)
	table.insert(s, passoOlhar(L, I))
	return s
end
local function novaBase(L, I, p)
	local B = I.bando
	for _, x in ipairs(B and B.m or {L}) do
		if x.ia then x.ia.base = p; x.ia.posto = p end
	end
end
function ROTINA.viajar(L, I)
	if not (PS and PS.ligado and A.pontosRota) or (I.bando and I.bando.lider ~= L) then return nil end
	local pos = L.modelo:GetPivot().Position
	local cand = {}
	for _, p in ipairs(A.pontosRota()) do
		local d = flat(p - pos).Magnitude
		if d >= PS.distMin and d <= PS.distMax and not (I.bando and flat(p - I.casa).Magnitude > PS.alcateiaMax) and not A.agua.superficie(p) then table.insert(cand, p) end
	end
	if #cand == 0 then return nil end
	local dest = cand[math.random(#cand)]
	logIA(L, string.format("passeio: vai para %.0f,%.0f (%.0f studs)", dest.X, dest.Z, flat(dest - pos).Magnitude))
	return pernas(L, I, dest, function() novaBase(L, I, dest); logIA(L, "passeio: chegou") end)
end
function ROTINA.voltar(L, I)
	if I.bando and I.bando.lider ~= L then return nil end
	logIA(L, "passeio: volta para a toca")
	return pernas(L, I, I.casa, function() novaBase(L, I, nil); for _, x in ipairs(I.bando and I.bando.m or {L}) do if x.ia then x.ia.posto = x.ia.casa end end
		I.forcaRot = "dormir"; I.proxRot = 0; I.forcaAte = os.clock() + 20 end)    -- chegou: dorme (conferencia do Codex 14/12)
end
-- 20/12 lote "Finalizar o Lobo": senta (as vezes uiva sentado), cava, espreita e da o bote, sauda, e o filhote brinca
local function passosSentar(L, I, uiva)
	local s = {
		function() if I.mov then pararMov(L, I, "Repouso") end
			task.delay(1.0, function() if I.rot and vivoIA(L) and L.C.acaoNome == "Sentar" then L.C.base("Sentado", 0.3) end end)
			return tocarVida(L, "Sentar") end,
		function() return entre(V.sentarSeg) end}
	if uiva then table.insert(s, function() return tocarVida(L, "UivoSentado") end); table.insert(s, function() return 1.2 end) end
	table.insert(s, function() local d = tocarVida(L, "LevantarSentado", 1, 0.3)
		task.delay(0.5, function() if L.C.baseNome == "Sentado" then L.C.base("Repouso", 0.3) end end); return d end)
	return s
end
function ROTINA.uivo(L, I)
	local x = math.random()
	if x < 0.35 then return passosSentar(L, I, true) end
	return {function() return tocarVida(L, x < 0.7 and "UivoEmPe" or "Uivo") end}
end
function ROTINA.sentar(L, I) return passosSentar(L, I, A.noite() and math.random() < 0.3) end
function ROTINA.cavar(L, I) return {function() return tocarVida(L, "Cavar") end, function() L.C.base("Farejar", 0.4); return 2.5 end, function() L.C.base("Repouso", 0.5); return 0.4 end} end
function ROTINA.espreitar(L, I)                                             -- viu algo no capim: vai rente ao chao e da o bote
	local pos = L.modelo:GetPivot().Position; local fr = flat(L.modelo:GetPivot().LookVector).Unit
	for _, g in ipairs({0, 25, -25, 50, -50}) do
		local p = pos + girar(fr, math.rad(g)) * 7
		if caminhoLivre(L, pos, p + girar(fr, math.rad(g)) * 3) and not A.agua.superficie(p) then
			return {function() return andarAte(L, I, p, "Espreita", 1.5) end, function() return tocarVida(L, "Bote", 1, 0.3) end, function() L.C.base("Farejar", 0.4); return 2 end,
				function() L.C.base("Repouso", 0.5); return 0.4 end}
		end
	end
end
function ROTINA.saudar(L, I)
	return {function() return 0.3 end, function() return tocarVida(L, "Saudacao", 1, 0.3) end}
end
function ROTINA.brincar(L, I)
	local op = {"ConviteBrincar", "PulinhoBrincar", "PerseguirRabo", "RolarBarriga"}; local s = {}
	for _ = 1, 2 do local n = table.remove(op, math.random(#op)); table.insert(s, function() return tocarVida(L, n, 1, 0.25) end); table.insert(s, function() return entre({0.4, 1.2}) end) end
	return s
end
function ROTINA.beber(L, I)
	local q, u = margem(L, I); if not q then return nil end
	I.bebeP = q
	return {function() local p = q - u * 11
			local rel = flat(q - L.modelo:GetPivot().Position); local frente = rel:Dot(u)
			if frente > 4 and (rel - u * frente).Magnitude < 2 then return 0 end                -- ja esta de frente para o ponto: nao da a volta
			if caminhoLivre(L, L.modelo:GetPivot().Position, p) then return andarAte(L, I, p, "Andar", 2.5) end
			return 0 end,
		function() I.rot.precisaChegar = true; return andarAte(L, I, q, "Andar", 3) end,
		-- ultimos studs: a curva do Andar e larga demais para acertar a beira. Vira no lugar se preciso e vai reto, de frente para a agua
		function() if math.abs(angAssinado(flat(L.modelo:GetPivot().LookVector).Unit, u)) > math.rad(50) then
				A.virarNoLugar(L, angAssinado(flat(L.modelo:GetPivot().LookVector).Unit, u) > 0 and 1 or -1) end
			return 0.3 end,
		function() andarAte(L, I, q, "Andar", 0.4); I.mov.reta = true; I.mov.face = u; return "andar" end,
		function()
			local piv = L.modelo:GetPivot()
			if not A.agua.superficie(piv.Position + flat(piv.LookVector).Unit * V.focinho) then logIA(L, "vida: nao alcancou a agua"); return false end
			return tocarVida(L, "Beber")
		end}
end
function ROTINA.lamber(L, I)
	return {passoDeitar(L, I), function() return tocarVida(L, "LamberPata", 1, 0.7) end, function() I.lev = 0; return 0 end}
end
function ROTINA.dormir(L, I)
	if math.random() < (novinho(L) and 0.7 or 0.4) then                        -- 20/12: dorme enrolado
		return {passoDeitar(L, I),
			function() L.dormindo = true; L.modelo:SetAttribute("Dormindo", true); L.C.base("DormirEnrolado", 1.2); return entre(V.dormirSeg) end,
			function() I.lev = 0; return 0 end}
	end
	return {passoDeitar(L, I),
		function() tocarVida(L, "Adormecer"); return 0.8 end,
		function() L.dormindo = true; L.modelo:SetAttribute("Dormindo", true); L.C.base("Descanso", 0.3); return entre(V.dormirSeg) end,
		function() I.lev = 0; return 0 end}
end
-- 11/12: comer a presa abatida (B.comida.pos); cada lobo por um lado
function ROTINA.comer(L, I)
	local B = I.bando; local F = B and B.comida; if not F then return nil end
	local u0 = flat(L.modelo:GetPivot().Position - F.pos); u0 = u0.Magnitude > 0.5 and u0.Unit or -flat(L.modelo:GetPivot().LookVector).Unit
	local u
	for _, g in ipairs({0, 60, -60, 100, -100, 120, -120, 150, -150, 180}) do
		local v = girar(u0, math.rad(g)); local livre = true
		for x, w in pairs(F.lados) do if x ~= L and math.abs(angAssinado(v, w)) < math.rad(115) then livre = false end end
		if livre then u = v; break end
	end
	u = u or u0; F.lados[L] = u
	local q = F.pos + u * AL.comerDist
	local function emFrente() return math.abs(angAssinado(flat(L.modelo:GetPivot().LookVector), -u)) < math.rad(50) end
	return {
		function() if emFrente() and flat(L.modelo:GetPivot().Position - F.pos):Dot(u) > AL.comerDist + 2 then return 0 end
			return andarAte(L, I, F.pos + u * (AL.comerDist + 7), "Trote", 2.5) end,
		function() if not emFrente() then A.virarNoLugar(L, angAssinado(flat(L.modelo:GetPivot().LookVector), -u) > 0 and 1 or -1) end return 0.3 end,
		function() return andarAte(L, I, q, "Andar", 3) end,
		function() if not emFrente() then A.virarNoLugar(L, angAssinado(flat(L.modelo:GetPivot().LookVector), -u) > 0 and 1 or -1) end return 0.3 end,
		function() andarAte(L, I, q, "Andar", 0.4); I.mov.reta = true; I.mov.face = -u; return "andar" end,
		function() return tocarVida(L, "Comer") end}
end
-- levantar do chao (e acordar antes, se dormia). pressa = susto/golpe. true = ainda levantando.
local function levantar(L, I, agora, pressa)
	if not L.deitado then return false end
	local e = I.lev
	if type(e) ~= "table" then
		e = {}; I.lev = e
		if L.dormindo and L.C.baseNome == "DormirEnrolado" then                 -- 20/12: desenrola antes de levantar
			L.C.base("Deitado", pressa and 0.35 or 0.9); e.t2 = agora + (pressa and 0.35 or 1)
		elseif L.dormindo then
			local v = pressa and 3 or 1.2
			L.C.acao("Despertar", 0.3, v); e.t2 = agora + A.duracao("Despertar") / v - 0.3
			task.delay(0.5, function() if L.deitado and vivoIA(L) then L.C.base("Deitado", 0.3) end end)
		else e.t2 = agora end
		e.v = pressa and 2 or 1
	end
	if e.t2 and agora >= e.t2 then
		e.t2 = nil; e.fim = agora + A.duracao("LevantarDeitado") / e.v - 0.1
		L.dormindo = nil; L.modelo:SetAttribute("Dormindo", nil)
		L.C.acao("LevantarDeitado", 0.4, e.v)
		task.delay(0.6, function() if L.deitado and vivoIA(L) then L.C.base("Repouso", 0.2) end end)
	end
	if e.fim and agora >= e.fim and (L.baixou or 0) < 0.02 then L.deitado = nil; I.lev = nil; if DEITADO[L.C.baseNome] then L.C.base("Repouso", 0.2) end; return false end
	return true
end
local function largarVida(L, I, motivo)                 -- fim ou interrupcao: volta ao repouso (o levantar vem depois)
	local R = I.rot; I.rot = nil; if not R then return end
	logIA(L, string.format("vida: %s %s", R.nome, motivo))
	if not L.deitado then
		if I.mov then pararMov(L, I, "Repouso") elseif L.C.baseNome == "Farejar" or L.C.baseNome == "Sentado" then L.C.base("Repouso", 0.3) end
		local f = L.C.acaoNome and L.C.faixas[L.C.acaoNome]
		if motivo ~= "fim" and f and f.IsPlaying and VIDACLIPE[L.C.acaoNome] then f:Stop(0.25) end
	end
	L.modelo:SetAttribute("Vida_Atividade", nil)
end
local function cairNoChao(L, I)                          -- derrubado/morto no meio: o kit assume o corpo
	I.rot = nil; I.lev = nil; I.mov = nil; L.deitado = nil; L.dormindo = nil
	L.modelo:SetAttribute("Dormindo", nil); L.modelo:SetAttribute("Vida_Atividade", nil)
	if DEITADO[L.C.baseNome] or L.C.baseNome == "Sentado" then L.C.base("Repouso", 0.3) end
end
local function comecarVida(L, I, nome, agora)
	-- 14/12: dormir longe da toca -> primeiro volta (lider/solitario; o grupo acompanha)
	if nome == "dormir" and PS and PS.ligado and I.casa and not (I.bando and I.bando.lider ~= L) and flat(L.modelo:GetPivot().Position - I.casa).Magnitude > PS.voltarDist then nome = "voltar" end
	local s = ROTINA[nome](L, I)
	I.rotFeita = I.rotFeita or {}; I.rotFeita[nome] = agora
	if not s then logIA(L, "vida: sem lugar para " .. nome); return false end
	I.rot = {nome = nome, passos = s, i = 0, ate = 0}; I.ultimaRot = nome
	L.modelo:SetAttribute("Vida_Atividade", nome); logIA(L, "vida: " .. nome)
	local B = I.bando                                              -- 11/12: o grupo acompanha o lider
	if B and B.lider == L and (nome == "viajar" or nome == "voltar") then          -- 14/12: o grupo levanta e acompanha o lider
		for _, x in ipairs(B.m) do if x ~= L and x.ia and x.ia.rot then largarVida(x, x.ia, "interrompida (lider viaja)") end end
	end
	if B and B.lider == L and (nome == "beber" or nome == "dormir" or nome == "uivo") then
		for _, x in ipairs(B.m) do if x ~= L and x.ia then if x.ia.rot and not x.dormindo and nome ~= "dormir" then largarVida(x, x.ia, "interrompida (lider)") end; x.ia.forcaRot = nome; x.ia.forcaAte = agora + 20; x.ia.proxRot = agora + entre({1, 3}) end end
	end
	return true
end
local function escolherVida(L, I, agora)
	if I.forcaRot == "dormir" and A.agua.superficie(L.modelo:GetPivot().Position) then I.forcaRot = nil end
	if I.forcaRot then local n = I.forcaRot; I.forcaRot = nil; return comecarVida(L, I, n, agora) end
	local Bl = I.bando and I.bando.lider; local rl = Bl and Bl ~= L and Bl.ia and Bl.ia.rot
	if rl and (rl.nome == "patrulha" or rl.nome == "viajar" or rl.nome == "voltar") then return end   -- 11/12: o lider esta andando: acompanha, nao deita
	local pesos, soma = {}, 0
	local molhado = A.agua.superficie(L.modelo:GetPivot().Position) ~= nil            -- 11/12: nao deita dentro d'agua
	for n, w in pairs(A.noite() and V.noite or V.dia) do
		local ult = I.rotFeita and I.rotFeita[n]
		if molhado and (n == "dormir" or n == "lamber" or n == "sentar" or n == "cavar" or n == "espreitar") then continue end
		if I.bando and I.bando.lider ~= L and n ~= "olhar" and n ~= "lamber" and n ~= "sentar" and n ~= "cavar" then continue end        -- 11/12: o resto vem do lider
		if not (ult and agora - ult < (V.espera[n] or 0)) and not (n == I.ultimaRot and n ~= "patrulha") then pesos[n] = w; soma += w end
	end
	local r = math.random() * soma
	for n, w in pairs(pesos) do r -= w; if r <= 0 then return comecarVida(L, I, n, agora) end end
end
local function passoVida(L, I, agora)
	local R = I.rot
	if L.dormindo and A.noite() then R.ate = 0 end        -- anoiteceu: acorda
	if R.esperaMov then
		local chegou = I.mov and I.mov.chegou
		local travou = not I.mov or agora > R.movAte or (I.travadoDesde and os.clock() - I.travadoDesde > 2)
		if not chegou and not travou then return end
		if I.mov then pararMov(L, I, "Repouso") end
		I.travadoDesde = nil
		R.esperaMov = nil; R.ate = agora + 0.4
		if not chegou and R.precisaChegar then return largarVida(L, I, "desistiu (caminho)") end
	end
	if agora < R.ate or L.virando then return end
	R.i += 1
	local f = R.passos[R.i]
	local d = f and f()
	if d == "andar" then R.esperaMov = true; R.movAte = agora + V.andarMax
	elseif d == false or not f then largarVida(L, I, "fim")
	else R.ate = agora + d end
end
-- chamada a cada decisao: true = a vida calma (ou o levantar) cuidou deste instante
local function vidaCalma(L, I, agora)
	if not (I.rot or L.deitado) then I.levouGolpe = nil; return false end
	local motivo = I.levouGolpe and "golpe" or L.nadando and "agua" or I.investigar and "barulho" or (I.bando and I.bando.caca) and "caca" or nil
	local comendo = I.rot and I.rot.nome == "comer"
	if not motivo then
		for x, e in pairs(I.ameacas) do
			if comendo and e.nivel < 2 and not e.pessoal then continue end
			if not L.dormindo or e.pessoal or (e.dist or 99) <= V.acordaRaio then motivo = x.Name; break end
		end
	end
	if motivo then
		if I.rot then largarVida(L, I, "interrompida (" .. motivo .. ")") end
		if levantar(L, I, agora, true) then return true end
		I.levouGolpe = nil; return false
	end
	if I.rot then passoVida(L, I, agora); if I.rot then return true end end
	I.proxRot = agora + (I.forcaRot and 0 or entre(V.pausa))
	return levantar(L, I, agora, false)
end
-- AVISO antes de atacar: encara e rosna; true = ainda avisando (nao ataca)
local function avisar(L, I, a, agora, piv)
	local e = I.ameacas[a]
	if not V.aviso or not e or e.pessoal or e.autorizado then return false end
	local c, dist = A.pontoProximo(a, piv.Position)
	if I.plano ~= "Avisar" or not e.avisoT or agora - (e.avisoUlt or 0) > 1.5 then e.avisoT = agora; e.avisoDist = dist end
	e.avisoUlt = agora
	if I.plano ~= "Avisar" then mudarPlano(L, I, "Avisar", string.format("%s a %.1f", a.Name, dist), agora); I.rosnaEm = 0 end
	local t = agora - e.avisoT
	local avancou = t >= 1.5 and (dist <= e.avisoDist - V.avisoAvanca or (e.avisoDist > V.avisoPerto and dist <= V.avisoPerto))
	local fora = flat(c - piv.Position); local foge = fora.Magnitude > 0.1 and A.velAlvo(a):Dot(fora.Unit) >= 2
	if avancou or (t >= V.avisoSeg and (not foge or t >= V.avisoMax)) then
		e.autorizado = true
		logIA(L, string.format("aviso ignorado por %s (%s, %.1f s): ataca", a.Name, avancou and "avancou" or "ficou perto", t))
		local f = L.C.faixas.RosnadoAmeaca; if f and f.IsPlaying then f:Stop(0.2) end
		return false
	end
	if I.mov then pararMov(L, I, "Repouso") end
	if L.estado == "Livre" and not L.virando then
		local ang = angAssinado(flat(piv.LookVector), fora)
		if math.abs(ang) > math.rad(50) then
			local f = L.C.faixas.RosnadoAmeaca; if f and f.IsPlaying then f:Stop(0.15); I.rosnaEm = 0 end
			A.virarNoLugar(L, ang > 0 and 1 or -1)
			e.avisoGiros = (e.avisoGiros or 0) + 1; if e.avisoGiros <= 2 then e.avisoT = agora + 0.8 end      -- o prazo conta depois de encarar
		elseif agora >= (I.rosnaEm or 0) then I.rosnaEm = agora + A.duracao("RosnadoAmeaca"); L.C.acao("RosnadoAmeaca", 0.25) end
	end
	return true
end
function M.sofreu(L) local I = L.ia; if I and I.v2 and (L.deitado or I.rot) then I.levouGolpe = true; I.proxima = 0 end end
function M.forcarVida(L, nome) local I = L.ia; if not I or not ROTINA[nome] then return false end; largarVida(L, I, "trocada"); I.forcaRot = nome; I.proxRot = 0; return true end

-- ------------------------------------------------------------------ 11/12 ALCATEIA E CACA (so lobos sem dono; decisoes do usuario)
-- I.bando = B = {m = {lobos}, lider, caca, comida, vagas, fomeEm}. Cada lobo tem a sua casa (I.casa); a IA de cada um continua a mesma.
function M.alcateia(Ls, cf)
	local B = {m = Ls, lider = Ls[1], vagas = {}, fomeEm = os.clock() + entre(AL.fomeSeg)}
	for k, x in ipairs(Ls) do
		local I = x.ia; I.bando = B; I.ladoBando = k == 2 and -1 or 1
		I.casa = x.modelo:GetPivot().Position; I.posto = I.casa; x.modelo:SetAttribute("Alcateia", k == 1 and "lider" or "membro")
	end
	logIA(Ls[1], "alcateia de " .. #Ls)
	return B
end
function M.fome(L) local I = L and L.ia; if I and I.bando then I.bando.fomeEm = 0; I.bando.proxBusca = 0; return true end return false end
function M.bando(L)
	local B = L and L.ia and L.ia.bando; if not B then return nil end
	local n = 0 for _ in pairs(B.vagas) do n += 1 end
	return {lider = B.lider.modelo.Name, vagas = n, caca = B.caca and B.caca.fase, comida = B.comida ~= nil}
end
-- vez de morder: no maximo AL.maxMordendo lobos; quem espera cerca. So troca com alguem esperando e sem golpe em curso.
local function ocupado(x) return x.estado ~= "Livre" or x.dashando or (x.basicoAte and os.clock() < x.basicoAte) end
function M.temVaga(L, I, agora)
	local B = I.bando; local n, espera = 0, false
	for _, x in ipairs(B.m) do if A.vivo(x) and x.ia and x.ia.alvo and not B.vagas[x] then espera = true end end
	for x, t in pairs(B.vagas) do
		if not A.vivo(x) or not x.ia or not x.ia.alvo or (espera and agora >= t and not ocupado(x)) then
			B.vagas[x] = nil; if x.ia then x.ia.vagaEsp = agora + AL.vagaPausa end
		else n += 1 end
	end
	if B.vagas[L] then return true end
	if n < AL.maxMordendo and agora >= (I.vagaEsp or 0) then
		B.vagas[L] = agora + entre(AL.vagaSeg); logIA(L, "alcateia: minha vez")
		local f = L.C.faixas.RosnadoAmeaca; if f and f.IsPlaying then f:Stop(0.2) end
		return true
	end
	return ocupado(L)
end
function M.cercar(L, I, a, agora, piv, angAlvo, dist)
	if I.plano ~= "Cercar" then mudarPlano(L, I, "Cercar", "espera a vez", agora); I.rosnaEm = agora + 1 end
	local ctr = a:GetPivot().Position
	-- 23/12 lote "Alcateia contra quem foge": alvo correndo: quem espera a vez corre junto na sua faixa (nao fica parado montando o cerco)
	do local vA = A.velAlvo(a); local p, faixa = faixaAlcateia(L, I, a, ctr + flat(vA) * 0.6, vA)
		if faixa then I.cercando = true; irPara(L, I, noTerritorio(I, p), "Corrida", 2, nil, true); return end
	end
	local raio = flat(piv.Position - ctr); if raio.Magnitude < 0.5 then raio = -flat(piv.LookVector) end
	local soma = Vector3.zero
	for _, x in ipairs(I.bando.m) do
		if x ~= L and A.vivo(x) then local d = flat(x.modelo:GetPivot().Position - ctr); if d.Magnitude > 0.5 then soma += d.Unit end end
	end
	local ang = soma.Magnitude > 0.2 and angAssinado(raio, -soma) or 0      -- vai para o lado que falta no cerco
	local R = AL.cercoDist + math.max(0, raio.Magnitude - dist)
	if math.abs(ang) > math.rad(I.cercando and 15 or 35) or math.abs(raio.Magnitude - R) > (I.cercando and 2 or 5) then
		I.cercando = true
		local lim = math.rad(35)
		irPara(L, I, noTerritorio(I, ctr + girar(raio.Unit, math.clamp(ang, -lim, lim)) * R), raio.Magnitude > R + 14 and "Corrida" or "Trote", 1.5, nil, true)
		return
	end
	I.cercando = nil
	-- 23/12 lote "Alcateia contra pessoa": espera a vez andando de um lado para o outro no seu lugar do cerco (nao fica parado)
	local CP = AL.cercoPasso
	if CP and I.cercoAte and agora < I.cercoAte and I.mov then return end
	if CP and agora >= (I.cercoPassoEm or 0) and L.estado == "Livre" and not L.virando then
		I.cercoPassoEm = agora + CP[2] + math.random() * CP[3]; I.cercoLado = -(I.cercoLado or 1); I.cercoAte = agora + CP[2]
		irPara(L, I, noTerritorio(I, ctr + girar(raio.Unit, math.rad(CP[1] * I.cercoLado)) * R), "Andar", 1.2, nil, true)
		return
	end
	if I.mov then pararMov(L, I, "Repouso") end
	if L.estado ~= "Livre" or L.virando then return end
	if math.abs(angAlvo) > math.rad(P.virarParado) then A.virarNoLugar(L, angAlvo > 0 and 1 or -1)
	elseif agora >= (I.rosnaEm or 0) then I.rosnaEm = agora + AL.rosnaSeg; L.C.acao("RosnadoAmeaca", 0.25) end
end
-- membro calmo: acompanha o lider. true = cuidou deste instante
local function acompanhar(L, I)
	local Ld = I.bando.lider; if Ld == L or not Ld.ia then return false end
	local lp = Ld.modelo:GetPivot(); local u = flat(lp.LookVector).Unit; local pos = L.modelo:GetPivot().Position
	local p = lp.Position - u * AL.atras + Vector3.new(-u.Z, 0, u.X) * (AL.lado * I.ladoBando)
	if not caminhoLivre(L, pos, p) then p = lp.Position - u * 9 end
	local d = flat(p - pos).Magnitude
	if d <= 3 or (not I.segue and d <= AL.folga) then
		if I.segue then I.segue = nil; I.segTrote = nil; if I.mov then pararMov(L, I, "Repouso") end end
		return false
	end
	I.segue = true; I.segTrote = d > (I.segTrote and 6 or AL.trote)
	irPara(L, I, NIN.fora(p, L.esc or 1), I.segTrote and "Trote" or "Andar", 2, "Repouso"); I.mov.vida = true
	return true
end
local function fimCaca(B, motivo, agora)
	local a = B.caca.alvo; B.caca = nil; B.fomeEm = agora + AL.falhouSeg
	logIA(B.lider, "caca encerrada: " .. motivo)
	for _, x in ipairs(B.m) do if x.ia then x.ia.ameacas[a] = nil; if x.ia.alvo == a then x.ia.alvo = nil; x.ia.perdeuPor = "caca encerrada" end end end
end
local function acharPresa(L)
	local melhor, md = nil, math.huge; local pos = L.modelo:GetPivot().Position
	for _, m in ipairs(A.candidatos(L, AL.cacaRaio)) do
		if ehPresa(m) and A.alvoPermitido(L, m) then
			local _, d = A.pontoProximo(m, pos)
			if d < md then melhor, md = m, d end
		end
	end
	return melhor
end
local function alcateiaPasso(L, I, agora, piv)
	local B = I.bando
	if not A.vivo(B.lider) then
		for _, x in ipairs(B.m) do if A.vivo(x) then B.lider = x; x.modelo:SetAttribute("Alcateia", "lider"); logIA(x, "alcateia: novo lider"); break end end
	end
	-- ajuda: inimigo de um (atacou ou ignorou o aviso) = inimigo dos tres
	local inimigo = false
	local ag = L.atacadoPor and agora < L.atacadoPor.ate and L.atacadoPor.alvo
	if ag then ag = cavaleiroDe(ag) end      -- 23/12 r2: golpe do lobo montado = o cavaleiro (antes a alcateia mirava o lobo e so depois passava ao cavaleiro)
	if ag and ag.Parent and ag ~= I.avisouAtaque and A.alvoPermitido(L, ag) then      -- levou um golpe: os tres reagem, mesmo sem ver quem foi
		I.avisouAtaque = ag
		local e = I.ameacas[ag] or {inicio = agora}; I.ameacas[ag] = e
		e.nivel = 3; e.pessoal = true; e.autorizado = true; e.motivo = "atacou a alcateia"; e.t = agora; e.visto = agora; e.ultimaPos = A.centro(ag)
		local _, d = A.pontoProximo(ag, piv.Position); e.dist = d
	elseif not ag then I.avisouAtaque = nil end
	for a, e in pairs(I.ameacas) do
		if e.nivel >= 2 and (e.pessoal or e.autorizado) and not ehPresa(a) then
			inimigo = true
			if e.visto and agora - e.visto < 1 then
				for _, x in ipairs(B.m) do
					if x ~= L and A.vivo(x) and x.ia and A.alvoPermitido(x, a) then
						local _, dp = A.pontoProximo(a, x.ia.posto)
						if dp <= G.coleira + G.raioAmeaca then
							local o = x.ia.ameacas[a]
							if not o or o.nivel < 2 then logIA(x, "alcateia: ajuda " .. L.modelo.Name .. " contra " .. a.Name) end
							o = o or {nivel = 0, inicio = agora}; x.ia.ameacas[a] = o
							local _, d = A.pontoProximo(a, x.modelo:GetPivot().Position)
							o.nivel = math.max(o.nivel, e.nivel); o.autorizado = true; o.pessoal = o.pessoal or e.pessoal
							o.motivo = o.motivo or "alcateia"; o.t = agora; o.ultimaPos = e.ultimaPos; o.dist = d
						end
					end
				end
			end
		end
	end
	if inimigo and (B.caca or B.comida) then
		if B.caca then fimCaca(B, "inimigo por perto", agora) end
		B.comida = nil
	end
	-- caca
	local C = B.caca
	if C and B.lider == L then
		local a = C.alvo
		if not a.Parent then fimCaca(B, "presa sumiu", agora)
		elseif not A.alvoValido(a) then
			local pos = a:GetPivot().Position; local pr = a.PrimaryPart; if pr then pos = pr.Position end
			fimCaca(B, "presa abatida", agora); B.fomeEm = agora + entre(AL.fomeSeg)
			B.comida = {pos = Vector3.new(pos.X, A.chaoY(L, pos) or pos.Y, pos.Z), alvo = a, lados = {}, ate = agora + 60}
			for _, x in ipairs(B.m) do if A.vivo(x) and x.ia then x.ia.vaiComer = true end end
		else
			local c, d = A.pontoProximo(a, piv.Position)
			if C.fase == "rastrear" then
				if d <= AL.bote or A.velAlvo(a).Magnitude > AL.fugaVel then C.fase = "perseguir"; C.t = agora; logIA(L, string.format("caca: persegue %s (a %.0f)", a.Name, d))
				elseif agora - C.t > AL.rastrearSeg then fimCaca(B, "nao chegou perto", agora) end
			else
				for _, x in ipairs(B.m) do if A.vivo(x) then local _, dx = A.pontoProximo(a, x.modelo:GetPivot().Position); d = math.min(d, dx) end end
			end
			if B.caca and C.fase == "perseguir" and (agora - C.t > AL.perseguirSeg or d > AL.perdeDist or flat(c - (I.base or I.casa)).Magnitude > AL.longe) then fimCaca(B, "a presa escapou", agora) end
		end
	elseif not C and B.lider == L and AL.ligado and not B.comida and agora >= B.fomeEm and agora >= (B.proxBusca or 0) and I.plano == "Calmo" and not L.deitado and not L.nadando and L.estado == "Livre" then
		B.proxBusca = agora + 2
		local livre = not next(I.ameacas)
		for _, x in ipairs(B.m) do if A.vivo(x) and x.ia and x.ia.plano ~= "Calmo" then livre = false end end
		local a = livre and jogadorPerto(piv.Position) and acharPresa(L)
		if a then B.caca = {alvo = a, fase = "rastrear", t = agora}; logIA(L, "caca: farejou " .. a.Name); for _, x in ipairs(B.m) do if x.ia then x.ia.proxima = 0 end end end
	end
	C = B.caca
	if C and C.fase == "perseguir" then
		local c, d = A.pontoProximo(C.alvo, piv.Position)
		I.posto = C.alvo:GetPivot().Position
		local e = I.ameacas[C.alvo] or {inicio = agora}; I.ameacas[C.alvo] = e
		e.nivel = 3; e.pessoal = true; e.autorizado = true; e.motivo = "caca"; e.t = agora; e.ultimaPos = c; e.dist = d
	end
	-- comida
	if B.comida and agora > B.comida.ate then B.comida = nil end
	if I.vaiComer then
		if not B.comida then I.vaiComer = nil
		elseif vivoIA(L) and not L.virando and not L.dashando and not (L.basicoAte and agora < L.basicoAte) then
			I.vaiComer = nil; I.posto = B.comida.pos; I.combateAte = nil; I.investigar = nil
			if I.mov then pararMov(L, I, "Repouso") end
			mudarPlano(L, I, "Calmo", "vai comer", agora); I.calmoDesde = agora
			comecarVida(L, I, "comer", agora)
		end
	end
	local base = I.base or I.casa                                -- 14/12: ponto atual do passeio
	if I.posto ~= base and not inimigo and not (C and C.fase == "perseguir") and not I.vaiComer and not (I.rot and I.rot.nome == "comer") then
		I.posto = base
		if I.plano == "Calmo" and not inimigo then mudarPlano(L, I, "Desistir", "volta para casa", agora) end
	end
end
-- rastreando a presa: devagar, abrindo em leque
local function rastrear(L, I, agora, piv)
	local B = I.bando; local C = B.caca
	if I.plano ~= "Cacar" then mudarPlano(L, I, "Cacar", "farejou " .. C.alvo.Name, agora) end
	local ctr = C.alvo:GetPivot().Position; local p = ctr
	if B.lider ~= L then
		local d = flat(B.lider.modelo:GetPivot().Position - ctr)
		if d.Magnitude > 1 then p = ctr + girar(d.Unit, math.rad(40 * I.ladoBando)) * math.min(d.Magnitude, AL.bote) end
	end
	local dist = flat(ctr - piv.Position).Magnitude
	irPara(L, I, p, agora - C.t < AL.farejaSeg and "FarejarAndando" or dist > AL.bote * 2 and "Trote" or "Andar", 3, "Repouso")
end

local function decidir(L, I, agora)
	if L.estado == "Caido" or L.estado == "Levantando" or L.estado == "Finalizando" or L.estado == "Retirado" then if I.rot or L.deitado then cairNoChao(L, I) end return end   -- 19/11
	local piv = L.modelo:GetPivot()
	if not I.offPiv then                                     -- 10/12: nasce com as patas no chao (antes guardava o desnivel do posto e ficava enterrado)
		I.offPiv = L.offPiv or 0
		local y = A.chaoY(L, piv.Position); local d = y and y + I.offPiv - piv.Position.Y or 0
		if math.abs(d) > 0.05 and math.abs(d) < 8 then piv += Vector3.new(0, d, 0); L.modelo:PivotTo(piv) end
	end
	atualizarAmeacas(L, I, agora, piv.Position)
	if I.bando then alcateiaPasso(L, I, agora, piv) end      -- 11/12
	if vidaCalma(L, I, agora) then return end                -- 10/12
	local a = escolherAlvo(L, I)
	if not a and I.bando and I.bando.caca and I.bando.caca.fase == "rastrear" then return rastrear(L, I, agora, piv) end
	if a and avisar(L, I, a, agora, piv) then return end     -- 10/12: avisa antes de atacar
	if a then
		I.combateAte = agora + P.recuperacaoApos
		decidirCombate(L, I, a, agora, piv)
		return
	end
	-- sem alvo de combate
	if I.plano and (I.plano == "Pressionar" or I.plano == "Perseguir" or I.plano == "Flanquear" or I.plano == "Recuar" or I.plano == "Recuperar" or I.plano == "Esquivar" or I.plano == "Cercar" or I.plano == "Cacar") then
		mudarPlano(L, I, I.investigar and "Investigar" or "Desistir", I.perdeuPor or "sem ameaca", agora)
	end
	local alerta = nil
	for x, e in pairs(I.ameacas) do if e.nivel == 1 and (not alerta or (e.dist or 99) < (I.ameacas[alerta].dist or 99)) then alerta = x end end
	if I.plano == "Investigar" or (I.investigar and agora < I.investigar.ate and I.plano ~= "Desistir") then
		if I.plano ~= "Investigar" then mudarPlano(L, I, "Investigar", "ultima posicao de " .. I.investigar.nome, agora) end
		local iv = I.investigar
		if not iv or agora > iv.ate then I.investigar = nil; mudarPlano(L, I, "Desistir", "investigacao sem rastro", agora)
		else
			irPara(L, I, noTerritorio(I, iv.pos), "FarejarAndando", 3, "Farejar")
			if I.mov and I.mov.chegou and not iv.farejou then iv.farejou = agora; logIA(L, "farejando a ultima posicao") end
			if iv.farejou and agora - iv.farejou > P.farejarSeg then I.investigar = nil; mudarPlano(L, I, "Desistir", "rastro frio", agora) end
		end
	elseif alerta then
		if I.plano ~= "Alerta" then mudarPlano(L, I, "Alerta", I.ameacas[alerta].motivo .. " (" .. alerta.Name .. ")", agora); I.alertaAvisou = nil end
		-- encara quem observa: giro grande com VirarE/D; aviso (rosnado) uma vez por intervalo; NAO ataca
		local c = A.centro(alerta); local fr = flat(piv.LookVector)
		local ang = c and angAssinado(fr, flat(c - piv.Position)) or 0
		if L.estado == "Livre" and not L.virando then
			if I.mov then pararMov(L, I, "Repouso") end
			if math.abs(ang) > math.rad(P.virarParado) then A.virarNoLugar(L, ang > 0 and 1 or -1)
			elseif not I.alertaAvisou or agora - I.alertaAvisou > P.avisoIntervalo then
				I.alertaAvisou = agora; L.C.acao(math.abs(ang) < math.rad(30) and "Rosnar" or (math.random() < 0.5 and "LatidoAviso" or "Alerta"), 0.2)
				logIA(L, "aviso (" .. (math.abs(ang) < math.rad(30) and "rosnado" or "alerta") .. ") para " .. alerta.Name .. "; sem ataque")
			end
		end
	elseif I.plano == "Desistir" or (I.plano == "Alerta") then
		if I.plano == "Alerta" then mudarPlano(L, I, "Desistir", "observador foi embora", agora) end
		local d = flat(I.posto - piv.Position).Magnitude
		if d > (I.bando and L ~= I.bando.lider and 10 or G.voltaPostoDist) then      -- 11/12: em alcateia basta chegar perto
			irPara(L, I, I.posto, d > 10 and "Trote" or "Andar", G.voltaPostoDist)
		else
			pararMov(L, I, "Repouso"); I.recuouVida = false
			mudarPlano(L, I, "Calmo", "de volta ao posto", agora)
			I.calmoDesde = agora
		end
	else
		if I.plano ~= "Calmo" then mudarPlano(L, I, "Calmo", "inicio", agora); I.calmoDesde = agora end
		-- calmo: repouso no posto; olha em volta de vez em quando (clipes existentes). Sem patrulha/caca/sono: sem regra.
		if I.forcaRot and I.forcaAte and agora > I.forcaAte then I.forcaRot = nil; I.forcaAte = nil end
		if I.bando and not (I.combateAte and agora < I.combateAte) and vivoIA(L) and not L.virando and not (I.forcaRot and agora >= (I.proxRot or 0) and not I.segue) and acompanhar(L, I) then return end   -- 11/12
		if V.ligado then
			if L.estado == "Livre" and not L.virando and not L.nadando and not (L.sacodeAte and agora < L.sacodeAte) and not (I.combateAte and agora < I.combateAte)
				and jogadorPerto(piv.Position) and agora >= (I.proxRot or (I.calmoDesde or agora) + V.pausa[1]) then
				if not escolherVida(L, I, agora) then I.proxRot = agora + 2 end
			end
		elseif L.estado == "Livre" and not L.virando and not I.mov and agora - (I.ultimoIdle or I.calmoDesde or agora) > P.idleIntervalo then
			I.ultimoIdle = agora
			local lista = {"Observar", "Farejar", "OlharTras"}
			local n = lista[(I.contIdle or 0) % #lista + 1]; I.contIdle = (I.contIdle or 0) + 1
			if n == "Farejar" then L.C.base("Farejar", 0.4); task.delay(4, function() if I.plano == "Calmo" and not I.mov and not I.pausado and L.C.baseNome == "Farejar" then L.C.base("Repouso", 0.5) end end)
			else L.C.acao(n, 0.3) end
			logIA(L, "calmo: " .. n)
		end
	end
	if I.plano == "Calmo" and I.combateAte and agora < I.combateAte then
		-- logo apos o combate: recuperacao (sacode o corpo uma vez)
		if not I.sacudiu then I.sacudiu = true; L.C.acao("Sacudir", 0.2); logIA(L, "recuperacao apos combate (sacudir)") end
	else I.sacudiu = nil end
end

-- ------------------------------------------------------------------ 01/12 ORDEM DO DONO: finalizar (decisoes do usuario 30/11)
-- O lobo do dono nunca decide sozinho. Quando o dono pede (K.ordemFinalizar ja conferiu dono, lobo livre, alvo e condicoes),
-- um estado de IA TEMPORARIO (I.ordem) leva o lobo ao flanco pelo MESMO ramo da IA (decidirQueda: flanco, estimativa do
-- caminho, contorno, encaixe e A.finalizar). Nao decide combate, nao persegue, nao troca de alvo; acaba quando a finalizacao
-- termina, e recusada/cancelada, o alvo levanta ou o lobo e interrompido, e devolve o lobo ao dono (montaria/seguir voltam).
local function encerrarOrdem(L, I, ok, motivo)
	if L.ia ~= I then return end
	if I.mov then pararMov(L, I, "Repouso") end
	L.ia = nil; L.ordemFin = nil
	L.modelo:SetAttribute("PlanoIA", nil); L.modelo:SetAttribute("OrdemFinalizar", nil)
	I.resultado = {ok = ok, motivo = motivo}
	logIA(L, string.format("ORDEM do dono: %s (%s)", ok and "concluida" or "encerrada", tostring(motivo)))
	if not I.silencio and A.avisar then A.avisar(L, "Finalizar", ok, motivo) end
end
local function ordemPasso(L, I, agora)
	local Q = I.queda; local a = Q and Q.alvo
	if os.clock() - I.ordemT0 > 9 then return encerrarOrdem(L, I, false, "tempo esgotado") end
	if L.estado == "Finalizando" then return end
	if not Q.fin then return encerrarOrdem(L, I, false, Q.motivo) end
	if Q.tentou then
		local u = A.ultimaFinalizacao and A.ultimaFinalizacao()
		local r = (u and a and u.alvo == a.Name) and u.resultado or "?"
		if r == "cancelada" then return encerrarOrdem(L, I, false, "cancelada: " .. tostring(u.motivo)) end
		return encerrarOrdem(L, I, r == "retirada" or r == "morte", "finalizacao: " .. tostring(r))
	end
	if L.estado ~= "Livre" then return encerrarOrdem(L, I, false, "lobo interrompido (" .. tostring(L.estado) .. ")") end
	if not (a and a.Parent) or not a:GetAttribute("Caido") or (a:GetAttribute("CaidoAte") or 0) <= workspace:GetServerTimeNow() then
		return encerrarOrdem(L, I, false, "alvo levantou")
	end
	local piv = L.modelo:GetPivot()
	local c, dist = A.pontoProximo(a, piv.Position)
	local angAlvo = angAssinado(flat(piv.LookVector), flat(c - piv.Position))
	decidirQueda(L, I, a, agora, piv, c, dist, angAlvo)
	if not Q.fin then return encerrarOrdem(L, I, false, Q.motivo) end
end
function M.ordemFinalizar(L, a)
	if L.ia then return false, "lobo com IA propria" end
	local piv = L.modelo:GetPivot()
	local I = {v2 = true, ordem = true, posto = a:GetPivot().Position, ameacas = {}, historico = {}, bloqueios = {}, contagem = {},
		contPlanos = {}, golpesTrocados = 0, proxima = 0, andando = false, ladoFlanco = 1,
		estilo = {arco = 0, abrirAng = 0, abrirRaio = 0, golpesPorEntrada = 1}, contDecisao = {finalizar = 1, poupar = 0}, ordemT0 = os.clock()}
	local y = A.chaoY(L, piv.Position); I.offPiv = y and (piv.Position.Y - y) or 0
	I.queda = {alvo = a, caiAte = a:GetAttribute("CaidoAte") or 0, fin = true, motivo = "ordem do dono", t = os.clock(), ordem = true}
	L.ia = I; L.ordemFin = true; L.modelo:SetAttribute("OrdemFinalizar", a.Name)
	logIA(L, "ORDEM do dono: finalizar " .. a.Name)
	-- primeiro passo aqui mesmo: flanco + estimativa do caminho. Nao cabendo, recusa na hora (sem rosnar e sem mover)
	I.silencio = true
	local ok, err = pcall(ordemPasso, L, I, os.clock())
	I.silencio = nil
	if not ok then encerrarOrdem(L, I, false, "erro: " .. tostring(err)); return false, "erro interno" end
	if L.ia ~= I then return false, (I.resultado and I.resultado.motivo) or "recusada" end
	return true, "aproximando do flanco"
end

-- ------------------------------------------------------------------ 10/12 DEFESA DO DONO e DESCANSO (lobo do jogador; regra 19)
-- L.inimigos = quem bateu no dono (K.donoAtacado). A luta e a MESMA da IA do lobo selvagem (decidirCombate), sem territorio, sem aviso
-- e sem desistir; nunca finaliza caido sozinho. Termina com os inimigos fora de combate, o lobo morto ou o dono mandando.
local function soltarIA(L)
	local I = L.ia; if not I then return end
	if I.mov then pararMov(L, I, "Repouso") end
	L.ia = nil; L.seguindo = false; L.esperaPos = nil; L.descansando = nil
	L.modelo:SetAttribute("PlanoIA", nil); L.modelo:SetAttribute("Defendendo", nil); L.modelo:SetAttribute("Descansando", nil)
end
function M.encerrarDefesa(L, motivo)
	L.inimigos = nil
	if L.ia and L.ia.defesa then logIA(L, "DEFESA do dono encerrada (" .. motivo .. ")"); soltarIA(L) end
end
local function defesaPasso(L, I, agora)
	if L.montada then return M.encerrarDefesa(L, "montado") end
	if L.estado == "Caido" or L.estado == "Levantando" or L.estado == "Finalizando" or L.estado == "Retirado" then I.mov = nil; return end
	local piv = L.modelo:GetPivot(); local algum = false
	-- 14/12 (regra 19; bug do video 14/12: perseguia ate 1600 studs): luta so perto do dono; longe dele, esquece o inimigo
	local ch = L.dono and L.dono.Character; local hD = ch and ch:FindFirstChildOfClass("Humanoid")
	local rDono = ch and ch.Parent and hD and hD.Health > 0 and ch.PrimaryPart   -- fora do mundo, morto ou renascendo = sem dono
	local raio = DF and DF.raio or 35
	if not rDono then return M.encerrarDefesa(L, "dono sem personagem") end   -- conferencia do Codex 14/12: nunca persegue sem o dono
	for a in pairs(L.inimigos or {}) do
		local dDono = select(2, A.pontoProximo(a, rDono.Position))
		if not a.Parent or not A.alvoValido(a) then L.inimigos[a] = nil; I.ameacas[a] = nil
		elseif A.protegido(L, a) then I.ameacas[a] = nil
		elseif dDono > raio then L.inimigos[a] = nil; I.ameacas[a] = nil; logIA(L, string.format("DEFESA: %s longe do dono (%.0f): volta", a.Name, dDono))
		else
			local c, dist = A.pontoProximo(a, piv.Position)
			local e = I.ameacas[a] or {inicio = agora}; I.ameacas[a] = e; algum = true
			e.nivel = 3; e.pessoal = true; e.autorizado = true; e.motivo = "atacou o dono"; e.t = agora; e.ultimaPos = c; e.dist = dist
		end
	end
	-- 24/12 revisao: inimigo que caiu sai de L.inimigos em verDefesa, mas a ameaca ficava aqui e o lobo mordia o corpo morto
	for a in pairs(I.ameacas) do if not (L.inimigos and L.inimigos[a]) then I.ameacas[a] = nil end end
	if I.alvo and not I.ameacas[I.alvo] then I.alvo = nil end
	if not algum then return M.encerrarDefesa(L, "inimigos fora de combate") end
	-- 23/12 lote "Lobo contra alcateia": 2+ lobos selvagens lutando perto (PvP e luta contra um so: como antes)
	local nS, resta, outro = 0, false, false
	for b, e in pairs(I.ameacas) do local x = A.lobos[b]
		if x and not x.dono then resta = true; if (e.dist or 99) <= P.multi.raio and not (x.ia and x.ia.plano == "Desistir") then nS += 1 end else outro = true end
	end
	I.multi = P.multi.ligado and not outro and resta and (I.multi or nS >= 2) or nil      -- comecou contra varios: segue assim ate o ultimo
	local a = escolherAlvo(L, I)
	if not a then return end
	I.posto = rDono.Position                                     -- 14/12: a "coleira" e o dono (antes andava com o inimigo)
	I.lim = raio
	decidirCombate(L, I, a, agora, piv)
end
local function novaIA(L, campo)
	local piv = L.modelo:GetPivot(); local I = M.ligar(L, piv.Position)
	local y = A.chaoY(L, piv.Position); I.offPiv = L.offPiv or (y and piv.Position.Y - y) or 0
	I[campo] = true; I.assentou = (L.pitch or 0) ~= 0 or nil; L.seguindo = false
	return I
end
local function verDefesa(L)
	if not L.inimigos or L.montada then return end
	for a in pairs(L.inimigos) do if not a.Parent or not A.alvoValido(a) then L.inimigos[a] = nil end end
	if not next(L.inimigos) then L.inimigos = nil; return end
	if L.ia then if L.ia.descanso then L.ia.levanta = true; L.ia.pressa = true end; return end
	if L.estado ~= "Livre" or L.virando or L.dashando then return end
	for a in pairs(L.inimigos) do
		if not A.protegido(L, a) then
			novaIA(L, "defesa"); L.modelo:SetAttribute("Defendendo", true); logIA(L, "DEFESA do dono contra " .. a.Name); return
		end
	end
end
function M.descansar(L)
	A.pararCurvas(L, 0.2); local I = novaIA(L, "descanso")
	L.modelo:SetAttribute("Descansando", true); logIA(L, "DESCANSO: deita")
	I.deitouEm = os.clock() + passoDeitar(L, I)()
	return true, "deita"
end
local function descansoPasso(L, I, agora)
	if L.estado ~= "Livre" then cairNoChao(L, I); L.descansando = nil; if (L.baixou or 0) < 0.02 then soltarIA(L) end; return end
	if not L.deitado then return soltarIA(L) end
	L.descansando = agora >= I.deitouEm and not I.levanta
	local ch = L.dono and L.dono.Character; local r = ch and ch.PrimaryPart
	if I.levouGolpe then I.levanta = true; I.pressa = true end
	if not r or flat(r.Position - L.modelo:GetPivot().Position).Magnitude > CFG.Descanso.dist then I.levanta = true end
	if I.levanta and agora >= I.deitouEm - 0.5 and not levantar(L, I, agora, I.pressa) then logIA(L, "DESCANSO: de pe"); soltarIA(L) end
end

-- ------------------------------------------------------------------ 14/12 VIDA NO REFUGIO (lote "Refugio da Floresta r160")
-- Decisao do usuario: os animais guardados vivem no Refugio como na floresta. Lobo guardado e visivel ao dono (L.vidaRefugio =
-- area): a mesma vida calma do selvagem (anda pelo campo, bebe no rio, fareja, deita, lambe a pata, dorme) dentro do campo da
-- clareira; quando o dono entra, vem ao encontro dele. Sem combate nem ameacas. Numeros em ConfigKitLobo.RefugioPortal.vida.
local function pontoCampo(L, I)
	local ar = L.vidaRefugio; local pos = L.modelo:GetPivot().Position
	for _ = 1, 12 do
		local a = math.random() * 2 * math.pi
		local p = pos + Vector3.new(math.cos(a), 0, math.sin(a)) * entre(RV.passo)
		if flat(p - (ar.campoCentro or ar.centro)).Magnitude <= (ar.campoRaio or ar.raioCampo) and not A.agua.superficie(p) and caminhoLivre(L, pos, p) then return p end
	end
	local cc = ar.campoCentro or ar.centro                                  -- 15/12 lote 3: Floresta trancada = so a clareira
	local p = cc + flat(pos - cc) * 0.4                                      -- longe do meio: volta para dentro do campo
	return caminhoLivre(L, pos, p) and p or nil
end
function ROTINA.passear(L, I)
	local s = {}
	for _ = 1, math.random(RV.pontos[1], RV.pontos[2]) do
		table.insert(s, function() local p = pontoCampo(L, I); if not p then return false end
			local x = math.random(); local d = flat(p - L.modelo:GetPivot().Position).Magnitude
			return andarAte(L, I, p, x < 0.25 and "FarejarAndando" or (x > 0.7 and d > 20) and "Trote" or "Andar", 2) end)
		table.insert(s, passoOlhar(L, I))
		table.insert(s, function() if L.C.baseNome == "Farejar" then L.C.base("Repouso", 0.5) end; return 0.6 end)
	end
	return s
end
local function margemPerto(L)                                              -- ponto da margem do rio mais perto (o beber procura a agua em volta)
	local pos, m, md = L.modelo:GetPivot().Position, nil, math.huge
	for _, p in ipairs(L.vidaRefugio.margens or {}) do local d = flat(p - pos).Magnitude; if d < md then m, md = p, d end end
	return m
end
local function comecarRefugio(L, I, nome, agora)
	local s
	if nome == "beber" then
		local p0 = I.posto; I.posto = margemPerto(L); s = I.posto and ROTINA.beber(L, I); I.posto = p0
		if s then table.insert(s, 1, function() local q = I.bebeP; local p = q and q + flat(L.vidaRefugio.centro - q).Unit * 14
			if p and flat(p - L.modelo:GetPivot().Position).Magnitude > 16 then return andarAte(L, I, p, "Andar", 3) end; return 0 end) end
	else
		s = ROTINA[nome](L, I)
		local RI = CFG.RefugioPortal.rio; local ar = L.vidaRefugio
		if s and RI and (nome == "dormir" or nome == "lamber") then              -- deitar longe da beira: primeiro se afasta do rio
			local pos = L.modelo:GetPivot().Position
			local zr = ar.centro.Z + RI.desvio + RI.amplitude * math.sin((pos.X - ar.centro.X) / RI.onda + RI.fase)
			local dz = pos.Z - zr
			if math.abs(dz) < RI.fundoMeia + 10 then
				local p = Vector3.new(pos.X, pos.Y, zr + (dz >= 0 and 1 or -1) * (RI.fundoMeia + 16))
				table.insert(s, 1, function() return andarAte(L, I, p, "Andar", 3) end)
			end
		end
	end
	I.rotFeita = I.rotFeita or {}; I.rotFeita[nome] = agora
	if not s then logIA(L, "refugio: sem lugar para " .. nome); I.proxRot = agora + 2; return end
	I.rot = {nome = nome, passos = s, i = 0, ate = 0}; I.ultimaRot = nome
	L.modelo:SetAttribute("Vida_Atividade", nome); logIA(L, "refugio: " .. nome)
end
local function refugioPasso(L, I, agora)
	local ar = L.vidaRefugio
	if L.estado ~= "Refugio" or not ar or not ar.modelo.Parent then return M.vidaRefugio(L, nil) end
	local r = L.dono and L.dono.Character and L.dono.Character.PrimaryPart
	local pos = L.modelo:GetPivot().Position
	if I.receber and agora >= I.receber then                                 -- o dono entrou: vem ao encontro dele
		if not r then I.receber = nil
		else
			if I.rot then largarVida(L, I, "interrompida (dono chegou)") end
			if levantar(L, I, agora, false) then return end
			local d = flat(r.Position - pos)
			if d.Magnitude <= RV.junto + 2.5 or agora > I.receber + 25 then
				I.receber = nil; if I.mov then pararMov(L, I, "Repouso") end
				logIA(L, string.format("refugio: veio ao dono (%.1f)", d.Magnitude)); I.proxRot = agora + entre(RV.juntoSeg)
				if d.Magnitude > 0.5 and math.abs(angAssinado(flat(L.modelo:GetPivot().LookVector).Unit, d.Unit)) > math.rad(50) then
					A.virarNoLugar(L, angAssinado(flat(L.modelo:GetPivot().LookVector).Unit, d.Unit) > 0 and 1 or -1) end
				comecarRefugio(L, I, "saudar", agora)                                  -- 20/12: festeja o dono
				return
			end
			irPara(L, I, r.Position - d.Unit * RV.junto, d.Magnitude > 22 and "Trote" or "Andar", 1.5, "Repouso"); return
		end
	end
	if I.forcaRot and RV.pesos[I.forcaRot] and not L.deitado then local n = I.forcaRot; I.forcaRot = nil; return comecarRefugio(L, I, n, agora) end   -- teste: vida <nome>
	if vidaCalma(L, I, agora) then return end
	if agora < (I.proxRot or 0) then return end
	local pesos, soma = {}, 0
	for n, w in pairs(RV.pesos) do
		if n == "brincar" then if not novinho(L) then continue end; if L.idade == "Filhote" then w *= 2 end end
		local ult = I.rotFeita and I.rotFeita[n]
		if not (ult and agora - ult < (RV.espera[n] or 0)) and not (n == I.ultimaRot and n ~= "passear") then pesos[n] = w; soma += w end
	end
	local x = math.random() * soma
	for n, w in pairs(pesos) do x -= w; if x <= 0 then return comecarRefugio(L, I, n, agora) end end
end
function M.vidaRefugio(L, area)                                            -- area = vive no Refugio; nil = para (sai, chamado, escondido)
	local I = L.ia
	if I and I.refugio then
		cairNoChao(L, I)
		if (L.baixou or 0) ~= 0 then L.modelo:PivotTo(L.modelo:GetPivot() + Vector3.new(0, L.baixou, 0)); L.baixou = 0 end
		L.modelo:SetAttribute("Vida_Atividade", nil); soltarIA(L)
	end
	L.vidaRefugio = nil
	if not area or not RV then return end
	if L.ia then return end                                                  -- outra ordem em curso (nao deveria, guardado)
	L.vidaRefugio = area
	I = novaIA(L, "refugio"); I.posto = area.centro; I.casa = nil
	I.receber = os.clock() + RV.receberApos; I.proxRot = os.clock() + entre(RV.juntoSeg)
	logIA(L, "refugio: vive na clareira")
	return I
end

-- ------------------------------------------------------------------ ciclo
function M.ligar(L, posto)
	L.ia = {v2 = true, posto = posto, plano = nil, ameacas = {}, historico = {}, bloqueios = {}, contagem = {}, contPlanos = {},
		golpesTrocados = 0, proxima = 0, andando = false}
	-- 19/11: estilo proprio sorteado UMA vez por lobo (evita decisoes espelhadas entre dois lobos iguais) [A TESTAR]
	local PP, V = P.pressao, P.estiloVar
	local function var(x) return x * (1 + (math.random() * 2 - 1) * V) end
	L.ia.estilo = {arco = var(PP.arco), abrirAng = var(PP.abrirAng), abrirRaio = var(PP.abrirRaio),
		golpesPorEntrada = math.random() < 0.5 and PP.golpesPorEntrada or math.max(1, PP.golpesPorEntrada - 1)}
	L.ia.ladoFlanco = math.random() < 0.5 and 1 or -1
	L.ia.casa = posto                                                          -- 14/12: toca (o passeio volta para dormir)
	if SV and SV.ligado and not L.dono then L.ia.lim = G.coleira + SV.ataqueRaio end   -- 14/12: persegue o jogador mais longe
	L.modelo:SetAttribute("PlanoIA", "Calmo")
	local e = L.ia.estilo
	logIA(L, "IA estrategica ligada (posto " .. string.format("%.0f,%.0f", posto.X, posto.Z) .. string.format(") estilo: arco %.0f, saida %.0f graus/%.1f, %d golpes por entrada, lado %s",
		e.arco, e.abrirAng, e.abrirRaio, e.golpesPorEntrada, L.ia.ladoFlanco > 0 and "esquerdo" or "direito"))
	return L.ia
end
function M.info(L)
	local I = L.ia; if not I then return {} end
	return {plano = I.plano, motivo = I.planoMotivo, alvo = I.alvo and I.alvo.Name, vida = L.vida, energia = L.energia, estado = L.estado, virando = L.virando == true,
		marcha = I.andando and I.marcha or "parado", golpes = I.contagem, planos = I.contPlanos, pos = L.modelo:GetPivot().Position,
		decisoes = I.contDecisao, queda = I.queda and {alvo = I.queda.alvo.Name, fin = I.queda.fin, motivo = I.queda.motivo, fase = I.queda.fase,
			spot = I.queda.flanco and I.queda.flanco.spot, n = I.queda.flanco and I.queda.flanco.n, tentou = I.queda.tentou} or nil,
		movPonto = I.mov and I.mov.ponto, multi = I.multi, movV = I.mov and (I.mov.v or I.mov.marcha), travado = I.duelTravado ~= nil or I.travadoDesde ~= nil, duelo = I.duelo, mordeParado = I.mordeParado, fase = I.fase}
end
-- 10/12 (pedido do usuario: na beira da agua a pata da frente flutuava): o lobo sem dono, calmo, inclina o corpo no declive
-- pelas 4 patas (mesma assentar do lobo do dono). Brigando volta a ficar reto, aos poucos, como antes.
local CALMOS = {Calmo = true, Cacar = true, Alerta = true, Avisar = true, Desistir = true}
local function patasNoChao(L, I, dt)
	if L.estado ~= "Livre" or L.montada or (L.dono and not I.defesa) then I.assentou = nil; return end
	if L.virando or L.nadando or L.deitado then return end
	if not I.ordem and not I.defesa and CALMOS[I.plano or "Calmo"] and not (I.combateAte and os.clock() < I.combateAte) then
		if I.mov or L.assenta or not I.assentou then
			if not I.assentou then L.chao = nil; I.assentou = true end
			L.segV = nil; A.assentar(L, L.modelo:GetPivot(), dt)
		end
	elseif I.assentou then
		L.pitch = (L.pitch or 0) * math.max(0, 1 - 10 * dt)
		if math.abs(L.pitch) < 0.01 then L.pitch = 0; I.assentou = nil end
		local piv = L.modelo:GetPivot()
		L.modelo:PivotTo(CFrame.lookAt(Vector3.zero, flat(piv.LookVector)) * CFrame.Angles(L.pitch, 0, 0) + piv.Position)
	end
end
-- 11/12 lote "Desempenho no celular" (decisao do usuario): lobo SEM dono longe de todos os jogadores pausa (para a IA, a
-- locomocao e congela as animacoes onde estao) e volta quando alguem chega. Alcateia: so pausa com os tres longe e calmos.
local PAUSAVEL = {Calmo = true, Alerta = true, Investigar = true, Desistir = true}     -- fora de combate
local function calmoParaPausa(x)
	local I = x.ia
	return A.vivo(x) and I and not x.dono and x.estado == "Livre" and not x.nadando and not x.virando and not x.dashando
		and (I.plano == nil or PAUSAVEL[I.plano]) and not (I.combateAte and os.clock() < I.combateAte) and not (I.bando and I.bando.caca)
end
local function podePausar(L, I)
	local D = CFG.Desempenho; if not (D and D.pausaLigada) or L.dono then return false end
	for _, x in ipairs(I.bando and I.bando.m or {L}) do
		if A.vivo(x) then
			if not calmoParaPausa(x) and not (x.ia and x.ia.pausado) then return false end
			if x.atacadoPor and os.clock() < x.atacadoPor.ate then return false end       -- golpe de outro bicho acorda
			local r = x.modelo:GetPivot().Position
			for _, pl in ipairs(Players:GetPlayers()) do
				local c = pl.Character and pl.Character.PrimaryPart
				if c and (c.Position - r).Magnitude <= D.pausaDist then return false end
			end
		end
	end
	return true
end
local function pausar(L, I, sim)
	if (sim and true or false) == (I.pausado == true) then return end
	local an = L.modelo:FindFirstChildWhichIsA("Animator", true)
	if sim then
		I.pausado = true
		if I.mov then I.andando = false; I.mov = nil end
		I.velPausa = {}
		if an then for _, t in ipairs(an:GetPlayingAnimationTracks()) do I.velPausa[t] = t.Speed; t:AdjustSpeed(0) end end
	else
		I.pausado = nil
		for t, v in pairs(I.velPausa or {}) do if t.IsPlaying then t:AdjustSpeed(v) end end
		I.velPausa = nil; I.proxima = 0
		if L.C.baseNome == "Farejar" then L.C.base("Repouso", 0.5) end          -- troca que ficou pendente durante a pausa
	end
	L.modelo:SetAttribute("Pausado", sim or nil)
	logIA(L, sim and "pausa: nenhum jogador perto" or "volta: jogador perto ou golpe")
end
M.pausado = function(L) return L and L.ia and L.ia.pausado == true end
function M.iniciar(api)
	A = api; CFG = api.CFG; P = CFG.IA_Lobo; G = CFG.IA_Guardiao; V = CFG.VidaSelvagem; AL = CFG.Alcateia
	SV = CFG.Selvagem; DF = CFG.Defesa; PS = CFG.Passeio
	RV = CFG.RefugioPortal and CFG.RefugioPortal.vida
	local custo, quadros = 0, 0                      -- 11/12 lote desempenho: ms por quadro da IA (locomocao + decisoes) em ServerStorage.LoboIAMs
	RS.Heartbeat:Connect(function(dt)
		local c0 = os.clock()
		for _, L in pairs(A.lobos) do
			local I = L.ia
			if I and I.v2 and A.vivo(L) and not I.pausado then
				-- 10/12: deitado, o corpo assenta um pouco (a pose fica ~0,35 acima do chao no Studio); levantando, volta
				local alvoB = L.deitado and not (type(I.lev) == "table" and I.lev.fim) and V.deitaBaixa or 0
				local b = L.baixou or 0
				if b ~= alvoB then
					local n = b + math.clamp(alvoB - b, -0.5 * dt, 0.25 * dt); L.baixou = n
					L.modelo:PivotTo(L.modelo:GetPivot() - Vector3.new(0, n - b, 0))
				end
				if I.defesa and L.montada then I.mov = nil end
				local ok, err = pcall(passoMov, L, I, dt)
				if not ok then A.logc("IA_ERRO", L, "locomocao: " .. tostring(err)); I.mov = nil end
				pcall(patasNoChao, L, I, dt)
			end
		end
		if AL and AL.ligado and AL.separaVel then local ok, err = pcall(separarAlcateia, dt); if not ok then A.logc("IA_ERRO", nil, "separar alcateia: " .. tostring(err)) end end
		custo += os.clock() - c0; quadros += 1
		if quadros >= 120 then game:GetService("ServerStorage"):SetAttribute("LoboIAMs", custo / quadros * 1000); custo, quadros = 0, 0 end
	end)
	task.spawn(function()
		while true do
			task.wait(P.tickCombate)
			local agora = os.clock()
			local c1 = os.clock()
			for _, L in pairs(A.lobos) do
				if L.inimigos and A.vivo(L) then pcall(verDefesa, L) end
				local I = L.ia
				if I and I.v2 and A.vivo(L) and not L.dono and agora >= (I.vePausa or 0) then        -- 11/12: pausa longe dos jogadores
					I.vePausa = agora + 1
					local ok, sim = pcall(podePausar, L, I); pausar(L, I, ok and sim)
				end
				if I and I.v2 and A.vivo(L) and not I.pausado and agora >= I.proxima then
					local ok, err = pcall(I.ordem and ordemPasso or I.defesa and defesaPasso or I.descanso and descansoPasso or I.refugio and refugioPasso or decidir, L, I, agora)   -- 01/12: ordem do dono
					if not ok then A.logc("IA_ERRO", L, "decisao: " .. tostring(err)) end
					-- frequencia: combate/alerta 0,2 s; calmo 0,5 s; calmo sem jogador perto 1,5 s (varias copias, celular)
					local emAcao = (I.plano and I.plano ~= "Calmo") or I.rot or L.deitado
					I.proxima = agora + (emAcao and P.tickCombate or (jogadorPerto(L.modelo:GetPivot().Position) and P.tickCalmo or P.tickLonge))
				end
			end
			custo += os.clock() - c1
		end
	end)
	-- quando o lobo morre: para a locomocao
	return M
end
return M
