-- sincronia.luau (28/12): junta a tabela de sons com o tempo em que cada boca abre e fecha (bocas.txt) e escreve Sons_Sincronia.luau. lune run sincronia.luau (na pasta DOCS)
local fs = require("@lune/fs"); local S = require("../../fauna/src/replicado/Sons_Bichos"); local BS = require("../src/replicado/Bichos_Sons")
local VOZ = {}; for w in ("leo_ruge leo_rosna leo_ataca leo_geme cer_ruge lobo_rosna lobo_ataca lobo_uivo mar_rosna bas_rosna bas_chia bas_dor bas_morre bas_olhar buf_muge buf_geme"):gmatch("%S+") do VOZ[w] = true end
local J = {}; for l in fs.readFile("bichos/ferramentas/bocas.txt"):gmatch("[^\r\n]+") do local a, c, osso, r = l:match("^(%S+)\t(%S+)\t(%S+)\t(.+)$"); if a then J[a] = J[a] or {}; local k = J[a][c]; if not k or k[osso] then k = {}; J[a][c] = k end; local L = {}; k[osso] = L
	for x, p, f, g in r:gmatch("([%d%.]+)/([%d%.]+)/([%d%.]+)%((%d+)%)") do x, p, f, g = tonumber(x), tonumber(p), tonumber(f), tonumber(g); local u = L[#L]; if u and x - u[2] < 0.12 then u[2] = f; if g > u[3] then u[3], u[4] = g, p end else table.insert(L, { x, f, g, p, osso }) end end end end
local out = { "-- Sons_Sincronia (28/12, gerado por bichos/ferramentas/sincronia.luau): cada voz comeca quando a boca abre e some quando ela fecha; o estalo da mordida toca no fechamento.", "-- { segundo do movimento, som, altura, ate (fecha a boca), osso da boca, auge }", "return {" }; local rel = {}
local function bicho(id, clipes)
	table.insert(out, "\t" .. id .. " = {"); local nomes = {}; for n in clipes do table.insert(nomes, n) end; table.sort(nomes)
	for _, n in nomes do
		local k = J[id] and (J[id][n] or J[id][(n:gsub("Mov", ""))]); local I = {}; if k then for _, L in k do for _, x in L do if x[3] >= 8 then table.insert(I, x) end end end end; table.sort(I, function(a, b) return a[1] < b[1] end)
		local L = {}; for i, x in clipes[n] do table.insert(L, { x[1], x[2], x[3], i }) end; table.sort(L, function(a, b) return a[1] < b[1] end); local morde, vozes = false, 0; for _, x in L do if x[2] == "mordida" then morde = true end; if VOZ[x[2]] then vozes += 1 end end; local par, iv, usado, o = vozes == #I, 0, {}, {}
		local function perto(t) local m, d; for _, q in I do local e = t < q[1] and q[1] - t or t > q[2] and t - q[2] or 0; if not d or e < d then m, d = q, e end end; return m, d end
		for _, x in L do local t, som, v = x[1], x[2], x[3] or 1
			if VOZ[som] or som == "bas_boca" and morde then iv += 1; local q = par and I[iv] or perto(t)
				if q and not usado[q] then usado[q] = true; table.insert(o, { math.max(0, q[1] - 0.03), som, v, math.max(q[2], q[1] + 0.22), q[5], q[4] }); if math.abs(q[1] - t) > 0.12 then table.insert(rel, ("%s %s %s %.2f -> %.2f..%.2f"):format(id, n, som, t, q[1], q[2])) end
				elseif q then table.insert(rel, ("%s %s %s %.2f repetida na mesma boca: tirada"):format(id, n, som, t))
				elseif (k == nil or #I == 0) and (n:find("Reacao") or n == "Morte" or som:find("rosna") or n == "Ameaca" or n:find("^Mordida") or n:find("Mov$") or id == "Bufalo") then table.insert(o, { t, som, v * 0.6 }); table.insert(rel, ("%s %s %s sem abrir a boca: baixinho"):format(id, n, som))
				else table.insert(rel, ("%s %s %s boca fechada: tirada"):format(id, n, som)) end
			elseif som == "mordida" or som == "bas_boca" then local q = perto(t); if q then table.insert(o, { q[2] - 0.02, som, v, false, q[5] }); if math.abs(q[2] - t) > 0.06 then table.insert(rel, ("%s %s estalo %.2f -> %.2f"):format(id, n, t, q[2])) end else table.insert(o, { t, som, v }) end
			else table.insert(o, { t, som, v }) end end
		table.sort(o, function(a, b) return a[1] < b[1] end); local t = {}; for _, x in o do table.insert(t, x[5] and ("{ %.2f, %q, %.2f, %s, %q%s }"):format(x[1], x[2], x[3], x[4] and ("%.2f"):format(x[4]) or "false", x[5], x[6] and (", %.2f"):format(x[6]) or "") or ("{ %.2f, %q, %.2f }"):format(x[1], x[2], x[3])) end
		table.insert(out, ("\t\t%s = { %s },"):format(n, table.concat(t, ", ")))
	end; table.insert(out, "\t},")
end
for _, id in { "Urso", "LoboArtico", "Cerbero", "Lagarto", "Serpente", "Leviata" } do bicho(id, BS[id].clipes) end; bicho("Leao", S.leao); bicho("Bufalo", S.bufalo); bicho("Basilisco", S.basilisco); bicho("Escorpiao", S.escorpiao)
table.insert(out, "}"); fs.writeFile("fauna/src/replicado/Sons_Sincronia.luau", table.concat(out, "\n") .. "\n"); print(table.concat(rel, "\n"))
