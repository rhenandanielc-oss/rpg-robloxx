# Lobo Ancestral: clipes publicados (manifesto)

**Piloto multiplayer de 27/11/2026.** O usuário aprovou a publicação dos clipes necessários ao piloto. O jogo não foi publicado.

- **Dono dos assets:** usuário Roblox 4975569556 (Yxx_Winner). É a mesma conta dona do place `Testes-loboancestral` (placeId 73543092389791, universo 10776968655) e a conta logada no Studio.
- **Envio:** Open Cloud Assets API (`POST /assets/v1/assets`, assetType `Animation`), arquivos `.rbxm` desta pasta.
- **Uso no jogo:** `studio/ClipesPublicadosLobo.luau` (ModuleScript em `ReplicatedStorage.LoboAncestral`). O `LoboAnimacao.M.id` usa o asset quando o clipe está nesta lista.

## Origem de cada clipe (sem alteração)

1. **Montagem do KFS.** `AdaptadorLobo.montar(modelo, nome)` gerou o KeyframeSequence no Studio (Edit do `Testes-loboancestral`, `forcarConvencao = true`, a mesma convenção usada no jogo), com os dados de clipe embutidos no `studio/AdaptadorLobo.luau` atual.
2. **Despejo no log.** O Studio escreveu no log todos os dados do KFS, com prefixo `KF2` e linhas de até 640 caracteres:
   - tempo de cada keyframe;
   - árvore de poses (nome e pai);
   - CFrame com 12 componentes em `%.9g` (float32 exato);
   - peso, EasingStyle e EasingDirection;
   - Loop e Priority;
   - marcadores;
   - atributos.
3. **Reconstrução.** `kfs_do_log.luau` (Lune 0.11.1) reconstruiu o KFS a partir do log e gravou `rbxm/Lobo_<clipe>.rbxm`. Nada é recalculado.
4. **Conferência depois de publicar.** Cada asset foi baixado de volta com `KeyframeSequenceProvider:GetKeyframeSequenceAsync` e comparado ao KFS do `AdaptadorLobo`, keyframe por keyframe e pose por pose. Em todos os clipes:
   - mesmo número de keyframes;
   - diferença de tempo 0;
   - Loop e Priority iguais;
   - diferença de peso 0;
   - easing igual;
   - marcadores iguais, no mesmo keyframe;
   - CFrame com diferença máxima de 7,6e-6 (compressão do próprio Roblox).
5. **Atributos perdidos.** O Roblox descarta os atributos `Fonte`/`Velocidade` do KFS publicado. Eles são só metadados: o código lê a velocidade dos dados do clipe (`Ad.clipe`), não do KFS.

## Clipes publicados

| Clipe | Asset ID | Keyframes | Duração | Loop | Prioridade | Marcadores | Arquivo de origem |
|---|---|---|---|---|---|---|---|
| Repouso | 81285916238151 | 241 | 8,000 s | sim | Idle | — | rbxm/Lobo_Repouso.rbxm |
| Trote | 85325246954699 | 21 | 0,667 s | sim | Movement | — | rbxm/Lobo_Trote.rbxm |
| Partida | 137447191012783 | 41 | 1,333 s | não | Action | EmTrote 1,333 | rbxm/Lobo_Partida.rbxm |
| Freada | 97932981271009 | 41 | 1,333 s | não | Action | Parado 1,333 | rbxm/Lobo_Freada.rbxm |
| Salto | 128134664313295 | 45 | 1,467 s | não | Action | Impulso 0,300; Decolagem 0,420; Aterrissagem 0,900; Recuperado 1,450 | rbxm/Lobo_Salto.rbxm |
| Montar_E | 135893334041290 | 91 | 3,000 s | não | Action | Agarra 1,320; Pulo 1,600; Sentado 2,400 | rbxm/Lobo_Montar_E.rbxm |
| Desmontar_E | 106549123197583 | 97 | 3,200 s | não | Action | Pendurado 1,250; Solta 1,550; NoChao 1,850 | rbxm/Lobo_Desmontar_E.rbxm |

