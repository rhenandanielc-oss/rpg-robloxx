-- lune run studio/testes/testar_dados.luau : testa CrocodiloDados sem o Studio (dois servidores com o mesmo armazem)
local fs, luau, task = require("@lune/fs"), require("@lune/luau"), require("@lune/task")
local cam = "BLENDER/Criaturas/Crocodilo_Primordial_Ref/studio/"
local src = fs.readFile(cam .. "completo/CrocodiloDados.luau")
local Config = {armaduras = {crocodilo = {pecas = {capuz = {peleCrocodilo = 1}, botas = {peleCrocodilo = 2}}}}}
local n = 0
local function servidor(mem)
	local serv = {DataStoreService = {}, RunService = {IsStudio = function() return true end}, HttpService = {GenerateGUID = function() n += 1; return string.format("%08d-x", n) end},
		ReplicatedStorage = {PelesArmaduras = {Config = Config}}}
	local function rapido(s) task.wait((s or 0) * 0.02) end
	local f = luau.load(luau.compile(src), {environment = {game = {GetService = function(_, x) return serv[x] end}, require = function(x) return x end, task = {wait = rapido, spawn = task.spawn},
		print = function() end, warn = function() end}})
	local M = f(); M.usarMemoria(mem); return M
end
local function novo() return {v = 1, tem = false, vida = 1, ovo = false, ninhoVolta = 0, skins = {base = true}, escolha = "base", territorios = {}, selvagens = 0, emboscadas = 0, fixada = "", peles = {itens = {}, pecas = {}, vestida = false}} end
local certos, errados = 0, 0
local function ver(nome, x, y) if x == y then certos += 1 else errados += 1; print("ERRADO", nome, x, "esperado", y) end end
local function par(prep) -- dois servidores que leram o mesmo ponto
	local mem = {}; local A, B = servidor(mem), servidor(mem); A.carregar(1); local d = novo(); if prep then prep(d) end; A.salvar(1, d)
	local _, a = A.carregar(1); local _, b = B.carregar(1); return A, a, B, b, mem
end
do -- ida e volta
	local A, a, _, b = par(function(d) d.tem = true; d.vida = 0.4; d.cresc = {nasc = 100, bonus = 30}; d.peles.itens.peleCrocodilo = 3; d.escolha = "albino"; d.skins.albino = true; d.refugioDesde = 55 end)
	ver("vida", b.vida, 0.4); ver("bonus", b.cresc.bonus, 30); ver("pele", b.peles.itens.peleCrocodilo, 3); ver("escolha", b.escolha, "albino"); ver("refugio", b.refugioDesde, 55); ver("marca escondida", b.marcas, nil)
	a.refugioDesde = nil; A.salvar(1, a); local _, c = A.carregar(1); ver("refugio some", c.refugioDesde, nil)
end
do -- somas dos dois lados
	local A, a, B, b = par(function(d) d.tem = true; d.cresc = {nasc = 100, bonus = 10}; d.selvagens = 5; d.peles.itens.peleCrocodilo = 4 end)
	a.selvagens += 2; a.peles.itens.peleCrocodilo += 2; a.cresc.bonus += 7; a.territorios["1,1"] = true; a.vida = 0.5
	b.selvagens += 3; b.peles.itens.peleCrocodilo -= 1; b.peles.pecas.crocodilo_capuz = true; b.cresc.bonus += 5; b.territorios["2,2"] = true; b.peles.vestida = "crocodilo"
	A.salvar(1, a); local ref = b.peles; local ok, m = B.salvar(1, b); ver("ok", ok, true); ver("mesclou", m, true)
	ver("selvagens", b.selvagens, 10); ver("itens", b.peles.itens.peleCrocodilo, 5); ver("bonus", b.cresc.bonus, 22); ver("ter1", b.territorios["1,1"], true); ver("ter2", b.territorios["2,2"], true)
	ver("vestida", b.peles.vestida, "crocodilo"); ver("vida do outro", b.vida, 0.5); ver("mesma tabela", b.peles, ref)
	B.salvar(1, b); B.salvar(1, b); local _, c = A.carregar(1); ver("nao cresce sozinho", c.selvagens, 10); ver("itens fim", c.peles.itens.peleCrocodilo, 5)
end
do -- mesma peca nos dois: cobra uma vez
	local A, a, B, b = par(function(d) d.peles.itens.peleCrocodilo = 5 end)
	for _, x in {a, b} do x.peles.itens.peleCrocodilo -= 2; x.peles.pecas.crocodilo_botas = true end
	A.salvar(1, a); B.salvar(1, b); ver("peca repetida", b.peles.itens.peleCrocodilo, 3)
end
do -- ovo: um chocou, o outro ainda tem
	local A, a, B, b = par(function(d) d.ovo = true end); a.ovo = false; a.tem = true; a.cresc = {nasc = 500, bonus = 0}; A.salvar(1, a); B.salvar(1, b); ver("tem", b.tem, true); ver("ovo some", b.ovo, false); ver("idade veio", b.cresc.nasc, 500)
end
do -- resposta perdida: nao soma duas vezes, nem com outro servidor no meio
	local A, a, B, b = par(function(d) d.selvagens = 5 end); a.selvagens += 2; A.perder = 3; ver("diz que falhou", (A.salvar(1, a)), false)
	b.selvagens += 1; B.salvar(1, b); ver("B junta", b.selvagens, 8); a.selvagens += 1; ver("A ok", (A.salvar(1, a)), true); ver("sem dobro", a.selvagens, 9)
	a.selvagens += 1; A.perder = 1; A.salvar(1, a); local _, c = B.carregar(1); ver("sem dobro 2", c.selvagens, 10)
end
do -- falhas
	local A, a, B, _, mem = par(function(d) d.selvagens = 5 end); A.falhar = 2; a.selvagens = 6; ver("3a tentativa grava", (A.salvar(1, a)), true)
	A.falhar = 3; a.selvagens = 7; ver("3 falhas", (A.salvar(1, a)), false); ver("nao estragou", mem.u_1.selvagens, 6); ver("depois grava", (A.salvar(1, a)), true); ver("gravou", mem.u_1.selvagens, 7)
	B.falhar = 4; ver("leitura falha", (B.carregar(1)), false); B.falhar = 3; local ok, d = B.carregar(1); ver("leitura 4a", ok and d.selvagens, 7)
end
do -- mudou durante a gravacao lenta + duas gravacoes seguidas
	local A, a, B, b, mem = par(function(d) d.selvagens = 5 end); b.selvagens = 6; B.salvar(1, b); a.selvagens = 7; A.atraso = 20
	local f = 0; task.spawn(function() A.salvar(1, a); f += 1 end); task.wait(0.1); a.selvagens += 1; a.peles.itens.peleCrocodilo = 2; task.spawn(function() A.salvar(1, a); f += 1 end); while f < 2 do task.wait(0.05) end
	ver("nada perdido", mem.u_1.selvagens, 9); ver("pele", mem.u_1.peles.itens.peleCrocodilo, 2); ver("na mao", a.selvagens, 9)
end
print(certos .. " certos, " .. errados .. " errados")
