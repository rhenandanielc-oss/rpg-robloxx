-- Missoes_Servidor (24/12/2026): conduz as missoes de historia. O servidor confere distancia, ordem, tempo e respostas; a tela so mostra.
-- Dados: ServerStorage.Missoes (Hist_*, Pontos, Pessoas, Motor, Luta). Desligar: workspace:SetAttribute("Missoes", false)
local Players, SS, RS = game:GetService("Players"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local E = SS:WaitForChild("Missoes")
local Motor, Luta, PT, GENTE = require(E.Motor), require(E.Luta), require(E.Pontos), require(E.Pessoas)
local LANCAMENTO = { "flo", "mon", "pan", "pla" }                       -- decisao do usuario (24/12/2026): so estes 4 biomas no comeco
local listas = { require(E.Hist_pro), require(E.Hist_gui) }; for _, b in ipairs(LANCAMENTO) do table.insert(listas, require(E["Hist_" .. b])) end; table.insert(listas, require(E.Hist_ctr))         -- 30/12/2026: comeco do jogo, investigacao e pedidos do quadro
local D = Motor.catalogo(listas)
local Cat = require(SS.Exploracao.Catalogo); local Nuc = require(SS.Exploracao.Nucleo)
local Perfis = require(script.Parent.Services.Perfis)
local remoto = RS.Remotes:WaitForChild("Missoes")
repeat task.wait(0.1) until Perfis.fila
local PLANO = Vector3.new(1, 0, 1)
local V3 = function(t) return Vector3.new(t[1], t[2], t[3]) end
local LUTA = { luta = true, furtivo = true, chefe = true, proteger = true, escolta = true }
local ALVOS = { achar = true, identificar = true, habilidade = true, procurar = true, rastro = true, corrida = true, perseguir = true, ir = true, furtivo = true }
local EMFILA = { rastro = true, perseguir = true }                      -- um alvo por vez, na ordem
local mem = {}                                                         -- [uid] = memoria + cena

-- ------------------------------------------------------------------ moradores fixos
local pastaG = workspace:FindFirstChild("Missoes_Pessoas") or Instance.new("Folder"); pastaG.Name = "Missoes_Pessoas"; pastaG.Parent = workspace
for id, p in pairs(PT.npc) do
	local base = RS.Missoes_Modelos.Pessoas:FindFirstChild(id)
	if base then
		local m = base:Clone(); m.Name = id; m:SetAttribute("Pessoa", id); m:SetAttribute("Nome", GENTE[id][1]); m:SetAttribute("Oficio", GENTE[id][2]); m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic; if m:GetAttribute("Quadro") then m:SetAttribute("Bioma", id:sub(8)) end
		m:PivotTo(CFrame.new(p[1], p[2] + 3.2 * m:GetScale(), p[3]) * CFrame.Angles(0, p[4], 0)); m.Parent = pastaG; CS:AddTag(m, "PessoaMissao")
	end
end

-- ------------------------------------------------------------------ utilidades
local function corpo(plr) local c = plr.Character; local h, r = c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart"); if h and r and h.Health > 0 then return r, h, c end end
local function dist(plr, p) local r = corpo(plr); return r and ((r.Position - p) * PLANO).Magnitude or 1e9, r and math.abs(r.Position.Y - p.Y) or 1e9 end
local function perto(plr, p, d) local a, b = dist(plr, p); return a <= d and b < 34 end
local function nomeDe(id) return GENTE[id] and GENTE[id][1] or id end
local function pontosDe(S) return S.pts.p or {} end
local function posPessoa(S, id) if S.P.onde or S.P.fim then local p = pontosDe(S)[1]; if p then return V3(p) end end; local p = PT.npc[id]; return p and V3(p) end
local function pessoasDoPasso(P) if P.t == "varios" then local l = {}; for i, q in ipairs(P.npcs) do l[i] = q[1] end; return l elseif P.npc and P.t ~= "proteger" and P.t ~= "perseguir" then return { P.npc } end return {} end
local function ator(S) local P = S.P; local p = pontosDe(S)[1]; return p and { P.npc, p, nomeDe(P.npc), GENTE[P.npc] and GENTE[P.npc][4] } end

-- ------------------------------------------------------------------ gravacao (uma so foto: progresso + premios na mesma gravacao)
local function salvar(plr, pressa)
	local uid = plr.UserId; local m = mem[uid]; if not m then return end
	local h = Perfis.handle(uid); if not h then return end
	local op; op = { tipo = "hist", id = "foto", t = os.time(), pressa = pressa, rev = nil,
		aplicar = function(staged, config) op.rev = m.rev; return Motor.gravar(staged, config, m, D, os.time()) end,
		fim = function(ok, motivo, extra)
			if mem[uid] ~= m then return end
			if ok then
				if plr.Parent then for _, p in ipairs(extra.pagos) do remoto:FireClient(plr, "pago", p[1], p[2]) end end
				if m.rev ~= op.rev then salvar(plr) end
			elseif motivo == "nao gravou" then task.delay(5, function() if mem[uid] == m then salvar(plr) end end) end
		end }
	Perfis.fila:pedir(uid, h, op)
end
table.insert(Perfis.preparar, function(uid) if mem[uid] then salvar(Players:GetPlayerByUserId(uid) or { UserId = uid }, true) end end)

-- ------------------------------------------------------------------ o que a tela recebe
local function marcas(m)                                                -- quem tem historia nova ou o passo atual
	local r = {}
	for _, hid in ipairs(D.ordem) do local H = D.h[hid]
		if Motor.liberada(m, H) then r[H.npc] = r[H.npc] or "nova" end
		local P, _, c = Motor.atual(m, D, hid)
		if P and not P.onde and not P.fim then for i, n in ipairs(pessoasDoPasso(P)) do if not (c.s and c.s[tostring(i)]) then r[n] = "passo" end end end
	end
	return r
end
local function diario(plr)
	local m = mem[plr.UserId]; if not m then return end; local l = {}
	for _, hid in ipairs(D.ordem) do
		local H = D.h[hid]; local c = m.c[hid]; local nova = Motor.liberada(m, H)
		if not H.sec and c and c.fim then plr:SetAttribute("Historia_" .. hid, true) end          -- 26/12: o Refugio abre a regiao de quem terminou a historia
		if c or nova or not (H.sec or H.rep) then
			local feitas = {}; for i, mi in ipairs(H.missoes) do if c and (c.fim or i < c.m) then table.insert(feitas, mi.nome) end end
			local P, mi = Motor.atual(m, D, hid)
			table.insert(l, { id = hid, nome = H.nome, bioma = H.base == "pro" and "Pouso dos Viajantes" or Cat.biomas[H.bioma].nome, sec = H.sec, rep = H.rep, pistas = H.pistas, estado = c and (c.fim and "feita" or "andando") or nova and "nova" or "trancada", feitas = feitas, total = #H.missoes, missao = mi and mi.nome, obj = P and P.obj, npc = nomeDe(H.npc), pista = c and c.fim and H.pista or nil, receita = m.g["receita_" .. hid] })
		end
	end
	remoto:FireClient(plr, "diario", { hist = l, seg = m.seg, marcas = marcas(m) })
end

local function itensDe(plr, P) local h = Perfis.handle(plr.UserId); local pf = h and Perfis.ds:Read(h); local l, tudo = {}, true; for i, q in ipairs(P.itens) do local t = pf and Nuc.quantos(pf, q[1]) or 0; l[i] = { nome = Cat.materiais[q[1]], n = q[2], tenho = t }; if t < q[2] then tudo = false end end return l, tudo end

local function enviarCena(plr)
	local m = mem[plr.UserId]; local S = m and m.cena
	if not S then remoto:FireClient(plr, "cena", nil); return end
	local P = S.P; local d = { h = S.hid, hist = D.h[S.hid].nome, mis = S.M.nome, t = P.t, obj = P.obj, fx = P.fx, acao = P.acao, dica = P.dica, seguidor = P.seguidor, nome = P.nome, vezes = P.vezes, barra = P.barra, mostra = P.mostra and P.certa or nil, total = P.certos, carona = S.carona and P.carona or nil }
	local pts = pontosDe(S)
	if P.t == "falar" or P.t == "entregar" or (P.t == "escolha" and P.npc) then
		local p = posPessoa(S, P.npc); d.npc = P.npc; d.marca = p and { { p.X, p.Y, p.Z } } or nil
		if P.onde or P.fim then d.ator = ator(S) end
		if P.t == "entregar" then d.itens = itensDe(plr, P) end
	elseif P.t == "varios" then d.marca = {}; for i, q in ipairs(P.npcs) do if not S.feito[tostring(i)] and PT.npc[q[1]] then local p = PT.npc[q[1]]; table.insert(d.marca, { p[1], p[2], p[3] }) end end
	elseif P.t == "escolha" then d.alvos = { { pts[1], P.m or "folha", false } }; d.marca = { pts[1] }
	elseif LUTA[P.t] and P.t ~= "furtivo" then d.marca = { S.pts.c or pts[1] }; if P.t == "proteger" then d.ator = ator(S) end
	else
		d.alvos = {}; d.fila = EMFILA[P.t] or (P.t == "corrida" and not P.solto); local n = P.solto and #pts or (P.itens and P.t ~= "procurar" and math.min(#P.itens, #pts)) or #pts
		for i = 1, n do local it = P.itens and (P.itens[i] or P.itens[1])
			local mo = P.t == "luzes" and (P.m or "poste") or it and it[1] or P.m
			d.alvos[i] = { pts[i], mo or false, S.feito[tostring(i)] or false, P.t == "ordem" and it and it[2] or false, it and it[3] or false }
		end
		if P.t == "luzes" then d.luz = S.luz end
		if P.t == "ordem" then for i in ipairs(d.alvos) do d.alvos[i][3] = false end end
		if P.t == "perseguir" then d.corredor = P.npc end
		if n > 0 and not d.fila then local c = Vector3.zero; for i = 1, n do c += V3(pts[i]) end; c /= n; local r = 0; for i = 1, n do r = math.max(r, ((V3(pts[i]) - c) * PLANO).Magnitude) end; d.area = { c.X, c.Y, c.Z, r } end
		if S.fimEm then d.resta = math.max(0, S.fimEm - os.clock()) end
	end
	remoto:FireClient(plr, "cena", d)
end

local abrir
local function jogadoresEm(key, c, raio)                               -- quem esta neste mesmo passo e perto (cooperacao)
	local l = {}
	for _, q in ipairs(Players:GetPlayers()) do local m = mem[q.UserId]; local S = m and m.cena; if S and S.key == key then local r, h, ch = corpo(q); if r and ((r.Position - c) * PLANO).Magnitude < raio then table.insert(l, { plr = q, char = ch, hrp = r, hum = h }) end end end
	return l
end

local function pagaDe(plr, m, H) local h = Perfis.handle(plr.UserId); local pf = h and Perfis.ds:Read(h); if not pf then return H.paga end; local e = table.clone(Motor.dados(pf)); local n = 0; for k, v in pairs(m.rep) do n += math.max(v - (e.rep[k] or 0), 0) end; if m.c[H.id] == nil then n = math.max(n - 1, 0) end; local d = math.floor(os.time() / 86400); e.dia = { d = d, n = (e.dia.d == d and e.dia.n or 0) + n }; return (Motor.valorRep(e, H.paga, os.time())) end
local function avancar(plr, hid)
	local m = mem[plr.UserId]; if not m then return end
	local r = Motor.avancar(m, D, hid, os.time()); if not r then return end
	if r.rep then remoto:FireClient(plr, "feita", { nome = r.nome, moedas = pagaDe(plr, m, D.h[hid]), hist = "", rep = true }); salvar(plr, true); abrir(plr); diario(plr); return end
	if r.missao then remoto:FireClient(plr, "feita", { nome = r.nome, moedas = D.premio[r.missao][1], fim = r.fim, hist = D.h[hid].nome, pista = r.fim and D.h[hid].pista or nil, bonus = r.fim and not D.h[hid].sec and Motor.valores.final or nil }) end
	salvar(plr, r.missao ~= nil); abrir(plr); diario(plr)
end

local function luzesIniciais(key, n)                                    -- parte de "tudo aceso" e aperta ao acaso: sempre tem solucao
	local s = 0; for i = 1, #key do s = (s * 31 + key:byte(i)) % 1000003 end; local rn = Random.new(s); local l = {}
	repeat for i = 1, n do l[i] = true end; for _ = 1, rn:NextInteger(2, n) do local i = rn:NextInteger(1, n); for _, k in ipairs({ i, i % n + 1, (i - 2) % n + 1 }) do l[k] = not l[k] end end; local tudo = true; for i = 1, n do tudo = tudo and l[i] end until not tudo
	return l
end

function abrir(plr)
	local m = mem[plr.UserId]; if not m then return end
	m.cena = nil; m.conversa = nil
	local P, M, c = nil, nil, nil; if m.seg ~= "" then P, M, c = Motor.atual(m, D, m.seg) end
	if not P then enviarCena(plr); return end
	local key = M.id .. "." .. c.p; if c.v and c.v > 1 then key ..= "~" .. c.v end; local pts = PT[key] or {}            -- pedidos: 3 jogos de lugares
	c.s = c.s or {}
	local S = { hid = m.seg, key = key, P = P, M = M, c = c, pts = pts, feito = c.s, t0 = os.clock(), carona = P.carona ~= nil and pts.v ~= nil }
	if P.t == "luzes" then S.luz = luzesIniciais(key, #pontosDe(S)) elseif P.t == "ordem" then S.seq = 0; table.clear(c.s) elseif P.t == "corrida" or P.t == "perseguir" then table.clear(c.s); S.tempo = pts.tempo or 40 end
	m.cena = S; enviarCena(plr)
end

-- ------------------------------------------------------------------ alvos
local function totalDe(S) local P = S.P; if P.t == "identificar" then return P.certos end; local n = #pontosDe(S); return P.itens and P.t ~= "procurar" and math.min(n, #P.itens) or n end
local function conta(t) local n = 0; for _ in pairs(t) do n += 1 end return n end
local function marcar(plr, i, eco)
	local m = mem[plr.UserId]; local S = m and m.cena; if not S or S.feito[tostring(i)] then return end
	S.feito[tostring(i)] = true; m.rev += 1; remoto:FireClient(plr, "alvo", i)
	if not eco and S.P.t ~= "corrida" and S.P.t ~= "perseguir" then                                          -- amigos no mesmo passo e por perto recebem tambem
		local c = V3(pontosDe(S)[i]); for _, j in ipairs(jogadoresEm(S.key, c, 80)) do if j.plr ~= plr then marcar(j.plr, i, true) end end
	end
	if conta(S.feito) >= totalDe(S) and not S.acabou then
		S.acabou = true
		if S.P.t == "furtivo" then local en = Luta.enc[S.key]; if en and en.estado == "furtivo" then Luta.sumir(S.key) end end
		if S.P.fim_txt then remoto:FireClient(plr, "nota", S.P.fim_txt) end
		local hid = S.hid; task.delay(0.25, function() if mem[plr.UserId] == m and m.cena == S then avancar(plr, hid) end end)
	else salvar(plr) end
end

local function falar(plr, npc, linhas, depois, mais)
	local m = mem[plr.UserId]; m.tok = (m.tok or 0) + 1
	m.conversa = { tok = m.tok, t = os.clock(), n = #linhas, linhas = linhas, depois = depois, npc = npc }
	local l = {}; for i, f in ipairs(linhas) do l[i] = type(f) == "string" and f or { op = f.op, r = f.r, per = f.per, sair = f.sair } end
	remoto:FireClient(plr, "fala", { npc = npc, nome = nomeDe(npc), f = l, tok = m.tok, mais = mais })
end
local function nota(plr, texto) if texto and texto ~= "" then remoto:FireClient(plr, "nota", texto) end end

local function perguntar(plr, S, i) S.perg = i; local q = S.P.perguntas[i]; remoto:FireClient(plr, "pergunta", { q = q.q, op = q.op, i = i, npc = S.P.npc, nome = S.P.npc and nomeDe(S.P.npc) or nil }) end

local function tocar(plr, i, extra)
	local m = mem[plr.UserId]; local S = m and m.cena; if not S or type(i) ~= "number" or i % 1 ~= 0 then return end
	local P = S.P; local pts = pontosDe(S); local p = pts[i]
	if not p then return end
	local limite = (P.t == "corrida" or P.t == "perseguir" or P.t == "rastro" or P.t == "ir") and math.max((P.raio or 0) + 8, 24) or 19
	if not perto(plr, V3(p), limite) then return end
	if P.t == "escolha" and not P.npc then perguntar(plr, S, 1); return end
	if P.t == "ordem" then
		local it = P.itens[i]; if not it or S.seq < 0 then return end
		if P.certa[S.seq + 1] == i then S.seq += 1; remoto:FireClient(plr, "ordem", S.seq, i, true); if S.seq >= #P.certa then nota(plr, P.ok); local hid = S.hid; S.seq = -1; task.delay(0.8, function() if m.cena == S then avancar(plr, hid) end end) end
		else S.seq = 0; S.erros = (S.erros or 0) + 1; remoto:FireClient(plr, "ordem", 0, i, false, S.erros % 3 == 0 and P.dica or nil) end
		return
	end
	if P.t == "luzes" then
		local n = #pts; if S.pronto then return end; for _, k in ipairs({ i, i % n + 1, (i - 2) % n + 1 }) do S.luz[k] = not S.luz[k] end; S.toques = (S.toques or 0) + 1
		local tudo = true; for k = 1, n do tudo = tudo and S.luz[k] end
		if not tudo and S.toques >= 26 then for k = 1, n do S.luz[k] = true end; tudo = true end                 -- ninguem fica preso no enigma
		remoto:FireClient(plr, "luzes", S.luz); if tudo then S.pronto = true; nota(plr, P.ok); local hid = S.hid; task.delay(0.9, function() if m.cena == S then avancar(plr, hid) end end) end
		return
	end
	if not ALVOS[P.t] or S.feito[tostring(i)] then return end
	if P.t == "furtivo" then local en = Luta.enc[S.key]; if en and en.estado == "luta" then remoto:FireClient(plr, "recado", "Agora não! Livre-se deles primeiro."); return end end
	if EMFILA[P.t] and i ~= conta(S.feito) + 1 then
		if P.t == "rastro" and i > conta(S.feito) then for k = conta(S.feito) + 1, i - 1 do S.feito[tostring(k)] = true; remoto:FireClient(plr, "alvo", k) end else return end   -- cortou caminho: vale
	end
	if P.t == "corrida" or P.t == "perseguir" then
		if P.t == "corrida" and not P.solto and i ~= conta(S.feito) + 1 then return end
		if not S.fimEm then S.fimEm = os.clock() + S.tempo; remoto:FireClient(plr, "relogio", S.tempo) end; marcar(plr, i); return
	end
	if P.t == "habilidade" then S.ini = S.ini or {}; if extra ~= "feito" then S.ini[i] = os.clock(); return end; if not S.ini[i] or os.clock() - S.ini[i] < 0.3 * (P.vezes or 3) then return end end
	local it = P.itens and (P.itens[i] or P.itens[1])
	if P.t == "identificar" then
		if extra ~= "marcar" then remoto:FireClient(plr, "examinar", { i = i, texto = it[2] }); return end
		if it[4] then marcar(plr, i) else nota(plr, P.dica) end
		return
	end
	if it then nota(plr, it[2]) end
	if P.t == "ir" then nota(plr, P.chegou) end
	marcar(plr, i)
end

-- ------------------------------------------------------------------ conversas
local function entregar(plr, S)
	local uid, m = plr.UserId, mem[plr.UserId]; local h = Perfis.handle(uid); if not h or S.entregando then return end
	S.entregando = true; local P, hid = S.P, S.hid
	local foi = Perfis.fila:pedir(uid, h, { tipo = "hist", id = "entrega", t = os.time(), pressa = true,
		aplicar = function(staged)
			local e = Motor.dados(staged)
			for _, q in ipairs(P.itens) do if Nuc.quantos(staged, q[1]) < q[2] then return false, "falta" end end
			for _, q in ipairs(P.itens) do Nuc.retirar(staged, q[1], q[2]) end
			e.c[hid] = { m = S.c.m, p = S.c.p, v = S.c.v, s = { entregue = true } }; staged.hist = e; return true        -- material e marca na mesma gravacao
		end,
		fim = function(ok)
			S.entregando = nil; if ok then S.c.s = { entregue = true }; S.feito = S.c.s; m.rev += 1 end
			if mem[uid] ~= m or m.cena ~= S then return end
			if ok then falar(plr, P.npc, P.f, function() avancar(plr, hid) end) else remoto:FireClient(plr, "recado", "Não foi possível entregar agora. Tente de novo.") end
		end })
	if not foi then S.entregando = nil end
end

local function conversarPasso(plr, S)
	local P, m = S.P, mem[plr.UserId]; local hid = S.hid
	if P.t == "falar" then falar(plr, P.npc, P.f, function() avancar(plr, hid) end)
	elseif P.t == "entregar" then
		if S.feito.entregue then falar(plr, P.npc, P.f, function() avancar(plr, hid) end); return end
		local _, tudo = itensDe(plr, P); if tudo then entregar(plr, S) else falar(plr, P.npc, P.falta) end
	elseif P.t == "escolha" then falar(plr, P.npc, P.f or { "Pense bem." }, function() if m.cena == S then perguntar(plr, S, 1) end end, true) end
end
-- ------------------------------------------------------------------ quadro de pedidos (30/12/2026): 2 papeis por vez, trocam a cada 10 minutos; os mesmos para todos, para dar para fazer junto
local function lerQuadro(plr, m, npc)
	local q = npc:sub(8); local p = PT.npc[npc]; if not p or not perto(plr, V3(p), 20) then return end
	local tem = Motor.pedido(m, D)
	if tem then
		falar(plr, npc, { "Você já está com um pedido no bolso: \"" .. D.h[tem].nome .. "\".", { op = { "Continuar com ele", "Largar o pedido" }, r = { "O papel volta para o bolso.", "Você prende o papel de volta no quadro. Outra pessoa cuida disso." } } }, function(resp)
			if type(resp) == "table" and resp["2"] == 2 then if Motor.largar(m, D, tem) then abrir(plr); salvar(plr); diario(plr) end
			elseif m.c[tem] and m.seg ~= tem then m.volta = m.seg; m.seg = tem; m.rev += 1; abrir(plr); salvar(plr); diario(plr) end
		end)
		return
	end
	local l = {}; for _, hid in ipairs(D.ordem) do local H = D.h[hid]; if H.rep and H.q == q then table.insert(l, H) end end
	local vez = math.floor(os.time() / 600) + (game:GetService("RunService"):IsStudio() and workspace:GetAttribute("Missoes_Vez") or 0); local a = l[vez % #l + 1]; local k = 1 + math.floor(vez / #l) % (#l - 1); local b = l[(vez + k) % #l + 1]
	falar(plr, npc, { "Papéis presos com cera e barbante. Dois pedem ajuda agora.", { op = { a.papel .. "  (" .. pagaDe(plr, m, a) .. " moedas)", b.papel .. "  (" .. pagaDe(plr, m, b) .. " moedas)", "Agora não" }, r = { "Você dobra o papel e guarda no bolso.", "Você dobra o papel e guarda no bolso.", "Os papéis balançam com o vento. Sempre tem mais." } } }, function(resp)
		local e = type(resp) == "table" and (resp["2"] == 1 and a or resp["2"] == 2 and b); if not e then return end
		if Motor.pegar(m, D, e.id, vez % 3 + 1) then abrir(plr); salvar(plr); diario(plr) end
	end)
end
local function conversar(plr, npc)
	local m = mem[plr.UserId]; if not m or type(npc) ~= "string" or not GENTE[npc] then return end
	if npc:sub(1, 7) == "quadro_" then lerQuadro(plr, m, npc); return end
	local function aqui(S) local p = posPessoa(S, npc); return p and perto(plr, p, 20) end
	local function tenta(hid)
		local P, M, c = Motor.atual(m, D, hid); if not P then return false end
		for i, n in ipairs(pessoasDoPasso(P)) do if n == npc and not (P.t == "varios" and c.s and c.s[tostring(i)]) then
			if m.seg ~= hid then
				if P.onde or P.fim then return false end
				m.seg = hid; m.rev += 1; abrir(plr); salvar(plr); diario(plr)
			end
			local S = m.cena; if not S or not aqui(S) then return false end
			if P.t == "varios" then falar(plr, npc, P.npcs[i][2], function() if m.cena == S then S.feito[tostring(i)] = true; m.rev += 1; if conta(S.feito) >= #P.npcs then avancar(plr, hid) else enviarCena(plr); salvar(plr); diario(plr) end end end)
			else conversarPasso(plr, S) end
			return true
		end end
		return false
	end
	if m.seg ~= "" and tenta(m.seg) then return end
	local p = PT.npc[npc]; if not p or not perto(plr, V3(p), 20) then return end
	for _, hid in ipairs(D.ordem) do if hid ~= m.seg and m.c[hid] and tenta(hid) then return end end
	for _, hid in ipairs(D.ordem) do if D.h[hid].npc == npc and Motor.liberada(m, D.h[hid]) then Motor.comecar(m, D, hid); abrir(plr); salvar(plr); diario(plr); conversarPasso(plr, m.cena); return end end
	local l = GENTE[npc][3]; local f = { l[math.random(#l)] }; if GENTE[npc].per then f[2] = { per = GENTE[npc].per, sair = "Até outra hora." } end; falar(plr, npc, f, nil)
end
local function fimFala(plr, tok, resp)
	local m = mem[plr.UserId]; local c = m and m.conversa; if not c or c.tok ~= tok or os.clock() - c.t < 0.08 * c.n then return end
	m.conversa = nil
	for i, f in ipairs(c.linhas) do if type(f) == "table" and f.guarda then local r = type(resp) == "table" and resp[tostring(i)]; m.g[f.guarda] = type(r) == "number" and f.op[r] and r or m.g[f.guarda] or 1; m.rev += 1 end end
	if c.depois then c.depois(resp) end
end
local function responder(plr, i, op)
	local m = mem[plr.UserId]; local S = m and m.cena; if not S or S.P.t ~= "escolha" or S.perg ~= i then return end
	local q = S.P.perguntas[i]; if type(op) ~= "number" or not q.op[op] then return end
	local p = S.P.npc and posPessoa(S, S.P.npc) or V3(pontosDe(S)[1]); if not perto(plr, p, 28) then return end
	S.perg = nil
	if op == q.certa then
		remoto:FireClient(plr, "resposta", q.ok); local hid = S.hid
		S.espera = function() if S.P.perguntas[i + 1] then perguntar(plr, S, i + 1) else avancar(plr, hid) end end
	else remoto:FireClient(plr, "resposta", q.erro); S.espera = function() perguntar(plr, S, i) end end
end

-- ------------------------------------------------------------------ carona (atalho opcional, uma vez por passo) e volta depois de cair
local function levar(plr, p) if not corpo(plr) then return false end; pcall(function() plr:RequestStreamAroundAsync(V3(p), 5) end); if not corpo(plr) then return false end; plr.Character:PivotTo(CFrame.new(p[1], p[2] + 4, p[3]) * CFrame.Angles(0, p[4], 0)); return true end
local function alvoCena(S) local q = S.pts.c or pontosDe(S)[1]; return q and V3(q) end
local function carona(plr)
	local m = mem[plr.UserId]; local S = m and m.cena; if not S or not S.carona then return end
	local r, h = corpo(plr); local a = alvoCena(S); if not r or not a or dist(plr, a) < 200 then return end
	if r.AssemblyRootPart ~= r or h.Sit or h.SeatPart then remoto:FireClient(plr, "recado", "Desça do animal primeiro."); return end
	S.carona = false; remoto:FireClient(plr, "escuro", S.P.carona); task.wait(0.9); if m.cena == S then levar(plr, S.pts.v) end
end
local caiu = {}
local function personagem(plr, ch)
	local h = ch:WaitForChild("Humanoid", 15); if not h then return end
	h.Died:Connect(function() local m = mem[plr.UserId]; local S = m and m.cena; local a = S and S.pts.v and alvoCena(S); local r = ch:FindFirstChild("HumanoidRootPart"); caiu[plr] = a and r and (((r.Position - a) * PLANO).Magnitude < 260 or (S.P.t == "escolta" and Luta.enc[S.key])) and S.key or nil end)
	if caiu[plr] then
		task.wait(1.2); local m = mem[plr.UserId]; local S = m and m.cena
		if S and S.key == caiu[plr] then local en = Luta.enc[S.key]; local v = S.pts.v; if S.P.t == "escolta" and en and en.car then local q = en.car:GetPivot().Position; v = { q.X + 8, q.Y + 2, q.Z + 14, 0 } end; levar(plr, v); remoto:FireClient(plr, "recado", "Você levanta por perto. Ainda não acabou.") end
		caiu[plr] = nil
	end
end

-- ------------------------------------------------------------------ entrada, pedidos e relogio
local ult = {}
remoto.OnServerEvent:Connect(function(plr, oque, a, b)
	if type(oque) ~= "string" or #oque > 12 or workspace:GetAttribute("Missoes") == false then return end
	local t = os.clock(); local u = ult[plr] or {}; ult[plr] = u; if u[oque] and t - u[oque] < (oque == "tocar" and 0.04 or 0.2) then return end; u[oque] = t
	local m = mem[plr.UserId]; if not m then return end
	if oque == "pedir" then diario(plr); enviarCena(plr)
	elseif oque == "falar" then conversar(plr, a)
	elseif oque == "fim" then fimFala(plr, a, b)
	elseif oque == "tocar" then tocar(plr, a, b)
	elseif oque == "responder" then responder(plr, a, b)
	elseif oque == "seguiu" then local S = m.cena; if S and S.espera then local f = S.espera; S.espera = nil; f() end
	elseif oque == "seguir" and type(a) == "string" then if a == "" or (m.c[a] and not m.c[a].fim) then if m.seg ~= a then m.seg = a; m.rev += 1; abrir(plr); salvar(plr); diario(plr) end end
	elseif oque == "carona" then carona(plr) end
end)
local function entrou(plr)
	plr.CharacterAdded:Connect(function(ch) personagem(plr, ch) end); if plr.Character then task.spawn(personagem, plr, plr.Character) end
	for _ = 1, 2000 do local h = Perfis.handle(plr.UserId); if h then local m = Motor.memoria(Perfis.ds:Read(h), D); mem[plr.UserId] = m; if next(m.c) == nil and next(m.feitas) == nil then Motor.comecar(m, D, "pro"); salvar(plr) end; abrir(plr); diario(plr); return end;      -- quem chega pela primeira vez ja comeca procurando Aldren
 task.wait(0.1); if not plr.Parent then return end end
end
Players.PlayerAdded:Connect(entrou); for _, p in ipairs(Players:GetPlayers()) do task.spawn(entrou, p) end
Players.PlayerRemoving:Connect(function(plr) ult[plr] = nil; caiu[plr] = nil; local m = mem[plr.UserId]; task.delay(20, function() if mem[plr.UserId] == m then mem[plr.UserId] = nil end end) end)

local function encontro(plr, m, S)
	local P = S.P; local c = alvoCena(S); if not c or Luta.enc[S.key] or S.acabou then return end
	if dist(plr, c) > (P.t == "furtivo" and 95 or P.t == "escolta" and 40 or 62) then return end
	local function s3(l) local r = {}; for i, p in ipairs(l or {}) do r[i] = V3(p) end return r end
	local raio = P.t == "escolta" and 900 or 150
	Luta.abrir(S.key, { modo = P.t, c = c, s = s3(S.pts.s), ondas = P.ondas, guardas = P.guardas, tempo = P.tempo, nome = P.nome, vida = P.vida, trilha = P.t == "escolta" and s3(S.pts.p) or nil, eventos = P.eventos, ajuda = P.t == "escolta" and m.g.suprimento or P.ajuda,
		jogadores = function() return jogadoresEm(S.key, c, raio) end,
		aoFim = function(jogs) for _, j in ipairs(jogs) do local k = mem[j.plr.UserId]; if k and k.cena and k.cena.key == S.key then avancar(j.plr, k.cena.hid) end end end })
end
while true do
	task.wait(0.4)
	if workspace:GetAttribute("Missoes") ~= false then
		for _, plr in ipairs(Players:GetPlayers()) do
			local m = mem[plr.UserId]; local S = m and m.cena
			if S then
				local ok, er = pcall(function()
					if LUTA[S.P.t] then encontro(plr, m, S) end
					if S.fimEm and not S.acabou and os.clock() > S.fimEm + 0.5 then S.fimEm = nil; S.tempo = math.ceil(S.tempo * 1.25); table.clear(S.feito); m.rev += 1; remoto:FireClient(plr, "recado", "Por pouco! Tente de novo, com mais tempo."); enviarCena(plr) end
					if S.P.t == "entregar" then local l = itensDe(plr, S.P); local k = ""; for _, q in ipairs(l) do k ..= q.tenho .. "/" end; if k ~= S.kItens then S.kItens = k; enviarCena(plr) end end
				end)
				if not ok then warn("[MISSOES] " .. S.key .. ": " .. tostring(er)) end
			end
		end
	end
end
