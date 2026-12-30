# Búfalo Colossal adulto: modelo pela referência aprovada (09/11/2026) — **E3 APROVADA pelo usuário em 09/11/2026 (aparência, no Blender)**

## Lote 6: transições de marcha + nado (12/11/2026), pedido do usuário ("Adicione transicoes de marcha e nado."); APROVADO pelo usuário em 12/11/2026 (com o nado de cabeça fora d'água)
- **Gerador:** `build/lote6_transicoes_nado.py`, com `BUFALO_L4=1 BUFALO_L6=1`. Só acrescenta clipes; os aprovados não mudam.
- **Saída:** `anim_L6_marcha_nado/Bufalo_Clipes_L6.blend` (10 clipes) + JSON + manifesto; `render/` (quadros e GIFs), folhas `L6_transicoes_ladoE.png`, `L6_nado_ladoE.png`, `L6_nado_34E.png`; scripts em `scripts/` (inclui `medir_linha_agua.py`).
- **Transições (6), duração [PROPOSTA]:** RepousoParaAndar 4,8 s; AndarParaRepouso 3,4 s; AndarParaTrote 3,13 s; TroteParaAndar 4,17 s; TroteParaCorrida 2,7 s; CorridaParaTrote 3,2 s. Arrancada (Repouso → Corrida) e Frenagem (Corrida → Repouso) já existiam.
  - **Método:** passada generalizada com fase acumulada (período, apoio, altura, velocidade, comprimento e fase de cada pata vão de uma marcha à outra); o casco apoiado fica parado no mundo; o pouso centra o apoio seguinte; comprimento de passada interpolado (o produto v·apoio·T passava dos dois extremos e a dianteira saía do alcance); corpo baixa 0,2 no meio das trocas com o trote (alcance).
  - **Início e fim:** começa no quadro 0 da marcha de origem e termina no quadro 0 da de destino (fase final inteira; a marcha de destino fica constante no último trecho).
  - **Parar:** a altura do passo cai depois do comprimento (os últimos passos corretivos ainda levantam o casco).
