-- LoboRefugio (ModuleScript filho de LoboKit_Servidor) — 14/12/2026 lote "Refugio com portal" [PROVISORIO]
-- Decisoes do usuario (14/12): o ovo pego no ninho vai direto ao Refugio e choca la; o lobo nasce no Refugio e e chamado
-- pela mochila; Refugio = area propria de cada jogador (so ele entra), separada do mapa, no mesmo servidor; acesso por uma
-- arvore-portal ancestral na Floresta Ancestral e pela Pedra de chamado (item que so vira por missoes/materiais: M4/M5 ainda
-- nao existem, entao hoje so o gancho de teste da a pedra); ovos e animais ficam salvos entre sessoes (DataStore).
-- Feito SO para o Lobo (o modulo comum da mochila/refugio nao foi tocado). Numeros em ConfigKitLobo.RefugioPortal.
local Players = game:GetService("Players")
local DSS = game:GetService("DataStoreService")
local Rep = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SS = game:GetService("ServerStorage")

local M = {}
local C, RP, K
local dados = {}          -- uid -> {carregado, d = {v, ovo = {fim}?, lobo, pedra, ninhoVolta}, sujo}
local dentro = {}         -- uid -> {volta = CFrame}
local areas = {}          -- uid -> {modelo, slot, base, spawn, ovoCF, loboCF}
local slots = {}          -- slot -> uid
local pedraAte = {}       -- uid -> recarga da pedra (hora do servidor)
M.falhar = 0              -- TESTE: as proximas N chamadas ao DataStore falham
M.atraso = 0              -- TESTE: a proxima chamada ao DataStore espera N s (gravacao lenta)
local placa                -- 15/12 lote 2 (definida no visual)
local pendentes = {}      -- uid -> reg de quem saiu com a gravacao falhando (tenta de novo neste servidor)
M.memoria = nil           -- Studio sem acesso a API: guarda em memoria (mesmo caminho de codigo)
local store
local RE

local function agora() return workspace:GetServerTimeNow() end
local function log(s) C.log("[REFUGIO] " .. s) end

-- ------------------------------------------------------------------ dados (DataStore)
local function lojaMemoria()
	M.memoria = M.memoria or {}
	local mem = M.memoria
	local function copia(t) if type(t) ~= "table" then return t end local r = {} for k, v in pairs(t) do r[k] = copia(v) end return r end
	return {
		GetAsync = function(_, chave) return copia(mem[chave]) end,
		UpdateAsync = function(_, chave, fn) local novo = fn(copia(mem[chave])); if novo ~= nil then mem[chave] = copia(novo) end; return novo end,
	}
end
local function chamarDS(fn)
	if M.falhar > 0 then M.falhar -= 1; return false, "falha simulada (teste)" end
	if M.atraso > 0 then local a = M.atraso; M.atraso = 0; task.wait(a) end
	if not store then
		local ok, s = pcall(DSS.GetDataStore, DSS, M.gaveta())
		if not ok then return false, s end
		store = s
	end
	local ok, r = pcall(fn)
	if not ok and RunService:IsStudio() and not M.memoria and tostring(r):find("API") then  -- Studio sem acesso a API
		log("Studio sem acesso ao DataStore (" .. tostring(r) .. "): usa memoria nesta sessao")
		store = lojaMemoria(); ok, r = pcall(fn)
	end
	return ok, r
end
function M.usarMemoria() store = lojaMemoria(); log("TESTE: dados so em memoria nesta sessao") end   -- 15/12 lote 2: testes sem tocar o DataStore real
-- 17/12 lote "Teste de falha dos dados" (decisao do usuario: gaveta so de teste): no Studio, com workspace.RefugioGavetaTeste = true
-- (posto antes do Play) ou o comando usarTeste, usa o DataStore de verdade com outro nome; nunca toca os dados dos jogadores
function M.gaveta() return RP.dataStore .. ((M.testeDS or (RunService:IsStudio() and workspace:GetAttribute("RefugioGavetaTeste") == true)) and "_TESTE" or "") end
function M.usarTeste()
	if not RunService:IsStudio() then return false end
	local nome = RP.dataStore .. "_TESTE"
	local ok, s = pcall(DSS.GetDataStore, DSS, nome); if not ok or not s or s.Name ~= nome then return false, s end   -- Codex 17/12: so troca depois de abrir
	M.testeDS = true; M.memoria = nil
	store = s; log("TESTE: DataStore de verdade, gaveta " .. nome); return true
end
-- Codex 17/12: confere a gaveta ABERTA de fato (nao o nome calculado); qualquer divergencia bloqueia ler/limpar/gravar de teste
local function soTeste()
	if not RunService:IsStudio() or typeof(store) ~= "Instance" or not store:IsA("DataStore") then return false end
	return store.Name == RP.dataStore .. "_TESTE" and M.gaveta() == store.Name
end
function M.lerGaveta(uid) if not soTeste() then return false, "fora da gaveta de teste" end return chamarDS(function() return store:GetAsync("u_" .. uid) end) end
function M.limparGaveta(uid) if not soTeste() then return false, "fora da gaveta de teste" end return chamarDS(function() return store:RemoveAsync("u_" .. uid) end) end
function M.gravarGaveta(uid, fn) if not soTeste() then return false, "fora da gaveta de teste" end return chamarDS(function() return store:UpdateAsync("u_" .. uid, fn) end) end   -- simula outro servidor
local function vazio() return {v = 0, lobo = false, pedra = false, ninhoVolta = 0, regioes = {}, missoes = {}, abates = {}, guardados = {}, tarefas = {}, itens = {}, pecas = {}, formadas = {}} end      -- formadas (26/12): regioes que o dono ja viu nascer
local function temTarefa(Rg, t) if type(Rg.missao) == "table" then return table.find(Rg.missao, t) ~= nil end return Rg.missao == t end   -- 15/12 lote 3
-- 15/12 lote 2: progresso so cresce (regioes e missoes abertas, abates, ovos guardados como contadores recebidos/liberados);
-- duas copias juntam sem perder nem duplicar ovo (o guardado sai quando lib alcanca rec)
local function juntarProg(d, o)
	if type(o) ~= "table" then return end
	local function uniao(x, y) local r = {} for k, v in pairs(x or {}) do if v then r[k] = true end end for k, v in pairs(y or {}) do if v then r[k] = true end end return r end
	d.regioes = uniao(d.regioes, o.regioes); d.missoes = uniao(d.missoes, o.missoes); d.formadas = uniao(d.formadas, o.formadas)
	local ab = {} for k, v in pairs(d.abates or {}) do ab[k] = v end
	for k, v in pairs(o.abates or {}) do ab[k] = math.max(ab[k] or 0, v) end
	d.abates = ab
	local g = {} for k, v in pairs(d.guardados or {}) do g[k] = {rec = v.rec or 0, lib = v.lib or 0} end
	for k, v in pairs(o.guardados or {}) do local x = g[k] or {rec = 0, lib = 0}; g[k] = {rec = math.max(x.rec, v.rec or 0), lib = math.max(x.lib, v.lib or 0)} end
	d.guardados = g
	-- 15/12 lote 3: tarefas (e lugares explorados) so ganham; itens como recebido/gasto (nunca volta item gasto); pecas fabricadas
	local tf = {}
	for _, src in ipairs({d.tarefas or {}, o.tarefas or {}}) do
		for k, v in pairs(src) do
			if type(v) == "table" then local s2 = type(tf[k]) == "table" and tf[k] or {}; for k2, v2 in pairs(v) do if v2 then s2[k2] = true end end; tf[k] = s2
			elseif v and tf[k] == nil then tf[k] = true end
		end
	end
	d.tarefas = tf
	local it = {}
	for _, src in ipairs({d.itens or {}, o.itens or {}}) do for k, v in pairs(src) do local x = it[k] or {rec = 0, gasto = 0}; it[k] = {rec = math.max(x.rec, v.rec or 0), gasto = math.max(x.gasto, v.gasto or 0)} end end
	d.itens = it
	d.pecas = uniao(d.pecas, o.pecas)
	if C.K.idade and d.cresc == nil then d.cresc = C.K.idade.juntar(o.cresc, d.cresc) end   -- 20/12: idade e cor natural
	if d.cuida == nil then d.cuida = o.cuida end                           -- 20/12 lote "Cuidar do lobo" (a tabela nunca muda no lugar)
	if d.fixada == nil then d.fixada = o.fixada end                        -- 18/12: missao fixada na tela ("" = nenhuma)
	if d.pelagem == nil then d.pelagem = o.pelagem end                     -- 18/12: pelagem do lobo em uso (so visual)
	if d.vestida == nil then d.vestida = o.vestida end                     -- 16/12 lote A: armadura vestida (so visual)
end
-- 17/12 lote "Teste de falha dos dados" (Codex, item 5): itens e abates sao CONTADORES; duas sessoes que ganham o mesmo recurso
-- somam o que cada uma ganhou desde a ultima gravacao comum (base), em vez de ficar com o maior (5 +2 e +3 = 10, nao 8)
local function copiaCont(t) local r = {} for k, v in pairs(t or {}) do r[k] = type(v) == "table" and {rec = v.rec or 0, gasto = v.gasto or 0} or v end return r end
local function deltaItens(o, a, b)                                         -- o (outra copia) + (a - b) (o que esta copia ganhou desde a base)
	local r = copiaCont(o); a = a or {}; b = b or {}
	for k, x in pairs(a) do
		local y, z = b[k] or {}, r[k] or {rec = 0, gasto = 0}
		r[k] = {rec = (z.rec or 0) + math.max(0, (x.rec or 0) - (y.rec or 0)), gasto = (z.gasto or 0) + math.max(0, (x.gasto or 0) - (y.gasto or 0))}
	end
	return r
end
local function deltaNum(o, a, b) local r = table.clone(o or {}); b = b or {}; for k, v in pairs(a or {}) do r[k] = (r[k] or 0) + math.max(0, v - (b[k] or 0)) end return r end
local function marcarBase(reg) reg.baseIt = copiaCont(reg.d.itens); reg.baseAb = table.clone(reg.d.abates or {}); reg.basePc = table.clone(reg.d.pecas or {}); reg.basePel = reg.d.pelagem; reg.baseFix = reg.d.fixada; reg.baseCr = reg.d.cresc and table.clone(reg.d.cresc); reg.baseCu = reg.d.cuida end
-- 17/12 (revisao do Codex; decisao do usuario "Descontar a repetida"): a mesma peca fabricada nas duas sessoes desde a base fica uma so
-- e o custo de uma delas volta (senao cobrava os materiais duas vezes por uma peca)
local function descontarRepetidas(itens, outras, minhas, base)
	base = base or {}
	for chave, tem in pairs(minhas or {}) do
		if tem and (outras or {})[chave] and not base[chave] then
			local cid, pid = tostring(chave):match("^(%w+)_(%w+)$")
			local rec = cid and RP.armaduras and RP.armaduras[cid] and RP.armaduras[cid].pecas[pid]
			for k, n in pairs(rec or {}) do local x = itens[k]; if x then itens[k] = {rec = x.rec, gasto = math.max(0, (x.gasto or 0) - n)} end end
		end
	end
end
local function ovoDeLobo(o) return type(o) == "table" and (o.regiao or "floresta") == "floresta" end   -- so o ovo de lobo vira lobo
local function contarGuardados(d) local n = 0 for _, g in pairs(d.guardados or {}) do n += math.max(0, (g.rec or 0) - (g.lib or 0)) end return n end

local function atributosOvo(uid)                                          -- o atributo do jogador acompanha o ovo dos dados (inclusive vindo de outra sessao)
	local reg = dados[uid]; local plr = Players:GetPlayerByUserId(uid)
	if not plr or not reg or reg.d ~= (dados[uid] and dados[uid].d) then return end
	local ovo = reg.d.ovo
	plr:SetAttribute("OvoLoboCarregado", (ovo and ovo.carregando) and true or nil)
	plr:SetAttribute("OvoRefugioFim", (ovo and ovo.fim) or nil)
	local n = contarGuardados(reg.d); plr:SetAttribute("OvosGuardados", n > 0 and n or nil)   -- 15/12 lote 2: ovos esperando a regiao abrir
end
local function salvar(uid, motivo, regX)
	local reg = regX or dados[uid]
	if not reg or not reg.carregado then return false end
	while reg.gravando do task.wait(0.1) end                                -- uma gravacao por vez por jogador (em fila)
	reg.gravando = true
	local rev = reg.rev or 0                                                -- revisao local desta copia
	local base = reg.d.v or 0
	local copia = table.clone(reg.d); if copia.ovo then copia.ovo = table.clone(copia.ovo) end
	local bFix = reg.baseFix; local bCr, bCu = reg.baseCr, reg.baseCu                        -- 20/12: idade na ultima gravacao comum
	local bPel = reg.basePel                                                -- 18/12: pelagem em uso na ultima gravacao comum
	local bIt, bAb, bPc = reg.baseIt or {}, reg.baseAb or {}, reg.basePc or {}   -- 17/12: base da ultima gravacao comum desta copia
	-- 24/12 revisao: a gravacao pode ser ACEITA e mesmo assim voltar como erro; a tentativa seguinte achava que era outra sessao e somava os
	-- ganhos de novo. Cada gravacao leva um nome (ult); achando o proprio nome no que esta salvo, a base passa a ser o que ela ja levou.
	M.nTent = (M.nTent or 0) + 1
	local id = string.format("%s-%d-%d-%d", string.sub(game.JobId, 1, 8), uid, os.time(), M.nTent)
	reg.tent = reg.tent or {}; reg.tentN = (reg.tentN or 0) + 1; if reg.tentN > 60 then reg.tent = {}; reg.tentN = 1 end
	reg.tent[id] = {it = copiaCont(copia.itens), ab = table.clone(copia.abates or {}), pc = table.clone(copia.pecas or {}), pel = copia.pelagem, fix = copia.fixada,
		cr = copia.cresc and table.clone(copia.cresc), cu = copia.cuida}
	for tent = 1, 3 do
		local mesclou = false
		local ok, r = chamarDS(function()
			return store:UpdateAsync("u_" .. uid, function(velho)
				local novo = table.clone(copia); novo.ult = id
				local bIt, bAb, bPc, bFix, bPel, bCr, bCu = bIt, bAb, bPc, bFix, bPel, bCr, bCu
				local T = type(velho) == "table" and velho.ult and reg.tent[velho.ult]
				if T then bIt, bAb, bPc, bFix, bPel, bCr, bCu = T.it, T.ab, T.pc, T.fix, T.pel, T.cr, T.cu end   -- 24/12: era uma gravacao desta mesma copia
				if type(velho) == "table" and (velho.v or 0) > base then          -- outra sessao gravou depois: MESCLA, nunca perde
					mesclou = true                                                -- lobo, pedra nem ovo (o ovo so some se virou lobo)
					novo.lobo = novo.lobo == true or velho.lobo == true
					novo.pedra = novo.pedra == true or velho.pedra == true
					novo.ninhoVolta = math.max(novo.ninhoVolta or 0, velho.ninhoVolta or 0)
					juntarProg(novo, velho)                                       -- 15/12 lote 2: regioes, missoes, abates e ovos guardados
					novo.itens = deltaItens(velho.itens, copia.itens, bIt)        -- 17/12: contadores somam os ganhos das duas sessoes
					novo.abates = deltaNum(velho.abates, copia.abates, bAb)
					if copia.fixada == bFix then novo.fixada = velho.fixada end
					if C.K.idade then novo.cresc = C.K.idade.juntar(velho.cresc, copia.cresc, bCr) end   -- 20/12: nunca rejuvenesce; bonus das duas soma
					if C.K.cuidado then novo.cuida = C.K.cuidado.juntar(velho.cuida, copia.cuida, bCu) end   -- 20/12: nome, fome, vinculo e jeito
					if copia.pelagem == bPel then novo.pelagem = velho.pelagem end   -- 18/12: esta sessao nao trocou a pelagem: vale a da outra
					descontarRepetidas(novo.itens, velho.pecas, copia.pecas, bPc)   -- 17/12: mesma peca nas duas sessoes: cobra uma vez
					if novo.lobo and ovoDeLobo(novo.ovo) then novo.ovo = nil elseif novo.lobo then -- 15/12 lote 2: o ovo de outra regiao continua (nao virou lobo)
					elseif type(velho.ovo) == "table" and (not novo.ovo or (novo.ovo.carregando and velho.ovo.fim)) then novo.ovo = table.clone(velho.ovo) end
				end
				novo.v = math.max(base, type(velho) == "table" and velho.v or 0) + 1
				return novo
			end)
		end)
		if ok and r then
			reg.d.v = r.v; reg.tent = {}; reg.tentN = 0
			if (reg.rev or 0) == rev then
				reg.d.lobo, reg.d.pedra, reg.d.ovo, reg.d.ninhoVolta = r.lobo, r.pedra, r.ovo, r.ninhoVolta
				reg.d.regioes, reg.d.missoes, reg.d.abates, reg.d.guardados = r.regioes, r.missoes, r.abates, r.guardados; reg.d.formadas = r.formadas or {}
				reg.d.tarefas, reg.d.itens, reg.d.pecas, reg.d.pelagem, reg.d.fixada = r.tarefas, r.itens, r.pecas, r.pelagem, r.fixada
				local cuL = reg.d.cuida                                            -- 20/12: fome/jeito andam a cada passo sem contar revisao
				reg.d.cresc = r.cresc; reg.d.cuida = r.cuida
				marcarBase(reg)
				if C.K.cuidado and cuL ~= copia.cuida then reg.d.cuida = C.K.cuidado.juntar(r.cuida, cuL, copia.cuida) end   -- nao desfaz o que andou
				reg.sujo = false
				if dados[uid] == reg then atributosOvo(uid) end
			else                                                                -- mudou durante a gravacao: o local e mais novo; junta e grava de novo
				reg.d.lobo = reg.d.lobo == true or r.lobo == true
				reg.d.pedra = reg.d.pedra == true or r.pedra == true
				reg.d.ninhoVolta = math.max(reg.d.ninhoVolta or 0, r.ninhoVolta or 0)
				local itL, abL, pcL = reg.d.itens, reg.d.abates, reg.d.pecas
				if reg.d.fixada == copia.fixada then reg.d.fixada = r.fixada end; reg.baseFix = r.fixada
				if C.K.idade then reg.d.cresc = C.K.idade.juntar(r.cresc, reg.d.cresc, copia.cresc); reg.baseCr = r.cresc and table.clone(r.cresc) end   -- 20/12
				if C.K.cuidado then reg.d.cuida = C.K.cuidado.juntar(r.cuida, reg.d.cuida, copia.cuida); reg.baseCu = r.cuida end   -- 20/12
				if reg.d.pelagem == copia.pelagem then reg.d.pelagem = r.pelagem end; reg.basePel = r.pelagem   -- 18/12
				juntarProg(reg.d, r)
				reg.d.itens = deltaItens(r.itens, itL, copia.itens)                -- 17/12: o que ganhou durante a gravacao continua por cima
				reg.d.abates = deltaNum(r.abates, abL, copia.abates)
				descontarRepetidas(reg.d.itens, r.pecas, pcL, copia.pecas)
				reg.baseIt, reg.baseAb, reg.basePc = copiaCont(r.itens), table.clone(r.abates or {}), table.clone(r.pecas or {})
				if reg.d.lobo and ovoDeLobo(reg.d.ovo) then reg.d.ovo = nil
				elseif type(r.ovo) == "table" and r.ovo.fim and (not reg.d.ovo or reg.d.ovo.carregando) then
					reg.d.ovo = table.clone(r.ovo)                                  -- conferencia do Codex 14/12: ovo ja colocado (outra sessao) vale mais que o carregado
				end
				if dados[uid] == reg then atributosOvo(uid) end
				reg.sujo = true
				log(string.format("salvar %d (%s): mudou durante a gravacao; grava de novo", uid, motivo))
				task.defer(salvar, uid, "mudou durante a gravacao", reg)
			end
			reg.gravando = false
			log(string.format("salvo %d (%s)%s: v%d ovo=%s lobo=%s pedra=%s", uid, motivo, mesclou and " MESCLADO com outra sessao" or "", r.v, tostring(r.ovo ~= nil), tostring(r.lobo), tostring(r.pedra)))
			return true
		end
		log(string.format("salvar %d (%s) falhou (%d/3): %s", uid, motivo, tent, tostring(r)))
		task.wait(tent)
	end
	reg.sujo = true                                                         -- tenta de novo no ciclo de 30 s e ao sair
	reg.gravando = false
	return false
end
-- 24/12 revisao: no maximo UMA gravacao esperando por jogador (pedidos seguidos entram todos nela); antes cada mudanca fazia fila propria e um
-- jogador apertando sem parar podia gastar o limite de gravacoes do servidor inteiro
local function mudou(uid, motivo)
	local reg = dados[uid]; if not reg then return end
	reg.rev = (reg.rev or 0) + 1; reg.sujo = true
	if reg.naFila then return end
	reg.naFila = true
	task.spawn(function()
		while reg.gravando do task.wait(0.1) end
		reg.naFila = nil; if dados[uid] == reg then salvar(uid, motivo, reg) end   -- saiu do jogo: a saida ja grava
	end)
end
M.mudou = mudou
function M.sujar(uid) local reg = dados[uid]; if reg then reg.rev = (reg.rev or 0) + 1; reg.sujo = true end end   -- 18/12: contador; grava no ciclo de 30 s

-- ------------------------------------------------------------------ visual (pecas do Studio, provisorio)
local function parte(pai, nome, tam, cf, cor, mat, colide)
	local q = Instance.new("Part"); q.Name = nome; q.Size = tam; q.CFrame = cf; q.Color = cor; q.Material = mat or Enum.Material.Wood
	q.Anchored = true; q.CanCollide = colide == true; q.CanQuery = colide == true; q.CanTouch = false; q.Parent = pai; return q
end
local function bola(pai, nome, d, pos, cor, mat)
	local q = parte(pai, nome, Vector3.new(d, d, d), CFrame.new(pos), cor, mat or Enum.Material.Grass); q.Shape = Enum.PartType.Ball; return q
end
local function vagalumes(p, cor, n)
	local e = Instance.new("ParticleEmitter"); e.Name = "Vagalumes"; e.Color = ColorSequence.new(cor)
	e.LightEmission = 1; e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.18), NumberSequenceKeypoint.new(1, 0)})
	e.Transparency = NumberSequence.new(0.15); e.Lifetime = NumberRange.new(2.5, 4); e.Rate = n or 6
	e.Speed = NumberRange.new(0.6, 1.4); e.SpreadAngle = Vector2.new(60, 60); e.Acceleration = Vector3.new(0, 0.4, 0)
	e.Parent = p; return e
end
local CASCA, ESCURO, VERDES = Color3.fromRGB(74, 58, 42), Color3.fromRGB(22, 19, 16), {Color3.fromRGB(58, 92, 46), Color3.fromRGB(70, 104, 52), Color3.fromRGB(48, 80, 40)}
local BRILHO = Color3.fromRGB(130, 225, 190)

