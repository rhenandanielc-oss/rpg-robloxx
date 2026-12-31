-- Nucleo da exploracao (24/12/2026, lote "Descoberta, baus e coleta") - regras puras + fila de gravacao.
-- Toda recompensa e a marca de uso dela entram na MESMA gravacao do perfil (DataService:Transact), entao repetir, sair no meio
-- ou reconectar nao duplica. Perfil: explora = {l = {[lugar] = quando}, b = {[lugar] = dia UTC}, c = {[ponto] = quando}, t = {[bioma] = quando}, u = titulo em uso}
local SSS = game:GetService("ServerScriptService")
local V = require(game:GetService("ReplicatedStorage").Shared.Validators)
local Currency = require(SSS.Services.CurrencyService)
local Inventory = require(SSS.Services.InventoryService)
local N = {}

function N.dados(perfil)
	local e = perfil.explora or {}
	return { l = e.l or {}, b = e.b or {}, c = e.c or {}, t = e.t or {}, m = e.m or {}, f = e.f or {}, u = e.u or "", fl = e.fl or 0 }
end
function N.ferramenta(C, tipo, nivel) for _, f in ipairs(C.ferramentas) do if f.tipo == tipo and f.nivel == nivel then return f end end end
function N.temFerramenta(e, C, bioma) local r = C.biomas[bioma].ferramenta; return r == nil or (e.f[r[1]] or 0) >= r[2] end
function N.quantos(perfil, item) local n = 0; for _, s in pairs(perfil.inventory.slots) do if s.kind == "stack" and s.itemId == item then n += s.count end end; return n end
function N.retirar(staged, item, n)
	for i = 1, staged.inventory.capacity do
		local k = tostring(i); local s = staged.inventory.slots[k]
		if n > 0 and s and s.kind == "stack" and s.itemId == item then
			local q = math.min(n, s.count); s.count -= q; n -= q
			if s.count == 0 then staged.inventory.slots[k] = nil end
		end
	end
	return n == 0
end
function N.dia(t) return math.floor(t / 86400) end

-- op = {tipo = "lugar"|"bau"|"coleta"|"titulo", id, t, ...premio ja sorteado}; devolve ok, motivo, extra
function N.aplicar(staged, config, C, op)
	local e = N.dados(staged)
	local L = C.lugares[op.id]
	if op.tipo == "titulo" then
		if op.id ~= "" and not e.t[op.id] then return false, "sem titulo" end
		if e.u == op.id then return false, "igual" end
		e.u = op.id; staged.explora = e; return true
	end
	if op.aplicar then return op.aplicar(staged, config) end          -- missoes: a regra vem pronta e pura, na mesma gravacao
	if op.tipo == "ferramenta" then                          -- comprar/forjar: confere tudo antes de cobrar; cobra e entrega na mesma gravacao
		local f; for _, q in ipairs(C.ferramentas) do if q.id == op.id then f = q end end
		if not f then return false, "ferramenta desconhecida" end
		local tem = e.f[f.tipo] or 0
		if tem >= f.nivel then return false, "ja tem" end
		if tem ~= f.nivel - 1 then return false, "falta a anterior" end
		if Currency.get(staged, config) < f.preco then return false, "faltam moedas" end
		for _, c in ipairs(f.custo) do if N.quantos(staged, c[1]) < c[2] then return false, "falta material" end end
		local ok, err = Currency.apply(staged, config, -f.preco); if not ok then return false, err end
		for _, c in ipairs(f.custo) do N.retirar(staged, c[1], c[2]) end
		e.f[f.tipo] = f.nivel; staged.explora = e; return true
	end
	if op.tipo == "flechas" then                             -- fazer flechas: precisa da bolsa e de lugar nela
		local f = C.flechas
		if (e.f.bolsa or 0) < 1 then return false, "sem bolsa" end
		if e.fl + f.quantas > f.limite then return false, "bolsa cheia" end
		if Currency.get(staged, config) < f.preco then return false, "faltam moedas" end
		for _, c in ipairs(f.custo) do if N.quantos(staged, c[1]) < c[2] then return false, "falta material" end end
		local ok, err = Currency.apply(staged, config, -f.preco); if not ok then return false, err end
		for _, c in ipairs(f.custo) do N.retirar(staged, c[1], c[2]) end
		e.fl += f.quantas; staged.explora = e; return true
	end
	if op.tipo == "gasta" then                               -- flechas atiradas desde a ultima gravacao (op.quanto() = quantas ainda faltam descontar)
		op.n = math.min(op.quanto(), e.fl); if op.n <= 0 then op.n = 0; return false, "nada" end
		e.fl -= op.n; staged.explora = e; return true
	end
	if not L then return false, "lugar desconhecido" end
	if op.tipo == "lugar" then
		if e.l[op.id] then return false, "ja descoberto" end
		local ok, err = Currency.apply(staged, config, C.valores.moedasDescoberta); if not ok then return false, err end
		e.l[op.id] = op.t
		local falta = false
		for id, q in pairs(C.lugares) do if q.bioma == L.bioma and not e.l[id] then falta = true; break end end
		local extra = {}
		if not falta and not e.t[L.bioma] then e.t[L.bioma] = op.t; extra.completou = L.bioma end
		staged.explora = e; return true, nil, extra
	end
	if op.tipo == "bau" then
		local d = N.dia(op.t); local ult = e.b[op.id]
		if ult and ult >= d then return false, "ja aberto hoje" end
		e.b[op.id] = d
	elseif op.tipo == "coleta" then
		if not N.temFerramenta(e, C, L.bioma) then return false, "sem ferramenta" end
		local ult = e.c[op.ponto]
		if ult and op.t - ult < C.valores.esperaColeta then return false, "ainda crescendo" end
		for k, q in pairs(e.c) do if op.t - q >= C.valores.esperaColeta then e.c[k] = nil end end      -- limpa o que ja voltou
		e.c[op.ponto] = op.t
	else
		return false, "pedido invalido"
	end
	-- premio: tudo ou nada (se um item nao couber, desfaz o anterior)
	local inv, items, prox, cur = V.deepCopy(staged.inventory), V.deepCopy(staged.items), staged.nextInstanceId, V.deepCopy(staged.currency)
	local ok, err = true, nil
	if (op.moedas or 0) > 0 then ok, err = Currency.apply(staged, config, op.moedas) end
	for _, it in ipairs(op.itens or {}) do if ok then ok, err = Inventory.addItem(staged, config, it[1], it[2]) end end
	if not ok then
		staged.inventory, staged.items, staged.nextInstanceId, staged.currency = inv, items, prox, cur
		return false, err
	end
	for _, it in ipairs(op.itens or {}) do e.m[it[1]] = true end
	staged.explora = e; return true