- **Nado (4):** Nado (loop 1,3 s, 3,0 studs/s [PROPOSTA]), NadoParado (loop 1,8 s), EntradaAgua (2,0 s, Andar → Nado), SaidaAgua (2,0 s, Nado → Andar).
  - Corpo boia 1 stud acima da pose em pé, frente erguida 13° (parado 17°), pescoço bem erguido (Pescoco −45°, Pescoco2 −14°, Cabeca +32° para o focinho ficar à frente); patas remam em diagonais (como o trote) no referencial do corpo; cauda boiando para trás; barba molhada para trás.
  - **Cabeça inteira fora d'água (pedido do usuário 12/11: "Sua cabeca deve ficar para fora da agua.").** Primeira versão (água 13,6, pescoço −25°) deixava até 58% da cabeça submersa (garganta a 8,6). Agora: **linha d'água [PROPOSTA] 11,5 studs acima do chão do clipe**; ponto mais baixo da cabeça + mandíbula 11,66 (parado 12,42), barba 11,55, chifres ≥ 15,7: 0% da cabeça submersa. Corcova ≥ 17,5 e dorso ≥ 14,5 (frente do corpo fora d'água, garupa submersa). O jogo deve segurar o búfalo nadando com a superfície a 11,5 da base do modelo. Medidor: `scripts/medir_cabeca_agua.py`.
  - Entrada/Saída não têm terreno: a profundidade vem do jogo (no render a água fica fixa, por isso o início da Entrada aparece submerso).
- **QA:** erro de IK ≤ 0,046 (= Andar aprovado; demais ≤ 0,033); escorregão ≤ 0,0098 nas transições (EntradaAgua 0,019 no começo da mistura); cascos ≥ 0.
- **Emendas (graus):** todas ≤ 0,5 com o quadro 0 das marchas aprovadas (início e fim), igual à diferença de base entre clipes; Entrada → Nado 0,49; Nado → Saída 0,49.
- **Estiramento:** transições p99 1,20–1,43 (como as marchas); nado p99 2,41–2,57 e 439–510 arestas > 2× (pescoço bem erguido; Espojar aprovado: 750).
- **Render:** opção nova `BUFALO_AGUA=z` em `61_render_clipes.py` (plano de água translúcido; sem a variável nada muda). Câmera do nado acima da água.
- **Roblox:** não testado.

## Deitar r4: descansa antes de deitar (11/11/2026), pedido do usuário ("Ao deitar, ele deve descansar antes."); APROVADO pelo usuário em 11/11/2026. Deitar oficial = `anim_L4_revisao/r4_deitar/Bufalo_Deitar.json`; os demais clipes continuam em `anim_L4_revisao/r3/`
- **O que muda:** só o clipe Deitar (4,0 → 7,0 s). Antes de ajoelhar, 3,0 s de descanso [PROPOSTA]: fica parado e relaxado com o peso numa traseira, dá um suspiro lento, baixa a cabeça devagar, fareja o chão e ajeita a dianteira D; depois vem o Deitar aprovado, sem mudança.
- **Gerador:** `build/deitar_r4.py`, com `BUFALO_L4=1 BUFALO_DEITAR_R4=1`. Troca só a entrada "Deitar"; Espojar, Morte e montaria usam a função antiga e não mudam.
- **Saída:** `anim_L4_revisao/r4_deitar/` (blend com Deitar e Deitado, JSON, manifesto, `render/`, `deitar_r4_quadros.png`, `scripts/`). A r3 continua intacta.
- **QA:** erro de IK 0,0; escorregão 0,0; cascos −0,038 (igual ao Deitar aprovado); maior passo por quadro 13,98° na CanelaD, o mesmo do aprovado. Emendas: Repouso → Deitar 0,5°; Deitar → Deitado 0,94°. Pose final igual à aprovada (0,49°).
- **Roblox:** não testado.

## Lote 5: combate básico (11/11/2026), pedido do usuário ("Começar lote 5"); APROVADO pelo usuário em 11/11/2026 (Blender; Roblox não testado)
- **Independe do kit oficial:** dano, alcance e habilidades do Búfalo continuam pendentes. Durações e velocidades = [PROPOSTA].
- **Gerador:** `build/lote5_combate.py`, carregado por `60_clipes.py` com `BUFALO_L4=1 BUFALO_L5=1` (sem as variáveis os clipes aprovados saem idênticos). A calibração do deitado também dispara para "Morte".
- **Saída:** `anim_L5_combate/Bufalo_Clipes_L5.blend` (só os 6 clipes novos) + JSON + manifesto; diagnóstico em `diag/`, vídeos em `render/`, folhas `L5_quadros_ladoE.png` e `L5_quadros_34E.png`, cópia dos scripts em `scripts/`. A pasta `anim_L5/` é do teste R5 descartado (não confundir).
- **Clipes (comportamento de bisão real, recriado por princípio):**
  - **Ameaca (3,2 s):** cabeça baixa com testa e chifres apresentados, varre a cabeça de lado, duas bufadas, raspa uma vez com a dianteira D, cauda erguida.
  - **Chifrada (1,5 s):** prepara (cabeça baixa, peso atrás) → engancha para cima e para a E, corpo avança 0,35 sobre os cascos plantados → volta.
  - **ReacaoGolpe (0,9 s):** tranco (cabeça sobe e afasta, corpo recua 0,35), cauda chicoteia, volta.
  - **Investida (loop 0,6 s, 15,8 studs/s [PROPOSTA]):** galope da Corrida com cabeça bem baixa e chifres apontados, cauda erguida.
  - **ImpactoInvestida (1,4 s):** começa no quadro 0 da Investida, para em ~0,55 s, cabeça afunda e dá o tranco para cima, senta nas traseiras, termina no Repouso.
  - **Morte (5,0 s):** cambaleia → desaba (Deitar acelerado, cabeça sem erguer) → tomba de lado a 70° acelerando, com impacto → último suspiro → imóvel (o jogo segura o último quadro).
- **QA:** erro de IK ≤ 0,0006 (Chifrada 0,0002 depois de reduzir o recuo do preparo; antes 0,21–0,29); escorregão ≤ 0,0012; cascos ≥ −0,01.
- **Emendas:** Repouso ↔ Ameaca/Chifrada/ReacaoGolpe/ImpactoInvestida/Morte ≤ 0,5°; Investida[0] × ImpactoInvestida[0] 3,8° (antebraço, como a Frenagem aprovada); Corrida × Investida 8° no pescoço (troca por mistura no jogo).
- **Morte (pose final):** tronco −0,15 (apoiado); cabeça −0,09 (bochecha encostada); dianteira de baixo −0,17 e traseiras −0,47/−0,37 só na fase deitada (pontas de pelo, como no Deitado aprovado); estiramento 607 arestas > 2× (Espojar r3: 750).
- **Estiramento dos outros:** p99 1,43–1,60, dentro da faixa do L4.
- **Roblox:** não testado.

## Lote 4 REVISÃO r3: Espojar mais realista + teste do rig R5 (11/11/2026), pedido do usuário ("Ajusta, deixe mais realista"); LOTE 4 APROVADO pelo usuário em 11/11/2026. Versão oficial = `anim_L4_revisao/r3/Bufalo_Clipes_L4r3.blend` (Espojar r3 + demais clipes do L4, idênticos). Roblox não testado
**1. Rig R5 (pesos do peito): TESTADO E DESCARTADO**
- **Diagnóstico** (`build/r5_00_pesos_peito_diag.py`): vértices do peito e da barriga dominados pelo tronco carregavam 0,15–0,34 de Braço/Antebraço até atrás do cotovelo.
- **R5** (`build/r5_01_pesos_peito.py` → `rig5/Bufalo_R5_rig.blend`, `rig5/r5_pesos.json`): o peso das patas no tronco cai com a distância ao osso (1.176 vértices).
- **Regressão em todos os clipes** (`build/r5_02_estica_todos.py`; `anim_L5/estica_R4.json` × `estica_R5.json`, arestas > 2× máx.):
  - Andar 8→53, Trote 19→118, Corrida 22→113, Arrancada 28→128, Frenagem 16→113, Viradas ~90→~150, Deitar/Deitado/Levantar 108→188, Pastar/Beber ~80–110→170–250;
  - Espojar só 771→682.
  - Sem a pele do peito seguindo a pata, o estiramento passa para o sovaco e a virilha em todos os clipes.
- **Conclusão:** o R4 aprovado continua sendo o rig oficial. `rig5/` e `anim_L5/` ficam só como registro do teste.

**2. Espojar r3** (`build/lote4_vivencia.py`; saída `anim_L4_revisao/r3/`), recriado pelo comportamento descrito nas fontes do LEIA-ME:
- **Raspa** o chão (3 golpes rápidos).
- **Se joga:** a descida do Deitar acelera no fim (tempo em u^1,35) e o corpo assenta com impacto (-0,07).
- **De lado (66°)** balança de forma irregular (duas ondas, ±12°), esfregando ombro, corcova, pescoço e cara na terra; gira um pouco no chão e faz uma pausa no meio (q213–231).
- **Patas:** as de cima (D) pedalam no ar, as de baixo quase paradas.
- **Cauda:** abana forte.
- **Levanta com vigor** (traseiras primeiro, 3,2 s) e sacode a poeira.
- **Duração:** 15,6 s [PROPOSTA]. A rolagem continua reduzida (decisão anterior).
- **Unidade:** stud; quadro = índice 0-based no clipe.

**Rolagem (q145–320):**

| Medida | r2 | r3 |
|---|---|---|
| Tronco z máx. | -0,146 | -0,145 (sempre apoiado) |
| Cascos z mín. | -0,10 | -0,08 |
| Cabeça z mín. | +0,70 (sem esfregar) | -0,19 em 2 quadros (q275–276): a cara roça a terra no esfregar, não apoia o corpo |
| Arestas da pele > 2× (máx.) / p99 | 771 / 3,43 | 750 / 3,25 |
| Aceleração máx. raiz / cabeça | 0,29 / 0,30 | 0,30 / 0,32 |

- **Emendas:** Repouso → Espojar 0,5°; Espojar → Repouso 1,05°.
- **Outros clipes:** idênticos ao L4 (diferença 0,0).
- **Traseiras:** -0,41/-0,31 só na entrada e saída da pose deitada (pontas de pelo do Deitado aprovado).
- **Roblox:** não testado.

## Lote 4 REVISÃO r2: rolagem reduzida no Espojar (11/11/2026), decisão do usuário ("Reduzir a rolagem"); SUPERADA pela r3
- **Mudança:** só a amplitude. De lado ~65° (antes 90°), balançando até 74°, sem a meia-volta de costas (antes 116°). Mantidos o assentamento pelo tronco, a correção contínua das patas e a contra-rotação do pescoço (versão C).
- **Saída:** `anim_L4_revisao/r2/` (`Bufalo_Clipes_L4r2.blend`, JSON, `diag_espojar.json`, `estica_espojar.txt`, `raiz.txt`, `closes/`, `render/`, `scripts/`). A versão C fica em `anim_L4_revisao/` (scripts em `scripts_versaoC/`).
- **Unidade:** stud; quadro = índice 0-based no clipe.

**Rolagem (q155–275):**

| Medida | L4 original | Versão C (90/116) | r2 (65/74) |
|---|---|---|---|
| Tronco z máx. | +1,88 (suspenso) | -0,147 | -0,146 (sempre apoiado) |
| Cabeça z mín. | -0,15 (pivô no focinho) | +0,33 | **+0,70** |
| Cascos z mín. | -0,07 | -0,07 | -0,10 |
| Pata dianteira E | -0,15 (escora) | -0,23 (2 q) | -0,15 |
| Arestas da pele > 2× (máx.) / p99 | 461 / 2,48 | 928 / 4,03 | **771 / 3,43** |
| Aceleração máx. raiz / cabeça (stud/quadro²) | 0,48 / 0,48 | 0,36 / 0,29 | 0,29 / 0,30 |

- **Traseiras:** -0,41/-0,31 em q155–158 e q274–275 (entrada e saída da pose deitada), as mesmas pontas de pelo do Deitado aprovado.
- **Emendas:** Repouso → Espojar 0,5°; Espojar → Repouso 1,05°.
- **Outros clipes:** idênticos ao L4 (diferença 0,0).
- **Origem do estiramento restante** (testes de isolamento, só diagnóstico):
  - sem a correção das patas, o estiramento cai para 527, mas as patas de baixo entram até -2,46: a correção é necessária;
  - os chutes não influem (741 sem eles);
  - o excesso (Coluna2/Coluna3, embaixo do peito) vem da pele do peito ligada ao Braço, que acompanha a pata quando ela sai de sob o corpo. Corrigir exige mexer nos pesos do rig (R4), que dependem de aprovação.
- **Visual:** nos closes baixos de lado (q165–225) não aparecem as bordas de textura da versão C. Vista do lado D, as patas de cima ficam para o alto e as de baixo junto ao corpo.
- **Roblox:** não testado.

## Lote 4 REVISÃO: apoios do Espojar (11/11/2026), pedido do usuário; SUPERADA pela r3
- **Preservado:** L4 original em `anim_L4/` (os scripts usados estão copiados em `anim_L4/scripts_L4/`), R4, L3 revisado e M3c.
- **Saída:** `anim_L4_revisao/Bufalo_Clipes_L4r.blend` + JSON + manifesto + `transicoes.json`. Diagnósticos em `diag/`, closes em `closes_antes/` e `closes_depois/`, vídeos em `render/`.
- **Unidade:** stud (1 unidade do Blender = 1 stud). **Quadro:** índice 0-based no clipe (quadro do Blender = índice + 1). Malha deformada do quadro.
- **Ferramentas novas:**
  - `build/m4r_diag_apoios.py`: z mínimo por região e por quadro (tronco, cada pata, cabeça, cascos, chifres) e "vão do tronco".
  - `build/m4r_closes.py`: câmera baixa absoluta.
  - `build/m4r_raiz.py`: velocidade e aceleração da raiz e da cabeça.

**Diagnóstico (L4 original):**
- **Espojar, corpo suspenso:** confirmado. Na rolagem (q160–265) a dianteira E fica sempre no ponto mais baixo (-0,15) e o tronco fica até 1,88 acima do chão (q170) e 0,1–0,6 acima em boa parte do trecho.
  - Causa: o assentamento usava a pele inteira, e a pata escorava o corpo.
- **Espojar, pivô no focinho:** a cabeça/barba é o ponto mais baixo em q190 e q220–230 (-0,15).
- **Canela traseira E, q140 do Espojar e q179 do Deitado:** 19 (Espojar) e 16 (Deitado) vértices abaixo de -0,05, até -0,34. Ficam a 1,6–1,9 do eixo do osso (mediana 1,24, p90 1,75): pontas externas do pelo do jarrete dobrado.
  - No close baixo os tufos só tocam o chão. Mantido; é o mesmo Deitado aprovado do L3.
- **Corrida, q10, dianteira D:** 27 vértices abaixo de -0,05, até -0,48. São a pele/pelo do boleto (z de repouso 0,3–0,8, dentro do raio normal) quando o boleto desce na carga.
  - No close (q8–12) só pontas dos tufos encostam, com o casco plantado. Mantido sem mudança (marcha e impulso preservados).

**Correção (só no Espojar):**
- **Assentamento pelo TRONCO:** o flanco, o ombro e o dorso apoiam conforme a fase, a -0,15 (pelo comprimido).
- **Patas:** afastadas do chão com correção contínua: gira Braço/Coxa 2° por passo, com partida quente; o limite da pele é -0,10, e o casco rígido também conta.
- **Cabeça:** livre pela contra-rotação longitudinal do pescoço (0,5 → 0,78 da rolagem, mais Pescoco2 0,2).
  - Uma tentativa intermediária de erguer o pescoço em X falhou: com o corpo de lado, isso move a cabeça na horizontal (-1,36). Descartada.

**Antes → depois (Espojar, rolagem q155–275):**

| Medida | Antes (L4) | Depois (L4r) |
|---|---|---|
| Tronco z (máx.) | +1,88 (suspenso) | -0,147 (sempre apoiado) |
| Ponto mais baixo | pata dianteira E / cabeça | tronco (flanco, ombro, dorso) |
| Cabeça z mín. | -0,15 (pivô no focinho) | +0,33 |
| Cascos z mín. | -0,07 | -0,07 |
| Pata dianteira E | -0,15 (escorando) | -0,23 por 2 quadros (q160–161), na entrada do giro |
| Traseiras (q155–159, q273–275) | -0,41 | -0,42 (pontas de pelo da pose deitada, como no Deitado aprovado) |
| Aceleração máx. da raiz (stud/quadro²) | 0,48 | 0,36 |
| Aceleração máx. da cabeça | 0,48 | 0,29 |
| Arestas da pele > 2× na rolagem (máx. por quadro) / p99 | 461 / 2,48 | **928 / 4,03** (piorou) |

**Limitação e decisão pendente (versão C):** as patas de baixo saem de sob o corpo por correção reativa (Braço/Coxa, sem limite), e isso abre a pata e estica a pele do ventre. O estiramento dobra, com bordas da textura visíveis no ventre em close baixo (q165–170).
- **Tentativas descartadas** (medidas): `diag/` e histórico no relatório.
  - Limitar a correção (X 35°/70°, Y 10°/25°): a pata de baixo voltou a entrar até -1,3/-1,9.
  - Pose fixa da pata de baixo estendida: com o corpo de lado, o giro frente/trás move a pata na horizontal, e ela entrou até -2,2.
  - Contra-giro do pescoço repartido com total 0,68: o focinho entrou até -1,6.
- **Para resolver os dois juntos:** reduzir a amplitude da rolagem (por exemplo, de lado ~65° sem a meia-volta de costas) ou esculpir poses dedicadas das patas por fase. As duas são mudança de design e dependem de aprovação.

- **Emendas:** Repouso → Espojar 0,5°; Espojar → Repouso 1,05°.
- **Outros clipes:** os 21 restantes do L4 são idênticos (diferença 0,0), então o Deitado e a montaria M3c não mudam.
- **Roblox:** não testado.

## Lote 4: realismo por bisões reais + clipes de vivência (11/11/2026), pedido do usuário; APROVADO 11/11 (oficial na r3)
Pedido: "Revise todas as animacoes e procure por referencias de bufalos reais na natureza ... o bufalo deve ter animacoes de vivencia".
Pesquisa na web (texto de fontes públicas; nenhuma imagem ou vídeo baixado ou copiado). O comportamento foi recriado por princípio.

**Fontes:**
- NPS/DOI: cauda pendurada quando calmo, erguida antes da carga; espojar remove parasitas e pelo.
- Canadian Bison Association: cauda erguida e rígida no trote/corrida/estouro; nos touros, "ponto de interrogação" é ameaça.
- NPS Yellowstone: varre a cabeça de lado com a força da corcova.
- Relatos de campo do espojar: raspa o chão, se joga de lado, chuta, rola em parte de costas, levanta e sacode a poeira da cabeça.
- Coppedge & Shaw 1997: esfrega e chifra árvores.
- Estudo de touros solitários (1967): a língua junta o capim, puxão para trás e para o lado; alterna ruminar em pé e deitado.
- Fichas de bovinos: levanta ajoelhado, traseiras primeiro (o L3 revisado já segue).
- Biomecânica geral de ungulados: no passo, cabeça, tronco e cauda oscilam de lado.
- Não foi achado estudo cinemático específico de bisão; as marchas seguem os princípios gerais.

**Auditoria dos clipes aprovados:**
- **Andar, viradas, Deitar, Levantar, Pastar (entrada e saída) e Sacudir:** já coerentes; não mudaram (diferença 0,0 nos JSON).
- **Mudaram** (nova versão, a anterior fica em `anim_L3_revisao/`):
  - **Repouso:** rumina em pé (mandíbula de lado, em surto) e dá dois golpes de cauda contra moscas; tudo zero em t = 0 (emendas iguais).
  - **Deitado:** rumina deitado (1,33 Hz, lateral 3,2°).
  - **Cauda por marcha** (antes só balançava de lado): Trote meio erguida (0,4), Corrida e Arrancada erguidas e rígidas (0,9), Frenagem baixando, Susto em alerta (horizontal).
  - **Frenagem:** termina no quadro 0 do Repouso (emenda de 2,11° → 0,5°).

**Vivência** (clipes novos; durações [PROPOSTA]):
- **RasparCasco** (3,4 s): a dianteira E vai à frente, desce e arrasta para trás no chão (3 golpes); cabeça baixa, cauda meio erguida.
- **Bramido** (3,4 s): inspira (a corcova sobe), estica a cabeça, boca bem aberta com tremor, barriga contrai, cauda em "ponto de interrogação".
- **CocarChifres** (4,6 s): esfrega chifres e testa de lado (num tronco, que não existe na cena), com o corpo empurrando.
- **PastarAndando** (loop 2,4 s, 0,77 stud/s [PROPOSTA]): passos curtos comendo, puxões e varrer a cabeça de lado.
- **Beber** (6 s): abre as dianteiras em dois passos, desce o focinho ao nível da água, goles e volta.
- **Espojar** (14,8 s):
  1. raspa o chão;
  2. deita (Deitar acelerado);
  3. gira de lado (90°) e chuta;
  4. rola em parte de costas (116°) duas vezes, com a cabeça contra-girando para os chifres não baterem;
  5. volta ao deitado e levanta (Levantar);
  6. sacode a poeira (Sacudir).
  - Corpo assentado no chão pela pele inteira (as patas de baixo apoiam, nunca entram no chão).
- Todos partem e terminam no quadro 0 do Repouso (emendas ≤ 1,05°).

**QA** (`anim_L4/manifesto_clipes.json`, `contatos.txt`, `transicoes.json`):
- IK ≤ 0,064; escorregão de casco apoiado ≤ 0,011; loops fechados.
- **Espojar:** contatos iguais aos do Deitar aprovado (canela -0,47; casco -0,07); cabeça -0,15 (barba no chão, pelo).
- **Corrida:** canela dianteira D -0,48 em 6 vértices (quadro 10); vem da L2 e não muda com a cauda.
- **Arquivos:** `anim_L4/Bufalo_Clipes_L4.blend` (28 ações), JSON e manifesto; gerador `build/60_clipes.py` + `build/lote4_vivencia.py` (só com `BUFALO_L4=1`; sem a variável os aprovados saem idênticos). Cópia do gerador anterior: `anim_L4/60_clipes_antes_L4.py`.
- **Vídeos:** `build/rodar_L4_render.sh` → `anim_L4/render/` (GIF normal e lento, lado E e 3/4 E, marcas de apoio).

**Pendências:**
- **CocarChifres:** precisa de um tronco ou pedra no mundo (o jogo posiciona).
- **Espojar:** a poeira é VFX (não incluído).
- **Bramido:** som não incluído.
- **Roblox:** não testado. Antes de usar os JSON no Studio, conferir a convenção nova do Import 3D (osso ×180° Y).

## Montaria M3c: conferência do contato da subida (-0,41) e correção localizada (10/11/2026), pedido do usuário; **APROVADA pelo usuário em 10/11/2026** (Blender; Roblox não testado)
- **Preservado (M3 aprovada):** `montaria/m2_demo_montaria_M3.py`, `montaria/Bufalo_M2_montaria_M3.blend`, `montaria/m2_qa_M3.json` e os vídeos em `montaria/review_m2_M3/`.
  - Sela, GLB, clipes do búfalo e pose sentada não mudaram.
- **Como a medida é feita** (`manequim_r15.folgas`, Crocodilo):
  - pontos a cada 0,2 stud na superfície de cada caixa do manequim de teste (R15 aproximado);
  - distância ao ponto mais próximo da malha DEFORMADA do búfalo naquele quadro (corpo + peça rígida);
  - sinal negativo quando o ponto está DENTRO da malha fechada (paridade de 2 raios);
  - unidade: stud (1 unidade do Blender = 1 stud).
- **Limitação:** a malha do búfalo é a superfície externa (pelo modelado no volume); não existe pele interna separada.
  - Classificação "capa × pelo curto" = aproximada, pela cor do albedo no ponto (`build/montaria/m3c_diag_contato.py`).
- **O -0,41 (reproduzido: -0,407):** `Montar_E`, quadro 152 (t = 5,03 s), mão esquerda (a da frente no lado E), ponta dos dedos, contra o flanco em pelo CURTO (osso Coluna2).
  - Janela 146–153: cotovelo e antebraço até -0,31 contra a coxa traseira dobrada, nos quadros 147–148.
  - A mesma falha aparece na descida E (quadro 175).
  - **Causa:** a mão segurava o apoio do flanco até τ 0,34 enquanto o corpo subia. O alvo ficou a ~1 stud do ombro (o braço mede ~1,95) e o IK jogou a mão para baixo e para dentro do flanco.
  - **Conclusão:** penetração real, não compressão de pelo.
- **Correções** (`build/montaria/m2_demo_montaria.py`, marcadas M3c):
  1. solta o flanco em τ 0,27 (antes 0,34) e passa por fora da capa até a borda da manta;
  2. tronco menos inclinado em τ 0,25–0,42;
  3. orientação da mão em PAREDE com a palma contra a superfície e os dedos para cima (`q_mao`; antes os dedos apontavam para dentro);
  4. cotovelo da mão da frente para fora e para a frente nesse trecho;
  5. o pé da frente passa por fora entre o joelho e o flanco alto;
  6. as mãos levantadas ficam a ≥ 1,4 do ombro no início da subida. Mais perto, o IK virava o cotovelo de uma vez: 2,9 studs em 2 quadros, já presente na M3.
- **Erro encontrado na M3:** um comentário no meio da lista desativava 2 chaves da mão da frente (segurar a cilha até 0,52 e ir à aba em 0,60). Restaurado.

**Resultado** (`montaria/m2_qa.json` × `m2_qa_M3.json`; stud):

| Clipe | Lado | Antes (pior) | Depois (pior) | Braços antes → depois | Sela |
|---|---|---|---|---|---|
| Montar | E | mão -0,41 (q152) | canela -0,26 (q173) | -0,41 → -0,21 (q147–149, antebraço/cotovelo em pelo curto) | -0,11 = |
| Desmontar | E | mão -0,41 (q175) | canela -0,27 (q154) | -0,41 → -0,22 (q178–180) | -0,12 = |
| Montar | D | canela -0,29 | pé sentado -0,25 | -0,15 → -0,08 | -0,12 = |
| Desmontar | D | canela -0,27 | pé -0,24 | -0,14 → -0,08 | -0,12 = |

- **Velocidade máxima da mão:** de 2,48 para 1,22 stud/quadro; aceleração de 2,2 para 0,97 (`build/montaria/m3c_velocidade_mao.py`).
- **Pose sentada e montado:** iguais à M3 (pés -0,19 sobre a manta).
- **Evidências** (`montaria/review_m3_contato/`):
  - `comparacao_antes_depois_{lado,34}.png` (quadros 144–160, render normal e transparência);
  - vídeos `{antes,depois}_Montar_E_{normal,xray}_{lado,34}.mp4` e `_lento`, quadros 136–200;
  - `diag_*.json`.
- **Vídeos completos refeitos:** `montaria/review_m2/`.

**Restos (critério técnico [PROPOSTA]):**
- Antebraço e cotovelo da frente a -0,21/-0,22 por 3 quadros (0,1 s) no lado E, em pelo curto.
- Canela do pé da frente a -0,26 por ~2 quadros ao passar do joelho para o flanco alto.
- Os dois são contatos rasos e breves com a caixa de 1 stud do manequim, mas não são pelo longo.
- **Roblox:** não testado.

## Montaria M3: franja reta, mão do lado E, textura de jogo e GLB da sela (10/11/2026), pedido do usuário ("ok" ao próximo passo); **APROVADO pelo usuário em 10/11/2026** (Blender; Roblox não testado)
- **Preservado (versão aprovada):** `montaria/m1_sela_bufalo_aprovada_r2.py`, `montaria/Bufalo_M1_sela_aprovada_r2.blend`, `montaria/m2_demo_montaria_aprovada.py`, `montaria/Bufalo_M2_montaria_aprovada.blend` e os vídeos em `montaria/review_m2_aprovado/`.
- **Franja r3:** tiras retas de couro (`_tira`); a r2 tinha ponta fina de folha. Closes em `montaria/review_m1r3/`.
- **Mão do lado E na subida:**
  - o corpo sobe mais afastado do flanco (folga de 1,25; antes 0,9);
  - a mão fica a 0,55 da superfície (antes 0,45);
  - a pegada "cilha" foi para a borda da manta atrás da cilha;
  - a mão passa POR FORA da capa entre o flanco e a manta.
  - **Pior contato contra o búfalo:** lado E de -0,91 (20 quadros) para -0,41 (4 quadros); lado D de -0,58 para -0,29. Contra a sela, -0,19.
- **Montado (QA refeita com a sela r3):** igual ao da M2 (pé -0,24 na pelagem do flanco; coxa -0,14 na sela).
- **Textura e GLB** (`build/montaria/m3_textura_glb.py`, adaptado do Urso; saída em `montaria/export/sela/`):
  - UV única, bake Cycles 1024 (cor, normal, rugosidade e metal; metal/rugosidade empacotados no padrão glTF) e material único `M_Bufalo_Sela_Jogo`;
  - pesos limitados a 4 por vértice e normalizados;
  - correção: o `rig4` veio com o bake "selecionado → ativo" ligado (dos bakes da malha) e isso deu "No valid selected objects"; o script desliga.
  - **Arquivos:** `Bufalo_Colossal_Sela.glb` (2.5 MB: só a sela + armadura `Bufalo_Rig`, sem animação, texturas embutidas), `T_Bufalo_Sela_{Cor,Normal,MetalRug}.png`, `Bufalo_Colossal_Sela_Jogo.blend`, `sela_jogo_info.json` e `validacao_glb.json`.
  - **Validação ao reimportar** (`build/montaria/m3_validar_glb.py`): 11108 triângulos, 1 material, UV, armadura de 33 ossos, máx. 4 influências, 0 vértices sem peso, z 4.08–13.7.
    - O GLB tem 1 malha, 1 skin e 0 animações.
    - O "Icosphere" da reimportação é o formato de osso que o importador do Blender cria (o mesmo aparece no Urso).
  - **Comparação procedural × jogo** (mesmas câmeras): `montaria/review_m3/comparacao_procedural_jogo.png`.
- **Vídeos refeitos com a sela r3 e a subida corrigida:** `montaria/review_m2/`.
- **Roblox:** não testado. No Studio, conferir a convenção nova do Import 3D (osso girado 180° em Y; ver `memory/clipes-json-espelhados`) antes de usar os clipes JSON.

## Montaria M1 + M2: sela reforçada, subida, montado e descida (10/11/2026), pedido do usuário ("Montaria, sela, descida"); **APROVADO pelo usuário em 10/11/2026** (Blender; Roblox não testado)
- **Regra oficial (ficha):** montável só no Adulto, com "sela reforçada". O desenho da sela estava [PENDENTE], então tudo aqui é [PROPOSTA].
- **Método:** o da montaria aprovada do Urso v2 (que veio do Leão e do Crocodilo). Rig R4, malha e clipes aprovados não mudaram.
  - O gancho `BUFALO_MONTARIA=1` em `build/60_clipes.py` só age com a variável. Gerados de novo, os clipes aprovados saem idênticos (diferença 0,0).
- **M0, medidas** (`montaria/m0_dorso.json`): corcova até y ≈ -2 (z 15,7); atrás dela o dorso cai (y 0: 14,3; y 3: 12,2; y 5: 11,7).
- **M1, sela** (`build/montaria/m1_sela_bufalo.py` → `montaria/Bufalo_M1_sela.blend`, `montaria/m1_sela.json`; renders em `montaria/review_m1/`):
  - **Posição:** assento em y ≈ 4, onde a queda é mais suave (~14°), com a cabeça do arção no fim da corcova; quadril do cavaleiro em (0; 4,15; 13,0).
  - **Estrutura:** cunha atrás do assento para nivelar; cilha na barriga em y 2,1, entre as patas; o pé pousa sobre a manta, onde a perna do R15 mede 1,62 (o dorso é largo demais para um estribo pendurado).
  - **Visual "dos itens do búfalo":**
    - arção reforçado com placas de Chifre Leve (como os chifres) e cintas de ferro;
    - alça em forma de chifre curvo, com cordão de tendão enrolado;
    - franja de tiras de couro caindo pela borda da manta (como a barba e a capa felpuda);
    - adorno de chifre com pedra de Âmbar Solar.
  - **Materiais:** Couro das Planícies [OFICIAL] (assento, aba, cilha, apoios e franja), Pele de Antílope (manta), Tendão de Antílope, Chifre Leve, Âmbar Solar [OFICIAL] e Ferro.
  - **Contagem:** 12900 triângulos e 7 materiais, presa a `Bufalo_Rig` com os pesos da pele (sem cabeça, pescoço, barba e cauda).
  - **Correção r2:** as cores foram passadas para espaço linear (na r1 tudo saía creme) e a franja passou a cair pela borda (na r1 ficava desenhada sobre a manta).
- **M2, clipes do búfalo** (`build/montaria/clipes_montaria.py` → `montaria/clipes/Bufalo_Clipes_Montaria.blend` e os JSON):
  - `Montar_E/D` e `Desmontar_E/D` (10,8 s [PROPOSTA]): 0,3–4,3 deita (Deitar aprovado); 4,3–7,0 fica deitado olhando para o cavaleiro e cedendo ao peso; 7,0–10,8 levanta (Levantar aprovado).
  - Erro de IK de 0,0002, sem escorregão de casco.
- **M2, cavaleiro de teste** (`build/montaria/m2_demo_montaria.py` → `montaria/Bufalo_M2_montaria.blend`, `montaria/m2_qa.json`). Manequim R15 aproximado, não é rig R15 validado.
  - **Por que deitar:** deitado, o assento fica a ~9,5 (em pé, a ~13), então não se sobe do chão.
  - **Subida:**
    1. dois passos até a traseira dobrada;
    2. o pé da frente sobe no jarrete (~1,8–2,1), o de trás no joelho/coxa (~4,5);
    3. a mão da frente apoia no flanco e depois na cilha, a de trás no joelho e depois na borda da aba;
    4. o corpo sobe encostado no flanco, a perna de trás passa pela garupa e ele senta;
    5. o búfalo levanta com ele.
  - **Descida:** o mesmo caminho ao contrário, depois dois passos para longe.
  - **Apoios:** medidos na pele e na sela do búfalo deitado por raios vindos de fora, com a normal virada para fora; acompanham o osso.

**QA da subida e da descida** (folga negativa = a caixa de 1 stud do manequim entra no búfalo ou na sela; sola = pé mais baixo):

| Clipe | Pior contra o búfalo | Pior contra a sela | Sola mín. |
|---|---|---|---|
| Montar_E | LeftHand -0.91 (quadro 159) | LeftUpperLeg -0.11 (quadro 189) | -0.16 |
| Montar_D | RightHand -0.58 (quadro 164) | LeftHand -0.18 (quadro 172) | -0.17 |
| Desmontar_E | LeftHand -0.91 (quadro 168) | LeftUpperLeg -0.12 (quadro 137) | -0.17 |
| Desmontar_D | RightHand -0.53 (quadro 163) | LeftHand -0.19 (quadro 154) | -0.19 |

- **Lado E:** a mão e o antebraço da frente entram até 0,9 na pelagem junto da cilha, no trecho em que o corpo sobe colado ao flanco (cerca de 0,6 s). O lado D fica em -0,6. É a pendência principal.
- **Sola:** até -0,17 no agachamento antes do primeiro apoio (o pé gira com o joelho).
- **Montado** (`build/montaria/m2_montado.py` → `montaria/m2_montado.json`, cavaleiro preso a `Coluna1`): búfalo/sela por clipe: Repouso -0.19/-0.10; Andar -0.21/-0.10; Trote -0.22/-0.10; Corrida -0.24/-0.14; Arrancada -0.24/-0.14; Frenagem -0.23/-0.13; VirarE -0.21/-0.13; VirarD -0.23/-0.11; PastarEntrar -0.19/-0.09; Pastar -0.19/-0.09; Sacudir -0.20/-0.09; Susto -0.21/-0.10. O pior é o pé na pelagem do flanco e a coxa na aba, como no Urso.
- **Vídeos** (`montaria/review_m2/`): `Montar_E/D` e `Desmontar_E/D` nas vistas lado, 3/4 e close, em velocidade normal e `_lento`, mais `Montado_andar_trote_corrida_virar_sacudir.mp4`. Scripts: `build/montaria/m2_render_montaria.py`, `m2_render_montado.py`, `rodar_M2_render.sh`.

**Pendências:**
- Mão e antebraço na pelagem do lado E durante a subida.
- A franja tem pontas finas (formato de folha); tiras retas ficariam mais fiéis.
- Textura de jogo e GLB da sela (M3).
- Montado com a animação real do jogador R15 e a câmera (Studio, com autorização).
- **Roblox:** não testado.

## Clipes — lote 3 REVISADO (10/11/2026): Deitado pela nova referência do usuário; **APROVADO pelo usuário em 10/11/2026** (Blender; Roblox não testado)
- **Pedido:** refazer a pose Deitado pela imagem do usuário, corrigir Deitar e Levantar e revisar os demais clipes do L3, com regressão em L1 e L2.
- **Referência de postura:** `REFERENCIAS/planicies-douradas/bufalo-colossal/bufalo-colossal-deitado-referencia.png`. Copiada da área de transferência; SHA-256 8a826f7e…cf9d93, idêntico à origem.
  - A imagem rege só a postura. A aparência continua a E3/R4.
- **Rig:** os três `.blend` de clipes (L1, L2, L3) e o `rig4` têm o mesmo R4: 33 ossos, corpo com 17.158 triângulos, rígidos com 5.222 (mesmos hashes).
- **Preservado:** o lote 3 anterior em `anim_L3/` (gerador congelado em `anim_L3/60_clipes_lote3_avaliacao.py`), e L1, L2 e R4 intactos.
- **Saída:**
  - `anim_L3_revisao/Bufalo_Clipes_L3r.blend` (19 ações), `Bufalo_*.json` (agora com o apoio de cada casco por quadro) e `manifesto_clipes.json`;
  - QA em `contatos.json`, `estiramento.json`, `transicoes.json` e `sequencia_continuidade.json`;
  - renders em `render/`, comparações em `comparacao/` e cópia dos scripts em `scripts/`.

**Defeito do L3 anterior:** o Deitado era um animal ajoelhado.
- A garupa ficava sustentada pelas traseiras, com o jarrete a 4,0 do chão.
- O carpo dianteiro ficava a 2,15 do chão (canela vertical).
- O IK de 3 ossos não consegue dobrar o membro do bovino.

**Correções:**
- **Deitado:** descanso esternal.
  - **Corpo:** descida e inclinação calibradas para o peito tocar o chão (-0,20) e o ventre/bacia também (-0,12): descida 2,62, garupa 8,4° mais baixa.
  - **Dobra por FK resolvida pela geometria** (`resolver_dobra`):
    - dianteira: carpo no chão à frente do ombro, canela dobrada sob o antebraço, casco para trás;
    - traseira: jarrete atrás do quadril a 1,75 (a pele da canela é grossa; a 0,95 ela enterrava 0,84), canela deitada à frente, casco com a sola para baixo (com a quartela horizontal o talão entrava 0,8).
  - **Cabeça:** erguida (pescoço -20°, focinho para a frente), focinho a 4,7 do chão.
  - **Cauda:** pousada para o lado (ponta a 0,3).
  - **Loop:** só respiração e pequenos movimentos; boca fechada.
- **Deitar** (4,0 s):
  1. fareja e passa o peso para trás;
  2. as dianteiras sobem por IK e dobram enquanto a frente desce até os carpos tocarem o chão (altura ajoelhada calibrada: 6,0°);
  3. as traseiras dobram com o casco correndo rente ao chão, sustentando a garupa enquanto a bacia desce;
  4. assento final.
- **Levantar** (3,8 s), não é o Deitar ao contrário:
  1. balanço de impulso com a cabeça;
  2. as traseiras estendem junto com a garupa subindo (ajoelhado nos carpos);
  3. a dianteira E vai à frente e planta;
  4. o corpo sobe com a D estendendo;
  5. a E recua ao lugar; termina no quadro 0 do Repouso.
- **Transição das patas** entre em pé e dobrada: interpolação dos ÂNGULOS entre a solução de IK em pé (com o casco subindo como na caminhada) e a dobra.
  - Misturar a influência do IK trocava de solução: carpo e casco pulavam até 3,4 studs num quadro.
  - Uma correção contínua (partida quente, ≤ 3°/quadro) mantém o casco fora do chão.
- **Pastar:** dividido em PastarEntrar (1,5 s: a cabeça desce e a dianteira E dá um passo com arco), Pastar (loop de 4 s, busca lateral e mastigação discreta) e PastarSair (1,2 s).
  - A flexão do pescoço foi redistribuída: Pescoco2 de 0,30 para 0,14 (a crista esticava 0,76 → 1,96; agora → 1,86).
- **Sacudir:** 3,8 Hz (era 5,5; animal grande), onda da frente para trás com atraso e amortecimento.
- **Susto:** subida da cabeça em 0,2 s (era 0,12), peso para as traseiras sobre os cascos plantados.
- **Emendas:** todos os clipes do L3 partem do quadro 0 do Repouso e voltam a ele, que não é a pose neutra; antes, a cabeça dava um salto de 0,62 stud.

**QA (Blender; critérios técnicos [PROPOSTA]: pelo do peito/ventre pode comprimir até -0,25; casco até -0,05):**

| Clipe | Duração | Escorregão casco apoiado | Peito / ventre z mín. | Pele das pernas z mín. (vértices < -0,25) | Casco z mín. | Cabeça z mín. |
|---|---|---|---|---|---|---|
| Deitar | 4,0 s | 0 | -0,26 / -0,18 | -0,47 (12) | -0,038 | 1,08 |
| Deitado | 6,0 s loop | 0 | -0,22 / -0,15 | -0,41 (7) | +0,07 | 4,68 |
| Levantar | 3,8 s | 0 | -0,20 / -0,12 | -0,41 (7) | -0,019 | 0,65 |
| PastarEntrar / Pastar / PastarSair | 1,5 / 4,0 loop / 1,2 s | 0 | 0,64 / 1,69 | -0,04 (0) | -0,001 | 0,22–0,25 |
| Sacudir | 1,8 s | 0 | 1,59 / 2,35 | +0,10 | 0 | 2,85 |
| Susto | 1,6 s | 0 | 1,69 / 2,25 | +0,17 | 0 | 3,02 |

- **Emendas (rotação):** todas as do L3 ficam em ≤ 1,05°.
- **Sequência contínua** Repouso → Deitar → Deitado ×2 → Levantar → Repouso (`sequencia_continuidade.json`):
  - velocidade nas emendas ≤ 0,05 stud/quadro e aceleração ≤ 0,08, contra p99 de 0,50 e 0,27 dentro dos clipes;
  - maior velocidade de um ponto: 0,74 stud/quadro, a pinça do casco dobrando;
  - antes da correção havia saltos de até 3,4.
- **Regressão L1/L2:** os 8 JSON gerados de novo são idênticos aos aprovados (diferença máxima 0,0). Os renders de locomoção no mundo continuam valendo (`anim_L2/render/`).
- **Estiramentos localizados** (`estiramento.json`):
  - **sob o peito (Coluna3):** uma aresta de 1,07 → 2,28 no Deitado, comprimida contra o chão, escondida;
  - **antebraço dobrado:** 0,15 → 0,62, sob o peito;
  - **crista do pescoço no Pastar:** 0,76 → 1,86, visível de perto;
  - **barriga na curva (Coluna2):** 0,25 → 1,57, escondida;
  - as razões de 7× a 18× do Sacudir, Susto e Corrida são arestas minúsculas da boca (0,0001 → 0,001 stud), sem efeito visual.

**Diferenças restantes em relação à referência:**
- **Antebraço dianteiro:** na imagem aparece à frente; aqui fica sob a capa do peito, porque o corpo do modelo é mais fundo.
- **Cabeça:** um pouco mais baixa que na ilustração (o modelo carrega a cabeça baixa por anatomia).
- **Cauda:** pousa para o lado em vez de enrolar.

**Pendências:**
- Pele da canela traseira dobrada a -0,41 (7 vértices, provável tufo de pelo).
- Estiramento visível na crista do pescoço no Pastar.
- **Roblox:** não testado. Rig e malha não mudaram, portanto não houve nova exportação.

## Clipes — lote 3 (versão anterior, SUBSTITUÍDA pela revisão acima): Deitar, Deitado, Levantar, Pastar, Sacudir, Susto (10/11/2026)
- **Gerador:** `build/60_clipes.py`, estendido. Os clipes dos lotes 1 e 2 saem idênticos. Cópia da versão aprovada do lote 2: `anim_L2/60_clipes_lote2_aprovado.py`.
- **Saída:** `anim_L3/Bufalo_Clipes_L3.blend` (14 ações), `anim_L3/Bufalo_*.json` e `anim_L3/manifesto_clipes.json`. Os lotes 1 e 2 ficaram intocados.
- **Scripts novos:**
  - `build/64_quadros.py`: quadros parados para revisar poses.
  - `build/65_tronco_chao.py`: QA de tronco e cabeça contra o chão (`anim_L3/chao.txt`).
  - `build/rodar_L3_render.sh`: GIFs em `anim_L3/render/`.
- **Emendas:** `build/62_transicoes.py` → `anim_L3/transicoes.json`.
- **Durações:** [PROPOSTA].

**Clipes (comportamento de bovino):**
- **Deitar** (3,6 s): fareja o chão e AJOELHA primeiro nas dianteiras (carpos no chão, garupa alta), depois dobra as traseiras e assenta um pouco de lado.
  - As traseiras dobram com o jarrete para trás e o casco à frente, sob o ventre; as dianteiras dobram com a canela sob o antebraço.
  - Os polos do IK descem junto com a dobra; sem isso, o jarrete ficava alto e o casco ficava em pé.
  - A descida final é calibrada para o pelo do peito e do ventre ficar 0,15 abaixo do chão (pelo comprimido).
- **Deitado** (loop de 6 s): respira, rumina (mandíbula de lado), cabeça oscila, cauda abana.
- **Levantar** (3,6 s): o Deitar tocado ao contrário, que é a ordem real do bovino (traseiras primeiro, depois as dianteiras), com impulso do pescoço.
- **Pastar** (loop de 4 s): cabeça no capim com puxões curtos e mastigação, dianteira E um pouco à frente.
  - Só o pescoço não leva o focinho ao chão (com 70° ainda ficava a 0,9 stud). Por isso a frente do corpo inclina 6,8° (calibrado) e o focinho chega a 0,25.
- **Sacudir** (1,8 s): onda da frente para trás (cabeça, capa/corcova, garupa, cauda), com os cascos plantados.
- **Susto** (1,4 s): recua o peso para as traseiras com a cabeça alta e volta ao repouso, com os cascos plantados.

**QA no Blender:**

| Clipe | Duração | Erro IK máx. | Escorregão do casco apoiado | Casco z mín. | Tronco / cabeça z mín. | Emenda do loop | Estiramento p99 / máx. (arestas > 2×) |
|---|---|---|---|---|---|---|---|
| Deitar | 3.6 s | 0.0003 | 0.0 | 0.0 | -0.15 / 0.172 | — | 1.651 / 3.805 (102) |
| Deitado | 6.0 s loop | 0.0003 | 0.0 | 0.005 | -0.168 / 2.098 | 0.0° | 1.684 / 4.814 (114) |
| Levantar | 3.6 s | 0.0003 | 0.0 | 0.0 | -0.15 / 0.153 | — | 1.651 / 3.805 (102) |
| Pastar | 4.0 s loop | 0.0007 | 0.0 | -0.001 | 0.569 / 0.042 | 0.0° | 1.608 / 8.099 (119) |
| Sacudir | 1.8 s | 0.0 | 0.0 | -0.0 | 1.584 / 2.898 | — | 1.263 / 21.143 (14) |
| Susto | 1.4 s | 0.0 | 0.0 | -0.0 | 1.704 / 3.117 | — | 1.421 / 10.533 (49) |

**Emendas** (maior diferença de rotação de um osso):
- Repouso → Deitar: 2.11°
- Deitar → Deitado: 2.85°
- Deitado → Levantar: 2.85°
- Levantar → Repouso: 2.11°
- Sacudir e Susto saem do repouso e voltam a ele: 2.11° / 2.11°
- Repouso → Pastar é cross-fade no jogo, porque a cabeça desce e a dianteira avança 0,6 (51° no antebraço). Sugestão de 0,4 a 0,5 s.

**Correções feitas nesta etapa:**
- Polos do IK dobrando junto com as patas.
- Rotação do casco dobrado: +130° nas dianteiras e +10° nas traseiras. Com −75° a sola das traseiras ficava virada para a frente.
- Pastar por inclinação do corpo.
- Impulso do Levantar de 10° para 5°: com 10°, o focinho entrava 0,08 no chão.
- Cauda do Deitado zerada em t = 0 (emenda de 5,5° → 2,9°).

**Pendências e limitações:**
- **Deitado:** compressão natural nas dobras das patas (até cerca de 114 arestas > 2× por quadro, escondidas sob o corpo).
- **Pastar:** o casco dianteiro avança no cross-fade.
- **Sacudir e Susto:** o máximo isolado de estiramento é de 21× e 10,5× numa única aresta, que não localizei (o p99 está normal).
- **Roblox:** não testado.

## Clipes — lote 2: Trote, Corrida, Arrancada, Frenagem, Virar E/D (10/11/2026), pedido do usuário; **APROVADO pelo usuário em 10/11/2026** (Blender; Roblox não testado)
- **Gerador:** `build/60_clipes.py`, o mesmo do lote 1, estendido. Repouso e Andar saem idênticos ao lote 1 aprovado (mesmas métricas). Cópia da versão aprovada do lote 1: `anim_L1/60_clipes_lote1_aprovado.py`.
- **Saída:** `anim_L2/Bufalo_Clipes_L2.blend` (8 ações: as 2 do lote 1 + 6 novas), `anim_L2/Bufalo_*.json` (ponte JSON → KeyframeSequence) e `anim_L2/manifesto_clipes.json`. O lote 1 em `anim_L1/` ficou intocado.
- **Renders no mundo:** `build/rodar_L2_render.sh` → `build/61_render_clipes.py` (agora com velocidade variável e curva) + `build/63_gifs.py` → `anim_L2/render/*.gif`.
- **Emendas entre clipes:** `build/62_transicoes.py` → `anim_L2/transicoes.json`.
- **Parâmetros:** todas as velocidades, a velocidade de curva e as durações são [PROPOSTA] e parâmetro técnico, não regra do jogo.

**Clipes:**
- **Trote** (loop de 0,9 s): pares diagonais, passada de 3,4, cabeça um pouco mais baixa que no Andar.
- **Corrida** (loop de 0,6 s = 18 quadros exatos): galope rotatório pesado de carga.
  - Corpo 0,55 mais baixo; coluna flexiona e estende.
  - Cabeça baixa à frente com os chifres apontados, compensando a oscilação da cernelha. O focinho fica a ≥ 1,18 stud do chão (com 14° de pescoço ficava a 0,85; reduzido para 10°).
- **Arrancada** (2,17 s, sem loop): parte do repouso, firma por 11 quadros (peso para trás, cabeça baixa) e acelera em 3 ciclos. O último quadro é o quadro 0 da Corrida.
- **Frenagem** (1,6 s, sem loop): parte do quadro 0 da Corrida e a passada encolhe até parar.
  - O traseiro senta e a frente não sobe (a Coluna1 compensa a pelve).
  - O corpo fica baixo enquanto as patas ainda estão abertas, e o clipe termina no repouso.
- **VirarE / VirarD** (loop de 1,6 s): o Andar em curva larga de 15°/s a 2,93 studs/s, raio ≈ 11 studs [PROPOSTA]. Curva fechada é fraqueza oficial, por isso a curva é lenta.
  - O casco apoiado percorre o arco em torno do centro instantâneo de rotação e gira junto.
  - Pescoço e cabeça olham para dentro da curva; o corpo inclina um pouco.

**Correções feitas nesta etapa:**
- **Alcance da dianteira:** a dianteira (quase reta no repouso) passava do alcance no fim do apoio, com erro de IK de 0,21 a 0,25 no trote/galope. O centro da passada das dianteiras foi movido 0,5 à frente, só nos clipes do lote 2.
  - Na arrancada e na frenagem, esse centro muda só durante o balanço; mudando no apoio, o casco escorregava 0,02 por quadro.
- **Emenda do galope:** a duração de 0,62 s não fechava em quadros inteiros (emenda de 11°); passou a 0,60 s.
- **Frenagem:** o erro de IK de 0,53 a 0,81 vinha de a pelve sentar e levantar a frente. Passou a 0,0005 com a compensação na Coluna1 e o corpo baixo por mais tempo.
- **Curva:** o método de girar e depois transladar (vindo do Urso) deixava escorregão de 0,026 e erro de IK de 0,84 com 30°/s. Com o arco em torno do centro instantâneo e 15°/s, o erro caiu para ≤ 0,064 e o escorregão para ≤ 0,011.

**QA no Blender:**

| Clipe | Duração | Velocidade studs/s [PROPOSTA] | Erro IK máx. | Escorregão do casco apoiado (mundo, por quadro) | Casco z mín. | Emenda do loop | Estiramento p99 / máx. (arestas > 2×) |
|---|---|---|---|---|---|---|---|
| Trote | 0.90 s loop | 7.56 | 0.0002 | 0.0 | -0.0 | 0.0° | 1.318 / 6.808 (25) |
| Corrida | 0.60 s loop | 15.79 | 0.0006 | 0.0001 | -0.0 | 0.0° | 1.419 / 10.485 (28) |
| Arrancada | 2.17 s | 0→15.79 (perfil) | 0.0297 | 0.0006 | -0.001 | — | 1.421 / 10.485 (28) |
| Frenagem | 1.60 s | 15.79→0 (perfil) | 0.0005 | 0.0006 | -0.0 | — | 1.424 / 10.219 (21) |
| VirarE | 1.60 s loop | 2.93 | 0.0236 | 0.008 | -0.0 | 0.0° | 1.548 / 6.188 (98) |
| VirarD | 1.60 s loop | 2.93 | 0.0638 | 0.011 | -0.0 | 0.0° | 1.502 / 6.339 (85) |

Referência do lote 1 aprovado (Andar): erro de IK 0,046, escorregão 0,0076, p99 1,23 / máx. 5,6 (11 arestas).

**Emendas entre clipes** (maior diferença de rotação de um osso):
- Arrancada → Corrida: 0.47°
- Corrida → Frenagem: 1.14° (a frenagem já encolhe o próximo pouso)
- Frenagem → Repouso: 2.11°
- Repouso → Arrancada: 2.11°
- Andar ↔ Trote ↔ Corrida ↔ Virar são marchas diferentes: o jogo faz cross-fade (sugestão de 0,2 a 0,3 s). As diferenças de fase (até 58° no antebraço) são esperadas.

**Pendências e limitações:**
- **Curva:** estiramento embaixo do peito, do lado de dentro da dianteira de dentro da curva (cerca de 100 arestas > 2× no pior quadro). Fica escondido sob a capa nas vistas normais.
- **Galope:** estica a crista do pescoço junto da escápula (já previsto na revisão R3).
- **Habilidades:** clipes de investida/carga como habilidade aguardam o kit oficial.
- **Roblox:** não testado; os clipes não foram enviados ao Studio.

## Clipes — lote 1: Repouso e Andar (10/11/2026), pedido do usuário; **APROVADO pelo usuário em 10/11/2026** (Blender; Roblox não testado)
- **Gerador:** `build/60_clipes.py`, adaptado do gerador aprovado do Urso v2 e aplicado sobre o rig R4 aprovado.
- **Saída:** `anim_L1/Bufalo_Clipes_L1.blend` (ações `Bufalo_Repouso` e `Bufalo_Andar`), `anim_L1/Bufalo_*.json` (formato da ponte JSON → KeyframeSequence) e `anim_L1/manifesto_clipes.json`.
- **Renders:** `build/61_render_clipes.py` → `anim_L1/render/`.
- **Pernas:** IK de 3 ossos por pata.
  - Dianteira: Braco–Antebraco–Canela, com o carpo dobrando para a frente.
  - Traseira: Coxa–Perna–CanelaTras, com o jarrete para trás.
  - A Quartela copia o alvo: casco plano no apoio, dobra leve do boleto no balanço (25°; com 48° o casco virava "espeto").
- **Repouso** (10 s, loop):
  - respiração no tórax;
  - corcova e capa com atraso;
  - transferência de peso entre as traseiras;
  - cabeça e pescoço oscilando devagar, boca solta com a respiração;
  - barba e cauda balançando.
- **Andar** (1,6 s, loop): sequência lateral de 4 tempos, passada de 3,0, corpo 0,25 mais baixo (a dianteira é quase reta no repouso).
  - O casco apoiado fica amarrado ao deslocamento.
  - A cabeça baixa acena com as dianteiras e a pelve rola com as traseiras.
  - Corcova e capa com atraso; escápulas acompanhando; cauda em onda.
  - **Velocidade:** 2.93 studs/s. É [PROPOSTA] e parâmetro técnico, não regra do jogo.

**QA no Blender:**

| Clipe | Erro IK máx. | Escorregão do casco apoiado (mundo) | Casco z mín. | Emenda do loop | Estiramento p99 / máx. (arestas > 2×) |
|---|---|---|---|---|---|
| Repouso | 0.0 | 0.0 | -0.0 | 0.0° | 1.09 / 3.726 (3) |
| Andar | 0.0457 (dianteira E no alcance máximo) | 0.0076 | -0.0 | 0.0° | 1.228 / 5.589 (11) |

- O casco em balanço é mantido acima do chão: o gerador mede a malha e sobe o alvo quando precisa.
- **Vídeos:** `anim_L1/render/Andar_{lado,34,frente}.gif` (andando no mundo sobre chão xadrez de 1 stud) e `anim_L1/render/Repouso_{lado,34,frente}.gif`.
- **Roblox:** não testado. Clipes ainda não enviados ao Studio.

## E4 + R4 (09/11/2026): cauda como peça própria, pedido do usuário ("Refazer a cauda"); **R4 APROVADO pelo usuário em 10/11/2026** (rig e deformação no Blender; clipes e Roblox pendentes)
- **Arquivos preservados:** E3 e R3 continuam como estavam.
- **Cadeia completa:** `build/rodar_E4_R4.sh`.
- **Arquivos novos:**
  - malha: `low/Bufalo_E4_low.blend`, `Bufalo_Colossal_E4_jogo.blend`, `Bufalo_Colossal_E4_partes.blend`;
  - texturas: `tex/jogo5` (malha) e `tex/jogo6` (com boca);
  - rig: `rig4/Bufalo_R4_rig.blend`;
  - exportação: `export/Bufalo_Colossal_R4_rig.glb`;
  - evidências: `review/cauda/` e `review/rig/r4/`.

**Problema:** no volume da malha de jogo (raio 0,25), a cauda se fundia à nádega e à coxa direita. Peso nenhum deixava ela balançar sem rasgar (R3).

**Como foi refeita:**
1. **Seleção na fonte** (`build/56_cauda_cascas.py`): 112 cascas da cauda na fonte HIGH, mais a haste da raiz. São 65 mil vértices da fonte; seleção conferida em `review/cauda/sel.png`.
2. **Corpo** (`19_retopo.py` com `CAUDA_MASCARA`): a cauda sai do volume do corpo e da barreira do preenchimento. A garupa fica lisa e fechada por baixo.
3. **Peça própria da cauda:** volume de raio 0,14 (com raio 0,07 cada mecha virava lâmina e a redução picotava em cacos), redução para 1.498 triângulos, cacos soltos descartados (1 ilha de 749 vértices). A raiz fica encaixada na garupa.
4. **Bake, pelagem e AO** como na E3. Nos scripts, a ilha da cauda conta como corpo, e não como peça rígida (`32_separar.py`, `28_medidas_qa.py`, `30_pelagem.py`).
5. **Boca** (`41_boca.py`): as outras ilhas saem antes do booleano e voltam depois. O booleano exato "comia" a cauda encaixada.
6. **Pesos** (`50_pesos_r3.py` com `CAUDA_LIVRE=1`): só a peça da cauda usa Cauda1–4, pela posição ao longo da cadeia, com a raiz misturada à Pelve. A garupa não tem peso de cauda. Ficaram todas as correções do R3.

**Resultados:**
- **Aparência em repouso:** igual à E3 por trás e pelo lado (`review/rig/r4/_E3_x_E4.png`). A cauda tem a mesma forma, comprimento e cor, com o tufo um pouco mais cheio.
- **Cauda balançando:** inteira, sem rasgar a garupa. Máximo de 1,6×, nenhuma aresta acima de 2× (`review/rig/r4/_cauda.png` R3 × R4).
- **GIFs** (`review/rig/r4/gifs/*.gif`): 11 sequências, incluindo `cauda_balanca_E/D`, todas com deriva final 0.
- **Demais poses:** iguais ao R3 (`review/rig/r4/diag_R4/diagnostico.json`).
- **Reimportação** (`review/rig/r4/reimport_deformacao_R4.json`): desvio máximo de 0,0006 stud em todas as poses, inclusive a cauda.

**GLB de produção** (`review/rig/r4/validacao_glb_R4.json`), 7,23 MB:

| Item | Resultado |
|---|---|
| Ossos | 33 |
| Corpo | 17.158 triângulos (pele + cauda 1.498 + boca), no máximo 4 influências |
| Rígidos | 5.223 triângulos |
| Material | 1 |
| Texturas | 3 de 1024 |

- **Triângulos artificiais:** só 1 agora (Raiz, osso no chão que não deforma). No R3 eram 4: a cauda passou a ter pele real.
- **Roblox:** não testado.

## R3 (09/11/2026): revisão de deformação do rig, pedido do usuário; EM AVALIAÇÃO
O R2 foi preservado. Novos arquivos:
- `rig/Bufalo_R3_rig.blend`, gerado por `build/50_pesos_r3.py` a partir do R2;
- `export/Bufalo_Colossal_R3_rig.glb`;
- evidências em `review/rig/r3/`.

Não houve uso do Roblox Studio.

**Diagnóstico** (`build/48_diag_deformacao.py`, `49_closes_deformacao.py`, `52_boca_close.py`, `51_corte_boca.py`):
- As poses do R2 foram repetidas com os mesmos ângulos, mais o outro lado de cada pata e da cabeça.
- Cada extremo foi localizado com comprimentos absolutos, região e pesos.

| Defeito real (R2) | Causa | Correção no R3 |
|---|---|---|
| Espeto de 3,1 stud da canela dianteira D ao flexionar a traseira E | Pele da canela D com até 0,63 de `QuartelaTrasE` (heat) | Pata exclusiva: abaixo do tronco, só ossos da pata mais próxima; entre as patas, a coluna domina |
| Bochecha e capa da cabeça puxadas 1,5 stud ao virar | Lateral da cabeça com 0,2–0,5 de Braco/Escapula | Nenhum osso de pata à frente de y −9,0; cadeia Coluna3 → Pescoco → Pescoco2 → Cabeca em funções-triângulo (sem degrau) |
| Mandíbula puxando garganta e peito na carga | `Mandibula` vazou para y −8,4 | Mandibula só à frente da articulação (y < −10,9) |
| Cantos da boca abrindo em painéis verticais | Corte seco cabeça/mandíbula na pele lateral fora da fenda | Corte seco só dentro da fenda; bochecha com degradê largo (canto em V) |
| Capa do ombro esticando ao erguer a pata | `Braco` com peso acima da articulação do ombro | Braco só abaixo do ombro; acima, Escapula |
| Ossos da cauda fora da cauda (em x = 0) | Pivô errado: a cauda do modelo pende para −X (x −1,7…−2,7) | Cadeia reposicionada pelos centros de fatias da cauda real |
| Cauda rasga em lascas ao balançar (descoberto no R3) | A cauda está **fundida** à nádega e à coxa direita no volume da malha de jogo (raio 0,25) | **Pendente** (topologia). No R3 a cauda copia o peso da pele vizinha: acompanha a nádega sem rasgar, mas ainda não balança sozinha |

**Testadas e descartadas para a cauda:** pesos por 1/d⁴, degradê pela cadeia e só a ponta livre. As três rasgam, porque o problema é a pele fundida.

**Métricas R2 → R3** (mesmas poses; `review/rig/r3/diag_R2` e `diag_R3`, `diagnostico.json`):

| Pose | >2× R2 → R3 | Maior ganho (stud) R2 → R3 | Pior ponto restante do R3 (comprimento antes → depois) |
|---|---|---|---|
| Cabeça baixa (carga) | 63 → 60 | 0,92 → 1,02 | Crista do pescoço e peito (0,086 → 0,459). É a pele de cima esticando com a cabeça baixa; sem rasgo na textura |
| Cabeça virada | 105 → 50 | 1,51 → 0,96 | Espalhado ao longo do pescoço, não mais concentrado na bochecha |
| Cabeça virada (outro lado, novo) | 29 → 32 | 0,73 → 0,90 | Capa alta do pescoço (0,21 → 0,65) |
| Boca aberta 24° | 77 → 90 | 0,62 → 0,49 | Lábios (0,038 → 0,53): arestas minúsculas da borda da fenda. O canto em V distribui o esticamento por mais arestas |
| Dianteira E erguida | 46 → 27 | 0,85 → 0,84 | Flanco atrás do ombro (0,20 → 0,86) |
| Dianteira D erguida (novo) | 30 → 21 | 0,81 → 0,78 | Flanco (0,40 → 1,08) |
| Traseira D flexionada | 24 → 31 | 0,68 → 0,96 | Nádega junto à cauda fundida (0,22 → 1,00). Piorou porque a cauda agora segue a coxa |
| Traseira E flexionada (novo) | 44 → 18 | **3,12 → 1,02** | Flanco; o espeto sumiu |
| Cauda | 0 → 0 | 0,11 → 0,01 | A cauda não balança (pendência acima) |

- **Compressão:** de 0 a 11 faces abaixo de 15% da área por pose, nas dobras naturais (axila na pata erguida, garganta e peito na carga). Não houve colapso visível nos closes.
- A razão de estiramento sozinha engana em arestas minúsculas. Os closes e o mapa de calor (`review/rig/r3/R2_x_R3_poses.png`) são a evidência visual.

**Repouso → pose → repouso:** deriva 0,0 em todas as poses e nos 9 GIFs (`review/rig/r3/gifs/*.gif`):
- boca abrindo e fechando;
- cabeça descendo e voltando;
- giro para a direita e para a esquerda;
- as 4 patas;
- movimento combinado de carga.

Em repouso, o R3 é igual à E3 aprovada. Comparando as vistas `review/rig/r3/repouso_E3` × `repouso_R3`, só de 5 a 40 pixels diferem, todos na linha da boca do R1.

**Malha exportada e reimportada** (`build/55_validar_reimport.py`):
- Um GLB de teste com as poses como ação foi reimportado numa cena vazia.
- A pele posada reimportada difere da original em no máximo **0,0006 stud** em todas as poses (`review/rig/r3/reimport_deformacao_R3.json`).
- Os pesos (4 influências, normalizados) e os ossos sobrevivem ao glTF. Nenhuma correção depende de modificador do Blender.

**GLB de produção** (`build/47_exportar_rig.py`; `review/rig/r3/validacao_glb_R3.json`), 7,09 MB, sem animações:

| Item | Resultado |
|---|---|
| Ossos | 33 |
| Corpo | 15.648 triângulos, no máximo 4 influências |
| Rígidos | 5.226 triângulos, 1 influência |
| Material | 1 (o mesmo nas duas peças) |
| Texturas | 3 de 1024 |

- **Triângulos artificiais (degenerados):** 4, para preservar Raiz, Cauda2, Cauda3 e Cauda4, ossos sem peso de pele que sumiriam no Roblox. No R2 eram 2. O aumento vem da cauda fundida.
- **Roblox:** não testado.

**Pendências:**
1. **Cauda como peça própria.** Refazer só a cauda a partir das cascas da fonte HIGH, com volume fino como nos cascos, separada da nádega, e assar de novo essa região. Muda a geometria aprovada da cauda: precisa da aprovação do usuário.
2. **Esticamento natural restante** na crista do pescoço (carga) e no flanco atrás do ombro (pata erguida): revisar com os clipes reais.
3. Clipes de produção e teste no Roblox.

## R1 + R2 (09/11/2026): boca e rig ungulado, pedido do usuário ("Começar o rig"); EM AVALIAÇÃO
Base: `Bufalo_Colossal_E3_partes.blend` (aparência aprovada; não alterado). Pasta de trabalho: `rig/`. Nada foi feito no Roblox.

**R1, boca** (`build/41_boca.py` → `rig/Bufalo_R1_boca.blend`, medidas em `rig/boca.json`):
- **Corte:** booleano exato no corpo. Uma fenda fina segue a linha dos lábios (z 5,47 na frente até a comissura em y −12,2), e duas cavidades ficam atrás dos lábios, com paredes de 0,3 na frente e cerca de 0,1 embaixo.
- **Sem dentes nem presas.** O resultado é limpo (0 arestas não-manifold) e o corpo foi de 14.600 para 15.648 triângulos.
- **Interior:** usa um canto livre do atlas, a mesma textura das duas peças. É quase preto junto aos lábios e vermelho-escuro no fundo, fosco (rugosidade 0,9).
- **Texturas:** as aprovadas ficam em `tex/jogo3`; as cópias com a boca, em `tex/jogo4`.
- **Prévia:** `review/rig/boca_previa.png`. Fechada, aparece só uma linha fina; a abertura dessa prévia é provisória, sem pesos.
- A primeira tentativa furava os lábios e o queixo (fenda vermelha larga com a boca fechada) e foi corrigida.

**R2, rig** (`build/44_rig.py` → `rig/Bufalo_R2_rig.blend`): 33 ossos com os nomes do jogo.
- **Base:** `Raiz`, no chão, sem deformar.
- **Coluna e cabeça:** `Pelve`, `Coluna1–3` (a 3 é a cernelha/corcova), `Pescoco`, `Pescoco2`, `Cabeca`, `Mandibula` (articulação em y −11,2, z 6,05), `Barba`, `Corcova`.
- **Cauda:** `Cauda1–4`.
- **Dianteiras (E/D):** `Escapula`, `Braco`, `Antebraco`, `Canela`, `Quartela`.
- **Traseiras (E/D):** `Coxa`, `Perna`, `CanelaTras`, `QuartelaTras`, com o joelho à frente e o jarrete atrás.
- **Lados:** E = lado esquerdo do animal (+X); D = direito (−X). A frente é −Y.

**Pesos** (lição do Urso v2):
- heat num proxy voxel 0,12 → Data Transfer para a pele;
- cabeça à frente do pescoço só com Cabeca/Mandibula/Barba;
- mandíbula com corte nítido na frente da comissura e degradê atrás;
- interior da boca: o piso vai para a Mandibula e o teto para a Cabeca;
- abaixo do boleto, a pele segue a Quartela;
- suavização, no máximo 4 influências, normalização;
- **peças rígidas:** os 2 chifres com peso 1,0 na Cabeca; cada casco (2 dedos) com 1,0 na Quartela da sua pata.

**Teste de deformação** (`build/45_poses.py`, `build/46_prancha_rig.py`; `review/rig/R2_prancha.png`, `review/rig/_r2_det.png`, `review/rig/poses_r2/estiramento.json`). Estiramento = comprimento da aresta posada ÷ repouso:

| Pose | p99 | máx | arestas > 2× |
|---|---|---|---|
| Cabeça baixa (carga) | 1,47 | 3,53 | 63 |
| Cabeça virada | 1,54 | 4,62 | 105 |
| Boca aberta 24° | 1,16 | 18,4 (arestas minúsculas da fenda; invisível no render) | 77 |
| Pata dianteira E erguida | 1,35 | 5,32 | 46 |
| Pata traseira D flexionada | 1,26 | 2,92 | 24 |
| Cauda | 1,00 | 1,30 | 0 |

**Exportação** (`build/47_exportar_rig.py` → `export/Bufalo_Colossal_R2_rig.glb`, 7,09 MB; `review/rig/validacao_glb_R2.json`):
- Reimportação válida: 33 ossos, nenhum sem grupo.
- Corpo com 15.648 triângulos e no máximo 4 influências; rígidos com 5.224 e 1 influência.
- Texturas de 1024; caixa z 0…16,01.
- `Raiz` e `Cauda4` receberam um triângulo invisível (osso sem peso some no Roblox).

**Pendências do rig:**
- A `Cauda4` ficou sem peso de pele: o tufo segue a `Cauda3`. Ajuste simples, se o tufo precisar balançar sozinho.
- Os picos de estiramento ficam em mechas da capa perto do ombro e do pescoço. Revisar com clipes reais.
- Clipes, IK e teste no Roblox: não feitos.

## Peças separadas (09/11/2026), decisão do usuário: "Separar chifres/cascos"
Objetivo: abrir espaço para a boca sem passar de 20 mil triângulos por MeshPart.
- **Script:** `build/32_separar.py`. Parte de `Bufalo_Colossal_E3_jogo.blend` (aprovada, não alterada) e gera `Bufalo_Colossal_E3_partes.blend`.
- **Exportação:** `export/Bufalo_Colossal_E3_partes.glb` (6,66 MB), validado por reimportação em `review/validacao_glb_E3_partes.json`.

| Peça | Triângulos | Vértices | Destino no rig |
|---|---|---|---|
| `Bufalo_Colossal` (corpo) | 14.600 | 7.302 | pele com pesos; recebe a boca (folga de ~5,4 mil até 20 mil) |
| `Bufalo_Colossal_Rigidos` (2 chifres + 4 cascos com 2 dedos cada) | 5.222 | 2.581 | peças rígidas: chifres no osso da cabeça, cascos nos ossos das patas |

- **Material e UV:** as duas peças usam o mesmo material (`M_Bufalo_Colossal`), as mesmas 3 texturas de 1024 e a mesma UV.
- **Topologia:** 0 faces degeneradas, 0 bordas abertas, 0 arestas não-manifold, normais coerentes nas duas.
- **Aparência:** igual à aprovada. O render 3/4 das duas peças comparado ao da E3 (`review/E3_partes/ref34.png` × `review/E3/ref34.png`) teve diferença máxima de 1 nível de cor e 0 pixels acima de 8.
- **Roblox:** nada importado nem testado.

## E3 (09/11/2026): patas mais divididas e pelagem melhor — APROVADA pelo usuário em 09/11/2026 ("Aprovar E3")
Pedido: "divida mais as patas, como está na referência, e melhore a qualidade da pelagem, como na referência".

**Entrega atual:** `Bufalo_Colossal_E3_jogo.blend` e `export/Bufalo_Colossal_E3.glb`.
- Texturas em `tex/jogo3/`, com mestre de 2048 e jogo de 1024.
- A E2 foi preservada.
- A cadeia completa roda com `build/rodar_E3.sh`.

**Cascos fendidos:**
- Na fonte do Meshy o vão entre os dois dedos era de ~0,07 stud, e o volume do corpo (raio 0,25) o fechava.
- Agora cada casco é uma peça própria (até z = 1,0), com volume fino de 0,025 e redução para ~600 triângulos.
- A fenda é aberta por **booleano exato com uma cunha**: 0,30 de largura embaixo, 0,06 a 0,85 de altura.
- O plano da fenda de cada casco foi medido na **imagem da sola** (`29_fendas.py` → `review/fendas.json` e `review/fendas.png`).
- Medidas geométricas simples erravam o eixo: a sola não é plana e a fonte é casca oca.
- O corpo termina dentro do casco, como nos chifres.

**Pelagem** (`31_ao.py` + `30_pelagem.py`, sempre a partir dos mapas sem fios, `*_sem_fios.png`):
- **AO da HIGH** multiplicada no albedo: só escurece os vãos (normalizada pelo percentil 80, mínimo de 0,55). Cada mecha da capa fica separada por sombra, como na referência.
- **Fios finos:** LIC de ruído ao longo do sentido do pelo (para baixo e para trás), com contraste de 0,14 na cor e 0,5 no relevo. Só no pelo; chifres, cascos e nariz ficam de fora.
- **Topo da corcova e da capa** clareado e puxado para o ocre (+30%), escurecendo para baixo, como na referência.
- A primeira tentativa de fios (contraste 0,30) ficou parecida com veio de madeira e brilhante, e foi descartada.

**Contagens (reimportação do GLB):**
- **19.822 triângulos:** corpo 14.600, chifres 2 × 1.100, cascos ~4 × 755 com as fendas.
- **Topologia:** 9.883 vértices; 0 faces degeneradas, 0 bordas abertas, 0 arestas não-manifold, normais coerentes.
- **GLB:** 6,66 MB, texturas de 1024.
- **UV:** 379 ilhas, 44% de ocupação, ~19 px/stud em 1024.
- **Desvio LOW→HIGH:** média de 0,039 stud. Nos cascos, p95 de 0,067.
- **IoU 3/4:** 0,924 (indicativo).
- **Medidas:** cernelha de 15,8 (medida na vertical das patas dianteiras, que mudou um pouco com os cascos novos); corcova com 16,01.

**Atenção ao orçamento:** 19,8 mil triângulos fica perto do limite de 20 mil por MeshPart que o projeto usa. A boca (mandíbula e interior), quando entrar, não cabe na mesma peça. Opções:
- reduzir o corpo para cerca de 13,5 mil;
- separar chifres e cascos em outro MeshPart.

**Pranchas:**
- `review/E3_antes_depois.png`: referência × E2 × E3 na mesma câmera, com capa e cascos;
- `review/E3_closes.png`: cascos de frente e de trás, capa, rosto;
- `review/E3_prancha.png`: 3/4, sobreposição e vistas reconstruídas.

**Diferenças que restam:**
- A capa da referência é um pouco mais clara e menos avermelhada no meio.
- Os fios da referência são mais longos e macios. A densidade da textura de jogo (1024) limita o detalhe.
- O topo do casco é um corte plano, coberto pela franja na maioria dos ângulos.
- As diferenças de chifre e rosto da E2 continuam.

**Roblox:** não testado.

**Estado:** modelo visual adulto concluído **no Blender**, aguardando a avaliação do usuário. Não está aprovado.
- **Não feito:** rig, animações, sela, Studio e sistemas de jogo.
- **Roblox:** nada importado nem testado.
- As versões antigas em `BLENDER/Criaturas/Blockouts/Bufalo_Colossal/` foram preservadas e não foram usadas.

## Referências
- **Principal**, aprovada pelo usuário em 09/11: `REFERENCIAS/planicies-douradas/bufalo-colossal/bufalo-colossal-referencia-principal.png`.
  - Copiada sem alteração da imagem de origem; mesmo SHA-256 `582fd642…d7cf`.
  - Também em `ref/`.
- **Secundária:** `REFERENCES/03_CREATURES/04-bufalo-serpente-marinha-leviata-cerbero.png`, só o quadrante 01 (identidade).
- Há **uma única vista 3/4**. Frente, perfis, traseira e topo são **reconstruções**, e as pranchas dizem isso.

## Escala (1 unidade Blender = 1 stud; frente em −Y, Z para cima, pés em Z = 0)
- **Oficial (RPG_02):** 14–18 studs até os ombros.
- **Medida de trabalho [PROPOSTA]:** cernelha = 16,0 studs.

| Medida (malha de jogo) | Valor |
|---|---|
| Cernelha (topo do dorso na vertical das patas dianteiras) | **15,99** |
| Topo da corcova | 16,01 (logo atrás da cernelha, y = −4,2) |
| Garupa | 10,94 |
| Ponta dos chifres | 12,49 (abaixo do topo da corcova; cabeça baixa, como na referência) |
| Comprimento total com cauda | 26,88 |
| Largura máxima (chifres/capa) | 12,39 |

Comprimento e largura saíram da referência e **não são regra oficial**.

## Como foi feito (scripts em `build/`, em ordem)
1. **`00_mascara_ref.py`:** máscara de silhueta da referência (`ref/mascara_ref.png`).
2. **`01_meshy_img3d.py`:** 1 geração Image to 3D no Meshy, autorizada pelo usuário em 09/11.
   - Custo: **30 créditos**; o saldo passou de 514 para 484.
   - Saída em `meshy/`: sopa de 3,9 milhões de triângulos em 4.211 cascas soltas, com textura PBR 4K.
3. **`02_normalizar.py`:** orientação, escala pela cernelha (16) e alinhamento da coluna.
   - O Meshy herdou o ângulo da foto: o tronco estava girado 14,75° em Z.
   - Arquivo: `Bufalo_Ref_E0_meshy.blend`.
4. **`03_ajustar_camera.py`:** câmera casada com a referência por IoU de silhueta (`review/camera_ref.json`).
   - Só a câmera foi ajustada, sem deformar o modelo.
5. **`11_cascas.py`:** tabela de cascas, com cor média por casca (`review/cascas_E0.json`).
   - Os chifres foram identificados por casca; a cor por vértice não os separa do pelo.
6. **`09_endireitar_cabeca.py`:** pose neutra. A cabeça vinha virada para a câmera da foto.
   - Correção por simetria espelhada, sem contar os chifres: guinada de 13,5°, rolagem de −5,25° e deslocamento de 0,71.
   - Assimetria média passou de 1,13 para 0,30 stud (`review/E1_cabeca.json`).
7. **`13_chifres_simetricos.py`:** o chifre do lado da câmera (−X) veio esticado para a frente, como uma lâmina na vista de frente.
   - Ele foi trocado pelo espelho do chifre +X, que tem a forma de bisão (sai para fora e sobe em crescente). As UVs foram mantidas.
8. **`14_uv_zonas.py` + `15_mascara_uv.py` + `06_cor_albedo.py`:** cor corrigida contra a referência.
   - Curva por canal ajustada em 614 mil pares de pixels de pelo.
   - Chifres preservados; cascos com ganho de 1,10, pela máscara geométrica `tex/mascara_zonas.png`.
   - O pelo ficou de 25 a 35% mais escuro e mais avermelhado, como na referência.
   - Saída: `tex/albedo_E1.png`. O original do Meshy não foi alterado.
9. **`16_material.py`:** pelo fosco (especular 0,25, rugosidade 0,85), chifre com rugosidade 0,45 e casco com 0,60. → **`Bufalo_Ref_E1c_material.blend`** = **fonte HIGH neutra**.
10. **`19_retopo.py` + `gn_volume.py`:** malha de jogo.
    - **Volume:** amostragem densa da superfície → esferas de 0,25 (Points to Volume) → preenchimento do interior → Volume to Mesh.
      - O preenchimento é por inundação sobre a ocupação fechada com elemento cúbico.
      - O remesh por voxel direto não serve para a sopa de folhas abertas: deu 7.816 ilhas.
    - **Shrinkwrap para dentro:** devolve a pele à camada externa da fonte.
    - **Redução:** primeiro uniforme, depois com o rosto protegido.
    - **Chifres:** peças próprias com volume fino.
11. **`20_uv_bake.py`:** UV por cartas (cópia de `uv_regioes.py` do Leão).
    - Rosto com 2× a densidade, chifres com 1,5×.
    - Bake Cycles de cor (sem luz), normal (tangente) e rugosidade a partir da HIGH.
12. **`26_bake_falhas.py`:** corrige os 1,38% de texels pretos, na base dos chifres e nas pontas dos cascos.
    - Segunda passada com alcance maior; o que sobrou foi preenchido por difusão dos vizinhos.
    - Antes da correção, guardados em `low/…_antes_falhas.blend` e `tex/jogo_antes_falhas/`.
13. **`27_solas.py`:** 4 vértices abaixo de z = 0 foram para z = 0.
14. **`25_exportar.py`:** GLB e validação por reimportação (`review/validacao_glb_E2.json`).
15. **`28_medidas_qa.py`:** medidas, zonas e dados da UV (`review/medidas_E2.json`, `review/uv_layout_E2.png`).

Apoio: `04_render.py` (renders), `05_prancha.py` (pranchas e IoU), `17_pose_ref.py` (vira a cabeça de volta **só para comparar** na câmera da foto), `21/23_*` (QA de superfície interna), `22_vistas_low.py` (argila), `24_desvio.py` (desvio LOW→HIGH).

**Ordem dos renders:** primeiro o render completo (`04_render.py`) do arquivo neutro; **depois** o `so_ref34` do arquivo de pose da foto. Na ordem inversa, o neutro sobrescreve a 3/4.

## Entregas
| Arquivo | O que é |
|---|---|
| `Bufalo_Colossal_E2_jogo.blend` | **Entrega:** objeto `Bufalo_Colossal` (malha de jogo, material `M_Bufalo_Colossal`) + `Bufalo_HIGH_fonte` oculta (fonte do bake) |
| `export/Bufalo_Colossal_E2.glb` | Malha de jogo com texturas de 1024 embutidas (6,52 MB) |
| `tex/jogo/Bufalo_Colossal_{cor,normal,rugosidade}_{2048,1024}.png` | Mestre de 2048 e versão de jogo de 1024 |
| `Bufalo_Ref_E1c_material.blend` | Fonte HIGH neutra (3,91 milhões de triângulos) com cor corrigida |
| `review/FINAL_ref_high_jogo.png` | **Prancha principal:** referência × HIGH × jogo, na mesma câmera, com closes |
| `review/E2_prancha.png`, `review/E2_closes.png` | Malha de jogo: 3/4, sobreposição, 6 vistas reconstruídas e closes |
| `review/E0_prancha.png`, `review/E1_prancha.png` | Etapas anteriores (base do Meshy; cabeça e chifres corrigidos) |
| `review/low_v5.png`, `review/uv_layout_E2.png` | Argila da malha de jogo; layout de UV |

**Intermediários preservados:**
- `Bufalo_Ref_E0_meshy.blend`, `_E0_cascas`, `_E0_zonas`, `_E1_neutro`, `_E1b_chifres`;
- `_E1d`: chifres +15%, **reprovado**, porque piorou a 3/4 (IoU de 0,931 para 0,881);
- `low/Bufalo_E2_low.blend`.

## Malha de jogo: contagens reais (reimportação do GLB no Blender)
| Item | Valor |
|---|---|
| Triângulos | **16.200** (corpo 14.000, sendo ~4,2 mil no rosto; chifres 2 × 1.100) |
| Vértices | 8.106 soldados; 11.685 com as costuras de UV |
| Objetos / materiais / UV | 1 / 1 / 1 |
| Mapas | cor, normal (tangente) e rugosidade; 1024 no GLB, mestre de 2048 |
| Faces degeneradas, bordas abertas, arestas não-manifold, normais incoerentes | 0 / 0 / 0 / 0 |
| Ilhas de casca | 3 (corpo e 2 chifres encaixados na cabeça) |
| Superfície interna | 5% da área sem visibilidade externa (frestas da boca, axilas e entre tufos); sem parede interna |
| Desvio LOW→HIGH | média 0,039; p95 0,22; máximo 0,48 stud |
| UV | 242 ilhas, 50% de ocupação; ~21 px/stud em 1024 (~42 em 2048) |
| IoU de silhueta 3/4 (indicativo, não é nota de igualdade) | Meshy cru 0,924 → HIGH corrigida 0,931 → jogo 0,925 |

- **Orçamento de trabalho [PROPOSTA]:** cerca de 16–18 mil triângulos numa única peça, abaixo do limite de 20 mil por MeshPart que o projeto já usa. Não verifiquei de novo a documentação do Roblox nesta tarefa.
- **LODs:** não foram feitos; a proposta é LOD1 com ~8 mil e LOD2 com ~3 mil.
- **Desempenho:** nada medido. Não há FPS nem teste em celular.

## Diferenças restantes em relação à referência (honestas)
1. **Chifres:** na referência são mais grossos, e o próximo parece bem maior que o distante, efeito da perspectiva inconsistente da imagem gerada.
   - Mantive os chifres simétricos, no tamanho do chifre bom do Meshy.
   - O teste com +15% piorou a 3/4.
   - **Alternativa para decidir:** engrossar só a base e o meio (+15–20% no raio, sem alongar).
2. **Rosto:** a testa tem um padrão de calombos herdado do Meshy, menos parecido com os cachos da referência. A barba sob o queixo também está mais curta.
3. **Na malha de jogo**, comparada com a HIGH:
   - os tufos da testa ficaram mais "em blocos";
   - há um pequeno ponto escuro na junção do chifre próximo com a cabeça;
   - há uma mancha escura atrás da base do chifre esquerdo.
4. **Capa:** na referência ela desce um pouco mais pelas patas dianteiras e tem mais mechas ocre no alto. A cor geral está próxima.
5. **Pose:** a cabeça foi endireitada para a pose neutra. A 3/4 usa a cabeça virada de volta só para comparar (`17_pose_ref.py`).

## Pendências (fora desta entrega)
- **Mandíbula e cavidade oral:** NÃO feitas.
  - A boca está fechada e é natural, mas a malha de jogo não tem corte de lábio nem interior.
  - Proposta: fazer junto com o rig, adaptando o gerador de boca do Leão (`Leao_Solar_Ref/build/e3c/`), sem presas.
- **Rig, pesos e animações:** o ungulado tem família própria (`DOCS/CRIATURAS-RIG-ANIMACOES-PLANO.md`).
  - A capa é geometria única com o corpo, não cartões. Ao baixar a cabeça, ela precisa de pesos suaves no pescoço e nos ombros.
- **Outros:** sela, as outras pelagens oficiais (Cinza Rochoso e Dourado das Planícies), o elemento único e o kit, além de importação e teste no Roblox.
