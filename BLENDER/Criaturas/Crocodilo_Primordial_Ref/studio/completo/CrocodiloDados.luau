-- CrocodiloDados (ModuleScript em ServerStorage) - 20/12/2026 lote "Gravacao e acertos do Crocodilo" (lista aprovada pelo usuario) [PROVISORIO]
-- PONTO UNICO dos dados do crocodilo do jogador, agora gravados de verdade (DataStore), no mesmo molde do Refugio do Lobo:
-- le com 4 tentativas, grava com UpdateAsync e, se outro servidor gravou no meio, JUNTA as duas copias em vez de escolher uma.
--   carregar(uid) -> ok, tabela|nil     ok = false: a leitura FALHOU (o crocodilo nao nasce e nada e gravado por cima)
--   salvar(uid, tabela) -> ok, mesclou  a propria tabela recebe de volta o que veio do outro servidor
-- NO STUDIO usa sempre a gaveta de TESTE (nome + "_TESTE"): nunca toca os dados dos jogadores. Sem "Studio access to API Services"
-- ligado no jogo, usa so memoria (mesmo caminho de codigo) e avisa.
-- Para guardar junto do Refugio no jogo, troque so carregar/salvar (M.juntar serve para as duas copias).
-- RETORNO: studio/versao_antes_gravacao_2012/CrocodiloDados.luau (so memoria).
local DSS = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local M = {}
M.nome = "CrocodiloPrimordial_v1"
M.falhar, M.atraso, M.perder = 0, 0, 0        -- TESTE (so Studio): falham N chamadas / a proxima espera N s / grava mas a resposta se perde N vezes
M.memoria = nil
local ESTA = HttpService:GenerateGUID(false):sub(1, 8)        -- este servidor
local conta = 0
local store
local base = {}                                               -- [uid] = copia do que foi lido ou gravado por ultimo (o comum entre os servidores)
local tentou = {}                                             -- [uid] = {[marca] = copia enviada}: reconhece a propria gravacao cuja resposta se perdeu
local gravando = {}
local function log(f, ...) print("[CrocodiloDados] " .. string.format(f, ...)) end
local function copia(t) if type(t) ~= "table" then return t end; local r = {}; for k, v in pairs(t) do r[k] = copia(v) end; return r end
M.copia = copia

local function lojaMemoria()
	M.memoria = M.memoria or {}; local mem = M.memoria
	return {
		GetAsync = function(_, k) return copia(mem[k]) end,
		UpdateAsync = function(_, k, fn) local n = fn(copia(mem[k])); if n ~= nil then mem[k] = copia(n) end; return copia(n) end,
	}
end
function M.usarMemoria(mem) if RunService:IsStudio() then M.memoria = mem; store = lojaMemoria() end end   -- (teste) dois "servidores" com o mesmo armazem
function M.gaveta() return M.nome .. (RunService:IsStudio() and "_TESTE" or "") end
function M.ondeGrava() return M.memoria and "memoria" or M.gaveta() end
local function chamar(fn, grava)
	local teste = RunService:IsStudio()
	if teste and M.atraso > 0 then local a = M.atraso; M.atraso = 0; task.wait(a) end
	if teste and M.falhar > 0 then M.falhar -= 1; return false, "falha simulada" end
	local ok, r = pcall(function() store = store or DSS:GetDataStore(M.gaveta()); return fn() end)
	if not ok and teste and not M.memoria then
		local t = tostring(r)
		if t:find("API") or t:find("publish") then warn("[CrocodiloDados] Studio sem acesso a gravacao: usa so memoria nesta sessao (" .. t:sub(1, 120) .. ")"); store = lojaMemoria(); ok, r = pcall(fn) end
	end
	if ok and grava and teste and M.perder > 0 then M.perder -= 1; return false, "resposta perdida (simulada)" end
	return ok, r
end

-- ------------------------------------------------------------ juntar: b = ultimo ponto comum, a = esta copia, o = a do outro servidor
local CUSTO                                                   -- [peca] = {item, n}: a mesma peca feita nos dois servidores e cobrada uma vez
local function custoDe(peca)
	if not CUSTO then
		CUSTO = {}
		local ok, cfg = pcall(function() return require(game:GetService("ReplicatedStorage").PelesArmaduras.Config) end)
		if ok then for arm, A in pairs(cfg.armaduras) do for p, rec in pairs(A.pecas) do local i, n = next(rec); CUSTO[arm .. "_" .. p] = {i, n} end end end
	end
	return CUSTO[peca]