- Todos foram publicados em 27/11/2026 às 16:03 UTC, revisão 1, com moderação aprovada e estado Active.
- **Por que Partida e Freada:**
  - a Partida sai sempre que o trote começa com o lobo parado;
  - a Freada sai ao soltar a direção trotando acima de 80% da velocidade de trote.

## Lote 2 — montaria completa (27/11/2026, aprovado pelo usuário: "clipes restantes usados pela montaria")

- **Clipes conferidos no código** (`LoboMontaria`, `LoboKit_Servidor.misturarCurva`/`virarNoLugar`):
  - montar/descer pelo lado D (`"Montar_"/"Desmontar_" .. lado`);
  - passo (`Andar` + curvas `AndarCurvaE/D` pela mistura);
  - corrida (`Corrida`);
  - meia-volta parado (`VirarE/D`, que dependem do marcador `GiroCompleto`).
- **Fora:** nenhum outro clipe é disparado pela montaria. Mordida e Garra montadas são de combate e ficaram fora.
- **Método:** o mesmo do piloto.
  - Despejo com o prefixo `KF3` no log do Studio (`0.748.0.7481526_20261127T173450Z_Studio_B6658_last.log`).
  - `kfs_do_log.luau <log> KF3`, depois `rbxm/` e Open Cloud.
  - Mesma conta 4975569556, publicado às 18:23 UTC, revisão 1, com moderação aprovada.
- **Conferência:** cada asset foi baixado de volta e comparado ao `AdaptadorLobo.montar`. Keyframes e poses iguais (nenhuma faltando), diferença de tempo 0, de peso 0 e de easing 0, Loop, Priority e marcadores iguais. CFrame com diferença ≤ 7,6e-6.

| Clipe | Asset ID | Keyframes | Duração | Loop | Prioridade | Marcadores | Arquivo de origem |
|---|---|---|---|---|---|---|---|
| Montar_D | 80750697931506 | 91 | 3,000 s | não | Action | Agarra 1,320; Pulo 1,600; Sentado 2,400 | rbxm/Lobo_Montar_D.rbxm |
| Desmontar_D | 106885229336655 | 97 | 3,200 s | não | Action | Pendurado 1,250; Solta 1,550; NoChao 1,850 | rbxm/Lobo_Desmontar_D.rbxm |
| Andar | 113351136422151 | 37 | 1,200 s | sim | Movement | — | rbxm/Lobo_Andar.rbxm |
| AndarCurvaE | 104535653660302 | 37 | 1,200 s | sim | Action | — | rbxm/Lobo_AndarCurvaE.rbxm |
| AndarCurvaD | 74759671914097 | 37 | 1,200 s | sim | Action | — | rbxm/Lobo_AndarCurvaD.rbxm |
| Corrida | 79361367011748 | 15 | 0,467 s | sim | Movement | — | rbxm/Lobo_Corrida.rbxm |
| VirarE | 130695715352006 | 73 | 2,400 s | não | Action | GiroCompleto 2,350 | rbxm/Lobo_VirarE.rbxm |
| VirarD | 120583303975613 | 73 | 2,400 s | não | Action | GiroCompleto 2,350 | rbxm/Lobo_VirarD.rbxm |

## Lote 3 — golpes básicos Mordida e Garra (27/11/2026, piloto de 2 clientes aprovado pelo usuário)

- **Clipes conferidos no código** (`LoboKit_Servidor.basico`): parado usa `CFG.Basico[nome].clipe` (`Mordida` / `Garra`); em movimento (a pé seguindo o dono, IA andando ou montado em marcha) usa `clipe .. "_Andando"`.
- **Clipes parciais:** os `_Andando` são KeyframeSequences próprias, geradas pelo `AdaptadorLobo` (`M.PARCIAIS`).
  - `Mordida_Andando` = só cabeça e pescoço.
  - `Garra_Andando` = cabeça e pata dianteira D.
  - O resto do corpo tem peso 0 e fica com a marcha.
  - Dependência obrigatória, por isso foram publicados 4 clipes e não 2.
