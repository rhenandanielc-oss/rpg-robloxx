# Equilibrio 29/12: numero de golpes por animal. python aplicar.py (tudo ou nada; guarda copia em antes_2912)
import shutil,os
B="DOCS/bichos/src/servidor/Bichos_Mundo/"; E=B+"Especies/"
CFG={"DOCS/leao/src/servidor/Leao_Mundo/Config.luau":(0.24,0.2027,1),"DOCS/bufalo/src/servidor/Bufalo_Mundo/Config.luau":(0.22,0.1705,1),
"DOCS/escorpiao/src/servidor/Escorpiao_Mundo/Config.luau":(0.24,0.204,0),"DOCS/basilisco/src/servidor/Basilisco_Mundo/Config.luau":(0.27,0.173,0),
E+"Cerbero/Config.luau":(0.24,0.147,0),E+"Lagarto/Config.luau":(0.24,0.2136,1),E+"Leviata/Config.luau":(0.24,0.076,1),E+"Serpente/Config.luau":(0.24,0.187,1),E+"Urso/Config.luau":(0.24,0.151,1)}
IA=["DOCS/leao/src/servidor/Leao_Mundo/IA.luau","DOCS/bufalo/src/servidor/Bufalo_Mundo/IA.luau",B+"Base/IA.luau"]
R=[(p,f"arma = {a}",f"arma = {n}"+(f", armaFilhote = {a}" if f else "")) for p,(a,n,f) in CFG.items()]
R+=[(p,"v *= C.arma end",'v *= self.papel == "filhote" and C.armaFilhote or C.arma end') for p in IA]
A="DOCS/equipamentos/src/compartilhado/Config.luau"
R+=[(A,"C.fatorEspecie = { CrocodiloPrimordial = 3.2, LoboAncestral = 0.25, Javali = 0.75, Cervo = 0.6, Dragao = 1 }","C.fatorEspecie = { CrocodiloPrimordial = 0.96, LoboAncestral = 0.25, Javali = 0.75, Cervo = 0.6, Dragao = 1, Wyvern = 0.974 }"),
(A,'function C.fatorDe(m) local f = C.fatorEspecie[m:GetAttribute("Especie") or m:GetAttribute("Criatura") or ""];','''-- 29/12/2026 (tabela aprovada): golpes de espada num adulto = Crocodilo 50, Wyvern 110, Dragao 120; os outros usam `arma` no Config de cada um (DOCS/equilibrio)
C.fatorLoboSolto = 0.0588     -- lobo selvagem fora da toca tem 40 de vida (decisao de 23/12, luta entre lobos): a arma pesa menos e ele leva os mesmos 36 golpes dos da toca
function C.fatorDe(m) local e = m:GetAttribute("Especie") or m:GetAttribute("Criatura") or ""; local f = C.fatorEspecie[e]; if e == "LoboAncestral" and (m:GetAttribute("VidaMax") or 400) <= 40 then f = C.fatorLoboSolto end;'''),
(A,"cada especie tem a propria escala de vida (lobo 40, crocodilo 950): o fator deixa uns 15 golpes no crocodilo (escolha do usuario), 7 no lobo, 5 no javali, 4 no cervo","cada especie tem a propria escala de vida: o fator acerta quantos golpes ela leva")]
T={}
for p,a,b in R:
    s=T.get(p) or open(p,encoding="utf8",newline="").read()
    assert s.count(a)==1,(p,a,s.count(a)); T[p]=s.replace(a,b)
for p,s in T.items():
    c="DOCS/equilibrio/antes_2912/"+p.replace("DOCS/","").replace("/src/","_").replace("/","_")
    if not os.path.exists(c): shutil.copy(p,c)
    open(p,"w",encoding="utf8",newline="").write(s)
print("\n".join(T))
