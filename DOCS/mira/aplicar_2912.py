# aplica a mira nos animais (tudo ou nada). Guarda o original em DOCS/mira/antes_2912
import os,shutil
R='DOCS/'; T={}
def ed(p,*pares):
    s=open(p,encoding='utf-8',newline='').read(); o=s
    for a,b in pares:
        assert s.count(a)==1,(p,s.count(a),a[:90]); s=s.replace(a,b)
    T[p]=(o,s)
REQ=' local Mira = require(game:GetService("ServerScriptService"):WaitForChild("MiraAnimais"))'
U='local U = IA.util; local agora, dono, raizDe, vivo = U.agora, U.dono, U.raizDe, U.vivo'
MIRA='local c = self.c; local f = c:frente(); local d = typeof(dir)'
def mira(mel): return ('local T = Mira.alvo(self); if T then dir = raizDe(T).Position - self.c.pos end; '+MIRA)
DMOV='local d = e and t - e.t < 0.7 and e.dir or Vector3.zero'
GIRA=DMOV+'; d = Mira.guiar(s, d)'
GUARDA='-- parado, gira para onde o dono mira'
def linhaVira(cond): return 'if typeof(dir) == "Vector3" and (dir * XZ).Magnitude > 0.1 and '+cond+' then self.viraPara = c.pos + (dir * XZ).Unit * 40; self.viraAte = os.clock() + 0.9 end      '+GUARDA
def pede(teste,bas): return 'if %s then local a, espera = Mira.pedir(self, n, n == "%s"); if espera then return true end; dir = a and raizDe(a).Position - c.pos or nil end      -- 29/12: com a mira travada, segue a mira; sem ela, ataca a frente'%(teste,bas)
FIMMEL='end end end; '
b=R+'bichos/src/servidor/Bichos_Mundo/Base/Companheiro.luau'
ed(b,(U,U+';'+REQ+'\nlocal LIVRE = {}; do local D = require(game:GetService("ReplicatedStorage"):WaitForChild("Bichos_Dados"))[X.id]; for _, p in ipairs(D and D.poderes or {}) do if p.livre then LIVRE[p.id] = true end end end      -- poderes em volta de si: nao usam mira'),
 (MIRA,mira(0)),('self.mirado = mel; return d, mel','mel = T or mel; self.mirado = mel; return d, mel'),(DMOV,GIRA),
 (linhaVira('(C.mar or not c.nadando)'),'if n == "basico" or C.poderes[n] and not LIVRE[n] and self:pronto(n) and not (W.repete and n == "abissal") then local a, espera = Mira.pedir(self, n, n == "basico"); if espera then return true end; dir = a and raizDe(a).Position - c.pos or nil end      -- 29/12: com a mira travada, segue a mira; sem ela, ataca a frente'))
l=R+'leao/src/servidor/Leao_Mundo/Companheiro.luau'
ed(l,(U,U+';'+REQ),(MIRA,mira(0)),('self.mirado = mel; return d, mel','mel = T or mel; self.mirado = mel; return d, mel'),(DMOV,GIRA),
 (linhaVira('not c.nadando'),pede('n == "basico" or (n == "salto" or n == "garra") and self:pronto(n)','basico')))
f=R+'bufalo/src/servidor/Bufalo_Mundo/Companheiro.luau'
ed(f,(U,U+';'+REQ),(MIRA,mira(0)),('end end end; return d, mel','end end end; return d, T or mel'),(DMOV,GIRA),
 (linhaVira('not c.nadando'),pede('n == "chifrada" or (n == "carga" or n == "pisoteio") and self:pronto(n)','chifrada')))