- **Método:** o mesmo dos lotes anteriores (prefixo `KF4` no log `0.748.0.7481526_20261127T204705Z_Studio_60043_last.log`), mesma conta 4975569556, publicado às 21:54 UTC, revisão 1, com moderação aprovada.
- **Conferência:** download e comparação iguais em tempos, poses, easing, Loop, Priority e marcadores. Pesos idênticos, inclusive os pesos 0 das parciais (1302 e 1155). CFrame ≤ 7,6e-6.

| Clipe | Asset ID | Keyframes | Duração | Loop | Prioridade | Marcadores | Arquivo de origem |
|---|---|---|---|---|---|---|---|
| Mordida | 76871679196914 | 31 | 1,000 s | não | Action | Antecipacao 0,260; Contato 0,480; Recuperacao 0,620 | rbxm/Lobo_Mordida.rbxm |
| Garra | 109663086323428 | 33 | 1,067 s | não | Action | Antecipacao 0,300; Contato 0,500; Recuperacao 0,640 | rbxm/Lobo_Garra.rbxm |
| Mordida_Andando | 110971214412974 | 31 | 1,000 s | não | Action | (iguais à Mordida) | rbxm/Lobo_Mordida_Andando.rbxm |
| Garra_Andando | 122702870187471 | 33 | 1,067 s | não | Action | (iguais à Garra) | rbxm/Lobo_Garra_Andando.rbxm |

## Lote 4 — reação do alvo ao acerto r1 (28/11/2026, aprovada no Blender; publicação autorizada pelo usuário)
- **Origem:** `habilidades/clipes_reacao.py` (Blender, `rig18/Lobo_Ancestral_Anim_Reacao.blend`) → JSON em `habilidades/clipes_reacao/` → `studio/empacotar_lobo.py` → `studio/dados/Reacao*.txt` (StringValues em `ReplicatedStorage.LoboAncestral.Dados`, idênticos byte a byte).
- **Sempre parciais:** `AdaptadorLobo.SO_PARCIAL`. São 26 ossos com peso (cabeça, pescoço, mandíbula, orelhas, pálpebras, jubas/pelos da cabeça, `JubaPeito`, Cauda1–7); os outros 35 têm peso 0. O `Peito` fica fora.
- **Método:** o mesmo dos lotes anteriores, com o prefixo `KF5` no log `0.748.0.7481526_20261128T183955Z_Studio_4B425_last.log`. Mesma conta 4975569556; publicados às 21:57 UTC, revisão 1, moderação aprovada.
- **Conferência:** download e comparação com o `AdaptadorLobo.montar`:
  - 15 keyframes e 915 poses, nenhuma faltando;
  - diferença de tempo 0, de peso 0 e de easing 0;
  - Loop e Priority iguais (Action);
  - marcadores iguais;
  - CFrame com diferença ≤ 7,6e-6.
- **Duração:** 15 quadros a 30 fps; o último keyframe fica em 0,467 s. Os marcadores ficam no quadro mais próximo: `Pico` 0,07 → 0,067; `Rebote` 0,22 → 0,233; `Fim` 0,45 → 0,467.

| Clipe | Asset ID | Keyframes | Duração | Loop | Prioridade | Marcadores | Arquivo de origem |
|---|---|---|---|---|---|---|---|
| ReacaoFrente | 79832777041667 | 15 | 0,467 s | não | Action | Pico; Rebote; Fim | rbxm/Lobo_ReacaoFrente.rbxm |
| ReacaoE | 82759375293373 | 15 | 0,467 s | não | Action | Pico; Rebote; Fim | rbxm/Lobo_ReacaoE.rbxm |
| ReacaoD | 94163353872601 | 15 | 0,467 s | não | Action | Pico; Rebote; Fim | rbxm/Lobo_ReacaoD.rbxm |