-- arvore antiga e oca: o oco brilha de leve e e a porta (ProximityPrompt)
local function arvorePortal(pai, cf, nome, texto)
	local m = Instance.new("Model"); m.Name = nome
	local tr = parte(m, "Tronco", Vector3.new(26, 12, 12), cf * CFrame.new(0, 13, 0) * CFrame.Angles(0, 0, math.rad(90)), CASCA, Enum.Material.Wood, true)
	tr.Shape = Enum.PartType.Cylinder
	for i = 1, 5 do                                                         -- musgo no tronco
		local a = i * 1.3
		local mu = parte(m, "Musgo", Vector3.new(3, 5, 0.6), cf * CFrame.Angles(0, a, 0) * CFrame.new(0, 3 + i * 2.6, -5.9), Color3.fromRGB(76, 98, 52), Enum.Material.Grass)
		if math.abs(math.sin(a)) < 0.35 and math.cos(a) > 0 then mu:Destroy() end   -- nao cobre o oco
	end
	for i = 1, 7 do                                                         -- raizes abertas
		local a = i / 7 * math.pi * 2 + 0.3
		local r = parte(m, "Raiz", Vector3.new(2.2, 1.6, 7), cf * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.6, -7.5) * CFrame.Angles(math.rad(-14), 0, 0), CASCA, Enum.Material.Wood)
		r.Color = CASCA:Lerp(ESCURO, 0.15)
	end
	for i = 1, 3 do                                                         -- galhos grossos
		local a = i * 2.1
		local g = parte(m, "Galho", Vector3.new(2, 2, 11), cf * CFrame.new(0, 21, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 1, -5) * CFrame.Angles(math.rad(35), 0, 0), CASCA)
	end
	local copa = {{0, 29, 0, 18}, {-9, 26, 3, 14}, {9, 27, -2, 14}, {3, 26, 9, 13}, {-3, 28, -9, 13}, {0, 35, 1, 12},
		{-12, 23, -6, 10}, {12, 23, 6, 10}, {6, 32, -7, 11}, {-7, 32, 6, 11}, {-14, 27, 7, 9}, {13, 28, -8, 9}}
	for i, c in ipairs(copa) do bola(m, "Folhas", c[4], (cf * CFrame.new(c[1], c[2], c[3])).Position, VERDES[i % 3 + 1]:Lerp(Color3.fromRGB(40, 66, 34), (i % 4) * 0.12)) end
	local oco = parte(m, "Oco", Vector3.new(4.6, 7.5, 0.6), cf * CFrame.new(0, 4.4, -6.05), ESCURO, Enum.Material.SmoothPlastic)
	local arco = parte(m, "OcoArco", Vector3.new(4.6, 4.6, 0.6), cf * CFrame.new(0, 8.1, -6.05), ESCURO, Enum.Material.SmoothPlastic)
	arco.Shape = Enum.PartType.Cylinder; arco.CFrame = cf * CFrame.new(0, 8.1, -6.05) * CFrame.Angles(0, math.rad(90), 0)
	local brilho = parte(m, "Brilho", Vector3.new(3.8, 6.6, 0.2), cf * CFrame.new(0, 4.3, -6.4), BRILHO, Enum.Material.Neon)
	brilho.Transparency = 0.55
	local luz = Instance.new("PointLight"); luz.Color = BRILHO; luz.Range = 14; luz.Brightness = 1.2; luz.Parent = brilho
	vagalumes(brilho, BRILHO, 5)
	local pr = Instance.new("ProximityPrompt"); pr.ActionText = texto; pr.ObjectText = "Árvore ancestral"; pr.HoldDuration = 0.6
	pr.MaxActivationDistance = 10; pr.RequiresLineOfSight = false; pr.Parent = oco
	m.PrimaryPart = tr; m.Parent = pai
	return m, pr
end

local function ovoModelo(pai, cf)
	local m = Instance.new("Model"); m.Name = "OvoRefugio"
	local o = parte(m, "Ovo", Vector3.new(2.4, 3.2, 2.4), cf, Color3.fromRGB(214, 206, 188), Enum.Material.Marble)
	local me = Instance.new("SpecialMesh"); me.MeshType = Enum.MeshType.Sphere; me.Parent = o
	for i = 1, 6 do
		local pt = parte(o, "Pinta", Vector3.new(0.5, 0.5, 0.18), cf * CFrame.Angles(0, i * 1.05, 0) * CFrame.new(0, (i % 3 - 1) * 0.7, -1.12), Color3.fromRGB(70, 66, 62), Enum.Material.SmoothPlastic)
		local mp = Instance.new("SpecialMesh"); mp.MeshType = Enum.MeshType.Sphere; mp.Parent = pt
	end
	local bb = Instance.new("BillboardGui"); bb.Name = "Tempo"; bb.Size = UDim2.fromOffset(150, 34); bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.MaxDistance = 40; bb.AlwaysOnTop = false; bb.Parent = o
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.TextColor3 = Color3.fromRGB(240, 232, 210)
	t.TextStrokeTransparency = 0.4; t.Font = Enum.Font.GothamBold; t.TextScaled = true; t.Text = ""; t.Parent = bb
	m.PrimaryPart = o; m.Parent = pai
	return m
end

-- clareira do Refugio (uma por jogador, longe do mapa): chao de grama, borda de arvores, pedras, vagalumes, arvore de saida
local function construirArea(uid)
	local slot = 1; while slots[slot] do slot += 1 end
	slots[slot] = uid
	local base = CFrame.new(RP.origem + Vector3.new(slot * RP.passo, 0, 0))
	if RP.colunas then local c, l = (slot - 1) % RP.colunas, (slot - 1) // RP.colunas; base = CFrame.new(RP.origem + Vector3.new(c * RP.passo, 0, l * (RP.passoZ or RP.passo))) end
	if RP.pecasMapa and M.construirComMapa then
		local a = M.construirComMapa(uid, slot, base); if a then return a end
	end
	local pasta = workspace:FindFirstChild("Refugios") or Instance.new("Folder"); pasta.Name = "Refugios"; pasta.Parent = workspace
	local m = Instance.new("Model"); m.Name = "Refugio_" .. uid
	local R = RP.raio
	local chao = parte(m, "Chao", Vector3.new(4, R * 2, R * 2), base * CFrame.new(0, -2, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(84, 112, 56), Enum.Material.Grass, true)
	chao.Shape = Enum.PartType.Cylinder
	local terra = parte(m, "Terra", Vector3.new(14, R * 2 + 6, R * 2 + 6), base * CFrame.new(0, -9, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(92, 72, 52), Enum.Material.Ground, false)
	terra.Shape = Enum.PartType.Cylinder
	local rnd = Random.new(uid % 100000 + 7)
	for anel = 1, 2 do                                                      -- borda de mata densa (dois aneis desencontrados)
		local n = anel == 1 and 22 or 18
		for i = 1, n do
			local a = (i + (anel - 1) * 0.5) / n * math.pi * 2 + rnd:NextNumber(-0.06, 0.06)
			local r = R - (anel == 1 and rnd:NextNumber(3, 6) or rnd:NextNumber(10, 14))
			local p = base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r)
			local h = rnd:NextNumber(16, 26) + (anel == 1 and 4 or 0)
			local d = rnd:NextNumber(2.6, 3.8)
			local t = parte(m, "Tronco", Vector3.new(h, d, d), p * CFrame.new(0, h / 2, 0) * CFrame.Angles(rnd:NextNumber(-0.05, 0.05), 0, math.rad(90)), CASCA:Lerp(ESCURO, rnd:NextNumber(0, 0.25)), Enum.Material.Wood, true)
			t.Shape = Enum.PartType.Cylinder
			for j = 1, 4 do
				local o = Vector3.new(rnd:NextNumber(-4, 4), h - 3 + rnd:NextNumber(-2, 5), rnd:NextNumber(-4, 4))
				bola(m, "Folhas", rnd:NextNumber(10, 15), (p * CFrame.new(o)).Position, VERDES[(i + j) % 3 + 1]:Lerp(Color3.fromRGB(36, 60, 30), rnd:NextNumber(0, 0.35)))
			end
		end
	end
	for i = 1, 26 do                                                        -- arbustos no pe da mata
		local a = rnd:NextNumber(0, math.pi * 2); local r = R - rnd:NextNumber(8, 16)
		local d = rnd:NextNumber(4, 7)
		local q = bola(m, "Arbusto", d, (base * CFrame.Angles(0, a, 0) * CFrame.new(0, d * 0.25, -r)).Position, VERDES[i % 3 + 1]:Lerp(Color3.fromRGB(90, 110, 50), rnd:NextNumber(0, 0.3)))
	end
	local FLOR = {Color3.fromRGB(240, 236, 220), Color3.fromRGB(236, 206, 90), Color3.fromRGB(170, 140, 210)}
	for i = 1, 34 do                                                        -- flores miudas na grama
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(8, R - 18)
		local q = bola(m, "Flor", 0.6, (base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.3, -r)).Position, FLOR[i % 3 + 1], Enum.Material.SmoothPlastic)
	end
	for i = 1, 7 do                                                         -- pedras com musgo
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(18, R - 14)
		local s = rnd:NextNumber(2.5, 5)
		local q = parte(m, "Pedra", Vector3.new(s * 1.4, s, s * 1.1), base * CFrame.Angles(0, a, 0) * CFrame.new(0, s * 0.3, -r) * CFrame.Angles(rnd:NextNumber(-0.3, 0.3), a, 0), Color3.fromRGB(110, 112, 104), Enum.Material.Rock, true)
	end
	for i = 1, 24 do                                                        -- parede invisivel na borda
		local a = i / 24 * math.pi * 2
		local w = parte(m, "Limite", Vector3.new(2 * math.pi * R / 24 + 2, 40, 2), base * CFrame.Angles(0, a, 0) * CFrame.new(0, 18, -(R - 1)), Color3.new(), Enum.Material.SmoothPlastic, true)
		w.Transparency = 1
	end
	local centro = parte(m, "Centro", Vector3.new(1, 1, 1), base * CFrame.new(0, 4, 0), Color3.new(), Enum.Material.SmoothPlastic); centro.Transparency = 1
	vagalumes(centro, Color3.fromRGB(255, 226, 150), 4).SpreadAngle = Vector2.new(180, 180)
	local luz = Instance.new("PointLight"); luz.Color = Color3.fromRGB(255, 220, 170); luz.Range = 40; luz.Brightness = 0.6; luz.Parent = centro
	local saidaCF = base * CFrame.new(0, 0, -(R - 20)) * CFrame.Angles(0, math.pi, 0)  -- olhando o centro
	local _, prSaida = arvorePortal(m, saidaCF, "ArvoreSaida", "Voltar à floresta")
	prSaida.Triggered:Connect(function(plr) if plr.UserId == uid then M.sair(plr, "arvore de saida") end end)
	-- ninho do ovo e lugar de descanso do lobo
	local ninhoCF = base * CFrame.new(-12, 0, 6)
	local fundo = parte(m, "Ninho", Vector3.new(0.6, 6, 6), ninhoCF * CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(78, 74, 46), Enum.Material.Grass)
	fundo.Shape = Enum.PartType.Cylinder
	for i = 1, 12 do parte(m, "Galho", Vector3.new(0.35, 0.35, 3.4), ninhoCF * CFrame.Angles(0, i / 12 * math.pi * 2, 0) * CFrame.new(2.6, 0.55 + (i % 2) * 0.3, 0) * CFrame.Angles(math.rad(8), math.rad(14), 0), Color3.fromRGB(92, 70, 48)) end
	local spawn = saidaCF * CFrame.new(0, 3, -24)                          -- na frente da arvore de saida (longe da copa)
	m.PrimaryPart = chao; m.Parent = pasta
	local a = {modelo = m, slot = slot, base = base, spawn = spawn, ovoCF = ninhoCF * CFrame.new(0, 1.9, 0), loboCF = ninhoCF * CFrame.new(7, 0, 3)}
	M.promptNinho(a, fundo, uid)
	areas[uid] = a
	log(string.format("area do %d criada (vaga %d)", uid, slot))
	return a
end
local BI                                                                   -- 26/12 Refugio_Biomas: regioes de verdade, ninhos e o ovo que choca (sem o modulo, tudo segue como antes)
local function biomas()
	if BI == nil then local mo = game:GetService("ServerScriptService"):FindFirstChild("Refugio_Biomas"); local ok, x = pcall(function() return mo and require(mo) end); BI = ok and x or false; if not ok then warn("[REFUGIO] Refugio_Biomas: " .. tostring(x)) end end
	return BI or nil
end
local function garantirArea(uid) return areas[uid] or construirArea(uid) end
local function apagarArea(uid)
	local a = areas[uid]; if not a then return end
	areas[uid] = nil; slots[a.slot] = nil; a.modelo:Destroy()
	local Bi = biomas(); if Bi then Bi.apagar(a) end                        -- 26/12: as regioes abertas saem junto
	if a.terreno then workspace.Terrain:FillCylinder(a.base * CFrame.new(0, -4, 0), 80, RP.raio + 56, Enum.Material.Air) end   -- morro de fora vai ate R+50
end

-- ------------------------------------------------------------------ lobo no Refugio
local function alturaPivo() local b = SS:FindFirstChild("LoboAncestral_Modelo"); local v = b and b:GetAttribute("AlturaPivo") or 0; return math.abs(v) < 0.6 and v or 0 end      -- 26/12: o modelo do jogo traz -2 e o lobo do Refugio ficava 2 studs enterrado (mesma conta do offPiv)
local function moverLobo(L, pos, olhar)
	C.noChao(L, pos, olhar, alturaPivo())
	if L.ia then L.ia.mov = nil; L.ia.andando = false end
end
-- 26/12: acordou no meio do ninho: levanta e pula por cima dos galhos para o lado do dono (lado livre: sem agua, degrau nem planta)
local function pularDoNinho(L, a)
	local m = L.modelo; local de = m:GetPivot(); local c = a.ovoCF.Position; local pl = Players:GetPlayerByUserId(L.donoUid or 0); local r = pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
	local d0 = ((r and (r.Position - c).Magnitude < 60 and r.Position or a.spawn.Position) - c) * Vector3.new(1, 0, 1); d0 = d0.Magnitude > 0.5 and d0.Unit or Vector3.zAxis; local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = {workspace.Terrain}
	for _, g in ipairs({35, -35, 70, -70, 105, -105, 0, 140, -140, 180}) do
		local d = CFrame.Angles(0, math.rad(g), 0):VectorToWorldSpace(d0); local p = Vector3.new(c.X, de.Position.Y, c.Z) + d * 9.5; local h = workspace:Raycast(p + Vector3.new(0, 12, 0), Vector3.new(0, -30, 0), rp)
		if h and h.Material ~= Enum.Material.Water and math.abs(h.Position.Y - (de.Position.Y - 1.6)) < 1.6 and #workspace:GetPartBoundsInRadius(h.Position + Vector3.new(0, 1.6, 0), 1.2) == 0 then
			local para = CFrame.lookAt(Vector3.new(h.Position.X, h.Position.Y + alturaPivo(), h.Position.Z), Vector3.new(h.Position.X, h.Position.Y + alturaPivo(), h.Position.Z) + d); local vira = CFrame.lookAt(de.Position, de.Position + d)
			local t0 = os.clock(); while os.clock() - t0 < 0.4 and m.Parent do local k = (os.clock() - t0) / 0.4; m:PivotTo(de:Lerp(vira, k * k * (3 - 2 * k))); game:GetService("RunService").Heartbeat:Wait() end
			pcall(L.C.base, "Trote", 0.12); t0 = os.clock()
			while os.clock() - t0 < 0.7 and m.Parent and L.exibidoRefugio do local k = (os.clock() - t0) / 0.7; local q = vira.Position:Lerp(para.Position, k) + Vector3.new(0, 4 * k * (1 - k) * 2.4, 0); m:PivotTo(CFrame.new(q) * vira.Rotation * CFrame.Angles(math.rad(22 * (1 - 2 * k)), 0, 0)); game:GetService("RunService").Heartbeat:Wait() end
			if m.Parent and L.exibidoRefugio then moverLobo(L, para.Position, d); pcall(L.C.base, "Repouso", 0.25) end
			return
		end
	end
end
local function exibirLobo(L, a, ficar, nasce)                                     -- guardado, mas visivel ao dono dentro da clareira
	if L.estado ~= "Refugio" or not L.refugioSalvo then return end
	if not ficar then moverLobo(L, a.loboCF.Position, (a.spawn.Position - a.loboCF.Position) * Vector3.new(1, 0, 1)) end
	for p, v in pairs(L.refugioSalvo) do
		if p.Parent and (p:IsA("BasePart") or p:IsA("Decal") or p:IsA("Texture")) then p.Transparency = v[1] end
	end
	L.exibidoRefugio = true; L.offPiv = L.offPiv or 0
	if nasce then                                                           -- 26/12: recem-nascido: enrolado dentro da casca; acorda depois
		pcall(L.C.base, "DormirEnrolado", 0); L.modelo:SetAttribute("Dormindo", true); task.wait(3.4); L.modelo:SetAttribute("Dormindo", nil)
		if not L.modelo.Parent or L.estado ~= "Refugio" or not L.exibidoRefugio then return end
	end
	pcall(L.C.base, "Repouso", nasce and 0.9 or 0.3); if nasce then task.wait(1.1); if not L.exibidoRefugio then return end; pcall(pularDoNinho, L, a); if not L.exibidoRefugio then return end; task.wait(0.5) end
	if RP.vida and C.K.IA2 and C.K.IA2.vidaRefugio then C.K.IA2.vidaRefugio(L, a) end   -- 14/12: vive na clareira e vem ao dono
end
local function esconderLobo(L)
	if not L.exibidoRefugio then return end
	L.exibidoRefugio = nil
	if L.vidaRefugio and C.K.IA2 and C.K.IA2.vidaRefugio then C.K.IA2.vidaRefugio(L, nil) end
	if L.estado ~= "Refugio" or not L.refugioSalvo then return end           -- ja foi chamado: o Chamar restaurou tudo
	for p in pairs(L.refugioSalvo) do
		if p.Parent and (p:IsA("BasePart") or p:IsA("Decal") or p:IsA("Texture")) then p.Transparency = 1 end
	end
end
function M.guardar(L, motivo)                                              -- lobo saudavel guardado: o Chamar libera na hora e volta cheio
	local uid = L.donoUid or 0
	L.estado = "Retirado"; C.K.irRefugio(L, motivo)
	C.K.refugioAte[uid] = agora(); L.modelo:SetAttribute("RefugioAte", agora())
	L.refugioCheio = true
end

-- ------------------------------------------------------------------ entrar / sair
local function emCombate(plr)
	local t = C.K.combateDono[plr.UserId] or 0
	local ch = plr.Character; if ch then t = math.max(t, ch:GetAttribute("UltimoCombate") or 0) end
	return agora() - t < RP.semCombateSeg
end
local function teleportar(plr, cf)
	RE:FireClient(plr, "fade")
	if workspace.StreamingEnabled then pcall(plr.RequestStreamAroundAsync, plr, cf.Position, 4) end   -- o cliente carrega o lugar antes
	task.wait(0.35)
	local ch = plr.Character; if ch then ch:PivotTo(cf) end
end
local entrando = {}                                                        -- 24/12 revisao: uid -> area sendo montada (E apertado de novo criava outra area, que nunca saia)
local function recusar(plr, por) log(plr.Name .. " nao entrou: " .. por); RE:FireClient(plr, "recusado", por); return false, por end
function M.entrar(plr, voltaCF, origem)
	local uid = plr.UserId
	local reg = dados[uid]
	if dentro[uid] then return recusar(plr, "ja esta no refugio") end
	if entrando[uid] then return false, "ja esta entrando" end
	if not reg or not reg.carregado then return recusar(plr, "dados do refugio nao carregaram") end
	local ch = plr.Character; local hrp = ch and ch:FindFirstChild("HumanoidRootPart"); local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return recusar(plr, "sem personagem") end
	local L0 = C.loboDe(uid)                                                 -- 24/12 revisao: no lobo o jogador vai por solda, sem Seat (descendo tambem conta)
	if hum.SeatPart or L0 and L0.montada then return recusar(plr, "montado: desca antes") end
	if emCombate(plr) then return recusar(plr, "em combate") end
	if plr:GetAttribute("OvoFuga") or plr:GetAttribute("OvoFugaCroc") then return recusar(plr, "ainda em fuga com o ovo") end      -- 26/12: o Refugio nao e atalho na fuga com o ovo
	entrando[uid] = true
	local okA, a = pcall(garantirArea, uid)
	entrando[uid] = nil
	if not okA then log(plr.Name .. ": erro ao montar o refugio: " .. tostring(a)); return recusar(plr, "o refugio nao abriu, tente de novo") end
	if plr.Parent ~= Players or dados[uid] ~= reg then                       -- saiu do jogo durante a montagem
		if not dados[uid] or dados[uid] == reg then apagarArea(uid) end
		return false, "saiu do jogo"
	end
	if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return recusar(plr, "sem personagem") end
	dentro[uid] = {volta = voltaCF}
	plr:SetAttribute("NoRefugioPessoal", true)
	log(plr.Name .. " entrou (" .. origem .. ")")
	teleportar(plr, a.spawn)
	local L = C.loboDe(uid)
	if L then
		if L.estado == "Refugio" then exibirLobo(L, a)
		elseif L.estado == "Livre" then moverLobo(L, (a.spawn * CFrame.new(5, 0, 2)).Position, a.spawn.LookVector) end   -- vem junto
	end
	M.atualizarOvo(uid)
	task.delay(1.4, M.formarPendentes, plr)                                 -- 26/12: regioes abertas la fora nascem agora
	return true
end
function M.sair(plr, motivo)
	local uid = plr.UserId; local e = dentro[uid]
	if not e then return false end
	dentro[uid] = nil; plr:SetAttribute("NoRefugioPessoal", nil)
	if M.limparBancada then M.limparBancada(uid) end                        -- 15/12 lote 3 r2: itens postos na mesa voltam (so se gasta ao formar)
	log(plr.Name .. " saiu (" .. motivo .. ")")
	local L = C.loboDe(uid)
	if L then
		if L.exibidoRefugio then esconderLobo(L)
		elseif L.estado == "Livre" and plr.Character then moverLobo(L, (e.volta * CFrame.new(5, 0, 3)).Position, e.volta.LookVector) end
	end
	if plr.Character and motivo ~= "morreu" then teleportar(plr, e.volta) end
	if RP.apagarSeg then                                                    -- a clareira so existe com o dono dentro
		local a = areas[uid]
		task.delay(RP.apagarSeg, function() if a and areas[uid] == a and not dentro[uid] then apagarArea(uid) end end)
	end
	return true
end

-- ------------------------------------------------------------------ ovo: chega pelo ninho, choca no Refugio
function M.bloqueioOvo(plr)
	local reg = dados[plr.UserId]
	if not reg or not reg.carregado then return "dados do refugio nao carregaram" end
	if reg.d.ovo then return reg.d.ovo.carregando and "ja carrega um ovo" or "ja tem um ovo no refugio" end
	if reg.d.lobo or C.loboDe(plr.UserId) then return "ja tem lobo" end
end
-- 26/12 lote "Ninhos dificeis": quem cai antes de escapar perde o ovo (ele volta ao ninho e pode ser pego de novo)
function M.perderOvo(plr)
	local reg = dados[plr.UserId]; if not (reg and reg.d.ovo and reg.d.ovo.carregando) then return false end
	reg.d.ovo = nil; reg.d.ninhoVolta = nil; plr:SetAttribute("OvoLoboCarregado", nil); log(plr.Name .. ": caiu na fuga e perdeu o ovo")
	mudou(plr.UserId, "perdeu ovo"); M.atualizarOvo(plr.UserId); return true
