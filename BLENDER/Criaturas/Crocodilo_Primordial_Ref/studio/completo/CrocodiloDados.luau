-- CrocodiloDados (ModuleScript em ServerStorage) - 20/12/2026 lote "Crocodilo completo para o jogo" [PROVISORIO]
-- PONTO UNICO dos dados do crocodilo do jogador. Aqui so MEMORIA deste servidor (o jogador sai, volta ao mesmo servidor e acha tudo;
-- servidor novo = comeca do zero). No jogo, troque SO estas duas funcoes pela gravacao real (DataStore/dados do Refugio):
--   carregar(uid) -> ok, tabela|nil     ok = false: a leitura FALHOU (o crocodilo nao nasce e nada e gravado por cima)
--   salvar(uid, tabela) -> ok           chamada quando o jogador sai, quando o servidor fecha e a cada 2 min se algo mudou
-- A tabela so tem numeros, textos, booleanos e subtabelas simples (pode ir direto para JSON/DataStore).
local M = {}
local memoria = {}
local function copia(t) local r = {}; for k, v in pairs(t) do r[k] = type(v) == "table" and copia(v) or v end; return r end
function M.carregar(uid) local d = memoria[uid]; return true, d and copia(d) or nil end
function M.salvar(uid, d) memoria[uid] = copia(d); return true end
return M
