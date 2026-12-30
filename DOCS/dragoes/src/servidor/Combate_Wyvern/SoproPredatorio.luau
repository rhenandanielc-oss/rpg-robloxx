-- SoproPredatorio (ModuleScript, ServerScriptService.Combate_Wyvern) — ativa SOPRO PREDATORIO da Wyvern (vaga 1).
-- Regra (kit aprovado 13/11): "inspira, estende o pescoco e sopra pela boca um jato continuo e concentrado de Ar a curta
-- distancia. O fluxo comeca estreito e abre levemente, branco translucido, com som aspero. A cabeca pode acompanhar a
-- presa durante o sopro."
-- AUTORIDADE DO SERVIDOR: reaproveita o Sopro do Nucleo (N._Sopro) com o elemento Ar, como o Sopro Umbral do Sombrio:
-- clipes <prefixo>Sopro_Inicio/Loop/Fim (+ _Sup andando/voando), cone continuo segurando a tecla (ate emissaoMax,
-- consumindo energia por segundo), mira viva dentro do cone do pescoco, dano por tick nos alvos visiveis do cone.
-- 28/12: a selvagem e a companheira tambem usam (pedido do usuario de 27/12: todos os animais completos).
-- O visual proprio (jato estreito que abre de leve, cabeca seguindo a mira, som aspero) e do cliente
-- SoproPredatorio_Cliente, a partir dos eventos FX do Sopro (preparo/emissao/mira/fim, el = "Ar").
local S = {}
function S.executar(self, def, el, noAr, op)
	return self:_Sopro(def, "Ar", noAr, op or {})
end
return S