end
function M.receberOvo(plr, ninhoVolta)
	local uid = plr.UserId; local reg = dados[uid]
	reg.d.ninhoVolta = ninhoVolta or reg.d.ninhoVolta
	if RP.colocarOvo then                                                   -- fica com o jogador ate ele colocar no ninho do Refugio
		reg.d.ovo = {carregando = true, regiao = "floresta"}                    -- 15/12 lote 2: o ovo de lobo e da Floresta
		plr:SetAttribute("OvoLoboCarregado", true)
		log(plr.Name .. ": pegou o ovo (coloque no ninho do Refugio)")
		mudou(uid, "pegou ovo")
		M.atualizarOvo(uid)
		return
	end
	reg.d.ovo = {fim = agora() + RP.chocarSeg}
	plr:SetAttribute("OvoRefugioFim", reg.d.ovo.fim)
	log(string.format("%s: ovo foi para o refugio (choca em %d s)", plr.Name, RP.chocarSeg))
	mudou(uid, "pegou ovo")
	M.atualizarOvo(uid)
end
function M.colocarOvo(plr)
	local uid = plr.UserId; local reg = dados[uid]
	if not dentro[uid] or not areas[uid] then return recusar(plr, "fora do refugio") end
	if not reg or not reg.carregado or not reg.d.ovo or not reg.d.ovo.carregando then return recusar(plr, "sem ovo para colocar") end
	local rg = reg.d.ovo.regiao or "floresta"; local Rg = RP.regioes and RP.regioes[rg]
	if Rg and not M.aberta(uid, rg) and not temTarefa(Rg, "ovoNoNinho") then        -- 15/12 lote 2: ovo de regiao trancada espera guardado
		local gs = table.clone(reg.d.guardados or {}); local g = gs[rg] or {}
		gs[rg] = {rec = (g.rec or 0) + 1, lib = g.lib or 0}; reg.d.guardados = gs; reg.d.ovo = nil
		atributosOvo(uid); mudou(uid, "ovo guardado (" .. rg .. " trancada)")
		log(string.format("%s: ovo de %s guardado (regiao trancada)", plr.Name, Rg.nome))
		RE:FireClient(plr, "aviso", "Ovo guardado: volta para a sua mão quando " .. Rg.nome .. " abrir")
		M.atualizarOvo(uid)
		return false, "regiao trancada"
	end
	reg.d.ovo = {fim = agora() + RP.chocarSeg}
	plr:SetAttribute("OvoLoboCarregado", nil); plr:SetAttribute("OvoRefugioFim", reg.d.ovo.fim)
	log(string.format("%s colocou o ovo no ninho (choca em %d s)", plr.Name, RP.chocarSeg))
	mudou(uid, "colocou o ovo")
	M.atualizarOvo(uid)
	if Rg and temTarefa(Rg, "ovoNoNinho") and not M.aberta(uid, rg) then M.marcarTarefa(plr, "ovoNoNinho") end   -- 15/12 lote 3: uma das missoes
	return true
end

-- ------------------------------------------------------------------ 15/12 lote 2: regioes do Refugio (missao + moedas + abates)
function M.aberta(uid, id) local reg = dados[uid]; return reg ~= nil and reg.d.regioes ~= nil and reg.d.regioes[id] == true end
function M.falta(uid, id)                                                 -- o que falta para abrir (lista vazia = pode abrir)
	local reg = dados[uid]; local Rg = RP.regioes and RP.regioes[id]; local f = {}
	if not reg or not reg.carregado then return {"dados do refúgio não carregaram"} end
	if not Rg then return {"região desconhecida"} end
	if M.aberta(uid, id) then return f end
	if id ~= "floresta" and RP.regioes.floresta and not M.aberta(uid, "floresta") then table.insert(f, "abrir a Floresta Ancestral") end      -- 26/12: a Floresta e sempre a primeira
	local feita = reg.d.missoes and reg.d.missoes[id]
	if not feita then
		if type(Rg.missao) == "table" then                                    -- 15/12 lote 3: lista de missoes
			for _, t in ipairs(Rg.missao) do local ok, pr = M.tarefaInfo(uid, t); if not ok then table.insert(f, string.lower(M.NOMES_T[t] or t) .. (pr and (" (" .. pr .. ")") or "")) end end
		elseif Rg.missao == "ovoNoNinho" then table.insert(f, "colocar um ovo de lobo no ninho")
		elseif Rg.historia then table.insert(f, "terminar a história \"" .. (Rg.historiaNome or Rg.nome) .. "\"")
		else table.insert(f, "missão da região (em breve)") end
	end
	local ab = (reg.d.abates and reg.d.abates.lobo) or 0
	if (Rg.abatesLobo or 0) > ab then table.insert(f, string.format("derrotar lobos selvagens (%d/%d)", ab, Rg.abatesLobo)) end
	if (Rg.custoMoedas or 0) > 0 then table.insert(f, string.format("%d moedas", Rg.custoMoedas)) end   -- moedas ainda nao existem: nao abre
	return f
end
local function fundoPlaca(bb)                                              -- 15/12 lote 3: fundo escuro para ler sobre o ceu/folhas
	for _, n in ipairs({"Titulo", "Linha"}) do
		local t = bb:FindFirstChild(n)
		if t then t.BackgroundColor3 = Color3.fromRGB(24, 20, 14); t.BackgroundTransparency = 0.35; local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = t
			local pd = Instance.new("UIPadding"); pd.PaddingLeft = UDim.new(0, 8); pd.PaddingRight = UDim.new(0, 8); pd.Parent = t end
	end
end
local function placaRegiao(a, id)                                          -- texto da passagem: nome e o que falta
	local Rg = RP.regioes[id]; local mk = Rg.passagem and a.modelo:FindFirstChild("Passagem_Regiao" .. Rg.passagem)
	local bb = mk and mk:FindFirstChild("Placa"); if not bb then return end
	local uid = a.uid; local ab = M.aberta(uid, id); bb.Size = ab and UDim2.fromOffset(230, 80) or UDim2.fromOffset(440, 150); bb.MaxDistance = ab and 36 or 70      -- 26/12: regiao aberta so mostra o nome, pequeno e de perto
	bb.Linha.Text = M.aberta(uid, id) and (Rg.aberta or "") or ("Trancada: " .. table.concat(M.falta(uid, id), ", ")); bb.Linha.Visible = bb.Linha.Text ~= ""
end
-- 26/12 (pedido do usuario: "em vez das arvores descerem, um solo vai se formando e a vegetacao tambem ... apos terminar a missao e ele entrar no refugio"):
-- a regiao aberta so nasce com o dono dentro, uma de cada vez; depois disso ela ja aparece pronta (formadas, gravado)
local function formada(uid, id) local reg = dados[uid]; return reg ~= nil and reg.d.formadas ~= nil and reg.d.formadas[id] == true end
local function formarPendentes(plr)
	local uid = plr.UserId; local a = areas[uid]; local Bi = biomas(); if not a or not Bi or a.formando then return end; a.formando = true
	task.spawn(function()
		local function vivo() return dentro[uid] ~= nil and areas[uid] == a and plr.Parent ~= nil end; local tentou = {}
		while vivo() do
			local id; for _, x in ipairs({"floresta", "pantano", "planicies", "montanhas"}) do if RP.regioes[x] and M.aberta(uid, x) and not formada(uid, x) and not tentou[x] then id = x; break end end; if not id then break end; tentou[id] = true
			local ok, feito = pcall(Bi.formar, a, id, plr, vivo)
			if not ok then log("formar " .. id .. ": " .. tostring(feito)) elseif feito then
				if id == "floresta" then a.campoCentro = nil; a.campoRaio = nil end   -- 15/12 lote 3: o lobo volta a usar o campo todo
				local reg = dados[uid]; if reg then local f = table.clone(reg.d.formadas or {}); f[id] = true; reg.d.formadas = f; mudou(uid, "formada " .. id) end
				task.wait(1.5)
			end
		end
		a.formando = nil
	end)
end
local function abrirVisual(uid, id)
	local a = areas[uid]; if not a then return end
	if id ~= "floresta" then placaRegiao(a, id) end
	local plr = Players:GetPlayerByUserId(uid); if plr and dentro[uid] then formarPendentes(plr) end
end
local function liberarGuardado(plr)                                       -- regiao aberta e mao livre: o ovo guardado volta a ser carregado
	local uid = plr.UserId; local reg = dados[uid]
	if not reg or not reg.carregado or reg.d.ovo then return end
	for rg, g in pairs(reg.d.guardados or {}) do
		if (g.rec or 0) > (g.lib or 0) and M.aberta(uid, rg) then
			local gs = table.clone(reg.d.guardados); gs[rg] = {rec = g.rec, lib = (g.lib or 0) + 1}; reg.d.guardados = gs
			reg.d.ovo = {carregando = true, regiao = rg}
			atributosOvo(uid); mudou(uid, "ovo guardado liberado (" .. rg .. ")")
			log(string.format("%s: ovo guardado de %s liberado (coloque no ninho)", plr.Name, rg))
			M.atualizarOvo(uid)
			return
		end
	end
end
function M.tentarAbrir(plr, id, motivo)
	local uid = plr.UserId; local reg = dados[uid]; local Rg = RP.regioes and RP.regioes[id]
	if not reg or not reg.carregado or not Rg or M.aberta(uid, id) then return false end
	local f = M.falta(uid, id); if #f > 0 then return false, f end
	local rgs = table.clone(reg.d.regioes or {}); rgs[id] = true; reg.d.regioes = rgs
	log(string.format("%s: %s do Refugio ABERTA (%s)", plr.Name, Rg.nome, motivo or "?"))
	mudou(uid, "abriu " .. id); plr:SetAttribute("Regiao_" .. id, true)
	abrirVisual(uid, id)
	if id == "floresta" then M.conferirHistorias(plr) end                    -- quem ja terminou a historia de outro bioma so esperava a Floresta
	liberarGuardado(plr)
	return true
end
function M.cumprirMissao(plr, id, motivo)
	local reg = dados[plr.UserId]; if not reg or not reg.carregado then return false end
	if not (reg.d.missoes and reg.d.missoes[id]) then
		local ms = table.clone(reg.d.missoes or {}); ms[id] = true; reg.d.missoes = ms
		log(string.format("%s: missao de %s cumprida (%s)", plr.Name, id, motivo or "?")); mudou(plr.UserId, "missao " .. id)
	end
	return M.tentarAbrir(plr, id, motivo)
end
function M.contarAbate(uid, especie)                                       -- lobo selvagem derrotado pelo jogador (ou pelo lobo dele)
	local reg = dados[uid]; if not reg or not reg.carregado then return end
	local ab = table.clone(reg.d.abates or {}); ab[especie] = (ab[especie] or 0) + 1; reg.d.abates = ab
	mudou(uid, "abate " .. especie)
	if especie == "lobo" and RP.missoesFloresta and RP.missoesFloresta.peleDoAbate then M.darItem(uid, "peleLobo", 1, "pele do lobo derrotado") end   -- 15/12 lote 3
	local plr = Players:GetPlayerByUserId(uid)
	if plr then for id in pairs(RP.regioes or {}) do if reg.d.missoes and reg.d.missoes[id] then M.tentarAbrir(plr, id, "abates") end end end
	local a = areas[uid]; if a then for id in pairs(RP.regioes or {}) do placaRegiao(a, id) end end
end
M.liberarGuardado = liberarGuardado
M.formarPendentes = formarPendentes
function M.conferirHistorias(plr)                                         -- 26/12: historia do bioma terminada = missao da regiao cumprida
	for id, Rg in pairs(RP.regioes or {}) do
		if Rg.historia and plr:GetAttribute("Historia_" .. Rg.historia) and not M.aberta(plr.UserId, id) then M.cumprirMissao(plr, id, "historia " .. Rg.historia) end
		if M.aberta(plr.UserId, id) then plr:SetAttribute("Regiao_" .. id, true) end
	end
end

-- ------------------------------------------------------------------ 15/12 lote 3: missoes da Floresta, coleta e armadura
M.NOMES_T = {explorar = "Explorar a Floresta", ovoLimpo = "Pegar o ovo sem ser pego", coleta = "Coletar ervas e penas", armadura = "Uma armadura de pele completa", ovoNoNinho = "Colocar um ovo de lobo no ninho"}
local NOME_ITEM = {peleLobo = "pele de lobo", peleUrso = "pele de urso", erva = "erva", pena = "pena"}
local ORDEM_P = {"capuz", "peitoral", "botas"}
function M.recebido(d, k) local x = d.itens and d.itens[k]; return x and (x.rec or 0) or 0 end
function M.tem(d, k) local x = d.itens and d.itens[k]; return x and math.max(0, (x.rec or 0) - (x.gasto or 0)) or 0 end
function M.tarefaInfo(uid, t)                                              -- feito?, progresso
	local reg = dados[uid]; local d = reg and reg.d or {}; local tf = d.tarefas or {}; local MF = RP.missoesFloresta or {}
	if t == "explorar" then
		local lug = (MF.explorar and MF.explorar.lugares) or {"arvore", "rio", "toca"}; local e = type(tf.explorar) == "table" and tf.explorar or {}; local n = 0
		for _, l in ipairs(lug) do if e[l] then n += 1 end end
		return n >= #lug, string.format("%d/%d", n, #lug)
	elseif t == "coleta" then
		local c = MF.coleta or {erva = 5, pena = 3}; local ne, np = M.recebido(d, "erva"), M.recebido(d, "pena")
		return ne >= c.erva and np >= c.pena, string.format("ervas %d/%d, penas %d/%d", math.min(ne, c.erva), c.erva, math.min(np, c.pena), c.pena)
	elseif t == "armadura" then
		if not MF.armaduraLigada then return true, "desligada" end
		for cid, cj in pairs(RP.armaduras or {}) do
			local ok = true; for pid in pairs(cj.pecas) do if not (d.pecas and d.pecas[cid .. "_" .. pid]) then ok = false end end
			if ok then return true, cj.nome end
		end
		return false, "nenhuma completa"
	end
	return tf[t] == true, nil
end
function M.textoMissoes(uid)                                               -- placa do ninho: [x] feito / [ ] falta (com o progresso)
	local Rg = RP.regioes and RP.regioes.floresta; local ls = {}
	for _, t in ipairs((Rg and type(Rg.missao) == "table") and Rg.missao or {"ovoNoNinho"}) do
		local ok, pr = M.tarefaInfo(uid, t)
		if not (t == "armadura" and pr == "desligada") then
			table.insert(ls, string.format('<font color="%s">%s %s%s</font>', ok and "#9be7b4" or "#f2ead6", ok and "[x]" or "[  ]", M.NOMES_T[t] or t, (pr and not ok) and (" · " .. pr) or ""))
		end
	end
	return table.concat(ls, "\n")
end
function M.textoBancada(uid)
	local d = dados[uid] and dados[uid].d or {}
	local t = {string.format("Você tem: pele de lobo %d · pele de urso %d · ervas %d · penas %d", M.tem(d, "peleLobo"), M.tem(d, "peleUrso"), M.tem(d, "erva"), M.tem(d, "pena"))}
	for _, cid in ipairs({"lobo", "urso"}) do
		local cj = RP.armaduras and RP.armaduras[cid]
		if cj then local n = 0; for _, pid in ipairs(ORDEM_P) do if d.pecas and d.pecas[cid .. "_" .. pid] then n += 1 end end; table.insert(t, string.format("%s: %d/3 peças", cj.nome, n)) end
	end
	return table.concat(t, "\n")
end
function M.atualizarPlacas(uid)
	local a = areas[uid]; if not a then return end
	M.atualizarQuadro(uid)
	for id in pairs(RP.regioes or {}) do placaRegiao(a, id) end
end
function M.marcarTarefa(plr, t, sub)
	local uid = plr.UserId; local reg = dados[uid]; if not reg or not reg.carregado then return false end
	local tf = table.clone(reg.d.tarefas or {})
	if sub then local s2 = type(tf[t]) == "table" and table.clone(tf[t]) or {}; if s2[sub] then return false end; s2[sub] = true; tf[t] = s2
	else if tf[t] then return false end; tf[t] = true end
	reg.d.tarefas = tf
	mudou(uid, "tarefa " .. t .. (sub and ("/" .. sub) or ""))
	local ok, pr = M.tarefaInfo(uid, t)
	log(string.format("%s: tarefa %s%s (%s)", plr.Name, t, sub and ("/" .. sub) or "", ok and "feita" or (pr or "")))
	if ok and C.K.idade then C.K.idade.ganhar(uid, "missao") end             -- 20/12: missao inteira cumprida adianta o crescimento
	M.atualizarPlacas(uid)
	M.tentarAbrir(plr, "floresta", "missoes")
	return true
end
function M.darItem(uid, k, n, motivo)                                      -- tambem chamado por outros kits (ex.: pele de urso)
	local reg = dados[uid]; if not reg or not reg.carregado then return false end
	local it = table.clone(reg.d.itens or {}); local x = it[k] or {rec = 0, gasto = 0}; it[k] = {rec = x.rec + (n or 1), gasto = x.gasto}; reg.d.itens = it
	mudou(uid, motivo or ("item " .. k))
	M.atualizarPlacas(uid)
	if M.atualizarBancada then M.atualizarBancada(uid) end
	local plr = Players:GetPlayerByUserId(uid); if plr then M.tentarAbrir(plr, "floresta", "missoes") end
	return true
end
function M.fabricar(plr)                                                   -- bancada: faz a primeira peca que der (lobo, depois urso)
	local uid = plr.UserId; local reg = dados[uid]
	if not reg or not reg.carregado then return false, "dados do refugio nao carregaram" end
	if not dentro[uid] then return false, "fora do refugio" end
	local d = reg.d; local falta1
	for _, cid in ipairs({"lobo", "urso"}) do
		local cj = RP.armaduras[cid]
		for _, pid in ipairs(ORDEM_P) do
			local chave = cid .. "_" .. pid
			if not (d.pecas and d.pecas[chave]) then
				local rec = cj.pecas[pid]; local ok = true
				for k, n in pairs(rec) do if M.tem(d, k) < n then ok = false end end
				if ok then
					local it = table.clone(d.itens or {}); for k, n in pairs(rec) do local x = it[k] or {rec = 0, gasto = 0}; it[k] = {rec = x.rec, gasto = x.gasto + n} end; d.itens = it
					local pc = table.clone(d.pecas or {}); pc[chave] = true; d.pecas = pc
					mudou(uid, "fabricou " .. chave)
					log(string.format("%s fabricou %s (%s)", plr.Name, pid, cj.nome))
					RE:FireClient(plr, "aviso", string.format("Fabricou: %s (%s)", pid, cj.nome))
					M.atualizarPlacas(uid); M.tentarAbrir(plr, "floresta", "armadura")
					return true, chave
				end
				falta1 = falta1 or {cj.nome, pid, rec}
			end
		end
	end
	if falta1 then
		local ps = {}; for k, n in pairs(falta1[3]) do table.insert(ps, string.format("%d %s", n, NOME_ITEM[k] or k)) end; table.sort(ps)
		RE:FireClient(plr, "aviso", string.format("Falta material: %s (%s) pede %s", falta1[2], falta1[1], table.concat(ps, ", ")))
		return false, "falta material"
	end
	RE:FireClient(plr, "aviso", "As duas armaduras já estão completas")
	return false, "completo"
end
function M.perseguido(plr)                                                 -- algum lobo selvagem com este jogador como alvo
	local ch = plr.Character; if not ch then return false end
	for _, L in pairs(C.K.lobos) do
		local I = (not L.dono) and L.ia
		local a = I and I.alvo
		if a and typeof(a) == "Instance" and (a == ch or a:IsDescendantOf(ch)) then return true, L.modelo.Name end
		local e = I and I.ameacas and I.ameacas[ch]                         -- o lobo ja quer atacar (nivel 2+), mesmo sem ser o alvo agora
		if e and (e.nivel or 0) >= 2 then return true, L.modelo.Name end
	end
	return false
end
local tocas
local function posTocas()
	if tocas then return tocas end
	tocas = {}
	local nomes = RP.missoesFloresta.explorar.tocaNomes
	for _, raiz in ipairs({workspace:FindFirstChild("Floresta_Blender"), workspace:FindFirstChild("Fauna_LoboAncestral")}) do
		for _, d in ipairs(raiz and raiz:GetDescendants() or {}) do
			if d:IsA("Folder") or d:IsA("Model") then                         -- as tocas do mapa sao pastas: centro das pecas de dentro
				for _, pad in ipairs(nomes) do if d.Name:find(pad) then
					local soma, n = Vector3.zero, 0
					for _, q in ipairs(d:GetDescendants()) do if q:IsA("BasePart") then soma += q.Position; n += 1 end end
					if n > 0 then table.insert(tocas, soma / n) end
					break
				end end
			end
		end
	end
	log(string.format("missoes: %d tocas de lobo para explorar", #tocas))
	return tocas
end
local function peArvore()
	local ap = C.K.arvorePortal; if not ap then return nil end
	local pe = ap:FindFirstChild("Pe", true)
	return pe and pe.Position or (ap:IsA("Model") and ap:GetPivot().Position or ap.Position)
end
function M.checarMundo(plr)                                                -- 1 vez por segundo, fora do Refugio
	local uid = plr.UserId; local reg = dados[uid]; if not reg or not reg.carregado or dentro[uid] then return nil end
	local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"); if not hrp then return nil end
	local E = RP.missoesFloresta.explorar; local p = hrp.Position; local r = {}
	local tf = reg.d.tarefas or {}; local e = type(tf.explorar) == "table" and tf.explorar or {}
	if not e.arvore then local q = peArvore(); if q and (q - p).Magnitude <= E.raio then r.arvore = M.marcarTarefa(plr, "explorar", "arvore") end end
	if not e.toca then for _, q in ipairs(posTocas()) do if (q - p).Magnitude <= E.raio then r.toca = M.marcarTarefa(plr, "explorar", "toca"); break end end end
	if not e.rio then                                                       -- agua logo abaixo dos pes (raio para baixo que para na agua)
		local rpA = RaycastParams.new(); rpA.FilterType = Enum.RaycastFilterType.Include; rpA.FilterDescendantsInstances = {workspace.Terrain}; rpA.IgnoreWater = false
		local h = workspace:Raycast(p + Vector3.new(0, 1, 0), Vector3.new(0, -7, 0), rpA)
		local hum = plr.Character:FindFirstChildOfClass("Humanoid")
		local nadando = hum and hum:GetState() == Enum.HumanoidStateType.Swimming   -- dentro da agua o raio pode nao parar na superficie
		if nadando or (h and h.Material == Enum.Material.Water) then r.rio = M.marcarTarefa(plr, "explorar", "rio") end
	end
	return r
end
function M.ovoPego(plr)                                                    -- chamado pelo ninho selvagem quando o jogador pega o ovo
	local reg = dados[plr.UserId]; if not reg or not reg.carregado or M.aberta(plr.UserId, "floresta") then return nil end
	if (reg.d.tarefas or {}).ovoLimpo then return true end
	local p, quem = M.perseguido(plr)
	if p then
		log(string.format("%s pegou o ovo perseguido por %s: missao nao conta", plr.Name, tostring(quem)))
		return false
	end
	return M.marcarTarefa(plr, "ovoLimpo")
end
local function brilhoColeta(c, cor)                                        -- brilho leve: luz curta + poucas faiscas subindo
	local l = Instance.new("PointLight"); l.Color = cor; l.Range = 8; l.Brightness = 1.2; l.Parent = c
	local pe = Instance.new("ParticleEmitter"); pe.Name = "Brilho"; pe.Color = ColorSequence.new(cor); pe.LightEmission = 1
	pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0)}); pe.Transparency = NumberSequence.new(0.2)
	pe.Lifetime = NumberRange.new(1.2, 1.8); pe.Rate = 3; pe.Speed = NumberRange.new(0.8, 1.4); pe.SpreadAngle = Vector2.new(25, 25)
	pe.EmissionDirection = Enum.NormalId.Top; pe.Parent = c
