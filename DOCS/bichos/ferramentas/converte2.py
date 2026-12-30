# 28/12: Companheiro e Jogador da base, a partir dos do Leao. Rodar uma vez; depois sao mantidos a mao.
import io, sys, re
sys.path.insert(0,'bichos/ferramentas')
src=io.open('bichos/ferramentas/converte.py',encoding='utf-8').read().split('# ---------------------------------------------------------------- Corpo')[0]; exec(src)
def corta(t,a,b,novo,nome):
    i=t.index(a); j=t.index(b,i); return t[:i]+novo+t[j:]
t=ler(L+'Companheiro.luau'); t=t[t.index('local Players'):]
t=troca(t,[
 ('local C = require(script.Parent.Config); local K = require(script.Parent.CfgJogador); local IA = require(script.Parent.IA); local Ef = require(script.Parent.Efeitos); local Obst','local C = X.C; local K = X.K; local B = C.corpo; local IA = X.pega("IA"); local Corpo = X.pega("Corpo"); local W = X.Poderes; local MEIO = (B.frente - B.tras) / 2; local Obst'),
 ('C[n].recarga','C.poderes[n].recarga'),
 ('self.est == "nasce" or os.clock() < (self.ignoraAte or 0) or not self:pode(a)','self.est == "nasce" or self.presoDe or os.clock() < (self.ignoraAte or 0) or not self:pode(a)'),
 ('function P:voltar() self.alvo = nil; self.sub = nil; self.sai0 = nil; if self.arrancando then self.arrancando = nil; self.m:SetAttribute("Arrancada", nil) end;','function P:voltar() if self.presoDe then self:soltar("fim") end; if self.ch then self:fimInvestida("parou") end; self.alvo = nil; self.sub = nil; self.sai0 = nil;'),
 ('local m = self.m; if self.c.salto then','local m = self.m; self:soltar("morreu"); self:largarPoder(); if self.c.salto then'),
 ('{ 5 + 13 * k, 9 + 18 * k, 14 + 26 * k }','{ 5 + MEIO * 1.03 * k, 9 + MEIO * 1.43 * k, 14 + MEIO * 2.06 * k }'),
 ('for _, f in ipairs({ 9, -8 }) do local g','for _, f in ipairs({ B.ff + 1, B.ft - 1.4 }) do local g'),
 ('for _, f in ipairs({ 11, 5, -1, -7 }) do ok = ok and Obst.livre(p + d * f * k + V(0, 1.4 + 6 * k, 0), 4 * k) end','for _, f in ipairs(B.circ) do ok = ok and Obst.livre(p + d * f[1] * k + V(0, 1.4 + B.boca[2] * 0.55 * k, 0), f[2] * k) end'),
 ('CFrame.new(0, 1.4 + 6.6 * k, 0), V(9 * k, 10 * k, 28 * k), lv)','CFrame.new(0, 1.4 + B.boca[2] * 0.58 * k, -(B.frente + B.tras) / 2 * k), V(2 * B.meia * k + 1, B.boca[2] * 0.95 * k, (B.frente - B.tras) * 1.08 * k), lv)'),
 ('local perto = 5 + 13 * k;','local perto = 5 + MEIO * 1.03 * k;'),
 ('and "RepousoRelaxado" or "Repouso"','and C.clipes and C.clipes.relaxado or "Repouso"'),
 ('elseif s.quieto > 26 then s:postura("Sentado")','elseif s.quieto > 26 and C.posturas.Sentado then s:postura("Sentado")'),
 ('c:agir(math.random() < 0.5 and "OlharEmVolta" or "Farejar", { trava = false, mistura = 0.35, solta = 0.4 }) end','if C.manias and #C.manias > 0 then c:agir(C.manias[math.random(#C.manias)], { trava = false, mistura = 0.35, solta = 0.4 }) end end'),
 ('c:agir("Farejar", { trava = true, mistura = 0.4, solta = 0.4 }) end','c:agir(C.clipes and C.clipes.carinho or C.manias[1], { trava = true, mistura = 0.4, solta = 0.4 }) end'),
 ('s.sub = "senta"; s:postura("Sentado")','s.sub = "senta"; s:postura(C.posturas.Sentado and "Sentado" or "Deitado")'),
 ('c:agir("Ameaca", { trava = true, vel = 1.1, mistura = 0.4 })','c:agir(C.clipes and C.clipes.primeiro or C.avisos[1], { trava = true, vel = 1.1, mistura = 0.4 })'),
 ('if e.corre and not c.nadando then v = s:corrida(v, reto and s.emb >= 1, dt) elseif s.arrancando then s:corrida(v, false, dt) end      -- Arrancada: correndo reto em campo aberto, enquanto houver energia\n\t\tc.giro = s.arrancando and 1.25 or 1.6;','if W.montado then v = W.montado(s, v, reto, dt) or v end; c.giro = W.giroMontado and W.giroMontado(s) or 1.6;'),
 ('else s.emb = 0; if s.arrancando then s:corrida(0, false, dt) end; if t','else s.emb = 0; if W.montado then W.montado(s, 0, false, dt) end; if t'),
 ('E.luta = IA.E.luta','E.luta = IA.E.luta; E.segura = IA.E.segura'),
 ('	local lt = m:GetAttribute("LentidaoAte"); self.c.fatorVel = lt and lt > agora() and 1 - math.clamp(m:GetAttribute("LentidaoControle") or 0, 0, 0.6) or 1\n','	self:relogio(dt)\n'),
 ('if self.arrancando and self.est ~= "luta" and self.est ~= "montado" then self.arrancando = nil; m:SetAttribute("Arrancada", nil) end; if self.est == "luta"','if self.est == "luta"'),
 ('g > 0.94 and (not nota','g > (aberto > 60 and 0.9 or 0.94) and (not nota'),
],'Companheiro')
t=corta(t,'function P:ajudar()','\n-- ------------------------------------------------------------------ defesa do dono','','Companheiro')
t=corta(t,'function P:pulo(dir)','function P:poder(n, dir)','','Companheiro')
t=corta(t,'	elseif n == "salto" then','end\n-- descansar, carinho','	elseif not C.poderes[n] or not self:pronto(n) or c.nadando and not C.poderes[n].agua then return false end\n	self.quer = typeof(dir) == "Vector3" and (dir * XZ).Magnitude or nil; return W.poder(self, n, dir, mov) == true      -- cada poder mora em Especies/<Id>/Poderes\n','Companheiro')
gravar(B+'Companheiro.luau',fabrica(t,'-- Bichos_Mundo/Base/Companheiro (28/12; copia do companheiro do Leao, ja testado): o animal do jogador. O mesmo corpo e os mesmos golpes do selvagem (IA), com outra cabeca: segue o dono, defende\n-- (regra 19), descansa, recebe carinho, carrega o dono e usa os poderes quando ele manda. Nunca comeca briga sozinho.\n','Companheiro'))
# ---------------------------------------------------------------- Jogador
t=ler(L+'Jogador.luau'); t=t[t.index('local RS, SSS'):]
t=troca(t,[
 ('local C = require(script.Parent.Config); local K = require(script.Parent.CfgJogador); local IA = require(script.Parent.IA); local Comp = require(script.Parent.Companheiro); local Corpo = require(script.Parent.Corpo); local Dados = require(script.Parent.Dados); local Vestir = require(script.Parent.Vestir)','local ID, C, K = X.id, X.C, X.K; local T, B = C.txt, C.corpo; local IA, Comp, Corpo, Dados, Vestir = X.pega("IA"), X.pega("Companheiro"), X.pega("Corpo"), X.pega("Dados"), X.pega("Vestir"); local Com = require(script.Parent.Comum)'),
 ('"[LeaoJogador] "','"[" .. ID .. "Jogador] "','*'),
 ('"LeaoJogador", RS)','ID .. "Jogador", RS)'),('"LeaoJogador_Dir"','ID .. "Jogador_Dir"'),('"Leao_DonoAtacado", SS)','ID .. "_DonoAtacado", SS)'),
 ('"OvoLeao"','"Ovo" .. ID','*'),('"OvoFugaLeao"','"OvoFuga" .. ID','*'),('"OvoLeaoFim"','"Ovo" .. ID .. "Fim"'),('"MeuLeao"','"Meu" .. ID','*'),('"NoLeao"','"No" .. ID','*'),
 ('s.m:SetAttribute("CorpoRaio", 5 * S)','s.m:SetAttribute("CorpoRaio", B.raio * S)'),('S >= 0.94 and "grande" or "medio"','S * B.comprimento > 34 and "gigante" or S * B.comprimento > 13 and "grande" or "medio"'),
 ('or p and p[2] or "dourado")','or p and p[2] or C.padroes[1][2])'),
 ('m.Name = "Leao_J" .. plr.UserId','m.Name = ID .. "_J" .. plr.UserId'),
 ('res = e.res, papel = "jogador"','res = e.res, esq = e.esq, papel = "jogador"'),
 ('CS:AddTag(m, "LeaoSelvagem")','CS:AddTag(m, ID .. "Selvagem")'),
 ('"Seu leão caiu"','T.seu .. " caiu"'),('"Desça do leão primeiro"','"Desça " .. T.do_ .. " primeiro"'),
 ('ipairs({ l * 8 - f * 4, -l * 8 - f * 4, l * 9 + f * 3, -l * 9 + f * 3, l * 13, -l * 13, f * 20 })','ipairs({ l * L0 - f * 4, -l * L0 - f * 4, l * (L0 + 1) + f * 3, -l * (L0 + 1) + f * 3, l * (L0 + 5), -l * (L0 + 5), f * (B.frente + 5) })'),
 ('local function assento(s)','local L0 = math.max(6, B.meia + 4)\nlocal function assento(s)'),
 ('w.Name = "SelaLeao"','w.Name = "SelaBicho"'),
 ('p = Bi.lugar(R, "planicies") until p or not R.Parent','p = Bi.lugar(R, C.refugio); if not p and C.refugio == "floresta" and not R:FindFirstChild("CercaClareira") and R.PrimaryPart then p = R.PrimaryPart.Position end until p or not R.Parent      -- na Floresta (a do centro) nao ha ponto marcado: vale quando a clareira ja abriu'),
 ('"NinhoDoLeao"','"NinhoDo" .. ID','*'),('p = lugarVago(p) or p + V(38, 0, 0)','p = lugarVago(p, R) or p + V(38, 0, 0)'),
 ('Bi.Ninhos.temas.Leao = H.tema; local m = Bi.Ninhos.selvagem(R, p, "Leao", 1, "palha")','Bi.Ninhos.temas[ID] = H.tema; local m = Bi.Ninhos.selvagem(R, p, ID, 1, "palha")'),
 ('if Bi.recem(R, "planicies")','if Bi.recem(R, C.refugio)'),
 ('pr.ObjectText = "Ninho do leão"','pr.ObjectText = "Ninho " .. T.do_'),
 ('Bi.Ovo.novo(a.m, a.centro, "leao", uid, 0.4)','Bi.Ovo.novo(a.m, a.centro, C.choco, uid, 0.4)'),
 ('"Cobrir com palha"','C.cuidar or "Cobrir com palha"'),
 ('local function lugarVago(p)','local function lugarVago(p, R)'),
 ('for _, d in ipairs({ 34, 40, 46, 52 }) do','for _, d in ipairs(C.refugio == "floresta" and { 60, 72, 84, 96, 48 } or { 34, 40, 46, 52, 58 }) do'),
 ('and (acao == "basico" or acao == "salto" or acao == "garra" or acao == "rugido") then','and (acao == "basico" or C.poderes[acao]) then'),
 ('if (acao == "salto" or acao == "garra" or acao == "basico") and type(x)','if type(x)'),
 ('math.abs(x) <= 80 and math.abs(z) <= 80','math.abs(x) <= 90 and math.abs(z) <= 90'),
 ('and acao == "salto" and s:pronto("salto") and s.c:livre()','and C.poderes[acao] and C.poderes[acao].salta and s:pronto(acao) and s.c:livre()'),
 ('for _, n in ipairs({ "Lobo_DonoAtacado", "Crocodilo_DonoAtacado", "Dragao_DonoAtacado", "Basilisco_DonoAtacado", "Bufalo_DonoAtacado", "Escorpiao_DonoAtacado" }) do task.spawn','for _, n in ipairs(Com.AVISOS) do if n ~= ID .. "_DonoAtacado" then task.spawn'),
 ('if e then e.Event:Connect(ameaca) end end) end\n','if e then e.Event:Connect(ameaca) end end) end end\n'),
 ('"Leao_Retrato"','ID .. "_Retrato"','*'),('ipairs({ "dourado", "bronze", "areia", "lendario" })','ipairs(chaves)'),
 ('	do local f = RS:FindFirstChild(','	do local chaves = { "lendario" }; for i, q in ipairs(C.padroes) do table.insert(chaves, i, q[2]) end; local f = RS:FindFirstChild('),
 (':FindFirstChild("Leao_Pacote")',':FindFirstChild(C.pacote)'),
 ('if s.carona then return false, "Desça','if s.carona then return false, "Desça') ,
],'Jogador')
gravar(B+'Jogador.luau',fabrica(t,'-- Bichos_Mundo/Base/Jogador (28/12; copia do jogador do Leao, ja testado): o ovo levado choca na regiao do Refugio e vira o animal do jogador. Cresce em idades, segue e defende o dono (regra 19),\n-- e montado desde o Adulto e obedece aos poderes. Um de cada especie por jogador. Quem cai volta a descansar no Refugio. Tudo decidido aqui; a tela so pede.\n-- Atributos no jogador: Ovo<Id>, Meu<Id> (json do cartao). No animal: DonoUserId, Estagio, IdadeNome, PodeMontar, Pronto_<poder> (hora em que volta), Energia.\n','Jogador'))
print('ok'); 
for f in ('Companheiro','Jogador'):
    for i,l in enumerate(ler(B+f+'.luau').split('\n')):
        if re.search(r'[Ll]e[aã]o|planicies|garra|rugido|"salto"',l): print(f,i+1,l[:200])
