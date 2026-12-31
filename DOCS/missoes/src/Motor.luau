-- Motor das missoes de historia (regras puras, sem Roblox). 24/12/2026.
-- Perfil: hist = {c = {[historia] = {m = missao, p = passo, s = {[alvo] = true}, fim = true}}, f = {[missao] = quando foi paga}, g = {[escolha] = opcao}, pi = {[historia] = quando}, seg = historia seguida, xp}
-- mem = o mesmo em memoria, mais feitas (missoes concluidas). O premio so existe quando "gravar" o poe no perfil, junto com a marca de pago.
local SSS = game:GetService("ServerScriptService")
local V = require(game:GetService("ReplicatedStorage").Shared.Validators)
local Currency = require(SSS.Services.CurrencyService)
local M = {}
M.valores = { missao = 200, sec = 100, final = 600, xp = 100, xpFinal = 300, repCheio = 8, repDepois = 15, repXp = 20 }          -- PROVISORIOS

function M.dados(perfil) local h = perfil.hist or {}; return { c = h.c or {}, f = h.f or {}, g = h.g or {}, pi = h.pi or {}, seg = h.seg or "", xp = h.xp or 0, rep = h.rep or {}, dia = h.dia or { d = 0, n = 0 } } end
-- pedidos do quadro: os 8 primeiros do dia pagam cheio; depois, um agrado (PROVISORIO)
function M.valorRep(e, paga, agora) local d = math.floor(agora / 86400); local n = e.dia.d == d and e.dia.n or 0; return n < M.valores.repCheio and paga or M.valores.repDepois, d, n end

function M.catalogo(listas)
	local D = { ordem = {}, h = {}, premio = {} }
	for _, l in ipairs(listas) do for _, H in ipairs(l) do
		table.insert(D.ordem, H.id); D.h[H.id] = H
		if H.rep then continue end
		for _, m in ipairs(H.missoes) do D.premio[m.id] = { H.sec and M.valores.sec or M.valores.missao, M.valores.xp } end
		if not H.sec then D.premio[H.id .. "_fim"] = { M.valores.final, M.valores.xpFinal } end
	end end
	return D
end

function M.memoria(perfil, D)
	local e = V.deepCopy(M.dados(perfil)); local mem = { c = e.c, g = e.g, pi = e.pi, seg = e.seg, feitas = {}, rev = 0, rep = e.rep, sv = {} }
	for mid in pairs(e.f) do mem.feitas[mid] = true end
	for hid, c in pairs(mem.c) do                                                         -- dados de uma versao antiga da historia: volta ao passo valido
		local H = D.h[hid]
		if not H then mem.c[hid] = nil
		elseif not c.fim then c.m = math.clamp(c.m or 1, 1, #H.missoes); c.p = math.clamp(c.p or 1, 1, #H.missoes[c.m].passos) end
	end
	if mem.seg ~= "" and (not mem.c[mem.seg] or mem.c[mem.seg].fim) then mem.seg = "" end
	return mem
end

function M.atual(mem, D, hid)
	local c = mem.c[hid]; if not c or c.fim then return nil end
	local mi = D.h[hid].missoes[c.m]; return mi.passos[c.p], mi, c
end

function M.liberada(mem, H)
	if mem.c[H.id] or H.rep then return false end
	if H.pistas then local n = 0; for _ in pairs(mem.pi) do n += 1 end; return n >= H.pistas end
	if not H.depois then return true end
	local c = mem.c[H.depois[1]]; return c ~= nil and (c.fim == true or c.m > H.depois[2])
end

function M.comecar(mem, D, hid) if not D.h[hid] or not M.liberada(mem, D.h[hid]) then return false end; mem.c[hid] = { m = 1, p = 1 }; mem.seg = hid; mem.rev += 1; return true end

-- pedidos do quadro: um de cada vez; a historia que estava sendo seguida volta no fim
function M.pedido(mem, D) for hid in pairs(mem.c) do if D.h[hid].rep then return hid end end end
function M.pegar(mem, D, hid, lugares) local H = D.h[hid]; if not H or not H.rep or M.pedido(mem, D) then return false end; mem.volta = mem.seg; mem.c[hid] = { m = 1, p = 1, v = lugares }; mem.seg = hid; mem.rev += 1; return true end
local function soltar(mem, D, hid) mem.c[hid] = nil; mem.rev += 1; if mem.seg == hid then mem.seg = ""; local v = mem.volta; if v and mem.c[v] and not mem.c[v].fim then mem.seg = v else for _, o in ipairs(D.ordem) do if mem.c[o] and not mem.c[o].fim then mem.seg = o; break end end end end; mem.volta = nil end
function M.largar(mem, D, hid) if D.h[hid] and D.h[hid].rep and mem.c[hid] then soltar(mem, D, hid); return true end; return false end

-- anda um passo. Devolve {missao = id concluida, fim = true quando a historia acabou}
function M.avancar(mem, D, hid, agora)
	local passo, mi, c = M.atual(mem, D, hid); if not passo then return nil end
	c.p += 1; c.s = nil; mem.rev += 1
	if c.p <= #mi.passos then return {} end
	if D.h[hid].rep then mem.rep[hid] = (mem.rep[hid] or 0) + 1; soltar(mem, D, hid); return { missao = mi.id, nome = mi.nome, rep = true } end
	local r = { missao = mi.id, nome = mi.nome }; mem.feitas[mi.id] = true; c.p = 1
	if c.m >= #D.h[hid].missoes then
		c.fim = true; r.fim = true
		if not D.h[hid].sec then mem.feitas[hid .. "_fim"] = true; if D.h[hid].pista then mem.pi[hid] = agora end end
		if mem.seg == hid then                                                             -- volta para a historia que ficou aberta
			mem.seg = ""; for _, o in ipairs(D.ordem) do if mem.c[o] and not mem.c[o].fim then mem.seg = o; break end end
		end
	else c.m += 1 end
	return r
end

-- grava tudo de uma vez; paga cada missao uma unica vez
function M.gravar(staged, config, mem, D, agora)
	local e = M.dados(staged); local pagos = {}
	for mid in pairs(mem.feitas) do
		if not e.f[mid] and D.premio[mid] then
			local ok, err = Currency.apply(staged, config, D.premio[mid][1]); if not ok then return false, err end
			e.f[mid] = agora; e.xp += D.premio[mid][2]; table.insert(pagos, { mid, D.premio[mid][1] })
		end
	end
	for hid, n in pairs(mem.rep) do                                                       -- cada pedido feito e pago uma vez: o perfil guarda quantos ja pagou
		while D.h[hid] and D.h[hid].rep and (e.rep[hid] or 0) < n do
			local v, d, k = M.valorRep(e, D.h[hid].paga, agora); local ok, err = Currency.apply(staged, config, v); if not ok then return false, err end
			e.rep[hid] = (e.rep[hid] or 0) + 1; e.dia = { d = d, n = k + 1 }; e.xp += M.valores.repXp; table.insert(pagos, { hid, v })
		end
	end
	e.c = V.deepCopy(mem.c); e.g = V.deepCopy(mem.g); e.pi = V.deepCopy(mem.pi); e.seg = mem.seg
	staged.hist = e; return true, nil, { pagos = pagos }
end
return M