end
local function modeloErva(pos)
	local m = Instance.new("Model"); m.Name = "Erva_Coleta"
	for i = 1, 7 do                                                           -- tufo de erva acima do capim (~3 studs)
		local f = Instance.new("Part"); f.Name = "Folha"; f.Size = Vector3.new(0.35, 3, 1); f.Material = Enum.Material.SmoothPlastic
		f.Color = Color3.fromRGB(120, 196, 96):Lerp(Color3.fromRGB(186, 236, 132), (i % 3) / 2)
		f.CFrame = CFrame.new(pos) * CFrame.Angles(0, i / 7 * math.pi * 2, 0) * CFrame.new(0, 1.3, -0.5) * CFrame.Angles(math.rad(-24), 0, 0)
		f.Anchored = true; f.CanCollide = false; f.CanQuery = false; f.CastShadow = false; f.Parent = m
	end
	local c = Instance.new("Part"); c.Name = "Centro"; c.Size = Vector3.new(1, 1, 1); c.Transparency = 1; c.CFrame = CFrame.new(pos + Vector3.new(0, 1.8, 0))
	c.Anchored = true; c.CanCollide = false; c.Parent = m
	brilhoColeta(c, Color3.fromRGB(190, 255, 170))
	m.PrimaryPart = c; return m, c
end
local function modeloPena(pos)
	local m = Instance.new("Model"); m.Name = "Pena_Coleta"
	local base = CFrame.new(pos + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, math.random() * 6.28, 0) * CFrame.Angles(math.rad(-55), 0, math.rad(6))   -- espetada no chao, acima do capim
	local haste = Instance.new("Part"); haste.Name = "Haste"; haste.Size = Vector3.new(0.16, 0.16, 3.4); haste.Color = Color3.fromRGB(226, 220, 204); haste.Material = Enum.Material.SmoothPlastic
	haste.CFrame = base; haste.Anchored = true; haste.CanCollide = false; haste.CanQuery = false; haste.Parent = m
	for _, lado in ipairs({-1, 1}) do
		local v = Instance.new("Part"); v.Name = "Vexilo"; v.Size = Vector3.new(0.7, 0.06, 2.5); v.Color = Color3.fromRGB(196, 188, 170); v.Material = Enum.Material.Fabric
		v.CFrame = base * CFrame.new(lado * 0.38, 0, 0.25) * CFrame.Angles(0, lado * math.rad(4), lado * math.rad(10)); v.Anchored = true; v.CanCollide = false; v.CanQuery = false; v.Parent = m
	end
	local c = Instance.new("Part"); c.Name = "Centro"; c.Size = Vector3.new(1, 1, 1); c.Transparency = 1; c.CFrame = CFrame.new(pos + Vector3.new(0, 1.6, 0))
	c.Anchored = true; c.CanCollide = false; c.Parent = m
	brilhoColeta(c, Color3.fromRGB(255, 244, 210))
	m.PrimaryPart = c; return m, c
end
function M.criarColeta()                                                   -- ervas e penas no chao perto da Arvore Ancestral (voltam depois)
	local c = RP.missoesFloresta.coleta; local centro = peArvore()
	if not centro then log("coleta: sem a Arvore Ancestral"); return end
	local pasta = workspace:FindFirstChild("ColetaFloresta") or Instance.new("Folder"); pasta.Name = "ColetaFloresta"; pasta.Parent = workspace
	local rnd = Random.new(1512); local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = {workspace.Terrain}
	local feitos = {erva = 0, pena = 0}; local alvo = {erva = c.nErvas, pena = c.nPenas}
	local obst = {}                                                         -- plantas, troncos e pedras perto (muitos sem CanQuery): nao nascer embaixo
	for _, raiz in ipairs({workspace:FindFirstChild("Floresta_Blender"), workspace:FindFirstChild("Proto_FlorestaAncestral")}) do
		for _, q in ipairs(raiz and raiz:GetDescendants() or {}) do
			if q:IsA("BasePart") and q.Transparency < 1 then
				local hz = math.max(q.Size.X, q.Size.Z) * 0.5
				if hz < 30 and ((q.Position - centro) * Vector3.new(1, 0, 1)).Magnitude < c.raioSpawn + 30 then table.insert(obst, {q.Position, hz, q.Size.Y * 0.5}) end
			end
		end
		task.wait()
	end
	local function coberto(g)
		for _, o in ipairs(obst) do
			local pos, hz, hy = o[1], o[2], o[3]
			if pos.Y + hy > g.Y + 0.8 and pos.Y - hy < g.Y + 6 and ((pos - g) * Vector3.new(1, 0, 1)).Magnitude < hz * 0.8 + 1.5 then return true end
		end
		return false
	end
	for _ = 1, 600 do
		local k = feitos.erva < alvo.erva and "erva" or (feitos.pena < alvo.pena and "pena" or nil); if not k then break end
		local a = rnd:NextNumber(0, math.pi * 2); local dd = rnd:NextNumber(c.raioMin, c.raioSpawn)
		local q = centro + Vector3.new(math.cos(a) * dd, 0, math.sin(a) * dd)
		local h = workspace:Raycast(q + Vector3.new(0, 250, 0), Vector3.new(0, -500, 0), rp)
		if h and h.Material ~= Enum.Material.Water and h.Normal.Y > 0.75 and not coberto(h.Position) then
			local livre = true
			for _, pp in ipairs(workspace:GetPartBoundsInRadius(h.Position + Vector3.new(0, 1.5, 0), 1.6)) do if pp.CanCollide and pp.Transparency < 1 then livre = false; break end end
			if livre then
				local m, pt = (k == "erva" and modeloErva or modeloPena)(h.Position)
				local pr = Instance.new("ProximityPrompt"); pr.ActionText = "Coletar"; pr.ObjectText = k == "erva" and "Erva" or "Pena"; pr.HoldDuration = 0.4
				pr.MaxActivationDistance = c.pegarDist; pr.RequiresLineOfSight = false; pr.Parent = pt
				pr.Triggered:Connect(function(plr)
					if m.Parent ~= pasta then return end
					local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
					if not hrp or (hrp.Position - pt.Position).Magnitude > c.pegarDist + 4 then return end
					local reg = dados[plr.UserId]; if not reg or not reg.carregado then return recusar(plr, "dados do refugio nao carregaram") end
					m.Parent = nil
					M.darItem(plr.UserId, k, 1, "coletou " .. k)
					RE:FireClient(plr, "aviso", string.format("+1 %s (você tem %d)", NOME_ITEM[k], M.tem(reg.d, k)))
					task.delay(c.voltaSeg, function() m.Parent = pasta end)
				end)
				m.Parent = pasta; feitos[k] += 1
			end
		end
	end
	log(string.format("coleta: %d ervas e %d penas perto da Arvore Ancestral", feitos.erva, feitos.pena))
end
-- ------------------------------------------------------------------ 15/12 lote 3 r2 (pedido do usuario): quadro fisico e bancada real
local TS = game:GetService("TweenService")
local MADEIRA, MADEIRA2, PAPEL = Color3.fromRGB(122, 88, 56), Color3.fromRGB(92, 64, 40), Color3.fromRGB(232, 220, 188)
local function pp(pai, nome, tam, cf, cor, mat, forma)                      -- peca decorativa (sem colisao)
	local q = parte(pai, nome, tam, cf, cor, mat or Enum.Material.SmoothPlastic); q.CastShadow = false
	if forma == "elipse" then local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = q   -- Ball forca tamanho igual nos 3 eixos
	elseif forma then q.Shape = forma end
	return q
end
-- desenhos dos papeis (pecas sobre a face do papel; cf = frente do papel, X direita, Y cima)
local TITULO_PAPEL = {                                                    -- texto escrito em cada papel do quadro
	explorar = "Explorar a Árvore Ancestral, o rio e a toca",
	ovoLimpo = "Pegar o ovo sem ser visto pelos lobos",
	coleta = "Coletar 5 ervas e 3 penas",
	armadura = "Fazer uma armadura de pele",
	ovoNoNinho = "Colocar um ovo de lobo no ninho",
}
local DESENHO = {
	explorar = function(f, cf)                                               -- arvore + gota de agua + pegada
		pp(f, "D", Vector3.new(0.18, 0.55, 0.04), cf * CFrame.new(-0.32, 0.05, 0), Color3.fromRGB(110, 76, 44))
		pp(f, "D", Vector3.new(0.04, 0.6, 0.6), cf * CFrame.new(-0.32, 0.45, 0), Color3.fromRGB(70, 130, 60), nil, Enum.PartType.Cylinder).CFrame = cf * CFrame.new(-0.32, 0.45, 0) * CFrame.Angles(0, math.pi / 2, 0)
		pp(f, "D", Vector3.new(0.04, 0.3, 0.3), cf * CFrame.new(0.32, 0.3, 0), Color3.fromRGB(70, 140, 210), nil, Enum.PartType.Cylinder).CFrame = cf * CFrame.new(0.32, 0.3, 0) * CFrame.Angles(0, math.pi / 2, 0)
		for k, o in ipairs({{0, 0}, {-0.12, 0.14}, {0, 0.18}, {0.12, 0.14}}) do
			local d = k == 1 and 0.18 or 0.08
			pp(f, "D", Vector3.new(0.04, d, d), cf * CFrame.new(0.3 + o[1], -0.25 + o[2], 0), Color3.fromRGB(90, 66, 44), nil, Enum.PartType.Cylinder).CFrame = cf * CFrame.new(0.3 + o[1], -0.25 + o[2], 0) * CFrame.Angles(0, math.pi / 2, 0)
		end
	end,
	ovoLimpo = function(f, cf)                                               -- ovo + olho de lobo fechado (sem ser visto)
		pp(f, "D", Vector3.new(0.5, 0.7, 0.06), cf * CFrame.new(0, 0.15, 0), Color3.fromRGB(240, 236, 220), nil, "elipse")
		pp(f, "D", Vector3.new(0.12, 0.12, 0.08), cf * CFrame.new(0.1, 0.25, 0.02), Color3.fromRGB(150, 130, 100), nil, "elipse")
		pp(f, "D", Vector3.new(0.6, 0.06, 0.04), cf * CFrame.new(0, -0.42, 0) * CFrame.Angles(0, 0, math.rad(8)), Color3.fromRGB(60, 50, 40))
		pp(f, "D", Vector3.new(0.6, 0.06, 0.04), cf * CFrame.new(0, -0.42, 0) * CFrame.Angles(0, 0, math.rad(-8)), Color3.fromRGB(60, 50, 40))
	end,
	coleta = function(f, cf)                                                 -- erva + pena
		for k = -1, 1 do pp(f, "D", Vector3.new(0.1, 0.6, 0.04), cf * CFrame.new(-0.3, 0.05, 0) * CFrame.Angles(0, 0, math.rad(k * 25)) * CFrame.new(0, 0.25, 0), Color3.fromRGB(90, 170, 80)) end
		pp(f, "D", Vector3.new(0.05, 0.8, 0.04), cf * CFrame.new(0.3, 0.1, 0) * CFrame.Angles(0, 0, math.rad(-20)), Color3.fromRGB(200, 190, 170))
		pp(f, "D", Vector3.new(0.22, 0.6, 0.03), cf * CFrame.new(0.33, 0.18, 0) * CFrame.Angles(0, 0, math.rad(-20)), Color3.fromRGB(180, 170, 150))
	end,
	armadura = function(f, cf)                                               -- capuz de pele
		pp(f, "D", Vector3.new(0.7, 0.6, 0.05), cf * CFrame.new(0, 0.1, 0), Color3.fromRGB(130, 112, 96), nil, "elipse")
		for _, x in ipairs({-0.22, 0.22}) do pp(f, "D", Vector3.new(0.14, 0.24, 0.05), cf * CFrame.new(x, 0.42, 0), Color3.fromRGB(110, 94, 80)) end
	end,
	ovoNoNinho = function(f, cf)                                             -- ninho com ovo
		pp(f, "D", Vector3.new(0.8, 0.3, 0.05), cf * CFrame.new(0, -0.15, 0), Color3.fromRGB(120, 90, 56), nil, "elipse")
		pp(f, "D", Vector3.new(0.32, 0.42, 0.06), cf * CFrame.new(0, 0.12, 0), Color3.fromRGB(240, 236, 220), nil, "elipse")
	end,
}
function M.construirQuadro(a, m, base, olharPara)
	local olha = (olharPara - base) * Vector3.new(1, 0, 1)
	local cf = CFrame.lookAt(base, base + (olha.Magnitude > 0.1 and olha.Unit or Vector3.zAxis))
	local q = Instance.new("Model"); q.Name = "QuadroMissoes"
	for _, x in ipairs({-3.4, 3.4}) do parte(q, "Poste", Vector3.new(0.5, 6.4, 0.5), cf * CFrame.new(x, 3.1, 0), MADEIRA2, Enum.Material.Wood, true) end
	local tab = parte(q, "Tabua", Vector3.new(6.4, 3.6, 0.3), cf * CFrame.new(0, 4.3, 0), MADEIRA, Enum.Material.WoodPlanks, true)
	pp(q, "Moldura", Vector3.new(6.8, 0.25, 0.4), cf * CFrame.new(0, 6.2, 0), MADEIRA2, Enum.Material.Wood)
	pp(q, "Moldura", Vector3.new(6.8, 0.25, 0.4), cf * CFrame.new(0, 2.4, 0), MADEIRA2, Enum.Material.Wood)
	pp(q, "Telhado", Vector3.new(7.4, 0.25, 1.2), cf * CFrame.new(0, 6.7, -0.1) * CFrame.Angles(math.rad(-12), 0, 0), MADEIRA2, Enum.Material.WoodPlanks)
	local Rg = RP.regioes.floresta; local lista = {}
	for _, t in ipairs(type(Rg.missao) == "table" and Rg.missao or {"ovoNoNinho"}) do
		if not (t == "armadura" and not (RP.missoesFloresta and RP.missoesFloresta.armaduraLigada)) then table.insert(lista, t) end
	end
	local frente = tab.CFrame * CFrame.new(0, 0, -0.16) * CFrame.Angles(0, math.pi, 0)   -- face voltada ao jogador (lookAt usa -Z)
	local n = #lista; local passo = 6 / math.max(n, 1)
	a.papeis = {}
	for k, t in ipairs(lista) do
		local x = -3 + passo * (k - 0.5)
		local pcf = frente * CFrame.new(x, 0, 0) * CFrame.Angles(0, 0, math.rad(((k % 2) * 2 - 1) * 3))
		local f = Instance.new("Model"); f.Name = "Papel_" .. t
		local papel = pp(f, "Papel", Vector3.new(1.3, 2, 0.04), pcf * CFrame.new(0, 0, 0.02), PAPEL, Enum.Material.SmoothPlastic)
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Back; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 120; sg.LightInfluence = 1; sg.Parent = papel   -- 15/12 r3: missao escrita no papel (pedido do usuario)
		local function escrita(nome, y, h, tam)
			local tl = Instance.new("TextLabel"); tl.Name = nome; tl.BackgroundTransparency = 1; tl.Size = UDim2.new(0.86, 0, h, 0); tl.Position = UDim2.new(0.07, 0, y, 0)
			tl.FontFace = Font.new("rbxasset://fonts/families/Fondamento.json", Enum.FontWeight.Bold); tl.TextColor3 = Color3.fromRGB(58, 38, 22); tl.TextScaled = true; tl.TextWrapped = true
			local lim = Instance.new("UITextSizeConstraint"); lim.MaxTextSize = tam; lim.Parent = tl
			tl.Parent = sg; return tl
		end
		escrita("Titulo", 0.04, 0.21, 48).Text = TITULO_PAPEL[t] or M.NOMES_T[t] or t   -- 16/12 lote D: letras maiores (celular)
		local txtProg = escrita("Progresso", 0.79, 0.19, 42); txtProg.Text = ""   -- r2: 2 linhas, maior
		pp(f, "Prego", Vector3.new(0.14, 0.14, 0.14), pcf * CFrame.new(0, 0.9, 0.08), Color3.fromRGB(150, 40, 36), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		if DESENHO[t] then DESENHO[t](f, pcf * CFrame.new(0, -0.25, 0.06)) end   -- r3: desenho um pouco mais baixo (titulo nao cobre)
		local pts = {}
		local nPts = 0                                                         -- 16/12 lote D r2: sem pontinhos (repetiam o texto e apertavam a linha de baixo)
		for i2 = 1, nPts do                                                    -- pontinhos de progresso (sem texto)
			local px = (i2 - (nPts + 1) / 2) * math.min(0.14, 1 / nPts)
			local d = pp(f, "Ponto", Vector3.new(0.03, 0.09, 0.09), pcf * CFrame.new(px, -0.66, 0.06) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(70, 50, 34), nil, Enum.PartType.Cylinder)
			d.Transparency = 0.75; table.insert(pts, d)
		end
		local selo = pp(f, "Selo", Vector3.new(0.12, 0.42, 0.42), pcf * CFrame.new(0.42, -0.62, 0.08) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(170, 30, 30), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		selo.Transparency = 1
		local v1 = pp(f, "Visto", Vector3.new(0.07, 0.22, 0.03), pcf * CFrame.new(0.38, -0.64, 0.15) * CFrame.Angles(0, 0, math.rad(40)), Color3.fromRGB(250, 220, 200)); v1.Transparency = 1
		local v2 = pp(f, "Visto", Vector3.new(0.07, 0.36, 0.03), pcf * CFrame.new(0.47, -0.6, 0.15) * CFrame.Angles(0, 0, math.rad(-35)), Color3.fromRGB(250, 220, 200)); v2.Transparency = 1
		f.Parent = q
		a.papeis[t] = {selo = selo, visto = {v1, v2}, pontos = pts, papel = papel, prog = txtProg}
	end
	q.WorldPivot = cf; pcall(q.ScaleTo, q, 1.4)                              -- 16/12 lote D: quadro 40% maior (letras legiveis no celular), base no chao
	q.Parent = m
end
function M.atualizarQuadro(uid)
	local a = areas[uid]; if not (a and a.papeis) then return end
	local reg = dados[uid]; local d = reg and reg.d or {}
	for t, P in pairs(a.papeis) do
		local ok = M.tarefaInfo(uid, t)
		P.selo.Transparency = ok and 0 or 1; for _, v in ipairs(P.visto) do v.Transparency = ok and 0 or 1 end
		P.papel.Color = ok and Color3.fromRGB(214, 226, 190) or PAPEL
		local cheios = 0
		if t == "explorar" then local e = type((d.tarefas or {}).explorar) == "table" and d.tarefas.explorar or {}; for _, l in ipairs(RP.missoesFloresta.explorar.lugares) do if e[l] then cheios += 1 end end
		elseif t == "coleta" then local c = RP.missoesFloresta.coleta; cheios = math.min(M.recebido(d, "erva"), c.erva) + math.min(M.recebido(d, "pena"), c.pena) end
		for i2, pt in ipairs(P.pontos) do pt.Transparency = (i2 <= cheios) and 0 or 0.75 end
		local _, txt = M.tarefaInfo(uid, t)
		P.prog.Text = ok and "Feito" or ((t == "explorar" or t == "coleta") and (txt or ""):gsub(", ", "\n") or "")
	end
end
-- bancada: o jogador segura E e poe 1 item por vez; com a receita completa, a peca se forma em cima da mesa
local VISUAL_ITEM = {
	peleLobo = function(pai, cf) local p = pp(pai, "Item", Vector3.new(1.1, 0.25, 0.8), cf, Color3.fromRGB(128, 116, 104), Enum.Material.Fabric); return p end,
	peleUrso = function(pai, cf) local p = pp(pai, "Item", Vector3.new(1.2, 0.3, 0.9), cf, Color3.fromRGB(88, 62, 42), Enum.Material.Fabric); return p end,
	erva = function(pai, cf) local p = pp(pai, "Item", Vector3.new(0.5, 0.15, 0.5), cf, Color3.fromRGB(110, 180, 90), Enum.Material.Grass); return p end,
	pena = function(pai, cf) local p = pp(pai, "Item", Vector3.new(0.2, 0.06, 1), cf, Color3.fromRGB(214, 206, 190), Enum.Material.Fabric); return p end,
}
local function modeloPeca(cid, pid, cf)                                    -- [PROVISORIO] peca feita de partes (modelo de verdade depois)
	local cor = cid == "urso" and Color3.fromRGB(96, 68, 44) or Color3.fromRGB(132, 120, 108)
	local f = Instance.new("Model"); f.Name = "Peca_" .. cid .. "_" .. pid
	if pid == "capuz" then
		local c = pp(f, "Capuz", Vector3.new(1.6, 1.3, 1.7), cf * CFrame.new(0, 0.65, 0), cor, Enum.Material.Fabric, "elipse")
		for _, x in ipairs({-0.45, 0.45}) do pp(f, "Orelha", Vector3.new(0.3, 0.5, 0.2), cf * CFrame.new(x, 1.35, -0.1) * CFrame.Angles(0, 0, x > 0 and -0.3 or 0.3), cor:Lerp(Color3.new(0, 0, 0), 0.15), Enum.Material.Fabric) end
		pp(f, "Borda", Vector3.new(1.5, 0.25, 0.3), cf * CFrame.new(0, 0.35, -0.75), cor:Lerp(Color3.new(1, 1, 1), 0.15), Enum.Material.Fabric)
		f.PrimaryPart = c
	elseif pid == "peitoral" then
		local c = pp(f, "Peito", Vector3.new(2, 1.5, 0.8), cf * CFrame.new(0, 0.75, 0), cor, Enum.Material.Fabric)
		for _, x in ipairs({-0.65, 0.65}) do pp(f, "Ombro", Vector3.new(0.7, 0.4, 0.9), cf * CFrame.new(x, 1.5, 0), cor:Lerp(Color3.new(0, 0, 0), 0.12), Enum.Material.Fabric) end
		pp(f, "Tira", Vector3.new(2.05, 0.2, 0.85), cf * CFrame.new(0, 0.5, 0), Color3.fromRGB(70, 48, 30), Enum.Material.Leather)
		f.PrimaryPart = c
	else
		local c
		for _, x in ipairs({-0.45, 0.45}) do
			local cano = pp(f, "Cano", Vector3.new(0.55, 0.9, 0.55), cf * CFrame.new(x, 0.65, 0.1), cor, Enum.Material.Fabric)
			pp(f, "Pe", Vector3.new(0.6, 0.3, 0.95), cf * CFrame.new(x, 0.15, -0.1), Color3.fromRGB(70, 48, 30), Enum.Material.Leather)
			c = c or cano
		end
		f.PrimaryPart = c
	end
	return f
end
-- 15/12 lote "Armaduras da Floresta Ancestral": pecas de verdade (ReplicatedStorage.LoboAncestral.Armaduras.<cid>_<pid>,
-- PrimaryPart "Origem" nos pes do R15, frente -Z; MeshParts "<cid>_<pid>_E<n>_<camada>", n = etapa de formacao)
local function moldePeca(cid, pid)
	local LA = Rep:FindFirstChild("LoboAncestral"); local f = LA and LA:FindFirstChild("Armaduras")
	return f and f:FindFirstChild(cid .. "_" .. pid)
end
local function vestirPeca(cid, pid, cfPes, esc, pai)                       -- copia da peca sobre um manequim (base 0,25 de altura)
	local mo = moldePeca(cid, pid); if not (mo and mo.PrimaryPart) then return nil end
	local c = mo:Clone()
	c:ScaleTo(esc); c:PivotTo(cfPes * CFrame.new(0, 0.25 * esc, 0))
	for _, q in ipairs(c:GetDescendants()) do if q:IsA("BasePart") then q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false end end
	c.PrimaryPart.Transparency = 1
	c.Parent = pai; return c
end
local function manequim(pai, cfPes, esc, nome)                             -- manequim de madeira no tamanho R15 (pes em y=0,25)
	local mq = Instance.new("Model"); mq.Name = nome
	local cor, cor2 = Color3.fromRGB(176, 136, 92), Color3.fromRGB(122, 88, 56)
	local function bl(n, tam, pos, c, forma) return pp(mq, n, tam * esc, cfPes * CFrame.new(pos * esc), c or cor, Enum.Material.Wood, forma) end
	-- r2: proporcoes do corpo quadrado padrao do Roblox (cabeca cubica 1,16 centrada a 4,87 dos pes), as mesmas dos jogadores
	bl("Base", Vector3.new(2.6, 0.25, 1.9), Vector3.new(0, 0.125, 0), cor2)
	for _, x in ipairs({-0.5, 0.5}) do bl("Perna", Vector3.new(0.92, 2.3, 0.92), Vector3.new(x, 0.25 + 1.15, 0)) end
	bl("Tronco", Vector3.new(1.9, 2.0, 0.96), Vector3.new(0, 0.25 + 3.29, 0))
	for _, x in ipairs({-1.47, 1.47}) do bl("Braco", Vector3.new(0.94, 2.2, 0.94), Vector3.new(x, 0.25 + 3.3, 0)) end
	bl("Cabeca", Vector3.new(1.12, 1.14, 1.12), Vector3.new(0, 0.25 + 4.87, 0))
	mq.Parent = pai; return mq
end
local function faisca(pai, cf, cor, n)                                     -- estouro curto de faiscas
	local a0 = Instance.new("Part"); a0.Anchored = true; a0.CanCollide = false; a0.CanQuery = false; a0.Transparency = 1; a0.Size = Vector3.new(0.2, 0.2, 0.2); a0.CFrame = cf; a0.Parent = pai
	local pe = Instance.new("ParticleEmitter"); pe.Color = ColorSequence.new(cor); pe.LightEmission = 1; pe.Rate = 0
	pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(1, 0)}); pe.Lifetime = NumberRange.new(0.4, 0.8); pe.Speed = NumberRange.new(1.5, 3.5); pe.SpreadAngle = Vector2.new(180, 180); pe.Parent = a0
	pe:Emit(n or 20); task.delay(1.2, function() a0:Destroy() end)