## Lote 5 — queda lateral r4 (28/11/2026; publicação autorizada pelo usuário; testado com 2 clientes em 29/11: carregam em todos, mas o lote NÃO está aprovado, ver lobo-ancestral.md)
- **Origem:** os clipes instalados são a **r4 "patas abertas"**. JSON em `habilidades/clipes_queda/` (20/11) → `studio/dados/*.txt`; os StringValues do Edit são idênticos byte a byte aos arquivos locais. Os dados decodificados diferem do JSON ≤ 0,00005 (arredondamento a 1e-4).
- **Método:** o mesmo dos lotes anteriores, com o prefixo `KF6` no log `0.748.0.7481526_20261128T220537Z_Studio_9BF87_last.log`. Mesma conta 4975569556; publicados às 23:24 UTC, revisão 1, moderação aprovada.
- **Conferência:** download e comparação com o `AdaptadorLobo.montar`:
  - keyframes e poses iguais, nenhuma faltando;
  - diferença de tempo 0, de peso 0 e de easing 0;
  - Loop e Priority iguais;
  - marcadores iguais (no quadro: Desequilibrio 0,167, Contato 0,767, Caido 1,100; PatasSob 0,467, DePeito 1,267, EmPe 1,900);
  - CFrame com diferença ≤ 7,6e-6.

| Clipe | Asset ID | Keyframes | Duração | Loop | Prioridade | Arquivo |
|---|---|---|---|---|---|---|
| QuedaLadoE | 127357363074722 | 34 | 1,100 s | não | Action | rbxm/Lobo_QuedaLadoE.rbxm |
| CaidoLadoE | 138237927398906 | 121 | 4,000 s | sim | Action | rbxm/Lobo_CaidoLadoE.rbxm |
| LevantarLadoE | 126113743990619 | 58 | 1,900 s | não | Action | rbxm/Lobo_LevantarLadoE.rbxm |
| QuedaLadoD | 75604633705438 | 34 | 1,100 s | não | Action | rbxm/Lobo_QuedaLadoD.rbxm |
| CaidoLadoD | 104332206316990 | 121 | 4,000 s | sim | Action | rbxm/Lobo_CaidoLadoD.rbxm |
| LevantarLadoD | 77307475186813 | 58 | 1,900 s | não | Action | rbxm/Lobo_LevantarLadoD.rbxm |

## Lote 6 — finalização/poupar (29/11/2026; publicação pedida no lote da finalização; testado com 2 clientes em 29/11: carregam em todos, mas o lote NÃO está aprovado, ver lobo-ancestral.md)
- **Escopo:** só os clipes chamados por `K.finalizar` que ainda não tinham id permanente: `Rosnar` (anúncio e poupar da IA), `Hab_MordidaFlancoLado` (alvo caído de lado) e `Hab_MordidaFlanco` (alvo sobre o peito). `QuedaLado/CaidoLado/LevantarLado` já estavam no lote 5.
- **Origem:** `studio/dados/Rosnar.txt`, `Hab_MordidaFlanco.txt`, `Hab_MordidaFlancoLado.txt` (StringValues do Edit idênticos byte a byte aos arquivos locais; dados decodificados ≤ 0,00005 da fonte).
- **Método:** o mesmo dos lotes anteriores, com o prefixo `KF7` no log `0.748.0.7481526_20261129T162934Z_Studio_86A87_last.log`. Mesma conta 4975569556; publicados às 17:22 UTC, revisão 1, moderação aprovada.
- **Conferência:** download e comparação com o `AdaptadorLobo.montar`: keyframes e poses iguais, nenhuma faltando; tempo, peso e easing com diferença 0; Loop, Priority e marcadores iguais; CFrame ≤ 7,6e-6.
- **Nos clientes (sessão nova, 2 clientes reais):** Length 2,4 / 2,6 desde a 1ª amostra nos dois, nenhuma amostra com Length 0; `Contato`/`Solta` chegam nos dois clientes com ±0,02 s.

| Clipe | Asset ID | Quadros (30 fps) | Duração | Loop | Marcadores | Arquivo |
|---|---|---|---|---|---|---|
| Rosnar | 137247198513208 | 73 | 2,4 s | não | RosnadoInicio | rbxm/Lobo_Rosnar.rbxm |
| Hab_MordidaFlanco | 85081981161881 | 79 | 2,6 s | não | Contato; Sacudida; Solta | rbxm/Lobo_Hab_MordidaFlanco.rbxm |
| Hab_MordidaFlancoLado | 134805745579776 | 79 | 2,6 s | não | Contato; Sacudida; Solta | rbxm/Lobo_Hab_MordidaFlancoLado.rbxm |

## Pendentes (ainda com id temporário; só funcionam no Play de 1 jogador)

