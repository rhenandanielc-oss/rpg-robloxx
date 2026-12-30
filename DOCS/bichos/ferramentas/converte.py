# 28/12: gera a base unica dos animais novos a partir do codigo ja testado do Leao. Rodar uma vez; depois os arquivos da base sao mantidos a mao.
import io, os, sys
L='leao/src/servidor/Leao_Mundo/'; B='bichos/src/servidor/Bichos_Mundo/Base/'
def ler(p): return io.open(p,encoding='utf-8',newline='').read().replace('\r\n','\n')
def gravar(p,t): io.open(p,'w',encoding='utf-8',newline='\n').write(t)
def troca(t,pares,nome):
    for a,b,*n in pares:
        q=t.count(a); quer=n[0] if n else 1
        if q==0 or (quer!='*' and q!=quer): print('!!',nome,q,'x',quer,':',a[:110]); sys.exit(1)
        t=t.replace(a,b)
    return t
def fabrica(t,cab,nome):      # tudo dentro de "return function(X) ... end": uma copia do modulo para cada especie
    i=t.rstrip().rfind('\nreturn '); return cab+'return function(X)\n'+t[:i].rstrip()+t[i:].rstrip()+'\nend\n'
# ---------------------------------------------------------------- Corpo
t=ler(L+'Corpo.luau'); t=t[t.index('local Players'):]
t=troca(t,[
 ('local C = require(script.Parent.Config); local Obst','local C = X.C; local B = C.corpo; local Com = require(script.Parent.Comum); local cx, hx, lx = B.comp or 1, B.alto or 1, B.larg or 1; local Obst'),
 ('-- circulos do corpo do adulto: {para a frente do raiz, raio}\nlocal CIRC = { { 12.4, 2.5 }, { 9.4, 4 }, { 6, 4.4 }, { 2.4, 3.6 }, { -1.2, 3.2 }, { -4.6, 3.6 }, { -7.4, 2.9 } }\nM.CIRC = CIRC; M.FRENTE, M.TRAS = 14.9, -10.3\n','local CIRC = B.circ; M.CIRC = CIRC; M.FRENTE, M.TRAS = B.frente, B.tras      -- circulos do corpo do adulto: {para a frente do raiz, raio}\n'),
 ('local proprios = setmetatable({}, { __mode = "k" })                        -- [modelo] = corpo: todos os leaos (nunca sao chao uns dos outros)','local proprios = Com.corpos                                               -- [modelo] = corpo: todos os animais desta base (nunca sao chao uns dos outros)'),
 ('local CALADO = 11.3; M.CALADO = CALADO','local CALADO = B.calado; M.CALADO = CALADO'),
 ('self:frente() * 14.4 * self.k + V(0, 11.5 * self.k, 0)','self:frente() * B.boca[1] * self.k + V(0, B.boca[2] * self.k, 0)'),
 ('function M:segura(m) return m ~= self.come end','function M:solido(sim) for _, p in ipairs(self.caixas) do p.CanCollide = sim end end      -- na investida ele passa pelas pessoas que joga para o lado\nfunction M:segura(m) if m == self.come then return false end; if not self.emCarga then return true end; local p = m:GetAttribute("Porte"); return not self.emCarga[m] and (p == "grande" or p == "gigante" or p == "colossal") end'),
 ('ch ~= s.carona and (h.Position - p).Magnitude < 30','ch ~= s.carona and ch ~= s.come and not s.emCarga and t > (s.passou or 0) and (h.Position - p).Magnitude < 30'),
 ('CS:GetTagged("NinhoLeao")','CS:GetTagged("Ninho" .. X.id)'),
 ('local o = self.pos + V(0, 7.5 * K, 0); if bate(o + d * 4 * K, o + v, 3.2 * K)','local o = self.pos + V(0, 7.5 * hx * K, 0); if bate(o + d * 4 * cx * K, o + v, 3.2 * lx * K)'),
 ('local r = 3.6 * s.k; for','local r = 3.6 * lx * s.k; for'),
 ('t < alc + 7 * s.k + o[2]','t < alc + 7 * cx * s.k + o[2]'),
 ('self:frente() * 3 * K + V(0, math.max(2, 7 * K), 0)','self:frente() * 3 * cx * K + V(0, math.max(2, 7 * hx * K), 0)'),
 ('o + d * alcance, 3.4 * K, solta)','o + d * alcance, 3.4 * lx * K, solta)'),
 ('self.pos + d * (6 * K + alcance * k)','self.pos + d * (6 * cx * K + alcance * k)'),
 ('local ESFERAS = { { 6, 3.4, 7.2 }, { 11.4, 2.5, 9 }, { -5.4, 3.1, 7 } }        -- {frente, raio, altura}','local ESFERAS = B.esferas; local PB = 1e9; for _, e in ipairs(ESFERAS) do PB = math.min(PB, e[3] - e[2]) end; PB -= 0.5        -- {frente, raio, altura}; PB = o ponto mais baixo delas'),
 ('local n0 = self.pos + fr * 9 * K + V(0, 8 * K + math.max(0, 2.2 - 3.3 * K), 0)','local n0 = self.pos + fr * 9 * cx * K + V(0, 8 * hx * K + math.max(0, 2.2 - PB * K), 0)'),
 ('n0 + fr * 4.5 * K, 2.7 * K)','n0 + fr * 4.5 * cx * K, 2.7 * lx * K)'),
 ('n0 + fr * 8 * K, 2.6 * K) or fixo(self, fr, 17)','n0 + fr * 8 * cx * K, 2.6 * lx * K) or fixo(self, fr, 17 * cx)'),
 ('vq = self.alvoVel * (self.fatorVel or 1) * (self.animo or 1); local e = math.abs(dif(self.yaw, quer)); vq *= e > 1.9 and 0.2 or e > 1.1 and 0.5 or e > 0.6 and 0.8 or 1','vq = self.alvoVel * (self.fatorVel or 1) * (self.animo or 1); local e = math.abs(dif(self.yaw, quer)); if not self.emCarga then vq *= e > 1.9 and 0.2 or e > 1.1 and 0.5 or e > 0.6 and 0.8 or 1 end'),
 ('if self.w ~= 0 and #self.viz > 0 then','if self.w ~= 0 and #self.viz > 0 and not self.emCarga then'),
 ('-- esquiva: escorrega para o lado','-- esquiva: escorrega para o lado\n\tlocal lv = self.leva; if lv then lv.t -= dt; if lv.t <= 0 then self.leva = nil else novo += lv.v * dt; self.assentou = nil end end      -- empurrado ou puxado por um poder'),
 ('local alt = math.max(0, 2.2 - 3.3 * K)','local alt = math.max(0, 2.2 - PB * K)'),
 ('if h then parou = true; local n','if h then parou = true; if self.emCarga and c[1] > 0 then self.trombou = true end; local n'),
 ('bate(self.pos + d0 * 11.4 * K + V(0, 9 * K + alt, 0), self.pos + d0 * (11.7 * K + self.vel * dt) + V(0, 9 * K + alt, 0), 2.5 * K)','bate(self.pos + d0 * 11.4 * cx * K + V(0, 9 * hx * K + alt, 0), self.pos + d0 * (11.7 * cx * K + self.vel * dt) + V(0, 9 * hx * K + alt, 0), 2.5 * lx * K)'),
 ('local FF, FT = 8, -6.6;','local FF, FT = B.ff, B.ft;'),
 ('self:nivel(novo + lt * 2.4 * K, 5, 12), self:nivel(novo - lt * 2.4 * K, 5, 12)','self:nivel(novo + lt * B.lado * K, 5, 12), self:nivel(novo - lt * B.lado * K, 5, 12)'),
 ('(self.vel < 0 and -11 or 8) * K','(self.vel < 0 and -11 or 8) * cx * K'),
 ('local ld = lt * 4.8 * K +','local ld = lt * 2 * B.lado * K +'),
 ('self.vel *= math.max(0, 1 - 6 * dt); parou = true; self.semChao','self.vel *= math.max(0, 1 - 6 * dt); parou = true; if self.emCarga then self.trombou = true end; self.semChao'),
 ('if self.vel > 4 then local real','if self.vel > 4 and not self.emCarga then local real'),
 ('for _, f in ipairs({ 8, -6.6 }) do local g = M.chao(q + dir * f * K','for _, f in ipairs({ B.ff, B.ft }) do local g = M.chao(q + dir * f * K'),
 ('self.pos + V(0, 9 * K, 0), q + V(0, 9 * K, 0); local m = a:Lerp(b, 0.5) + V(0, 6 * K, 0); if bate(a, m, 3 * K) or bate(m, b, 3 * K)','self.pos + V(0, 9 * hx * K, 0), q + V(0, 9 * hx * K, 0); local m = a:Lerp(b, 0.5) + V(0, 6 * K, 0); if bate(a, m, 3 * lx * K) or bate(m, b, 3 * lx * K)'),
 ('not bate(self.pos + V(0, 8 * K, 0), q + self:frente() * 13 * K + V(0, 8 * K, 0), 2.4 * K)','not bate(self.pos + V(0, 8 * hx * K, 0), q + self:frente() * 13 * cx * K + V(0, 8 * hx * K, 0), 2.4 * lx * K)'),
 ('M.chao(self.pos + d * 8 * K, 6, 13), M.chao(self.pos - d * 6.6 * K, 6, 13)','M.chao(self.pos + d * B.ff * K, 6, 13), M.chao(self.pos + d * B.ft * K, 6, 13)'),
 ('M.chao(self.pos + V(-d.Z, 0, d.X) * 2.4 * K, 5, 12), M.chao(self.pos - V(-d.Z, 0, d.X) * 2.4 * K, 5, 12)','M.chao(self.pos + V(-d.Z, 0, d.X) * B.lado * K, 5, 12), M.chao(self.pos - V(-d.Z, 0, d.X) * B.lado * K, 5, 12)'),
 ('local fr = d * 14.6 * K +','local fr = d * (B.ff - B.ft) * K +'),
 ('local ld = V(-d.Z, 0, d.X) * 4.8 * K +','local ld = V(-d.Z, 0, d.X) * 2 * B.lado * K +'),
 ('(a - b) * (6.6 / 14.6)','(a - b) * (-B.ft / (B.ff - B.ft))'),
 ('-- ------------------------------------------------------------------ Salto: o movimento sai do chao em 0,66 e pousa em 1,65 s; a altura (7 studs) ja esta nele, aqui vai o avanco\nlocal SAI, CAI, ACABA = 0.66, 1.65, 2.6','-- ------------------------------------------------------------------ Salto: a altura ja esta no movimento (ou em B.salto.alto); aqui vai o avanco. sai/cai/acaba = s do movimento\nlocal PULO = B.salto or { sai = 0.66, cai = 1.65, acaba = 2.6, clipe = "Salto" }; local SAI, CAI, ACABA = PULO.sai, PULO.cai, PULO.acaba'),
 ('local f = self:faixa("Salto"); if f','local f = self:faixa(PULO.clipe or "Salto"); if f'),
 ('self.pos = s.de:Lerp(s.p, u); local v','self.pos = s.de:Lerp(s.p, u) + V(0, (PULO.alto or 0) * K * 4 * u * (1 - u), 0); local v'),
],'Corpo')
i=t.index('function M:marcha(K)'); j=t.index('-- ------------------------------------------------------------------ Salto')
t=t[:i]+'''function M:marcha(K)                                                         -- clipe da vez (C.passos: do mais lento ao mais rapido), com uma folga entre um e outro para nao ficar trocando
	if self.postura then return end; local v, av = self.vel, math.abs(self.vel); local lim = K < 0.95 and 1 / math.sqrt(K) or 1; local N = C.clipes or {}; local L = C.passos
	if self.nadando then if av < 0.7 then self:locomover(N.nadoParado or "NadoParado", 1, 0.45) else self:locomover(N.nado or "Nado", math.clamp(av / (C.velNada * K), 0.7, 2.4 * lim), 0.4) end self.passada = nil return end
	if self.emCarga and N.carga then self.passada = #L; self:locomover(N.carga, math.clamp(av / ((C.velCarga or 29) * K), 0.55, 1.5 * lim), 0.2) return end
	if self.presa and N.arrasta then self:locomover(N.arrasta, av > 0.3 and math.clamp(av / (C.velAnda * K), 0.4, 1.4) or 0.02, 0.3) return end
	if v < -0.3 then self:locomover(L[1].clipe, math.clamp(v / (L[1].v * K), -1.3 * lim, -0.4)); self.passada = nil return end
	if self.modo == "furtivo" and N.furtivo and av < 11 * K then if av > 0.25 then self:locomover(N.furtivo, math.clamp(av / (C.velFurtivo * K), 0.5, 2 * lim), 0.45) else self:locomover(N.furtivo, 0.02, 0.45) end; self.passada = nil return end      -- parado no meio do bote: fica abaixado
	if self.modo == "fortaleza" and N.fortaleza then self:locomover(av > 0.3 and N.fortaleza[2] or N.fortaleza[1], av > 0.3 and math.clamp(av / (C.velFortaleza * K), 0.6, 1.8) or 1, 0.3); self.passada = nil return end
	local q = self.passada or 0; local n = 0; for i, p in ipairs(L) do if av > (q >= i and p.sai or p.entra) * (i == 1 and 1 or K) then n = i end end
	if n > 0 then self.passada = n; local p = L[n]; self:locomover(p.clipe, math.clamp(av / (p.v * K), p.min or 0.55, (p.max or 1.45) * lim), p.mistura or 0.32)
	elseif math.abs(self.w) > 0.12 then self.passada = nil; self:locomover(self.w > 0 and "VirarE" or "VirarD", math.clamp(math.abs(self.w) / math.rad(C.velVira or 50), 0.5, 1.7), 0.3)
	else self.passada = nil; self:locomover(self.calmo or "Repouso", 1, 0.6) end
end

'''+t[j:]
gravar(B+'Corpo.luau',fabrica(t,'-- Bichos_Mundo/Base/Corpo (28/12; nasceu do corpo do Leao, ja testado): anda sobre o chao, nao atravessa nada (arvore, pedra, objeto, animal, jogador), nada com a cabeca de fora, salta,\n-- investe e escolhe o clipe pela velocidade. O raiz fica ancorado. k = tamanho em relacao ao adulto (1). As medidas de cada especie estao em Config.corpo.\n','Corpo'))
# ---------------------------------------------------------------- Mapa, Dados, Vestir, Casa
t=ler(L+'Mapa.luau'); t=troca(t[t.index('local C = require'):],[('local C = require(script.Parent.Config);','local C = X.C;')],'Mapa')
e=ler('escorpiao/src/servidor/Escorpiao_Mundo/Mapa.luau'); t=troca(e[e.index('local C = require'):],[('local C = require(script.Parent.Config);','local C = X.C;')],'MapaE')
gravar(B+'Mapa.luau',fabrica(t,'-- Bichos_Mundo/Base/Mapa (28/12; copia do Leao e do Escorpiao): onde a especie consegue andar no territorio. Grade de 14 studs feita uma vez; fica so o pedaco ligado maior (com mais chao mole).\n','Mapa'))
t=ler(L+'Dados.luau'); t=t[t.index('local DSS'):]
t=troca(t,[('M.nome = "LeaoJogador_v1"','M.nome = X.id .. "Jogador_v1"'),('"[LeaoDados] ','"[" .. X.id .. "Dados] ','*')],'Dados')
gravar(B+'Dados.luau',fabrica(t,'-- Bichos_Mundo/Base/Dados (28/12; copia do modulo do Basilisco, dos dragoes e do Leao, ja testado). ovo/ovoFim/cuidado = ovo; bicho = {nasc, bonus, vida, caido}; fora = anda com o dono.\n','Dados'))
t=ler(L+'Vestir.luau'); t=t[t.index('local C = require'):]
t=troca(t,[('local C = require(script.Parent.Config);','local C = X.C;'),('pacote.Cores["dourado" .. fil]','pacote.Cores:FindFirstChild(C.padroes[1][2] .. fil) or pacote.Cores[C.padroes[1][2]]'),
 ('local sa = pacote.Cores:FindFirstChild(chave .. fil) or','local sa = pacote.Cores:FindFirstChild(chave .. fil) or pacote.Cores:FindFirstChild(chave) or'),
 ('local n = sa:Clone(); n.Name = "Pele"; n.Parent = q','local parte = pacote.Cores:FindFirstChild(chave .. fil .. "@" .. q.Name) or pacote.Cores:FindFirstChild(chave .. "@" .. q.Name) or sa; local n = parte:Clone(); n.Name = "Pele"; n.Parent = q')],'Vestir')
gravar(B+'Vestir.luau',fabrica(t,'-- Bichos_Mundo/Base/Vestir (28/12): tira do pacote o corpo da idade, no tamanho e na cor certos. Cores = SurfaceAppearance em <Id>_Pacote.Cores: <cor>, <cor>_filhote ou, se cada malha tem a sua\n-- pintura, <cor>@<NomeDaMalha>. So aparencia.\n','Vestir'))
print('ok')