end
local COR_TEMA = {lobo = Color3.fromRGB(120, 230, 255), urso = Color3.fromRGB(255, 160, 50)}
local TEX_FUMACA, TEX_BRILHO = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local function efeitos(c, cid, esc, ligado)                               -- r2: luz propria + particulas do elemento (Lobo = Ar, Urso = Terra)
	local luz = false
	for _, q in ipairs(c:GetDescendants()) do
		if q:IsA("BasePart") then
			local cam = q.Name:match("_E%d+_(%a+)$") or ""
			local pe
			if cam == "vento" then                                            -- correntes de vento: rajadas claras saindo da fita
				pe = Instance.new("ParticleEmitter"); pe.Texture = TEX_FUMACA; pe.Color = ColorSequence.new(Color3.fromRGB(190, 245, 255))
				pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.55), NumberSequenceKeypoint.new(1, 1)})
				pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.25 * esc), NumberSequenceKeypoint.new(1, 0.7 * esc)})
				pe.Speed = NumberRange.new(2 * esc, 4 * esc); pe.Drag = 3; pe.Rate = 5; pe.Lifetime = NumberRange.new(0.6, 1.1); pe.SpreadAngle = Vector2.new(180, 180)
				pe.RotSpeed = NumberRange.new(-120, 120); pe.LightEmission = 0.8
			elseif cam == "pedra" then                                        -- poeira de terra subindo devagar
				pe = Instance.new("ParticleEmitter"); pe.Texture = TEX_FUMACA; pe.Color = ColorSequence.new(Color3.fromRGB(140, 112, 82))
				pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.6), NumberSequenceKeypoint.new(1, 1)})
				pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2 * esc), NumberSequenceKeypoint.new(1, 0.6 * esc)})
				pe.Speed = NumberRange.new(0.3 * esc, 0.8 * esc); pe.Acceleration = Vector3.new(0, 0.8 * esc, 0); pe.Rate = 3; pe.Lifetime = NumberRange.new(1.2, 2)
				pe.SpreadAngle = Vector2.new(60, 60)
			elseif cam == "ambar" then                                        -- brasas de ambar subindo
				pe = Instance.new("ParticleEmitter"); pe.Texture = TEX_BRILHO; pe.Color = ColorSequence.new(Color3.fromRGB(255, 170, 60)); pe.LightEmission = 1
				pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.18 * esc), NumberSequenceKeypoint.new(1, 0)})
				pe.Speed = NumberRange.new(0.4 * esc, 1 * esc); pe.Acceleration = Vector3.new(0, 1.5 * esc, 0); pe.Rate = 4; pe.Lifetime = NumberRange.new(0.8, 1.4)
				pe.SpreadAngle = Vector2.new(40, 40)
			elseif cam == "penas" then                                        -- brilho de ar nas penas
				pe = Instance.new("ParticleEmitter"); pe.Texture = TEX_BRILHO; pe.Color = ColorSequence.new(Color3.fromRGB(200, 250, 255)); pe.LightEmission = 1
				pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.14 * esc), NumberSequenceKeypoint.new(1, 0)})
				pe.Speed = NumberRange.new(1 * esc, 2 * esc); pe.Rate = 3; pe.Lifetime = NumberRange.new(0.5, 0.9); pe.SpreadAngle = Vector2.new(180, 180)
			end
			if pe then pe.Name = "Elemento"; pe.Enabled = ligado; pe:SetAttribute("Ligado", ligado); pe:AddTag("EfeitoArmadura"); pe.Parent = q end   -- 16/12 lote E: LOD por distancia no cliente
			if not luz and (cam == "runas" or cam == "gema") then
				local L = Instance.new("PointLight"); L.Name = "LuzElemento"; L.Color = COR_TEMA[cid]; L.Brightness = 1.6; L.Range = 7 * esc; L.Shadows = false
				L.Enabled = ligado; L:SetAttribute("Ligado", ligado); L:AddTag("EfeitoArmadura"); L.Parent = q; luz = true
			end
		end
	end
end
local function ligarEfeitos(c, ligado)
	for _, x in ipairs(c:GetDescendants()) do if x.Name == "Elemento" or x.Name == "LuzElemento" then x.Enabled = ligado; x:SetAttribute("Ligado", ligado) end end   -- Ligado: o cliente (LOD) nunca religa o que o servidor desligou
end
local expositores = {}                                                     -- uid -> {modelo, cfs = {cid = cf}, vestidas = {k = modelo}}
local bancadas = {}                                                        -- uid -> {modelo, tampo, prompt, alvo = {cid, pid}, postos = {k = n}, visuais = {}, forma}
local function proximaPeca(d)                                              -- primeira peca que o material dele permite
	local falta1
	for _, cid in ipairs({"lobo", "urso"}) do
		for _, pid in ipairs(ORDEM_P) do
			if not (d.pecas and d.pecas[cid .. "_" .. pid]) then
				local rec = RP.armaduras[cid].pecas[pid]; local ok = true
				for k, n in pairs(rec) do if M.tem(d, k) < n then ok = false end end
				if ok then return cid, pid end
				falta1 = falta1 or {cid, pid}
			end
		end
	end
	return nil, nil, falta1
end
local function textoPrompt(uid)
	local B = bancadas[uid]; local reg = dados[uid]; if not (B and reg) then return end
	local cid, pid = B.alvo and B.alvo[1], B.alvo and B.alvo[2]
	if not cid then cid, pid = proximaPeca(reg.d) end
	if not cid then B.prompt.ActionText = "Sem material"; B.prompt.Enabled = true; return end
	local rec = RP.armaduras[cid].pecas[pid]
	for _, k in ipairs({"peleLobo", "peleUrso", "pena", "erva"}) do
		if rec[k] and (B.postos[k] or 0) < rec[k] then B.prompt.ActionText = "Colocar " .. (NOME_ITEM[k] or k); return end
	end
end
function M.atualizarBancada(uid) textoPrompt(uid); if M.atualizarExpositor then M.atualizarExpositor(uid) end end
function M.limparBancada(uid)
	local B = bancadas[uid]; if not B then return end
	for _, v in ipairs(B.visuais) do v:Destroy() end
	if B.forma then B.forma.modelo:Destroy(); B.forma = nil end
	B.visuais = {}; B.postos = {}; B.alvo = nil; B.formando = nil
	textoPrompt(uid)
end
local function criarForma(B, cid, pid)                                     -- peca invisivel no manequim da bancada; aparece por etapas
	local c = vestirPeca(cid, pid, B.mqCF, B.mqEsc, B.modelo); if not c then return end
	local partes, G = {}, 1
	for _, q in ipairs(c:GetDescendants()) do
		if q:IsA("BasePart") and q ~= c.PrimaryPart then
			local e = tonumber(q.Name:match("_E(%d+)_")) or 1; G = math.max(G, e)
			table.insert(partes, {q = q, e = e, t = q.Transparency, s = q.Size, cf = q.CFrame}); q.Transparency = 1
		end
	end
	efeitos(c, cid, B.mqEsc, false)
	B.forma = {modelo = c, partes = partes, G = G, mostrada = 0, cid = cid}
end
local function revelar(B, ate)                                             -- mostra as camadas ate a etapa 'ate' (crescem no lugar)
	local F = B.forma; if not F or ate <= F.mostrada then return end
	for _, P in ipairs(F.partes) do
		if P.e > F.mostrada and P.e <= ate then
			local q = P.q; q.Size = P.s * 0.4; q.CFrame = P.cf * CFrame.new(0, 0.5 * B.mqEsc, 0); q.Transparency = 1
			TS:Create(q, TweenInfo.new(0.75, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = P.s, CFrame = P.cf}):Play()
			TS:Create(q, TweenInfo.new(0.45), {Transparency = P.t}):Play()
		end
	end
	faisca(B.modelo, B.mqCF * CFrame.new(0, 3.2 * B.mqEsc, 0), COR_TEMA[F.cid], 18)
	F.mostrada = ate
end
local function formar(plr, B)                                              -- gasta o material (atomico) e anima a peca se formando
	local uid = plr.UserId; local reg = dados[uid]; local cid, pid = B.alvo[1], B.alvo[2]
	local d = reg.d; local rec = RP.armaduras[cid].pecas[pid]
	for k, n in pairs(rec) do if M.tem(d, k) < n then M.limparBancada(uid); return false end end   -- mudou no meio (outra sessao): nao forma
	local it = table.clone(d.itens or {}); for k, n in pairs(rec) do local x = it[k] or {rec = 0, gasto = 0}; it[k] = {rec = x.rec, gasto = x.gasto + n} end; d.itens = it
	local pc = table.clone(d.pecas or {}); pc[cid .. "_" .. pid] = true; d.pecas = pc
	mudou(uid, "formou " .. cid .. "_" .. pid)
	log(string.format("%s formou %s (%s) na bancada", plr.Name, pid, RP.armaduras[cid].nome))
	B.formando = true; B.prompt.Enabled = false
	if B.forma then                                                     -- peca de verdade: ja se formou camada por camada no manequim
		local F = B.forma; task.wait(0.9); revelar(B, F.G)
		local luz = Instance.new("PointLight"); luz.Color = COR_TEMA[cid]; luz.Range = 0; luz.Brightness = 2.5; luz.Parent = B.tampo
		TS:Create(luz, TweenInfo.new(0.6), {Range = 16}):Play()
		for _, P in ipairs(F.partes) do                                 -- o brilho (runas/gema) pulsa ao terminar
			if P.q.Material == Enum.Material.Neon then TS:Create(P.q, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 3, true), {Size = P.s * 1.25}):Play() end
		end
		faisca(B.modelo, B.mqCF * CFrame.new(0, 3 * B.mqEsc, 0), COR_TEMA[cid], 45); ligarEfeitos(F.modelo, true)
		RE:FireClient(plr, "aviso", string.format("%s de %s %s", pid == "capuz" and "Capuz" or (pid == "peitoral" and "Peitoral" or "Botas"), RP.armaduras[cid].nome:lower(), pid == "botas" and "prontas" or "pronto"))
		M.atualizarPlacas(uid); M.tentarAbrir(plr, "floresta", "armadura")
		task.wait(2.6)
		ligarEfeitos(F.modelo, false); for _, P in ipairs(F.partes) do TS:Create(P.q, TweenInfo.new(0.6), {Transparency = 1}):Play() end
		TS:Create(luz, TweenInfo.new(0.6), {Range = 0}):Play()
		task.wait(0.4); M.atualizarExpositor(uid, cid .. "_" .. pid)           -- a peca passa para o expositor
		task.wait(0.3); F.modelo:Destroy(); luz:Destroy(); B.forma = nil
		for _, v in ipairs(B.visuais) do v:Destroy() end; B.visuais = {}; B.postos = {}; B.alvo = nil
		B.formando = nil; B.prompt.Enabled = true; textoPrompt(uid)
		return true
	end
	local centro = B.tampo.CFrame * CFrame.new(0, B.tampo.Size.Y / 2, 0)
	local luz = Instance.new("PointLight"); luz.Color = Color3.fromRGB(255, 214, 150); luz.Range = 0; luz.Brightness = 2; luz.Parent = B.tampo
	TS:Create(luz, TweenInfo.new(1.2), {Range = 14}):Play()
	for _, v in ipairs(B.visuais) do                                       -- os itens sobem girando ate o meio e somem
		TS:Create(v, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {CFrame = centro * CFrame.new(0, 1.6, 0) * CFrame.Angles(math.random() * 6, math.random() * 6, 0), Size = v.Size * 0.2, Transparency = 0.6}):Play()
	end
	task.wait(1.25)
	for _, v in ipairs(B.visuais) do v:Destroy() end; B.visuais = {}; B.postos = {}; B.alvo = nil
	local brilho = Instance.new("Part"); brilho.Name = "Brilho"; brilho.Shape = Enum.PartType.Ball; brilho.Material = Enum.Material.Neon; brilho.Color = Color3.fromRGB(255, 226, 170)
	brilho.Anchored = true; brilho.CanCollide = false; brilho.CanQuery = false; brilho.Size = Vector3.new(0.3, 0.3, 0.3); brilho.CFrame = centro * CFrame.new(0, 1.6, 0); brilho.Parent = B.modelo
	local pe = Instance.new("ParticleEmitter"); pe.Color = ColorSequence.new(Color3.fromRGB(255, 226, 170)); pe.LightEmission = 1; pe.Rate = 40
	pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)}); pe.Lifetime = NumberRange.new(0.6, 1); pe.Speed = NumberRange.new(2, 4); pe.SpreadAngle = Vector2.new(180, 180); pe.Parent = brilho
	TS:Create(brilho, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = Vector3.new(2.6, 2.6, 2.6), Transparency = 0.3}):Play()
	task.wait(0.6)
	local peca = modeloPeca(cid, pid, centro * CFrame.new(0, 0.05, 0))
	local alvos = {}
	for _, q in ipairs(peca:GetDescendants()) do if q:IsA("BasePart") then alvos[q] = {q.Size, q.CFrame}; q.Size = q.Size * 0.05; q.CFrame = brilho.CFrame end end
	peca.Parent = B.modelo
	for q, v in pairs(alvos) do TS:Create(q, TweenInfo.new(0.9, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = v[1], CFrame = v[2]}):Play() end
	TS:Create(brilho, TweenInfo.new(0.9), {Size = Vector3.new(0.2, 0.2, 0.2), Transparency = 1}):Play()
	pe.Rate = 0
	task.wait(1)
	brilho:Destroy()
	RE:FireClient(plr, "aviso", string.format("%s de %s %s", pid == "capuz" and "Capuz" or (pid == "peitoral" and "Peitoral" or "Botas"), RP.armaduras[cid].nome:lower(), pid == "botas" and "prontas" or "pronto"))
	M.atualizarPlacas(uid); M.tentarAbrir(plr, "floresta", "armadura")
	task.wait(3)
	for q in pairs(alvos) do TS:Create(q, TweenInfo.new(0.8), {Transparency = 1}):Play() end
	TS:Create(luz, TweenInfo.new(0.8), {Range = 0}):Play()
	task.wait(0.85); peca:Destroy(); luz:Destroy()
	B.formando = nil; B.prompt.Enabled = true; textoPrompt(uid)
	return true
end
function M.colocarNaBancada(plr)                                           -- 1 item por vez (segurar E)
	local uid = plr.UserId; local reg = dados[uid]; local B = bancadas[uid]
	if not (reg and reg.carregado and B) then return false, "sem dados" end
	if not dentro[uid] then return false, "fora do refugio" end
	if B.formando then return false, "formando" end
	local d = reg.d
	if not B.alvo then
		local cid, pid, falta1 = proximaPeca(d)
		if not cid then
			if falta1 then
				local ps = {}; for k, n in pairs(RP.armaduras[falta1[1]].pecas[falta1[2]]) do table.insert(ps, string.format("%d %s", n, NOME_ITEM[k] or k)) end; table.sort(ps)
				RE:FireClient(plr, "aviso", "Falta: " .. table.concat(ps, ", "))
			end
			return false, "falta material"
		end
		B.alvo = {cid, pid}
		criarForma(B, cid, pid)
	end
	local rec = RP.armaduras[B.alvo[1]].pecas[B.alvo[2]]
	local item
	for _, k in ipairs({"peleLobo", "peleUrso", "pena", "erva"}) do if rec[k] and (B.postos[k] or 0) < rec[k] then item = k; break end end
	if not item then return false, "ja completo" end
	if M.tem(d, item) < rec[item] then M.limparBancada(uid); return false, "material mudou" end
	B.postos[item] = (B.postos[item] or 0) + 1
	local nPost = #B.visuais
	local slot = B.tampo.CFrame * CFrame.new(-3.1 + (nPost % 3) * 0.95, B.tampo.Size.Y / 2 + 0.15 + math.floor(nPost / 6) * 0.3, (math.floor(nPost / 3) % 2 == 0) and -0.6 or 0.6) * CFrame.Angles(0, math.rad(math.random(-25, 25)), 0)
	local v = VISUAL_ITEM[item](B.modelo, slot * CFrame.new(0, 1.2, 0))
	TS:Create(v, TweenInfo.new(0.35, Enum.EasingStyle.Bounce), {CFrame = slot}):Play()
	table.insert(B.visuais, v)
	local completo = true
	for k, n in pairs(rec) do if (B.postos[k] or 0) < n then completo = false end end
	if B.forma then                                                     -- o item vai da mesa para o manequim e vira a proxima camada
		local N, i = 0, 0; for k, n in pairs(rec) do N += n; i += math.min(B.postos[k] or 0, n) end
		local ate = math.max(1, math.ceil(i * B.forma.G / N))
		if completo then ate = B.forma.G - 1 end                        -- a ultima camada fica para o fechamento
		local F = B.forma
		task.delay(0.45, function()
			if B.forma ~= F or not v.Parent then return end
			TS:Create(v, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {CFrame = B.mqCF * CFrame.new(0, 3 * B.mqEsc, 0), Size = v.Size * 0.2, Transparency = 0.5}):Play()
			task.wait(0.45); if B.forma ~= F then return end
			v.Transparency = 1; revelar(B, math.max(ate, F.mostrada))
		end)
	end
	if completo then task.spawn(formar, plr, B) else textoPrompt(uid) end
	return true, item
end
function M.construirBancada(a, m, base, olharPara)
	local uid = a.uid
	local olha = (olharPara - base) * Vector3.new(1, 0, 1)
	local cf = CFrame.lookAt(base, base + (olha.Magnitude > 0.1 and olha.Unit or Vector3.zAxis))
	local bm = Instance.new("Model"); bm.Name = "Bancada"
	local tampo = parte(bm, "Tampo", Vector3.new(7.6, 0.7, 3.4), cf * CFrame.new(0, 3.65, 0), Color3.fromRGB(150, 110, 70), Enum.Material.WoodPlanks, true)
	for _, x in ipairs({-3.3, 3.3}) do for _, z in ipairs({-1.3, 1.3}) do parte(bm, "Perna", Vector3.new(0.6, 3.3, 0.6), cf * CFrame.new(x, 1.65, z), MADEIRA2, Enum.Material.Wood, true) end end
	parte(bm, "Prateleira", Vector3.new(7, 0.3, 2.8), cf * CFrame.new(0, 0.9, 0), MADEIRA, Enum.Material.WoodPlanks, true)
	for _, z in ipairs({-1.3, 1.3}) do pp(bm, "Travessa", Vector3.new(6.6, 0.35, 0.35), cf * CFrame.new(0, 2.6, z), MADEIRA2, Enum.Material.Wood) end
	-- morsa (prensa) na ponta e ferramentas
	local mx = cf * CFrame.new(3.3, 4.15, -1.2)
	pp(bm, "Morsa", Vector3.new(0.7, 0.5, 0.6), mx, Color3.fromRGB(80, 80, 84), Enum.Material.Metal)
	pp(bm, "Morsa", Vector3.new(0.7, 0.5, 0.25), mx * CFrame.new(0, 0, -0.55), Color3.fromRGB(80, 80, 84), Enum.Material.Metal)
	pp(bm, "Rosca", Vector3.new(1.1, 0.12, 0.12), mx * CFrame.new(0, 0, -0.95) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(60, 60, 64), Enum.Material.Metal, Enum.PartType.Cylinder)
	local mt = cf * CFrame.new(-2.9, 4.05, -1.25) * CFrame.Angles(0, math.rad(20), 0)
	pp(bm, "Cabo", Vector3.new(0.16, 0.16, 1.2), mt, Color3.fromRGB(120, 86, 52), Enum.Material.Wood)
	pp(bm, "Martelo", Vector3.new(0.5, 0.24, 0.24), mt * CFrame.new(0, 0, -0.6), Color3.fromRGB(90, 90, 96), Enum.Material.Metal)
	local fc = cf * CFrame.new(-1.6, 4.03, -1.35) * CFrame.Angles(0, math.rad(-70), 0)
	pp(bm, "Faca", Vector3.new(0.12, 0.05, 0.9), fc, Color3.fromRGB(190, 190, 196), Enum.Material.Metal)
	pp(bm, "CaboFaca", Vector3.new(0.14, 0.12, 0.45), fc * CFrame.new(0, 0, 0.65), Color3.fromRGB(70, 48, 30), Enum.Material.Leather)
	local rolo = pp(bm, "Rolo", Vector3.new(1.4, 0.45, 0.45), cf * CFrame.new(0, 1.3, 0.4) * CFrame.Angles(0, 0, 0), Color3.fromRGB(110, 82, 56), Enum.Material.Leather, Enum.PartType.Cylinder)
	rolo.CFrame = cf * CFrame.new(1.2, 1.28, 0.4)
	local pr = Instance.new("ProximityPrompt"); pr.ObjectText = "Bancada"; pr.ActionText = "Colocar"; pr.HoldDuration = 0.9; pr.KeyboardKeyCode = Enum.KeyCode.E
	pr.MaxActivationDistance = 9; pr.RequiresLineOfSight = false; pr.Parent = tampo
	pr.Triggered:Connect(function(plr) if plr.UserId == uid then M.colocarNaBancada(plr) end end)
	local mqEsc = 0.6
	local mqCF = tampo.CFrame * CFrame.new(1.7, tampo.Size.Y / 2, 0)            -- manequim de madeira em cima da mesa (frente para o jogador)
	manequim(bm, mqCF, mqEsc, "Manequim")
	bm.Parent = m
	bancadas[uid] = {modelo = bm, tampo = tampo, prompt = pr, postos = {}, visuais = {}, mqCF = mqCF, mqEsc = mqEsc}
	textoPrompt(uid)