e=R+'escorpiao/src/servidor/Escorpiao_Mundo/Companheiro.luau'
ed(e,(U,U+';'+REQ),(MIRA,mira(0)),('end end end; return d, mel','end end end; return d, T or mel'),
 ('c.direto = true; if s.tonto then','c.direto = true; local T = os.clock() < (s.miraAte or 0) and Mira.alvo(s) or nil; if T and s.mirando then s.mirando = raizDe(T).Position end; if s.tonto then'),
 (DMOV+'; if d.Magnitude < 0.1 then s.emb = 0; c:parar() return end; local o = e.olha or c:frente()',DMOV+'; if T then Mira.guiar(s, d) end; if d.Magnitude < 0.1 then s.emb = 0; c:parar(T and raizDe(T).Position) return end; local o = e.olha or c:frente(); if T then local v = (raizDe(T).Position - c.pos) * XZ; if v.Magnitude > 2 then o = v.Unit end end      -- mira travada: durante o golpe ele encara o alvo\n\t'),
 ('local mov = math.abs(c.vel) + math.abs(c.lat or 0) > 3\n','local mov = math.abs(c.vel) + math.abs(c.lat or 0) > 3\n\t'+pede('n == "basico" or (n == "ferrao" or n == "pincas") and self:pronto(n)','basico')+'\n'))
s=R+'basilisco/src/servidor/Basilisco_Mundo/Companheiro.luau'
ed(s,(U,U+';'+REQ),(DMOV,GIRA),('* (c.nadando and 1 or c.k)) else c:parar() end\nend\nE.luta','* (c.nadando and 1 or c.k)) else c:parar(t < (s.viraAte or 0) and s.viraPara or nil) end\nend\nE.luta'),
 ('nota = a, d end end\n\tlocal d0 = c:frente()','nota = a, d end end\n\tlocal T = Mira.alvo(self); if T and (raizDe(T).Position - c.pos).Magnitude < 26 * c.k + U.raioDe(T) then mel, nota = T, ((U.ponto(T, b) - b) * XZ).Magnitude - U.raioDe(T) end      -- 29/12: a mira manda\n\tlocal d0 = c:frente()'),
 ('and (not n or v < n) then alvo, n = a, v end end','and (not n or a == T or alvo ~= T and v < n) then alvo, n = a, v end end'),
 ('if n == "mordida" then return self:mordida()','if (n == "mordida" or n == "olhar" and self:pronto("olhar")) and not self.anel and self.c:livre() then local _, espera = Mira.pedir(self, n, n == "mordida"); if espera then return true end end      -- 29/12: com a mira travada vira para o alvo antes; sem ela, a frente\n\tif n == "mordida" then return self:mordida()'))
NOVO='local function usar(id) if M and M.pronto then pedir(id) end end      -- 29/12: sem mira travada o animal ataca a frente; com ela (Mira_Cliente) o servidor sabe o alvo'
import re
for p in ['bichos/src/cliente/Bichos','leao/src/cliente/Leao','escorpiao/src/cliente/Escorpiao','bufalo/src/cliente/Bufalo']:
    p=R+p+'_Jogador.client.luau'; q=open(p,encoding='utf-8',newline='').read(); o=q
    L=q.split('\n'); i=next(k for k,x in enumerate(L) if re.match(r'\s*local function mira\(\)',x)); j=next(k for k,x in enumerate(L) if re.match(r'\s*local function usar\(id\)',x)); assert 3<j-i<10,(p,i,j)
    ind=re.match(r'\s*',L[i]).group(0); L[i:j+1]=[ind+NOVO]; T[p]=(o,'\n'.join(L))
