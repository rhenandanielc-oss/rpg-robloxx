-- IdadeCrocodilo (ModuleScript em ServerStorage.Crocodilo_Piloto) - 20/12/2026 lote "Idades no jogo" (lista aprovada pelo usuario).
-- Oficial (RPG_02): Filhote, Jovem, Pre-adulto, Adulto, Anciao; montaria so desde o Adulto. Tempos, vida e dano iguais aos do Lobo.
-- [PROVISORIO]: tempos, forca, velocidade, tamanhos, a divisao dos poderes e a distancia para seguir o dono.
-- Dados do jogador: d.cresc = {nasc = os.time(), bonus = segundos ganhos perto do dono}. Quem ja tinha crocodilo = Adulto (legado).
-- Corpos: ServerStorage.CrocodiloIdades.<chave> (mesma montagem do CrocodiloJogador_Molde: corpo, sela e assento, ja no tamanho).
-- Cada crocodilo tem a copia propria da configuracao: I.ajustar muda os numeros dessa copia ANTES de o PoderesTeste ler.
-- O Adulto nao passa por nenhuma conta (CFG.Idade = nil): continua identico. RETORNO: studio/versao_antes_idades_2012.
local I = {}
I.bonusJunto, I.perto, I.paradoAte = 3, 60, 120               -- perto do dono (60) e o dono ativo: 1 s vale 4 s
-- S = tamanho; maos/pes = {x, z} e olhos/topo/focinho/boca medidos na malha de cada idade (idades/export_r1/medidas_corpo.json), no tamanho 1
I.estagios = {
	{chave = "Filhote", idade = "Filhote", rotulo = "Filhote", desde = 0, S = 0.30, vida = 0.30, dano = 0.30, vel = 0.82, montar = false,
		poderes = {}, filhote = true, mao = {3.23, -3.60, -7.50}, pe = {2.86, -2.83, -0.83}, olhos = 4.97, topo = 5.46, focinho = 12.89, mand = 9.17, boca = 0.91, bitola = 0.87},
	{chave = "Jovem", idade = "Jovem", rotulo = "Jovem", desde = 7200, S = 0.60, vida = 0.50, dano = 0.55, vel = 0.90, montar = false,
		poderes = {cauda = true}, mao = {3.38, -3.75, -9.14}, pe = {3.02, -3.00, -0.86}, olhos = 4.73, topo = 5.49, focinho = 15.27, mand = 11.28, boca = 0.975, bitola = 0.91},
	{chave = "PreAdulto", idade = "Pre-adulto", rotulo = "Pré-adulto", desde = 28800, S = 0.83, vida = 0.75, dano = 0.80, vel = 0.96, montar = false,
		poderes = {cauda = true, emboscada = true}, mao = {3.53, -3.89, -9.47}, pe = {3.18, -3.17, -0.87}, olhos = 4.66, topo = 5.61, focinho = 15.86, mand = 11.77, boca = 1.0, bitola = 0.95},
	{chave = "Adulto", idade = "Adulto", rotulo = "Adulto", desde = 86400, S = 1, vida = 1, dano = 1, vel = 1, montar = true},
	{chave = "Anciao", idade = "Anciao", rotulo = "Ancião", desde = 691200, S = 1.10, vida = 1.15, dano = 1.10, vel = 0.95, montar = true,
		poderes = {cauda = true, emboscada = true, submersao = true, agarrao = true}, mao = {3.86, -4.22, -9.63}, pe = {3.54, -3.56, -0.87}, olhos = 4.89, topo = 6.21,
		focinho = 16.32, mand = 11.98, boca = 1.06, bitola = 1.055, cavX = 1.19, cavSobe = 0.42},   -- cavaleiro: corpo mais largo e dorso 0,42 mais alto (medir_dorso.py)
}
function I.estagio(chave) for i, e in ipairs(I.estagios) do if e.chave == chave then return e, i end end end
function I.valido(c) return type(c) == "table" and type(c.nasc) == "number" and c.nasc == c.nasc end
function I.segundos(c, t) return math.max(0, (t or os.time()) - c.nasc + (c.bonus or 0)) end
function I.de(c, t)                                           -- estagio, indice, segundos ate o proximo (nil = ultimo)
	local s, n = I.segundos(c, t), 1
	for i, e in ipairs(I.estagios) do if s >= e.desde then n = i end end
	local p = I.estagios[n + 1]; return I.estagios[n], n, p and p.desde - s or nil
