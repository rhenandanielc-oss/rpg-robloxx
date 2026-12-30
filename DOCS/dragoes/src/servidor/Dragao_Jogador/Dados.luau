-- Dados do dragao do jogador (26/12): copia do modulo ja testado do Crocodilo (4 leituras, UpdateAsync, junta as copias de dois servidores). No Studio usa sempre a gaveta _TESTE.
local DSS = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local M = {}
M.nome = "DragaoJogador_v1"
M.falhar, M.atraso, M.perder = 0, 0, 0        -- TESTE (so Studio): falham N chamadas / a proxima espera N s / grava mas a resposta se perde N vezes
M.memoria = nil
local ESTA = HttpService:GenerateGUID(false):sub(1, 8)        -- este servidor
local conta = 0
local store
local base = {}                                               -- [uid] = copia do que foi lido ou gravado por ultimo (o comum entre os servidores)
local tentou = {}                                             -- [uid] = {[marca] = copia enviada}: reconhece a propria gravacao cuja resposta se perdeu
local gravando = {}
local function log(f, ...) print("[DragaoDados] " .. string.format(f, ...)) end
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
		if t:find("API") or t:find("publish") then warn("[DragaoDados] Studio sem acesso a gravacao: usa so memoria nesta sessao (" .. t:sub(1, 120) .. ")"); store = lojaMemoria(); ok, r = pcall(fn) end
	end
	if ok and grava and teste and M.perder > 0 then M.perder -= 1; return false, "resposta perdida (simulada)" end
	return ok, r
end

-- ------------------------------------------------------------ juntar: b = ultimo ponto comum, a = esta copia, o = a do outro servidor
function M.juntar(b, a, o)                                    -- nunca perde um dragao, nunca rejuvenesce
	b, a, o = b or {}, a or {}, o or {}
	local r = copia(o); for k, v in pairs(a) do if r[k] == nil then r[k] = copia(v) end end
	local function igual(x, y) return HttpService:JSONEncode({ x or false }) == HttpService:JSONEncode({ y or false }) end
	for _, c in ipairs({ "fora", "carinho" }) do if a[c] ~= b[c] then r[c] = copia(a[c]) else r[c] = copia(o[c]) end end
	if not igual(a.ovo, b.ovo) then r.ovo = copia(a.ovo) else r.ovo = copia(o.ovo) end
	r.dragoes = {}
	for f, x in pairs(o.dragoes or {}) do r.dragoes[f] = copia(x) end
	for f, x in pairs(a.dragoes or {}) do
		local y, z = (o.dragoes or {})[f], (b.dragoes or {})[f]
		if not y then r.dragoes[f] = copia(x)
		else
			local n = copia(x); n.nasc = math.min(x.nasc, y.nasc)
			n.bonus = (y.bonus or 0) + math.max(0, (x.bonus or 0) - (z and z.nasc == x.nasc and z.bonus or 0)); r.dragoes[f] = n
		end
	end
	if r.ovo and r.dragoes[r.ovo.forma] then r.ovo = nil end                 -- o ovo ja virou dragao no outro servidor
	r.voo = (a.voo or o.voo) and true or false
	r.missao = copia(o.missao or {}); local am, bm = a.missao or {}, b.missao or {}
	for _, c in ipairs({ "dist", "animais" }) do r.missao[c] = (r.missao[c] or 0) + math.max(0, (am[c] or 0) - (bm[c] or 0)) end
	r.missao.ninhos = r.missao.ninhos or {}; for k, v in pairs(am.ninhos or {}) do r.missao.ninhos[k] = v end
	return r
end
local function porCima(d, n)                                  -- d vira n sem trocar as tabelas de lugar (quem guardou d.peles continua certo)
	for k in pairs(table.clone(d)) do if n[k] == nil then d[k] = nil end end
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
		warn(string.format("[DragaoDados] leitura de %d falhou (%d/4): %s", uid, t, tostring(r))); if t < 4 then task.wait(t) end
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
		warn(string.format("[DragaoDados] gravar %d falhou (%d/3): %s", uid, t, tostring(r))); if t < 3 then task.wait(t) end
	end
	gravando[uid] = nil
	return feito, mesclou
end
return M
