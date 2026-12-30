import re,shutil,os
R="DOCS/"
F={"Basilisco":R+"basilisco/src/servidor/Basilisco_Mundo/Corpo.luau","Bufalo":R+"bufalo/src/servidor/Bufalo_Mundo/Corpo.luau","Leao":R+"leao/src/servidor/Leao_Mundo/Corpo.luau","Escorpiao":R+"escorpiao/src/servidor/Escorpiao_Mundo/Corpo.luau","Bichos":R+"bichos/src/servidor/Bichos_Mundo/Base/Corpo.luau"}
FN='''-- 30/12 (usuario: "um jogador nao deve empurrar nenhum animal"): encostado em jogador, ou no animal que ele monta, o corpo nao cede; so nao avanca para dentro dele.
-- Devolve o passo sem a parte que entraria na pessoa. [voltar: DOCS/empurrao/antes_3012]
local function firme(self, o, novo, dir, L)
	if math.abs(novo.Y - o[1].Y) >= 14 then return novo end
	for _, c in ipairs(L) do
		local v = (novo + dir * c[1] + V(-dir.Z, 0, dir.X) * (c[3] or 0) - o[1]) * XZ
		if v.Magnitude > 0.05 and c[2] + o[2] + 0.25 > v.Magnitude then local u = v.Unit; local entra = ((novo - self.pos) * XZ):Dot(u); if entra < 0 then novo -= u * entra end end
	end
	return novo
end
'''
for k,f in F.items():
    b="DOCS/empurrao/antes_3012/Corpo_%s.luau"%k
    if not os.path.exists(b): shutil.copy(f,b)
    s=open(b,encoding="utf8",newline="").read()
    nl="\r\n" if "\r\n" in s else "\n"; s=s.replace("\r\n","\n")
    a="for _, o in ipairs(self.viz) do local mp, pen; "; assert s.count(a)==1,k
    s=s.replace(a,"for _, o in ipairs(self.viz) do if o.leve or o.jog then novo = firme(self, o, novo, dir, L) continue end; local mp, pen; ")
    a="\nfunction M:passo(dt)"; assert s.count(a)==1,k
    s=s.replace(a,"\n"+FN+"function M:passo(dt)")
    # marca os circulos do animal que um jogador monta
    n=0
    for ln in s.split("\n"):
        if "table.insert(L, { cf.Position + lk" in ln or "table.insert(L, { b.pos + d" in ln:
            m="m:GetAttribute(\"CavaleiroUserId\") ~= nil"
            x=ln.replace(", rr })",", rr, jog = "+m+" })").replace("(morto and 0.8 or 0.94) })","(morto and 0.8 or 0.94), jog = "+m+" })").replace("de = b })","de = b, jog = "+m+" })")
            if x==ln: print(k,"NAO MARCOU",ln.strip()[-260:])
            else: s=s.replace(ln,x); n+=1
    print(k,"marcas",n)
    open(f,"w",encoding="utf8",newline="").write(s.replace("\n",nl))