end

-- ------------------------------------------------------------------ fila: uma gravacao por vez, juntando os pedidos
local Fila = {}; Fila.__index = Fila
-- o = {ds, config, C, intervalo, aoResultado(uid, op, ok, motivo, extra), aoGravar(uid)}
function N.novaFila(o) return setmetatable({ o = o, f = {}, relogio = o.relogio or os.clock, espera = o.espera or task.wait }, Fila) end
local function chave(op) return op.tipo .. ":" .. (op.ponto or op.id) end
function Fila:_de(uid) local q = self.f[uid]; if not q then q = { ops = {}, ch = {}, ultimo = -1e9, rodando = false, fechada = false }; self.f[uid] = q end; return q end
function Fila:tem(uid, op) local q = self.f[uid]; return q ~= nil and q.ch[chave(op)] == true end
function Fila:pedir(uid, handle, op)
	local q = self:_de(uid)
	if q.fechada then return false, "saindo" end
	local k = chave(op)
	if q.ch[k] then return false, "ja pedido" end
	q.ch[k] = true; table.insert(q.ops, op)
	if not q.rodando then q.rodando = true; task.spawn(function() local ok, e = pcall(self._rodar, self, uid, handle, q); q.rodando = false; if not ok then warn("[EXPLORACAO] fila: " .. tostring(e)) end end) end
	return true
end
function Fila:_rodar(uid, handle, q)
	while #q.ops > 0 do
		local pressa = false; for _, op in ipairs(q.ops) do pressa = pressa or op.pressa or op.tipo == "ferramenta" or op.tipo == "flechas" end   -- compra no balcao nao espera a fila cheia
		while not q.fechada and self.relogio() - q.ultimo < (pressa and math.min(1.5, self.o.intervalo) or self.o.intervalo) do self.espera(0.1) end
		local lote = q.ops; q.ops = {}
		local res
		local ok, status = self.o.ds:Transact(handle, function(staged)
			res = {}; local algum = false
			for i, op in ipairs(lote) do local a, m, x = N.aplicar(staged, self.o.config, self.o.C, op); res[i] = { a, m, x }; algum = algum or a end
			return algum and "commit" or "skip"
		end)
		q.ultimo = self.relogio()
		if ok then
			for i, op in ipairs(lote) do q.ch[chave(op)] = nil; pcall(self.o.aoResultado, uid, op, res[i][1], res[i][2], res[i][3]) end
			if status == "Committed" then pcall(self.o.aoGravar, uid) end
		else
			local volta = {}
			for _, op in ipairs(lote) do
				op.tentou = (op.tentou or 0) + 1
				if status == "SaveFailed" and op.tentou < (q.fechada and 20 or 3) then table.insert(volta, op)          -- mesmo premio, mesma marca: repetir e seguro
				else q.ch[chave(op)] = nil; pcall(self.o.aoResultado, uid, op, false, "nao gravou") end
			end
			for _, op in ipairs(q.ops) do table.insert(volta, op) end
			q.ops = volta
			if #volta > 0 then self.espera(1) end
		end
	end
end
-- saida: nao aceita mais nada e termina o que ja entrou (ate "limite" segundos)
function Fila:fechar(uid, limite)
	local q = self.f[uid]; if not q then return true end
	q.fechada = true; local t0 = self.relogio()
	while (q.rodando or #q.ops > 0) and self.relogio() - t0 < (limite or 12) do self.espera(0.05) end
	local limpo = not q.rodando and #q.ops == 0
	self.f[uid] = nil
	return limpo
end
return N