end
local function uniao(x, y) local r = {}; for k, v in pairs(x or {}) do if v then r[k] = v end end; for k, v in pairs(y or {}) do if v and not r[k] then r[k] = v end end; return r end
function M.juntar(b, a, o)
	b, a, o = b or {}, a or {}, o or {}
	local r = copia(o); for k, v in pairs(a) do if r[k] == nil then r[k] = copia(v) end end
	local function meuSeMudei(c) if a[c] ~= b[c] then r[c] = copia(a[c]) else r[c] = copia(o[c]) end end
	for _, c in ipairs({"vida", "refugioDesde", "escolha", "fixada"}) do meuSeMudei(c) end
	r.tem = a.tem == true or o.tem == true
	r.ovo = not r.tem and (a.ovo == true or o.ovo == true)                    -- o ovo so some quando vira crocodilo
	if not r.ovo then r.ovoFim = nil elseif a.ovoFim and o.ovoFim then r.ovoFim = math.min(a.ovoFim, o.ovoFim) end   -- 26/12: ja esta no ninho do Refugio
	r.ninhoVolta = math.max(a.ninhoVolta or 0, o.ninhoVolta or 0)
	r.skins, r.territorios = uniao(a.skins, o.skins), uniao(a.territorios, o.territorios)
	for _, c in ipairs({"selvagens", "emboscadas"}) do r[c] = (o[c] or 0) + math.max(0, (a[c] or 0) - (b[c] or 0)) end
	local ca, co, cb = a.cresc, o.cresc, b.cresc                              -- idade: nunca rejuvenesce; o tempo ganho junto do dono soma
	if ca and co then
		r.cresc = copia(co); r.cresc.nasc = math.min(ca.nasc, co.nasc)
		if ca.nasc == co.nasc then r.cresc.bonus = (co.bonus or 0) + math.max(0, (ca.bonus or 0) - (cb and cb.nasc == ca.nasc and cb.bonus or 0))
		else r.cresc.bonus = math.max(ca.bonus or 0, co.bonus or 0) end
	end
	local pa, po, pb = a.peles or {}, o.peles or {}, b.peles or {}
	local ia, io, ib = pa.itens or {}, po.itens or {}, pb.itens or {}
	local it = copia(io); for k in pairs(uniao(ia, ib)) do it[k] = (io[k] or 0) + (ia[k] or 0) - (ib[k] or 0) end
	for peca, tem in pairs(pa.pecas or {}) do
		local c = tem and (po.pecas or {})[peca] and not (pb.pecas or {})[peca] and custoDe(peca); if c then it[c[1]] = (it[c[1]] or 0) + c[2] end
	end
	for k, n in pairs(it) do it[k] = math.max(0, n) end
	r.peles = {itens = it, pecas = uniao(pa.pecas, po.pecas), vestida = false}
	if pa.vestida ~= pb.vestida then r.peles.vestida = pa.vestida else r.peles.vestida = po.vestida end
	return r
end
local function porCima(d, n)                                  -- d vira n sem trocar as tabelas de lugar (quem guardou d.peles continua certo)
	for k in pairs(d) do if n[k] == nil then d[k] = nil end end
	for k, v in pairs(n) do if type(v) == "table" and type(d[k]) == "table" then porCima(d[k], v) else d[k] = copia(v) end end
end

-- ------------------------------------------------------------ ler e gravar
function M.carregar(uid)
	local chave = "u_" .. uid
	for t = 1, 4 do
		local ok, r = chamar(function() return store:GetAsync(chave) end)
		if ok then
			local tem = type(r) == "table"; base[uid] = tem and copia(r) or nil; tentou[uid] = nil
			if tem then r.marcas = nil; log("lido %d (%s)", uid, M.ondeGrava()) else log("%d novo (%s)", uid, M.ondeGrava()) end
			return true, tem and r or nil
		end
		warn(string.format("[CrocodiloDados] leitura de %d falhou (%d/4): %s", uid, t, tostring(r))); if t < 4 then task.wait(t) end
	end
	return false
end
function M.salvar(uid, d)
	while gravando[uid] do task.wait(0.1) end; gravando[uid] = true        -- uma gravacao por vez por jogador
	local chave = "u_" .. uid; local feito, mesclou = false, false
	for t = 1, 3 do
		conta += 1; local marca = ESTA .. conta; local envio = copia(d); envio.marcas = nil
		tentou[uid] = tentou[uid] or {}; tentou[uid][marca] = envio
		local ok, r = chamar(function() return store:UpdateAsync(chave, function(velho)
			local b = base[uid]; mesclou = false; local novo
			local marcas = type(velho) == "table" and velho.marcas or {}
			for i = #marcas, 1, -1 do local e = tentou[uid][marcas[i]]; if e and marcas[i] ~= marca then b = e; break end end   -- ja tinha gravado (a resposta se perdeu)
			local ult = marcas[#marcas]; local bm = b and b.marcas
			if type(velho) ~= "table" or (bm and bm[#bm] == ult) or tentou[uid][ult] then novo = copia(envio)   -- ninguem mexeu desde a ultima vez
			else mesclou = true; novo = M.juntar(b, envio, velho) end
			novo.marcas = {}; for i = math.max(1, #marcas - 6), #marcas do table.insert(novo.marcas, marcas[i]) end; table.insert(novo.marcas, marca)
			return novo
		end) end, true)
		if ok and type(r) == "table" then
			local limpo = copia(r); limpo.marcas = nil
			if mesclou then porCima(d, M.juntar(envio, d, limpo)) end            -- o que mudou durante a gravacao continua por cima
			base[uid] = copia(r); tentou[uid] = nil; feito = true
			log("gravado %d%s", uid, mesclou and " JUNTANDO com outro servidor" or ""); break
		end
		warn(string.format("[CrocodiloDados] gravar %d falhou (%d/3): %s", uid, t, tostring(r))); if t < 3 then task.wait(t) end
	end
	gravando[uid] = nil
	return feito, mesclou
end
return M
