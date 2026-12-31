-- Testes das missoes (so DataStore falso). require(...)() -> passou, falhou, linhas
local SSS, SS = game:GetService("ServerScriptService"), game:GetService("ServerStorage")
return function()
	local DS, Fake = require(SSS.Data.DataService), require(SS.Tests.FakeDataStore)
	local cfg = {}; for k, v in pairs(require(SS.Config.GameConfig)) do cfg[k] = v end; cfg.RetryDelaySeconds = 0.01
	local N, M = require(SS.Exploracao.Nucleo), require(SS.Missoes.Motor); local PT, GENTE = require(SS.Missoes.Pontos), require(SS.Missoes.Pessoas)
	local listas = {}; for _, b in ipairs({ "pro", "gui", "flo", "mon", "pan", "pla", "ctr" }) do table.insert(listas, require(SS.Missoes["Hist_" .. b])) end
	local D = M.catalogo(listas); local Cat = require(SS.Exploracao.Catalogo)
	local ok, ruim, linhas = 0, 0, {}
	local function T(nome, cond, extra) if cond then ok += 1 else ruim += 1 end; table.insert(linhas, (cond and "ok   " or "FALHA ") .. nome .. (extra ~= nil and " (" .. tostring(extra) .. ")" or "")) end
	local function servidor(store, job) return DS.new({ store = store, config = cfg, jobId = job, clock = function() return 1000 + math.floor(os.clock()) % 100000 end }) end
	local fake = Fake.new({ yield = 0.01 }); local ds = servidor(fake, "A"); local _, h = ds:LoadProfile(1)
	local pagos = {}
	local function foto(mem, handle, d) local r; r = { (d or ds):Transact(handle, function(st) local a, b, c = M.gravar(st, cfg, mem, D, 5); if a then for _, p in ipairs(c.pagos) do table.insert(pagos, p[1]) end end; return a and "commit" or "skip" end) }; return table.unpack(r) end
	local function P(handle, d) return (d or ds):Read(handle) end

	-- dados das historias
	local prin, sec, rep, passos, faltas = 0, 0, 0, 0, {}
	for _, hid in ipairs(D.ordem) do local H = D.h[hid]; if H.rep then rep += 1 elseif H.sec then sec += 1 else prin += #H.missoes end
		for _, mi in ipairs(H.missoes) do for k, S in ipairs(mi.passos) do passos += 1; local key = mi.id .. "." .. k; local R = PT[key]
			if not S.obj then table.insert(faltas, key .. " sem objetivo") end
			if S.t == "ordem" and (#S.certa < #S.itens - 0 and #S.certa < 2) then table.insert(faltas, key .. " ordem") end
			if S.t == "escolha" then for _, q in ipairs(S.perguntas) do if not q.op[q.certa] or not q.ok or not q.erro then table.insert(faltas, key .. " pergunta") end end end
			if S.t == "entregar" then for _, q in ipairs(S.itens) do if not Cat.materiais[q[1]] then table.insert(faltas, key .. " material") end end end
			if S.t == "identificar" then local n = 0; for _, q in ipairs(S.itens) do if q[4] then n += 1 end end; if n ~= S.certos then table.insert(faltas, key .. " certos") end end
			for _, n in ipairs(S.t == "varios" and S.npcs or S.npc and { { S.npc } } or {}) do if not GENTE[n[1]] then table.insert(faltas, key .. " pessoa " .. n[1]) end; if not S.onde and not S.fim and S.t ~= "perseguir" and not PT.npc[n[1]] then table.insert(faltas, key .. " lugar de " .. n[1]) end end
			for v = 1, H.rep and 3 or 1 do local R = PT[key .. (v > 1 and "~" .. v or "")]; if (S.onde or S.fim or S.mesmo or S.de) and not (R and R.p and #R.p > 0) then table.insert(faltas, key .. " sem ponto " .. v) end; if S.carona and not (R and R.v) then table.insert(faltas, key .. " sem carona " .. v) end end
		end end end
	T("32 missoes principais, 8 secundarias e 24 pedidos", prin == 32 and sec == 8 and rep == 24, prin .. "/" .. sec .. "/" .. rep .. ", " .. passos .. " passos"); T("dados completos", #faltas == 0, table.concat(faltas, "; "))
	local proib = {}; for _, hid in ipairs(D.ordem) do local function v(x) if type(x) == "string" then local l = x:lower(); for _, w in ipairs({ "protetor", "guardião do mundo", "entidade", "ancestral era", "bondosa" }) do if l:find(w, 1, true) then table.insert(proib, x) end end elseif type(x) == "table" then for _, y in pairs(x) do v(y) end end end; v(D.h[hid]) end
	T("nenhum texto fala da entidade", #proib == 0, proib[1])

	-- progresso e premio
	local mem = M.memoria(P(h), D); T("secundaria trancada no comeco", not M.liberada(mem, D.h.flo_s1) and M.liberada(mem, D.h.flo))
	T("comecar", M.comecar(mem, D, "flo") and not M.comecar(mem, D, "flo") and mem.seg == "flo")
	for _ = 1, #D.h.flo.missoes[1].passos do M.avancar(mem, D, "flo", 1) end
	T("sem gravar, nada foi pago", P(h).currency.gold == 0 and mem.feitas.flo1 and mem.c.flo.m == 2)
	foto(mem, h); foto(mem, h); foto(mem, h); T("missao paga 1 vez em 3 gravacoes", P(h).currency.gold == M.valores.missao and #pagos == 1, P(h).currency.gold)
	for _ = 1, #D.h.flo.missoes[2].passos do M.avancar(mem, D, "flo", 1) end
	fake:setFail(1, true); foto(mem, h); foto(mem, h); T("falha depois de gravar: paga 1 vez", P(h).currency.gold == 2 * M.valores.missao, P(h).currency.gold)
	T("secundaria libera depois da missao 2", M.liberada(mem, D.h.flo_s1) and not M.liberada(mem, D.h.flo_s2))
	M.comecar(mem, D, "flo_s1"); T("secundaria vira a seguida", mem.seg == "flo_s1"); for _ = 1, #D.h.flo_s1.missoes[1].passos do M.avancar(mem, D, "flo_s1", 1) end
	T("acabou a secundaria: volta para a principal", mem.seg == "flo" and mem.c.flo_s1.fim)
	mem.c.flo.s = { ["1"] = true, ["3"] = true }; mem.g.flo_plano = 2; foto(mem, h); ds:ReleaseProfile(h)
	local ds2 = servidor(fake, "B"); local _, h2 = ds2:LoadProfile(1); local m2 = M.memoria(P(h2, ds2), D)
	T("reconectar em outro servidor: mesmo passo, pistas e escolha", m2.c.flo.m == 3 and m2.c.flo.p == 1 and m2.c.flo.s["3"] and m2.g.flo_plano == 2 and m2.seg == "flo")
	local g = P(h2, ds2).currency.gold; foto(m2, h2, ds2); T("reconectar nao paga de novo", P(h2, ds2).currency.gold == g and g == 2 * M.valores.missao + M.valores.sec, g)
	T("servidor antigo nao grava mais", not (foto(mem, h)))
	for mi = 3, 6 do for _ = 1, #D.h.flo.missoes[mi].passos do M.avancar(m2, D, "flo", 9) end end; foto(m2, h2, ds2)
	T("historia completa: 6 missoes + bonus + pista", P(h2, ds2).currency.gold == g + 4 * M.valores.missao + M.valores.final and m2.pi.flo and m2.c.flo.fim, P(h2, ds2).currency.gold)
	T("passo alem do fim nao existe", M.avancar(m2, D, "flo", 9) == nil); foto(m2, h2, ds2); T("bonus pago 1 vez", P(h2, ds2).currency.gold == g + 4 * M.valores.missao + M.valores.final)

	-- todas as historias ate o fim
	for _ = 1, 3 do for _, hid in ipairs(D.ordem) do if M.liberada(m2, D.h[hid]) then M.comecar(m2, D, hid); while M.atual(m2, D, hid) do M.avancar(m2, D, hid, 9) end end end end; foto(m2, h2, ds2)
	local total = 32 * M.valores.missao + 8 * M.valores.sec + 6 * M.valores.final; T("as 14 historias chegam ao fim", P(h2, ds2).currency.gold == total and m2.seg == "", P(h2, ds2).currency.gold .. " de " .. total)
	local n = 0; for _ in pairs(m2.pi) do n += 1 end; T("so 4 pistas no fim (o comeco e a investigacao nao contam)", n == 4, n); T("registro pequeno", #game:GetService("HttpService"):JSONEncode(P(h2, ds2).hist) < 6000, #game:GetService("HttpService"):JSONEncode(P(h2, ds2).hist) .. " bytes")
	local velho = M.memoria({ hist = { c = { flo = { m = 99, p = 99 }, nada = { m = 1, p = 1 } }, seg = "nada" } }, D); T("dado antigo invalido volta a um passo valido", velho.c.flo.m == 6 and velho.c.nada == nil and velho.seg == "" and M.atual(velho, D, "flo") ~= nil)
	-- investigacao e pedidos do quadro
	local f3 = Fake.new({ yield = 0.01 }); local d3 = servidor(f3, "C"); local _, h3 = d3:LoadProfile(2); local m3 = M.memoria(P(h3, d3), D); local agora = 86400 * 50 + 7
	local function grava() return (d3:Transact(h3, function(st) return M.gravar(st, cfg, m3, D, agora) and "commit" or "skip" end)) end
	T("investigacao trancada sem pistas", not M.liberada(m3, D.h.gui)); m3.pi.flo = 1; T("com 1 pista ainda trancada", not M.liberada(m3, D.h.gui)); m3.pi.pla = 1; T("com 2 pistas abre", M.liberada(m3, D.h.gui)); m3.pi = {}
	M.comecar(m3, D, "flo"); T("pega um pedido", M.pegar(m3, D, "c_flo2", 3) and m3.seg == "c_flo2" and m3.c.c_flo2.v == 3); T("um pedido por vez", not M.pegar(m3, D, "c_flo3", 1)); T("historia nao vira pedido", not M.pegar(m3, D, "mon", 1) and not M.liberada(m3, D.h.c_flo3))
	grava(); local mR = M.memoria(P(h3, d3), D); T("reconectar no meio do pedido: mesmo pedido e mesmo lugar", mR.c.c_flo2 and mR.c.c_flo2.v == 3 and mR.seg == "c_flo2")
	T("largar nao paga e volta para a historia", M.largar(m3, D, "c_flo2") and m3.seg == "flo" and not M.pedido(m3, D)); grava(); T("saldo zero depois de largar", P(h3, d3).currency.gold == 0)
	local function faz(id) M.pegar(m3, D, id, 1); local r; while m3.c[id] do r = M.avancar(m3, D, id, agora) end; return r end
	local r = faz("c_flo2"); f3:setFail(1, true); grava(); grava(); grava(); T("pedido feito: paga 1 vez mesmo com falha e regravacao", r.rep and P(h3, d3).currency.gold == 45 and m3.seg == "flo", P(h3, d3).currency.gold)
	for _ = 1, 7 do faz("c_flo2") end; grava(); T("o mesmo pedido pode repetir", P(h3, d3).currency.gold == 8 * 45, P(h3, d3).currency.gold); faz("c_flo2"); faz("c_pla1"); grava(); T("depois de 8 no dia vira um agrado", P(h3, d3).currency.gold == 8 * 45 + 2 * M.valores.repDepois, P(h3, d3).currency.gold)
	agora += 86400; faz("c_pla1"); grava(); T("no outro dia volta a pagar cheio", P(h3, d3).currency.gold == 8 * 45 + 30 + 60, P(h3, d3).currency.gold); d3:ReleaseProfile(h3); local _, h4 = d3:LoadProfile(2); local m4 = M.memoria(P(h4, d3), D); d3:Transact(h4, function(st) return M.gravar(st, cfg, m4, D, agora) and "commit" or "skip" end); T("reconectar nao paga pedido de novo", P(h4, d3).currency.gold == 8 * 45 + 90, P(h4, d3).currency.gold)
	return ok, ruim, linhas
end
