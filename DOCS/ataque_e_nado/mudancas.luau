return {
{"Bufalo_Mundo/Manada","bufalo/src/servidor",{
{"function H:olhos(dt) ","function H:risco(a, d) if C.soNinho and (Players:GetPlayerFromCharacter(a) or (a:GetAttribute(\"DonoUserId\") or 0) ~= 0) then return self.ninho and plano(self.ninho.c0, U.raizDe(a).Position) or 1e9 end; return d end      -- 29/12 (usuario): so ataca perto do ninho ou se apanhar; longe dele so olha\nfunction H:olhos(dt) "},
{"local cal = a and Players","if a then d = self:risco(a, d) end; local cal = a and Players"},
}},
{"Bufalo_Mundo/Config","bufalo/src/servidor",{{"	ve = 88, avisa","	soNinho = true, ve = 88, avisa"}}},
{"Bufalo_Mundo/IA","bufalo/src/servidor",{
{"c.nada = caca or s.comp or s.longeCasa or nil","c.nada = true"},
{"or c.boia then s:voltar() return end end","or c.boia and not c.nada then s:voltar() return end end"},
{"if not caca and not s.comp then local _, y","if not c.nada then local _, y"},
{"local vm = caca and (c.nadando and C.roubo.nadar or C.roubo.correr) or C.correr","local vm = c.nadando and C.roubo.nadar or caca and C.roubo.correr or C.correr"},
}},
{"Leao_Mundo/IA","leao/src/servidor",{
{"c.nada = caca or s.comp or s.longeCasa or nil","c.nada = true"},
{"> C.calma or c.boia) then","> C.calma or c.boia and not c.nada) then"},
{"if not caca and not s.comp then local _, y","if not c.nada then local _, y"},
}},
{"Basilisco_Mundo/IA","basilisco/src/servidor",{
{"c.nada = caca or s.comp or nil; c.caca","c.nada = true; if c.nadando and not s.comp then s.nadou = true end; c.caca"},
{"self.longeCasa = self.mae and self.c:na() or nil","self.longeCasa = (self.nadou or self.mae and self:cacando()) and true or nil; self.nadou = nil"},
{"c.boia and not caca and not s.comp then s:voltar()","c.boia and not c.nada then s:voltar()"},
{"ok == false and fundo and not caca and not s.comp then","ok == false and fundo and not c.nada then"},
{"math.min(caca and (c.nadando and C.roubo.nadar or C.roubo.correr) or C.correr,","math.min(c.nadando and C.roubo.nadar or caca and C.roubo.correr or C.correr,"},
}},
{"Bichos_Mundo/Base/Territorio","bichos/src/servidor",{
{"function H:intruso(s) ","function H:risco(s, a, d) if C.soNinho and (a:FindFirstChildOfClass(\"Humanoid\") or U.dono(a)) then return self.ninho and s.papel == \"mae\" and plano(self.ninho.c0, U.raizDe(a).Position) or 1e9 end; return d end      -- 29/12 (usuario): so ataca perto do ninho ou se apanhar; longe dele so olha\nfunction H:intruso(s) "},
{"if a and a ~= s.alvo and s.papel == \"mae\" and self.ninho and d < C.ninho.ataca and","if a and a ~= s.alvo and s.papel == \"mae\" and self.ninho and self:risco(s, a, d) < C.ninho.ataca and"},
{"d = self:distancia(s, x); local _, av","d = self:risco(s, x, self:distancia(s, x)); local _, av"},
{"if d < av then s:avisar(a) return end","if self:risco(s, a, d) < av then s:avisar(a) return end"},
}},
{"Bichos_Mundo/Base/IA","bichos/src/servidor",{
{"if H then c.nada = fuga and C.nadaAtras ~= false or nil; c.caca = c.nada end","if H then local sabe = C.nadaAtras ~= false; c.nada = sabe and (fuga or not C.mar) or nil; c.caca = sabe and fuga or nil; if c.nadando and not C.mar then s.nadou = true end end"},
{"or d) > C.calma or c.boia) then","or d) > C.calma or c.boia and not c.nada) then"},
{"if not fuga and not s.comp then local _, y","if not fuga and not s.comp and not c.nada then local _, y"},
{"if c.nadando and fuga then vm","if c.nadando and (fuga or H and not C.mar) then vm"},
{"self.c.come = nil; self.c.nada = nil; self.c.caca = nil","self.c.come = nil; self.c.nada = self.nadou or nil; self.tNada = self.nadou and os.clock() + 45 or nil; self.nadou = nil; self.c.caca = nil"},
{"function E.vida(s)\n	local H, c, t = s.H, s.c, os.clock();","function E.vida(s)\n	local H, c, t = s.H, s.c, os.clock(); if s.tNada and t > s.tNada and not c.nadando then s.tNada = nil; c.nada = nil end;"},
}},
{"Bichos_Mundo/Especies/Urso/Config","bichos/src/servidor",{{"	ve = 80, avisa","	soNinho = true, ve = 80, avisa"}}},
{"Bichos_Mundo/Especies/Lagarto/Config","bichos/src/servidor",{{"	ve = 90, avisa","	soNinho = true, ve = 90, avisa"}}},
{"Bichos_Mundo/Especies/Leviata/Config","bichos/src/servidor",{{"	ve = 130, avisa","	soNinho = true, ve = 130, avisa"}}},
{"IA_Dragao/Cerebro","dragoes/src/servidor",{{">= cfg.toleranciaProximo then self",">= cfg.toleranciaProximo and (not cfg.soNinho or dN <= cfg.pertoNinho) then self"}}},
{"IA_Dragao/Config","dragoes/src/servidor",{
{"toleranciaProximo = 4,","toleranciaProximo = 4,\n	soNinho = true, pertoNinho = 150,      -- 29/12 (usuario): longe do ninho os dragoes so encaram; atacam perto dele, se apanharem ou se levarem o ovo. O Wyvern ataca quem chega perto dele"},
{"		Wyvern = {","		Wyvern = {\n			soNinho = false,"},
}},
}