C='BLENDER/Criaturas/Crocodilo_Primordial_Ref/studio/PoderesTeste.luau'
ed(C,('local function presaNoCone()\n','local MiraAn = game:GetService("ServerScriptService"):FindFirstChild("MiraAnimais"); MiraAn = MiraAn and require(MiraAn)\nlocal function alvoDaMira() local a = MiraAn and mont.plr and mont.fase == "montado" and MiraAn.de(mont.plr); return a and alvoValido(a) and centro(a) and a or nil end   -- 29/12 regra do usuario: com a mira travada os golpes seguem a mira; sem ela, a frente\nM.alvoDaMira = alvoDaMira\nlocal function presaNoCone()\n'),
 ('and (not dm or d < dm) then melhor, dm = a, d end\n\t\tend\n\tend\n\treturn melhor, dm\nend\nfunction M.poderMontado','and (not dm or d < dm) then melhor, dm = a, d end\n\t\t\tif a == T0 and d <= MC.poder_alcance and ang <= MC.poder_cone then return a, d end\n\t\tend\n\tend\n\treturn melhor, dm\nend\nfunction M.poderMontado'),
 ('local ori = cab - frente * MC.poder_recuo ','local T0 = alvoDaMira(); local ori = cab - frente * MC.poder_recuo '),
 ('if plano.Magnitude <= dm and ang <= CFG.Submersao.cone then melhor, dm = a, plano.Magnitude end','if a == T0 and plano.Magnitude <= CFG.Submersao.deteccao and ang <= CFG.Submersao.cone then return a, plano.Magnitude end\n\t\t\t\tif plano.Magnitude <= dm and ang <= CFG.Submersao.cone then melhor, dm = a, plano.Magnitude end'),
 ('	local melhor, dm = nil, CFG.Submersao.deteccao\n','	local melhor, dm = nil, CFG.Submersao.deteccao; local T0 = M.alvoDaMira and M.alvoDaMira()   -- 29/12\n'),
 ('	local alvoE, dAlvo\n','	local alvoE, dAlvo; local T0 = M.alvoDaMira and M.alvoDaMira()   -- 29/12\n'),
 ('if ang <= G.cone and d <= G.distancia and (not dAlvo or d < dAlvo) then alvoE, dAlvo = a, d end','if ang <= G.cone and d <= G.distancia and (a == T0 or alvoE ~= T0 or not alvoE) and (a == T0 or not dAlvo or d < dAlvo) then alvoE, dAlvo = a, d end'),
 ('	local cena = mont.naAgua and "agua" or "terra"\n	if nome == "agarrao" then\n','	do local T0 = nome ~= "submersao" and alvoDaMira()                    -- 29/12: de lado para o alvo da mira = vira primeiro (o controle montado gira o corpo) e o golpe sai quando encarar\n		local function fora() local l = modelo:GetPivot():PointToObjectSpace(centro(T0)); return math.deg(math.abs(math.atan2(-l.X, -l.Z))), math.sqrt(l.X * l.X + l.Z * l.Z) end\n		if T0 then local ang, d = fora(); if d < 60 and ang > MC.poder_cone * 0.6 then local lim = os.clock() + 2.5; mont.miraGiro = T0\n			while os.clock() < lim do RS.Heartbeat:Wait(); if mont.fase ~= "montado" or est.poder or alvoDaMira() ~= T0 then mont.miraGiro = nil; return "cancelado" end; if fora() <= MC.poder_cone * 0.6 then break end end; mont.miraGiro = nil end end end\n	local cena = mont.naAgua and "agua" or "terra"\n	if nome == "agarrao" then\n'),
 ('	local dir = mont.dir\n','	local dir = mont.dir; if mont.miraGiro and mont.miraGiro.Parent then local v = (mont.miraGiro:GetPivot().Position - modelo:GetPivot().Position) * Vector3.new(1, 0, 1); if v.Magnitude > 1 then dir = v.Unit end end   -- 29/12 mira travada\n'))
for p,(o,n) in T.items():
    q='DOCS/mira/antes_2912/'+os.path.basename(os.path.dirname(p) if 'Companheiro' in p else 'c')+'_'+os.path.basename(p)
    if not os.path.exists(q): open(q,'w',encoding='utf-8',newline='').write(o)
    open(p,'w',encoding='utf-8',newline='').write(n); print(os.path.basename(p),len(o.encode()),len(n.encode()))