end

function M.construirExpositor(a, m, base, olharPara)                      -- dois manequins (Lobo e Urso) com as pecas ja feitas
	local olha = (olharPara - base) * Vector3.new(1, 0, 1)
	local cf = CFrame.lookAt(base, base + (olha.Magnitude > 0.1 and olha.Unit or Vector3.zAxis))
	local ex = Instance.new("Model"); ex.Name = "Expositor"
	local E = {modelo = ex, cfs = {}, vestidas = {}}
	for k, cid in ipairs({"lobo", "urso"}) do
		local c = cf * CFrame.new((k - 1.5) * 4.2, 0, 0)
		local mq = manequim(ex, c, 1, "Manequim_" .. cid); E.cfs[cid] = c
		local tronco = mq and mq:FindFirstChild("Tronco")
		if tronco then                                                     -- 16/12 lote A: vestir/tirar o conjunto deste manequim
			local pr = Instance.new("ProximityPrompt"); pr.Name = "Vestir"; pr.ObjectText = RP.armaduras[cid].nome; pr.ActionText = "Vestir"
			pr.HoldDuration = 0.5; pr.MaxActivationDistance = 9; pr.RequiresLineOfSight = false; pr.Enabled = false; pr.Parent = tronco
			pr.Triggered:Connect(function(plr)
				if plr.UserId ~= a.uid then return end
				local reg = dados[a.uid]; if not (reg and reg.carregado) then return end
				if reg.d.vestida == cid then M.vestir(plr, false) else M.vestir(plr, cid) end
			end)
			E.prompts = E.prompts or {}; E.prompts[cid] = pr
		end
	end
	ex.Parent = m; expositores[a.uid] = E
	M.atualizarExpositor(a.uid)
end
function M.atualizarExpositor(uid, nova)
	local E = expositores[uid]; local reg = dados[uid]; if not (E and reg and E.modelo.Parent) then return end
	for _, cid in ipairs({"lobo", "urso"}) do
		for _, pid in ipairs(ORDEM_P) do
			local k = cid .. "_" .. pid
			if reg.d.pecas and reg.d.pecas[k] and not E.vestidas[k] then
				local c = vestirPeca(cid, pid, E.cfs[cid], 1, E.modelo); E.vestidas[k] = c or true
				if c then efeitos(c, cid, 1, true) end
				if c and nova == k then                                -- aparece crescendo no expositor
					for _, q in ipairs(c:GetDescendants()) do
						if q:IsA("BasePart") and q ~= c.PrimaryPart then
							local s, t = q.Size, q.Transparency; q.Size = s * 0.5; q.Transparency = 1
							TS:Create(q, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = s, Transparency = t}):Play()
						end
					end
					faisca(E.modelo, E.cfs[cid] * CFrame.new(0, 3, 0), COR_TEMA[cid], 30)
				end
			end
		end
		local pr = E.prompts and E.prompts[cid]
		if pr then
			local tem = false; for _, pid in ipairs(ORDEM_P) do if reg.d.pecas and reg.d.pecas[cid .. "_" .. pid] then tem = true end end
			pr.Enabled = tem; pr.ActionText = reg.d.vestida == cid and "Tirar" or "Vestir"
		end
		local vest = reg.d.vestida == cid                                  -- 16/12 lote B: vestida no jogador = so a sombra no manequim
		for _, pid in ipairs(ORDEM_P) do
			local c = E.vestidas[cid .. "_" .. pid]
			if typeof(c) == "Instance" and (c:GetAttribute("Sombra") or false) ~= vest then
				c:SetAttribute("Sombra", vest)
				for _, q in ipairs(c:GetDescendants()) do
					if q:IsA("BasePart") and q ~= c.PrimaryPart then
						local mo = moldePeca(cid, pid); local orig = mo and mo:FindFirstChild(q.Name)   -- transparencia original vem do molde
						TS:Create(q, TweenInfo.new(0.5), {Transparency = vest and 0.86 or (orig and orig.Transparency or 0)}):Play()
					end
				end
				ligarEfeitos(c, not vest)
			end
		end
	end
	if nova and reg.d.vestida and string.sub(nova, 1, #reg.d.vestida + 1) == reg.d.vestida .. "_" then   -- peca nova do conjunto que esta vestido
		local plr = Players:GetPlayerByUserId(uid); if plr then task.defer(M.vestir, plr, reg.d.vestida) end
	end
end

-- ------------------------------------------------------------------ 16/12 lote A: vestir a armadura (so visual; nao muda o combate)
-- As pecas sao soldadas ao corpo quadrado R15 padrao (o mesmo dos manequins): cabeca, tronco, bracos (ombreiras) e canelas (botas).
local repouso                                                              -- [membro] = CFrame relativo aos pes, medido num R15 padrao
local function medirRepouso()
	if repouso then return repouso end
	local ok, rig = pcall(function() return Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15) end)
	if not ok or not rig or not rig:FindFirstChild("HumanoidRootPart") then log("vestir: nao deu para medir o corpo padrao"); return nil end
	rig.HumanoidRootPart.Anchored = true; rig:PivotTo(CFrame.new(0, 4000, 0)); rig.Parent = workspace; task.wait()
	local hrp = rig.HumanoidRootPart; local minY = math.huge
	for _, p in ipairs(rig:GetChildren()) do if p:IsA("BasePart") and p ~= hrp then minY = math.min(minY, p.Position.Y - p.Size.Y / 2) end end
	local pes = CFrame.new(hrp.Position.X, minY, hrp.Position.Z) * (hrp.CFrame - hrp.Position)
	local r = {}
	for _, p in ipairs(rig:GetChildren()) do if p:IsA("BasePart") then r[p.Name] = pes:ToObjectSpace(p.CFrame) end end
	rig:Destroy(); repouso = r; return r
end
local function membro(pid, p, R0)
	if pid == "capuz" then return "Head" end
	local cand
	if pid == "botas" then cand = {"LeftLowerLeg", "RightLowerLeg"}
	elseif math.abs(p.X) > 1.0 then cand = {"LeftUpperArm", "RightUpperArm"}
	else return p.Y < 2.6 and "LowerTorso" or "UpperTorso" end
	local best, bd = nil, math.huge
	for _, n in ipairs(cand) do local r = R0[n]; if r then local d2 = (r.Position - p).Magnitude; if d2 < bd then best, bd = n, d2 end end end
	return best
end
local function ocultar(x, esconder)                                         -- guarda a transparencia original para devolver ao tirar
	if esconder then if x:GetAttribute("TranspAntesArmadura") == nil then x:SetAttribute("TranspAntesArmadura", x.Transparency) end; x.Transparency = 1
	elseif x:GetAttribute("TranspAntesArmadura") ~= nil then x.Transparency = x:GetAttribute("TranspAntesArmadura"); x:SetAttribute("TranspAntesArmadura", nil) end
end
local function acessorios(ch, esconder)                                    -- com o capuz, a cabeca do animal e a cabeca do jogador
	-- 16/12: quem esconde a cabeca, o rosto, o chapeu e o cabelo e o cliente (LoboRefugio_Cliente), so quando a cabeca do animal
	-- ja chegou nele; esconder no servidor deixava ~0,8 s sem cabeca nenhuma enquanto as pecas replicavam.
	ch:SetAttribute("CapuzVestido", esconder and true or nil)
	if not esconder then                                                   -- devolve o que uma versao anterior tenha escondido no servidor
		for _, x in ipairs(ch:GetDescendants()) do if (x:IsA("BasePart") or x:IsA("Decal")) and x:GetAttribute("TranspAntesArmadura") ~= nil then ocultar(x, false) end end
	end
end
function M.tirarDoCorpo(plr)
	local ch = plr.Character; if not ch then return end
	local v = ch:FindFirstChild("ArmaduraVestida"); if v then v:Destroy() end
	acessorios(ch, false); plr:SetAttribute("ArmaduraVestida", nil)
end
function M.aplicarVestida(plr)                                             -- poe no corpo o que esta nos dados (entrar, renascer, peca nova)
	local reg = dados[plr.UserId]; local ch = plr.Character
	if not (reg and reg.carregado and ch) then return false, "sem dados ou corpo" end
	M.tirarDoCorpo(plr)
	local cid = reg.d.vestida; if not cid or not RP.armaduras[cid] then return true, 0 end
	local hum = ch:FindFirstChildOfClass("Humanoid")
	if not hum or hum.RigType ~= Enum.HumanoidRigType.R15 then return false, "corpo nao e R15" end
	local R0 = medirRepouso(); if not R0 then return false, "sem medida" end
	local pasta = Instance.new("Folder"); pasta.Name = "ArmaduraVestida"
	local n, capuz = 0, false
	for _, pid in ipairs(ORDEM_P) do
		local mo = reg.d.pecas and reg.d.pecas[cid .. "_" .. pid] and moldePeca(cid, pid)
		if mo and mo.PrimaryPart then
			local c = mo:Clone(); c:PivotTo(CFrame.identity)
			local origem = c.PrimaryPart; c.PrimaryPart = nil; origem:Destroy()
			for _, q in ipairs(c:GetChildren()) do
				if q:IsA("BasePart") then
					local bp = q:GetAttribute("Membro") or membro(pid, q.Position, R0); local alvo = bp and ch:FindFirstChild(bp)   -- 16/12: a peca pode dizer o membro (calca na coxa, bracadeira no antebraco)
					if alvo and alvo:IsA("BasePart") and R0[bp] then
						local rel = q.CFrame
						q.Anchored = false; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false; q.Massless = true
						q.CFrame = alvo.CFrame * R0[bp]:Inverse() * rel
						local w = Instance.new("Weld"); w.Part0 = alvo; w.Part1 = q; w.C0 = R0[bp]:Inverse() * rel; w.Parent = q
					else q:Destroy() end
				end
			end
			efeitos(c, cid, 1, true)
			c.Parent = pasta; n += 1; if pid == "capuz" then capuz = true end
		end
	end
	if n == 0 then pasta:Destroy(); return true, 0 end
	if capuz then acessorios(ch, true) end
	pasta.Parent = ch; plr:SetAttribute("ArmaduraVestida", cid)
	return true, n
end
function M.vestir(plr, cid)                                                -- false = tirar
	local reg = dados[plr.UserId]; if not (reg and reg.carregado) then return false, "sem dados" end
	if cid and not RP.armaduras[cid] then return false, "conjunto invalido" end
	if cid then
		local tem = false; for _, pid in ipairs(ORDEM_P) do if reg.d.pecas and reg.d.pecas[cid .. "_" .. pid] then tem = true end end
		if not tem then return false, "nenhuma peca feita" end
	end
	if (reg.d.vestida or false) ~= (cid or false) then reg.d.vestida = cid or false; mudou(plr.UserId, cid and ("vestiu " .. cid) or "tirou a armadura") end
	local ok, r = M.aplicarVestida(plr)
	M.atualizarExpositor(plr.UserId)
	return ok, r
end

function M.iniciarMissoes()
	if not RP.missoesFloresta then return end
	task.spawn(function()
		local t0 = os.clock(); while not C.K.arvorePortal and os.clock() - t0 < 60 do task.wait(1) end
		posTocas(); M.criarColeta()
		while true do
			for _, plr in ipairs(Players:GetPlayers()) do local ok, e = pcall(M.checarMundo, plr); if not ok then log("checarMundo: " .. tostring(e)) end end
			task.wait(1)
		end
	end)
end
function M.promptNinho(a, parteNinho, uid)                                 -- "Colocar ovo": so aparece com o dono carregando um ovo
	local pr = Instance.new("ProximityPrompt"); pr.Name = "ColocarOvo"; pr.ActionText = "Colocar ovo"; pr.ObjectText = "Ninho"
	pr.HoldDuration = 0.8; pr.MaxActivationDistance = 11; pr.RequiresLineOfSight = false; pr.Enabled = false; pr.Parent = parteNinho
	pr.Triggered:Connect(function(plr) if plr.UserId == uid then M.colocarOvo(plr) end end)
	a.promptOvo = pr
end
function M.atualizarOvo(uid)
	local a = areas[uid]; if not a then return end
	local reg = dados[uid]; local ovo = reg and reg.d.ovo
	if a.promptOvo then a.promptOvo.Enabled = ovo ~= nil and ovo.carregando == true end
	if ovo and ovo.carregando then ovo = nil end
	local Bi = biomas()
	if Bi then                                                              -- 26/12: o ovo novo (rachas, luz, pedacos de casca) no lugar do antigo
		local m = a.modelo:FindFirstChild("OvoNoNinho")
		if not ovo then if m and not a.racha then m:Destroy() end return end
		if not m then m = Bi.Ovo.novo(a.modelo, a.ninhoPe - Vector3.new(0, 0.06, 0), "lobo", uid) end
		local fim = math.floor(ovo.fim - agora() + os.time() + 0.5); if math.abs((m:GetAttribute("Fim") or 0) - fim) > 1 then Bi.Ovo.tempo(m, fim, RP.chocarSeg) end
		return
	end
	local m = a.modelo:FindFirstChild("OvoRefugio")
	if not ovo then if m and not a.racha then m:Destroy() end return end
	if not m then m = ovoModelo(a.modelo, a.ovoCF) end
	local falta = math.max(0, ovo.fim - agora())
	local t = m.Ovo.Tempo.T; falta = math.ceil(falta); t.Text = falta > 0 and string.format("%d:%02d", falta // 60, falta % 60) or ""
end
local function rachar(a)                                                   -- treme forte e a casca racha
	local m = a.modelo:FindFirstChild("OvoRefugio"); if not m then return end
	a.racha = true
	local cf = a.ovoCF; local t0 = os.clock()
	while os.clock() - t0 < 2.2 and m.Parent do
		local k = (os.clock() - t0) / 2.2
		m:PivotTo(cf * CFrame.Angles(0, 0, math.sin(os.clock() * (14 + 26 * k)) * math.rad(6 + 16 * k))); task.wait(0.04)
	end
	for i = 1, 8 do
		local an = i / 8 * math.pi * 2
		local q = Instance.new("Part"); q.Name = "Casca"; q.Size = Vector3.new(1, 0.7, 0.2); q.Color = Color3.fromRGB(214, 206, 188); q.Material = Enum.Material.Marble
		q.CFrame = cf * CFrame.Angles(0, an, 0) * CFrame.new(0, (i % 3) * 0.6, -1.2); q.CanQuery = false; q.CanTouch = false
		q.AssemblyLinearVelocity = (cf * CFrame.Angles(0, an, 0)).LookVector * -10 + Vector3.new(0, 14, 0); q.Parent = a.modelo
		game:GetService("Debris"):AddItem(q, 3)
	end
	m:Destroy(); a.racha = nil
end
local function nascer(plr, reg)
	local uid = plr.UserId
	reg.nascendo = true
	if C.K.idade then reg.d.cresc = C.K.idade.novo(reg.d.ovo and tonumber(reg.d.ovo.fim)) end   -- 20/12: nasce Filhote; conta da hora em que o ovo ficou pronto
	reg.d.ovo = nil; reg.d.lobo = true                                      -- um so registro: o ovo vira lobo (nunca os dois, nunca nenhum)
	plr:SetAttribute("OvoRefugioFim", nil)
	C.K.chocado[uid] = true
	mudou(uid, "nasceu o lobo")
	local a = dentro[uid] and garantirArea(uid) or areas[uid]
	local Bi = biomas(); local mo = Bi and a and a.modelo:FindFirstChild("OvoNoNinho")
	if mo then                                                              -- espera o dono chegar perto: ninguem perde o nascimento
		a.racha = true; local t0 = os.clock()
		while dentro[uid] and plr.Parent and os.clock() - t0 < 600 do local h = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"); if h and (h.Position - a.ovoCF.Position).Magnitude < 42 then break end; task.wait(0.5) end
		if dentro[uid] and mo.Parent then Bi.Ovo.nascer(mo, function() end) else mo:Destroy() end; a.racha = nil
	elseif a and dentro[uid] then rachar(a) elseif a then local m = a.modelo:FindFirstChild("OvoRefugio"); if m then m:Destroy() end end
	if not C.loboDe(uid) then
		local ch = plr.Character; local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hrp then
			C.darLobo(plr, hrp)
			local L = C.loboDe(uid)
			if L then
				if a then moverLobo(L, a.ovoCF.Position, (a.spawn.Position - a.ovoCF.Position) * Vector3.new(1, 0, 1)) end
				reg.jaCriado = true
				M.guardar(L, "nasceu no refugio")
				if a and dentro[uid] then exibirLobo(L, a, true, mo ~= nil) end
			end
		end
	end
	reg.nascendo = nil
	log("nasceu o lobo de " .. plr.Name .. " no refugio")
	liberarGuardado(plr)                                                   -- 15/12 lote 2
end

-- ------------------------------------------------------------------ pedra de chamado
local function portalPedra(plr, cf)
	local m = Instance.new("Model"); m.Name = "PortalPedra_" .. plr.UserId
	for i = 1, 9 do                                                         -- arco de pedras
		local a = math.rad(-100 + i * 20)
		local p = cf * CFrame.new(math.sin(a) * 4.2, 4 + math.cos(a) * 4.2, 0)
		parte(m, "Pedra", Vector3.new(1.4, 1.2, 1.1), p * CFrame.Angles(0, 0, -a), Color3.fromRGB(104, 108, 100), Enum.Material.Slate)
	end
	local v = parte(m, "Veu", Vector3.new(0.2, 7.4, 7.4), cf * CFrame.new(0, 4, 0) * CFrame.Angles(0, math.rad(90), 0), BRILHO, Enum.Material.Neon)
	v.Shape = Enum.PartType.Cylinder; v.Transparency = 0.5
	local luz = Instance.new("PointLight"); luz.Color = BRILHO; luz.Range = 12; luz.Brightness = 1.4; luz.Parent = v
	vagalumes(v, BRILHO, 10)
	local pr = Instance.new("ProximityPrompt"); pr.ActionText = "Entrar no Refúgio"; pr.ObjectText = "Portal de chamado"
	pr.HoldDuration = 0.4; pr.MaxActivationDistance = 9; pr.RequiresLineOfSight = false; pr.Parent = v
	m.PrimaryPart = v; m.Parent = workspace
	return m, pr
end
function M.usarPedra(plr)
	local uid = plr.UserId; local reg = dados[uid]
	if not reg or not reg.carregado then return recusar(plr, "dados do refugio nao carregaram") end
	if not reg.d.pedra then return recusar(plr, "sem pedra de chamado") end
	if dentro[uid] then return recusar(plr, "ja esta no refugio") end
	if (pedraAte[uid] or 0) > agora() then return recusar(plr, string.format("pedra recarregando (%d s)", math.ceil(pedraAte[uid] - agora()))) end
	local ch = plr.Character; local hrp = ch and ch:FindFirstChild("HumanoidRootPart"); local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return recusar(plr, "sem personagem") end
	local L0 = C.loboDe(uid)
	if hum.SeatPart or L0 and L0.montada then return recusar(plr, "montado: desca antes") end
	if hum.FloorMaterial == Enum.Material.Air then return recusar(plr, "no ar") end
	if emCombate(plr) then return recusar(plr, "em combate") end
	local fr = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z); fr = fr.Magnitude > 0.01 and fr.Unit or Vector3.zAxis
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = {ch}
	local p = hrp.Position + fr * 7
	local r = workspace:Raycast(p + Vector3.new(0, 6, 0), Vector3.new(0, -20, 0), rp)
	local y = r and r.Position.Y or (hrp.Position.Y - 3)
	local cf = CFrame.lookAt(Vector3.new(p.X, y, p.Z), Vector3.new(hrp.Position.X, y, hrp.Position.Z))
	pedraAte[uid] = agora() + RP.pedraRecargaSeg; plr:SetAttribute("PedraRecargaAte", pedraAte[uid])
	local m, pr = portalPedra(plr, cf)
	log(plr.Name .. " abriu o portal da pedra")
	local volta = CFrame.lookAt(hrp.Position, hrp.Position + fr)
	pr.Triggered:Connect(function(quem)
		if quem ~= plr then log(quem.Name .. " tentou o portal de " .. plr.Name .. ": so o dono entra"); return end
		M.entrar(plr, volta, "pedra de chamado")
		m:Destroy()
	end)
	task.delay(RP.pedraPortalSeg, function() if m.Parent then m:Destroy() end end)
	return true
end
function M.darPedra(plr) local reg = dados[plr.UserId]; if not reg or not reg.carregado then return false end; reg.d.pedra = true; plr:SetAttribute("PedraChamado", true); mudou(plr.UserId, "ganhou pedra (teste)"); return true end

-- ------------------------------------------------------------------ jogadores
function M.temLobo(plr, espera)                                            -- espera os dados carregarem (o lobo do jogador vem deles)
	local t0 = os.clock()
	while plr.Parent == Players and os.clock() - t0 < (espera or 0) do
		local reg = dados[plr.UserId]; if reg and reg.pronto then break end
		task.wait(0.25)
	end
	local reg = dados[plr.UserId]
	return reg ~= nil and reg.carregado and reg.d.lobo == true
end
function M.aoCriarLobo(plr)                                                -- 1o lobo da sessao, vindo dos dados: comeca guardado no Refugio
	local reg = dados[plr.UserId]; if not reg or reg.jaCriado then return end
	reg.jaCriado = true
	local L = C.loboDe(plr.UserId)
	if L and reg.d.lobo and L.estado == "Livre" then
		M.guardar(L, "guardado no refugio (entrou no jogo)")
	end
