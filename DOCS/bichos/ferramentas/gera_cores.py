# gera_cores (28/12): receita das cores do pacote final. O corpo que vem no GLB ja traz normal e rugosidade: so a cor e o brilho sao enviados a parte.
#   python gera_cores.py Urso              lista as imagens que precisam ir ao Roblox
#   python gera_cores.py Urso ids.json     escreve o Luau que monta as cores no Studio (ids.json = { "T_castanho_cor_corpo": "123", ... })
import json, sys, pathlib
R = pathlib.Path(__file__).resolve().parents[3]; an = sys.argv[1]; T = R / f'BLENDER/Criaturas/Envio_2712/{an}/tex'
def dois(mal, cores, tom, forca, lf=True, normal_f=True):
    L = []
    for c in cores + ['lend']:
        for malha, s in mal.items():
            n = 'lendario' if c == 'lend' else c
            a = dict(nome=n, malha=malha, base='Adulto', cor=f'T_{c}_cor_{s}'); f = dict(nome=n + '_filhote', malha=malha, base='Filhote', cor=f'T_{c}_filhote_cor_{s}')
            if c == 'lend': a.update(brilho=f'T_lend_brilho_{s}', tom=tom, forca=forca); f.update(brilho=f'T_lend_filhote_brilho_{s}', tom=tom, forca=forca)
            L += [a, f]
    return L
def lobo():
    L = dois({'Lobo_Corpo': 'corpo', 'Lobo_Cabeca': 'cabeca'}, ['polar', 'geada', 'boreal'], (125, 205, 255), 2.75)
    for c in ['polar', 'geada', 'boreal', 'lend']:
        n = 'lendario' if c == 'lend' else c; e = dict(tom=(125, 205, 255), forca=2.75)
        L += [dict(nome=n, malha='Lobo_Pelagem', base='Adulto', cor=f'T_{c}_pelo'), dict(nome=n + '_filhote', malha='Lobo_Pelagem', base='Filhote', cor=f'T_{c}_filhote_pelo'), dict(nome=n, malha='Lobo_Marca', base='Adulto', cor=f'T_{c}_marca')]
        L += [dict(nome=n, malha='Lobo_Cristais', base='Adulto', cor=f'T_{c}_cristal', **(dict(brilho='T_lend_brilho_cristal', **e) if c == 'lend' else {}))]
    return L
B = (255, 255, 255)
def lagarto():
    L = []
    for c in ['quartzo', 'ambar', 'ametista']: L += [dict(nome=c, base='Adulto', cor=f'T_{c}_cor'), dict(nome=c + '_filhote', base='Filhote', cor='T_filhote_cor')]
    return L + [dict(nome='lendario', base='Adulto', cor='T_lend_cor', rug='T_lend_rug', brilho='T_lend_brilho', tom=B, forca=2)]
def serpente():
    L = []
    for c in ['azul', 'verde', 'prata']: L += [dict(nome=c, base='Adulto', cor=f'T_{c}_cor'), dict(nome=c + '_filhote', base='Filhote', cor=f'T_{c}_filhote_cor')]
    return L + [dict(nome='lendario', base='Adulto', cor='T_lend_cor', brilho='T_lend_brilho', tom=B, forca=2), dict(nome='lendario_filhote', base='Filhote', cor='T_lend_filhote_cor', brilho='T_lend_filhote_brilho', tom=B, forca=2)]
def leviata():
    L = []
    for malha, s in (('Leviata_Jovem', '1'), ('Leviata_Jovem_Corpo', '2')):
        for c in ['azul', 'negro', 'prata']: L += [dict(nome=c, malha=malha, base='Adulto', cor=f'T_{c}_cor_{s}'), dict(nome=c + '_filhote', malha=malha, base='Filhote', cor=f'T_filhote_cor_{s}')]
        L += [dict(nome='lendario', malha=malha, base='Adulto', cor=f'T_lend_cor_{s}', brilho=f'T_lend_brilho_{s}', tom=B, forca=2)]
    return L
def dragoes():
    L = []; f = {'mont': ('Montanhas', ['cobre', 'basalto', 'verde']), 'glac': ('Glacial', ['azul', 'branco', 'cinza']), 'somb': ('Sombrio', ['roxo', 'carmesim', 'negro'])}
    for k, (F, cs) in f.items():
        for i, c in enumerate(cs + ['lend']):
            for m in ('Corpo', 'Asas', 'Detalhes'):
                det = '_det' if k == 'mont' and m == 'Detalhes' else ''; n = 'lendario' if c == 'lend' else c; a = dict(forma=F, nome=n, malha='Silverwing_' + m)
                if i: a['cor'] = f'T_{k}_{c}{det}_cor'                              # a primeira cor ja e a do modelo de hoje
                if c == 'lend':
                    if not det: a['rug'] = f'T_{k}_lend_rug'
                    if k != 'mont' or True: a.update(brilho=f'T_{k}_lend{det}_brilho', tom=B, forca=1.6)
                if c == 'negro' and k == 'somb': a['rug'] = 'T_somb_negro_rug'
                j = dict(a, nome=n + '_jovens')
                if not det: j['normal'] = f'T_{k}_jovens_normal'; j.setdefault('rug', f'T_{k}_jovens_rug') if c in ('lend', 'negro') else j.update(rug=f'T_{k}_jovens_rug')
                L += [a, j]
    return L