end
-- 20/12 lote "Crescer devagar" (usuario: "quero que em todas as fases ele va crescendo devagar"; decidido igual ao Lobo): o tamanho sobe
-- sem parar do tamanho de uma idade ao da proxima; na troca de idade so muda o corpo, ja no mesmo tamanho. Vida, dano, velocidade e
-- poderes continuam por idade. Tempo adiantado (ou a espera montado/submerso/em golpe) alcanca em passos de ate `passo` a cada
-- `passoSeg` s; o crescimento normal so e aplicado quando passa de `minimo`. [PROVISORIO] passo, passoSeg, minimo.
I.passo, I.passoSeg, I.minimo = 0.004, 0.12, 0.001
I.recem = {k = 0.5, seg = 1800}                              -- 26/12 [PROVISORIO]: recem-nascido = 0,5 do Filhote (cabe na casca); 1800 s de idade ate o Filhote inteiro
-- Cada corpo tem outra proporcao (o Filhote e curto e cabecudo); V = tamanho que se ve: comprimento^0,5 x altura^0,25 x largura^0,25 do corpo
-- no tamanho 1 (idades/export_r1/medidas_corpo.json: focinho-Cauda8, topo, maos). O que cresce sem parar e S x V; o corpo da idade termina no
-- tamanho em que o da proxima comeca a ser visto igual (I.fim). Medido no jogo 20/12: so por S o comprimento pulava 5% do Jovem ao Pre-adulto.
local V = {Filhote = 11.894, Jovem = 13.138, PreAdulto = 13.663, Adulto = 14.052, Anciao = 14.537}
function I.fim(n) local e, p = I.estagios[n], I.estagios[n + 1]; return p and p.S * V[p.chave] / V[e.chave] or e.S end   -- tamanho do corpo n quando troca
function I.tamanho(c, t)                                      -- tamanho do corpo da idade de agora, indice da idade, fracao ate a proxima
	local s = I.segundos(c, t); local _, n = I.de(c, t); local e, p = I.estagios[n], I.estagios[n + 1]
	if not p then return e.S, n, 0 end
	local f = math.clamp((s - e.desde) / (p.desde - e.desde), 0, 1)
	local novo = n == 1 and 1 - (1 - I.recem.k) * (1 - math.clamp(s / I.recem.seg, 0, 1)) or 1      -- 26/12: sai do ovo do tamanho do ovo e chega ao Filhote logo
	return (e.S + (I.fim(n) - e.S) * f) * novo, n, f
end
function I.novo() return {nasc = os.time(), bonus = 0} end
function I.legado() return {nasc = os.time() - I.estagio("Adulto").desde, bonus = 0, legado = true} end

function I.marcar(m, e)                                       -- atributos que os clientes e os outros animais leem
	m:SetAttribute("Idade", e.idade); m:SetAttribute("IdadeNome", e.rotulo); m:SetAttribute("PodeMontar", e.montar)
	m:SetAttribute("Escala", e.S ~= 1 and e.S or nil)
	m:SetAttribute("CavEscala", e.cavX and Vector3.new(e.cavX, e.cavSobe, e.S) or nil)
end
-- numeros do crocodilo desta idade (so comprimentos do corpo, vida, dano, ritmo das patas e poderes; tempos e alcances de jogo ficam)
function I.ajustar(CFG, e)
	if e.chave == "Adulto" then return end
	local S = e.S; local fx, fz = e.focinho / 16.07, 1
	CFG.Idade = {chave = e.chave, S = S, dano = e.dano, vel = e.vel, montar = e.montar, poderes = e.poderes, filhote = e.filhote, boca = e.boca * S, bitola = 7.2 * e.bitola * S,
		patas = {{e.mao[1] * S, e.mao[3] * S}, {e.mao[2] * S, e.mao[3] * S}, {e.pe[1] * S, e.pe[3] * S}, {e.pe[2] * S, e.pe[3] * S}},
		mand = e.mand * S, focinho = e.focinho * S}
	local C = CFG.Corpo
	C.pivo *= S; C.olhos = e.olhos * S; C.topo = e.topo * S; C.cabeca *= fx * S; C.ponta_bote *= fx * S
	CFG.Escamas.vida = math.floor(CFG.Escamas.vida * e.vida + 0.5)
	local A = CFG.Agarrao; A.ponta *= e.boca * S; A.altura_lado *= S; A.profundidade_agua *= S; A.arrasto.vel_clipe *= S
	if S < 1 then A.alcance *= math.max(0.5, S) end
	CFG.Submersao.pega_frente *= fx * S; CFG.Submersao.olhar_frente *= S
	CFG.GiroEmboscada.centro_frente *= fx * S
	local K = CFG.Cauda; K.giro_frente = -e.mao[3] * S * 0.8
	for _, k in ipairs({"raio", "largura", "empurrao", "empurrao_agua", "empurrao_terra", "onda_agua", "onda_terra", "onda_empurrao_agua", "onda_empurrao_terra"}) do K[k] *= S end
	local M = CFG.Montaria; M.vel_andar_clipe *= S; M.vel_corrida_clipe *= S
	M.vel_andar *= e.vel; M.vel_corrida *= e.vel; M.vel_nado *= e.vel; M.raio *= math.max(1, S)
end
return I