end
local function carregar(plr, tarde)
	local uid = plr.UserId
	local reg = {carregado = false, d = vazio()}
	local pend = pendentes[uid]
	if pend then                                                            -- saiu com gravacao falhando e voltou a este servidor: usa o que ficou
		pendentes[uid] = nil; reg = pend; reg.pronto = nil; reg.jaCriado = nil   -- 24/12 revisao: o lobo volta guardado, como em toda entrada
		log(plr.Name .. ": voltou com dados pendentes neste servidor (usa os da memoria e grava)")
		task.spawn(salvar, uid, "pendente (voltou)", reg)
	end
	dados[uid] = reg
	local legado = false                                                    -- 15/12 lote 3: perfil gravado antes do lote 2 (sem "regioes")
	for tent = 1, (pend and 0 or 4) do
		local ok, r = chamarDS(function() return store:GetAsync("u_" .. uid) end)
		if ok then
			if type(r) == "table" then for k, v in pairs(r) do reg.d[k] = v end; legado = r.regioes == nil end
			marcarBase(reg)                                                   -- 17/12: base dos contadores = o que foi lido
			reg.carregado = true; break
		end
		log(string.format("%s: leitura falhou (%d/4): %s", plr.Name, tent, tostring(r)))
		if plr.Parent ~= Players or dados[uid] ~= reg then return end
		task.wait(tent * 1.5)
	end
	if dados[uid] ~= reg then return end
	reg.pronto = true
	plr:SetAttribute("RefugioDados", reg.carregado and "ok" or "erro")
	if not reg.carregado then log(plr.Name .. ": dados NAO carregaram; nada sera salvo nem recebido (protege o que ja existe)"); return end
	if reg.d.pedra then plr:SetAttribute("PedraChamado", true) end
	if reg.d.ovo and reg.d.ovo.carregando then plr:SetAttribute("OvoLoboCarregado", true)
	elseif reg.d.ovo then plr:SetAttribute("OvoRefugioFim", reg.d.ovo.fim) end
	if (reg.d.ninhoVolta or 0) > agora() and C.K.ninhoVoltaDe then C.K.ninhoVoltaDe(uid, reg.d.ninhoVolta) end
	if reg.d.lobo then C.K.chocado[uid] = true end
	if C.K.idade and C.K.idade.garantir(uid, reg) then mudou(uid, "lobo de antes das idades: Adulto") end   -- 20/12
	if reg.d.lobo and legado and not (reg.d.regioes and reg.d.regioes.floresta) then   -- 15/12 lote 2/3: so perfil antigo com lobo ja cumpriu a Floresta (lobo nascido com a Floresta trancada nao abre)
		local rgs = table.clone(reg.d.regioes or {}); rgs.floresta = true; reg.d.regioes = rgs; mudou(uid, "floresta aberta (ja tinha lobo)")
	end
	atributosOvo(uid); liberarGuardado(plr)
	M.conferirHistorias(plr)
	for _, Rg in pairs(RP.regioes or {}) do if Rg.historia then plr:GetAttributeChangedSignal("Historia_" .. Rg.historia):Connect(function() M.conferirHistorias(plr) end) end end
	if tarde and reg.d.lobo and C.darLobo and not C.loboDe(uid) then          -- 24/12 revisao: a leitura so deu certo depois; antes o lobo so aparecia se o jogador morresse
		local ch = plr.Character; local h = ch and ch:FindFirstChild("HumanoidRootPart"); local hu = ch and ch:FindFirstChildOfClass("Humanoid")
		if h and hu and hu.Health > 0 then C.darLobo(plr, h); M.aoCriarLobo(plr) end
	end
	if reg.d.vestida and M.aplicarVestida then task.spawn(M.aplicarVestida, plr) end   -- 16/12 lote A
	if K.conquista then task.spawn(K.conquista.aoCarregar, uid) end         -- 18/12: pelagem salva e missoes ja cumpridas
	log(string.format("%s: dados carregados v%d (ovo=%s lobo=%s pedra=%s)", plr.Name, reg.d.v or 0, tostring(reg.d.ovo ~= nil), tostring(reg.d.lobo), tostring(reg.d.pedra)))
end
local function saiu(plr)
	local uid = plr.UserId
	dentro[uid] = nil
	local reg = dados[uid]
	if dados[uid] == reg then dados[uid] = nil end
	if reg and reg.carregado then
		pendentes[uid] = reg                                                -- ja fica disponivel: quem voltar durante a gravacao usa este registro
		local ok = salvar(uid, "saiu do jogo", reg)
		if dados[uid] == reg then return end                                -- voltou durante a gravacao: o registro e da sessao nova; nao mexe
		if ok then if pendentes[uid] == reg then pendentes[uid] = nil end
		else log(string.format("%d saiu com a gravacao falhando: dados ficam pendentes neste servidor", uid)) end   -- tenta a cada 30 s e ao fechar
	end
	if dados[uid] then return end                                           -- ja voltou (sessao nova): nao limpa nada dela
	C.K.chocado[uid] = nil                                                -- volta dos dados na proxima entrada
	apagarArea(uid); pedraAte[uid] = nil; expositores[uid] = nil; bancadas[uid] = nil
end

-- 15/12 lote 2: placa no mundo (so aparece de perto): nome em cima, o que falta embaixo
placa = function(pai, titulo, linha, dist)
	local bb = Instance.new("BillboardGui"); bb.Name = "Placa"; bb.Size = UDim2.fromOffset(440, 150); bb.StudsOffsetWorldSpace = Vector3.new(0, 7, 0)
	bb.MaxDistance = dist or 50; bb.LightInfluence = 0; bb.Parent = pai
	local t1 = Instance.new("TextLabel"); t1.Name = "Titulo"; t1.Size = UDim2.fromScale(1, 0.4); t1.BackgroundTransparency = 1; t1.Font = Enum.Font.GothamBold   -- 16/12 lote D: placa maior (celular)
	t1.TextScaled = true; t1.TextColor3 = Color3.fromRGB(238, 232, 210); t1.TextStrokeTransparency = 0.35; t1.Text = titulo; t1.Parent = bb
	local t2 = t1:Clone(); t2.Name = "Linha"; t2.Position = UDim2.fromScale(0, 0.42); t2.Size = UDim2.fromScale(1, 0.58); t2.Font = Enum.Font.GothamMedium; t2.TextWrapped = true
	t2.TextColor3 = Color3.fromRGB(176, 232, 204); t2.Text = linha; t2.Parent = bb
	return bb
end

-- ------------------------------------------------------------------ 14/12 rpg_roblox: portal no oco da arvore do mapa
local function acharCaminho(lista)
	local x = workspace
	for _, n in ipairs(lista or {}) do x = x and x:FindFirstChild(n); if not x then return nil end end
	return x
end
local function portalNaArvoreDoMapa()
	local arv = acharCaminho(RP.arvoreMapa); local oco = arv and arv:FindFirstChild(RP.ocoParte or "", true)
	if not oco or not oco:IsA("BasePart") then return nil end
	local tronco = arv:FindFirstChild(RP.troncoParte or "", true)
	local centro = (tronco and tronco:IsA("BasePart")) and tronco.Position or arv:GetPivot().Position
	local dir = (oco.Position - centro) * Vector3.new(1, 0, 1); dir = dir.Magnitude > 0.1 and dir.Unit or Vector3.xAxis
	local V = RP.veu or {}
	if V.olharGraus then local a = math.rad(V.olharGraus); dir = Vector3.new(math.cos(a), 0, math.sin(a)) end
	local m = Instance.new("Model"); m.Name = "PortalRefugio_Arvore"
	local pv = V.centro or (oco.Position + dir * (V.avanco or 14) + Vector3.new(0, V.subir or 0, 0))
	local veu = parte(m, "Veu", Vector3.new(V.largura or 24, V.altura or 46, 1), CFrame.lookAt(pv, pv + dir), BRILHO, Enum.Material.Neon)
	veu.Transparency = V.transparencia or 0.45; veu.CastShadow = false
	local me = Instance.new("SpecialMesh"); me.MeshType = Enum.MeshType.Sphere; me.Parent = veu
	local luz = Instance.new("PointLight"); luz.Color = BRILHO; luz.Range = 30; luz.Brightness = 1.3; luz.Parent = veu
	local vg = vagalumes(veu, BRILHO, 10); vg.SpreadAngle = Vector2.new(70, 70)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = {m}; rp.RespectCanCollide = true
	local pe
	for d = (RP.peDist or {22})[1], (RP.peDist or {22, 70})[2], 2 do        -- primeiro chao de terreno fora do colisor do tronco
		local o = pv + dir * d
		local r = workspace:Raycast(Vector3.new(o.X, pv.Y + 120, o.Z), Vector3.new(0, -320, 0), rp)
		if r and r.Instance == workspace.Terrain then
			local o2 = pv + dir * (d + (RP.peMargem or 0))
			local r2 = workspace:Raycast(Vector3.new(o2.X, pv.Y + 120, o2.Z), Vector3.new(0, -320, 0), rp)
			pe = (r2 and r2.Instance == workspace.Terrain) and r2.Position or r.Position; break
		end
	end
	pe = pe or (oco.Position + dir * 30)
	local base = parte(m, "Pe", Vector3.new(8, 1, 8), CFrame.lookAt(pe + Vector3.new(0, 1, 0), pe + Vector3.new(0, 1, 0) + dir), Color3.new(), Enum.Material.SmoothPlastic)
	base.Transparency = 1
	-- o oco fica alto e escondido pelas raizes: no pe, uma luz verde-agua e vagalumes subindo para o oco marcam a entrada
	local lp = Instance.new("PointLight"); lp.Color = BRILHO; lp.Range = 24; lp.Brightness = 2.2; lp.Parent = base
	local sobe = vagalumes(base, BRILHO, 14); sobe.Name = "VagalumesSubindo"
	sobe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.15, 0.28), NumberSequenceKeypoint.new(0.85, 0.22), NumberSequenceKeypoint.new(1, 0)})
	sobe.Lifetime = NumberRange.new(5, 9); sobe.Speed = NumberRange.new(2, 4); sobe.SpreadAngle = Vector2.new(25, 25)
	sobe.Acceleration = Vector3.new(0, 0.6, 0); sobe.EmissionDirection = Enum.NormalId.Top
	local pr = Instance.new("ProximityPrompt"); pr.ActionText = "Entrar no Refúgio"; pr.ObjectText = "Árvore Ancestral"; pr.HoldDuration = 0.6
	pr.MaxActivationDistance = 12; pr.RequiresLineOfSight = false; pr.Parent = base
	m.PrimaryPart = base; m.Parent = workspace
	local volta = CFrame.lookAt(pe + dir * 4 + Vector3.new(0, 3, 0), pe + dir * 20 + Vector3.new(0, 3, 0))   -- de costas para a arvore
	return m, pr, volta
end

-- ------------------------------------------------------------------ 14/12 rpg_roblox: clareira com pecas do proprio mapa
local fontes                                                               -- modelos de referencia (clonados; o mapa nao muda)
local function acharFontes()
	if fontes ~= nil then return fontes end
	local fl = workspace:FindFirstChild("Floresta_Blender")
	local bib = SS:FindFirstChild("Biblioteca")
	if not fl or not bib then fontes = false; return false end
	local f = {arvores = {}, mata = {}, chao = {}, flores = {}}
	f.arvoreMae = acharCaminho(RP.arvoreMapa)                             -- 15/12: a mesma Arvore Ancestral do mundo vira a saida
	local quer = {                                                           -- copias do mapa (ja na escala do mapa e com as tags do vento)
		arvores = {"Carvalho_A", "Carvalho_B", "Carvalho_C", "Freixo_A", "Freixo_B", "Freixo_C"},
		mata = {"Arbusto_Largo_A", "Arbusto_Largo_B", "Samambaia_R_A", "Samambaia_R_B", "Capim_Alto_A", "Capim_Alto_B", "Samambaia_B"},
		chao = {"Planta_Larga_A", "Planta_Larga_B", "Samambaia_R_C"},
	}
	local achado = {}
	for _, pasta in ipairs({"Arvores", "Sotobosque", "Margens_Exp"}) do
		local x = fl:FindFirstChild(pasta)
		for _, d in ipairs(x and x:GetChildren() or {}) do
			if d:IsA("Model") then local b = d.Name:gsub("_%d+$", ""); if not achado[b] then achado[b] = d end end
		end
	end
	for grupo, nomes in pairs(quer) do for _, n in ipairs(nomes) do if achado[n] then table.insert(f[grupo], achado[n]) end end end
	local veg = SS:FindFirstChild("Vegetacao")                              -- flores e cogumelos (modelos do mapa, maiores: vao reduzidos)
	for _, n in ipairs({"Flor_Branca_A", "Flor_Amarela_A", "Flor_Roxa_A", "Flor_Vermelha_A", "Cogumelos_C", "Cogumelos_D"}) do
		local x = veg and veg:FindFirstChild(n); if x then table.insert(f.flores, x) end
	end
	for _, n in ipairs({"Pedra_Grande_A", "Pedra_Grande_B", "Pedra_Media_A", "Tronco_Caido_A", "Toco_A", "Raiz_Arco_A", "Ninho_Elevado_B"}) do f[n] = bib:FindFirstChild(n) end
	if #f.arvores == 0 or #f.mata == 0 or not f.Raiz_Arco_A or not f.Ninho_Elevado_B then fontes = false; return false end
	fontes = f
	return f
end
local function colocar(pai, fonte, pos, giro, escala, afundar)             -- clona, gira, escala e assenta a base no chao
	local c = fonte:Clone()
	for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
	if escala and escala ~= 1 then pcall(c.ScaleTo, c, c:GetScale() * escala) end
	c:PivotTo(CFrame.new(pos) * CFrame.Angles(0, giro or 0, 0))
	local cf, tam = c:GetBoundingBox()
	local Bi = tam.Y < 14 and biomas(); local pouso = Bi and Bi.pousoNoMapa and Bi.pousoNoMapa(fonte)      -- 26/12: samambaia e arbusto tortos boiavam (a caixa desce mais que a planta): usa a altura do pe que ela tem no mapa
	c:PivotTo(c:GetPivot() + Vector3.new(0, pouso and pos.Y + pouso * c:GetScale() / fonte:GetScale() - c:GetPivot().Position.Y or pos.Y - (cf.Position.Y - tam.Y / 2) - (afundar or 0), 0))
	c.Parent = pai
	return c