- Impacto/morte, vida e kit (Salto, Uivo, Investida).
- Não publicar sem nova aprovação.

## Lote "Lobo companheiro completo" (09/12/2026)
Publicação autorizada pelo usuário, via Open Cloud (conta 4975569556), moderação Approved. Conferidos contra o AdaptadorLobo: tempos, pesos, easing, Loop, Priority e marcadores iguais; pose <= 1,3e-5.

| Clipe | Asset ID | Keyframes | Duração | Loop |
|---|---|---|---|---|
| Hab_SaltoPredatorio | 138473269981250 | 41 | 1,33 s | não |
| Hab_UivoAncestral | 130523119728820 | 79 | 2,60 s | não |
| Hab_Investida | 105930387321261 | 37 | 1,20 s | não |
| Impacto | 117837654220655 | 21 | 0,67 s | não |
| Observar | 138307352022820 | 136 | 4,50 s | não |
| Farejar | 121777325138554 | 121 | 4,00 s | sim |
| Bocejar | 71298590906488 | 73 | 2,40 s | não |
| Sacudir | 131299046855821 | 55 | 1,80 s | não |
| Espreguicar | 117056302486140 | 121 | 4,00 s | não |
| RepousoVivo | 91326868699007 | 241 | 8,00 s | sim |
| Nadar | 92539407767096 | 28 | 0,90 s | sim |
| Boiar | 97671033922415 | 49 | 1,60 s | sim |
| SacudirAgua | 116723200642974 | 61 | 2,00 s | não |
| Beber | 136172529327759 | 211 | 7,00 s | não |
| LamberPata | 124211007105544 | 151 | 5,00 s | não |
| Deitar | 80967562165117 | 94 | 3,10 s | não |
| Deitado | 102561325467065 | 121 | 4,00 s | sim |
| LevantarDeitado | 125925405305621 | 70 | 2,30 s | não |
| Adormecer | 95343310450958 | 73 | 2,40 s | não |
| Descanso | 71662811195544 | 166 | 5,50 s | sim |
| Despertar | 107097230447518 | 91 | 3,00 s | não |
| UivoEmPe | 89476893609021 | 193 | 6,40 s | não |
| Alerta | 104663778063134 | 121 | 4,00 s | não |
| RosnadoAmeaca | 89336902012914 | 103 | 3,40 s | não |
| FarejarAndando | 123531984941479 | 49 | 1,60 s | sim |
| OlharTras | 82279744355151 | 109 | 3,60 s | não |
| Comer | 128898441020830 | 241 | 8,00 s | não |

## 20/12/2026 - lote "Finalizar o Lobo Ancestral" (total permissão do usuário em 20/12)

Gerados por `kfs_de_json.luau` direto do JSON do Blender (conferido contra RepousoVivo e Observar publicados: diferença <= 1,1e-4).

| Clipe | Asset ID | Keyframes | Duração | Loop |
|---|---|---|---|---|
| ConviteBrincar | 80398244851782 | 91 | 3,00 s | não |
| PulinhoBrincar | 131623517540123 | 58 | 1,90 s | não |
| PerseguirRabo | 95471264435175 | 108 | 3,57 s | não |
| RolarBarriga | 78809190797429 | 194 | 6,43 s | não |
| Saudacao | 90661446344793 | 109 | 3,60 s | não |
| Cavar | 126099059912966 | 121 | 4,00 s | não |
| Bote | 93054380632921 | 85 | 2,80 s | não |
| Espreita | 136290034942357 | 65 | 2,13 s | sim |
| DormirEnrolado | 108429253015369 | 181 | 6,00 s | sim |
| Sentar | 123624732426329 | 49 | 1,60 s | não |
| Sentado | 98090446739565 | 241 | 8,00 s | sim |
| LevantarSentado | 74474050931619 | 43 | 1,40 s | não |
| Uivo | 77756401447638 | 121 | 4,00 s | não |
| UivoSentado | 104744164809758 | 211 | 7,00 s | não |
| Ganido | 91466805547436 | 109 | 3,60 s | não |
| LatidoAviso | 122642289410250 | 73 | 2,40 s | não |