def wyvern(): return [dict(forma='Wyvern', nome=n, malha='Wyvern_Corpo', cor=f'T_{c}_cor', **(dict(brilho='T_lend_brilho', tom=B, forca=2) if c == 'lend' else {})) for n, c in (('musgo', 'musgo'), ('rocha', 'rocha'), ('cinza', 'cinza'), ('lendario', 'lend'))]
F = {'Urso': lambda: dois({'Urso_Corpo': 'corpo', 'Urso_Cabeca': 'cabeca'}, ['castanho', 'negro', 'mel'], (125, 200, 255), 3), 'Cerbero': lambda: dois({'Cerbero_Corpo': 'corpo', 'Cerbero_Pernas': 'pernas', 'Cerbero_Cabeca': 'cabeca'}, ['carbonizado', 'sepulcral', 'vermelho'], B, 2),
     'LoboArtico': lobo, 'Lagarto': lagarto, 'Serpente': serpente, 'Leviata': leviata, 'Dragoes': dragoes, 'Wyvern': wyvern}
# imagens que os efeitos, pegadas e botoes usam (vao para Bichos_Dados)
OUTRAS = {'Urso': ['T_urso_poderes', 'T_fortaleza', 'T_pe', 'T_racha_terra', 'T_racha_terra_ouro'], 'Cerbero': ['T_cerbero_poderes', 'T_pe', 'T_brasa_chao', 'T_brasa_chao_brilho', 'T_chama'], 'LoboArtico': ['T_loboartico_poderes', 'T_pe', 'T_gelo_chao', 'T_gelo_chao_brilho', 'T_floco', 'T_lasca', 'T_linhas_corpo'],
          'Lagarto': ['T_lagarto_poderes', 'T_pe', 'T_feixe', 'T_estilhaco', 'T_casca'], 'Serpente': ['T_serpente_poderes', 'T_raio', 'T_espuma', 'T_corrente', 'T_rastro'], 'Leviata': ['T_leviata_poderes', 'T_onda', 'T_redemoinho', 'T_espuma'], 'Wyvern': ['T_wyvern_poderes', 'T_pe', 'T_lamina'], 'Dragoes': []}
L = F[an](); quer = []
for q in L:
    for k in ('cor', 'normal', 'rug', 'brilho'):
        if q.get(k) and q[k] not in quer: quer.append(q[k])
sem = [x for x in quer + OUTRAS[an] if not (T / (x + '.png')).exists()]
if sem: print(an, 'IMAGEM QUE NAO EXISTE:', sem); sys.exit(1)
if len(sys.argv) < 3: print(an, len(L), 'pinturas,', len(quer), '+', len(OUTRAS[an]), 'imagens'); print(' '.join(quer + OUTRAS[an])); sys.exit()
ids = json.load(open(sys.argv[2], encoding='utf8')); falta = [x for x in quer if x not in ids]
if falta: print('SEM NUMERO', falta); sys.exit(1)
def lua(q):
    s = f'{{ "{q["nome"]}", {json.dumps(q["malha"]) if q.get("malha") else "nil"}, "{q.get("base", "Adulto")}"'
    for k in ('cor', 'normal', 'rug', 'brilho'):
        if q.get(k): s += f', {k} = {ids[q[k]]}'
    if q.get('tom'): s += ', tom = Color3.fromRGB(%d, %d, %d), forca = %s' % (*q['tom'], q['forca'])
    if q.get('malha') == 'Lobo_Pelagem': s += ', alfa = true'
    if q.get('forma'): s += f', forma = "{q["forma"]}"'
    return s + ' }'
corpo = '{ ' + ', '.join(lua(q) for q in L) + ' }'
if an in ('Dragoes', 'Wyvern'):                                                   # pasta ServerStorage.Dragoes_Cores.<Forma>, em cima da primeira cor (que ja esta la)
    print('local u=function(i) return "rbxassetid://"..i end local n=0 for _,q in ipairs(' + corpo + ') do local f=game.ServerStorage.Dragoes_Cores[q.forma] local b for _,x in ipairs(f:GetChildren()) do if x:GetAttribute("Base") and x.Name:match("@(.+)$")==q[2] then b=x break end end if not b then for _,x in ipairs(f:GetChildren()) do if x.Name:match("@(.+)$")==q[2] then b=x b:SetAttribute("Base",true) break end end end local s=b:Clone() s:SetAttribute("Base",nil) s.Name=q[1].."@"..q[2] if q.cor then s.ColorMap=u(q.cor) end if q.normal then s.NormalMap=u(q.normal) end if q.rug then s.RoughnessMap=u(q.rug) end if q.brilho then s.EmissiveMaskContent=Content.fromAssetId(q.brilho) s.EmissiveStrength=q.forca s.EmissiveTint=q.tom end local v=f:FindFirstChild(s.Name) if v and not v:GetAttribute("Base") then v:Destroy() end if not (v and v:GetAttribute("Base")) then s.Parent=f n+=1 end end return n.." pinturas"')
else: print(f'return _G.PC.cores("{an}", {corpo})')