end
-- 14/12 lote "Refugio da Floresta r160" (decisoes do usuario): maior (raio 160), campo aberto no meio, arvores em grupos nas
-- bordas e na margem, rio de agua de verdade (rasos para beber e cruzar, um trecho fundo), passagens fechadas na borda para as
-- regioes futuras. Pecas clonadas do proprio mapa (tags do vento vem junto). Tudo em coordenadas da base (-Z = lado da saida).
function M.construirComMapa(uid, slot, base)
	local f = acharFontes(); if not f then return nil end
	local pasta = workspace:FindFirstChild("Refugios") or Instance.new("Folder"); pasta.Name = "Refugios"; pasta.Parent = workspace
	local m = Instance.new("Model"); m.Name = "Refugio_" .. uid
	local R = RP.raio; local RI = RP.rio
	local T = workspace.Terrain
	local rnd = Random.new(uid % 100000 + 11)
	local function L(x, z, y) return (base * CFrame.new(x, y or 0, z)).Position end
	local function zRio(x) return RI.desvio + RI.amplitude * math.sin(x / RI.onda + RI.fase) end
	local function noRio(x, z, folga) return math.abs(z - zRio(x)) < (RI.fundoMeia + (folga or 0)) end
	-- chao: grama igual a da floresta, terra embaixo; barranco baixo atras da parede (sem calombos no campo)
	-- celular: o capim do terreno pesa por area; sob a mata da borda fica chao de mata (sem capim), o campo segue com grama
	T:FillCylinder(base * CFrame.new(0, -5, 0), 10, R + 30, Enum.Material.Ground)
	T:FillCylinder(base * CFrame.new(0, -14, 0), 8, R + 26, Enum.Material.Ground)
	T:FillCylinder(base * CFrame.new(0, -5, 0), 10, R - 14, Enum.Material.Grass)
	for i = 1, 30 do                                                        -- barranco suave na borda (sob a mata)
		local a = i / 30 * math.pi * 2
		T:FillBall(L(math.sin(a) * (R + 20), -math.cos(a) * (R + 20), -13), rnd:NextNumber(16, 18), Enum.Material.Ground)
	end
	-- rio: cava uma calha (bola de ar) a cada 3 studs e enche de agua ate 1,5 abaixo do chao (agua so em blocos de 4)
	local yAgua = base.Position.Y - 1.5
	local margens = {}
	for x = -(R + 16), R + 16, 3 do
		local fundo = x >= RI.fundoX[1] and x <= RI.fundoX[2]
		local h, d = fundo and RI.fundoMeia or RI.rasoMeia, fundo and RI.fundoFundo or RI.rasoFundo
		local r = (h * h + d * d) / (2 * d)
		local c = L(x, zRio(x), -d + r)
		T:FillBall(c, r, Enum.Material.Air)
		local w = h + RI.beira                                                  -- beira de terra (o capim alto da grama escondia o rio)
		T:ReplaceMaterial(Region3.new(Vector3.new(c.X - 2, yAgua - 8, c.Z - w), Vector3.new(c.X + 2, yAgua + 6, c.Z + w)):ExpandToGrid(4), 4, Enum.Material.Grass, Enum.Material.Mud)
		if not fundo and math.abs(x) < R - 25 and (x // 3) % 8 == 0 then              -- margens para beber (dos dois lados, nos rasos)
			for _, lado in ipairs({-1, 1}) do table.insert(margens, L(x, zRio(x) + lado * (h + 5))) end
		end
		if (x // 3) % 12 == 0 then task.wait() end
	end
	do                                                                      -- agua: todo voxel de ar da calha (abaixo de yAgua) vira agua cheia
		local b = base.Position
		local reg = Region3.new(Vector3.new(b.X - R - 34, yAgua - 12, b.Z + RI.desvio - RI.amplitude - RI.fundoMeia - 16),
			Vector3.new(b.X + R + 34, yAgua, b.Z + RI.desvio + RI.amplitude + RI.fundoMeia + 16)):ExpandToGrid(4)
		local mats, occ = T:ReadVoxels(reg, 4)
		local sx, sy, sz = mats.Size.X, mats.Size.Y, mats.Size.Z
		local x0, z0 = reg.CFrame.Position.X - reg.Size.X / 2, reg.CFrame.Position.Z - reg.Size.Z / 2
		for ix = 1, sx do for iz = 1, sz do
			if Vector2.new(x0 + (ix - 0.5) * 4 - b.X, z0 + (iz - 0.5) * 4 - b.Z).Magnitude <= R + 22 then   -- so dentro do chao da clareira
				for iy = 1, sy do
					if mats[ix][iy][iz] == Enum.Material.Air or occ[ix][iy][iz] < 0.5 then mats[ix][iy][iz] = Enum.Material.Water; occ[ix][iy][iz] = 1 end
				end
			end
		end end
		T:WriteVoxels(reg, 4, mats, occ)
	end
	local fechos = {}
	do                                                                      -- 26/12: passagem de regiao que ainda nao nasceu: a terra acaba numa beira irregular, dali em diante nevoa
		local Bi = biomas()
		for i = 1, RP.passagens or 0 do
			local fe = Instance.new("Folder"); fe.Name = "Fecho_" .. i; fe.Parent = m; fechos[i] = fe; local tem = false
			for id, Rg in pairs(RP.regioes or {}) do if Rg.passagem == i and M.aberta(uid, id) and formada(uid, id) then tem = true end end
			if Bi and not tem then Bi.beira(base, i, fe) end
		end
	end
	local function chao(p)                                                  -- altura do terreno no ponto (sem agua)
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = {T}; rp.IgnoreWater = true
		local h = workspace:Raycast(p + Vector3.new(0, 40, 0), Vector3.new(0, -80, 0), rp)
		return h and Vector3.new(p.X, h.Position.Y, p.Z) or p
	end
	-- 15/12 (conferencia dos 10 agentes): assentar pela altura do centro deixava a peca flutuando no lado baixo do barranco
	-- e da beira do rio; agora desce ate o chao mais baixo sob o contorno (limite de 25% da altura)
	local function por(fonte, x, z, escala, afundar, giro, contorno)
		local g0 = chao(L(x, z))
		local c = colocar(m, fonte, g0, giro or rnd:NextNumber(0, 6.28), escala, afundar)
		local cf, tam = c:GetBoundingBox(); local r = math.min(tam.X, tam.Z) * (contorno or 0.3)
		local menor = g0.Y
		for k = 1, 8 do
			local a = k * math.pi / 4
			menor = math.min(menor, chao(Vector3.new(cf.Position.X + math.cos(a) * r, g0.Y, cf.Position.Z + math.sin(a) * r)).Y)
		end
		local desce = math.min(g0.Y - menor, tam.Y * 0.25)
		if desce > 0.05 then c:PivotTo(c:GetPivot() - Vector3.new(0, desce, 0)) end
		return c
	end
	local arvoresPostas, pedrasPostas = {}, {}
	local function arvore(x, z, esc)                                       -- sem tronco dentro de tronco (distancia minima)
		for _, q in ipairs(arvoresPostas) do if (Vector2.new(x, z) - q).Magnitude < (RP.arvoreDistMin or 17) then return nil end end
		table.insert(arvoresPostas, Vector2.new(x, z))
		return por(f.arvores[rnd:NextInteger(1, #f.arvores)], x, z, esc, 1.5, nil, 0.12)
	end
	local function pedra(fonte, x, z, esc, afundar)
		if RP.semPedras and fonte.Name:find("^Pedra") then return nil end   -- 15/12 (pedido do usuario): o Refugio fica sem pedras
		local c = por(fonte, x, z, esc, afundar, nil, 0.4)
		local cf, tam = c:GetBoundingBox()
		c:PivotTo(c:GetPivot() - Vector3.new(0, tam.Y * (RP.pedraAfundar or 0.15), 0))   -- o fundo e arredondado: sem isso a pedra parece solta
		table.insert(pedrasPostas, {Vector2.new(cf.Position.X, cf.Position.Z), math.max(tam.X, tam.Z) * 0.45 + 1})
		return c
	end
	-- lugares fixos: saida (borda -Z), ninho perto do rio, passagens fechadas (regioes futuras)
	local saidaZ = -(R - 30)
	local ninhoX, ninhoZ = -28, zRio(-28) - 26
	local passagens = {}
	for i = 1, RP.passagens or 0 do                                         -- E, S e O (a saida fica ao N)
		local a = math.pi / 2 + (i - 1) * math.pi / 2
		table.insert(passagens, {x = math.sin(a) * (R - 6), z = -math.cos(a) * (R - 6), a = a})
	end
	-- 15/12 (pedido do usuario): a saida e a mesma Arvore Ancestral do mundo, menor, com o oco virado para o centro
	local mae, maeVeu, maePe, maeX, maeZ, maeRaio
	if f.arvoreMae then
		local A = RP.arvoreRefugio or {}
		mae = f.arvoreMae:Clone(); mae.Name = "ArvoreAncestral_Saida"
		for _, d in ipairs(mae:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
		pcall(mae.ScaleTo, mae, mae:GetScale() * (A.escala or 0.3))
		if RP.semPedras then for _, d in ipairs(mae:GetDescendants()) do if d.Name:find("^Pedras") then d:Destroy() end end end   -- sem as pedras do pe da arvore
		local tr = mae:FindFirstChild(RP.troncoParte or "", true); local oco = mae:FindFirstChild(RP.ocoParte or "", true)
		if tr and oco then
			local v = (oco.Position - tr.Position) * Vector3.new(1, 0, 1)
			local pe = chao(L(0, saidaZ)); local centro = L(0, 0)
			local d = ((centro - pe) * Vector3.new(1, 0, 1)).Unit
			local afast = v.Magnitude + math.max(oco.Size.X, oco.Size.Z) / 2 + (A.peFolga or 3)
			local alvo = pe - d * afast
			maeX, maeZ = 0, saidaZ - afast; maeRaio = A.raioLivre or 72
			-- so tira o barranco colado ao tronco (o resto do barranco fica e esconde o vazio atras da arvore)
			local cAlvo = CFrame.new(alvo.X, base.Position.Y, alvo.Z) * (base - base.Position)
			T:FillCylinder(cAlvo * CFrame.new(0, 16, 0), 28, A.raioTronco or 34, Enum.Material.Air)
			T:FillCylinder(cAlvo * CFrame.new(0, -5, 0), 10, maeRaio + 8, Enum.Material.Ground)   -- chao sob as raizes de tras (sem ele, pontas sobre o vazio)
			local g1, g2 = L(-(maeRaio + 8), -(R - 14)), L(maeRaio + 8, maeZ + maeRaio + 8)   -- o campo volta a ter grama ate R-14
			T:ReplaceMaterial(Region3.new(Vector3.new(math.min(g1.X, g2.X), base.Position.Y - 8, math.min(g1.Z, g2.Z)), Vector3.new(math.max(g1.X, g2.X), base.Position.Y + 4, math.max(g1.Z, g2.Z))):ExpandToGrid(4), 4, Enum.Material.Ground, Enum.Material.Grass)
			local trP = tr.Position * Vector3.new(1, 0, 1)
			local agora = CFrame.lookAt(trP, trP + v.Unit)
			local quer = CFrame.lookAt(Vector3.new(alvo.X, 0, alvo.Z), Vector3.new(alvo.X, 0, alvo.Z) + d)
			local pv = mae:GetPivot()
			local novo = quer * agora:Inverse() * pv
			mae:PivotTo(novo + Vector3.new(0, base.Position.Y - novo.Position.Y - (A.afundar or 0.4), 0))
			mae.Parent = m
			-- veu no oco (como no mundo) e o botao no pe, de frente para o centro
			local op = oco.Position + d * (math.max(oco.Size.X, oco.Size.Z) * 0.35)
			maeVeu = parte(m, "VeuSaida", Vector3.new(oco.Size.X * 0.75, oco.Size.Y * 0.7, 0.6), CFrame.lookAt(op, op + d), BRILHO, Enum.Material.Neon)
			maeVeu.Transparency = 0.5; maeVeu.CastShadow = false
			local mv = Instance.new("SpecialMesh"); mv.MeshType = Enum.MeshType.Sphere; mv.Parent = maeVeu
			local lz = Instance.new("PointLight"); lz.Color = BRILHO; lz.Range = 22; lz.Brightness = 1.2; lz.Parent = maeVeu
			vagalumes(maeVeu, BRILHO, 6)
			maePe = parte(m, "PeSaida", Vector3.new(8, 1, 8), CFrame.lookAt(pe + Vector3.new(0, 1, 0), pe + Vector3.new(0, 1, 0) + d), Color3.new(), Enum.Material.SmoothPlastic)
			maePe.Transparency = 1; maePe.CanCollide = false
			local lp = Instance.new("PointLight"); lp.Color = BRILHO; lp.Range = 20; lp.Brightness = 2; lp.Parent = maePe
			local sobe = vagalumes(maePe, BRILHO, 10); sobe.Name = "VagalumesSubindo"
			sobe.Lifetime = NumberRange.new(4, 7); sobe.Speed = NumberRange.new(2, 4); sobe.SpreadAngle = Vector2.new(25, 25)
			sobe.Acceleration = Vector3.new(0, 0.6, 0); sobe.EmissionDirection = Enum.NormalId.Top
		else
			mae:Destroy(); mae = nil
		end
	end
	local function livre(x, z, raio)                                        -- longe do rio, da saida, do ninho e das passagens
		if noRio(x, z, 6) then return false end
		if mae then
			if (Vector2.new(x, z) - Vector2.new(maeX, maeZ)).Magnitude < raio + maeRaio + 6 then return false end
		elseif math.abs(x) < raio + 22 and math.abs(z - saidaZ) < raio + 30 then return false end
		if (Vector2.new(x, z) - Vector2.new(ninhoX, ninhoZ)).Magnitude < raio + 18 then return false end
		for _, p in ipairs(passagens) do if (Vector2.new(x, z) - Vector2.new(p.x, p.z)).Magnitude < raio + 30 then return false end end
		return true
	end
	-- arvores em grupos (3 a 4) na borda, sub-bosque junto; um anel de fundo atras da parede
	local grupos = 0
	for i = 1, 40 do
		if grupos >= 8 then break end
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(R - 26, R - 10)
		local cx, cz = math.sin(a) * r, -math.cos(a) * r
		if livre(cx, cz, 12) then
			grupos += 1
			for _ = 1, 3 do
				local x, z = cx + rnd:NextNumber(-11, 11), cz + rnd:NextNumber(-11, 11)
				if not noRio(x, z, 4) then arvore(x, z, rnd:NextNumber(0.85, 1.15)) end
			end
			for _ = 1, 4 do
				local x, z = cx + rnd:NextNumber(-16, 16), cz + rnd:NextNumber(-16, 16)
				if not noRio(x, z, 2) then por(f.mata[rnd:NextInteger(1, #f.mata)], x, z, rnd:NextNumber(0.8, 1.2), 0.3) end
			end
		end
		if i % 8 == 0 then task.wait() end
	end
	for i = 1, 10 do                                                        -- fundo: mata atras da parede (nao entra no campo)
		local a = (i + rnd:NextNumber(-0.3, 0.3)) / 10 * math.pi * 2; local r = R + rnd:NextNumber(8, 22)
		local x, z = math.sin(a) * r, -math.cos(a) * r
		local perto = false; for _, p in ipairs(passagens) do if (Vector2.new(x, z) - Vector2.new(p.x, p.z)).Magnitude < 66 then perto = true end end   -- 26/12: 66 = nada plantado na beira recortada
		if mae and (Vector2.new(x, z) - Vector2.new(maeX, maeZ)).Magnitude < maeRaio + 34 then perto = true end   -- a copa da Arvore Ancestral ocupa este lado
		if not perto and not noRio(x, z, 4) then arvore(x, z, rnd:NextNumber(0.95, 1.2)) end
	end
	-- margem do rio: dois bosquetes e capim/samambaia na beira
	for _, bx in ipairs({-95, 105}) do
		for k = 1, 2 do local x = bx + k * 9; arvore(x, zRio(x) + (k == 1 and -1 or 1) * (RI.fundoMeia + 9), rnd:NextNumber(0.85, 1)) end
	end
	for _ = 1, 22 do
		local x = rnd:NextNumber(-R + 20, R - 20); local lado = rnd:NextNumber() < 0.5 and -1 or 1
		local z = zRio(x) + lado * rnd:NextNumber(RI.fundoMeia + 2, RI.fundoMeia + 7)
		if (Vector2.new(x, z) - Vector2.new(ninhoX, ninhoZ)).Magnitude > 16 then por(f.mata[rnd:NextInteger(1, #f.mata)], x, z, rnd:NextNumber(0.6, 0.95), 0.4) end
	end
	task.wait()
	-- campo: folhagem baixa e flores espalhadas (sem bloquear o caminho)
	for _ = 1, 18 do
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(20, R - 30); local x, z = math.sin(a) * r, -math.cos(a) * r
		if #f.chao > 0 and livre(x, z, 0) then por(f.chao[rnd:NextInteger(1, #f.chao)], x, z, rnd:NextNumber(0.7, 1), 0.2) end
	end
	for _ = 1, 44 do
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(8, R - 20); local x, z = math.sin(a) * r, -math.cos(a) * r
		if #f.flores > 0 and not noRio(x, z, 3) and (Vector2.new(x, z) - Vector2.new(ninhoX, ninhoZ)).Magnitude > 14 then por(f.flores[rnd:NextInteger(1, #f.flores)], x, z, rnd:NextNumber(0.3, 0.45), 0.1) end
	end
	-- pedras naturais (beira do rio e borda), tronco caido e toco
	-- (15/12) as da beira ficam fora da calha e da lama: meia largura + beira + metade da pedra
	local pedras = {{f.Pedra_Media_A, 0.7, -60, zRio(-60) + RI.rasoMeia + RI.beira + 7}, {f.Pedra_Grande_A, 0.5, 40, zRio(40) - RI.fundoMeia - RI.beira - 9},
		{f.Pedra_Media_A, 0.55, 75, zRio(75) + RI.fundoMeia + RI.beira + 5}, {f.Pedra_Grande_B, 0.45, -125, -40}, {f.Pedra_Grande_A, 0.5, 120, -70},
		{f.Tronco_Caido_A, 0.6, 60, -90}, {f.Toco_A, 0.5, -70, -95}, {f.Pedra_Media_A, 0.6, -34, 114}}
	for _, p in ipairs(pedras) do if p[1] then pedra(p[1], p[3], p[4], p[2], 1) end end
	-- passagens: o lugar fica marcado para a regiao; sem mata nem pedra fechando (26/12): quem fecha e a beira da terra e a parede invisivel
	for i, p in ipairs(passagens) do
		local mk = parte(m, "Passagem_Regiao" .. i, Vector3.new(30, 1, 6), base * CFrame.Angles(0, -p.a, 0) * CFrame.new(0, 0.5, -(R - 6)), Color3.new(), Enum.Material.SmoothPlastic)
		mk.Transparency = 1; mk:SetAttribute("RegiaoFutura", i)
		for id, Rg in pairs(RP.regioes or {}) do if Rg.passagem == i then mk:SetAttribute("Regiao", id); placa(mk, Rg.nome, "", 70) end end   -- 15/12 lote 2
	end
	for _, c in ipairs(m:GetChildren()) do                                  -- nenhuma planta pequena dentro de pedra
		if c:IsA("Model") and (c.Name:find("^Arbusto") or c.Name:find("^Samambaia") or c.Name:find("^Capim") or c.Name:find("^Planta") or c.Name:find("^Flor") or c.Name:find("^Cogumelo")) then
			local pv = c:GetPivot().Position; local q2 = Vector2.new(pv.X, pv.Z)
			for _, pd in ipairs(pedrasPostas) do if (q2 - pd[1]).Magnitude < pd[2] then c:Destroy(); break end end
		end
	end
	local nParede = 48
	for i = 1, nParede do                                                   -- parede invisivel na borda
		local a = i / nParede * math.pi * 2
		local w = parte(m, "Limite", Vector3.new(2 * math.pi * R / nParede + 2, 60, 2), base * CFrame.Angles(0, a, 0) * CFrame.new(0, 26, -(R - 1)), Color3.new(), Enum.Material.SmoothPlastic, true)
		w.Transparency = 1
	end
	local centro = parte(m, "Centro", Vector3.new(1, 1, 1), base * CFrame.new(0, 5, 0), Color3.new(), Enum.Material.SmoothPlastic); centro.Transparency = 1
	vagalumes(centro, Color3.fromRGB(255, 226, 150), 5).SpreadAngle = Vector2.new(180, 180)
	-- saida: a Arvore Ancestral (15/12); sem ela, o arco de raizes com veu de luz, virado para o centro
	local saidaCF = CFrame.new(chao(L(0, saidaZ))) * (base - base.Position) * CFrame.Angles(0, math.pi, 0)
	local alvoPr
	if mae then
		alvoPr = maePe
	else
		local arco = colocar(m, f.Raiz_Arco_A, saidaCF.Position, math.atan2(-saidaCF.LookVector.X, -saidaCF.LookVector.Z) + math.pi / 2, 0.7, 1)
		local _, tamA = arco:GetBoundingBox()
		local veu = parte(m, "VeuSaida", Vector3.new(tamA.X * 0.45, tamA.Y * 0.85, 0.6), saidaCF * CFrame.new(0, tamA.Y * 0.42, 0), BRILHO, Enum.Material.Neon)
		veu.Transparency = 0.5; veu.CastShadow = false
		local mv = Instance.new("SpecialMesh"); mv.MeshType = Enum.MeshType.Sphere; mv.Parent = veu
		local lz = Instance.new("PointLight"); lz.Color = BRILHO; lz.Range = 18; lz.Brightness = 1.1; lz.Parent = veu
		vagalumes(veu, BRILHO, 6)
		alvoPr = veu
	end
	local prSaida = Instance.new("ProximityPrompt"); prSaida.ActionText = "Voltar à floresta"; prSaida.ObjectText = "Árvore Ancestral"; prSaida.HoldDuration = 0.6
	prSaida.MaxActivationDistance = 12; prSaida.RequiresLineOfSight = false; prSaida.Parent = alvoPr
	prSaida.Triggered:Connect(function(plr) if plr.UserId == uid then M.sair(plr, "arvore de saida") end end)
	-- ninho (vazio no comeco) perto do rio: o ovo e colocado aqui
	local ninhoCF = CFrame.new(chao(L(ninhoX, ninhoZ))) * (base - base.Position)
	do                                                                      -- terra batida sem mudar a altura: a grama alta nao esconde o ninho
		local np = ninhoCF.Position
		T:ReplaceMaterial(Region3.new(np - Vector3.new(10, 6, 10), np + Vector3.new(10, 2, 10)):ExpandToGrid(4), 4, Enum.Material.Grass, Enum.Material.Ground)
	end
	-- 26/12: ninho novo de galhos trancados, com o meio livre (o ovo assenta na palha, sem galho atravessando)
	local BiN = biomas(); local ninho, assento = BiN.Ninhos.folhas(m, ninhoCF.Position); local pn = ninho.PrimaryPart
	local spawn = saidaCF * CFrame.new(0, 3, mae and -(RP.arvoreRefugio and RP.arvoreRefugio.spawnDist or 34) or -22)
	m.PrimaryPart = centro; m.Parent = pasta
	local a = {modelo = m, slot = slot, base = base, spawn = spawn, terreno = true, centro = base.Position, raioCampo = R - 34, margens = margens,
		ninhoPe = assento, ovoCF = CFrame.new(assento + Vector3.new(0, 1.2, 0)) * (base - base.Position), loboCF = CFrame.new(chao(L(22, saidaZ + 55))) * (base - base.Position)}
	M.promptNinho(a, pn, uid)
	a.uid = uid
	-- 15/12 lote 2: Floresta trancada = cerca de arvores, mato e parede invisivel em volta da clareira da arvore e do ninho
	if RP.clareira and RP.regioes and RP.regioes.floresta and not (M.aberta(uid, "floresta") and formada(uid, "floresta")) then
		local KC = RP.clareira
		local cerca = Instance.new("Folder"); cerca.Name = "CercaClareira"; cerca.Parent = m
		local p1, p2 = Vector2.new(KC.de[1], KC.de[2]), Vector2.new(KC.ate[1], KC.ate[2])
		local u = (p2 - p1).Unit; local len = (p2 - p1).Magnitude; local nr = Vector2.new(-u.Y, u.X); local r = KC.raio; local ps = KC.passo or 12
		local an = math.atan2(nr.Y, nr.X); local pts = {}
		local function lado(o, d, s) local n = math.max(1, math.floor(len / ps)) for k = 0, n - 1 do table.insert(pts, o + d * (len * k / n) + s) end end
		local function arco(c, a0) local n = math.max(2, math.floor(math.pi * r / ps)) for k = 0, n - 1 do local q = a0 - math.pi * k / n; table.insert(pts, c + Vector2.new(math.cos(q), math.sin(q)) * r) end end
		lado(p1, u, nr * r); arco(p2, an); lado(p2, -u, -nr * r); arco(p1, an - math.pi)
		local tronco = maeX and Vector2.new(maeX, maeZ)
		for k, q in ipairs(pts) do
			local q2 = pts[k % #pts + 1]
			local a3, b3 = L(q.X, q.Y), L(q2.X, q2.Y); local meio = (a3 + b3) / 2; local comp = (b3 - a3).Magnitude
			local w = parte(cerca, "LimiteClareira", Vector3.new(comp + 2, 60, 2), CFrame.lookAt(meio, meio + (b3 - a3).Unit) * CFrame.Angles(0, math.pi / 2, 0) + Vector3.new(0, chao(meio).Y - meio.Y + 26, 0), Color3.new(), Enum.Material.SmoothPlastic, true)
			w.Transparency = 1
		end
		-- 26/12: em vez da cerca de arvores, a Floresta trancada ainda nao existe: so a ilha da Arvore Ancestral com a clareira, cercada de nevoa. O terreno e
		-- as plantas ficam guardados e nascem em volta quando o dono cumpre as missoes
		if BiN then a.guarda = BiN.trancarFloresta(base, m, cerca, {p1 = p1, p2 = p2, raio = r, mae = maeX and {x = maeX, z = maeZ, r = maeRaio + 4} or nil}, {[ninho] = true, [mae or ninho] = true}) end
		local mc = (p1 + p2) / 2; a.campoCentro = L(mc.X, mc.Y); a.campoRaio = r - 4   -- o lobo que nascer aqui vive so na clareira
		log(string.format("Floresta trancada: ilha da clareira, %d plantas guardadas", a.guarda and #a.guarda.lista or 0))
	end
	if RP.armaduras and RP.bancada then M.construirBancada(a, m, chao(L(RP.bancada.x, RP.bancada.z)), spawn.Position) end   -- 15/12 lote 3 r2
	if RP.armaduras and RP.bancada then M.construirExpositor(a, m, chao(L(RP.bancada.x - 12, RP.bancada.z + 10)), spawn.Position) end   -- 15/12 armaduras: expositor no aberto da clareira
	if RP.quadro then M.construirQuadro(a, m, chao(L(RP.quadro.x, RP.quadro.z)), spawn.Position) end
	if RP.pelagens and K.conquista then                                     -- 18/12 lote "Conquistar as skins do lobo"
		local ok, e = pcall(K.conquista.construir, a, m, chao, L, L(4, -60)); if not ok then log("lugar das pelagens: " .. tostring(e)) end
	end
	areas[uid] = a
	a.rio = {z = zRio, rasoMeia = RI.rasoMeia, rasoFundo = RI.rasoFundo}
	local Bi = biomas(); if Bi then for id in pairs(RP.regioes or {}) do if id ~= "floresta" and M.aberta(uid, id) and formada(uid, id) then task.spawn(Bi.construir, a, id) end end end
	M.atualizarPlacas(uid)
	log(string.format("area do %d criada (r%d, rio, %d grupos de arvores, %d margens; vaga %d, %d pecas)", uid, R, grupos, #margens, slot, #m:GetDescendants()))
	return a
end

function M.iniciar(ctx)
	C = ctx; K = ctx.K; RP = ctx.CFG.RefugioPortal
	RE = Rep:FindFirstChild("LoboRefugio") or Instance.new("RemoteEvent"); RE.Name = "LoboRefugio"; RE.Parent = Rep
	RE.OnServerEvent:Connect(function(plr, acao)
		if acao == "pedra" then M.usarPedra(plr) end
	end)
	-- arvore-portal da Floresta: na parte "PortalRefugio" (marcador) ou, sem ela, perto do SpawnLocation
	task.spawn(function()
		local mp, prM, voltaM = portalNaArvoreDoMapa()
		if mp then
			prM.Triggered:Connect(function(plr)
				local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				if not hrp or (hrp.Position - prM.Parent.Position).Magnitude > 18 then return recusar(plr, "longe da arvore") end
				M.entrar(plr, voltaM, "arvore ancestral")
			end)
			K.arvorePortal = mp
			log(string.format("portal no oco da arvore do mapa (pe em %.0f, %.0f, %.0f)", prM.Parent.Position.X, prM.Parent.Position.Y, prM.Parent.Position.Z))
			return
		end
		local cf
		for _, d in ipairs(workspace:GetDescendants()) do
			if d.Name == RP.marcador and d:IsA("BasePart") then d.Transparency = 1; d.CanCollide = false; d.CanQuery = false; cf = d.CFrame * CFrame.new(0, -d.Size.Y / 2, 0); break end
		end
		if not cf then
			local sp = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
			if sp then
				local p = sp.Position + RP.semMarcador
				local r = workspace:Raycast(p + Vector3.new(0, 40, 0), Vector3.new(0, -120, 0))
				local y = r and r.Position.Y or sp.Position.Y
				cf = CFrame.lookAt(Vector3.new(p.X, y, p.Z), Vector3.new(sp.Position.X, y, sp.Position.Z))
			end
		end
		if not cf then log("sem marcador PortalRefugio nem SpawnLocation: sem arvore-portal"); return end
		local _, pr = arvorePortal(workspace, cf, "ArvorePortal_Refugio", "Entrar no Refúgio")
		local volta = cf * CFrame.new(0, 3, -12)                                  -- sai na frente do oco, de costas para a arvore (a frente e -Z)
		pr.Triggered:Connect(function(plr)
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (hrp.Position - pr.Parent.Position).Magnitude > 16 then return recusar(plr, "longe da arvore") end
			M.entrar(plr, volta, "arvore-portal")
		end)
		K.arvorePortal = pr.Parent.Parent
		log(string.format("arvore-portal em %.0f, %.0f, %.0f", cf.X, cf.Y, cf.Z))
	end)
	M.iniciarMissoes()                                                      -- 15/12 lote 3
	local function vestirAoNascer(plr)                                      -- 16/12 lote A: renasceu com a armadura que estava vestida
		plr.CharacterAdded:Connect(function(ch)
			if ch:WaitForChild("UpperTorso", 10) and ch:WaitForChild("Head", 10) then local reg = dados[plr.UserId]; if reg and reg.carregado and reg.d.vestida then M.aplicarVestida(plr) end end
		end)
	end
	Players.PlayerAdded:Connect(vestirAoNascer)
	for _, plr in ipairs(Players:GetPlayers()) do vestirAoNascer(plr) end
	Players.PlayerAdded:Connect(function(plr)
		task.spawn(carregar, plr)
		plr.CharacterAdded:Connect(function()                               -- morreu/renasceu: nao esta mais no Refugio
			if dentro[plr.UserId] then M.sair(plr, "morreu") end
		end)
	end)
	for _, plr in ipairs(Players:GetPlayers()) do
		task.spawn(carregar, plr)
		plr.CharacterAdded:Connect(function() if dentro[plr.UserId] then M.sair(plr, "morreu") end end)
	end
	Players.PlayerRemoving:Connect(saiu)
	game:BindToClose(function()                                            -- servidor fechando: salva todos (em paralelo)
		local n = 0
		for uid, reg in pairs(dados) do if reg.carregado then n += 1; task.spawn(function() salvar(uid, "servidor fechando", reg); n -= 1 end) end end
		for uid, reg in pairs(pendentes) do n += 1; task.spawn(function() if salvar(uid, "servidor fechando (pendente)", reg) then pendentes[uid] = nil end; n -= 1 end) end
		local t0 = os.clock(); while n > 0 and os.clock() - t0 < 20 do task.wait(0.2) end
	end)
	task.spawn(function()                                                  -- relogio: chocar, contagem, intrusos, salvar pendentes
		local ciclo = 0
		while true do
			task.wait(1); ciclo += 1
			if ciclo % 30 == 0 then
				for uid, reg in pairs(pendentes) do
					if not reg.gravando then task.spawn(function() if salvar(uid, "pendente (saiu)", reg) and pendentes[uid] == reg then pendentes[uid] = nil end end) end
				end
			end
			for uid, reg in pairs(dados) do
				if reg.carregado and reg.d.ovo and reg.d.ovo.fim and not reg.nascendo and agora() >= reg.d.ovo.fim then
					local plr = Players:GetPlayerByUserId(uid)
					if plr then task.spawn(nascer, plr, reg) end
				end
				if areas[uid] then M.atualizarOvo(uid) end
				if ciclo % 30 == 0 and reg.sujo then task.spawn(salvar, uid, "pendente") end
				if ciclo % 60 == 0 and reg.pronto and not reg.carregado then        -- leitura falhou: tenta de novo a cada minuto
					local plr = Players:GetPlayerByUserId(uid); if plr then log(plr.Name .. ": tenta ler os dados de novo"); task.spawn(carregar, plr, true) end
				end
				local L = C.loboDe(uid)
				if L and L.exibidoRefugio and L.estado ~= "Refugio" then L.exibidoRefugio = nil end   -- chamado pela mochila la dentro
			end
			for uid, a in pairs(areas) do                                   -- so o dono fica na clareira
				for _, pl in ipairs(Players:GetPlayers()) do
					local h = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
					if h and pl.UserId ~= uid and (h.Position - a.base.Position).Magnitude < RP.raio + 160 then      -- 26/12: conta tambem as regioes abertas
						log(pl.Name .. " estava no refugio de " .. uid .. ": volta ao inicio"); pl:LoadCharacter()
					end
				end
			end
		end
	end)
end
M.pendentes = pendentes; M.dados = dados; M.dentro = dentro; M.areas = areas; M.salvar = salvar; M.carregar = carregar; M.pedraAte = pedraAte; M.saiu = saiu
return M
