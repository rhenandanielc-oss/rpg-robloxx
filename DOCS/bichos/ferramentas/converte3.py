# 28/12: Mundo da base (territorios, ninhos, relogio e testes) a partir do Escorpiao. Rodar uma vez; depois e mantido a mao.
exec(io.open('bichos/ferramentas/converte.py',encoding='utf-8').read().split('# ---------------------------------------------------------------- Corpo')[0]) if False else None
import io
exec(io.open('bichos/ferramentas/converte.py',encoding='utf-8').read().split('# ---------------------------------------------------------------- Corpo')[0])
t=ler('escorpiao/src/servidor/Escorpiao_Mundo/init.server.luau'); t=t[t.index('local SS, RS, SSS'):]
def corta(t,a,b,novo):
    i=t.index(a); j=t.index(b,i); return t[:i]+novo+t[j:]
t=troca(t,[
 ('local C = require(script.Config); if not C.ligado then return end\n','local ID, C = X.id, X.C; local T, B = C.txt, C.corpo; local M = {}\n'),
 ('local Corpo, IA, Mapa, Territorio, Dados, Vestir, Jogador = require(script.Corpo), require(script.IA), require(script.Mapa), require(script.Territorio), require(script.Dados), require(script.Vestir), require(script.Jogador)','local Corpo, IA, Mapa, Territorio, Dados, Vestir, Jogador = X.pega("Corpo"), X.pega("IA"), X.pega("Mapa"), X.pega("Territorio"), X.pega("Dados"), X.pega("Vestir"), X.pega("Jogador")'),
 ('print("[Escorpiao] " .. string.format(f, ...))','print("[" .. ID .. "] " .. string.format(f, ...))'),
 ('warn("[Escorpiao] " ..','warn("[" .. ID .. "] " ..','*'),('"[Escorpiao] sem dados','"[" .. ID .. "] sem dados'),('"[Escorpiao] ninho: "','"[" .. ID .. "] ninho: "'),
 ('RS:WaitForChild("Escorpiao_Clipes", 10)','RS:WaitForChild(ID .. "_Clipes", 10)'),
 ('cabeca = nome:find("Mov") ~= nil }','cabeca = nome:find("Mov") ~= nil or nome:find("Andando") ~= nil }'),
 ('m.Name = "Escorpiao_" .. e.papel','m.Name = ID .. "_" .. e.papel'),('CS:AddTag(m, "EscorpiaoSelvagem")','CS:AddTag(m, ID .. "Selvagem")'),
 ('dano = e.dano, res = e.res, mods','dano = e.dano, res = e.res, esq = e.esq, mods'),
 ('"OvoEscorpiaoNasCostas"','"Ovo" .. ID .. "NasCostas"','*'),('"OvoFugaEscorpiao"','"OvoFuga" .. ID','*'),('"OvoEscorpiao"','"Ovo" .. ID','*'),
 ('t.Position, "escorpiao", 0, 0.4)','t.Position, C.choco, 0, 0.4)'),
 ('V(12, 11, 34), lv) > 0 then ok = false','V(B.meia * 2 + 3, B.boca[2] + 1, B.comprimento * 1.3), lv) > 0 then ok = false'),
 ('for f = -13, 15, 7 do for _, l in ipairs({ -4, 4 })','for f = B.tras, B.frente, 7 do for _, l in ipairs({ -B.meia * 0.8, B.meia * 0.8 })'),
 ('for _, folga in ipairs({ 9, 13, 18 })','for _, folga in ipairs({ B.meia + 4.5, B.meia + 9, B.meia + 14 })'),
 ('Corpo.solo(V(p.X + dx, y, p.Z + dz)) == Enum.Material.Sand and 0 or 1.2','(not C.ninho.solo or Corpo.solo(V(p.X + dx, y, p.Z + dz)) == C.ninho.solo) and 0 or 1.2'),
 ('B.Ninhos.temas.Escorpiao = TEMA; local n = Instance.new("Model"); n.Name = "Ninho_Escorpiao"','B.Ninhos.temas[ID] = TEMA; local n = Instance.new("Model"); n.Name = "Ninho_" .. ID'),
 ('B.Ninhos.selvagem(n, c0, "Escorpiao", 0.9, "palha")','B.Ninhos.selvagem(n, c0, ID, 0.9, "palha")'),
 ('V(0, 0.22, 0), "escorpiao", i * 1.3','V(0, 0.22, 0), C.choco, i * 1.3'),
 ('CS:AddTag(n, "NinhoEscorpiao")','CS:AddTag(n, "Ninho" .. ID)'),
 (' local esconde; for _, r in ipairs({ 30, 36, 42, 50 }) do for i = 0, 15 do local a = i / 16 * 6.2832; local q = c0 + V(math.cos(a), 0, math.sin(a)) * r; local y = (q - posto).Magnitude > 27 and Corpo.livreEm(q, 0.1); if y and Corpo.areia(V(q.X, y, q.Z), (c0 - q).Unit * XZ, 1) then esconde = V(q.X, y, q.Z) break end end; if esconde then break end end      -- a areia onde o macho espera',''),
 ('postoOlha = posto + dir * 40, esconde = esconde }','postoOlha = posto + dir * 40 }'),
 ('"Ovo de Escorpião"','"Ovo " .. T.do_'),('"Você já tem um escorpião"','"Você já tem " .. T.um'),('"O ovo de escorpião é seu"','"O ovo " .. T.do_ .. " é seu"'),
 ('bf.Name = "Escorpiao_Teste"','bf.Name = ID .. "_Teste"'),
 ('esconde = H.ninho and H.ninho.esconde, pontos = H.pontos, areia = #H.mapa.areia','mapa = #H.mapa.lista, raio = H.raio'),
 ('lat = s.c.lat, ',''),('enterrado = s.c.enterrado, ',''),
 ('if s.c.enterrado then s:emergir(false) end; ',''),('esconde = x.esconde, ',''),
 ('if cmd == "tocaia" then return casas[a]:tocaia(casas[a].membros[b or 1], 0, 300) elseif cmd == "acalma"','if cmd == "acalma"'),
 ('for _, H in ipairs(casas) do if not ruim[H] and not H.ninho and H ~= ultimo','for _, H in ipairs(casas) do if not ruim[H] and not H.ninho and (H ~= ultimo or #casas == 1)'),
],'Mundo')
t=corta(t,'local pacote = SS:WaitForChild','local clipes = {}','local pasta = workspace:FindFirstChild(C.pasta) or Instance.new("Folder"); pasta.Name = C.pasta; pasta.Parent = workspace; local pacote\n')
t=corta(t,'local function marcas(','local function perto(','')
t=corta(t,'local TEMA = {','local function costas(','local TEMA = C.tema\n')
t=corta(t,'local function firme(','\n-- ------------------------------------------------------------------ ninho','''local function territorio(L)                                                 -- L = um lugar de Especies/<Id>/Lugares: nome, centro, raio, casa (perto de que ponto fica o ninho), descanso, toca, olha, grupo
	local mapa = Mapa.novo(L.centro, L.raio); if #mapa.lista < (C.mapaMin or 60) then log("%s sem chao suficiente (%d)", L.nome, #mapa.lista) return end
	local function firme(T, longe) local r = {}; for _, p in ipairs(T or {}) do local k = mapa:perto(p, longe); if k then table.insert(r, mapa:pos(k)) end end; return r end
	L.mapa = mapa; L.casa = firme(L.casa, 44); L.descanso = firme(L.descanso, 34); local H = Territorio.novo(L); H.criar = function(e, p) return criar(H, e, p) end; for _, e in ipairs(L.grupo or C.grupo) do local s = criar(H, e, mapa:sorteio(rng)); s.lado = #H.membros % 2 == 0 and 1 or -1 end; H.pronta = true; for _, s in ipairs(H.membros) do H:assenta(s) end
	table.insert(casas, H); log("%s: %d celulas, %d animais, %d lugares de ninho", L.nome, #mapa.lista, #H.membros, #L.casa)
end
''')
t=corta(t,'Jogador.iniciar({ cfg','-- ------------------------------------------------------------------ relogio','''function M.iniciar(pac)
	pacote = pac; Vestir.usar(pac); Jogador.iniciar({ cfg = C, mods = mods, costas = costas, tema = TEMA, pacote = pac }); for _, p in ipairs(Players:GetPlayers()) do task.spawn(entrou, p) end; Players.PlayerAdded:Connect(entrou); Players.PlayerRemoving:Connect(function(p) D[p.UserId] = nil; Jogador.saiu(p) end)
	for _, l in ipairs(require(X.pasta.Lugares)(C)) do local ok, e = pcall(territorio, l); if not ok then warn("[" .. ID .. "] " .. tostring(e)) end; task.wait() end
	local t0 = os.clock(); local ruim = {}
	while N.ligado do
		for n, x in pairs(ninhos) do if x.some and os.clock() > x.some and not perto(x.c0, N.limpaDist) then ninhos[n] = nil; x.H.ninho = nil; n:Destroy() end end
		local k = 0; for _ in pairs(ninhos) do k += 1 end
		if k < 1 + math.floor(math.max(0, #Players:GetPlayers() - 1) / N.jogadoresPorNinho) then
			local L = {}; for _, H in ipairs(casas) do if not ruim[H] and not H.ninho and (H ~= ultimo or #casas == 1) and #H.casa > 0 and H:papel("mae") and (os.clock() - t0 < 60 or not perto(H.centro, 300)) then table.insert(L, H) end end
			if #L > 0 then local q = L[rng:NextInteger(1, #L)]; local ok, e = pcall(ninho, q); if not ok then warn("[" .. ID .. "] ninho: " .. tostring(e)) end; if not ok or not e then ruim[q] = true end end      -- lugar que nao serve sai da lista
		end
		task.wait(5)
	end
end

''')
t=troca(t,[('B.tras, B.frente, 7','B.tras, B.frente, 7')],'x')
# dentro de ninho() o nome B e o Refugio: renomeia
i=t.index('local function ninho(H)'); j=t.index('local function entrou(plr)'); q=t[i:j].replace('local B = biomas();','local BI = biomas();').replace('B.Ninhos','BI.Ninhos').replace('B.Ovo','BI.Ovo'); t=t[:i]+q+t[j:]
gravar(B+'Mundo.luau','-- Bichos_Mundo/Base/Mundo (28/12; nasceu do servidor do Escorpiao, ja testado): os territorios de uma especie, o ninho com o ovo (poucos ninhos, conforme o numero de jogadores), o relogio e os testes.\nreturn function(X)\n'+t.rstrip()+'\nreturn M\nend\n')
print('ok')
