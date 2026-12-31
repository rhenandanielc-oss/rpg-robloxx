-- Perfis: ponte entre o Bootstrap (dono do DataService) e os sistemas do jogo.
-- O Bootstrap chama ligar() uma vez e antesDeLiberar() antes de soltar o perfil (saida e desligamento).
local Perfis = { ds = nil, config = nil, ganchos = {}, fila = nil, preparar = {}, saindo = {}, fechando = false }      -- fila: a unica fila de gravacao por jogador; preparar: roda antes de fechar a fila

function Perfis.ligar(ds, config)
	Perfis.ds, Perfis.config = ds, config
end

function Perfis.handle(userId)
	if Perfis.saindo[userId] then return nil end        -- 31/12: quem volta logo espera o perfil novo, nunca a copia que esta saindo
	local h = Perfis.ds and Perfis.ds.active[userId]
	if h and not h.released and not h.lost then
		return h
	end
	return nil
end

-- fn(userId): pode esperar; roda antes de o perfil ser liberado
function Perfis.aoSair(fn)
	table.insert(Perfis.ganchos, fn)
end

function Perfis.antesDeLiberar(userId)
	for _, fn in ipairs(Perfis.ganchos) do
		local ok, err = pcall(fn, userId)
		if not ok then
			warn("[Perfis] gancho de saida falhou: " .. tostring(err))
		end
	end
end

return Perfis
