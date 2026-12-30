# Lobo Ancestral — ficha do subchat

Criatura **domesticável** da **Floresta Ancestral**. Espécie-base **Lobo**, que tem duas formas regionais: Lobo Ancestral (este subchat) e Lobo Ártico (Tundra Congelada, subchat próprio).

Fontes: `RPG_02_Criaturas_Elementos_e_Poderes_ATUALIZADO` (§0, §1, §2, §5–7, §10, §14–15, §19) e `RPG_01` (só cita o Lobo no catálogo). A **ATUALIZAÇÃO OFICIAL de 30/10/2026** prevalece sobre o que vem depois no documento.

Regras de convivência: `DOCS/ORGANIZACAO-CHATS.md`. Studio um chat por vez (`DOCS/estado/studio-em-uso.md`).

Ficha criada em 03/11/2026, só com leitura. Nada foi alterado no Studio nem em `src/`.

## 1. Identidade

| Item | Valor | Status |
|---|---|---|
| Bioma | Floresta Ancestral | [OFICIAL] |
| Locomoção | Terrestre; melhor locomoção em florestas | [OFICIAL] |
| Papel | Velocidade, esquiva e perseguição | [OFICIAL] |
| Fraqueza | Menos vida e defesa que as criaturas grandes | [OFICIAL] |
| Corpo | Esguio e atlético (o Ártico é mais robusto) | [OFICIAL] |
| Porte adulto | 5,5–7 studs até os ombros | [OFICIAL] |
| Estágios | Ovo + 5 modelos (Bebê, Jovem, Pré-adulto, Adulto, Ancião) | [OFICIAL] |
| Animações | Naturais; filhotes com animações próprias e brincalhonas | [OFICIAL] |
| Ambiente | Pegadas, respingos e reação da vegetação | [OFICIAL] |
| Montaria | A partir do **Adulto**, com **sela leve** | [OFICIAL] |
| Ataque básico | Sequência de mordidas e garras, com animações variadas (fora dos slots de habilidade) | [OFICIAL] |
| Padrões visuais | **Cinza da Floresta**, **Marrom Selvagem**, **Areia do Bosque** (Etapa 23). São só cosméticos: não definem elemento nem raridade | [OFICIAL] |
| Cores exatas de cada padrão | Não confirmadas | [PENDENTE] |
| Evolução estética por estágio e adornos por raridade | — | [PENDENTE] |
| Painel de referência | `RPG_Referencias_Visuais_GitHub/REFERENCES/03_CREATURES/01-lobos-urso-leao.png`, painel 01: esguio, ágil, pelagem com musgo e folhas | referência visual |

## 2. Elemento e habilidades

### Elemento
- **[OFICIAL — 30/10/2026]** Cada criatura tem **um único elemento natural**. Não há 2º/3º elemento, alternância nem fusão elemental.
- **[DECISÃO DO USUÁRIO — 10/11/2026, aprovada em conceito]** Elemento do Lobo Ancestral: **Natureza** (pedido `DOCS/pedidos/2026-11-10-lobo-ancestral-habilidades-passivas.md`).

### Habilidades — kit aprovado em conceito (10/11/2026)
- **[OFICIAL — 30/10/2026]** No mínimo 1 passiva + 3 ativas; o ataque básico de mordidas e garras fica **fora** dos slots.
- **[DECISÃO DO USUÁRIO — 10/11/2026]** 2 passivas + 3 ativas:
  1. **Passiva — Instinto de Caça:** pistas perceptíveis (odor, pegadas, vestígios) de inimigos na perseguição e de ninhos na exploração. Indica direção/pista; **não** revela coordenadas, posição através de obstáculos nem entrega recompensa.
  2. **Passiva — Caçador Noturno:** só à noite (estado único calculado no servidor), melhora agilidade de perseguição/esquiva e o dano físico de mordida/garra. Termina ao amanhecer.
  3. **Ativa — Salto Predatório:** alvo selecionado; salta até ele e golpeia ao aterrissar. Alcance, linha de visão e acerto validados no servidor; sem teleporte nem atravessar paredes.
  4. **Ativa — Uivo Ancestral:** uivo audível que fortalece temporariamente **só o próprio lobo** (mobilidade/esquiva); sem buff de grupo.
  5. **Ativa — Investida:** avanço rápido na direção escolhida; golpe físico no primeiro alvo válido; obstáculo interrompe; no máximo 1 acerto por alvo por uso.
- **Números:** nenhum aprovado. Os valores de protótipo estão em §6ae como **[PROPOSTA]**.
- **[PROPOSTA — histórico, superada]** As versões por elemento (§6) e as fusões direcionais (§7 do RPG_02) contrariam a regra de elemento único. Não implementar.

## 3. Atributos (Etapa 24)
- **[OFICIAL — 24.1]** São 6 atributos: Vida, Defesa, Força, Velocidade, Energia e Poder Elemental. A comparação é entre Adultos de nível 100. Vantagem ambiental de 10–15%; raridade influencia 1–5%.
- **[PROPOSTA — 24.2, NÃO APROVADA]** Números do Lobo Ancestral:
  - escala 1–5: Vida 2, Defesa 2, Força 3, Velocidade 5, Energia 4, Poder Elemental 2;
  - valores absolutos: 2.950 HP, Defesa 85, Força 140, Energia 135, Poder Elemental 105;
  - velocidade: terra 38 studs/s (manobra 5), água 12 studs/s (manobra 2), sem voo.
- **[SIMULAÇÃO ILUSTRATIVA, NÃO OFICIAL]** Duelos de teste em §19.2: Lobo × Escorpião, Lobo × Urso, Cérbero × Lobo.

## 4. Mundo e habitat (segundo os registros do mapa)
- `DOCS/estado/mundo-floresta.md`, 21–22/10:
  - 16 territórios de lobos (2–3 tocas cada). Cada toca tem uma `Familia_*` com `NinhoLobos`, `Ovo_Lobo` placeholder, `SpawnLoboAlfa`, `SpawnLoboAdulto` e 3 `SpawnFilhote`.
  - A Aldeia_Nevoa tem o guardião `Lobo_Alfa`.
  - Pathfinding chega às 16 tocas.
  - Tudo são **marcadores**: não há lógica de lobos, ovos nem criação.
- Ninhos de lobo ficam em tocas sob raízes gigantes, bosques densos e pequenas cavernas.
- **[OFICIAL]** Ninhos reaparecem em 30–60 min. A quantidade de ninhos por jogador ainda é [PROPOSTA].
- Assets: `BLENDER/Biblioteca/D_Cavernas_Habitats/Toca_Lobo_A.glb` e `Toca_Lobo_B.glb`.
- A V9 retirou 13 rochas de toca/abrigo para `Proto_Restore/Retirados_V9`. **Conferir no Studio** se as tocas continuam íntegras.
- **[PENDENTE]** Tamanho da alcateia (o RPG_02 não define). Lore do nascimento de mamíferos por ovos.

## 5. O que já existe

### Roblox Studio (segundo os registros de 26/10; não conferido nesta sessão)
- `ServerStorage.Biblioteca_Criaturas.Modelos` → **Lobo Ancestral** feito no próprio Studio:
  - 6,57 de ombro;
  - rig Motor6D com segmentos rígidos, **sem pele deformável**;
  - 13 animações (KeyframeSequence);
  - 3 padrões por tingimento;
  - `Estado` = Testes aprovados (Play/PC). 12 lobos animados sem queda de FPS mensurável.
- `Biblioteca_Criaturas.Catalogo` registra a forma, com as 4 habilidades históricas.
- O `Cerbero_Sombrio_PROVISORIO` foi feito a partir de um clone deste lobo.
- **Atenção:** o PILOTO de 27/10 registrou que o Studio abriu uma versão antiga do place (PlaceVersion 394), sem `Biblioteca_Criaturas`. Backup completo: `Documents/RPG_Roblox/BACKUPS/RPG_BKP_2026-10-26_C1_criaturas.rbxl`. Conferir qual place está aberto antes de qualquer trabalho.

### Blender (`BLENDER/Criaturas/Blockouts/`)
- **Scripts** em `build/`:
  - `lobo_base.py`: base canina compartilhada com o Ártico e o Cérbero;
  - `build_Lobo_Ancestral.py`, `lobo_v3.py`, `lobo_v4.py`, `lobo_v5.py`: o `lobo_v5` também é importado pelo `lobo_artico.py`;
  - `pipeline_final.py` (flag `LOBO`) e `esqueletos.py` (`canideo_v3`).
- **Arquivos** em `Lobo_Ancestral/`: `_blockout`, `_refinado` e `_final` nas versões V2, v3, v4 e v5 `.blend`.
- **Exports** em `_Export/`: `Lobo_Ancestral.glb` (V2, 32 ossos, 28 ações), `_v3.glb`, `_v4.glb` e `_v5.glb`.
- **Estado da V5** (27/10), o modelo mais recente:
  - pelagem em cartões com alpha, **técnica aprovada pelo usuário**;
  - 42 ossos, incluindo 10 `Pelo_*` de balanço;
  - cerca de 35,9 mil tris;
  - cabeça 12% maior;
  - auditoria 8/14/6 e 7/12/9;
  - **a anatomia da V5 não foi aprovada como final.**
- **Roblox:** **nenhuma versão GLB (V2–V5) foi importada nem testada.** A importação é manual (Import 3D), segundo `PILOTO-ROBLOX-LOBO.md`.
- `review/Lobo_Ancestral/` é citado nos registros, mas **não foi encontrado** no repositório nesta inspeção.

### Código (`src/`)
- Nada específico do lobo: sem IA, combate, montaria nem sons. A IA, os sons e a montaria existentes são dos dragões e são arquivos compartilhados.

## 6. Pendências
1. **Decisões do criador:**
   - elemento único;
   - lista final de passivas e ativas e seus efeitos;
   - números (24.2 é só proposta);
   - cores dos 3 padrões;
   - tamanho da alcateia.
2. **Modelo:**
   - aprovar ou ajustar a V5 frente ao painel 01;
   - pendências abertas: patas finas de frente, máscara creme pouco visível, brilho da pupila, pelos espetados na testa;
   - custo alto: precisa de LOD antes de uso em matilha.
3. **Estágios:** só existe o Adulto. Faltam Bebê, Jovem, Pré-adulto, Ancião e ovo.
4. **Roblox:**
   - importar a V5 (Import 3D manual);
   - conferir SurfaceAppearance com AlphaMode Transparency, DoubleSided, ordenação e FPS;
   - testar escala, pés no chão e animações;
   - publicar as animações exige a conta do usuário.
5. **Animações:** foram auditadas só numericamente (a auditoria V2 marcou Corrida com membros embolados). Seguir `padrao-movimento-criaturas` (fluidez).
6. **Sistemas (não iniciados):**
   - IA selvagem e alcateia;
   - companheiro domesticado;
   - montaria com sela leve;
   - sons (uivo, rosnado, passos);
   - VFX;
   - tudo com validação no servidor.

## 6b. Novo modelo pela referência de 03/11/2026 (em andamento, NÃO aprovado)
- **Referência preservada:** `REFERENCIAS/floresta-ancestral/lobo-ancestral/lobo-ancestral-referencia.png` (cópia em `BLENDER/Criaturas/Lobo_Ancestral_Ref/ref/`).
- **Pasta nova:** `BLENDER/Criaturas/Lobo_Ancestral_Ref/`, com:
  - `criar_lobo_ref.py`: modelo por código; skin → voxel; cor por região; marcas verdes só visuais;
  - `prancha.py`: referência × render;
  - `render_existente.py`: render de .blend antigo, sem salvar;
  - `asset-brief.md`.
  - A V2–V5 em `Blockouts/` **não foi alterada**.
- **Rodadas HIGH** (`review/r01`–`r04`, pranchas `Prancha_rNN.png`):
  - **r01–r02:** pernas finas e longas, cabeça pequena, mechas retas virando espinhos.
  - **r03:** tufos esculpidos parecendo calçamento; cernelha 7,46, acima do limite oficial de 7.
  - **r04:** mechas acompanhando a pele, sem espinhos, mas com aspecto "amassado". Cores sem a sela escura clara. Focinho em tubo e orelhas em cone. Escala corrigida (fator 0,902).
  - **Custo r04:** 422 mil tris (HIGH, não é a malha de jogo).
- **Decisão do usuário (03/11):** usar base no Meshy. As rodadas por código ficam só como histórico.
- **Meshy Image to 3D (03/11):**
  - autorizado pelo usuário; 35 créditos consumidos (saldo antes: 685);
  - parâmetros: meshy-7.1, geometria 2k, textura 4k PBR; entrada `ref/entrada_meshy.png`, recorte da referência;
  - script: `meshy_img3d.py`; resultado em `meshy/g01/`: GLB de 1,44 M tris e texturas 4k.
- **Normalização** (`normalizar_meshy.py` → `review/m02`): orientação pelo eixo do tronco (PCA), rotação Z de 56°, frente em −Y, pés em Z = 0, cernelha 6,6.
- **Pose neutra** (`endireitar.py` → `review/m03`):
  - a cabeça vinha girada 36° (herança da pintura) e foi rodada de volta, com transição suave no pescoço;
  - a cauda foi desenrolada pela linha central, mantendo o comprimento do arco (4,54) e a altura.
  - As patas mantêm a passada desencontrada da pintura.
- **LOW de jogo** (`low_lobo.py` → `low/l02`, revisão em `review/l02`):
  - malha soldada e decimada para **17.998 tris** (1 MeshPart; limite de 20k);
  - 1 material; UV nova com a cabeça ×2,2 em texels;
  - bake Cycles HIGH→LOW de cor e normal em 2048, reduzido para **1024**; GLB de 3,7 MB.
  - Reimportação do GLB conferida (`validar_glb.py`): 1 malha, 1 UV, 2 imagens 1024, cernelha 6,70 (medida com o pelo), altura 8,50 (orelhas), comprimento 14,04 (com a cauda), zmin −0,006.
  - 11 bordas abertas e 25 arestas não-manifold em 27 mil.
- **Diferenças restantes frente à referência:**
  - patas em passada;
  - leve arrasto diagonal no pelo do peito, deixado pela correção da cabeça;
  - peito creme menor e mais acinzentado;
  - leque da cauda assimétrico;
  - marcas verdes só na cor (sem emissão), mais suaves na LOW;
  - mechas mais grossas na LOW.
- **Situação:** **aguardando a aprovação visual do 3D.** Ainda não há rig, Studio nem commit.

## 6c. Rig e animações do Meshy g01 (03/11/2026, para avaliação, NÃO aprovado)
Pasta `BLENDER/Criaturas/Lobo_Ancestral_Ref/`. As velocidades e durações abaixo são **parâmetros dos clipes, não regras oficiais**.

### Arquivos usados e gerados
| Etapa | Script | Entrada → saída |
|---|---|---|
| Base | (aprovada) | `review/m03/Lobo_Meshy_endireitado.blend` (HIGH, 1,44 M tris) |
| Malha do rig | `preparar_rig.py` | → `low/l03/Lobo_Ancestral_LOW_rig.blend` (+ `marcos_rig.json`, texturas 1024) |
| Lábios | `medir_labio.py` | → `low/labio.json` (traço escuro da textura) |
| Rig (2 passadas) | `rig_lobo.py` | 1ª: repouso com 4 patas apoiadas → `low/l03/Lobo_Ancestral_LOW_repouso.blend`; 2ª (`sem_repose espelhar`): esqueleto simétrico + pesos → `rig/Lobo_Ancestral_Rig.blend` |
| Clipes | `anim_lobo.py` | → `rig/Lobo_Ancestral_Anim.blend` (23 ações `Lobo_*`), `clipes/LoboAncestral_*.json`, `clipes/manifesto_clipes.json` |
| Vídeos | `video_clipes.py`, `folha.py` | → `videos/Lobo_<clipe>_normal.mp4` (30 fps) e `_lento.mp4` (10 fps = 1/3), 3 vistas, chão quadriculado correndo na velocidade do clipe |
| Exportação | `exportar_lobo.py`, `validar_glb_rig.py` | → `export/Lobo_Ancestral.glb` (5,3 MB), `export/validacao_glb.json` |
| Studio | `studio_montar_lobo.luau` | JSON → KeyframeSequences com KeyframeMarker (ainda não executado) |

### Malha de jogo para o rig
- **Total:** 18.687 tris numa MeshPart (corpo 18.160 + língua e dentes 527), 1 material.
- **Texturas:** cor e normal 1024.
- **Recentro em X:** −0,65, pela linha média do tronco.
- **Cabeça:** decimada com densidade ×4.
- **Boca:** corte pela curva escura dos lábios; parede interna de cada lábio → palato e assoalho → garganta; língua e 24 dentes. A boca fechada não mostra o interior.
- **Bordas abertas:** 17, todas fora da boca, herdadas do Meshy (11 originais). Não foram fechadas.

### Rig
- **Ossos (39):**
  - Raiz, Pelve, Coluna1–2, Peito, Pescoco1–2, Cabeca, Mandibula;
  - Orelha E/D, Juba E/D, JubaPeito, Cauda1–7;
  - patas dianteiras: Escapula/Braco/Antebraco/Mao/Dedos E/D;
  - patas traseiras: Coxa/Canela/Metatarso/Pe E/D.
- **Pesos:**
  - calor numa cópia voxel fechada, depois Data Transfer para a LOW;
  - boca pelos atributos;
  - suavização ×3 fora do focinho;
  - no máximo 4 influências; 0 vértices sem peso.
- **Repouso:**
  - as 4 patas apoiadas (z mínimo 0,00) e simétricas por par;
  - ombros e quadril simétricos;
  - IK de 2 ossos por pata, com desvio de repouso de 0,0001.
- **Olhos:** são só textura (não há globo ocular). O "observar" usa cabeça e orelhas, não os olhos.

### Clipes (QA automático de `manifesto_clipes.json` + revisão visual por folhas de quadros)
"Malha mín." = vértice mais baixo fora da pata. O valor negativo nas poses apoiadas é o pelo das pernas sobre o chão (compressão). Barriga, peito e cauda ficam acima do chão em todos os clipes.

| Clipe | Finalidade | Duração | Loop | Teste (IK / escorregão / malha mín.) | Pendências |
|---|---|---|---|---|---|
| Repouso | parado, respiração discreta | 4,0 s | sim | 0 / — / +0,27 | — |
| Observar | olha E/D com cabeça e orelhas | 4,5 s | não | 0 / — / +0,27 | sem movimento de olhos |
| Andar | 4 tempos, sequência lateral | 1,2 s (36 q) | sim | 0 / 0 / +0,18 | — |
| Trote | diagonais | 0,67 s (20 q) | sim | 0 / 0 / +0,28 | — |
| Corrida | galope transverso, com suspensão | 0,47 s (14 q) | sim | 0 / 0 / +0,38 | coxa traseira torce no recolhimento; dianteira bem dobrada no balanço |
| Partida | parado → trote | 1,33 s | não | 0 / — / +0,20 | — |
| Freada | trote → parado | 1,33 s | não | 0 / — / +0,15 | — |
| VirarE / VirarD | giro de 90° no lugar, 16 passos (a raiz gira; o jogo aplica o giro ao modelo) | 2,4 s | não | 0,29 / — / +0,26 | uma pata atrasa em parte do giro |
| Sentar / Sentado / LevantarSentado | transição; parado sentado | 1,3 / 4,0 / 1,1 s | não / sim / não | 0 / — / −0,66 (metatarso no chão) | pose sentada ainda pouco natural (coxas abertas) |
| Deitar / Deitado / Descanso / Despertar / LevantarDeitado | esfinge; cabeça baixa; desperta | 1,8 / 4,0 / 5,0 / 2,6 / 1,6 s | Deitado e Descanso em loop | 0 / — / −0,79 (antebraço no chão) | antebraço e metacarpo com pelo sob o chão |
| Salto | agacha, impulsão, fase aérea, aterrissagem | 1,45 s | não | 0 / — / +0,04 | — |
| Uivo | cabeça erguida, boca aberta sustentada | 4,0 s | não | 0 / — / +0,04 | — |
| Rosnar | ameaça: cabeça baixa, orelhas para trás, boca entreaberta, tremor | 2,4 s | não | 0 / — / +0,08 | sem lábio repuxado (o rig não tem) |
| Mordida | antecipação → bote → fecha | 1,0 s | não | 0 / — / +0,14 | — |
| Garra | pata dianteira direita varre | 1,05 s | não | 0 / — / +0,04 | golpe discreto demais |
| Impacto | recuo com giro de cabeça | 0,65 s | não | 0 / — / +0,05 | — |

- **Marcadores** (no JSON e nas ações): Contato e Antecipação (Mordida e Garra), UivoInicio e UivoFim, RosnadoInicio e RosnadoFim, Impulso, Decolagem e Aterrissagem, GiroCompleto, Impacto, entre outros. Não há dano, habilidade nem IA.
- **Acabamento secundário:** cauda, juba e orelhas seguem com atraso o movimento do corpo (pela velocidade da raiz) e oscilam nos ciclos.
- **GLB reimportado:**
  - 1 malha, 39 ossos, 23 ações, 2 imagens 1024;
  - 0 vértices sem peso, 0 com mais de 4 influências;
  - pose de 6 ossos-chave em 5 clipes idêntica (erro 0,000).
  - A `Raiz` recebeu peso 0,02 num vértice interno para não sumir no Roblox.

### Roblox Studio (03/11)
- **Reserva:** feita e liberada.
- **Inspeção somente leitura:** a instância aberta é o arquivo local `Teste-animacoes_CR.rbxl` dos dragões (PlaceId 0), sem `Biblioteca_Criaturas`. Nada foi alterado nele.
- **Pendente (passo manual do usuário):** abrir um place novo isolado (Baseplate) e fazer Import 3D de `export/Lobo_Ancestral.glb`.
- **Não feito ainda:** testes em Play, desempenho com várias cópias e publicação das animações (depende da conta do usuário). Nada foi testado em emulação nem em celular real.

## 6d. Correção do alinhamento (03/11/2026, aprovada pelo usuário; para avaliação)
**Medição:**
- `medir_alinhamento.py`: centro em X por fatia, apoios e ossos.
- `orto_alinhamento.py`: vistas ortográficas frente/cima/lado com a linha central (vermelha) e os 4 apoios (amarelo).
- Resultados em `review/alinh/`, comparando cada etapa: m02 normalizado → m03 pose neutra → l03 LOW → repouso → clipe.

**Causas encontradas e etapa em que surgiram:**
1. **Cauda deslocada +0,65 a +1,1 em X (`endireitar.py` v1, pose neutra).**
   - A cauda reta era centrada em x = 0, com o tronco em x ≈ −0,6 naquela etapa (o recentro vem depois, no `preparar_rig`).
   - O eixo da cauda era calculado pela média, que o leque assimétrico puxava.
   - O pivô do giro da cabeça estava em x −0,45, e não na linha média.
2. **Cotovelos em x ±0,49, com ombros e punhos em ±1,28 (`rig_lobo.py` v1).**
   - A seção que media o cotovelo incluía o pelo do peito.
   - Resultado: patas dianteiras em "X" e ombro e juba arrastados quando o repouso moveu cada pata ~0,8 para os lados.
3. **Arrasto diagonal na frente da juba:** transição curta do giro da cabeça (`endireitar.py` v1).

**O que NÃO era defeito:**
- **Juba mais volumosa em +X:** a diferença entre o centro de massa e o centro do contorno no peito era de +0,44 já no m02, antes de qualquer correção. É pelagem natural do Meshy.
- **Tronco:** já estava centrado (±0,3).
- **Apoios:** já eram simétricos depois do repouso.

**Correções na origem** (originais preservados em `review/endireitar_v1.py`, `review/rig_lobo_v1.py`, `review/anim_lobo_v1.py`, `review/m03`, `low/l03`, `rig/`, `clipes/`, `videos/`, `export/`):
- **`endireitar.py` v2, variante "largo" → `review/m04c`:**
  - linha média do tronco medida (x −0,574 naquela etapa);
  - pivô da cabeça e eixo da cauda sobre essa linha;
  - eixo da cauda pelo meio do contorno da faixa central;
  - transição longa do giro da cabeça.
  - A variante "pescoco" (`m04b`) foi reprovada: a cabeça só girava 60%.
- **`preparar_rig.py` → `low/l04`:**
  - mesma aparência, UV, textura e boca;
  - curva dos lábios da l03 deslocada −0,074 em y (`low/labio.json`). A medição nova, em `low/labio_m04c_bruto.json`, foi descartada porque pegava a trufa.
  - 18.554 tris; 13 bordas abertas.
- **`rig_lobo.py` v2 → `rig2/`:**
  - cotovelo e joelho sobre a reta ombro→punho e quadril→jarrete na vista frontal (cotovelos em ±1,34);
  - cotovelo 0,30 atrás da linha (olécrano), para a perna dianteira ter folga de IK (0,35; com o cotovelo sobre a reta a folga era 0,13 e o IK falhava no trote);
  - joelho +0,06 para fora.
- **`anim_lobo.py`:**
  - os clipes não mudaram (nenhuma compensação por clipe);
  - entrou a medida `alinhamento` no manifesto: tronco visível, centro e diferença de avanço de cada par de apoios, desnível de ombros e quadris, centros dos pares.
  - Saída em `clipes2/` e `rig2/Lobo_Ancestral_Anim.blend`.

**Resultado (`clipes2/manifesto_clipes.json`):**
- **Tronco visível:** x médio +0,10 em todos os clipes. Era +0,10 a +0,33 por fatia e subia a +1,1 na cauda.
- **Apoios:** centro de cada par em 0,000 ±0,002.
- **Desnível de ombros e quadris:** ≤ 0,20 nos ciclos, ≤ 0,28 no Impacto.
- **IK:** 0 em Repouso, Andar, Trote, Corrida e na maioria dos clipes; Impacto 0,10; Viradas 0,26.
- **Escorregão:** 0 nos ciclos.
- Nas Viradas, o "deslocamento" medido do tronco e dos apoios é o próprio giro de 90° da raiz.

**Evidências** em `videos2/`:
- `Prancha_orto_antes_depois.png` e `Prancha_antes_depois_referencia.png`;
- MP4 normal e lento dos 23 clipes.

**GLB:** `export2/Lobo_Ancestral.glb`, reimportado (`export2/validacao_glb.json`):
- 1 malha, 18.690 tris, 39 ossos, 23 ações, 2 texturas 1024;
- 0 vértices sem peso; pose idêntica em 5 clipes;
- cernelha 6,73, altura 8,49, comprimento 14,06.

**Diferenças visuais restantes:**
- juba mais cheia em +X (natural do Meshy);
- tronco +0,10 em X (pelagem);
- pelo das pernas apoiadas abaixo do chão no sentado e no deitado (compressão);
- coxa traseira torce no recolhimento do galope;
- garra discreta;
- sentado com coxas abertas.

**Studio:** não foi usado nesta etapa.

## 6e. Correção da leitura frontal do peito/juba (03/11/2026, para avaliação)
**Medição antes de editar:**
- `analise_frontal.py` + `sobrepor_frontal.py` geram uma vista frontal ortográfica com:
  - classes de malha separadas: corpo (amarelo), juba/peito (ciano) e cabeça (magenta);
  - linha central;
  - eixos do crânio, do esterno, da coluna e dos ombros/pelve.
- Resultados em `review/frontal/antes|depois/` (imagem `Sobreposicao_frontal.png` + `analise.json`) e `review/frontal/Sobreposicao_antes_depois.png`.

**Achado (rig2):**
- **Ossos:** tronco, ombros, pelve e apoios estavam centrados.
- **Juba deslocada em sentidos opostos por altura**, o que se lê como mechas descendo em diagonal (um "cisalhamento"):
  - parte alta (z 5,2–7,2): centro em −0,24 a −0,43, com só 34–47% da massa em +X;
  - peito baixo (z 3,6–4,8): centro em +0,13 a +0,40, com 65–71% da massa em +X.
- **Esterno:** pontos mais à frente do peito entre +0,04 e +0,39.
- **Crânio:** inclinação residual de +2,4° (nariz em +0,09, orelhas niveladas); não foi corrigida.
- **Pescoço:** acompanha a juba; não havia arrasto próprio fora dela.

**Tentativas:**
1. **v1, espelhamento** (`simetrizar_juba.py`): a metade −X foi espelhada sobre a +X, na geometria, na textura (bake) e nos pesos. **Reprovada:** a projeção dobrou a malha e o bake deixou manchas escuras no pescoço, estragando a silhouette lateral. Arquivos guardados em `rig3_v1_espelho/` e `review/simetrizar_juba_v1_espelho.py`.
2. **v2** (`desentortar_juba.py`), só na região juba/peito (máscara macia, à frente dos ombros) e sem projeção nem bake:
   - primeiro, um **giro local de 18° no plano frontal** em torno do centro do peito, que endireita a direção das mechas. Desvanece acima de z 6,2, para não mexer na juba alta atrás da cabeça. O ângulo e o sinal saíram da comparação −20/−12/+12/+18/+24 (`review/giro/`).
   - depois, uma **recentragem lateral suave por altura**, para o centro da juba voltar a 0.
   - Variantes descartadas: só recentragem (`rig3_passada1`, as mechas continuavam diagonais) e giro sem desvanecimento (`rig3_giro_alto`, que deixava um tufo perto da orelha).

**Resultado (`rig3/`):**
- **Juba:** o centro ficou em −0,10 a +0,08 de z 3,6 a 5,6. Na faixa z 6,0–6,4 sobra −0,18 a −0,24 (juba alta mais larga em −X, pelagem natural).
- **Esterno:** −0,01 a +0,06 entre z 3,2 e 4,4; −0,20 e −0,33 em z 4,8–5,2.
- **No close frontal:** o peito forma um "V" vertical, como na referência.
- **Preservado:** 3/4, lateral, máscara facial e marcas verdes.
- **Mudou só posição de vértice:** 3.726 de 9.374 (máx. 0,73; perto da cabeça, máx. 0,48).
- **Idênticos ao rig2 (hash):** UV, topologia, textura de cor, normal e pesos.

**Verificação dos clipes:**
- Os 23 clipes regenerados em `clipes3/` ficaram idênticos ao `clipes2` (diferença 0), exceto o Descanso: 0,0002 na `Raiz`, pela elevação automática que lê a malha do peito.
- O alinhamento, o IK e o contato no manifesto são os mesmos da §6d.
- Nenhum vértice da juba entra nas cápsulas das patas dianteiras (raio 0,25) em 11 clipes (`juba_patas.py`).

**GLB:** `export3/Lobo_Ancestral.glb`, validado por reimportação:
- 18.690 tris, 39 ossos, 23 ações, 2 texturas 1024;
- 0 vértices sem peso; pose idêntica em 5 clipes;
- cernelha 6,73; largura 4,05 (antes 4,17, pela juba menos larga).

**Evidências** em `review/juba_cmp/`:
- `Prancha_Repouso_antes_depois_ref.png`;
- `Close_peito_antes_depois_ref.png`;
- `Prancha_Andar_Corrida.png`: 3 momentos de cada, frontal e 3/4;
- vídeos finais em `videos3/`.

**Restante:**
- juba alta um pouco mais larga em −X (orgânico);
- crânio +2,4°;
- os itens da §6d (pelo das pernas apoiadas, coxa no galope, garra, sentado).
- `rig2/` e `export2/` estão preservados para comparação.
- O Studio não foi usado.

## 6f. Patas, peitoral e cabeça retos na vista frontal (03/11/2026, pedido do usuário: "deixe 100% reto")
**Medição** (`medir_patas_frontal.py` + `linhas_patas.py`: linha central da malha de cada pata por altura, comparada à linha dos ossos, em ±1,3).

**No rig3:**
- **Patas dianteiras deslocadas para +X** (direita na imagem), em +0,1 a +0,27 por altura:
  - a E se abria para fora no antebraço (+1,41 a +1,55);
  - a D entrava para dentro no cotovelo (−0,65 a −0,87).
- **Volume dos ombros** acima das patas: +0,24 a +0,27.
- **Traseira E** aberta para fora (+1,71 contra −1,45 da D).
- **Cabeça:** girada 2,4° (trufa 0,09 para o lado).
- **Peitoral:** a geometria estava centrada. O que pesava para a direita era a COR:
  - medido numa vista frontal só com a cor da textura (`cor_peito.py`), porque a luz da cena enviesava a medida feita no render iluminado;
  - mancha marrom-escura grande no ombro e no alto da pata D, com o lado E claro.

**Correções na origem (só posição de vértice e tom da textura; ossos, pesos, UV, topologia e apoios intactos):**
1. **`endireitar_patas.py` → `rig4/`:**
   - linha central da malha de cada uma das 4 patas levada à linha dos ossos da própria pata, por um campo lateral suave por altura (máscara macia, com transição para o corpo);
   - peitoral entre e acima das patas recentrado.
   - 2.683 vértices, máximo 0,57.
2. **`simetrizar_frente.py` v3 → `rig5/`:**
   - **cabeça:** yaw de −2,42° em torno do atlas; trufa em x = 0,000.
   - **tom da cor** na frente dos ombros e do peito, lado −X: a diferença entre a cor média suavizada do lado espelhado e a do próprio lado, atenuada a 70% e limitada a ±0,10, é somada à textura original. Os traços do pelo e a normal ficam como estavam.
   - **Variantes descartadas:**
     - bake de cópia espelhada (`rig5_v1_bake`): 69% dos texels sem acerto e borda magenta;
     - cópia texel a texel (`rig5_v2_copia`): quebrava os traços e manchava o peito;
     - tom sem limite: estourava o creme.

**Resultado:**
- **Patas dianteiras:** ±1,33 do antebraço ao punho; apoios em +1,33 e −1,21 (centro +0,06). As 4 patas no chão (z 0,00).
- **Patas traseiras:** simétricas (±1,4 a ±1,5).
- **Cabeça:** centrada.
- **Peitoral:** mancha escura removida; o creme do peito fica centrado no render sem luz (`review/patas/albedo_rig4_rig5.png`).
- **3/4 e lateral:** preservadas.

**Clipes** (`clipes5/`):
- animação igual ao `clipes3` (≤ 0,0002), exceto Sentar, Sentado e LevantarSentado (0,02–0,03 na raiz, pelo apoio automático no chão).
- IK, escorregão e alinhamento iguais aos da §6d.
- A juba não entra nas patas (`juba_patas.py`, 0 vértices).

**GLB:** `export5/Lobo_Ancestral.glb`, reimportado:
- 18.690 tris, 39 ossos, 23 ações, 2 texturas 1024;
- 0 vértices sem peso; cernelha 6,73.

**Evidências** em `review/patas/`:
- `Frontal_linhas_antes_depois.png`, `Frontal_perspectiva_3etapas.png`;
- `Prancha_Repouso_antes_depois_ref.png`, `Close_peito_final.png`;
- vídeos em `videos5/`.

**Preservados para comparação:** `rig2`, `rig3`, `rig4`, `export2` e `export3`.

## 6g. Lobo 100% simétrico por espelho da metade D (04/11/2026, usuário: "NÃO MUDOU NADA... a perna tá pra direita")
**Medição no rig5** (`medir_assimetria_patas.py`: malha de cada pata E contra o espelho da pata D, por altura):
- os **ossos** das duas patas já estavam exatamente simétricos na pose (Repouso q0 = repouso do rig);
- a **malha** da pata dianteira E (+X, direita na imagem) diferia do espelho da D em 0,25–0,50 (mediana por altura; até 0,75 no ombro): pata torcida, punho e dedos virados para dentro, ombro e peitoral E pendendo para fora;
- a medida da §6f (só a linha central por percentis) não enxergava a torção, por isso a correção anterior quase não mudou a leitura.

**Variante descartada** (`rig6_v1_ajuste/`, scripts `espelhar_frente.py` + `espelhar_textura.py`): ajuste não rígido da metade +X sobre a superfície espelhada da −X, com cor e normal copiadas do espelho. As patas ficaram retas, mas o pelo do peito e do ombro E ficou amassado e facetado, porque a topologia dos dois lados é diferente.

**Correção adotada** (`espelhar_metade.py` → `rig6/`):
1. Corte da malha no plano x = 0; a metade +X é descartada e substituída pelo espelho exato da metade −X.
2. O espelho leva junto UV (mesma textura), atributos `interior`/`mandibula`, pesos com troca de nomes E↔D e normais personalizadas espelhadas.
3. Costura: 687 vértices fundidos, com pesos simetrizados.
4. A metade D é mais densa: o espelho dava 21.550 tris, acima do limite de 20 mil do Roblox. Aplicado Decimate simétrico (eixo X), com a cabeça preservada → **18.138 tris**; normais transferidas da malha antes da redução; máximo de 4 influências.
5. Esqueleto inalterado (já era simétrico).

**Conferência:**
- erro de espelho máximo 0,0 (todo vértice tem par exato);
- 0 vértices sem peso; z mínimo 0,00;
- juba dentro das patas (`juba_patas.py`): 0 vértices em Repouso, Andar, Trote, Corrida, Sentado e Deitado.

**Efeitos colaterais (lado E agora igual ao D):**
- as marcas verdes do peito E somem; ficam as do lado D, espelhadas;
- a cauda fica um pouco mais fina e perde parte da ponta clara, que estava mais no lado E;
- no meio do peito o pelo forma um "V" (risca) na linha de espelho.

**Evidências** em `review/espelho/`:
- `AD_Repouso_0_frontal.png`, `AD_Repouso_0_tres_quartos.png`, `close_r5_r6.png`;
- `Prancha_movimento_rig5_rig6.png` (lateral e Andar/Corrida, frontal e 3/4).

**Clipes** (`clipes6/`, `anim_lobo.py` no rig6): os 23 foram regenerados.
- erro de IK 0 e escorregão 0 nos andamentos;
- alinhamento do tronco, ombros e apoios 0,000 em todos os clipes simétricos (Garra e Impacto são assimétricos de propósito).

**GLB** (`export6/Lobo_Ancestral.glb`, 5,25 MB), reimportado com `validar_glb_rig.py`:
- 18.138 tris, 39 ossos, 23 ações, 2 texturas 1024;
- 0 vértices sem peso, máximo de 4 influências.
- A "Icosphere" listada é o formato de osso que o próprio importador cria; não faz parte do arquivo e já aparecia no export5.

**Vídeos:** `videos6/` (8 clipes, normal e lento).

**Preservados:** `rig5`, `export5`, `clipes5`, `videos5` e `rig6_v1_ajuste`.

## 6h. Patas retas e dentro do corpo (04/11/2026, usuário: "quero as pernas retas, as duas, dentro do corpo, não pra fora")
**Medição no rig6:**
- linha dos ossos das dianteiras em ±1,3;
- borda externa da pata no cotovelo chegava a 1,8, enquanto o peito mede ±1,6 → as patas abriam para fora;
- traseiras com o pé em ±1,55, aparecendo para fora atrás das dianteiras na vista frontal.

**Correção** (`patas_para_dentro.py` → `rig7/`): malha e ossos de repouso deslocados juntos, com o mesmo campo lateral por altura; o sinal do lado mantém a simetria exata.
- **Dianteiras:** antebraço, punho e dedos verticais em ±0,95; articulação do ombro em ±1,22; escápula fixa.
- **Traseiras:** metatarso e pé verticais em ±1,00; joelho em ±0,95; quadril fixo.
- 1.944 vértices movidos (máximo 0,55); pesos, UV e topologia intactos.
- IK refeito (alvos, polos e ângulo do polo); desvio da malha em repouso com IK ligado: 0,0004.

**Resultados:**
- **Clipes (`clipes7/`):** IK 0 e escorregão 0 em todos, exceto Impacto (0,018). Distância mínima entre patas 0,91. Juba dentro das patas: 0, com 0,3 vértice por quadro no Deitado.
- **GLB (`export7/Lobo_Ancestral.glb`):** 18.138 tris, 39 ossos, 23 ações, 0 vértices sem peso.
- **Vídeos:** `videos7/`.

**Evidências:** `review/dentro/Prancha_Repouso_rig6_rig7.png` e `review/dentro/videos7_quadros.png`.

**Correção v2 (04/11, usuário: "parece um osso fora do lugar nas pernas"):**
- **Erro da v1 (`rig7_v1_dobrado/`):** os ossos encadeados compartilham cabeça e cauda, então somar o deslocamento em cada um movia duas vezes. Cotovelo e punho foram para 0,56 enquanto a malha ficou em 0,95: o osso saía de dentro da perna e entortava a perna nos clipes.
- **Agora:** as posições são calculadas de forma absoluta a partir do repouso original. Ossos: ombro 1,22; cotovelo, punho e dedos 0,95; joelho 0,95; metatarso e pé 1,00.
- **Clipes regenerados (`clipes7`):** IK ≤ 0,036, exceto Impacto (0,073); escorregão 0; juba nas patas 0 em todos.
- **GLB `export7`:** 18.138 tris, 23 ações, 0 vértices sem peso.
- **Vídeos:** `videos7`.
- **Evidências:** `review/colunas/Frontal_v1_bug_x_corrigido.png` e `close_r6_r7.png`.
- **Medido:** a mancha escura vista entre as patas de frente é a CAUDA (vértices Cauda2–7, y +0,1 a +6), não pelo do peito. Ela não foi alterada.

## 6i. Caroços escuros no começo das patas dianteiras (04/11/2026) → `rig8/`
**Base:** o pedido citava `rig5`/`clipes5`/`export5`, mas a versão atual já era `rig7` (espelho §6g e patas retas §6h). As comparações cobrem as duas.

**Diagnóstico** (`diag_ombro.py`: closes de frente, 3/4 e lado em quatro modos; mesma câmera e luz):
- **Textura (causa principal):** mancha marrom-escura com o núcleo quase preto no topo interno de cada pata, logo abaixo do peito. Parece uma sombra da axila do modelo Meshy assada na cor. Na vista só com a cor, sem luz, ela aparece mesmo sem iluminação.
- **Geometria (causa secundária):** uma aba de pelo do peito fica sobre o topo da pata e forma um degrau que faz sombra. Na 3/4 há um degrau na frente do cotovelo. Não há saliência de volume (render em argila).
- **Pesos do rig:** normais (mapa de osso dominante); não são a causa.
- **Sombreamento:** só a sombra natural sob o peito.

**Correção na origem:**
1. **`suavizar_axila.py`:** suavização de Taubin (λ 0,5 / μ −0,53, preserva o volume), 12 iterações, só na junção peito–escápula–topo da pata. Usa máscara macia e não toca bordas abertas nem a linha central. 182 vértices; deslocamento mediano 0,086, máximo 0,31.
2. **`corrigir_axila.py`:** ajuste só do tom, por face, em duas passadas.
   - ganho de luminância até a média da vizinhança (raio 0,85, percentil 50), o que mantém o matiz: o marrom continua marrom;
   - só o que o ganho não alcança no núcleo recebe cor somada, com o matiz da pele vizinha;
   - a UV é espelhada, então os dois lados compartilham os mesmos texels.
   - **Descartados:** v1 (cor clara somada) acinzentava a marca marrom; a primeira passada isolada (`rig8_passada1/`) deixava resíduo.
3. **Não feito:** acrescentar pelo, cortar o volume do ombro ou mexer em UV, pesos ou rig.

**Verificação:**
- **Malha (`qa_malha.py`), rig7 → rig8:** mesmas 14 bordas abertas (nenhum buraco novo) e mesmos 16 não-manifold; dobras > 120° na região caíram de 60 para 42; simetria com erro 0,0; 18.138 tris; 0 vértices sem peso.
- **Juba nas patas:** 0 nos 23 clipes.
- **Clipes (`clipes8`, 23):** IK máximo 0,073 (Impacto); escorregão 0.
- **GLB `export8` reimportado:** 39 ossos, 23 ações, 2 texturas 1024.
- **Vídeos:** `videos8`.

**Pata que parecia dobrada ou levantada em Repouso** (`apoio_patas.py`: malha deformada mais closes rentes ao chão):
- **rig5:** a dianteira E estava na ponta dos dedos. Dedos a 0,16 do chão, sola inclinada 6°, 23% da sola encostada; a D tinha 42% e 1,1°.
- **rig8: corrigida.** As duas dianteiras estão iguais: dedos no chão, sola a 0,7°, 48% encostada.
- **Traseiras: pendência pequena.** Ficam 0,03 acima do chão, com a almofada de trás erguida, o que é natural no lobo.

**Resíduo:** ainda há uma sombra suave sob a borda do peito no topo das patas (oclusão real da aba do peito), sem o núcleo escuro.

**Evidências** em `review/ombros/`:
- `Prancha_ombros_antes_depois_ref.png` (frente, lado e 3/4, com a região marcada);
- `Zoom_axila_zoom_frente_r5_r7_r8.png`, `Zoom_axila_zoom_34_r5_r7_r8.png`;
- `diag_rig5_*.png`, `diag_rig7_*.png`;
- `Prancha_movimento_rig5_rig8.png` (Repouso; Andar 0/9/18; Corrida 0/4/9);
- `Repouso_patas_chao_r5_r8.png`, `qa_rig*.json`, `r5_apoio_patas.json`, `r8_apoio_patas.json`.

**Preservados para comparação:** `rig5`, `rig7`, `rig8_passada1`, `export5` e `export7`.

## 6j. Pelo balançando com o vento (04/11/2026, usuário: "quero que os pelos balancem com o vento, não pelos estáticos") → `rig9/`
**Ossos de pelo** (`ossos_pelo.py`): 17 ossos novos, totalizando 56, filhos dos ossos do corpo:
- `PeloNuca1/2`, `PeloJubaE1/E2/D1/D2`, `PeloBochechaE/D`, `PeloPeito1/2`;
- `PeloDorso1/2`, `PeloBarriga`, `PeloCotoveloE/D`, `PeloCoxaE/D`.

**Pesos:**
- Dentro da cápsula de cada osso, o peso cresce com a distância ao eixo do osso do corpo: a camada rente ao corpo (abaixo do percentil 35) fica presa e a camada externa (até o percentil 97) fica solta.
- 2.390 vértices recebem peso de pelo, até 0,86 nas pontas; máximo de 4 influências; simétrico.
- **Descartado:** "afastamento de uma malha suavizada" (v1/v2). Quase não pegava a juba, que é um volume grosso.
- **Conferência visual:** `review/vento/pesos_v3.png`.

**Vento nos clipes** (`anim_lobo.py`, função `vento`):
- Cada mecha gira empurrada pelo ar relativo: o vento ambiente `VENTO_AMB`, da frente-esquerda, mais o ar do próprio movimento (0,12 × velocidade).
- Ganho geral `FORCA_VENTO = 2`. O movimento combina uma rajada lenta, ~0,35 Hz, com tremulação, ~1,6 e ~3,1 Hz.
- As frequências dão um número inteiro de ciclos na duração do clipe, então o loop fecha sem salto.
- Cadeias "…2" e a ponta da cauda atrasam e balançam mais. Juba antiga e cauda também recebem o vento.
- Nos clipes em que a cauda fica apoiada (sentar e deitar), o vento na cauda é reduzido a 20%, para o ajuste ao chão não "pular".

**Medido** (`medir_vento.py`, relativo ao peito):
- **Repouso, Sentado e Deitado:** balanço pico a pico mediano 0,08, p90 0,22, até 0,40 nas pontas.
- **Fechamento do loop:** 0,03, igual a um quadro normal; maior passo por quadro 0,032 (sem saltos).
- **Juba nas patas:** 0 nos clipes medidos.
- **Clipes (`clipes9`):** IK máximo 0,073; escorregão 0.
- **GLB `export9`:** 56 ossos, 23 ações, 18.138 tris, 0 vértices sem peso, nenhum osso sem peso.

**Evidências:** `review/vento/Juba_vento_Repouso.gif`, `Juba_vento_4quadros.png` e vídeos em `videos9/`.

**Vento em tempo real (rascunho, não instalado):** `studio_vento_pelo.luau`.
- LocalScript que soma o balanço por cima dos clipes, usando `workspace.GlobalWind` e a velocidade do modelo, por tag `PeloVento`, só até 90 studs.
- Se for adotado, os clipes devem ser gerados sem o vento assado.
- Precisa de aprovação para ir a `src/` (é um sistema novo de cliente, ao lado do `MovimentoVivo_Cliente`).

**6j-2. Força do pelo pela força do vento do clima** (04/11, usuário: "haverá climas no jogo... dependendo da força do vento, se assemelhará a força"):
- **Vento do jogo:** é o `workspace.GlobalWind`, que os scripts de ambiente e clima variam (cerca de 3–15 no Play; Montanhas (7,0,3)). Os scripts de vegetação já o seguem.
- **Clipes:** agora saem **sem** vento gravado (`clipes10`, `export10`; `FORCA_VENTO = 0`, opcional `LOBO_VENTO_ASSADO`). O vento vem do jogo em tempo real.
- **Fórmula única:** `vento_pelo_comum.py`, a mesma no Blender e no Roblox.
  - `forca(w) = min(1,75; 0,10 + (w/12)^0,85)`, com w = |GlobalWind − 0,12 × velocidade do corpo|;
  - rajada mais tremulação, com frequências que sobem com o vento;
  - ângulo = amplitude-base × força × parte do vento perpendicular à mecha × ganho.
- **Módulo gerado:** `PeloVento_Lobo.luau` (amplitudes, fases e direção de repouso das 27 mechas, no espaço glTF).
- **Script de cliente (rascunho, não instalado):** `studio_vento_pelo.luau`. Usa a tag `PeloVento`, o atributo `PerfilPelo` e um atributo `Abrigo` 0..1 para cavernas e tocas. Atua só até 90 studs e desfaz a própria soma a cada quadro.
- **Prévia no Blender** (`previa_vento.py`, Repouso), balanço pico a pico das mechas, mediana / p90 / máximo:

  | Vento | Studs/s | Mediana | p90 | Máximo |
  |---|---|---|---|---|
  | Calmaria (só a respiração do clipe) | 0 | 0,03 | 0,05 | 0,11 |
  | Brisa | 4 | 0,05 | 0,10 | 0,16 |
  | Forte | 12 | 0,08 | 0,20 | 0,37 |
  | Tempestade | 25 | 0,12 | 0,31 | 0,54 |

  Evidência: `review/vento/Pelo_por_forca_do_vento.gif`.
- **`export10`:** 56 ossos, 23 ações, 18.138 tris, nenhum osso sem peso; clipes com IK máximo 0,073 e escorregão 0.
- **Não verificado:** a orientação do eixo depois da importação no Roblox (o importador pode girar o modelo) e o custo no celular. Fica para o teste no Studio.

## 6k. Pata dianteira reta de lado, como na referência (04/11/2026, usuário: "pernas totalmente retas... embaixo ela tá contorcida para trás") → `rig10/`
**Medido no rig9** (`lado_perna.py` + `desenhar_linhas.py`: lateral ortográfica com a linha dos ossos):
- a malha do antebraço já era vertical (centro y ≈ −4,1 de z 1,0 a 2,8);
- a pata ficava 0,25 à frente da coluna, o que fazia a perna parecer dobrada embaixo;
- os ossos não seguiam a perna: cotovelo na borda de trás (y −3,34) e punho na borda da frente (y −4,44). O antebraço cruzava a perna na diagonal e, ao animar, torcia a parte de baixo.

**Correção** (`perna_reta_lateral.py`):
- **Malha:** abaixo do punho a malha recua até 0,25 (z 1,15 → 0,45), e a pata fica sob a coluna.
- **Ossos de repouso:** punho no centro da coluna (−4,06); cotovelo na parte de trás da coluna (−3,60, como o olécrano do lobo); base dos dedos recuada junto com a pata.
- **Articulação do ombro:** vai para a frente, dentro do peito (y −4,50).
- **v1 descartada** (`rig10_v1/`, ombro fixo e cotovelo no centro): a cadeia ficou esticada, sem folga para o IK. Erro até 0,36 e escorregão 1,2.

**Resultados:**
- **Clipes (`clipes11`):** IK máximo 0,089 (Uivo), 0,02 nas viradas; escorregão 0.
- **Patas dianteiras em Repouso:** no chão, com a sola a 0,7°.
- **Malha:** simetria 0,0; nenhum buraco novo; dobras > 120° na região caíram de 42 para 22.
- **GLB `export11`:** 56 ossos, 23 ações, 18.138 tris, nenhum osso sem peso.
- **Juba nas patas** (`juba_patas.py`): subiu para 1–10 vértices por quadro de 2.215, máximo 17 na Corrida. A cápsula do osso do braço agora passa dentro do peito, porque o ombro foi para a frente; nos quadros renderizados não se vê interseção. **Conferir no Studio.**

**Evidências:** `review/retas/Lateral_antes_depois_ref.png` e `Prancha_movimento_r9_r10.png`; vídeos em `videos11/`.

## 6l. Perna dianteira como coluna lisa, sem "cotovelo" no meio (04/11/2026, usuário: "ainda tem dobramento, parece um cotovelo") → `rig11/`
**Medido no rig10** (`mascara_perna.py`: máscara ortográfica só da perna; centro e largura por altura, em px de 0,0071 stud):
- **De frente:** a perna afinava até o punho e alargava de novo logo abaixo, com a parte branca mais larga. O centro deslocava 13 px para fora embaixo, e isso desenhava um "cotovelo" a cerca de 40% da altura.
- **De lado:** a parte de baixo inclinava levemente para trás.
- **Descartado:** a medida pela silhueta do render normal, porque a cauda e a barriga escuras atrás das pernas contaminavam o contorno.

**Correção** (`coluna_perna.py`):
- **De frente (x):** os contornos de fora e de dentro viram retas entre logo acima da pata (z 0,65) e logo abaixo do cotovelo (z 2,95). Cada vértice mantém a posição relativa dentro do contorno.
- **De lado (y):** só o centro vira vertical; a largura não muda e a pata acompanha.
- **Ossos e IK:** o punho e a pata foram para o novo centro e o IK foi refeito.
- **Descartados:**
  - v1, retas por mínimos quadrados sobre percentis: afinava o alto da perna e abria um vinco;
  - v2, também em y pela largura: engrossava a perna de lado;
  - uma passada intermediária em que o lado D desfazia o E: simetria 0,143. Corrigido somando os dois lados.

**Resultados:**
- **De frente:** centro da perna entre 306 e 314 px do punho ao cotovelo; largura regular.
- **Malha:** simetria 0,0; nenhum buraco novo.
- **Clipes (`clipes12`):** IK máximo 0,072; escorregão 0.
- **Patas dianteiras em Repouso:** no chão, com a sola a 0,7°.
- **GLB `export12`:** 56 ossos, 23 ações, 18.138 tris, nenhum osso sem peso.
- **Juba nas patas:** 0 a 11 vértices por quadro, de 2.215; é a mesma medida da §6k, com o ombro dentro do peito. Conferir no Studio.

**Evidências:** `review/retas/Frente_antes_depois_ref.png` e `Prancha_movimento_r10_r11.png`; vídeos em `videos12/`.

## 6m. Perna dianteira 100% reta, trecho a trecho (04/11/2026, usuário: "ainda tem pequenas dobras, verifique cada partezinha") → `rig12/`
**Medido no rig11:**
- `medir_coluna.py`, fatias a cada 0,1 e raio em 16 direções em volta do eixo: calombos de raio até 0,19 (p90 0,09), com picos em z 1,6 (punho) e 2,6 (alto do antebraço).
- `contorno_mascara.py`, contorno real da superfície na máscara da perna, linha a linha: centro fugindo da reta até 0,025 de frente e 0,063 de lado.

**Correção** (`perna_cilindro.py`):
- O trecho entre a pata (z 0,62) e o cotovelo (z 2,85) vira uma coluna regular, com eixo vertical único: x = ±0,989, y = −4,113.
- Em cada uma de 16 direções, o raio segue uma reta em z (afinamento suave), com transição macia nas pontas.
- Mechas de pelo ficam fora; UV, textura e pesos não mudam; simétrico.
- O punho (osso) foi para o eixo e o IK foi refeito.

**Resultado:**

| Medida | Antes | Depois |
|---|---|---|
| Calombos de raio, máximo | 0,19 | 0,057 |
| Calombos de raio, p90 | 0,09 | 0,031 |
| Desvio do centro, de frente (máximo / p90) | 0,025 | 0,012 / 0,005 |
| Desvio do centro, de lado (máximo / p90) | 0,063 | 0,033 / 0,018 |

- Bordas dentro de ±0,03 do punho ao alto do antebraço; nas pontas resta só o alargamento natural no encontro com o cotovelo e com a pata.
- **Malha:** simetria 0,0; nenhum buraco novo; dobras > 120° na região caíram para 20.
- **Clipes (`clipes13`):** IK máximo 0,074; escorregão 0. Patas dianteiras em Repouso no chão (sola a 0,7°).
- **GLB `export13`:** 56 ossos, 23 ações, 18.138 tris, nenhum osso sem peso.
- **Juba nas patas:** igual à §6k (0–11 vértices por quadro, de 2.215; conferir no Studio).

**Evidências:** `review/retas/Perna_coluna_antes_depois_ref.png` (frente, lado e máscaras), `Prancha_movimento_r11_r12.png`; vídeos em `videos13/`.

## 6n. Peitoral acima das patas com mais pontas de pelo, separadas e volumosas (05/11/2026) → `rig13/`
**Histórico do pedido:**
- 1º: "está parecendo pelos agrupados". Alisei o peito (`alisar_peito.py`, guardado em `rig13_alisado/`).
- 2º, depois de ver o resultado: "na verdade, quero mais pontas de pelos aparecendo, mais separados e volumosos". O alisamento foi descartado e a base voltou ao `rig12`.

**1. `volume_peito.py` (`realca 0.9`, `infla 0.07`, `cai 0.25`) → `rig13_volume/`:**
- as mechas que saem da superfície suavizada de referência ficam 1,9× mais longas;
- a região cresce 0,07 para fora e as pontas caem um pouco;
- o efeito sozinho é pequeno, porque a malha é leve.

**2. `pontas_peito.py` (`95 0.17`) → `rig13/`:** 190 mechas novas (95 por lado, espelhadas).
- Curvas em dois segmentos (base → meio → ponta), com a ponta caindo.
- Lâmina com frente e verso (6 tris); comprimento 0,24–0,48, meia-largura 0,045–0,075, espaçamento mínimo 0,17.
- Espalhadas na frente do peito entre z 3,15 e 5,6, fora da cabeça e das patas.
- UV = cor do pelo do ponto onde nascem; pesos = os do vértice mais próximo, então acompanham os clipes e o vento do pelo.
- Normal personalizada = normal da pele, para se misturarem ao peito.
- **Versões descartadas:** cones finos (pareciam espinhos) e lâminas planas com a normal da face (pareciam triângulos colados).

**Verificação:**
- **Malha:** 19.278 tris, abaixo do limite de 20 mil; simetria 0,0; 0 vértices sem peso.
- As bordas abertas subiram para 1.914: são as bordas das lâminas das mechas, abertas por natureza.
- **Clipes (`clipes14`):** IK máximo 0,074; escorregão 0.
- **GLB `export14`:** 56 ossos, 23 ações, nenhum osso sem peso.
- **Juba nas patas** (`juba_patas.py`): subiu. Médias de 7 no Trote, 20 na Corrida e 36 no Deitado, máximo 53, de 2.215 vértices: as mechas caem sobre o alto das patas. Nos quadros renderizados não aparece nada atravessando. **Conferir no Studio.**

**Aprovado pelo usuário em 05/11/2026** ("Sim, ficou bom"). Base atual do Lobo: `rig13/` + `clipes14/` + `export14/Lobo_Ancestral.glb`.

**Evidências:** `review/peito/Peito_pontas_antes_depois_ref.png`, `close_pontas_r12_r13.png`, `Prancha_movimento_r12_r13.png`; vídeos em `videos14/`.

## 6o. Sentar e deitar como lobo de verdade (06/11/2026, usuário: "no deitado o lobo deve encostar a cara no chão e realmente deitar; adicione a animação de sentar igual a um lobo") → `rig14/` + `clipes15/` + `export15/`
**Referências usadas:**
- etograma de canídeos da LMU (*sit*: traseiro no chão, patas traseiras dobradas, dianteiras estendidas; *lie*: tronco apoiado no chão, cabeça erguida ou abaixada);
- definição de deitado esternal (peito no chão, traseiras dos lados);
- fotos de lobo deitado (zoológico de Zurique, Photo12).

A busca não trouxe referência anatômica do jarrete no chão ao sentar. A pose segue o lobo real: metatarsos deitados para a frente.

**Mudanças em `anim_lobo.py`** (o original ficou em `review/poses/anim_lobo_antes_poses.py`):
- **`sentado_pose`:**
  - coluna a 44°, traseiro no chão (`assentar_tronco`, com o tronco sem o pelo solto);
  - metatarsos traseiros deitados para a frente (inclinação −86°), joelhos um pouco para fora;
  - dianteiras retas sob o peito; cabeça nivelada; cauda no chão para o lado.
- **`deitado_pose`:**
  - peito no chão e quadril apoiado nas coxas dobradas: `nivelar_tronco` com folga de 0,5 e pitch final −4,3°;
  - antebraços deitados para a frente; traseiras dobradas com os joelhos para fora; cauda enrolada.
  - **Descartadas:** a v2 deixava o quadril alto, como lobo de tocaia; a v4, sem folga, empinava o tronco 18°.
- **`cara_no_chao`:** peito, pescoço e cabeça baixam com compensação na cabeça até o queixo tocar o chão (z 0,05). A v1, que só dobrava o pescoço, trazia o focinho contra o peito.
- **Clipes:**
  - `Deitado` e `Descanso` agora ficam com a cara no chão;
  - `Deitar` ganhou o final em que abaixa a cabeça: 2,5 s, marcadores `Deitado` 1,8 e `CaraNoChao` 2,5;
  - `LevantarDeitado` parte da cara no chão (1,9 s);
  - `Despertar` vai da cara no chão para a cabeça erguida;
  - `Sentar`, `Sentado` e `LevantarSentado` usam a nova pose sentada.

**Verificação:**
- **Clipes (`clipes15`, 23):** IK 0 nos 8 clipes de chão; IK máximo geral 0,074; escorregão 0.
- **GLB `export15`:** 56 ossos, 23 ações, nenhum osso sem peso.
- **Juba nas patas:** Sentado 0; Deitado e Descanso até 18 de 2.215. São as mechas do peito sobre os antebraços deitados, como no pelo real.

**Evidências:** `review/poses/Poses_antes_depois.png`, `Sequencia_sentar_deitar.png`; vídeos em `videos15/` (Sentar, Sentado, Deitar, Deitado, Descanso, LevantarDeitado, Repouso, Andar).

## 6p. Revisão de Sentar e Deitar (06/11/2026, pedido detalhado do usuário) → `rig15/` + `clipes16/` + `export16/` — NÃO aceita (pendências abaixo)
**Inspeção prévia:**
- os MP4 de `videos15` foram decodificados quadro a quadro pelo sequenciador do Blender (`quadros_mp4.py`; folhas em `review/poses/mp4_folha_*.png`);
- **confirmado:** no Sentado a cauda ficava erguida como pluma e a garupa apoiava num ponto; no Deitar o corpo inteiro descia junto (agachamento) e só no fim baixava a cara.

**Referências:**
- etograma de canídeos da LMU (*sit* e *lie*);
- definição de deitado esternal (PMC);
- estudo de *sit-to-stand* em galgos (Frontiers, material suplementar): ao levantar, as traseiras dão a força e as dianteiras estabilizam; o peso fica dividido entre frente e trás;
- clipe de arquivo "Arctic wolf lying down slow motion" (Storyblocks), só a descrição da listagem;
- as páginas do MUN Wolf Ethogram (*Laying down / Less than standing*) recusaram a conexão.
- **Não assisti a vídeos reais:** a ferramenta não reproduz vídeo.

**Mudanças em `anim_lobo.py`** (versão anterior em `review/poses/anim_lobo_v15.py`):
- **`cauda_no_chao`:** a cauda repousa no chão, desce até o pelo encostar, fica atrás ou ao lado e nunca entre as patas. O passo de malha de `cauda_acima`, que a erguia como pluma, fica desligado nos clipes de chão (`CAUDA_MALHA`).
- **`sentado_pose` v2:**
  - dianteiras plantadas, quase verticais sob os ombros (pitch buscado: −34°, ombro−pata 0,03);
  - quadril sob o corpo; patas traseiras recolhidas e apoiadas (`apoiar_membros`);
  - garupa mais baixa: pelve a 0,15 do chão (antes 0,25), esterno 0,36 (antes 0,96).
- **`Sentar`, 1,6 s:** o peso vai para trás em três fases (`meio_sentar` 0,3/0,6/0,85, com o corpo descendo até as dianteiras alcançarem); as traseiras dão o passo com arco.
- **`LevantarSentado`, 1,4 s:** o caminho inverso.
- **`Deitar`, 3,1 s, em fases:**
  1. 0,9 s, `Cotovelos`: as dianteiras dobram e os cotovelos e antebraços vão ao chão, com o quadril alto (pitch 30°);
  2. 1,9 s, `Deitado`: peito, tronco e quadril baixam e as traseiras se recolhem com arco;
  3. 3,1 s, `CaraNoChao`: só então o pescoço e a cabeça descem até o queixo.
- **`Deitado` e `Descanso`:** respiração discreta (o corpo só sobe 0–0,012; a cabeça apoiada não balança).
- **`LevantarDeitado`, 2,3 s:** ergue a cabeça, traz as patas para debaixo do corpo (`Apoios` 1,1 s) e só depois levanta.
- **Clipes que mudaram (8):** Sentar (40 → 49 quadros), Sentado, LevantarSentado (34 → 43), Deitar (76 → 94), Deitado, Descanso, Despertar e LevantarDeitado (58 → 70). Os outros 15 ficaram iguais.

**Medido** (`contatos_chao.py`: ponto mais baixo por região na malha deformada, discos verdes no chão):

| Pose | Pelve | Esterno | Cotovelos | Patas dianteiras | Jarretes | Queixo | Cauda |
|---|---|---|---|---|---|---|---|
| Sentado (v16) | 0,15 | 0,36 | — | 0,00 | −0,24 | — | −0,19 |
| Deitado (v16) | 0,47 | 0,40 | 0,07 | −0,89 | −0,80 | 0,61 | −0,43 |
| Deitado (v15) | 1,05 | 0,46 | 0,09 | −0,90 | −0,80 | 0,80 | 0,15 |

- **Clipes:** IK 0 em Deitar, Deitado, Descanso, Despertar e LevantarDeitado; escorregão 0.
- **GLB `export16`:** 56 ossos, 23 ações, nenhum osso sem peso.

**Pendências que impedem o aceite:**
1. **Patas e jarretes atravessam o chão** no Deitado (−0,89 e −0,80; já era assim no v15). A inclinação que deixa o antebraço deitado põe o punho e o jarrete abaixo do solo. Buscar inclinações (`apoiar_membros` com `pes_deitados`) ou erguer as bolas suspendia o lobo inteiro, com os cotovelos a 0,7–1,0 do chão. Precisa de outra solução: dobra própria do carpo/tarso ou correção de peso nas patas.
2. **IK das dianteiras em `Sentar` e `LevantarSentado`:** 0,41–0,44 no meio da transição (os ombros sobem mais que o alcance entre as chaves), e 0,20 nas traseiras ao levantar.
3. **Cauda no Deitado:** volta a enrolar para cima no fim; a cauda baixa sob o tronco penetra −0,43.
4. **Pelve no Deitado a 0,47:** o quadril fica sobre as coxas dobradas, de propósito (folga 0,3), mas não "encosta".
- **Variantes descartadas** neste dia: v2 a t11 em `review/poses/` e `review/poses/contatos/`.

**Evidências:**
- `review/poses/Transicao_{Sentar,LevantarSentado,Deitar,LevantarDeitado,Despertar}_antes_depois.png` (0/25/50/75/100%, lateral e 3/4);
- `review/poses/Contatos_antes_depois.png`;
- vídeos `videos16/` (8 clipes, normal e lento; câmera fixa lateral, frontal e 3/4).

## 6q. Apoios de Sentar e Deitar (07/11/2026) → `rig16/` + `clipes17/` + `export17/` — quase aceito; pendências abaixo
**Diagnóstico** (`diag_apoios.py` + `contatos_chao.py`, na malha deformada, nos ossos e nos alvos de IK, a 0/25/50/75/100% de cada transição):
1. **Metacarpo e metatarso passavam do plano.** A inclinação fixa (−86/−88) sobre os ~53/64° de repouso deixava o metacarpo a −32° e o metatarso a −24°, com o punho a −0,31 e o jarrete a −0,41 do chão. A malha afundava: metacarpo −0,89, antebraço −0,61, metatarso −0,80, canela −0,58.
2. **O assentar só olhava o tronco.** O corpo descia até os membros afundarem.
3. **Polos do IK parados na altura de pé** (empties não acompanhavam a raiz). Deitado, puxavam cotovelos e joelhos para cima (cotovelo z 1,8, joelho 2,0): os antebraços não deitavam e o tronco ficava suspenso.
4. **A "elevação automática" de `anim_lobo`** (malha fora das patas abaixo do chão sobe a raiz) contava o pelo da cauda e as mechas. Nos clipes de chão erguia o lobo inteiro 0,3–0,4.
5. **A malha da pata é quase toda pesada em Mao/Metatarso.** Erguer a bola até o tufo atrás do carpo/jarrete encostar deixava os dedos 0,5–0,7 no ar.
6. **Alcance ao sentar:** entre as chaves os ombros subiam além do alcance das dianteiras plantadas (IK 0,41–0,44).
7. **Cauda:** a de COTOVELOS herdava a do deitado e pendia; o passo de malha de `cauda_acima` a erguia.

**Correções** (`anim_lobo.py`; a versão anterior está em `review/poses/anim_lobo_v16.py`):
- **`PLANO`** (−53/−64) e **`pe_rente`:** os dedos e almofadas (a malha da pata à frente da bola) encostam a 0,02. Busca-se a inclinação perto do plano que menos enterra o resto. O tufo atrás do carpo/jarrete comprime no máximo 0,08; a bola sobe se for preciso.
- **`assentar_deitado`:** os antebraços (frente) e a pelve/canelas (trás) encostam a 0,03, com o pitch igualando os dois. O esterno, entre os antebraços, pode encostar até −0,05.
- **Polos do IK acompanham a raiz** quando o corpo desce mais de 0,3 (peso 0 de pé). Andar, correr e os outros não mudam.
- **Elevação automática desligada nos clipes de chão.**
- **Alcance quadro a quadro** em Sentar, LevantarSentado, Deitar e LevantarDeitado: o corpo desce até as patas plantadas alcançarem, sem o núcleo nem os antebraços entrarem no chão.
- **Cauda:**
  - `cauda_no_chao` também na fase COTOVELOS e depois de o corpo assentar;
  - o passo de malha volta nas transições com limite de −0,15;
  - nas poses paradas fica desligado.
- **LevantarDeitado:** as dianteiras ficam onde estavam (empurram o peito), as traseiras vêm para debaixo do quadril e depois as dianteiras dão o passo (arco 0,25).

**Resultados** (região: v16 → v17; negativo = abaixo do chão):

| Região | Deitado v16 | Deitado v17 | Sentado v16 | Sentado v17 |
|---|---|---|---|---|
| Patas dianteiras | −0,89 | −0,07 | 0,00 | 0,00 |
| Jarretes | −0,80 | −0,08 | −0,24 | −0,08 |
| Cotovelos (tufo) | 0,07 | −0,12 | — | — |
| Esterno | 0,40 | 0,04 | 0,36 | 0,15 |
| Pelve | 0,47 | 0,04 | 0,15 | −0,02 |
| Queixo | 0,61 | 0,06 | — | — |
| Cauda | −0,43 | −0,12 | −0,19 | −0,18 |

- **IK:** máximo geral 0,074 (Uivo, inalterado); Sentar e LevantarSentado ≤ 0,0001 (antes 0,41–0,44).
- **Escorregão:** 0 em todos os clipes.
- **Regressão nos outros 15:** diferença ≤ 0,003 (Corrida 0,002, Salto 0,003, Rosnar 0,0004; os demais 0).
- **GLB `export17`:** 56 ossos, 23 ações, 19.278 tris, nenhum osso sem peso.

**Pendências (por que "quase aceito"):**
1. **Cotovelos no meio do Deitar** (50%): o tufo do cotovelo chega a −0,33 e o esterno a −0,11.
2. **Cauda no meio do Deitar** (50–75%): sobe enrolada enquanto o corpo baixa e volta a repousar no fim. Pelo da cauda ≤ −0,15 nas transições.
3. **Contatos residuais nas poses finais:** −0,06 a −0,18 (tufos de pelo de cotovelo, jarrete e cauda comprimidos).
4. **Juba/mechas sobre os antebraços deitados:** até 42 de 2.215 vértices por quadro no Deitado e até 314 no meio do Deitar. Igual ao v16 (mechas do peito sobre os antebraços).
5. **Vídeos:** não assisti; revisei pelos quadros.

**Evidências** em `review/apoios/`:
- `Transicao_{Sentar,LevantarSentado,Deitar,LevantarDeitado,Despertar}_v16_v17.png`;
- `Poses_v16_v17_ref.png`;
- contatos em `contatos/` (JSON e renders lateral, 3/4 e de cima);
- vídeos `videos17/` com marcas de contato (`LOBO_MARCAS=1`), chão fixo, normal e lento, 3 vistas.

## 6r. Deitado sem corcunda (07/11/2026, usuário: "quero o lobo totalmente deitado, não com essa corcunda") → `rig17/` + `clipes18/` + `export18/`
**Medido** (`perfil_costas.py`: altura máxima da malha sem pelo solto por fatia de y, da nuca ao quadril):
- **v17:** cernelha a 3,9 e quadril a 1,6; tronco com pitch −18° (o assentar igualava antebraços e pelve). A cara no chão girava o peito em 15°, e a "corcunda" (cernelha acima da reta nuca–quadril) era de 2,74.

**Correções** (`anim_lobo.py`):
- **Cara no chão:** só o pescoço desce (Pescoço1 0,62 / Pescoço2 0,38); o peito não gira.
- **Tronco:** pitch fixo `PITCH_DEITADO` −4° (costas quase niveladas). O quadril repousa sobre as coxas dobradas.
- **Antebraços mais abertos** (`DEIT_ABRE` ±0,45): o peito desce entre eles.
- **Escápulas giradas −25°** (`DEIT_ESCAP`): a cernelha fica mais baixa.
- Os valores podem ser trocados por variáveis de ambiente (`LOBO_ABRE`, `LOBO_ESCAP`, `LOBO_PITCH`, `LOBO_QUEIXO`) para testes.

**Resultados** (Deitado):

| Medida | v17 | v18 |
|---|---|---|
| Corcunda | 2,74 | 1,92 |
| Peito (osso) | 2,60 | 2,20 |
| Escápula | 2,92 | 2,70 |
| Pelve (osso) | 0,81 | 1,32 |

- **Contatos:** esterno −0,04, pelve 0,15, cotovelos 0,14, queixo 0,06, cauda 0,23 (fora do chão), patas e jarretes −0,07/−0,08 (tufo comprimido).
- **Meio do Deitar:** o cotovelo, que chegava a −0,33, agora fica em 0,01–0,28.
- **Clipes:** só Deitar, Deitado, Descanso, Despertar e LevantarDeitado mudaram; os outros 18 ficaram idênticos (diferença 0,000). IK máximo 0,074 (Uivo); escorregão 0.
- **GLB `export18`:** 56 ossos, 23 ações, nenhum osso sem peso.

**Pendências:**
- a corcunda diminuiu, mas não sumiu: a juba volumosa e as escápulas ainda formam o ponto alto atrás da cabeça baixa;
- a cauda ainda se ergue no meio do Deitar (50%);
- juba e mechas sobre os antebraços deitados: ~270 de 2.215 vértices por quadro, contra 40 no v17, porque o peito desceu entre os antebraços abertos. Visualmente as mechas repousam sobre os antebraços; conferir.

**Evidências:** `review/deitado18/Deitado_v17_v18.png`, `Transicao_Deitar_v17_v18.png`, `Transicao_LevantarDeitado_v17_v18.png`; vídeos `videos18/` com marcas de contato.

## 6s. Deitado de verdade: barriga no chão e menos corcunda (07/11/2026, usuário: "quero menos corcunda ao deitar, barriga no chão também") → `clipes19/` + `export19/` (rig17)
**Varredura** (`metr_deitado.py`: barriga, pelve e esterno mais baixos e topo das costas por região):

| Teste | Efeito |
|---|---|
| Abrir mais as coxas | nenhum efeito (o IK domina a coxa) |
| Ceder a coluna (Coluna1/2) | erguia o quadril |
| Pelo da nuca, dorso e juba assentado (−35°) | cernelha 4,40 → 4,04 |
| Pitch −8° | garupa 3,98 → 3,30 e pelve 1,31 → 1,16 |
| Peito cedendo 15° | cernelha → 3,76 |
| Peito 20–30° | erguia o quadril e afundava os cotovelos |

**Adotado:** `DEIT_PELO = −35`, `PITCH_DEITADO = −8`, `DEIT_SAG_P = 15` (com `DEIT_ABRE = 0,45` e `DEIT_ESCAP = −25` da §6r).

**Resultado** (Deitado):
- **Barriga:** −0,04 (encostada); antes também encostava, mas com o quadril alto.
- **Pelve:** 0,02 (antes 0,15).
- **Topo das costas:** cernelha 3,76 / meio 2,78 / garupa 3,30. No v18 era 4,40 / 3,26 / 3,98 com a mesma medida (a §6r usava outra métrica).
- **Queixo:** −0,06 (encostado).
- **Clipes:** só os 5 clipes de deitar mudaram. IK máximo 0,074 (Uivo); escorregão 0.
- **GLB `export19`:** 56 ossos, 23 ações, nenhum osso sem peso.

**Pendências:**
- tufo dos cotovelos −0,24 e cauda −0,31 no Deitado: pelo comprimido no chão;
- ainda há algum volume na cernelha pela juba.

**Evidências:** `review/deitado19/Deitado_v18_v19.png`, `Deitar_v19.png`; vídeos `videos19/` com marcas de contato.

## 6t. Patas relaxadas e cauda deitada (07/11/2026, usuário: "relaxe também as patas dele, e deite a cauda também") → `clipes20/` + `export20/` (rig17)
**Mudanças** (`anim_lobo.py`):
- **`GIRO_PE`:** dianteiras viradas 14° para fora, só quando o corpo está deitado (peso pela altura da raiz; de pé e sentado, 0).
  - **Testado nas traseiras** (22°): as canelas erguiam o corpo (barriga 0,37, pelve 1,53); ficou 0.
- **`DEDOS_SOLTOS` +8°:** dedos das dianteiras levemente flexionados depois de encostarem.
- **Cauda deitada:** `cauda_no_chao(..., comprime=-0,30)` e curva lateral −13°. O pelo volumoso da cauda pode comprimir no chão, em vez de erguer a cauda em rolo. Agora ela repousa estendida atrás e ao lado.

**Resultado** (Deitado):
- barriga −0,04, pelve 0,02, esterno −0,04, queixo −0,06;
- topo da garupa 2,11 (antes 3,30), com a cauda baixa;
- cotovelos −0,11; patas e jarretes −0,07/−0,08 (tufos);
- pelo da cauda −0,40 (comprimido no chão, de propósito).

**Clipes:**
- mudaram Deitar, Deitado, Descanso, Despertar e LevantarDeitado;
- Sentar, Sentado e LevantarSentado variaram até 0,06 (efeito colateral pequeno, não investigado em detalhe);
- os outros 15 ficaram iguais;
- IK máximo 0,074 (Uivo); escorregão 0.

**GLB `export20`:** 56 ossos, 23 ações, nenhum osso sem peso.

**Evidências:** `review/deitado20/Deitado_v19_v20.png` (lateral, 3/4 e de cima); vídeos `videos20/` (Deitar, Deitado, LevantarDeitado) com marcas de contato.

## 6u. Perna da frente reta e descansada no deitado (09/11/2026, usuário: "a perna da frente, ao deitar, fique reta no chão... parece que está forçando as pernas") → `clipes21/` + `export21/` (rig17)
**Medido** (`diag_apoios.py`, v20): cotovelo z 0,20, punho z 0,85 e bola 0,43. O carpo ficava erguido (metacarpo a 24°) e o antebraço subia até o punho, o que lia como perna forçada.

**Correção** (`anim_lobo.py`, `pata_reta`):
- nas dianteiras deitadas, o metacarpo fica no plano do antebraço (`PLANO + INC_RETA`, 4°);
- a bola só sobe o necessário para os dedos encostarem;
- o tufo de pelo sob o carpo pode comprimir até `PELO_CARPO` 0,40;
- as traseiras continuam com `pe_rente`.

**Resultado** (Deitado):
- cotovelo 0,28, punho 0,43, bola 0,35 e metacarpo a 5°: perna reta e rente ao chão;
- corpo igual ao v20 (pelve 0,02, esterno −0,04, queixo −0,06);
- tufo sob o carpo comprimido −0,39, de propósito.

**Clipes:** só os 5 de deitar mudaram (até 0,33); IK máximo 0,074 (Uivo); escorregão 0.

**GLB `export21`:** 56 ossos, 23 ações, nenhum osso sem peso.

**Evidências:** `review/deitado21/Deitado_v20_v21.png`; vídeos `videos21/` (Deitar, Deitado, LevantarDeitado) com marcas de contato.

## 6v. Dormindo como na foto do usuário (09/11/2026) → `clipes22/` + `export22/` (rig17), 24 clipes
**Referência:** `BLENDER/Criaturas/Lobo_Ancestral_Ref/ref/dormir/lobo_dormindo_referencia.webp` (lobo dormindo de lado, cabeça à direita da imagem).

**Pose `dormindo_pose`** (`anim_lobo.py`; a versão anterior está em `review/poses/anim_lobo_v21.py`):
- deitado sobre o quadril esquerdo: raiz rolada 16°, pelve +18°;
- traseira direita (lado de cima) estendida para trás e para fora; traseira esquerda dobrada por baixo;
- dianteira direita esticada rente ao chão (`pata_reta`); dianteira esquerda recolhida;
- cabeça de lado com o queixo no chão: yaw 20° para o lado da câmera, rolagem 14°; orelhas para trás;
- cauda deitada ao longo do corpo.

**Clipes:**
- **`Descanso`** agora é o lobo dormindo nessa pose (5,5 s, respiração lenta);
- **novo `Adormecer`** (2,4 s): da cara no chão para o tombar de lado com as patas se acomodando (marcador `Dormindo`);
- **`Despertar`** (3,0 s): sai do sono de lado, volta à cara no chão, ergue a cabeça e olha em volta;
- `studio_montar_lobo.luau` inclui `Adormecer`;
- os outros 21 clipes ficaram iguais;
- IK máximo 0,074 (Uivo); Descanso, Adormecer e Despertar ≤ 0,0003; escorregão 0.

**GLB `export22`:** 56 ossos, **24** ações, nenhum osso sem peso.

**Contatos no Descanso:**
- queixo 0,05, esterno 0,15, pelve 0,35;
- pata direita esticada −0,40 (tufo do carpo comprimido);
- cauda −0,41 (pelo comprimido).

**Diferenças em relação à foto (limites):**
- **olhos:** o rig não tem pálpebras e os olhos ficam abertos. Fechar exige ossos ou shape keys de pálpebra, ou uma troca de textura;
- **cabeça:** na foto repousa mais de lado (bochecha no chão); aqui está mais voltada para baixo;
- **corpo:** o lobo da foto está mais enrolado e arredondado; o modelo fica mais alongado.

**Evidências:** `review/dormir/Dormindo_vs_foto.png` (foto × mesmo ângulo × de cima); vídeos `videos22/` (Adormecer, Descanso, Despertar) com marcas de contato.

## 6w. Dormindo refeito detalhe por detalhe da foto (09/11/2026) → `clipes23/` + `export23/` (rig17)
**Pedido do usuário:** "a cabeça passa por dentro da perna, a pata está totalmente errada, assim como a postura e a perna... verifique detalhe por detalhe da referência e copie."

**O que a foto mostra:**
- a câmera está na frente-direita do lobo, baixa;
- só o QUADRIL tomba sobre o lado esquerdo; o peito fica apoiado como no Deitado;
- a dianteira direita tem o cotovelo sob o peito e o antebraço deitado à frente; a pata fica ao lado da bochecha;
- a cabeça repousa com o queixo no chão POR DENTRO da pata direita, cara quase nivelada e voltada para a câmera, um pouco tombada, boca fechada;
- a dianteira esquerda não aparece; a traseira direita fica deitada para fora.

**Erros do v22, medidos:**
- tombar o tronco inteiro (16°) erguia o ombro direito a z 3,3 e o cotovelo a 2,2: perna esticada no ar e pata virada;
- a cabeça entrava no antebraço (até 456 vértices);
- o queixo do clipe ficava a −0,28: a busca de giro repetia o `cara_no_chao` sobre o pescoço já dobrado, e ele não conseguia erguer a cabeça.

**Correção** (`anim_lobo.py`, `dormindo_pose` v23; a versão anterior está em `review/poses/anim_lobo_v22b.py`):
- o peito não rola; só a pelve tomba 30° (`LOBO_D_PELVE`) e a Coluna1 0,15 disso;
- a dianteira direita fica na frente e por fora (offset −0,8, −2,7) com `pata_reta`;
- a cabeça é inclinada para cima (−25), girada para a câmera (−14) e tombada 14°, com a mandíbula fechada (−5);
- o giro do pescoço é escolhido pela menor interseção, e cada tentativa parte da mesma cabeça. `cara_no_chao` ganhou `amin` e pode erguer a cabeça;
- a base da cauda é erguida até o pelo comprimir no máximo 0,30 (antes −0,65, com o quadril tombado);
- Adormecer e Despertar: o peito sobe até 0,35 enquanto a pata esquerda recolhe ou sai (antes o braço esquerdo entrava −0,6 no chão); no Despertar a cabeça sobe um pouco nessa troca.

**Medido no clipe assado:**
- Descanso: queixo 0,056; interseção cabeça × perna 0 (E) e 0 (D); o ponto mais baixo é −0,36 a −0,39, que é o tufo do carpo comprimido de propósito, como no v21;
- Adormecer e Despertar: interseção 0 a 4 vértices nos quadros verificados; ponto mais baixo −0,40.

**Clipes:**
- só Descanso, Adormecer e Despertar mudaram; os outros 21 são idênticos ao `clipes22`;
- IK máximo 0,074 (Uivo, igual a antes); escorregão 0.

**GLB `export23`:** 19.278 tris, 56 ossos, 24 ações, nenhum vértice sem peso. "Icosphere" na validação é a forma de osso do importador.

**Limites que continuam:**
- **olhos abertos:** o rig não tem pálpebras. A foto tem olhos fechados;
- **cor e volume:** o lobo da foto é branco e bem mais fofo e arredondado. Aqui fica a pelagem do modelo aprovado.

**Evidências:**
- `review/dormir/Dormindo_v23_vs_foto.png` (foto, v22, v23 no mesmo ângulo, de cima e closes da cabeça);
- vídeos `videos23/` (Adormecer, Descanso, Despertar, normal e lento, com marcas de contato);
- ferramentas: `review/poses/teste_dorm.sh`, `fundo.py`, `ossos_dorm.py`, `close_cab.py`.

**Studio:** não testado.

## 6x. Dormindo: cara encostada no chão (09/11/2026) → `clipes24/` + `export24/` (rig17)
**Pedido do usuário:** "Encoste a cara dele no chão, mas não para entrar no chão, mas sim encostar".
- v23 pousava o queixo a 0,05 (pairava) e a respiração (giro do Peito) fazia a cara subir/descer ±0,04.
- `anim_lobo.py`: alvo do queixo no dormindo = `LOBO_D_QUEIXO` 0,0; `respira(..., "fixa")` no Descanso — o Pescoco1 desfaz o giro do peito (`LOBO_RESP_PESC` 1,8) para a cara ficar parada.
- Medido (`review/poses/queixo.py`, todos os quadros, `review/dormir/log_queixo24.txt`): Descanso queixo entre −0,003 e +0,004 (18–20 vértices a menos de 0,03 do chão); fim do Adormecer/início do Despertar −0,000. Interseção cabeça×perna E 0 / D 1.
- Só Descanso, Adormecer e Despertar mudaram; os outros 21 clipes iguais a `clipes23`. GLB `export24`: 19.278 tris, 56 ossos, 24 ações, 0 vértices sem peso.
- Pendente: no Deitado (DEIT_B, aprovado antes) o pelo sob a mandíbula comprime −0,067 — aparece no início do Adormecer e meio do Despertar; não mexido sem pedido. Studio não testado. Prancha: `review/dormir/Cara_no_chao_v23_v24.png`.

## 6y. Pálpebras: fechar/abrir os olhos (09/11/2026) → `rig18/` + `clipes25/` + `export25/`
**Pedido do usuário:** "e os olhos: façam animação de fechar também".
- **Antes:** os olhos eram só pintura na textura (íris em ±0,50, −6,06, 7,09), sem globo nem pálpebra.
- **Construção (`palpebras.py`, a partir de `rig17` → `rig18/Lobo_Ancestral_Rig.blend`):**
  - uma pálpebra superior por olho, malha de 15×7 vértices;
  - feita na forma fechada, a 0,01 da pele do olho;
  - aberta (repouso), fica escondida sob a sobrancelha, porque o olho é fundo e a sobrancelha fica 0,04–0,10 acima;
  - os cantos ficam sob a pele.
- **Ossos novos:** `PalpebraE`/`PalpebraD`, filhos de Cabeca:
  - pivô 0,25 para dentro do olho;
  - giro em X local de ∓41,3° fecha;
  - peso 1−(u/U)² (canto preso);
  - ângulo gravado em `arm["palpebra_fecha_graus"]`.
- **Pintura própria (cinza da máscara + linha escura dos cílios):** dois retângulos vazios da `T_Lobo_Cor` (96×40 px; normal neutra). Cópias em `rig18/T_Lobo_Cor.png` e `T_Lobo_Normal.png`.
- **Malha:** 19.278 → 19.614 tris; ossos 56 → 58.
- **Animação (`anim_lobo.py` v25):** `"F"` = fração fechada.
  - Adormecer: os olhos pesam (0,55), piscam e fecham até 2,1 s.
  - Descanso: fechados.
  - Despertar: entreabrem (0,55 s), piscam e abrem (1,2 s).
  - Outros 21 clipes: olhos abertos; os ossos do corpo são idênticos aos de `clipes24` (diferença 0,0000).
- **Testes:**
  - `review/poses/medir_palp.py`: aberta, 0/105 vértices fora da pele (máx. −0,004); fechada, folga máx. 0,013.
  - `review/olhos/p6.png`: original × aberto × meio × fechado.
  - `review/olhos/Olhos_v25_tira.png`: sequência nos clipes.
  - Queixo no Descanso: −0,003 a +0,004.
  - GLB `export25`: 58 ossos, 24 ações, 0 vértices sem peso.
- **Limites:**
  - fechada, a borda interna da pálpebra é reta e há leve riscado na pintura;
  - só pálpebra superior;
  - piscar no Repouso/Observar não foi feito;
  - Studio não testado.

## 6z. Dormindo: patas traseiras desviradas (09/11/2026) → `clipes26/` + `export26/` (rig18)
**Pedido do usuário:** "arrume sua pata traseira. Está estranha, totalmente virada".
- **Causa:** no v23–v25 as traseiras ficavam com a pata sob a canela dobrada (paw D (−2,20, 0,03), jarrete em y 1,56 e joelho à frente da pata), virando um bolo amassado sob a coxa, sem a pata aparecer.
- **Correção (`anim_lobo.py`):**
  - deslocamentos de B0 das traseiras no dormindo: `LOBO_D_TD` = (1,0; 1,3) e `LOBO_D_TE` = (0,2; 1,3);
  - as patas vão para a frente, ao lado da garupa (D (−2,00, −0,97), E (1,20, −0,97));
  - apoiadas pela sola, dedos para a frente e visíveis, como a traseira de cima da foto.
- **Testado em 3 posições por lado** (`review/dormir/td_teste.png`, `te_teste.png`).
- **Medido:**
  - IK 0,0002;
  - queixo no Descanso de 0,003 a 0,005;
  - ponto mais baixo: o tufo da pata dianteira D (−0,39, de propósito);
  - a base da cauda comprime −0,28.
- **Cabeça:** a busca de giro do pescoço foi para 30°. A cabeça encosta na lateral do antebraço D (14 vértices na cápsula de 0,40), sem atravessá-lo no close.
- **Mudaram só Adormecer, Descanso e Despertar.**
- **GLB `export26`:** 58 ossos, 24 ações.
- **Prancha:** `review/dormir/Traseiras_v25_v26.png`.
- Studio não testado.

**APROVADO pelo usuário em 09/11/2026 ("Aprovado"):** pose de dormir v26 (`rig18` + `clipes26/` + `export26/` + `videos26/`) — dormindo copiado da foto (v23), cara encostada no chão (v24), pálpebras fechando/abrindo (v25) e patas traseiras apoiadas (v26). Base para próximas mudanças: `rig18` + `anim_lobo.py` atual. Studio ainda não testado.

## 6aa. Montaria M1: sela leve (10/11/2026, APROVADA pelo usuário em 10/11: "Aprovado, siga") → `montaria/`
**Pedido do usuário:** "Pode fazer a montaria, a sela de acordo com o visual de seus ingredientes, a animação de subida e de descida."
- **Oficial (§1):** montável desde o Adulto com **sela leve**. A referência mostra a pelagem com musgo e folhas; o lobo tem marcas verdes.
- **M0 (`montaria/m0_medir_dorso.py` → `m0_dorso.json`):**
  - o dorso é estreito (meia largura ~0,8–1,1) e o meio dele fica em z 5,8 (y −1,5…0,5);
  - a juba sobe até 8,2 na frente;
  - a barriga fica em ~3,3–3,8.
- **M1 (`montaria/m1_sela_lobo.py` → `LA_M1_sela.blend`, `m1_sela.json`):**
  - mesmo método da sela do Urso (campo de alturas por raios + pesos copiados da pele, sem os ossos Pelo*/Juba*/Palpebra);
  - nada do lobo foi alterado.
  - **Peças e materiais:**
    - manta fina de Pele de Cervo;
    - aba, assento baixo e cilha fina (y −2,05, atrás das patas da frente) de Couro de Javali;
    - folhas de couro verde-musgo na borda da manta (as folhas da pelagem);
    - debrum e costuras de Tendão de Cervo;
    - pegada de galho fino de Madeira Ancestral, enrolada em tendão, com folhinhas e gota de Resina Viva verde (as marcas do lobo);
    - fivelas pequenas de Ferro com Resina Viva;
    - estribos leves: cordão de tendão e degrau de Madeira Ancestral.
  - **Números:**
    - assento z 6,07, quadril do cavaleiro z 6,57 (y −0,62);
    - tornozelo do R15 em (±1,10, −0,92, 5,09), perna 1,62;
    - 8.440 tris; estribos rígidos no osso do assento (Coluna2 0,55 / Coluna1 0,43).
  - **Renders:** `montaria/review_m1/Sela_Lobo_M1.png`, com e sem o manequim R15 aproximado.
- **Próximo (aguardando aprovação da sela):**
  - M2: subida e descida pelos dois lados (o lobo deita, como o Urso, pois o dorso de 5,8 é mais alto que o R15);
  - M3: textura e GLB da sela.
- Studio não testado.

## 6ab. Montaria M2 r3: subida e descida COM PULO, segurando na sela, pelos dois lados (10/11/2026, APROVADA pelo usuário em 10/11) → `montaria/`
- **Pedidos do usuário (10/11):**
  - "em vez do lobo subir assim e descer assim, faça com que o jogador pule" → o lobo não deita mais (r2);
  - "quero que ele encene que está segurando no lobo para pular, porque agora está irreal" → o cavaleiro se agarra na sela (r3).
  - A versão com o lobo deitando ficou em `montaria/v1_deitado/` (scripts e QA), com os vídeos em `montaria/review_m2/`.
- **Sela (r2, mantida):** estribos a 0,62 fora do flanco; tornozelo em (±1,36, −0,92, 5,23). Sentado, a canela e o pé ficam de −0,13 a −0,27 no pelo.
- **Clipes do lobo (`montaria/clipes_montaria.py`, carregado com `LOBO_MONTARIA=1`):**
  - `Montar_E/D` (3,0 s): em pé, olha para o cavaleiro; enquanto ele se agarra e se puxa, rola 2,5° para o lado dele e cede 0,05; cede 0,08 quando ele assenta. Marcadores Agarra 1,32 / Pulo 1,6 / Sentado 2,4.
  - `Desmontar_E/D` (3,2 s): rola 2,5° para o lado e cede 0,05 com ele pendurado; volta quando ele solta. Marcadores Pendurado 1,25 / Solta 1,55 / NoChao 1,85.
  - QA dos clipes: erro de IK 0 e deslize de pata 0.
  - Gravado em `rig18/Lobo_Ancestral_Anim_Montaria.blend` e `montaria/clipes_m2/`. Os clipes aprovados não mudam.
- **Cavaleiro de teste (`montaria/m2_demo_montaria.py`, manequim R15 aproximado):**
  - **Subida:** chega ao lado; agarra a face de fora da aba com as duas mãos (agarres medidos por raio, z 5,47); flexiona os joelhos segurando, com o tronco para trás; pula se puxando, o pé da frente entra no estribo; a perna de fora passa pela garupa e cai no outro estribo; senta.
  - **Descida:** mãos na aba; a perna de fora passa pela garupa e ele vira para o lobo; desce pendurado no flanco segurando a aba; solta, cai agachado e se afasta dois passos.
  - QA em `montaria/m2_qa.json`:
    - tronco e cabeça sempre fora do lobo e da sela;
    - mãos e antebraços afundam de 0,25 a 0,39 nos tufos de pelo em volta da aba nos quadros do puxão e da soltura;
    - pernas até −0,33 no pelo por poucos quadros (sentado −0,27);
    - sola ≥ 0,03; velocidade máxima do quadril 19 (subida) e 14 studs/s (descida).
- **Vídeos:** `montaria/review_m2_pulo/` (Montar/Desmontar × E/D, 3/4, normal e lento). Folhas: `folha_pulo_E.png`, `folha_pulo_D.png`.
- **Pendente:**
  - M3: textura e GLB da sela;
  - cavaleiro nos clipes de locomoção;
  - Studio (no jogo: animação do jogador + solda no servidor; não testado).

## 6ac. Montaria M3: textura de jogo e GLB da sela (10/11/2026, APROVADA pelo usuário em 10/11) → `montaria/export_sela/`
- **Script:** `montaria/m3_textura_glb.py`, adaptado do M3 aprovado do Urso (mesmo método). O `.blend` de entrada não é salvo; nada do lobo muda.
  - Correção: o `LA_M1_sela.blend` veio com o bake "selecionado para ativo" ligado ("No valid selected objects"); o script agora desliga.
- **Resultado:**
  - UV única de jogo (projeção inteligente, densidade igual, margem 0,003);
  - bake Cycles 1024×1024 dos 7 materiais: `T_LoboAncestral_Sela_Cor.png`, `_Normal.png` e `_MetalRug.png` (glTF: G = rugosidade, B = metal), além de `_Rug.png` e `_Metal.png` separados;
  - material único `M_LoboAncestral_Sela_Jogo`;
  - `Lobo_Ancestral_Sela.glb` (2,2 MB): só a sela + a armadura do lobo, sem animação, texturas embutidas;
  - `Lobo_Ancestral_Sela_Jogo.blend` para conferência.
- **Validação por reimportação (`montaria/m3_validar_glb.py` → `export_sela/validacao_glb.json`):**
  - 8.440 triângulos, 1 material, 3 imagens de 1024;
  - armadura com os 58 ossos do rig18, com os mesmos nomes do export26;
  - no máximo 4 influências por vértice, 0 vértices sem peso;
  - sela de z 3,08 a 6,56.
  - A `Icosphere` de 80 triângulos é a forma de exibição dos ossos; já aparece no export26.
- **Comparação procedural × jogo:** `montaria/review_m3/comparar_m1_m3.png` (e as vistas em `review_m3/`). A cor, o couro, as folhas, a resina e o ferro ficam iguais; as costuras ficam um pouco mais suaves no 1024.
- **Pendente:**
  - Studio: importar o GLB e prender a sela no lobo (não testado);
  - cavaleiro nos clipes de locomoção.

## 6ad. Montaria M4: cavaleiro de teste sentado nos clipes aprovados (10/11/2026, APROVADO pelo usuário em 10/11) → `montaria/m4_montado.py`
- **Método** (adaptado do teste aprovado do Urso):
  - o manequim R15 aproximado fica sentado, preso ao osso `Coluna2` no ponto do assento;
  - roda nos 15 clipes aprovados do v26 (`rig18/Lobo_Ancestral_Anim.blend`);
  - mede as folgas contra o lobo e a sela e o balanço do assento.
  - Só leitura. O cavaleiro não tem animação própria nem balanço secundário.
- **Resultados (`montaria/m4_montado.json`):**
  - tronco, braços e cabeça a ≥ 0,73 do lobo em todos os clipes;
  - pernas no máximo −0,28 no pelo do flanco (igual ao sentado parado, −0,27);
  - na sela, até −0,03, e −0,15 da canela D no `Impacto`.
  - Balanço do quadril em z: Andar 0,13, Trote 0,20, Corrida 0,14, Partida 0,31, Freada 0,36; ataques 0,21–0,27.
  - Inclinação para a frente: no máximo ±2° na Corrida, −4°/+5° na Partida e na Freada, ±6° nos ataques.
  - O `Salto` sobe 2,5 no próprio clipe; a inclinação vai de −7° a +10° e a aceleração vertical é alta no pouso.
- **Vídeo:** `montaria/review_m4/Montado_lobo.mp4` (Repouso, Andar, Trote, Corrida, VirarE, Salto, Mordida). Folha: `review_m4/folha_montado.png`.
- **Pendente:**
  - Studio: solda do cavaleiro na sela e animação sentada do R15 (não testado);
  - balanço secundário do cavaleiro (opcional).

### Montaria no Studio — decisões do usuário (20/11/2026, antes de construir)
Pedido: "Sim, montaria" (place isolado Testes-loboancestral; sistema de montar ainda inexistente).
- **Controle:** igual ao Crocodilo. E perto da sela monta e desmonta pelo lado em que o jogador está; WASD anda pela câmera; Shift corre; o lobo vira com peso.
- **Poderes montado:** já nesta entrega, com as mesmas teclas (Z/X/C/V/B). Mordida e Garra saem andando.
- **Cavaleiro:** igual ao Blender, acompanhando por quadro o balanço aprovado (como no Crocodilo).
- **Pulo:** Espaço pula com o clipe `Salto`, só com chão embaixo (validado no servidor).

### Montaria no Studio — 1ª entrega implementada e testada (23/11/2026, place v107; aguardando avaliação)
- **Cavaleiro igual ao Blender:**
  - `montaria/exportar_cavaleiro_lobo.py` lê `LA_M2_montaria.blend` (ações `DEMO_Cav_*`, aprovadas 10/11) e grava `studio/cavaleiro/cavaleiro_lobo_bruto.json` a 15 qps.
  - O centro do LowerTorso fica no espaço do osso Raiz; a rotação de cada parte R15 vem nos eixos do Roblox.
  - Módulo gerado: `studio/kit/CavaleiroLobo.luau` (ReplicatedStorage.LoboAncestral, 70 KB).
  - Raiz medida no Studio: (0, 0, −1,35) do pivô, igual ao Blender (escala 1:1).
- **Servidor** (`studio/kit/LoboMontaria.luau`, ModuleScript filho de `LoboKit_Servidor`, ligado por um bloco no servidor):
  - só o dono monta; o lado vem do X local do jogador (−X = E);
  - a HRP percorre o caminho do Blender sincronizada com `Montar_E/D` e `Desmontar_E/D`;
  - montado: WASD trota a 7,67 e Shift corre a 21,43 (velocidades dos clipes); giro de 110/75/90°/s; segue o chão; para diante de degrau > 2,5;
  - poderes pelo kit, como a pé (Mordida/Garra andando);
  - Espaço = `Salto`, recusado sem chão;
  - pacote de direção validado (dono, fase, vetor finito ≤ 1, timeout 0,6 s);
  - o seguir do kit fica desligado montado (`L.montada`).
- **Cliente** (`studio/kit/LoboMontaria_Cliente.luau`):
  - pose do cavaleiro (juntas R15) igual ao Blender para todos os clientes; montado, o quadril segue a Coluna2;
  - WASD pela câmera, Shift, Espaço, E; dica na tela; botões no celular.
- **No place:** `Assento_Sela` (Seat invisível soldado ao RootPart, a 6,2 do pivô) + botão "Montar [E]"; Config `Montaria` [PROPOSTA]. Backup em `ServerStorage.Backup_KitLobo_ANTES_Montaria_2026-11-23`. Script de teste `Teste_LoboSelvagem` (lobo selvagem com IA que renasce em 15 s) e lobo do jogador perto do spawn.
- **Testes em Play (PC, 23/11):**
  - Subir pelo lado E: montado em 3 s, Sit = true, quadril em (0; 6,82; −0,62) do pivô, igual ao Blender.
  - Trote: 19,4 studs em 3 s. Corrida: 40,5 studs em 2 s. Virou −132°.
  - Mordida montado: "ANDANDO (clipe parcial, marcha continua)".
  - Pulo: clipe `Salto`.
  - Descer E: livre, no chão, a 7,2 do lobo.
  - Subir e descer pelo lado D: ok.
  - Uivo montado: bônus ativo, energia 92, continua montado.
  - O lobo selvagem reagiu e lutou.
  - Evidências: `studio/review/montaria_subida_E_studio.jpg` e `montaria_andar_poderes_descer_studio.jpg`.
- **Não testado:** dois jogadores (só o dono monta, pelo código); celular de verdade; pacote inválido (mesmo código do Crocodilo, testado lá); queda ou finalização do próprio lobo com cavaleiro (o cavaleiro fica sentado; o kit move o lobo).
### Montaria r2 — mordida montado e cavaleiro na sela (24–26/11/2026, place v111; aguardando avaliação)
Pedido: "Faltou a mordida, e o boneco está sentado no ar, não no lobo."
- **Medido no Play** (teste automático com painel na tela; a integração não alcançava o Play):
  - Altura: a base do quadril ficava 6,62 acima do pivô, contra 6,07 da sela. O dorso não desce na pose parada (Coluna2 4,92 animada e em repouso).
  - Mordida: o kit só dá dano com contato real da boca (≤ 1,0). Trotando, isso quase nunca acontecia.
  - Bug do kit: a linha de visão mirava o pivô do alvo, rente ao pé. Perto do spawn o chão fica 2 acima do pivô, então o raio batia no terreno: a boca encostava e o golpe dava "sem alvo".
- **Correções:**
  - `ConfigKitLobo.Montaria.cavaleiro_dy = -0,55` (servidor e cliente).
  - Bote montado (`LoboMontaria`): com V/B e alvo à frente (cone 80°, alcance + 3), o lobo vira (540°/s) e avança (24/s) até a boca ou a pata ficar a 0,8 do corpo, por 0,5 s. Com o alvo atrás, não avança. O dano continua sendo decidido pelo kit, só com contato.
  - `LoboKit_Servidor.linhaDeVisao`: mira o meio da caixa do alvo (`GetBoundingBox`). Vale também para os golpes a pé e para a IA.
- **Teste (Play, alvo sem IA):**

  | Caso | Vida do alvo |
  |---|---|
  | Mordida parado a 7 studs e 30° | 400 → 390 |
  | Mordida parado a 9 studs e 0° | 400 → 389 |
  | Garra a 6 studs e −40° | 400 → 391,2 |
  | Mordida trotando a 10 studs | 400 → 389 |

  - Na rodada anterior, com o alvo atrás, o lobo não deu o bote.
  - A base do quadril ficou em 6,07 (na sela). Imagem: `studio/review/montaria_r2_sentado_mordida_studio.jpg`.
- **No place:**
  - Backup: `ServerStorage.Backup_Montaria_v107_2026-11-24`.
  - Scripts de teste removidos.
  - O cliente mantém uma medição que só liga com o atributo `TESTE_MedirCavaleiro` no jogador.

- **Transferência:** os dados do cavaleiro (70 KB) foram enviados ao Studio em blocos conferidos linha a linha. Linhas longas e repetitivas erravam na cópia e foram reenviadas compactadas (string.rep), com o hash total conferido.

### Montaria r3 — cavaleiro preso ao dorso animado, subida/descida sincronizadas (26/11/2026, place salvo v119; APROVADA pelo usuário em teste com teclas reais: "Ficou bom")
Pedido: reprovação visual da r2 (subida contorcida, cavaleiro flutuando, sem balanço na marcha e sem acompanhar o salto).

**Medição antes (v111, roteiro automático em Play):**
- Sentado, o cavaleiro ficava num deslocamento fixo em relação ao pivô do lobo e não acompanhava o dorso.
- Saltos por quadro: subida E 1,17 stud / 87°; descida D 1,82 / 16,7°.
- A subida era feita movendo pelo servidor a HRP ancorada, com Seat + SeatWeld. Isso replicava aos trancos e brigava com a pose sentada padrão.

**Causa:**
1. O cavaleiro não seguia o osso: o `cavaleiro_dy` era só um deslocamento vertical fixo.
2. O diagnóstico inicial (osso "congelado") estava incompleto:
   - no SERVIDOR os ossos ficam em repouso;
   - no CLIENTE o `WorldCFrame` do osso já vem animado.
   - Por isso a primeira versão da r3, que usava `WorldCFrame` como "repouso", dava delta = identidade.
3. A subida dependia do Seat e da física, sem sincronia com o clipe do lobo.

**Correção:**
- `LoboMontaria` (servidor):
  - sem Seat (o `Assento_Sela` só guarda o botão);
  - Weld própria `MontariaSolda` do RootPart do lobo à HRP, com `PlatformStand`;
  - lado seguro (`ladoLivre`: chão a ±5,4 com desnível ≤ `Montaria.desnivel_lado = 1,6` e raio sem obstáculo);
  - recusa com aviso na tela ("Sem espaço para subir por este lado" / "Sem espaço para descer aqui"); se o lado da descida estiver bloqueado, desce pelo outro;
  - descer durante a subida é ignorado até sentar;
  - solda perdida (morte/reset) solta na hora;
  - pose final da descida no chão real.
- `LoboMontaria_Cliente`: cada cliente posiciona o cavaleiro de qualquer lobo montado (`PreSimulation`):
  - **Montado:** o dorso animado é calculado dos clipes que tocam (faixas do Animator → `MapaAnimacoes`, com prioridade e peso). Delta = dorso animado × dorso em repouso⁻¹ (cadeia RootPart→Raiz→Pelve→Coluna1→Coluna2 com `bone.CFrame`). O quadril segue esse delta.
  - Tronco com mola: aceleração, giro, pouso e postura por marcha (Repouso 0°, Andar 3°, Trote 6°, Corrida 11°, ataque +6°).
  - **Subida/descida:** caminho do Blender (`CavaleiroLobo`) no tempo da faixa Montar/Desmontar do lobo. Mistura de entrada de 0,55 s na subida (antes 0,35) e 0,2 s na descida. A descida termina no chão real (mesma fórmula do servidor).
  - Juntas R15 lidas na hora, e o quadril é compensado pela altura do LowerTorso (referência 0,4) para escalas R15 diferentes.
- `LoboAnimacao`: publica `ReplicatedStorage.LoboAncestral.MapaAnimacoes` (id → clipe).
- `ConfigKitLobo`: `Montaria.desnivel_lado = 1,6`.

**Depois (medido em Play):**

| Estado | quadril − sela | desvio rel. Coluna2 | movimento do dorso | salto/quadro |
|---|---|---|---|---|
| repouso | 0,00 | 0,00 | 0,11 | 0,00 |
| trote | 0,00 | 0,00 | 0,32 | 0,00 |
| corrida | 0,00 | 0,00 | 0,63 | 0,01 |
| virar | 0,00 | 0,00 | 0,63 | 0,01 |
| salto correndo | 0,00 | 0,00 | 1,98 | 0,02 |
| salto parado | 0,00 | 0,00 | 1,98 | 0,03 |
| escala 0,8 / 1,25 | 0,00 / 0,00 (antes da compensação: +0,04 / −0,05) | 0,00 | — | 0,00 |

- O cálculo do dorso bate com o osso real do cliente com erro de 0,001 a 0,017.
- Os picos que sobram na subida (1,2 stud e 23–25° por quadro, com render a cerca de 15 q/s) e na descida (0,8–0,9 / 16–17°) são do próprio caminho do Blender: impulso para a sela em t≈1,9 s, giro do quadril em t≈2,1 s, pulo para o chão em t≈1,1 s. Medido nos dados: 1,30 / 24° e 0,89 / 17°.

**Casos de falha (Play, roteiro TESTE_Mont3), todos como esperado:**
- subir com parede do lado: recusado, sem solda;
- descer durante a subida: ignorado, termina montado;
- dois lados bloqueados: recusado; só o E bloqueado: desce pelo D;
- pular e descer logo após o pouso;
- morrer montado: solta na hora, lobo livre;
- reaparecer e montar de novo;
- escala R15 0,8 e 1,25 (subir, sentar, descer).

**Evidências** (`montaria/review_r3/`):
- `Montaria_r3_antes_depois.mp4`: lado a lado, tempo real;
- `Montaria_r3_tempo_real.mp4`;
- `Montaria_r3_camera_lenta.mp4`: 0,4×, subida E/D, saltos, descida E/D;
- `folha_r3_blender_antes_depois.jpg`: Blender × antes × depois.

**Diferença visível ao Blender:** no Blender o cavaleiro inclina mais o tronco para a frente e fica mais encaixado. No Studio ele fica mais ereto, com inclinação só por marcha e aceleração.

**NÃO testado:**
- dois clientes: o código é o mesmo para qualquer cavaleiro, mas não foi rodado com 2 jogadores;
- perfil de celular;
- teclas físicas pelo usuário (os testes usaram o gancho do servidor);
- cancelamento por golpe/queda do lobo montado;
- terreno inclinado real.
- **Retorno do usuário (26/11):** "o lobo pode ser menos duro de se movimentar". Na entrevista ele marcou giro, curvas, arrancada/freada e passo lento, mantendo as velocidades. Esse ajuste fica para a r4, usuário autorizou ("Pode seguir").

**No place:**
- backup `ServerStorage.Backup_Montaria_v111_2026-11-26`;
- scripts TESTE_* removidos;
- a medição do cliente só liga com o atributo `TESTE_MedirCavaleiro`.

Sem commit.

### Montaria r4 — movimento montado menos duro (26/11/2026, place salvo v122; aguardando avaliação)
Pedido: "o lobo pode ser menos duro de se movimentar". Na entrevista o usuário marcou quatro pontos (giro lento, curva sem animação, arrancada/freada lentas, falta de passo) e pediu velocidades máximas iguais.

**Causa medida (r3):** o giro tinha taxa constante, ligada e desligada em um único quadro (sem aceleração angular), com tetos de 90/110/75°/s. A aceleração era 9/s e a freada 14/s, e não havia passo nem clipes de curva montado.

**Mudanças:**
- `LoboMontaria.passo`:
  - **Giro:** proporcional ao erro (`giro_ganho = 6`), limitado pela aceleração angular (`giro_alfa = 720°/s²`), com tetos maiores: parado 150, trote 180 e corrida 140°/s.
  - **Inclinação na curva (trote/corrida):** o corpo inclina para dentro, com valor físico atan(v·w/g) × 0,6, até 9°, em volta de um ponto 3 studs acima do pivô. O cavaleiro vai junto, porque está soldado ao RootPart.
  - **Passo montado:** `Andar` a 3,02. Vira pelas curvas `AndarCurvaE/D`, com a mesma mistura reta + curva do lobo a pé e centro 2,196 à frente, a até 45°/s (a pé: 30).
  - **Parado de costas para o destino (> 110°):** `VirarE/D` no lugar, com o clipe a 2,2×.
  - **Partida e Freada:** `Partida` a 1,6× ao sair do parado para trote/corrida, e `Freada` a 2× ao parar vindo do trote/corrida. A rampa de velocidade acompanha a duração do clipe.
- `ConfigKitLobo.Montaria`:
  - `acel` 9 → 16 e `frear` 14 → 22;
  - parâmetros novos: `giro_ganho`, `giro_alfa`, `vel_andar`, `giro_andar`, `virar_ang`, `virar_vel`, `partida_vel`, `freada_vel`, `inclina_*`;
  - velocidades de trote e corrida iguais.
- `LoboKit_Servidor`: `virarNoLugar(L, sinal, vel)` aceita ritmo (a pé continua 1), e a montaria recebe `misturarCurva` e `virarNoLugar`.
- `LoboMontaria_Cliente`:
  - **Ctrl** alterna o passo;
  - botão **Passo** no celular;
  - dica da tela atualizada;
  - envia o passo ao servidor (o servidor ignora o passo quando há corrida).

**Medido em Play (roteiro TESTE_Mont4, mesmos comandos antes e depois):**

| Movimento | r3 | r4 |
|---|---|---|
| Meia-volta parado (até 5° do alvo) | 1,68 s | 1,33–1,38 s (VirarD no lugar + trote) |
| Parado → corrida (v ≥ 20) | 2,30 s | 1,67–1,70 s |
| Curva de 90° correndo | 1,22 s | 0,90–0,92 s |
| Corrida → parado | 1,60 s | 0,75–0,78 s |
| Passo: curva de 90° | não havia passo (trotava: 0,85 s) | 2,65 s a 3,02 de velocidade, clipe Andar + curvas |

- Aceleração angular: na r3 o giro saltava para a taxa cheia em um quadro, por construção. Na r4 o código limita a 720°/s².
- A medição de giro por quadro no servidor oscila (o roteiro e a locomoção rodam no mesmo Heartbeat e a ordem entre eles varia), por isso a comparação usa só os tempos.
- Sem erros de script nas rodadas.

**Evidências:** `montaria/review_r4/Montaria_r4_antes_depois.mp4` (tempo real) e `Montaria_r4_camera_lenta.mp4` (0,5×), lado a lado.

**NÃO testado:**
- teclas físicas (Ctrl, Shift), celular e dois clientes;
- terreno inclinado: a inclinação na curva pode afastar as patas do chão em encosta;
- bote/poderes montados com a inclinação: o bote e o kit regravam o pivô sem inclinação, o que é esperado.

**Números:** [PROPOSTA].

**No place:**
- backup da r3 em `ServerStorage.Backup_Montaria_r3_v119_2026-11-26`;
- scripts TESTE_* removidos.

Sem commit.

### Montaria r5 — pulo comum montado em fases (27/11/2026, place salvo v131; aguardando avaliação)
Pedido: ao pular e pousar, o lobo parecia andar parado, a passada continuava no lugar do amortecimento e o salto era baixo para o porte.

**Medido antes (v122, Play, pulo pelo remoto real `Comando "pular"`, 7 casos):**
- O pivô não subia (0,00). Só a malha subia pelo clipe `Salto`: pés no máximo ~2,5 e dorso +1,9.
- A velocidade não mudava no pulo: 7,7 no trote e ~22 na corrida, iguais no preparo, no voo e no pouso.
- Trote/Corrida seguiam tocando com peso 1,0 por baixo do `Salto` e voltavam sozinhas quando ele terminava (1,6–1,8 s).
- Com a direção solta no ar, o Trote continuava ciclando com o lobo parado por 1,0 s, porque a troca de animação ficava bloqueada enquanto `puloAte` estava ativo.

**Clipe `Salto`** (marcadores: Impulso 0,3; Decolagem 0,42; Aterrissagem 0,9; Recuperado 1,45):
- preparo: dorso 4,92 → 4,39;
- ápice em 0,6 (dorso 6,86);
- patas dianteiras tocam em 0,93 e traseiras em 1,07;
- compressão até 1,13.
- O clipe não foi alterado; ele é a base das fases.

**Correção** (`LoboMontaria`: `pular` + `passoPulo` novo; `ConfigKitLobo.Montaria.pulo_*`):
- **Preparo:**
  - freia para 30% da velocidade;
  - em movimento, o Salto entra em 0,25 s por cima da marcha, que desacelera junto e só sai por baixo no impulso;
  - correndo, o preparo é mais curto (o clipe começa em 0,2).
- **Impulso e voo:**
  - arco REAL do pivô de 2,6 [PROPOSTA] entre a decolagem e o pouso, somado ao arco do clipe;
  - clipe a 0,9×;
  - avanço no ar de 85% da velocidade (mínimo 4 com comando);
  - giro no ar limitado a 60°/s;
  - nenhuma marcha no ar.
- **Pouso:** o apoio freia para 30% (constante de 0,045 s).
- **Recuperação:**
  - sem comando: fica em Repouso até o fim do clipe;
  - com comando no passo/trote: sai em 1,3 e volta pela Partida;
  - com comando correndo: sai em 1,08 (depois da compressão) e volta à passada pelo Trote → Corrida.
- **Segurança:**
  - um pulo por vez;
  - o kit (habilidade/queda) cancela o pulo;
  - desmontar no ar fica para depois do pouso;
  - o bote montado (V/B) não começa no ar;
  - no ar, passa por cima do que estiver abaixo do corpo (degrau + arco + 2,4 das patas recolhidas); mais alto que isso, bate e cai no lugar.
- **Bug antigo corrigido:** a locomoção só checava o chão sob o pivô, e o focinho entrava ~7 studs na parede. Agora ela também confere à frente do corpo (`frenteDe`), no pulo e na marcha.
- `Hab_SaltoPredatorio`, Investida, dano, recargas e regras de combate não foram tocados. Cliente, cavaleiro e clipes também não.

**Medido depois (Play, mesmos 7 casos pelo remoto real):**

| | antes | depois |
|---|---|---|
| Pivô sobe | 0,00 | 2,56–2,60 |
| Ápice dos pés (acima do repouso) | ~2,5 | 4,9–5,1 |
| Marcha tocando durante o voo | 1,00 | 0,00 |
| "Andar parado" (marcha com corpo parado) | até 1,00 s | 0,00 s |
| Retomada sem comando | sozinha | nenhuma (Repouso) |
| Retomada com comando | marcha nunca parou | 1,10–1,15 s (corrida), 1,57–1,62 s (passo/trote) |
| Velocidade no contato (corrida mantida) | 21,9 | 12–17, caindo a ~5,5 em 0,2 s |
| Quadril − sela | 0,00–0,04 | 0,00–0,08 |

- **Percurso (rampa 30×4, plataforma com borda de 4, tronco 1,8×1,5, parede 12):**
  - pulo trotando na rampa e na plataforma: normal;
  - correndo da borda: sem afundar;
  - tronco: passou por cima correndo e seguiu;
  - parede: o focinho para na face (0 de penetração; antes 7) e o pulo contra ela cai no lugar.
- **Limite:** um bloco de 3,0 de altura e 2 de profundidade só é transposto com o pulo bem calculado; o voo correndo cobre ~10 studs e o corpo tem 13,4. Pulado cedo, o lobo para diante dele.
- **Deslize dos pés:** o medidor marca ~7,8/s até no trote sem pulo, então não serve para comparar. A comparação ficou no vídeo.

**Evidências** (`montaria/review_r5_pulo/`):
- `Pulo_r5_antes_depois.mp4`: lado a lado, tempo real;
- `Pulo_r5_camera_lenta.mp4`: 0,4×;
- `Pulo_r5_percurso.mp4`;
- `folha_pulo_r5.jpg`: Blender M4 × antes × depois × Lobo Ártico v49 (só princípio de passos).

**NÃO testado:**
- outro cliente observando: o arco é feito no servidor e o cavaleiro é calculado em cada cliente, mas não rodei 2 jogadores, para não pesar o PC;
- celular;
- teclas físicas (os testes usaram o remoto real com o gancho de direção);
- declive descendo;
- pulo seguido de golpe no ar.

**No place:**
- backup da v122 em `ServerStorage.Backup_Montaria_r4_v122_2026-11-27`;
- scripts TESTE_* e o percurso removidos.

Sem commit.

## 6ae. Kit Natureza — etapa 1: clipes das ativas no Blender (10/11/2026, aguardando avaliação) → `habilidades/`
- **Pedido:** `DOCS/pedidos/2026-11-10-lobo-ancestral-habilidades-passivas.md` (autoriza criar/testar o kit só no place isolado do lobo).
- **Studio (10/11):** o Studio conectado estava **sem place aberto** ("Place is not open") e não encontrei o `.rbxl` do Baseplate isolado de 05/11. A reserva em `DOCS/estado/studio-em-uso.md` (chat Lobo, 05/11) **não pôde ser confirmada**; nada foi feito no Studio. Precisa que o usuário abra o place isolado do lobo (ou um Baseplate novo).
- **Clipes novos (`habilidades/clipes_kit.py`, carregado com `LOBO_KIT=1`; os 24 clipes aprovados não mudam):**
  - `Hab_SaltoPredatorio` (1,35 s): mira agachado (orelhas para trás) → impulso → bote no ar (dianteiras esticadas para a frente, traseiras para trás, boca aberta) → aterrissa fechando a mandíbula → amortece. Marcadores Mira 0,30 / Impulso 0,36 / Decolagem 0,42 / Golpe = Aterrissagem 0,86 / Recuperado 1,35. Diferente do `Salto` de vida (que é um pulo sem mira nem mordida).
  - `Hab_UivoAncestral` (2,6 s): firma as patas, estufa o peito, uiva (mais curto que o `Uivo` de 4 s) e sacode a juba; termina com a cauda alta. Marcadores UivoInicio 0,55 / BuffInicio 0,6 / UivoFim 1,85 / Fim 2,6.
  - `Hab_Investida` (1,2 s): carga baixa → arranque em galope baixo (passada do `Corrida` aprovado, cabeça estendida, boca abrindo) → mordida avançando o pescoço → freia. Marcadores Carga 0 / Arranque 0,22 / Contato 0,86 / Freia 0,96 / Fim 1,2.
  - Todos **no lugar**: o arco do salto e o avanço da investida vêm do jogo (servidor/física), não do clipe.
  - QA: erro de IK ≤ 0,022, malha fora das patas ≥ 0,009 do chão, dedos ≥ 0,10. Gravado em `rig18/Lobo_Ancestral_Anim_Kit.blend` e `habilidades/clipes_kit/` (JSON + manifesto).
- **Vídeos:** `habilidades/videos_kit/` (normal e lento de cada clipe) e `folha_kit_lado.png`.
- **Parâmetros de protótipo — [PROPOSTA], não aprovados, um único módulo de configuração no place isolado:**
  | Item | Proposta |
  |---|---|
  | Noite (Caçador Noturno) | `Lighting.ClockTime` ≥ 18,5 ou < 5,5, lido **só no servidor**, a cada 1 s, com histerese de 0,1 h |
  | Caçador Noturno | +12% velocidade de perseguição, janela de esquiva +10%, +12% dano de mordida/garra |
  | Uivo Ancestral | 6 s; +15% velocidade, janela de esquiva +20%; recarga 18 s; energia 15 |
  | Acúmulo | bônus somados numa tabela única de modificadores (aditivos) com teto de velocidade +25%; a vantagem ambiental da Floresta (10–15%) continua fora dessa tabela e **não** é reaplicada; montado, os bônus de mobilidade valem para o lobo (montaria), não para o cavaleiro |
  | Salto Predatório | alcance 8–40 studs, linha de visão, voo 0,44 s, acerto num raio de 6 na aterrissagem; dano 1,4× força-base; recarga 8 s; energia 20 |
  | Investida | 30 studs em 0,56 s, largura 5, para em obstáculo; dano 1,2×; 1 acerto por alvo; recarga 6 s; energia 15 |
  | Instinto de Caça | pegadas/odor visíveis só para o dono: rastro de até 8 s de inimigos a ≤ 60 studs e com linha de visão; pistas de ninho a ≤ 150 studs como direção aproximada (±30°), a cada 30 s; sem marcador de posição |
- **Pendente (etapa 2, depois da aprovação dos clipes e com o place isolado aberto):** servidor do kit (passivas + ativas), VFX discretos de folhas/vento, sons, testes em Play/PC e custo com várias instâncias. Celular real não testado.

## 6af. Pernas e patas na marcha — v27 (10/11/2026, aguardando avaliação) → `review/pernas/`, `clipes27/`, `export27/`
- **Pedido:** corrigir pernas e patas tortas em Andar, Trote e Corrida, sem Studio, preservando repouso, pelagem, dormir e sela.
- **Base conferida:** Andar/Trote/Corrida de `clipes14` (vídeos de `videos14/`) = `clipes26` (diferença ≤ 0,002; só entraram as pálpebras). A versão anterior fica preservada: `clipes26/`, `export26/`, `rig18/Lobo_Ancestral_Anim.blend` (regenerado idêntico, diferença 0) e o script `review/pernas/anim_lobo_v26.py`.
- **Inspeção:** ciclo inteiro, quadro a quadro, em frente/lado/trás/3/4 + 2 closes baixos com chão (`review/pernas/render_ciclo.py` → `antes/`, `depois/`, folhas `folha_<clipe>_<vista>.png`); medição por perna e quadro nos ossos e na malha (`analisar_pernas.py` → `analise_antes.json`, `analise_depois.json`): plano da perna, dobra, torção de cada osso, sola, z da pata, cruzamento E×D. Perfil de pesos do punho/jarrete: `medir_pesos_punho.py`.
- **Defeitos encontrados (v26), por clipe e perna** (balanço = quadros com a almofada acima do chão):
  | Clipe | Perna | Quadros | Defeito | Causa |
  |---|---|---|---|---|
  | Andar | DE / DD | balanço q1–9 e q33–36 / q15–27 | pata dobra fora do plano da perna (ponta desvia para o lado); punho dobra demais com os dedos enrolados → "toco" escuro e prega na malha | alvo do IK: a pata girava em volta do X do MUNDO, mas a perna é inclinada (plano 12,7–16,9°); dobra + dedos somados; malha LOW com poucos vértices no carpo |
  | Trote | DE / DD | balanço q11–20 / q1–10 | idem, mais forte (pata vira "toco" em q4 e q15) | idem |
  | Corrida | DE / DD | balanço q1–6, q12–14 / q1–8, q13–14 | idem; de frente as patas dobradas giram para dentro (q3) | idem |
  | todos | dianteiras | apoio inteiro | calcanhar sobe desde o pouso (sola +2° → −9°): a pata rola para a ponta sustentando o peso; pelo da pata −0,03 a −0,04 dentro do chão | perfil de inclinação do apoio (linear do pouso à saída) |
  | Andar / Trote / Corrida | TE / TD | balanço (Andar q24–36 / q6–18; Trote q1–10 / q11–20; Corrida q6–14 / q7–14) | pata chega de ponta, dedos para baixo, até o pouso | a dobra do balanço só zerava no último quadro |
  | Corrida | TE / TD | q10–12 (recolhimento) | coxa torce 4,5–5,1° (pendência antiga da ficha) | IK com polo fixo; não piorou nem foi resolvido (ver tentativas) |
  - **Descartado como causa:** torção dos ossos pelo IK (< 5°), pesos (transição Antebraço→Mão e Canela→Metatarso já larga, ~1,4 stud) e o pivô dos ossos (joelho/cotovelo dobram para o lado certo em todos os quadros).
- **Correção (só no código da marcha em `anim_lobo.py`; repouso, pelagem, rig, pesos e os outros 19 clipes idênticos):**
  - dianteiras dobram em volta da **normal do plano da própria perna** (`EIXO_PATA`) e com 80% da dobra anterior (`LOBO_FLEX_DIAN`);
  - dedos menos enrolados no balanço (`LOBO_DEDO_BAL` 0,55);
  - a dobra das dianteiras termina antes do pouso; as traseiras mantêm o perfil do v26 e aplainam no fim do balanço (`LOBO_TRAS_APLAINA` 0,6);
  - pouso plano (`LOBO_INCL_POUSO` 1°, antes 4–6°) e calcanhar só sobe nos últimos 45% do apoio;
  - polo do IK das dianteiras 4 studs mais longe na marcha (`LOBO_POLO_LONGE`).
  - **Tentativas descartadas (medidas):** eixo da perna também nas traseiras (coxa da Corrida 4,5° → 9,8°, plano 12 → 21°); dobra traseira 0,75 e perfil rápido (coxa 9–10°); polo traseiro mais longe ou mais perto do centro (coxa 9–13°).
- **Resultados v26 → v27 (`analise_*.json`, manifesto):**
  - plano das dianteiras: Andar 12,7–16,9° → 11,5–14,8°; Trote 14,3–15,5° → 12,1–13,4°; Corrida 14,2–16,3° → 12,0–13,3°;
  - pata no chão: −0,03/−0,04 → −0,01 (as 4 patas, os 3 clipes); malha fora das patas 0,17–0,19 → 0,24;
  - distância mínima entre as pernas E×D: dianteiras 0,07–0,10 → 0,08–0,11; traseiras na Corrida 0,016 → 0,023;
  - traseiras: plano e torção da coxa iguais ao v26 (Corrida 12,2° / 4,5–5,1°);
  - erro de IK ≤ 0,0002, deslize 0, dedos ≥ 0,10; loops fechados (a marcha é periódica); Partida/Freada usam a mesma passada (IK 0, malha 0,24).
- **Evidências:** `review/pernas/AntesDepois_{Andar,Trote,Corrida}_{normal,lento}.mp4` (lado, close lateral, frente baixa e trás, antes × depois); folhas `antes/` e `depois/folha_*`; `zoom_antes_depois.png`; `closes_patas_<clipe>.png` (cada pata no apoio e no balanço, fora e frente, v26 × v27).
- **Compatibilidade:** `export27/Lobo_Ancestral.glb` reimportado (`validacao_glb.json`): 19.614 tris, 58 ossos, 24 ações, pose de ossos-chave idêntica à referência (0,0), 0 vértices sem peso nem > 4 influências. Dormir/sela/ataques não mudam (JSON idênticos). Cavaleiro montado (`m4_montado.py` com o v27): igual ao v26, exceto a Freada (perna do cavaleiro −0,10 na sela num quadro; antes −0,02). `m4_montado.py` agora troca as ações do arquivo indicado (antes reaproveitava as antigas do `.blend` da sela).
- **Pendente:** a prega no carpo ainda aparece de leve na dobra máxima (malha LOW); coxa traseira da Corrida segue com 4,5–5,1° de torção; `Hab_Investida` usa o galope e precisa ser regenerada se o v27 for aprovado; Studio não testado. O v27 só substitui a base (`Lobo_Ancestral_Anim.blend`, `clipes26`/`export26`) depois da aprovação.

## 6ag. Pendências da v27: prega do carpo e torção da coxa — v28 (10/11/2026, APROVADA VISUALMENTE no Blender pelo usuário em 10/11; Roblox não testado) → `review/pernas2/`, `clipes28/`, `export28/`
- **Preservado para comparação:** v26 (`Lobo_Ancestral_Anim.blend`, `clipes26/`, `export26/`, `Lobo_Ancestral_Rig.blend`) e v27 (`Lobo_Ancestral_Anim_v27.blend`, `clipes27/`, `export27/`, script `review/pernas2/anim_lobo_v27.py`). A v28 tem rig próprio: `rig18/Lobo_Ancestral_Rig_v28.blend` → `Lobo_Ancestral_Anim_v28.blend`.
- **Diagnóstico (antes de editar; `diag_carpo_coxa.py` → `diag_v26/v27.json`; renders `diag_render.py` com malha, pesos, ossos, eixo de dobra e dedos → `diag_<clipe>_<perna>_<q>.png`):**
  - **Carpo:** flexão máxima na Corrida q1 (62° na v27; 97° na v26). Sem auto-interseção pata×antebraço (0) e sem pelo na região. O lado **palmar** comprime (arestas a 55% na Corrida, 67% no Trote) e forma um vinco em V; tufos de pelo do antebraço entram no vinco. A transição de pesos já era larga (~1,4 stud) — suavizá-la (`suavizar_carpo.py`, 3 intensidades) só levou 0,55 → 0,56–0,60 e piorou o Deitado. **Causa: geometria esparsa (3–7 vértices por faixa no carpo) + skin linear na rotação do carpo**, não os pesos nem o pelo.
  - **Coxa (Corrida q10–12, recolhimento):** o jarrete abre +0,12 em x (abertura lateral `abre` do balanço do galope) e o joelho entra até x 0,82 (repouso 0,95). Com o polo do joelho parado, o plano da perna gira e a coxa torce 4,5–5,1°. **Causa: alvo do IK com desvio lateral contra um polo fixo** (diferente das tentativas da v27, que moviam o polo de forma fixa).
- **Correção (menor mudança):**
  - **coxa:** o polo do joelho acompanha o desvio lateral do alvo (`LOBO_POLO_SEGUE` 1, só na marcha). Testado também sem a abertura lateral (`LOBO_ABRE_TRAS` 0): mesma torção, menos folga entre as traseiras.
  - **carpo:** osso auxiliar `CarpoE/CarpoD` (filho do antebraço, na junta) que recebe metade do giro da pata (`osso_carpo.py`, fração de peso 0,8, raio 0,9; `anim_lobo.carpo_meio`), mais 2 anéis de arestas só nos carpos (`aneis_carpo.py`, UV e pesos interpolados; +102 vértices, 19.614 → 19.818 tris; 4 influências no máximo). Só o osso ou só os pesos não mudavam o visual; os dois juntos arredondam a dobra (`zoom_carpo_4v.png`).
  - **clipes que não são da marcha:** os ossos antigos ficam **idênticos** aos da v27 (`mesclar_v28.py`; sem isso o assentamento por malha mudava até 0,16 no dormir); só ganham as chaves do osso do carpo. Andar/Trote/Partida/Freada também ficam iguais nos ossos antigos; só a Corrida muda (polo).
- **Resultados v26 → v27 → v28 (`diag_v28.json`, `analise_v28.json`, manifesto):**
  | Medida | v26 | v27 | v28 |
  |---|---|---|---|
  | Carpo, compressão palmar mín. (Corrida / Trote / Andar) | 0,19 / 0,44 / 0,68 | 0,55 / 0,67 / 0,79 | 0,67 / 0,79 / 0,85 |
  | Carpo, lado dorsal mín. (Corrida / Trote) | 0,38 / 0,62 | 0,66 / 0,75 | 0,65 / 0,70 |
  | Coxa, torção máx. na Corrida | 5,1° | 5,1° | 3,1° |
  | Joelho x mín. no recolhimento (repouso 0,95) | 0,82 | 0,82 | 0,87 |
  - pata no chão ≥ −0,012; sola plana no pouso e calcanhar só no fim do apoio (como a v27); deslize 0; IK ≤ 0,0002; dedos ≥ 0,10; malha ≥ 0,24; distância mín. entre pernas E×D: dianteiras 0,06–0,07, traseiras 0,030–0,034.
  - Dormir/Deitado/Sentado: ossos idênticos; visual igual nas 3 vistas (`diag_dormir_v27_v28.png`). No Adormecer, a pata dobrada sob o peito tem mais compressão dorsal (0,28 → 0,15), em região escondida.
- **Evidências:** `v26_v27_v28_{Andar,Trote,Corrida}_{normal,lento}.mp4` (lado, close lateral, frente baixa e trás; mesma câmera e luz); `closes_v26_v27_v28_<clipe>.png` (cada pata no apoio, no balanço e no pouso); `zoom_carpo_3v.png`, `zoom_carpo_4v.png`, `diag_*.png`.
- **GLB (`export28/validacao_glb.json`):** 19.818 tris, 60 ossos (58 + CarpoE/D), 24 ações, 2 texturas 1024, pose de referência idêntica (0,0), 0 vértices sem peso nem > 4 influências. Cavaleiro montado igual à v27.
- **Limitações e pendências:**
  - ainda há um vinco suave no carpo na flexão máxima da Corrida e tufos de pelo do antebraço entram nele; reduzir mais exigiria menos flexão (`LOBO_FLEX_DIAN`) ou mais geometria no carpo da LOW;
  - a coxa ainda torce 3,1° na Corrida (o jarrete continua abrindo 0,12 para não cruzar as pernas);
  - o esqueleto passa a ter 60 ossos: o GLB da sela (M3, 58 ossos) precisa ser reexportado com o rig v28 antes do Studio, se a v28 for aprovada;
  - `Hab_Investida` só deve ser regerada depois da aprovação; Studio não testado.

## 6ah. Sela e kit compatibilizados com a marcha v28 (10/11/2026, sela v28 e nova Investida APROVADAS pelo usuário em 10/11; Roblox não testado)
- **Status da base:** a marcha **v28** (§6ag) foi **aprovada visualmente no Blender** pelo usuário em 10/11. **Nada foi testado no Roblox.** v26 e v27 continuam preservadas.
- **Sela (`montaria/m3b_sela_v28.py` → `montaria/export_sela_v28/`):** a MESMA sela de jogo da M3 (malha, material único, UV, 3 texturas 1024, escala, posição e pesos) reexportada com a armadura de 60 ossos (58 + CarpoE/CarpoD, sem peso na sela). Bind pose: os 58 ossos antigos têm repouso idêntico ao do rig v28 (diferença 0,0); os 2 novos, 1,6e-7.
  - **Reimportação (`m3b_validar.py` → `export_sela_v28/validacao_sela_v28.json`):** sela v28 e lobo v28 com 60 ossos, mesmos nomes, mesmos pais, repouso mundial igual (0,0); sela v28 = sela M3 em vértices (8.113), triângulos (8.440), posição (0,0), UV (0,0), material, imagens e pesos (idênticos); máx. 4 influências, 0 sem peso, nenhum peso em CarpoE/D.
  - **Sela sobre o lobo (`m3b_sela_marcha.py` → `montaria/review_m3b/`, prancha `prancha_sela_v26_v28.png`):** v26 + sela M3 × v28 + sela v28 em Andar, Trote, Corrida, Partida, Freada, Salto e Impacto: profundidade máxima do pelo sob a sela −0,11 a −0,28 e fração da face de baixo dentro do pelo 0,6–3%, iguais nas duas versões (é o pelo comprimido sob a sela, já presente na M3 aprovada).
  - O GLB da sela M3 de 58 ossos (`export_sela/`) continua guardado para comparação.
- **Hab_Investida (`habilidades/clipes_kit.py`; anterior em `clipes_kit_v27.py`):** regerada sobre a Corrida v28 no rig v28 (`LOBO_KIT=1` → `rig18/Lobo_Ancestral_Anim_Kit_v28.blend`, `habilidades/clipes_kit28/`).
  - Mesmas fases e marcadores (Carga 0 / Arranque 0,22 / Contato 0,86 / Freia 0,96 / Fim 1,2), 37 quadros, no lugar.
  - **Patinagem corrigida** (já existia na versão anterior): curva de velocidade do avanço que o jogo aplica (`clipes_kit28/Investida_velocidade.json`: parado → rampa no Arranque → galope 21,4 studs/s → desacelera até o Freia → parado); as patas apoiadas ficam plantadas e recuam nessa curva; na carga só o corpo abaixa; recuo além de 0,75 vira um passo curto; na freada, passos alternados até o repouso (antes deslizavam 0,55). Também a regra da marcha (eixo da perna e polos) vale em todas as fases (antes trocava nas misturas).
  - **QA (`habilidades/qa_investida.py`, `diag_carpo_coxa.py`):** deslize das patas apoiadas 33,9 → 0,0 no avanço e 3,4 → 0,6 parado (o 0,6 é o quadro em que a curva zera); carpo: dobra máx. 99,5° → 66,9°, compressão palmar 0,18 → 0,64 (sem "toco"); coxa: torção 6,0° → 3,5°, joelho x mín. 0,79 → 0,85; IK 0,0003; malha ≥ 0,028 do chão; dedos ≥ 0,10.
  - Evidências: `habilidades/Investida_v27_v28_{normal,lento}.mp4` (lado, close lateral, frente baixa e trás), `closes_investida_v27_v28.png` (4 patas no apoio, no balanço e na freada, fora e frente), folhas `folha_investida_v28_{lado,close_lado,tras,frente}.png`, `comparar_referencia_v28.png`.
- **Hab_SaltoPredatorio e Hab_UivoAncestral:** só reexportados no esqueleto v28 — ossos antigos idênticos aos anteriores (diferença 0,0), mesma duração, mesmos marcadores, IK e malha; ganharam apenas as chaves do osso do carpo. Os 3 clipes do kit continuam **aguardando avaliação** (§6ae) e os números de combate seguem **[PROPOSTA]**.
- **Limitações:** a sela do jogo continua com o pelo comprimido sob ela (como na M3); a Investida ainda dobra a coxa 3,5° no galope; a curva de avanço é sincronismo de animação, não parâmetro de combate aprovado; Studio não usado.

## 6ai. Marcha v29: Andar e Corrida inspirados no Lobo Ártico (10/11/2026, aguardando avaliação; NÃO substitui a base v28) → `marcha/marcha_v29.py`, `review/marcha_v29/`, `clipes29/`, `export29/`
- **Pedido:** dar ao Andar e à Corrida a naturalidade do Lobo Ártico v29 (só esses dois clipes). Fontes só lidas: `Lobo_Artico_Ref/anim_v29/CR_LoboArtico_Anim.blend`, `clipes_v12.py`, `clipes_v21.py`, `marcha_v21.py` e a ficha do Ártico §8.26–8.31.
- **Lado a lado antes de alterar (`render_comparar.py`, mesmas câmeras relativas, luz e chão; 2 ciclos):** v28 × Ártico em lado, frente, trás, 3/4 e 2 closes; medição comparável normalizada pela perna e pela cernelha (`medir_marcha.py` → `marcha_v28.json`, `marcha_artico.json`).
- **Diferenças encontradas (v28 → Ártico):**
  | | Andar | Corrida |
  |---|---|---|
  | Sequência | igual (TE, DE, TD, DD lateral) | v28 **transverso** (TE, TD, DE, DD) → Ártico **rotatório** (TE, TD, DD, DE) |
  | Apoio (fração) | 0,72 → 0,61–0,69 | 0,36–0,43 → 0,29–0,36 |
  | Altura do balanço / perna | 0,07 → 0,10–0,135 | 0,16–0,17 → 0,18–0,22 |
  | Varredura do apoio / perna | 0,40–0,42 → 0,45–0,50 | 0,56–0,60 → 0,46–0,65 |
  | Dobra do carpo no balanço | 1–2° (pata rígida) → 67–77° | 37–38° → 103–111° |
  | Cotovelo | 34° → 45–48° | 75° → 97–100° |
  | Balanço da pata | perfil suave → **min-jerk**, altura que só zera no toque | idem |
  | Rolamento da sola | desde 55% do apoio → só nos últimos ~28% | idem (~40%) |
  | Corpo | quadril sobe-desce 2,7× e arfagem 1,6° → nivelado | traseira pula, frente parada → suspensão recolhida, coluna recolhe/estende |
  | Cauda lateral (/cernelha) | 0,31 → 0,12 | 0,09 → 0,05 |
  | Dedos no apoio | retos (0°) → 3–15° para fora (no Ancestral mantidos retos) | idem |
- **Nova versão (reversível, `LOBO_MARCHA29=1`; Trote, Partida, Freada, transições, habilidades e modelo/rig/pesos/texturas intocados):** `marcha29()` com balanço min-jerk, altura até o toque, rolamento no fim do apoio, dobra do carpo/jarrete no meio do balanço e desfeita antes do pouso, dedos retos, regra da v28 (eixo da perna, polos, carpo auxiliar). Andar: passada 2,25 (3,02 studs/s), apoio 0,62, alturas 0,58/0,48, dobra 48°/34°, corpo nivelado e cauda menor. Corrida: **galope rotatório** (fases do Ártico), apoio 0,28, 21,43 studs/s (igual à v28), alturas 0,95/0,85, dobra 45°/30°, coluna recolhe/estende, arfagem 6°, cabeça estabilizada, cauda de contrapeso, orelhas para trás. A dobra do carpo foi limitada (com a do Ártico, 88–120°, a compressão palmar caía para 0,30–0,51: volta do "toco").
- **Montagem:** `review/marcha_v29/montar_v29.py` → `rig18/Lobo_Ancestral_Anim_v29.blend` (cópia da v28 com só `Lobo_Andar` e `Lobo_Corrida` trocados) e `clipes29/` (= clipes28 + Andar/Corrida; os outros 22 JSON idênticos). v26, v27 e v28 preservadas.
- **Resultados (v28 → v29; Ártico entre parênteses):**
  | | Andar | Corrida |
  |---|---|---|
  | Carpo da frente (dobra máx.) | 2° → 40° (66°) | 38° → 48° (103°) |
  | Cotovelo | 35° → 49° (48°) | 75° → 79° (100°) |
  | Altura do balanço frente/trás (/perna) | 0,068/0,065 → 0,123/0,097 (0,131/0,104) | 0,169/0,161 → 0,201/0,171 (0,219/0,183) |
  | Apoio frente | 0,72 → 0,69 (0,61) | 0,36 → 0,36 (0,36) |
  | Quadril sobe-desce (/cernelha) | 0,030 → 0,009 (0,012) | 0,117 → 0,134 (0,065) |
  | Arfagem | 1,96° → 0,45° (0,06°) | 6,6° → 9,3° (7,6°) |
  | Cauda lateral | 0,31 → 0,13 (0,12) | 0,09 → 0,10 (0,05) |
  | Deslize / IK | 0 / 0 → 0 / 0 | 0 / 0,0002 → 0 / 0,0003 |
  | Sola: z mín. / inclinação no apoio | −0,011 / −7,8…−0,5° → −0,012 / −8,4…−0,4° | −0,012 / −9,3…−0,5° → −0,012 / −8,5…−0,4° |
  | Compressão palmar do carpo | 0,85 → 0,65 | 0,67 → 0,58 |
  | Torção da coxa | 2,4° → 2,1° | 3,1° → 4,6° |
  | Distância mín. pernas E×D (frente/trás) | 0,073/0,031 → 0,074/0,034 | 0,068/0,030 → 0,066/0,027 |
  | Emenda do loop (maior passo / emenda) | 0,175 / 0,087 (contínuo) | 0,318 / 0,130 (contínuo) |
  - (A cernelha do Ártico é medida em `Coluna3` e a do Ancestral no topo da escápula: comparação de corpo é aproximada.)
- **GLB `export29/` (reimportado, `validacao_glb.json`):** 19.818 tris, 60 ossos, 24 ações, 2 texturas 1024, 0 vértices sem peso, ≤ 4 influências, pose de referência idêntica.
- **Sela v28 sobre a v29 (`m3b_sela_marcha.py` → `review/marcha_v29/sela_v28|sela_v29`):** Corrida igual (−0,288 / 3,1% contra −0,28 / 3,1%); Andar: pelo sob a sela até −0,18 num quadro (v28 −0,11), 0,9% da face de baixo (v28 0,8%) — leve aumento pela nova rolagem lateral; sem interpenetração nova visível.
- **Evidências:** `v28_v29_Artico_{Andar,Corrida}_{A,B}_{normal,lento}.mp4` (A = lado, 3/4, close lateral; B = frente, trás, close frontal; 2 ciclos), folhas `folha_<clipe>_{lado,close_lado,frente,tras}.png`, `closes_patas_<clipe>_v28_v29.png` (4 patas em pouso, apoio, impulso e balanço, fora e frente), `comparar_referencias.png`, `marcha_v28/v29/artico.json`, `diag_v29.json`, `analise_v29.json`.
- **Limitações:** a carpa dobra menos que a do Ártico (limite da malha LOW do Ancestral); na Corrida o quadril ainda sobe-desce mais que a frente e a coxa torce 4,6° (v28 3,1°). Alternativa medida: arfagem em fase com a subida (`LOBO_V29_PIT=-4 LOBO_V29_PIT_F=0.78`) deixa o corpo mais parecido com o Ártico (quadril 0,044, cernelha 0,034) mas a coxa vai a 5,8°.
- **Dependência:** `Hab_Investida` usa o galope da v28 (transverso). Se a Corrida v29 for aprovada, a Investida precisa ser regerada sobre o galope rotatório em outra etapa.
- **Base:** a v28 continua a base aprovada; a v29 só a substitui após avaliação. Roblox/Studio não usados.

## 6aj. Marcha v30: correção das regressões da v29 em Andar e Corrida (10/11/2026, aguardando avaliação; NÃO substitui a base v28) → `marcha/marcha_v30.py`, `review/marcha_v30/`, `clipes30/`, `export30/`
- **Preservado:** v28 (base aprovada) e v29 (`marcha_v29.py`, `Anim_v29.blend`, `clipes29/`, `export29/`) intactas. A v30 é carregada com `LOBO_MARCHA30=1` e montada por `review/marcha_v30/montar_v30.py` (cópia da v28 com só Andar e Corrida trocados); os outros 22 clipes de `clipes30/` são idênticos à v28.
- **Diagnóstico quadro a quadro da v29 (`diag_carpo_coxa.py`, `analisar_pernas.py`):**
  - **carpo do Andar:** a compressão palmar só cai no meio do balanço (DE q1–5, DD q19–23), proporcional ao ângulo do punho (20° → 0,98; 46° → 0,74; 64° → 0,65). Limite da malha LOW: para 0,85 o carpo precisa ficar perto da v28.
  - **coxa da Corrida:** a torção cresce no apoio, à medida que a pata traseira recua (q3–q7: 1,7° → 5,3°). O plano de repouso da perna traseira é inclinado (9°) e não é paralelo ao movimento; a pata que recua em linha reta sai desse plano e o joelho gira (jarrete x 1,00 / joelho 1,05).
  - **quadril da Corrida:** o sobe-desce vinha da **arfagem em torno do centro do tronco** (a traseira, longe do pivô, subia e descia ~0,7 stud), não da subida do corpo.
- **Hipóteses testadas e descartadas (medidas):** polo do joelho preso à raiz (coxa 4,6 → 5,2°); polo calculado no plano de repouso (coxa 6,9°, traseiras a 0,01); abrir a traseira no balanço (6,2–8,2°); fração maior do carpo auxiliar (pior); correção lateral do jarrete também no apoio (coxa 2,5°, mas a pata deslizava de lado 0,7–3,3 studs/s); menos rolamento da traseira, mais arfagem ou menos coluna (4,1–4,4°).
- **Correção adotada (só no código da marcha v30):**
  - **coxa:** no balanço, a pata traseira é posta para o jarrete ficar no plano de repouso da perna; no apoio, x constante (o do meio do apoio) → sem deslize lateral; apoio traseiro um pouco à frente (centro 0,35);
  - **corpo da Corrida:** arfagem 4,5° em torno do **quadril** (a frente sobe e desce, o quadril fica estável, como no Ártico), subida do corpo 0,10, flexão da coluna/pelve à metade, menos rolamento da sola traseira (12°);
  - **carpo:** Andar com dobra de 10° e rolamento de 14° (limite da malha para 0,85+); Corrida com dobra de 38°.
  - Mantidos da v29: galope rotatório, balanço min-jerk, altura que só zera no toque, patas apontadas para a frente, velocidades (Andar 3,02, Corrida 21,43 studs/s).
- **Resultados (v28 → v29 → v30; Ártico entre parênteses):**
  | | Andar | Corrida |
  |---|---|---|
  | Compressão palmar do carpo | 0,85 → 0,65 → **0,865** | 0,674 → 0,58 → **0,672** |
  | Compressão dorsal do carpo | 0,79 → 0,63 → 0,825 | 0,645 → 0,64 → 0,675 |
  | Torção da coxa | 2,38° → 2,05° → **1,63°** | 3,13° → 4,62° → **3,12°** |
  | Quadril sobe-desce (/cernelha) | 0,030 → 0,009 → 0,009 (0,012) | 0,117 → 0,134 → **0,033** (0,065) |
  | Cernelha (ombros) sobe-desce | 0,026 → 0,013 → 0,013 (0,012) | 0,028 → 0,018 → **0,104** (0,138) |
  | Arfagem | 1,96° → 0,45° → 0,45° (0,06°) | 6,6° → 9,3° → **7,3°** (7,6°) |
  | Flexão da coluna | 2,2° → 1,9° → 1,9° (0,9°) | 14,2° → 15,5° → 7,9° (8,2°) |
  | Dobra do carpo da frente | 2° → 40° → 8° (66°) | 38° → 48° → 35° (103°) |
  | Cotovelo | 35° → 49° → 47° (48°) | 75° → 79° → 68° (100°) |
  | Altura do balanço frente (/perna) | 0,068 → 0,123 → 0,123 (0,131) | 0,169 → 0,201 → 0,201 (0,219) |
  | Distância mín. pernas E×D (frente/trás) | 0,073/0,031 → 0,074/0,034 → 0,069/0,028 | 0,068/0,030 → 0,066/0,027 → 0,069/0,032 |
  | Deslize (frente e lateral) / IK | 0 / 0 em todas | 0 / 0,0002 → 0 / 0,0003 → 0 / 0,0002 |
  | Pata abaixo do chão | −0,011 / −0,012 / −0,011 | −0,012 nas três |
  | Loop: maior passo / emenda | v30 0,101 / 0,038 | v30 0,226 / 0,126 (contínuo) |
  - (A cernelha do Ártico é medida em `Coluna3`, a do Ancestral no topo da escápula: comparação de corpo aproximada.)
- **Compromisso explícito:** no Andar, a meta de 0,85 só é atingida com o carpo quase sem dobra no balanço (8°, contra 66° do Ártico); a fluidez do Andar vem da passada min-jerk, da altura do balanço (0,123) e do cotovelo (47°). Com dobra de 25–35° a compressão fica em 0,81–0,76 (mais próximo do Ártico, mas pior que a v28). Na Corrida o carpo dobra 35° (v28 38°).
- **Pequenas pioras restantes:** no Andar a distância entre as pernas cai um pouco (0,073/0,031 → 0,069/0,028), sem cruzamento.
- **GLB `export30/` (reimportado):** 19.818 tris, 60 ossos, 24 ações, 2 texturas 1024, 0 vértices sem peso, ≤ 4 influências, pose de referência idêntica (0,0), 5,90 MB (igual à v28): sem custo adicional para PC/celular.
- **Sela v28:** Andar −0,182 / 1,0% e Corrida −0,286 / 3,5% de pelo sob a sela (v28: −0,11 / 0,8% e −0,28 / 3,1%); leve aumento no Andar, já presente na v29; sem interpenetração nova visível.
- **Evidências (`review/marcha_v30/`):** `v28_v29_v30_Artico_{Andar,Corrida}_{A,B}_{normal,lento_0.5x}.mp4` (A = lado, 3/4, close lateral; B = frente, trás, close frontal; 2 ciclos), folhas `folha_<clipe>_{lado,close_lado,frente,tras}.png`, `closes_patas_<clipe>_v28_v29_v30.png` (4 patas no apoio, balanço e pouso), `comparar_referencias_v30.png`, `tabela_v28_v29_v30_artico.json`, `diag_v30.json`, `analise_v30.json`, `marcha_v30.json`.
- **Dependência:** `Hab_Investida` continua sobre a Corrida v28 (galope transverso); atualizar em outra etapa se a v30 for aprovada.
- **Base:** v28 continua a base aprovada. Roblox/Studio não usados.

## 6ak. v31: patas apontadas 100% para a frente (11/11/2026, patas retas APROVADAS pelo usuário em 11/11; Roblox não testado) → `review/patas_dir/`, `rig18/Lobo_Ancestral_Anim_v31.blend`, `export31/`
- **Pedido:** "as patas estão viradas para o meio... a direita aponta à esquerda e a esquerda à direita"; depois "ainda possuem uma virada ao outro lado, quero 100% reta à frente".
- **Diagnóstico:** os ossos dos dedos já apontavam para a frente; o desvio é da **malha** (modelagem), igual na v28 e na v30.
- **Medida confiável (`direcao_fixa.py`):** vértices FIXOS da ponta e do calcanhar de cada sola, escolhidos uma vez no modelo original (`indices_sola.json`) e acompanhados em todas as versões (as medidas por forma da sola — quartis e eixo de simetria — eram instáveis com 18–36 vértices e chegaram a dar sinais contraditórios). v30: dianteiras **−9,35°** e traseiras **−27,23°** (para dentro).
- **Primeira tentativa (36°/9°, guardada em `Lobo_Ancestral_Anim_v31_36graus.blend`):** traseiras passaram para **+8,8° para fora** — a "virada ao outro lado" que o usuário viu.
- **Correção final (`endireitar_patas.py` com 27,23° traseiras e 9,35° dianteiras, sobre a v30):** gira só os vértices das patas em volta do eixo vertical do centro da sola (peso total até 0,45 de altura, transição até 1,1). Ossos, pesos, UV, texturas, tris (19.818) e ações iguais.
- **Resultado (graus; + fora / − dentro):** repouso **0,0** nas quatro; traseiras **0,0** em todos os quadros medidos do Andar, Trote e Corrida; dianteiras apoiadas −0,2 a +0,1; dianteiras no balanço (dobradas) −1 a −5,7 (a dobra segue o plano inclinado da perna); Sentado dianteiras +4,5.
- **Contato:** pata abaixo do chão Andar −0,011 → −0,020, Trote −0,012 → −0,024, Corrida −0,012 → −0,025; distância entre pernas, deslize e IK iguais.
- **GLB `export31/`:** 60 ossos, 24 ações, 2 texturas, 0 vértices sem peso, ≤ 4 influências.
- **Evidências:** `Patas_retas_v30_v31_{normal,lento_0.5x}.mp4` (frente, trás, close frontal; Andar e Corrida), `final_{baixo_tras,baixo,frente_baixa,tras_baixa}.png` (v30 × 36° × final), `fixa_v30.json`, `fixa_v31.json` (36°), `fixa_v31d.json` (final).
- **Limitações:** pequeno aumento do afundamento da pata (até −0,025); no balanço as dianteiras dobradas giram até 5,7° para dentro (no ar). Base aprovada continua v28; v29/v30/v31 aguardam avaliação; Roblox não testado.

## 6al. Repertório de vida realista (11/11/2026; lotes 1 a 5 APROVADOS em 12/11) → `comportamento/`
- **Pedido:** "todas as animações realistas; ele viverá naturalmente na floresta ancestral: beber, comer, descansar, uivar, entre todas as outras de um lobo da vida real; melhore movimentação, posições, adicione se necessário".
- **Inventário atual (24 + 3 kit + 4 montaria):** Repouso, Observar, Andar, Trote, Corrida, Partida, Freada, VirarE/D, Sentar/Sentado/LevantarSentado, Deitar/Deitado/Descanso/LevantarDeitado, Adormecer/Despertar (dormir aprovado), Salto, Uivo, Rosnar, Mordida, Garra, Impacto; kit Salto Predatório/Uivo Ancestral/Investida; Montar/Desmontar E/D.
- **Plano por lotes (cada um mostrado e aprovado antes do próximo):**
  1. **Lote 1 — necessidades básicas (APROVADO 11/11):** `Beber` (7 s: desce abrindo as dianteiras, lambe em rajadas de ~3/s, ergue e olha em volta, volta a beber), `Comer` (8 s: morde, puxa com o pescoço para trás e sacode, mastiga de lado), `Farejar` (laço 4 s: nariz baixo varrendo E/D com fungadas), `Sacudir` (1,8 s: onda da cabeça à cauda, 4,5 Hz), `Espreguicar` (4 s: reverência e esticada da traseira), `Bocejar` (2,4 s: boca bem aberta, olhos fecham).
  2. **Lote 2 — conforto e higiene (APROVADO 11/11 após r4; Cocar retirado):** `LamberPata` (5 s deitado: cabeça sobre a dianteira E, lambidas ~3/s com pausa), `Cavar` (4 s: frente baixa, dianteiras alternadas puxando a terra sob o peito), `DormirEnrolado` (laço 6 s: corpo em arco, focinho para a garupa, cauda contornando). **Adiados:** rolar no chão e mudar de lado deitado (exigem rotação do corpo inteiro no chão; arriscado no rig atual).
  3. **Lote 3 — alerta e caça (feito, em avaliação):**
     - `Alerta` (4 s): congela, cabeça alta, orelhas giram para o som, fareja o ar e relaxa.
     - `Espreita` (laço, 0,86 studs/s): corpo 1,7 mais baixo (barriga 1,5 do chão), cabeça na linha do dorso, cauda baixa, passada curta e lenta (apoio 76%).
     - `FarejarAndando` (laço, 1,61 studs/s): passo lento, focinho baixo varrendo, fungadas.
     - `OlharTras` (3,6 s): por cima do ombro esquerdo, patas plantadas.
     - `Bote` (2,8 s, salto de rato): fixa agachado, ajeita as traseiras, salta alto em arco, cai com as dianteiras prendendo e o focinho na presa. Termina 2,4 à frente, como o Salto.
  4. **Lote 4 — social e vocal:** uivo sentado e em pé (revisão do atual), latido curto/aviso, ganido, rosnado com lábio (limite do rig), cauda conforme o estado.
  5. **Lote 5 — revisão dos clipes existentes** para mais naturalidade (Repouso com troca de peso e orelhas, Observar, Sentar/Deitar, Uivo), sem quebrar o que já foi aprovado.
- **Lote 1 — técnica:** `comportamento/clipes_vida_l1.py` (carregado com `LOBO_VIDA=1`, clipes aprovados intactos), no rig v28; ações gravadas em `rig18/Lobo_Ancestral_Anim_Vida_L1.blend` com as patas retas da v31; JSON em `comportamento/clipes_l1/`. Para o focinho alcançar o chão em pé, a frente desce (raiz −1,5, arfagem 24°) com as dianteiras abertas e o pescoço estende (ajuste `cara_no_chao` do dormir): queixo z 0,10 (beber), 0,18 (comer), 0,48 (farejar). QA: erro de IK ≤ 0,0003 (Espreguiçar 0,015), malha ≥ 0,06 do chão (Espreguiçar −0,59 = antebraço apoiado no chão na reverência, como no deitado). A reverência saía fraca porque a elevação automática do gerador erguia o peito e porque girar a raiz esticava demais as traseiras (IK 0,57); agora a frente desce pela curva da coluna/peito (12°) com a raiz −0,3/12° e o clipe fica fora da elevação automática. Vídeos em `videos_v31/vida_lote1/`.
- **Correção 11/11 (usuário: "ao se espreguiçar as patas viram para o lado"):** a versão entregue e APROVADA ("Aprovado, siga") usa `eixo_perna` (a pata dobra no plano da perna) com inclinação −60° na reverência. Registro factual: uma variante com −6° foi escrita mas não chegou a ser gerada (erro de sintaxe no comentário); o arquivo foi restaurado e reproduz exatamente o clipe aprovado (diferença 0,0).
- **Lote 2 — técnica:** `comportamento/clipes_vida_l2.py` (`LOBO_VIDA=2` carrega lote 1 + 2; aprovados intactos), rig v28; ações em `rig18/Lobo_Ancestral_Anim_Vida_L2.blend` com patas retas v31; JSON em `comportamento/clipes_l2/`. QA: Cocar IK 0,013 / malha −0,179 (= base Sentado); LamberPata IK 0,0003 / −0,394 (= base Deitado); Cavar IK 0,0003 / malha +0,054; DormirEnrolado IK 0,0087 / −0,618 (antebraço no chão). Correções: no Cocar o alvo da pata era longo (IK 0,49) → encurtado; rolagem ±5° fazia o quadril entrar no chão → 0°; a perna ficava escondida atrás do corpo → alvo deslocado X −0,6 (X −0,9 deu IK 0,124). O enrolar do DormirEnrolado é moderado (`LOBO_ENROLA` 1,0), mais visível de frente. Vídeos em `videos_v31/vida_lote2/` + `folha_lote2.png`. Roblox não testado.
- **Correção r2 11/11 (usuário: "dormindo de lado as patas ficam tortas e parece quebrar o pescoço; ao se espreguiçar as patas dobram muito; parece que coça o vento e se contorce todo"):**
  - **DormirEnrolado:** a curva girava o PEITO e as dianteiras ficavam presas (torciam); pescoço 66° + cabeça 16° + rolagem 6°. Agora o peito fica parado (desvio 0,019), a curva (12° × 3 ossos) gira só a garupa (raiz −36°) e as traseiras acompanham posição e direção (`yaw_pe`, novo e opcional em `aplicar`, não afeta os clipes aprovados); pescoço+cabeça 26° sem rolar, queixo no chão (0,05), cauda contornando. IK 0,0001, malha −0,46 (pelo do peito).
  - **Espreguicar:** dianteiras iam só 1,3 à frente e o antebraço dobrava sob o peito (malha −0,63). Agora esticam 2,8 (pata −38, `eixo_perna` mantido): IK 0,015, malha −0,30.
  - **Cocar:** a pata ficava 0,7 fora do corpo (no ar). Medido: a orelha fica a 7,2 do quadril e a perna alcança 4,95 — sentado, este modelo não alcança a orelha; agora coça o OMBRO/flanco (como lobos reais também fazem), pata na superfície do pelo, metatarso −60, vaivém curto 6/s; cabeça vira pouco e olha para a pata, sem sacudir. Trocado para a traseira ESQUERDA (`LOBO_COCA_LADO`, visível nas vistas de revisão). IK 0,0, malha −0,179 (= Sentado).
- **Correção r3 11/11 (usuário: "retire a animação de coçar, arrume as patas dobradas ao espreguiçar e não deixe a cabeça entrar dentro da perna"):**
  - **Cocar RETIRADO** (código, JSON, entrada do manifesto, ação `Lobo_Cocar` do `Anim_Vida_L2.blend` e vídeos). O lote 2 fica com LamberPata, Cavar e DormirEnrolado.
  - **Espreguicar:** medido no modelo de patas retas, a −38° a sola rolava ~8° e os dedos curvavam (ponta para baixo). Agora a pata dobra a −53° no plano da perna: chapada, reta para a frente (desvio 0,5°), na linha do antebraço. Pescoço −28/−12 e cabeça +4, para o focinho não entrar no antebraço.
  - **Cabeça × pernas dianteiras** (vértices da cabeça a < 0,45 / < 0,30 do osso do antebraço/mão, varredura a cada 0,2 s):
    - Espreguicar: 196 → 0.
    - LamberPata: 1003 → 0 (pata 0,35 para fora, queixo a 0,9, lambe por cima).
    - DormirEnrolado: 958 → 0 (queixo apoiado SOBRE as patas a 0,7, pescoço 12°).
    - Beber, Comer, Farejar, Sacudir e Bocejar: 0.
    - **Clipes antigos aprovados não alterados:** Adormecer 536 (t 1,6), Descanso 79 e Cavar 26 (< 0,45; contato leve). Aguardam decisão.
  - **QA:** Espreguicar IK 0,015 / malha −0,30; LamberPata IK 0,0003 / −0,39 (base Deitado); DormirEnrolado IK 0,0001 / −0,46.
- **Correção r4 11/11 (usuário: "encoste a cabeça no chão ou na perna, e arrume a perna que agora vira e fica torta ao se espreguiçar"):**
  - **Perna torta no Espreguicar:** o polo do cotovelo (ajuste da marcha) deixava o plano de dobra do cotovelo 85° fora da perna: o cotovelo entrava sob o peito e o antebraço torcia. Nova opção `polo_frente_vert` em `aplicar` (polo no plano vertical ombro→pata, com peso pela reverência; não afeta os clipes aprovados): plano 10–12°. Patas 0,3 para fora (pernas paralelas, alinhadas aos ombros) e 3° para fora (`yaw_pe`).
  - **Cabeça encostando sem entrar:**
    - Espreguicar: queixo no chão entre as patas (0,05). Contato só de pelo da bochecha: 6 vértices a < 0,30 do osso, que não mudam com patas mais abertas.
    - LamberPata: queixo 0,55 encosta na pata (0 a < 0,30).
    - DormirEnrolado: queixo 0,4 encostado na perna (0 a < 0,30).
  - **QA:** Espreguicar IK 0,015 / malha −0,30; LamberPata 0,0003 / −0,39; DormirEnrolado 0,0001 / −0,46.
- **Lote 3 — técnica:**
  - `comportamento/clipes_vida_l3.py`, gerado com `LOBO_VIDA=3 LOBO_MARCHA30=1` e carregado depois da marcha v30. Espreita e FarejarAndando usam `marcha29`, a mesma do Andar aprovado, com outro corpo e outra passada.
  - Ações em `rig18/Lobo_Ancestral_Anim_Vida_L3.blend` (patas retas v31); JSON em `comportamento/clipes_l3/`; vídeos em `videos_v31/vida_lote3/` + `folha_lote3.png`.
  - **QA:** IK ≤ 0,0003 (Bote 0,023 no ar); malha ≥ 0,05; cabeça dentro das pernas 0 em todos; plano do cotovelo 13–21° (andar 13–15°); deslize dos pés 0.
- **Ajustes medidos no lote 3:**
  - Espreita a −0,85 quase não agachava (−2,1 estoura o IK) → −1,7.
  - FarejarAndando: o focinho a 4,2 do chão → pescoço 60/35, frente −0,6/12° → 2,0. O pescoço do modelo é curto.
  - OlharTras: o peito girando 9° torcia o cotovelo (28°) → 4° (21°).
  - Bote:
    - com as patas juntas a cabeça entrava nas pernas (174 vértices) → patas na largura dos ombros (0);
    - focinho até 0,7 do chão;
    - a cauda baixa no agachado fazia a elevação automática erguer o lobo → cauda mais alta (base 25°) e agachado −1,6/−1,9.
- **Correção r2 do lote 3 (usuário: "na espreita a perna traseira parece se mover mais do que pode; no farejar a cabeça mais perto do chão, indo da esquerda para a direita; no bote parece que come os próprios pelos — dê um impulso com a cabeça para a frente"):**
  - **Espreita:** a −1,7 o joelho traseiro dobrava 130–155° e o jarrete até 112° (Andar: 63–98° e 73°). Agora: corpo −1,3 com a frente 5° mais baixa e passo traseiro curto (altura 0,18, dobra 10, rolamento 4, apoio centrado 0,35). Resultado: joelho 110–126°, jarrete 55–92°, faixa do jarrete 88 → 37.
  - **FarejarAndando:**
    - pescoço esticado para a frente (60/10, cabeça −5), em vez de dobrado (60/35/−26);
    - frente −1,0/18°;
    - nariz de 2,06 para 1,50 do chão e mais à frente das patas;
    - varredura E↔D de 9 para 16 (cabeça a < 0,30 da perna: 0).
  - **Bote:**
    - o pescoço dobrado até o queixo no chão afundava o focinho na juba do peito. Agora o peito desce (−1,6/30°) com o pescoço reto e o focinho fica 0,85 à frente do peito;
    - nova ESTOCADA (1,95–2,35 s): impulso só do pescoço para a frente e para baixo, com a boca abrindo. Girar o corpo tirava as traseiras do chão (IK 0,63);
    - traseiras 0,4 mais atrás;
    - IK 0,023 (só no ar); focinho 1,35; cabeça × pernas 0.
- **Correção r3 do Farejar (12/11; usuário: "rosto mais à frente, virado ao chão; parece que está cheirando o pelo"):**
  - **Problema medido:** o pescoço 60/10 com a frente a 18° virava o osso da cabeça para trás: focinho a 117° da horizontal, nariz 0,81 atrás da frente do peito, ou seja, dentro da juba.
  - **Correção:** pescoço 55/−5, cabeça −30, frente −1,1/18°.
    - Focinho a 72° para baixo, nariz 1,10 à frente do peito e a 1,51 do chão.
    - IK 0,0002; cabeça × pernas 0; deslize 0,005.
  - **Limite:** com a frente a 21° o nariz descia a 1,41, mas as dianteiras esticavam demais (IK 0,13), então não usei.
- **Lote 3 APROVADO (12/11, "Aprovado, siga").**
- **Lote 4 — vocal e social (12/11, aguardando avaliação):**
  - **Onde está:** `comportamento/clipes_vida_l4.py`, carregado com `LOBO_VIDA=4` (não precisa da marcha). Blend `rig18/Lobo_Ancestral_Anim_Vida_L4.blend` (patas retas), JSON em `comportamento/clipes_l4/`, vídeos em `videos_v31/vida_lote4/`.
  - **Clipes da base intactos:** os aprovados "Uivo" e "Rosnar" não foram mexidos; os 6 clipes abaixo são novos.
  - **UivoSentado (7,0 s):** começa e termina no Sentado, com a cauda apoiada.
    - Orelhas atentas, depois inspira (o peito enche).
    - Focinho a 61° acima da horizontal, chegando a 65° quando a nota sobe.
    - Boca em "O" (mandíbula 11, não escancarada), vibrato e olhos semicerrados.
    - A nota cai no fim e a cabeça desce um pouco.
  - **UivoEmPe (6,4 s):** igual ao sentado, mas em pé, com o peso um pouco atrás e a cauda pendente. O corpo não sobe na inspiração, porque isso esticava as patas (IK 0,10).
  - **LatidoAviso (2,4 s):** postura alta de alarme: orelhas à frente, nuca levemente eriçada, cauda na horizontal. Dois latidos curtos ("uf"), cada um com tranco do peito, cabeça à frente e boca abrindo e fechando rápido.
  - **Ganido (3,6 s):**
    - Corpo encolhido, orelhas para trás e para os lados, cabeça baixa e inclinada (troca de lado).
    - Dois ganidos com a boca quase fechada, tremendo.
    - Cauda baixa abanando curto; ergue a pata dianteira esquerda.
  - **RosnadoAmeaca (3,4 s, ofensivo):**
    - Cabeça na linha do dorso, olhar fixo, orelhas eretas à frente.
    - Nuca, dorso e juba eriçados (medido: nuca/dorso eriçam com X+, a juba lateral com X−).
    - Cauda alta e rígida com a ponta tremendo, peso à frente, boca entreaberta com vibração no peito.
    - Ameaça mais forte em 1,7–2,3 s.
  - **Saudacao (3,6 s, social):** corpo baixo, orelhas coladas, cauda baixa abanando largo com o quadril rebolando, e o focinho sobe "lambendo" o ar duas vezes.
  - **Cauda conforme o estado:** relaxada (uivo), horizontal (alarme), baixa curta (ganido), alta e rígida (ameaça), baixa larga (saudação).
  - **Medido:**
    - IK 0 em todos, exceto UivoEmPe (0,009); cabeça × pernas 0; deslize 0.
    - Malha mínima fora das patas ≥ 0,11. No UivoSentado é −0,179, igual ao Sentado aprovado (pelo comprimido no assento).
  - **Limite do rig:** não há osso de lábio, então o rosnado não franze o lábio nem mostra só as presas. Isso exigiria um osso ou forma nova na boca, o que é uma mudança de rig e precisa de aprovação.
- **Lote 4 APROVADO (12/11, "Aprovado, siga").**
- **Lote 5 — revisão dos clipes existentes (12/11, APROVADO pelo usuário em 12/11):**
  - **Onde está:** `comportamento/clipes_vida_l5.py`, carregado com `LOBO_VIDA=5`. Substitui, só neste lote, os clipes de mesmo nome. A base aprovada v31 (`rig18/Lobo_Ancestral_Anim_v31.blend`, `clipes30/`) fica intacta. Blend `rig18/Lobo_Ancestral_Anim_Vida_L5.blend` (patas retas), JSON em `comportamento/clipes_l5/`, vídeos em `videos_v31/vida_lote5/` (e `antes/` com Uivo/Adormecer/Despertar da v31).
  - **Auditoria dos 24 clipes da base:** cabeça a < 0,30 do eixo do antebraço/pata e erro de IK.
    - Defeitos: Adormecer com 225 pontos da cabeça dentro do antebraço direito (1,3–2,0 s); Despertar com 264 (0,1–0,5 s); Uivo com IK 0,074 (o corpo subia 0,10 com as patas plantadas).
    - Descanso tem 12–17: a cabeça encosta na pata, como na foto aprovada; mantido.
    - Demais: 0.
  - **Adormecer/Despertar:** medido quadro a quadro, a cabeça passa pelo antebraço direito e a pata esquerda recolhe por baixo do queixo.
    - Correção: o pescoço gira para a esquerda durante a transição (Adormecer 18° com a cabeça um pouco mais alta e a pata esquerda 0,8 por fora; Despertar 16°) e volta a zero, então a pose de dormir aprovada não muda.
    - Erguer a cabeça sozinha piorava (testado).
    - Resultado: 225 → 11 e 264 → 12, igual ao contato da pose de dormir.
  - **Uivo (4 s, mesmos marcadores 0,78/3,2):** focinho a 61° (+4° na nota), boca em "O" (11) com vibrato, olhos semicerrados, inspiração no peito, corpo sem subir. IK 0,074 → 0,009.
  - **Repouso (laço 4 → 8 s, sobre o aprovado):** troca de peso E/D, cabeça olha devagar, orelhas giram sozinhas (E 1,3 s, D 4,6 s, as duas à frente 6,2 s), piscadas (2,2 e 5,8 s), fareja o ar (3,2–3,8 s).
  - **Observar (4,5 s, mesmos marcadores):** as orelhas giram 0,15 s antes da cabeça, pisca no início de cada giro, o peso vai para o lado do olhar, fareja em cada lado.
  - **Sentado (laço 4 → 8 s):** olha devagar para os lados, orelhas sozinhas, três piscadas, a ponta da cauda mexe uma vez.
  - **Medido:** IK ≤ 0,009, deslize 0, malha igual à base (Sentado −0,179, Adormecer −0,407 = corpo deitado); os laços fecham sem salto (diferença 0,00).
  - **Não mexidos (sem defeito medido):** marcha, Partida/Freada, viradas, Sentar/Levantar, Deitar/Deitado/Descanso/LevantarDeitado, Salto, Rosnar, Mordida, Garra, Impacto.
- **Observação do lote 1:** para beber/comer/farejar o lobo dobra bastante as dianteiras (a cabeça fica perto das patas); o pescoço do modelo é curto para alcançar o chão só estendendo.
- **Vídeos de todas as animações atuais (patas retas v31):** `videos_v31/base/` (24), `videos_v31/habilidades/` (3), `videos_v31/montaria/` (4), normal e lento, 3 vistas.

## 6am. Import no Studio + kit Natureza em protótipo (15/11/2026; place isolado "Testes-loboancestral", placeId 73543092389791; aguardando avaliação) → `studio/`, `export31_studio/`
- **Place:** confirmado pelo usuário em 15/11 (arquivo `Loboancestral-testes.rbxl`, publicado por ele durante a sessão). A cópia herdou o place dos dragões (4,58 M instâncias): o primeiro Play travou o Studio. Com o consentimento do usuário a cópia foi **limpa** (dragões, scripts e backups apagados em lotes; ~2,6 mil instâncias) e salva. Backup completo: `Documents\RPG_Roblox\BACKUPS\Loboancestral-testes_BACKUP_antes-lobo_2026-11-15.rbxl`. RPG principal, Dragon Ranch e outros places não foram tocados.
- **Preparação no Blender (testado no Blender):**
  - `Hab_Investida` regenerada sobre a Corrida v30 (`habilidades/clipes_kit_v30.py`, `LOBO_KIT=1 LOBO_MARCHA30=1` → `habilidades/clipes_kit30/`, `rig18/Lobo_Ancestral_Anim_Kit_v30.blend`): mesmas fases e marcadores; IK 0,0003, deslize 0,0, malha ≥ 0,024; Corrida idêntica à `clipes30` (0,0). Vídeos `videos_v31/habilidades_v30/`. A v28 (`clipes_kit28/`) foi preservada.
  - Montar/Desmontar E/D regenerados no rig de 60 ossos (`montaria/clipes_m2_v31/`): idênticos aos aprovados nos 58 ossos comuns (0,0).
  - **GLB de importação** `export31_studio/Lobo_Ancestral_Studio.glb` (`studio/exportar_studio.py`): lobo v31 + sela v28 no MESMO esqueleto, sem ações, + 1 triângulo degenerado com peso no `Raiz`. Motivo medido: no `export31` o Raiz não tinha peso e a sela GLB tinha 48 ossos sem peso — o Import 3D descarta ossos assim. Reimportado: 60 ossos, todos com peso.
  - **Pacote dos clipes** `studio/LoboAncestral.rbxm` (`studio/empacotar_lobo.py` + `rojo build`): 51 clipes (24 da base com os 6 do lote 5 substituídos por nome, L1–L4, 2 do kit v28, Investida v30, 4 de montaria) + `AdaptadorLobo` (`studio/AdaptadorLobo.luau`). Inventário com fonte, lote, quadros, duração, marcadores e md5 em `studio/inventario.json`.
- **Studio (importado e testado no Studio, Play/PC):**
  - O usuário fez o Import 3D e o Insert from File. Modelo em `Workspace.Teste_LoboAncestral.Lobo_Ancestral` (RootPart ancorado, malhas sem colisão, sela visível só montado). Dados em `ReplicatedStorage.LoboAncestral`.
  - **Convenção dos ossos medida:** quadros do Andar e da Mordida aplicados no Studio × posições do Blender = erro 0,002 stud na convenção nova (antiga 2,0). Fixada no adaptador. Escala 1:1, frente = −Z.
  - Animações só em Play, `AnimationClipProvider:RegisterAnimationClip` (nada publicado; `studio/LoboAnimacao.luau`). 51/51 tocam sem erro; **todos os marcadores disparam**.
  - Passada com o modelo movido na velocidade do clipe (deslize mediano das patas apoiadas / velocidade): Andar 0,12/3,02, Trote 0,50/7,67, Corrida 0,48/21,4, Espreita 0,05/0,86, FarejarAndando 0,06/1,61, Partida 0,58 e Freada 0,38 com curva suave, Investida 1,6 com a curva do clipe. Sem salto de cabeça nas emendas (só o bote intencional da Investida).
  - Capturas: escala, textura, marcas, olhos, patas retas de frente, Uivo e sela encaixada. Folha `studio/review/comparacao_studio_blender_ref.png`.
- **Kit Natureza (protótipo, testado no Studio pelo servidor e pelo remoto do cliente):** `studio/kit/ConfigKitLobo.luau` (números [PROPOSTA]), `LoboKit_Servidor.luau` (ServerScriptService.LoboAncestral_Kit), `LoboKit_Cliente.luau` (StarterPlayerScripts: teclas Z/X/C/V/B, HUD mínima, folhas/vento discretos, pegadas só para o dono).
  - Instinto de Caça: pegadas só de inimigos vistos (linha de visão) a ≤ 60, sempre ≥ 1 s atrasadas; alvo atrás da parede = 0 pegadas; pista de ninho = só direção, erro medido 23° (limite 30°).
  - Caçador Noturno: estado único no servidor (ClockTime ≥ 18,5 ou < 5,5, histerese 0,1 h — testado 18h27/18h21/18h33/18h42/5h33/6h); noite: vel ×1,12, esquiva 15%, mordida 11,2 e garra 9,0 (dia 10/8).
  - Salto Predatório: recusa outro jogador, alvo inválido, fora de alcance (60), sem linha de visão (parede), ocupado e recarga; válido aterrissa diante do alvo e golpeia no marcador (0,87 s, 14 = 1,4×); arco bloqueado → para antes e cai sem dano; alvo que sai do raio → erra. Sem teleporte nem atravessar.
  - Uivo Ancestral: bônus só no BuffInicio, 6 s, só o próprio lobo; noite + uivo respeita o teto (vel +25%, esquiva 35%).
  - Investida: avança 12,4 studs (curva do clipe, sem patinar), para na parede e no primeiro alvo, 1 acerto por uso (2 alvos em fila: só o 1º). Ajuste feito no teste: alcance da mordida 4 → 1,5.
  - Esquiva medida em 2.000 golpes: 5,8% (esperado 5%) e 36% à noite com uivo (35%). Morte e remoção zeram bônus, cancelam tarefas e recusam pedidos. Spam de 30 pedidos pelo remoto real: 1 aceito; habilidades simultâneas recusadas.
  - Custo: 9 lobos animando = servidor 60 Heartbeat/s (1 lobo: 60). FPS do cliente não medido de forma válida (o Studio fora de foco fica preso em 15).
- **Pendências e riscos:** montaria funcional do lobo não existe no place (teste montado PENDENTE); sons do lobo inexistentes (pendente); celular e multiplayer NÃO testados; vídeos normais/lentos do Studio não gravados (os do Blender existem); cor no Studio mais fria que no Blender (iluminação herdada) — CORRIGIDA em 15/11 (ver abaixo); o salto/investida usam chão plano (sem raycast de terreno); o lobo segue o dono a pé com Andar/Corrida (sem Trote nem Partida/Freada nas trocas); a Investida avança 12,4 studs (não os 30 da proposta antiga, que patinariam com este clipe); gancho de teste `ServerStorage.LoboKitTeste` só em Studio.

- **Cor (15/11, a pedido do usuário):** a textura importada estava certa; o tom frio vinha da iluminação herdada dos dragões (céu azul refletido com EnvironmentDiffuseScale 1,0, brilho 3, ambiente cinza). Só neste place: Brightness 3 → 2,2; EnvironmentDiffuseScale 1,0 → 0,35; EnvironmentSpecularScale 1,0 → 0,5; Ambient 0,32/0,30/0,25; OutdoorAmbient 0,52/0,49/0,41; ColorShift_Top 1,0/0,92/0,78; Atmosphere cor 0,78/0,76/0,66 e decay 0,45/0,47/0,38; Bloom 1,0 → 0,6; ColorCorrection `Floresta_CorLobo` (saturação +0,05, contraste +0,05, tom 1/0,98/0,94). Valores antigos em `ServerStorage.Backup_Iluminacao_Lobo_2026-11-15`. Resultado: marrom quente, peito creme e marca verde como no Blender (`studio/review/cor_antes_depois.png`). É iluminação de teste, não a iluminação oficial do bioma.
- **Vídeo dos 51 clipes no Studio (15/11, aguardando aprovação):** `studio/review/Lobo_Studio_51clipes.mp4` (1280×720, 30 qps, 3 min 16 s, sem som). Gravado em Edit, sem Play: uma cópia temporária do lobo (`_VideoLobo_TEMP`, removida depois, place NÃO salvo) é posada quadro a quadro pelo `AdaptadorLobo.aplicarQuadro`, a mesma conversão dos KFS. Captura por PrintWindow com código do passo na tela: 5.879 passos, 24 perdidos (0,4%, repetidos do vizinho). Ordem: Locomoção (11), Vida (26), Combate (7), Kit (3), Montaria (4), com o nome na legenda. Avanço do corpo pela velocidade do próprio clipe (Andar 3,02; Trote 7,67; Corrida 21,43; Espreita 0,86; FarejarAndando 1,61; Partida/Freada pela rampa; Investida pela curva do kit30). Salto Predatório com arco de demonstração de 16 studs [PROPOSTA]. Montar/Desmontar com a sela visível, mas sem cavaleiro. Iluminação de teste da floresta.

## 6an. Virar andando + patas no giro + pelo do rosnado (16/11/2026; APROVADO pelo usuário 16/11 pelo vídeo de revisão; ida ao Studio em §6ao) → `marcha/curvas_v32.py`, `marcha/review_curvas32/`

Pedido do usuário depois do vídeo do Studio: "ao virar deve ser mais natural, em vez de parar para virar, poder virar andando, e suas patas ficam estranhas ao virar [...] E ao rugir, seu pelo se divide".

- **AndarCurvaE / AndarCurvaD (novos):**
  - É o Andar v30 andando em curva. O jogo gira o modelo a 30°/s em volta do ponto sob o meio do corpo e avança 3,02 studs/s, o que dá um raio de cerca de 5,8 studs. O giro é `LOBO_CURVA_GIRO`, um parâmetro [PROPOSTA].
  - A pata apoiada fica parada no mundo, em posição e em direção. A pata no ar vai da saída ao pouso e já pousa virada para dentro da curva.
  - Na curva, a coluna dobra para dentro, a cabeça olha a curva, o corpo inclina 1,5° e a cauda faz contrapeso.
  - Gerado com `LOBO_MARCHA30=1 LOBO_CURVAS=1`, mais as patas retas (27,23/9,35).
  - Saídas: `rig18/Lobo_Ancestral_Anim_Curvas_v32.blend` e JSON em `marcha/clipes_curvas32/`. O Andar regenerado é idêntico ao do clipes30 (diferença 0).
- **VirarE / VirarD r2:** na r1, as patas mudavam de posição no círculo mas continuavam apontando para a frente antiga, e terminavam a 89° do corpo (medido). Na r2, cada pata gira junto com o próprio passo; no fim ficam a 0,6–1,8° do corpo.
- **Dedos:** `aplicar()` não passava o giro da pata (`yaw_pe`) para os ossos dos dedos. Agora passa, mas só quando o clipe marca `yaw_dedos`, então os clipes aprovados não mudam.
- **QA no mundo** (`marcha/render_curvas.py`): pata apoiada com deslize de 0,000 studs/s e giro de 0,0° nas 4 curvas e viradas, com IK 0.
  - A mesma conta acusa 3,02 studs/s no Andar sem o avanço do corpo, o que prova que ela detecta deslize.
  - Distância mínima entre patas na curva: 0,67, contra 1,71 na reta.
- **Pelo do rosnado (RosnadoAmeaca e LatidoAviso r2):**
  - **Causa medida (renders de perto):** os ossos PeloNuca e PeloDorso, girados para "eriçar", levantam a placa de pelo do dorso como uma aba escura descolada da juba. Isso acontece já com a nuca a 5–10°. Com 0°, a juba fica inteira.
  - **Correção:** `LOBO_ROS_PELO` passou de 22 para 0 e `LOBO_LAT_PELO` de 8 para 0. Só esses ossos de pelo mudaram; o resto do clipe é idêntico ao aprovado de 12/11.
  - Saídas: `rig18/Lobo_Ancestral_Anim_Vida_L4_r2.blend` e `comportamento/clipes_l4_r2/`. A comparação antes/depois está em `comportamento/review_pelo_r2/`.
- **Vídeo de revisão:** `marcha/review_curvas32/Lobo_Curvas_e_Pelo_r2.mp4` (32 s).
- **Pendente:**
  - aprovação do usuário;
  - empacotar os 6 clipes no Studio e girar o modelo no jogo durante a curva (combinação reta + curva, como no urso);
  - Trote e Corrida em curva.

## 6ao. Curvas v32 + VirarE/D r2 + pelo r2 no Studio (16/11/2026; Testes-loboancestral; vídeo APROVADO pelo usuário 16/11) → `studio/`, `studio/kit/LoboKit_Servidor.luau`
- **Aprovação:** o usuário aprovou a §6an em 16/11 ("Aprovado").
- **Pacote:** `studio/empacotar_lobo.py` agora tem 53 clipes:
  - novos: AndarCurvaE/D (`marcha/clipes_curvas32`);
  - substituídos pelo nome: VirarE/D (curvas v32, r2) e RosnadoAmeaca/LatidoAviso (`comportamento/clipes_l4_r2`).
  - O `rojo build` gerou um novo `studio/LoboAncestral.rbxm`. Só esses 6 `dados/*.txt` mudaram.
- **Studio (testado no Studio):**
  - Os 6 StringValues foram gravados em `ReplicatedStorage.LoboAncestral.Dados` e conferidos byte a byte (tamanho + checksum) contra os arquivos. Os 4 antigos ficaram em `ServerStorage.Backup_Dados_Lobo_2026-11-16`.
  - O adaptador lê os 6 com as fontes certas (rotação 36/−36/90/−90; marcadores GiroCompleto e Rosnado/Latido).
- **Jogo (`LoboKit_Servidor`, bloco "seguir o dono"; patch por âncora, compilação checada; original em `ServerStorage.Backup_LoboKit_Servidor_2026-11-16`):**
  - Andando, o lobo anda só para a frente e vira em volta de O = 2,196 studs à frente do pivô (o mesmo centro do Blender).
  - Andar e AndarCurvaE/D tocam juntos e em fase, com pesos 1−|pc| e |pc|; o giro aplicado é pc × 30°/s × ritmo.
  - Parâmetros [PROPOSTA]: ganho 1,6 e pc limitado a 3/s.
  - Dono a mais de 120° com o lobo parado: VirarE/D r2, e no marcador GiroCompleto o modelo gira 90° em volta de O.
  - A Corrida continua com o giro antigo (não há clipe de curva de corrida).
- **Teste em Play (cliente, 14 qps, Studio fora de foco):** deslize mediano da pata apoiada com o lobo em movimento:
  - reta: 0,04 studs/s;
  - curva E: 0,04 (giro total 125°);
  - curva D: 0,05 (giro total −125°);
  - dono atrás: VirarE seguido de curva, 0,08.
  - O peso do clipe de curva chegou a 1,0. Sem erros no console.
- **Vídeo:** `studio/review/Lobo_Studio_Curvas_e_Pelo_r2.mp4` (35 s, 1.054 passos, 76 perdidos e repetidos do vizinho).
  - Gravado em Edit pelo AdaptadorLobo, com uma cópia temporária removida depois.
  - Conteúdo: curvas E/D de cima e de perto, VirarE/D r2 e close do Rosnado/Latido.
  - A mistura reta+curva só foi medida em Play; não aparece no vídeo.
- **Place salvo na versão 17.**
- **Pendente:** aprovação do vídeo; curvas de Trote/Corrida; celular e multiplayer não testados.

## 6ap. Kit do Lobo Ancestral alinhado à v6.2 de REFERENCIAS_PODERES_E_EFEITOS (16/11/2026; Testes-loboancestral; place salvo v19; aguardando avaliação)
- **Fonte:** `Documents\RPG_Roblox\REFERENCIAS_PODERES_E_EFEITOS.md` v6.2 (19:43, com §0d escala do mundo), §2 Lobo Ancestral. As cópias da raiz do repositório ainda são a v5.2.
  - O §2 é igual nas duas versões.
  - A §0d dá ao lobo: ombro de 5,5–7, corrida de 21,4 [EXISTE] e alcance básico ≥ ombro (Mordida 7 / Garra 6 atendem).
- **Mudanças (todas [PROPOSTA]):** em `studio/kit/ConfigKitLobo.luau`, `LoboKit_Servidor.luau` e `LoboKit_Cliente.luau`; os originais estão em `ServerStorage.Backup_KitLobo_v6_2026-11-16`.
  - Elementos: Natureza e Ar.
  - Teto de bônus de velocidade 0,35 (noite + Uivo = 32%). Esquiva total limitada a 35% (base 5% + bônus até 30%).
  - **Uivo:** +20% de velocidade, +25% de esquiva, 8 s, recarga 20, energia 20.
  - **Salto Predatório:** alcance 8–50. Funciona sem alvo, indo ao ponto do mouse: o servidor limita a distância, não causa dano e custa 12 de energia.
    - Planeio de 0,6 s no ápice: o clipe congela no ápice.
    - Encadeável: em até 2 s após pousar, o 2º salto não tem recarga e custa metade da energia, uma vez por cadeia.
    - Dano de 1,2× com alvo.
  - **Instinto de Caça:**
    - raio 80;
    - marca da presa por 8 s (o alvo do Salto ou quem o lobo acerta), com +10% de dano só nela;
    - contorno verde e seta, visíveis só para o dono;
    - pegadas luminosas que somem em 8 s.
  - **Visual:** sem folhas ou partículas soltas. Fora do corpo, só faixas de vento em espiral: 8 no Uivo (fade no último 1,5 s), 4 no Salto e na Investida, e uma rajada na pista de ninho.
  - O arquivo local do cliente tinha a string do HUD quebrada em várias linhas e não compilaria; foi corrigido. O Studio usava a versão do instalador, que estava correta.
- **Testado em Play (servidor pelo gancho de teste + cliente; sem erros no console):**
  - **Uivo:**
    - durante o efeito: velocidade 1,20× e esquiva 0,30; repetir durante a animação é recusado;
    - depois de 8,8 s: 1,00× e 0,05;
    - noite + Uivo: 1,32×, esquiva 0,35 (teto) e dano 1,12×.
  - **Salto sem alvo:**
    - ponto a 80 studs: pousou a 50, custo 12, voo de 1,05 s;
    - encadeado: custo 6, sem recarga;
    - 3º salto e salto após a janela: recusados ("recarga");
    - recusados também: texto, nil, outro jogador, alvo a 70/80 (fora de alcance), alvo atrás da parede e alvo atrás de outro (sem linha de visão).
  - **Salto com alvo e marca da presa:**
    - presa marcada na decolagem; dano de 13,2 (10 × 1,2 × 1,10), custo 20;
    - mordida na presa marcada: 11,0;
    - após 8 s sem acerto, a marca some e a mordida volta a 10,0.
  - **Cliente:** 8 faixas de vento no Uivo e 4 no Salto, 0 emissores de partículas, contorno e seta na presa, HUD com o bônus. Captura em `studio/review/kit_v62_uivo_vento.jpg`.
- **Pendente:**
  - [PENDENTE] Linhas verde-musgo contínuas, runas e olhos do Uivo (§5.2): precisam da "capa de efeito".
  - [PENDENTE] Revelar inimigos escondidos na vegetação: não há sistema de esconderijo.
  - [PENDENTE] Mira pela câmera no celular e alvo travado: hoje é só o mouse.
  - Sons do lobo inexistentes.
  - Idades (§0c) não aplicadas: decisão conjunta de todas as criaturas.
  - Celular e multiplayer não testados.

## 6aq. Brilho do Uivo no corpo (linhas, runas e olhos), §5.1/§5.2 da v6.2 (16/11/2026; Testes-loboancestral; aguardando avaliação) → `habilidades/efeito_uivo/`
- **Documentos:** sem versão nova; a v6.2 (`Documents\RPG_Roblox`, 19:43) continua a última.
- **Como foi feito:** máscara emissiva na própria SurfaceAppearance do lobo; o efeito fica no pelo e acompanha a pele animada, sem malha nova.
  - `gerar_mascara_uivo.py` rasteriza o UV da malha LOW (1024², UV espelhado e reaproveitado).
  - Linhas: 5 em volta do tronco/pescoço/cauda e 2 descendo por cada pata (metade da força); espessura de 0,9% da altura; mais fortes nas costas e nos ombros.
  - Rosto: zerado em qualquer texel usado pela frente da cabeça.
  - Runas (haste + ramos + anel): ombro, flanco e coxa.
  - Olhos: marcados por triângulo.
  - Conferência no Blender: `review/r1–r5`.
- **Assets enviados à conta do usuário (com autorização):** listados em `habilidades/efeito_uivo/ASSETS.md`.
- **Limites medidos no Studio:**
  1. EditableImage no jogo exige "Allow Mesh / Image APIs" (segurança da experiência; não alterado).
  2. Uma EditableImage de 1024² fez a SurfaceAppearance parar de renderizar no Edit (restaurada na hora).
  3. Um LocalScript **não pode** trocar EmissiveMaskContent, só EmissiveStrength/Tint.
  - **Solução adotada:** máscara do pico fixa no lobo (salva no place), tinta verde-musgo e força 0 fora do Uivo. O cliente anima só a força: entrada de 0,3 s, respiração de 2,2 s, reforço no pico e saída no último 1,5 s.
- **Testado em Play:**
  - força medida a cada 0,9 s: 0 → 2,5 / 2,2 / 1,8 / 2,1 / 1,5 / 2,2 / 1,7 / 1,7 / 0,5 → 0 (volta a 0 no fim);
  - captura `studio/review/kit_v62_uivo_brilho.jpg`: linhas na juba e nas patas, runa da coxa acesa, vento circulando; fora do Uivo o lobo fica normal.
- **Place salvo.** Backups em `ServerStorage.Backup_KitLobo_v6_2026-11-16` (SA_Emissivo_antes, LoboKit_Cliente_antes_brilho).
- **Pendente:**
  - [PENDENTE] pulso de luz percorrendo o corpo (exigiria trocar a máscara em tempo real: só com EditableImage liberada ou outra técnica);
  - runas "apagadas" fora do pico: com a máscara fixa, acendem junto com as linhas;
  - contorno verde nos ombros e no pescoço;
  - sulco escuro ao lado das linhas;
  - tom por padrão de pelo;
  - celular não testado.

## 6ar. Brilho r2 + kit completo do Lobo Ancestral pelo documento de poderes (16/11/2026; Testes-loboancestral; aguardando avaliação)
- **Pedido do usuário:** "adicione linhas verdes, e quero que seus olhos brilhem verdes. As linhas devem estar no corpo"; depois, "faça todos os poderes do lobo ancestral, seguindo o documento de poderes". O §2 da v5.2 (raiz) é igual ao da v6.2.
- **Brilho r2:**
  - Linhas: 9 em volta do tronco, pescoço e cauda, e 4 em cada pata (força 0,7); espessura de 1,3% da altura (teto do §5.1).
  - Olhos com raio maior; tinta verde mais saturada (60, 210, 70), porque a íris original é amarela e o verde-musgo deixava os olhos amarelados.
  - Força 4 no cliente; máscara r2 `rbxassetid://134314902144047`.
  - **Play:** força 0 → 5,3 (pico) / 3,8 / 3,2 / 3,8 / 2,8 / 4,0 / 3,0 / 3,1 / 0,9 → 0. Captura `studio/review/kit_v62_uivo_brilho_r2.jpg`: linhas verdes no corpo, juba, patas e cauda, e olhos verdes durante o Uivo; lobo normal antes e depois.
- **Instinto de Caça, "revela inimigos escondidos em vegetação":**
  - Vegetação = parte com atributo `Vegetacao`. Ela não bloqueia a visão do Instinto; paredes e rochas continuam bloqueando.
  - Revelado = inimigo dentro da vegetação (raio de 1 stud) ou com atributo `Escondido`, a até 80 studs e visível por esse critério.
  - Só o dono vê: contorno verde AlwaysOnTop, renovado a cada 1 s.
  - **Testado em Play com arbustos temporários (removidos):**
    - sem arbusto: 0 revelados;
    - arbusto no Alvo_Perto: 1 (só ele tem contorno no cliente);
    - arbusto na frente do Alvo_Frente: ele continua não revelado, porque não está dentro do arbusto;
    - `Escondido` atrás da parede: não revelado, porque a parede bloqueia.
- **Mira (§1):** alvo travado → mouse → câmera no Salto e na Investida.
  - T trava o alvo válido mais próximo num cone de 60° da câmera, até 40 studs (contorno branco); T de novo destrava.
  - Sem mouse (celular/controle): ponto a 30 studs na direção da câmera.
  - O servidor revalida tudo.
  - **A tecla não foi testada** (sem entrada simulada); só a compilação e o caminho do servidor.
- **Kit completo do §2:** Salto, Uivo, Investida, Instinto e Caçador Noturno, todos implementados ([PROPOSTA], números do documento).
- **Pendente:**
  - [PENDENTE] pulso de luz percorrendo o corpo; o script do jogador não pode trocar a máscara;
  - contorno verde nos ombros e no pescoço; pegadas "com folhas";
  - sons;
  - idades (§0c);
  - celular e multiplayer;
  - testar a tecla T à mão.
- **Place salvo.** O original do servidor está em `ServerStorage.Backup_KitLobo_v6_2026-11-16.LoboKit_Servidor_antes_instinto`.

## 6as. Vídeo do kit v6.2 em Play + correção do Revelar (17/11/2026; Testes-loboancestral; place salvo v24; vídeo aguardando avaliação) → `studio/review/Lobo_Studio_Kit_v62.mp4`
- **Vídeo (33 s, tempo real, capturado por PrintWindow a ~18 qps e reamostrado a 30 qps no Blender):** poderes disparados pelo gancho `ServerStorage.LoboKitTeste` (mesmo caminho do remoto), câmera e rótulos só no Play.
  1. Uivo Ancestral (linhas e olhos verdes + vento); 2. Salto com alvo (Alvo_Frente, 22 studs, 13,2 de dano com marca); 3. Salto sem alvo 35 studs (custo 12) + encadeado 40 studs (custo 6); 4. Investida (parou no primeiro alvo, 12,0); 5. Instinto revelando inimigo dentro de arbusto temporário (removido).
- **Bug corrigido no cliente (r2 do Revelar):** o contorno durava 1,3 s e a renovação do servidor (a cada 1 s) era ignorada enquanto ele existia → piscava 1,3 s ligado / 0,7 s desligado. Agora renova o prazo (atributo `Ate`). Studio = local (14950 bytes, hash 671611028); backup do anterior em `ServerStorage.Backup_KitLobo_v6_2026-11-16.LoboKit_Cliente_antes_revelar_r2`.
- **Detalhe de tempo:** o 2º salto só é aceito ~1,95 s após o 1º (estado volta a Livre em golpe + planeio + 0,49 s); antes disso a resposta é "ocupado".
- **Pendente:** tecla T à mão, Caçador Noturno não aparece no vídeo, sons, celular e multiplayer.

## 6at. Efeitos r3 + percepção da IA + guardião de teste + bateria do Salto (17/11/2026; Testes-loboancestral 73543092389791; place salvo v29; aguardando avaliação) → `studio/kit/`, `studio/review/`
- **Fontes lidas:** CLAUDE.md, DOCS/ORGANIZACAO-CHATS.md, esta ficha (§6am, §6ap–6as), `studio/kit/`, `Documents/RPG_Roblox/REFERENCIAS_PODERES_E_EFEITOS.md` v6.2 (§2, §5.1, §5.2, §5.6, §5.10) e `REFERENCIAS/floresta-ancestral/lobo-ancestral/lobo-ancestral-referencia.png`.
- **Conflitos registrados, nada mudado:**
  - A v6.2 classifica o lobo como Natureza+Ar; a atualização oficial de 30/10 pede elemento único. `ConfigKitLobo.Elementos` continua {"Natureza", "Ar"} até decisão do usuário.
  - A §5.6 pede pegadas "com folhas"; o pedido de 17/11 proíbe folhas e partículas soltas. Valeu o pedido mais novo: pegadas sem folhas.
  - A referência mostra olhos âmbar; o usuário pediu olhos verdes em 16/11. Ficaram verdes.
- **M0 (só leitura):**
  - PlaceId e instância conferidos; placeVersion do Edit reporta 3, mas o save anterior foi v24.
  - Scripts instalados = locais, com duas linhas triviais diferentes no servidor.
  - Backups preservados.
  - Sons: 0 instâncias Sound no place → **sons pendentes**.
  - Em Play, um lobo sem dono e a regra antiga do laço (`if L.dono`) percebiam **0** alvos; com a regra nova, **3**. Teste A/B pela flag `percepcaoSemDono`.
- **Lacunas do v6.2 (ANTES):**
  - Uivo: sem preparação (o visual só começava no bônus, 0,6 s depois do clipe); pico por tempo fixo; faixas de vento de 0,12 stud, quase invisíveis.
  - Salto e Investida: só 4 faixas em órbita, sem brilho no corpo, sem sinal de pouso, contato ou obstáculo; o encadeado era igual ao normal.
  - Instinto: pegadas soltas sem direção; o contorno de revelado era AlwaysOnTop, sem checar parede entre a câmera e o alvo.
- **Servidor (`LoboKit_Servidor.luau`, todos [PROPOSTA]):**
  - **Percepção para todo lobo vivo:** raio 80, parede bloqueia e vegetação não. Os indicadores (pegadas, revelado, marca, pista de ninho) continuam só para o dono, por FireClient.
  - **Logs por categoria:** [PERCEPCAO], [IA], [HABILIDADE] e [INDICADOR].
  - **Velocidade de cada alvo:** medida no servidor, ignorando teletransporte de mais de 2 studs por quadro.
  - **Salto:**
    - pouso no chão real, sob as patas de trás (0,5) e da frente (5,3);
    - inclina com o declive até cerca de 26°;
    - recua da borda quando não há apoio firme; desnível máximo 8;
    - antecipa um alvo em movimento em até 10 studs, sem passar de 50;
    - obstáculo no voo faz o lobo cair até o chão (0,12–0,45 s), sem teleporte.
  - **Eventos de fase:** UivoInicio/UivoFim, SaltoPouso, InvestidaFim (alvo/obstáculo/nada).
  - **Guardião de TESTE (`IA_Guardiao` no Config):**
    - sem dono e sem patrulha; age só quando ameaçado: inimigo percebido a ≤ 22, chegando a ≥ 3 studs/s até 45, ou que o atacou;
    - escolhe Uivo → Mordida (≤ 8) → Investida (≤ 17) → Salto (18–50), com energia, recarga e alcance normais;
    - volta a calmo após 5 s sem ameaça e retorna andando ao posto;
    - não integrado ao jogo principal.
  - **Gancho de teste:** `recargas` agora zera a janela do encadeado (antes o salto seguinte saía como encadeado por engano). Comandos novos: flag, clonarIA, clonarSemDono, percebidos, ia, atacar, log, chao.
- **Cliente (`LoboKit_Cliente.luau`, efeitos r3; sem novos assets):**
  - **Mixer de brilho por camadas:** força e tinta da máscara r2, num laço único.
  - **Luz verde curta nos ossos** Pescoco1 e EscapulaE/D, acesa só nos picos (ombros e pescoço; sem halo).
  - **Fora do corpo só vento:** Trails de 0,2–0,3 stud.
  - **Uivo:** inspiração (linhas sobem com o ar, vento se fecha) → nota (pico 6, luz nos ombros, vento expande e acelera) → bônus respirando (cerca de 3,7) → término (último pulso e apaga em 1,5 s, vento sobe).
  - **Salto:** impulso (lampejo + ar puxado nas patas) → voo/planeio (brilho firme + vento rente que fica para trás) → pouso (lampejo + anel de ar no chão). Encadeado = tinta verde-água, duplo lampejo e hélice de vento; dano igual.
  - **Investida:** carga → brilho que acompanha a curva de velocidade + 4 faixas rentes. Contato = lampejo e ar empurrado à frente; obstáculo = linhas falham 2 vezes e ar desviado na parede.
  - **Instinto:**
    - marca com 3 pulsos e seta ▼ maior, balançando, com fade (Occluded, sem AlwaysOnTop);
    - pegadas em pares orientadas pelo movimento, a mais nova mais forte;
    - revelado e marca escondidos se houver parede entre a câmera e o alvo (vegetação não conta).
  - **Orçamento:** nada a mais de 150 studs; metade das faixas no celular (não testado).
- **Testes em Play (PC):**
  - **Salto:** 34 casos em `studio/review/testes_salto_r3.csv`, todos pelo gancho, que chama o mesmo `K.pedido` do remoto.
    - Com alvo parado a 10/25/35/45/50: acerto 13,2, custo 20, voo de 1,05 s, ápice 1,3–8,5.
    - Sem alvo 10–50: pousa no ponto; pedido de 80 limitado a 50; custo 12.
    - Com alvo a 55 ou 70: recusado.
    - Alvo em movimento: lateral 8/s, afastando 6/s e aproximando 6/s acertam (antecipação de 8,7–10); lateral 16/s erra por 14,4 (limite da antecipação).
    - Trajeto cruzando o muro: interrompido e cai. Alvo atrás do muro: recusado (sem linha de visão). Ponto dentro do muro: recua e pousa antes.
    - Plataforma +4: acerta. Rampa: inclina 14°, patas a 0,35 do chão. Borda de 12: recusada sem gastar energia. Queda de 4: ok.
    - Encadeado perto (+10) e longe (+50): custo 6; com alvo: custo 10, mesmo dano. 3º salto e salto fora da janela: recusados por recarga.
    - **Sincronismo:** clipe no pouso com mediana de 0,858 s (marcador 0,86).
  - **Remoto real do cliente** (FireServer, sem tecla física): Salto, Uivo e Investida aceitos; pedido em menos de 0,1 s ignorado; recarga e modelo inválido recusados.
  - **IA (gancho só para posicionar):**
    - percebeu o invasor a 44, saltou antecipando 8,8 e acertou 13,2; depois uivou, saltou de novo após a recarga e mordeu 11,0;
    - invasor parado atrás da parede a 12,7: não percebido, nenhuma reação; ao contornar, percebeu e uivou.
  - **Custo com 6 lobos no Uivo:** cerca de 0,2 ms/quadro de script do cliente; 48 Trails; 18 PointLights só no pico; 0 partículas.
    - FPS não medido de forma válida (Studio fora de foco fica em 15; 3 outros Studios em Play no PC).
- **Evidências (`studio/review/`):**
  - `Lobo_Studio_Kit_r3_antes_depois.mp4`: dia e noite lado a lado, lento 0,5x e as 2 cenas da IA. Captura em tempo real a 11–17,5 qps, então o lento repete quadros.
  - `kit_r3_antes_depois_dia.jpg`, `kit_r3_antes_depois_noite.jpg`, `kit_r3_6lobos_antes_depois.jpg`, `kit_r3_referencia_x_studio.jpg`, `testes_salto_r3.csv`.
- **Pendências e limites:**
  - **Sem teste:** sons (não há arquivos); celular e multiplayer; tecla física T/Z/X/C (não usei o teclado do usuário).
  - **Limites técnicos:**
    - o pulso de luz percorrendo o corpo e o destaque só das runas exigem trocar a máscara (precisaria de novo asset, só com autorização);
    - o giro da IA no lugar desliza as patas (sem clipe de virar parado ligado à IA);
    - a câmera do trecho do Instinto esconde o lobo atrás da parede (antes e depois).
  - **Backups:** `ServerStorage.Backup_KitLobo_efeitos_r3_2026-11-17` (versões instaladas antes do r3).

## 6au. Aura verde com ventania pela referência do usuário (18/11/2026; Testes-loboancestral; place salvo v32; aguardando avaliação) → `studio/review/Lobo_Studio_Kit_aura_r4.mp4`, `studio/review/kit_aura_r4_referencia_x_studio.jpg`
- **Pedido:** "siga a referência, seus pelos continuam da mesma forma, meio esverdeados, mas quero uma aura com ventania desta forma" (3 quadros: uivo, salto, corrida, com rajadas verdes em volta do corpo).
- **Mudança (só `LoboKit_Cliente.luau`; servidor intacto; nenhum asset novo):**
  - **Vento verde (150, 235, 125)**, cada rajada com 2 camadas:
    - halo largo e macio (textura `rbxasset://textures/particles/smoke_main.dds`, do próprio Roblox; 3x mais largo);
    - núcleo claro e fino (205, 255, 185).
  - **Uivo:** além da órbita, rajadas que correm da cabeça até a cauda a cada 0,35 s durante o bônus.
  - **Aura:** Highlight verde **só no contorno** (Occluded, tinta de 5% no máximo), acompanhando a força de cada fase.
    - Na 1ª tentativa a tinta de 20% pintou o lobo inteiro de verde: reprovada por mim antes de entregar.
- **Instalado e conferido por checksum:** cliente 29530 bytes. Backup em `ServerStorage.Backup_KitLobo_efeitos_r3_2026-11-17.LoboKit_Cliente_r3_antes_aura`.
- **Testado em Play (PC, dia):** Uivo, Salto curto/longo/encadeado e Investida, sem erro. Pelo continua como era; contorno verde e rajadas verdes visíveis.
- **Diferença que ainda resta para a referência:** lá as rajadas são mais numerosas, largas e macias e envolvem o corpo também no salto e na corrida; aqui, no salto e na investida, ainda ficam em poucas faixas.
- **Sem teste:** noite, várias cópias e celular. Os números continuam [PROPOSTA].

## 6av. TESTE: giros de vento espontâneos (18/11/2026; Testes-loboancestral; place salvo v33; aguardando avaliação) → `studio/review/Lobo_Studio_Vento_espontaneo_teste.mp4`, `studio/review/vento_r4_x_espontaneo.jpg`
- **Pedido:** "giros do vento mais espontâneos em vez de seguidos, vamos fazer como teste".
- **Mudança (só `LoboKit_Cliente.luau`):** chave `VENTO_ESPONTANEO = true`; `false` volta ao vento do r4.
  - Arcos curtos, cada um com centro ao longo do corpo, raio, inclinação, sentido, volta (140–320°), alongamento, subida, duração (0,55–1,15 s) e intervalo (0,1–0,45 s) sorteados.
  - Aparecem e somem suavemente.
  - **Uivo:** substituem a órbita e as rajadas em sequência; ficam mais densos na nota do uivo e somem no fim do bônus.
  - **Salto normal:** substituem os rastros retos. O encadeado mantém a hélice (sinal próprio).
  - **Investida:** substituem as faixas rentes; acompanham a velocidade.
  - No celular, metade da densidade (não testado).
- **Studio:** instalado e conferido por checksum (31725 bytes). Backup do r4 em `ServerStorage.Backup_KitLobo_efeitos_r3_2026-11-17.LoboKit_Cliente_aura_r4`.
- **Play (PC, dia):** Uivo, Salto curto/longo/encadeado e Investida, sem erro. Os giros saem soltos e irregulares, mas ficam mais esparsos que no r4. Um arco muito inclinado pode aparecer como um traço reto.
- **Sem teste:** noite, várias cópias e celular.
- **r2 (18/11, usuário escolheu "Espontâneo, mais denso"; place salvo v34):**
  - Cerca de 3x mais giros: intervalo de 0,06–0,26 s; densidade Uivo 1,6 (3,0 na nota), Salto 3,2, Investida 3,6.
  - Inclinação reduzida para ±18°/±12°, porque arcos de lado viravam traços retos.
  - **Instalado:** conferido por checksum (31826 bytes). Backup do r1 em `ServerStorage.Backup_KitLobo_efeitos_r3_2026-11-17.LoboKit_Cliente_espontaneo_r1`.
  - **Play (dia):** Uivo e Salto bem mais densos e sem traço reto; Investida (0,74 s) com pouca diferença. Custo: no máximo 23 faixas e luzes ativas, cerca de 0,02 ms por quadro.
  - **Evidências:** `studio/review/Lobo_Studio_Vento_espontaneo_r2.mp4`, `vento_espontaneo_r1_x_r2.jpg`.
  - **Sem teste:** noite, várias cópias e celular.

## 6aw. Auditoria de compatibilidade com o mundo + ensaios controlados (18/11/2026; Testes-loboancestral; nada foi alterado no place; aguardando avaliação) → `DOCS/criaturas/lobo-ancestral-compatibilidade.md`
- **Atualizações:** r5 alcance até a superfície (v35), r6 proteções (v36), r7 ataque andando (v37), **r8 contrato de criatura + duelo Lobo × Lobo (v38; §12 do relatório; Nucleo compartilhado não alterado, proposta pendente)**.
- **Leituras:** auditoria somente leitura das outras criaturas (o que existe de fato), dos sistemas de combate de `src/`, da v6.2 e dos .docx oficiais de 30/10.
- **Conflito registrado sem alterar:** elemento único oficial × Natureza+Ar na v6.2 (o elemento do Lobo está PENDENTE no oficial).
- **Nenhuma criatura real no place:** ensaios em Play com alvos temporários ágil, tank e colossal, criados e removidos só no Play. Scripts do Lobo inalterados (checksum).
- **Principais falhas medidas:**
  - alcance da Mordida/Garra, raio de acerto do Salto e Instinto medidos ao **centro** do alvo: Mordida e Garra 0 no colossal, Garra 0 no tank; Salto pousa dentro do corpo (7 studs no colossal); colossal com a superfície a 70 fica fora do Instinto;
  - kit isolado do `N.ferir`, de PvP e zonas seguras, da Vida@ dos dragões/guardiões e das IAs do jogo.
- **Funcionaram:** Investida nos três portes (para na superfície), parede (Salto recusado, Investida para), Uivo, Caçador Noturno, marca da presa, cancelamentos e a IA guardiã (reage aos três portes; atrás da parede, nenhuma reação).
- **Balanceamento (não é bug):** Lobo cai em 23 golpes do tank e 10 do colossal de ensaio; cerca de 19 min para derrotar um colossal de 6000.
- **Evidências:** `studio/review/Lobo_Compatibilidade_ensaios.mp4`, `compat_ensaios_prancha.jpg`, `compat_lobo_referencia_x_studio.jpg`.
- **Menor próximo passo:** alcance e contato até a superfície, só no kit do Lobo, e repetir a bateria.
- **r5 feito (18/11, place v35):** alcance, pouso do Salto, Instinto e IA medidos até a superfície; detalhes no §8 de `lobo-ancestral-compatibilidade.md`.

## 7. Próximos passos sugeridos (atualizado em 10/11/2026; aguardam aprovação)
- **Estado real:** a base é o rig18/clipes26/export26 (58 ossos, pálpebras), com dormir v26, montaria M1–M4 e GLB da sela aprovados no Blender. A antiga V5 e o modelo Motor6D de 26/10 estão superados.
1. **(15/11) Avaliar o import e o protótipo do kit no Testes-loboancestral (§6am)**: aparência no Studio, números [PROPOSTA], efeitos.
2. **Studio:** montaria funcional do lobo, sons, iluminação de bioma, teste em celular e multiplayer (cada um só com autorização).
3. **Depois:** sons próprios, IA do lobo selvagem e integração no place principal (só combinando com o usuário).

## 6ax. IA estratégica (protótipo, 19/11/2026; Testes-loboancestral v47; aguardando avaliação) → `DOCS/criaturas/lobo-ancestral-ia.md`
- Módulo `studio/kit/LoboIA.luau`: percepção/ameaça → plano (Calmo, Alerta, Investigar, Perseguir, Pressionar, Flanquear, Esquivar, Recuar, Recuperar, Desistir) → locomoção pelos clipes → execução pelas mesmas ações do jogador. Ensaios 1–9 com réplicas (sem criatura real); números [A TESTAR].
- 19/11: duelo mais móvel + esquiva visível (place v55) → seção "Duelo mais móvel + esquiva visível" em `DOCS/criaturas/lobo-ancestral-ia.md`.
- 19/11: refino de ritmo/posicionamento r6 (place v64) → seção "Refino de ritmo e posicionamento" em `DOCS/criaturas/lobo-ancestral-ia.md`.
- 19/11: correção de precisão/posição r7 (place v66) → seção "Correção de precisão e posição: r7" em `DOCS/criaturas/lobo-ancestral-ia.md`.
- 19/11: golpes por porte, queda e decisão de finalizar (place v75) → seção "Golpes por porte, queda e decisão de finalizar" em `DOCS/criaturas/lobo-ancestral-ia.md`; contrato e plano de adoção em `BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/CONTRATO-CONTROLE-PORTE.md`.
- 20/11: hitbox de contato + finalização do Lobo (puxar, morder, estrangular), place v81 → seção "Hitbox de contato e finalização própria do Lobo" em `DOCS/criaturas/lobo-ancestral-ia.md`.
- 20/11: finalização corrigida — mordida no flanco/barriga com clipe próprio `Hab_MordidaFlanco` (place v91) → seção "Finalização corrigida: mordida no flanco" em `DOCS/criaturas/lobo-ancestral-ia.md`.
- 20/11: queda lateral — o derrubado tomba de lado (clipes próprios QuedaLado/CaidoLado/LevantarLado E/D e Hab_MordidaFlancoLado; place v99, aguardando avaliação) → seção "Queda lateral para a finalização" em `DOCS/criaturas/lobo-ancestral-ia.md`.

**Vídeo de teste completo (27/11, Play no v131, entrada pelo remoto real + gancho de direção):**
- Arquivos em `montaria/review_r5_pulo/`: `Montaria_r5_teste_completo_tempo_real.mp4` (~4 min) e `Montaria_r5_teste_completo_camera_lenta.mp4` (0,4x).
- Roteiro, com legenda na tela:
  - subida e descida pelos lados E e D;
  - locomoção: meia-volta parado, passo, passo em curva, trote, corrida, curva de 90° e freada;
  - pulos: parado, no passo, no trote e correndo, cada um com a direção mantida;
  - trote e corrida com a direção solta no ar;
  - pulos seguidos correndo;
  - descer no ar;
  - percurso: rampa, plataforma, borda de 4, tronco de 1,8 e parede de 12;
  - pulo descendo a rampa.
- Log da montaria:
  - os 18 pulos fecharam;
  - sem comando, todos terminaram em t 1,45–1,46;
  - no passo e no trote com comando, saíram em 1,30–1,31;
  - correndo com comando, saíram em 1,08;
  - descer no ar: o `DESMONTAR` veio no mesmo instante do `PULO fim` (48056,73);
  - parede: o pulo terminou com v 0,0;
  - quatro montagens e três descidas, todas pelo lado pedido.
- Observação: segurando Espaço logo após cada pouso, o lobo pula de novo a v 1–6, sem tempo de voltar à corrida. Isso é o comportamento atual (um pulo por vez, sem intervalo mínimo).
- Continua sem teste: outro cliente observando, celular e teclas físicas.

### Montaria r6 — revisão da r5: subida, cavaleiro no pulo, parede e novo pulo (27/11/2026, place salvo v138; APROVADA pelo usuário 27/11)
Pedido: revisar as ocorrências dos vídeos da r5. Decisões do usuário (27/11):
- reação do cavaleiro por fase, no cliente;
- novo pulo só com novo toque depois de recuperar;
- subida refinada no Studio sobre o caminho do Blender;
- 2º cliente: pode rodar curto.

**Medido antes (v131, Play, mesmo roteiro do depois):**
- **Subida:** o caminho do Blender põe o chão ~1,9 abaixo do chão real.
  - O quadril desce a 0,2 do chão ("sentado no chão" ao lado do lobo).
  - Depois sobe 5 studs em ~0,4 s e passa 1,24 da sela.
  - Ainda paira 0,55 acima da sela por ~1 s até a troca para o Sentado.
- **Parede:** o arco seguia com o avanço travado; o lobo subia/descia encostado na face com 0,33 s no ar parado.
- **Pulos seguidos:** o 2º pulo saía 0,1 s depois do fim do 1º, a v 6,8 (passada ainda não recomposta).
- **Cavaleiro:** só a mola das acelerações, com o tronco a 23–27° e pernas e braços fixos.

**Correção:**
- **`LoboMontaria` (servidor):**
  - relógio do pulo acumulado (`p.tc`);
  - batida no ar: perde a subida, cai com gravidade `pulo_gravidade` 73 (a do próprio arco) e o clipe acelera até o contato para tocar junto do chão;
  - antes da decolagem vira um pulinho no lugar (`pulo_parede_escala` 0,35);
  - novo pulo com direção depois do pouso só é aceito com v ≥ 85% da velocidade de antes ou parado (prazo máximo `pulo_recupera_max` 1,5 s);
  - toques no meio são ignorados (não ficam guardados);
  - segurar Espaço não repete, porque o cliente envia "pular" no `InputBegan`.
- **`LoboMontaria_Cliente`:**
  - **reação do cavaleiro no pulo pelo tempo do clipe `Salto`:**
    - tronco inclina no preparo/impulso (até 16°), alivia no voo e comprime no contato (17°);
    - joelhos fecham (até 20°, pernas firmam no flanco);
    - braços vão à frente (até 22°) e abrem no voo (até 12°);
    - a cabeça compensa;
    - o quadril continua preso à sela;
  - **subida:**
    - de pé no chão REAL até o impulso;
    - impulso + perna por cima em ~0,8 s (remapeamento do tempo; o total segue 3 s, igual ao servidor);
    - chega no ponto exato do Sentado;
    - só 45% do que passa da sela;
  - **descida:** começa no ponto exato do Sentado.
- Todos os números são [PROPOSTA].
- Não alterados: clipes, `Hab_SaltoPredatorio`, Investida, dano, recargas e o Ártico.

**Medido depois (mesmo roteiro, mesma entrada, Play):**

| | antes | depois |
|---|---|---|
| Quadril mínimo na subida (acima do chão) | 0,20 | 1,37–1,77 |
| Subida do chão à sela | ~0,4 s | ~0,8 s |
| Quadril acima da sela na subida | 1,24 (+ 0,55 por ~1 s) | 0,49 (assenta em ~0,3 s) |
| Parede: pivô sobe | 2,60 | 1,0–1,6 (corta no toque) |
| Parede: no ar parado | 0,33 s | 0,13 s (a própria queda) |
| 2º pulo seguido | v 6,8, 0,1 s depois | ignorado a v 7–8; aceito a v 18–21 |
| Tronco do cavaleiro no pulo | 1–27° | 4–41° |
| Quadril − sela no pulo | 0,00–0,07 | 0,00–0,08 |
| Marcha no ar | 0,00 | 0,00 |

- Altura (pivô 2,59–2,60; pés 5,0–5,1) e tempos de decolagem e contato iguais.
- A penetração do cavaleiro no lobo na subida (0,61–0,65) é a mesma do Sentado aprovado (M4 mediu −0,27 só na canela).
- **Entrada por teclas** (envio de teclas da integração com o Studio, em Play):
  - E monta pelo prompt;
  - Espaço parado, W + Espaço e Shift + W + Espaço;
  - toques na recuperação são ignorados;
  - Ctrl + W + Espaço;
  - Espaço segurado 4 s dá 1 pulo só;
  - E no ar desce depois do pouso.

**Evidências** (`montaria/review_r6/`):
- `Montaria_r6_antes_depois_tempo_real.mp4`: lado a lado, sincronizado;
- `Montaria_r6_antes_depois_camera_lenta.mp4`: 0,4×; subidas E/D, pulos parado/correndo (lateral e traseira), tronco, parede (lateral e traseira) e rampa descendo;
- `Montaria_r6_teclas_tempo_real.mp4`.
- Câmera próxima, marcas coloridas dos apoios no chão e faixas de 2 em 2 studs.

**NÃO testado:**
- **2º cliente observando:** a integração com o Studio só inicia Play com 1 jogador. A reação e a subida são calculadas igualmente em cada cliente para qualquer cavaleiro, mas isso não foi visto em outro cliente.
- **Celular:** o botão Pular é um toque por pulo.
- **Comparação lado a lado com a referência de imagem do lobo:** o visual do lobo não mudou.
- **Deslize dos pés:** sem medidor válido; ver as marcas no vídeo.

### Montaria r6 com 2 clientes reais (27/11/2026) — multiplayer REPROVADO / PENDENTE
Ensaio no `Testes-loboancestral` (base v138):
- **Sessão:** servidor local do Studio com 2 clientes em processos separados (o usuário acionou o menu Testar).
- **Papéis:** dono = Player2, com entrada por teclas da integração e câmera do jogo; observador = Player3, com câmera lateral, frontal e traseira próximas.
- **Dono do lobo:** passado ao Player2 por script de teste, porque o Player1 saiu da sessão.
- **Gravação e medição:** duas telas gravadas juntas (~10 pares/s) e medidas a cada 0,1 s na hora do servidor.
- **Casos:**
  - montar E/D;
  - passo/trote/corrida/curva/freada;
  - pulos parado, no trote e correndo;
  - direção solta no ar;
  - 2º pulo cedo e depois;
  - parede;
  - E no ar;
  - desmontar D;
  - streaming (observador a 3000 studs e de volta).

**Defeito encontrado (causa fora da montaria):**
- Em cada cliente real, as 13 faixas do lobo têm **Length 0 e peso 0**; no servidor a mesma faixa tem 8 s e peso 1.
- O `LoboAnimacao` registra os clipes com `AnimationClipProvider:RegisterAnimationClip` no SERVIDOR. É um id temporário que só vale no processo que o registrou.
- No Play de 1 jogador, cliente e servidor ficam no mesmo processo, por isso tudo funcionava. Todos os testes e aprovações r3–r6 valem só nessa condição.
- **Consequência para o DONO e para o OBSERVADOR (os dois iguais):**
  - o lobo fica na pose de repouso: sem passada, sem o clipe do pulo e sem o agachar da subida;
  - só a posição e o arco do pivô (servidor) aparecem;
  - o cavaleiro não faz a subida animada: aparece de pé ao lado e depois já sentado (até 1,25 de diferença de posição no quadril durante a subida);
  - a reação no pulo vem só da mola de aceleração.

**O que bateu nos dois clientes (medido):**
- fase da montaria igual em 100% das amostras (1 amostra de diferença na troca subindo→montado);
- solda igual;
- quadril−sela 0,00 montado;
- pivô no pulo 2,2–2,6 nos dois;
- tronco com até 8° de diferença;
- log do servidor correto: 2º pulo ignorado na recuperação, parede "bateu no ar", desce depois do pouso, lados E/D;
- o dono volta ao chão sem solda nem PlatformStand.

**Limites do ensaio:**
- **Streaming:** o lobo não saiu do streaming a 3000 studs (fica carregado).
- **Entrada tardia:** não aconteceu (o jogador extra não entrou nesta sessão).
- **Celular:** a emulação não foi testada.

**Evidências** (`montaria/review_r6_2clientes/`):
- `Montaria_r6_2clientes_tempo_real.mp4`: dono | observador;
- `Montaria_r6_2clientes_camera_lenta.mp4`;
- `prancha_2clientes.jpg`.

**Correção pede decisão do usuário (fora dos arquivos da montaria):**
- (A) publicar os clipes do Lobo como Animation de verdade (id rbxassetid; é o que um jogo ao vivo exige);
- (B) cada cliente registrar os próprios clipes e repetir as faixas do servidor por atributos (mudança no `LoboAnimacao`/kit; vale também para outras criaturas que usam `RegisterAnimationClip`/`RegisterKeyframeSequence`, como o Lobo Ártico).
- Nenhum arquivo alterado nesta etapa.

### Piloto multiplayer com clipes PUBLICADOS (27/11/2026, place salvo v144; aguardando avaliação)
O usuário aprovou a publicação só dos clipes do piloto.
- **Dono dos assets:** usuário 4975569556, o mesmo dono do place.
- **Clipes publicados:** Repouso, Trote, Partida, Freada, Salto, Montar_E e Desmontar_E.
- **Manifesto:** `montaria/clipes_publicados/MANIFESTO.md`, com IDs, origem e conferência.
- **Conferência:** cada asset foi baixado de volta e comparado ao KFS do `AdaptadorLobo`. Keyframes, tempos, pesos, easing, Loop, Priority e marcadores são iguais; o CFrame difere no máximo 7,6e-6 (compressão do Roblox).

**Alterado:**
- `studio/ClipesPublicadosLobo.luau` (novo): lista nome → asset.
- `studio/LoboAnimacao.luau` (`M.id`): usa o asset publicado; os demais clipes seguem com id temporário, PENDENTES. O mapa id → nome (`MapaAnimacoes`) passa a ter os ids `rbxassetid://` e o cálculo do dorso no cliente segue a mesma faixa.
- `studio/kit/LoboMontaria_Cliente.luau`: pré-carrega os clipes publicados ao entrar (`ContentProvider:PreloadAsync`). No 1º uso, cada clipe ficava 0,3–0,7 s com Length 0 no cliente e a 1ª subida começava atrasada.
- Regra de movimento da r6, servidor da montaria e clipes: sem mudança. O Animator e as faixas continuam no servidor e não há reprodução duplicada no cliente.

**Ensaio:**
- **Sessão:** servidor local do Studio com 2 clientes reais, em processos separados.
- **Dono:** Player1, com teclas (E, W, Espaço) e câmera do jogo.
- **Observador:** Player2, com câmera lateral próxima.

| | dono | observador |
|---|---|---|
| faixas publicadas com peso > 0,3 | Repouso, Montar_E, Partida, Trote, Freada, Salto, Desmontar_E | as mesmas |
| Length dessas faixas | > 0 (Repouso 8,00…) | > 0 |
| 1º uso com Length 0 (antes do pré-carregamento) | 3–4 amostras por clipe | 3–4 |
| 1º uso com Length 0 (depois, 2ª sessão) | 0 | 0 |
| início do Montar_E × fase "subindo" (1ª montagem) | antes +0,67 s; depois 0,00 s | 0,00 s |
| fase da montaria igual nos dois | 3711/3711 amostras | — |
| quadril − sela montado | −0,00 … 0,16 (1ª sessão); 0,00 … 0,04 (2ª) | −0,04 … 0,04 |
| mesmo clipe de ação: tempo obs − dono | mediana +0,005 s (faixa −0,09…+0,37; o +0,37 foi no 1º uso, antes do pré-carregamento) | — |
| pivô no salto | 0,00 … 2,59 | 0,00 … 2,59 |
| altura do dorso (animação visível) | 2,42 … 7,45 | 2,40 … 7,45 |

- **Entrada tardia:** o Player3 entrou com o dono já montado.
  - Viu a fase montado, solda presente e quadril − sela 0,00.
  - As faixas Partida, Trote, Salto e Freada tiveram peso no trote + salto.
  - Teve Length 0 no 1º uso (sessão anterior ao pré-carregamento).
- **Vídeos e prancha** (`montaria/clipes_publicados/review_piloto/`):
  - `Piloto_clipes_publicados_2clientes_tempo_real.mp4`: dono | observador + entrada tardia;
  - `Piloto_clipes_publicados_2clientes_camera_lenta.mp4`;
  - `prancha_piloto_2clientes.jpg`: dono, observador, r6 local, Blender M4 e referência.

**Pendente / não testado:**
- clipes não publicados (lado D, Andar/curvas, Corrida, Virar, vida, combate e kit), que ainda congelam em multiplayer;
- celular;
- ID de jogo ao vivo (o teste foi no servidor local do Studio).

### Montaria completa em multiplayer: 15 clipes publicados (27/11/2026, place salvo v148; aguardando avaliação)
Lote 2 aprovado pelo usuário: Montar_D, Desmontar_D, Andar, AndarCurvaE/D, Corrida e VirarE/D. Nenhum outro clipe é disparado pela montaria (conferido no código). Manifesto e conferência em `montaria/clipes_publicados/MANIFESTO.md`; os 7 IDs do piloto foram preservados.
- **Alterado:**
  - `studio/ClipesPublicadosLobo.luau`: 15 IDs.
  - `studio/kit/LoboMontaria_Cliente.luau`: o pré-carregamento continua em segundo plano e agora grava `LoboClipesPreCarregados` no jogador e avisa no Output os clipes que não carregaram.
- **Backup da v144:** `ServerStorage.Backup_ClipesPublicados_v144_2026-11-27`.
- **Sem mudança:** regras da r6, servidor da montaria, rig, malha e clipes.
- **Ensaio:**
  - **Sessão nova** (servidor local do Studio, 2 clientes reais em processos separados, sem emulador): primeiro uso de todos os clipes.
  - **Dono:** Player1, com teclas E, Ctrl, W, A, S, D, Shift e Espaço, e câmera do jogo.
  - **Observador:** Player2, com câmera lateral e alta próxima.
  - **Pré-carga:** 15/15 nos três clientes.
- **Resultado por ação (dono e observador):**
  - **Montar E/D (1º uso):** Montar_E e Montar_D com duração > 0 e peso 1, sem atraso; fase igual (1 amostra de diferença na troca de fase); quadril−sela 0,00.
  - **Passo e curvas:** Andar, AndarCurvaE e AndarCurvaD ativos nos dois clientes; mesmo clipe a −0,01 s de diferença (mediana); quadril−sela 0,00–0,03.
  - **Trote, corrida e freada:** Partida, Trote, Corrida e Freada iguais nos dois; diferença −0,01…+0,04 s.
  - **Meia-volta:** VirarE (S+A) e VirarD (complemento com a câmera atrás do lobo), duração 2,40 e peso 1,00 nos dois clientes.
    - Na imagem do VirarD, o avatar do Player3 tapou parte da câmera do observador.
  - **Pulos em cada marcha (soltando a direção no ar):** pivô 2,56 nos dois; marcha não toca no ar; regras da r6 mantidas pelo log:
    - "PULO ignorado: recuperando";
    - "bateu no ar";
    - desce depois do pouso.
  - **Desmontar E (no ar) e D:** o dono voltou ao chão sem solda nem PlatformStand.
  - **Duração 0:** em nenhuma amostra de nenhum clipe publicado, nos dois clientes.
- **Entrada tardia:** o Player3 entrou com o dono montado, com pré-carga 15/15.
  - Viu Andar, AndarCurvaE, Trote, Partida, Freada, Salto e Desmontar_E com peso, sem duração 0.
  - Quadril−sela de −0,01 a 0,03.
- **Vídeos e prancha** (`montaria/clipes_publicados/review_montaria_completa/`):
  - `Montaria_completa_2clientes_tempo_real.mp4` (dono | observador + entrada tardia);
  - `Montaria_completa_2clientes_camera_lenta.mp4` (transições);
  - `prancha_montaria_completa_2clientes.jpg` (com r6 local, Blender M4 e referência).
- **Pendente:**
  - celular (aparelho real);
  - jogo publicado ou servidor ao vivo;
  - clipes de vida, combate e kit, que continuam com id temporário.

### Conferência da v148: meia-volta D desobstruída + entrada tardia completa (27/11/2026; nenhum arquivo alterado)
- **Sessão:** a mesma sessão de teste já aberta (servidor local do Studio, clientes reais em processos separados). O jogo não foi alterado; os scripts de medição eram só os temporários da própria sessão. Avatares do Player2 e do Player3 tirados do enquadramento.
- **Meia-volta D e E** (dono Player1 com teclas S+D / S+A e câmera atrás do lobo; observador Player2 com câmera lateral alta próxima):
  - VirarD e VirarE com Length 2,40 e peso 1,00 nos dois clientes.
  - Tempo do clipe com diferença −0,01…+0,04 s; fase igual 133/133.
  - Quadril−sela 0,00–0,03.
  - Retomada pela Partida, Trote e Andar.
  - A câmera do observador acompanha o giro do lobo: a rotação aparece contra o chão e o fundo, não com a câmera parada.
- **Entrada tardia:** o Player4 entrou com o dono já montado.
  - Primeira amostra: fase montado, pré-carga 15/15, Repouso com Length 8,00 e peso 1,00, quadril−sela 0,00.
  - Passagem compacta:
    - passo e curvas E/D;
    - trote, corrida e freada;
    - VirarD/E;
    - salto no passo e na corrida;
    - desmontar E, remontar D, desmontar D e remontar E.
  - Nos três clientes (dono, observador 1, Player4), todas as famílias com Length > 0 e sem duração 0 em nenhum clipe publicado.
  - Fase igual ao dono: P4 100%; observador 1 com até 2 amostras de diferença nas trocas.
  - Mesmo clipe com mediana de −0,05 a +0,03 s.
  - Quadril−sela de −0,00 a 0,07.
  - A janela do Player4 abriu no **emulador de iPhone**: é um cliente real, mas a imagem é menor e isso **não** vale como teste em aparelho.
- **Evidências** (`montaria/clipes_publicados/review_conferencia_v148/`):
  - `Conferencia_v148_tempo_real.mp4`: meia-volta dono | observador, com trechos lentos; depois dono | observador 1 | Player4;
  - `prancha_conferencia_v148.jpg`: meia-volta D sem obstrução e a 1ª ação de cada família vista pelo Player4, com r6 local, Blender M4 e referência.
- **Pendente:** celular em aparelho real; servidor publicado.

### Piloto multiplayer dos golpes básicos Mordida e Garra (27/11/2026, place salvo v150; aguardando avaliação)
- **Clipes:** 4 publicados (Mordida, Garra, Mordida_Andando, Garra_Andando). As parciais são obrigatórias porque `basico()` as usa em movimento. Conferidos por download; IDs no `MANIFESTO.md`.
- **Alterado:** só `studio/ClipesPublicadosLobo.luau` (+4 IDs; 19 no total). O pré-carregamento já percorre o módulo.
- **Sem mudança:** hitbox, dano, recarga, porte, PvP, IA e montaria.
- **Backup da v148:** `ServerStorage.Backup_ClipesPublicados_v148_2026-11-27`.
- **Ensaio:** na sessão de teste aberta (2 clientes reais + 2 extras), sem reabrir o place.
  - Os IDs foram aplicados na sessão pela mesma tabela do módulo (o kit registra no 1º uso).
  - O pré-carregamento dos 4 IDs novos foi injetado no Player1 e no Player2, como o código instalado faz.
  - Medição temporária só na sessão; nada disso foi salvo.
  - **Lobos:** o Player2 recebeu um lobo próprio (clone registrado pelo `K.registrar`); `PvPAtivo` ligado (regra existente).
  - **Lobo selvagem:** o lobo de IA do place foi afastado durante os golpes controlados e usado como teste de IA.
- **Resultados** (servidor = log do kit; vida pelo atributo):
  - **Parado, ao alcance (6,25):** Mordida acerta o lobo B (contato −0,51…0,72; 10 de dano); Garra acerta (contato 0,69; 8,8).
  - **Parado, fora (12):** erram, sem dano.
  - **Jogador 2 ataca o lobo A:** Mordida acerta (contato −0,14) e Garra acerta (0,47).
  - **Andando (lobo seguindo o dono):** `Mordida ANDANDO (clipe parcial, marcha continua)` acerta (−0,51); Garra parcial erra por 1,13 (limite 1,0), sem dano.
  - **Montado parado:** o bote montado existente puxa até o alvo; Mordida e Garra acertam.
    - A 16 studs o bote ainda alcança (contato do bote 8,6); só a 30 erram, sem candidato e sem dano.
    - Isso é a regra atual da montaria, não efeito da publicação.
  - **Montado em trote:** usa `Mordida_Andando` + bote; acerta (0,64).
  - **IA (lobo selvagem):** decidiu Mordida e Garra andando contra o avatar do Player2. As parciais foram vistas nos dois clientes com Length 1,00/1,07 e peso 1,00. Mordida errou (1,20), Garra acertou (0,97, 8 de dano).
  - **Momento do acerto:** decidido no servidor 0,48–0,50 s após o início do golpe, igual ao marcador `Contato` dos clipes publicados.
  - **Controle:** "lento" sorteado algumas vezes pelas regras existentes; nenhuma queda ocorreu.
- **Faixas por cliente:**
  - Player1 e Player2 (pré-carregados): os 4 clipes com Length > 0 desde a 1ª amostra, nenhuma amostra com Length 0. Prioridade Action, IDs publicados.
  - Player3 e Player4 (entraram antes dos IDs novos, sem pré-carga): ~0,3 s de Length 0 no 1º uso de Mordida/Garra inteiras, depois normal. Isso confirma que o pré-carregamento é necessário; o módulo instalado o faz numa sessão nova.
- **Lacunas:**
  - O alvo não tem clipe de reação ao acerto (só Impacto na morte); propor lote de reação.
  - Queda/caído/levantar e finalização continuam com id temporário.
  - Entrada tardia **após** o primeiro golpe não testada.
  - Câmera de duelo do Jogador 1 às vezes com o próprio avatar na frente.
  - Celular e servidor publicado não testados.
- **Evidências** (`montaria/clipes_publicados/review_golpes_2clientes/`):
  - `Golpes_basicos_2clientes.mp4`;
  - `prancha_golpes_2clientes.jpg`.

### Conferência dos golpes básicos na v150 salva (28/11/2026; só leitura, nenhum arquivo do jogo alterado)
- **Edit conferido antes do Play:** `ClipesPublicadosLobo`, `LoboAnimacao` e `LoboMontaria_Cliente` iguais aos arquivos locais da v150 (19 IDs); nenhum script `TESTE_` no place; `PvPAtivo` nil.
- **Sessão nova:** servidor local + 2 clientes reais (Player1 = dono do lobo A atacante; Player2 = dono do lobo B alvo). Depois, Player3 entrou atrasado.
  - Nada injetado (IDs, módulo, pré-carga ou correção).
  - **Preparo só de teste (não salvo):** clone `Lobo_P2` registrado para o Player2 pelo `K.registrar` + `PvPAtivo` (regra existente).
  - **Medição temporária** (removida no fim; restantes `TESTE_` = 0): `TESTE_Conf` (servidor: log do kit + vida), `TESTE_ConfHost/TESTE_ConfCli` (cliente: faixas, marcador Contato, câmera lateral) e o remote `TESTE_Conf`.
- **Pré-carga:** `LoboClipesPreCarregados` = 19 no Player1, no Player2 e no Player3 (tardio). Nenhum aviso "nao carregaram" em nenhum log.
- **1º uso** (Player1 e Player2, 1ª amostra de cada faixa): todos com Priority Action, IDs publicados, peso 1 e **0 amostras com Length 0**.
  - Mordida: Length 1,00.
  - Garra: Length 1,07.
  - Mordida_Andando: Length 1,00.
  - Garra_Andando: Length 1,07.
- **Contato em cada cliente:** marcador `Contato` em t 0,47–0,51, na mesma hora do servidor que a decisão (±0,02–0,07 s).
- **Decisões do servidor** (hora mod 1000; contato = distância boca/pata até a superfície, limite 1,0):

| Caso | Golpe | Hora | Resultado |
|---|---|---|---|
| H1 parado ao alcance | Mordida | 897,50 | acerto, contato 0,18; B 400 → 390 |
| H2 parado ao alcance | Garra | 900,99 | acerto, contato 0,82; → 381,2 |
| E1 parado fora | Mordida / Garra | 905,27 / 907,70 | erro (Player2 a 2,76 / 4,77); sem dano |
| A1 a pé andando | Mordida_Andando / Garra_Andando | 931,99 / 933,29 | acerto, 0,16 / 0,71 |
| A2 a pé andando, fora | parciais | 947,42 / 948,70 | erro; sem dano |
| M1 montado parado | Mordida / Garra | 973,18 / 975,65 | acerto (bote montado) |
| M3 montado em trote | Mordida_Andando | 996,67 | acerto |
| M2b montado parado, fora | Mordida / Garra | 1014,05 / 1016,50 | erro, sem candidato; sem dano |
| T1 (Player3 tardio vendo) montado parado | Mordida / Garra | 130,69 / 133,13 | acerto |
| T2 (Player3) trote | Mordida_Andando | 139,14 | acerto |
| T3 (Player3) a pé | Garra_Andando | 154,59 | acerto |

- **Caso M2 (inválido):** o 1º "erro montado" com o lobo B a 30 studs acertou o **avatar do Player2**, puxado pelo bote montado (979,77 / 982,20). Foi falha de arranjo do teste. Refeito como M2b com o Player2 junto ao lobo B: erro limpo.
- **Player3 (entrada tardia):** pré-carga 19; os 4 clipes com Length > 0 já na 1ª vez que os viu; contato no mesmo instante do servidor.
- **Falha de carga x erro por distância:** nenhuma falha de carga em nenhum cliente. Todos os erros vieram do servidor por distância/sem candidato, coerentes com as telas.
- **Controle:** "lento" sorteado algumas vezes pelas regras existentes; nenhuma queda.
- **Lacunas:**
  - Alvo sem clipe de reação ao acerto (só a vida cai); não criado, apenas registrado.
  - Queda/caído/levantar e finalização com id temporário.
  - Alinhamento do cavaleiro durante golpes montados só conferido visualmente (sem medida numérica nesta sessão).
  - Teste local de PC: não valida celular real nem servidor publicado.
- **Evidências** (`montaria/clipes_publicados/review_conferencia_golpes_v150/`):
  - `Conferencia_golpes_v150.mp4` (60 s; telas lado a lado em tempo real + contatos a 0,4x);
  - `prancha_conferencia_golpes_v150.jpg` (1º golpe de cada clipe, 1ª visão do Player3 e referências).

### Lote de reação do alvo ao acerto — decisões do usuário (28/11/2026; proposta aguardando "pode seguir")
- **Efeito:** só visual. Camada curta, sem interromper ataque nem movimento. Os efeitos de jogo continuam os já existentes (lento/manca/queda por porte); nenhum número muda.
- **Variações:** pela direção do golpe, 3 clipes (frente, lado E, lado D), usados por Mordida e Garra.
- **Montado:** o cavaleiro balança junto, preso à sela, como nas fases do pulo (r6).
- **Primeira entrega:** só a reação, Blender primeiro, com vídeo para aprovação. Depois: Studio, publicação dos clipes e teste com 2 clientes. Queda/caído/levantar e finalização ficam para um lote seguinte.
- **Preservar:** o `Impacto` (morte), os clipes e números atuais e a v150.
- **PROVISÓRIO:** duração e amplitude.
- **"Pode seguir" do usuário:** 28/11/2026.

#### Reação r1 no Blender (28/11/2026; aguardando aprovação)
- **Clipes:** `ReacaoFrente`, `ReacaoE` e `ReacaoD`.
  - Gerador: `habilidades/clipes_reacao.py`, carregado por `anim_lobo.py` com `LOBO_REACAO=1`.
  - Fonte: `rig18/_rigreto.blend`, a mesma da finalização e da queda; ações em `rig18/Lobo_Ancestral_Anim_Reacao.blend`; JSON em `habilidades/clipes_reacao/`.
  - Validação do rig: a `Mordida` regenerada junto é idêntica à aprovada (diferença 0).
- **Tempo** (PROVISÓRIO: `LOBO_RC_DUR`, `LOBO_RC_PICO`, `LOBO_RC_REB`, `LOBO_RC_AMP`): 0,45 s. Pico 0,07 (marcador `Pico`), rebote 0,22 (`Rebote`), `Fim` 0,45.
- **Movimento:**
  - a cabeça é empurrada para longe do golpe (lado: pescoço 6° + 6°, cabeça 9° de giro e 5° de inclinação; frente: recua e sobe);
  - orelhas coladas para trás (32°), olhos apertados (70%), boca entreabre (8°), juba e cauda encolhem;
  - no rebote a cabeça volta e se vira um pouco para quem bateu, depois assenta.
- **Ossos (parcial no jogo):** pescoço, cabeça, mandíbula, orelhas, pálpebras, jubas/pelos da cabeça, `JubaPeito` e cauda (19 + 7).
  - O `Peito` ficou fora: é pai das escápulas, e girá-lo moveria as patas dianteiras por cima da marcha.
  - "Tronco" = base do pescoço, juba do peito e cauda.
  - Conferido no JSON: nenhum outro osso se move; 1º quadro = último.
- **Medido** em `habilidades/render_reacao.py`, que simula o jogo (parcial substituindo só esses ossos sobre o Repouso/Trote v31):
  - deslize das patas 0,000 nos 9 casos;
  - cabeça desloca 0,40 (frente) e 0,28–0,30 (lados) parado, 0,18–0,27 trotando;
  - direção correta: golpe pelo lado E → cabeça para D, e vice-versa.
- **Cavaleiro (PROPOSTA para o cliente do jogo, só no vídeo):** a partir da pose na sela, tomba 9° para longe do golpe dos lados ou recua 8° pela frente. Pivô no quadril; atraso 0,03 s, pico 0,12, rebote −30% em 0,28, zero em 0,50.
- **Evidências** (`review/reacao_r1/`): `Reacao_alvo_r1.mp4` (27 s: 9 casos em tempo real em 3 vistas + câmera lenta 0,25x; bola vermelha = de onde veio o golpe) e `prancha_reacao_r1.jpg`.
- **Limitações:**
  - manequim de teste no lugar do cavaleiro real;
  - EEVEE, não o Studio;
  - amplitude moderada (a reação é curta para não poluir o PvP; ajustável por `LOBO_RC_AMP`).
- **Roblox:** não testado, nada instalado nem publicado.

#### Reação r1 no Studio com 2 clientes reais (28/11/2026; place salvo v155; aguardando avaliação)
- **Backup da v150:** `ServerStorage.Backup_Reacao_v150_2026-11-28` (Adaptador, LoboAnimacao, ClipesPublicados, ConfigKit, LoboKit_Servidor com LoboIA/LoboMontaria, LoboMontaria_Cliente).
- **Instalado (cópia local = Edit, conferido por hash):**
  - `studio/dados/ReacaoFrente/E/D.txt` → StringValues em `Dados`;
  - `AdaptadorLobo.SO_PARCIAL`: os 3 clipes são sempre parciais;
  - `ClipesPublicadosLobo`: +3 IDs, 22 no total (a pré-carga já percorre o módulo);
  - `LoboKit_Servidor`;
  - `LoboMontaria_Cliente`.
- **`LoboKit_Servidor`, função `reagir`:**
  - É chamada em `basico()` só se `causarDano` devolve **aplicado > 0**. Por isso não há reação em erro, alvo protegido, esquiva ou dano 0.
  - Não age se o alvo está Caído, Finalizando ou Morto: queda, morte e finalização têm prioridade, e o `Impacto` da morte não mudou.
  - **Direção:** pela posição do **corpo (pivô) do atacante** em relação ao alvo. Frente = até 45° da direção da cabeça (osso `Cabeca`); senão, lado E/D pelas orelhas.
  - A boca não serve: medido, no contato ela passa do meio do alvo e invertia o lado.
  - **Faixa própria**, sem `C.acao`: não para o golpe nem a marcha do alvo e não mexe em estado, velocidade, dano, controle ou IA.
  - **Repetição:** reinicia a faixa (a anterior sai em 0,06 s). Saída suave de 0,12 s a partir de 0,35 s; por isso o marcador `Fim` não chega a disparar.
  - **Atributo `ReacaoGolpe`:** `"dir|hora do servidor"`.
- **`LoboMontaria_Cliente`:** o cavaleiro do lobo atingido usa a direção e a hora confirmadas pelo servidor.
  - Recua 8° (frente) ou tomba 9° para longe do golpe (lados), só no tronco; o quadril continua na sela.
  - Curva: atraso 0,03; pico 0,12; rebote −30% em 0,28; zero em 0,50.
- **Pose no Studio x Blender:** pico de E, D e Frente lado a lado, iguais (`review_reacao_studio/pose_studio_x_blender.jpg`). Direção conferida: E vira a cabeça para a direita do lobo e D para a esquerda.
- **Ensaio 1** (servidor local + Player1/Player2 + Player3 entrando depois; clientes no emulador de iPhone por engano, só medição):
  - **Parado:** frente, E e D com Mordida e Garra; ângulos −7/5, 92/87, −87/−92.
  - **Sem reação** (vida intacta): alvo protegido (mesmo dono) e erro a 18 studs. A 13 studs de frente ainda acerta (cabeças compridas).
  - **Dois golpes 0,22 s:** dois atacantes (A + lobo C de teste) → ReacaoE e depois ReacaoD, sem travar.
  - **Simultâneo:** os dois reagem e a Mordida de cada um continua com peso 1,00.
  - **Em movimento a pé, seguindo o dono:** andando → ReacaoD −86°; correndo → ReacaoD −48°; Garra correndo errou (1,42) sem reação. O seguir não trota nessa distância.
  - **IA:** o lobo selvagem decidiu Mordida → ReacaoFrente −27°. Garras/Mordidas andando da IA → ReacaoFrente. A Investida da IA deu dano sem reação (fora do escopo: só Mordida/Garra).
  - **Montado:** parado → Frente 3°, E 88°, D −89°; trotando (7,7 studs/s) → ReacaoD −62°, o trote continua. Garra trotando errou (1,59) e uma Mordida foi esquivada (aplicado 0), ambas sem reação.
  - **Player3 (entrou tarde):** pré-carga 22; 1ª vez de ReacaoFrente/E/D com Length 0,467, nenhuma amostra 0, Pico no horário.
- **Ensaio 2** (sessão nova sem emulador, para o vídeo): R1–R6 (frente/E/D × Mordida/Garra), R7 erro 18, R8 simultâneo (A esquivou: dano 0, sem reação; B reagiu), M1–M3 montado parado, M4 montado trotando. Todos corretos.
- **Nos clientes** (todas as reações, 1 e 2 nos dois ensaios):
  - AnimationId publicado; Length 0,467 desde a 1ª amostra (0 amostras com Length 0); peso máximo 1,00.
  - Começa 0,02–0,04 s após a decisão do servidor; `Pico` a +0,06–0,07 s, na mesma hora nos clientes.
  - A base continua por baixo (Repouso/Trote/Andar/Corrida com peso 1,00).
  - Cavaleiro: quadril–assento 0,07–0,15 antes e durante (0,06–0,25 trotando, igual ao trote sem golpe). Tronco 8° → 14–16° na reação, ou seja, balanço de 6–8°.
  - Avisos de carga: nenhum dos clipes do lobo (só um asset 203785492 alheio, já existente).
- **Diferenças do Blender:**
  - Duração 0,467 s (15 quadros) em vez de 0,45; marcadores no quadro.
  - Saída suave de 0,12 s no fim.
  - O cavaleiro balança só o tronco (no Blender, o manequim inteiro pelo quadril).
  - Malha, rig e texturas sem adaptação.
- **Limites:**
  - Câmera do J1 na frente com o lobo A tapando parte de B.
  - No caso D, o avatar do Player2 entra na borda do J1.
  - A faixa de hora no vídeo ficou sob o HUD do kit; o vídeo foi sincronizado pelos cortes de câmera (±0,1 s).
  - Celular real e servidor publicado não testados.
- **Evidências** (`montaria/clipes_publicados/review_reacao_studio/`):
  - `Reacao_r1_2clientes.mp4` (61 s: tempo real lado a lado + 0,25x dos três lados e montado);
  - `prancha_reacao_r1_2clientes.jpg` (antes → pico → rebote → fim, J1 | J2, com o Blender r1);
  - `pose_studio_x_blender.jpg`.

### Queda lateral em multiplayer: 6 clipes publicados (28/11/2026; place salvo v156; teste com 2 clientes PENDENTE)
- **Feito:**
  - backup `ServerStorage.Backup_Queda_v155_2026-11-28`;
  - conferido que a r4 "patas abertas" está instalada (dados = JSON ≤ 0,00005);
  - publicados QuedaLado/CaidoLado/LevantarLado E e D (IDs e conferência por download no `MANIFESTO.md`, lote 5);
  - `ClipesPublicadosLobo` com 28 IDs (pré-carga e mapa de animações automáticos).
- **Sem mudança:** servidor, regras de queda/lado/duração/PvP/imunidade e finalização.
- **Não testado:** a sessão com 2 clientes ainda era a antiga (22 IDs); o usuário desligou o PC antes da sessão nova.
- **Ao retomar:**
  1. Abrir um servidor local novo com 2 jogadores, sem Device Simulator.
  2. Repetir as medidas do pedido: 1ª queda PvP 1,5 s; 2ª queda PvP 0,75 s (só ≥ 4 s depois de levantar e dentro de 12 s); 3ª imune; lados E e D; parede; queda prolongada (gancho `derrubar` durante o caído); lobo selvagem 3,0 s; entrada tardia.
- **Risco a medir:** o tombo (1,1 s) é maior que a 2ª queda PvP (0,75 s). O `K.levantar` pode cortar o tombo antes do toque, e o `CaidoLado` não chegaria a tocar.

#### Teste da queda lateral com 2 clientes reais (29/11/2026; place v156, nenhum código alterado; lote NÃO aprovado)
- **Sessão:** servidor local + Player1 (atacante, lobo A) + Player2 (dono do lobo B), sem emulador; Player3 entrou depois.
- **Pré-carga:** 28 nos três clientes. PvP ligado pela regra existente.
- **Medição temporária removida no fim:** `TESTE_Queda` (servidor: estados/atributos com a hora) + amostradores/rótulos nos clientes.
- **Casos forçados:** só o sorteio da queda, pelo gancho existente `forcarControle`. Dano, proteção e acerto continuam reais.
- **Clipes:** QuedaLado, CaidoLado e LevantarLado E/D com Length > 0 desde a 1ª amostra nos 3 clientes (0 amostras com Length 0), peso 1,00. Início igual nos clientes (±0,01 s).
- **Casos e resultados:**

| Caso | Resultado | Situação |
|---|---|---|
| Q1 [forçado] 1ª queda PvP | lado D, barriga para o atacante. Servidor: Caído 1,51 s + Levantando 1,30 s. Clientes: tombo inteiro (1,1) → CaidoLadoD a +0,98 → LevantarLadoD (marcadores PatasSob/DePeito/EmPe a +0,30/0,83/1,27) | funciona |
| Q2 [forçado] 2ª queda PvP (0,75 s) | lado E. O levantar começa a 0,765 s, com o tombo no tempo 0,77–0,87 (= `Contato` 0,767, ombro/quadril tocando: pelve 1,70 contra 1,62 deitado). Sem salto de pose (troca em 0,15 s). **O laço CaidoLado não aparece** | risco confirmado: legível, mas sem estado caído visível |
| Q3 [forçado] 3ª tentativa | imune (PvP, repetição), sem queda; a reação r1 toca normalmente | funciona |
| W1 parede atrás a 1,5 | os dois lados bloqueados → `LIMITACAO` → lado de mais espaço | funciona (limitação registrada) |
| W2 mureta do lado do atacante | cai para o **outro lado** (E: "pernas batem em TESTE_MuretaQ") | funciona |
| Q4+Q5 [forçado] queda prolongada no mesmo lado (gancho `derrubar` 3x) | mantém D e só prolonga (Caído 2,9 s). **FALHA:** cada prolongamento troca o `quedaId` e cancela a troca para CaidoLado. Quando o tombo termina (1,1 s), o lobo volta à pose em pé (pelve 4,75) por ~1,6 s e cai de novo no levantar | **FALHA** (lógica existente do servidor; pré-existente) |
| N1 [forçado] lobo seguindo o dono, que se afasta | 0,00 studs de deslocamento caído; depois de levantar segue o dono (19 studs) | funciona |
| SV9 lobo selvagem, Investida com **rolagem normal** (9ª tentativa; antes manca e lento) | queda E, PvE 3,02 s + levantar 1,30 | funciona |
| Selvagem [forçado] com o Player3 | sequência igual nos 3 clientes; o Player3 viu os 6 clipes pela 1ª vez com Length > 0 | funciona |
| Reação r1 x queda | em toda queda o log diz "sem reacao (caido)" | funciona |

- **Patas e tronco no caído:** pata mais baixa a 0,14 do chão; ossos do tronco ≥ 1,59 (iguais em E e D, nos 3 clientes). Malha não medida.
- **Achado no lobo de IA:** `IA2.pararMov` começa o CaidoLado junto com o QuedaLado (mesma prioridade). No selvagem, o tombo sai misturado 50/50 com a pose deitada durante 1,1 s. O lobo de jogador não tem isso.
- **Pendências:**
  - Entrada tardia **durante** o caído: a área do lobo não sai do streaming nem a 3500 studs, e o Player3 entrou antes da queda. Pendente.
  - Os clipes de vida/IA do selvagem continuam com id temporário (faixas com Length 0 nos clientes; fora deste lote).
  - Câmera do J1 tapada pelo lobo A e pelo avatar no lado D.
  - Celular real e servidor publicado: não testados.
- **Correção proposta (separada, aguarda aprovação; nenhuma duração de controle muda):**
  1. Trocar para CaidoLado por um contador próprio do tombo, que o prolongamento não cancele (corrige o Q5).
  2. PvP curto: acelerar só o QuedaLado para terminar antes de `dur` (ex.: 1,1 → 0,6 s quando `dur` < 1,1), para o corpo assentar e aparecer um instante caído antes de levantar.
  3. Lobo de IA: não começar o CaidoLado no `pararMov` (só depois do tombo, como no lobo de jogador).
- **Evidências** (`montaria/clipes_publicados/review_queda_lateral/`):
  - `Queda_lateral_2clientes.mp4` (52 s: tempo real lado a lado + trechos lentos; os casos forçados vêm marcados);
  - `prancha_queda_lateral_2clientes.jpg` (antes → toque → caído → quatro apoios → em pé, para D, E e PvP 0,75, com as referências do Blender/Studio r3–r4 e a referência oficial).

#### Correção da queda lateral (29/11/2026; aprovada pelo usuário: "Fazer a correção"; place salvo v158; aguardando avaliação)
- **Backup:** `ServerStorage.Backup_QuedaCorrecao_v156_2026-11-29` (servidor e config). Local = Edit, conferido por hash: servidor 8415378, config 643280239.
- **`LoboKit_Servidor` (`K.aplicarEstado`):**
  1. A troca para o laço caído usa o contador próprio `tomboId`. O prolongamento (nova queda com o lobo já caído, `prolongarQueda`) só troca o `quedaId` do levantar.
  2. A duração do tombo vem dos dados do clipe (1,1 s). Se o controle for menor que o tombo + `caidoMinVisivel` (0,18), **só o tombo acelera** para durar `dur − 0,18`, nunca menos que `tomboMin` (0,5). A 2ª queda PvP (0,75 s) tomba em 0,57 s (velocidade 1,93).
  3. A IA para com `Repouso` (Idle) em vez de começar o CaidoLado junto do tombo.
- **`ConfigKitLobo`:** `lateral.caidoMinVisivel = 0.18`, `lateral.tomboMin = 0.5`.
- **Sem mudança:** durações de controle, PvP, imunidade, lado, dano e finalização.
- **Teste:** sessão nova com 2 clientes reais, sem emulador; casos forçados pelo gancho `forcarControle`.

| Caso | Resultado |
|---|---|
| P2 2ª queda PvP 0,75 s | servidor Caído 0,75 + Levantando 1,30 (iguais). Clientes: QuedaLadoE com velocidade 1,93 → no chão a +0,47 → CaidoLadoE a +0,49 → LevantarLadoE a +0,77; caído visível ~0,27 s (pelve 1,60); sem salto |
| C3 prolongada 3x (lado D) | caído 2,95 s, laço CaidoLado o tempo todo; pelve ≤ 1,61, sem voltar em pé |
| C4 selvagem (IA) 3,0 s | CaidoLado só a +0,99, depois do tombo; tombo limpo (pelve 4,74 → 1,61) |
| P1 / C2 1ª queda PvP 1,5 s (D e E) | iguais à v156 |
| C1 com esquiva passiva (dano 0) | sem queda, mesmo com o sorteio forçado |

- **Nos 2 clientes:** os 6 clipes com Length > 0 (0 amostras com 0), mesma velocidade e início (±0,02 s).
- **Pendente:**
  - Entrada tardia **durante** o caído (a área do lobo não sai do streaming).
  - Câmera do J1 parcialmente tapada.
  - Celular real e servidor publicado.
- **Evidências** (`review_queda_lateral/`): `Queda_lateral_corrigida_2clientes.mp4` (50 s) e `prancha_queda_lateral_corrigida_2clientes.jpg`.


#### Finalização/poupar em multiplayer (29/11/2026; place salvo v162; LOTE NÃO APROVADO: a finalização em PvP não cabe nas quedas de 1,5 s / 0,75 s)
- **Escopo:** só o place isolado Testes-loboancestral, a partir da v158. Backup `ServerStorage.Backup_Finalizacao_v158_2026-11-29`.
- **Clipes:** `K.finalizar` usa `Rosnar`, `Hab_MordidaFlancoLado` (caído de lado) e `Hab_MordidaFlanco` (sobre o peito). Os 3 foram publicados (lote 6 do `MANIFESTO.md`, 31 ids). `ClipesPublicadosLobo` hash 222241560.
- **Erro real encontrado (sincronismo/encaixe):**
  - No servidor real os ossos ficam em **repouso**; a animação só roda nos clientes. O Play de 1 jogador escondia isso.
  - Resultado: o servidor via o lobo derrubado "em pé". Flanco, boca e patas eram medidos no lugar errado, e a finalização falhava ("boca a 3,60 da barriga").
- **Menor correção local (só o kit do lobo):**
  1. `LoboKit_Servidor`: `posOsso(m, osso)` calcula o osso pela pose que o lobo mostra, a partir dos dados do clipe (o mesmo cálculo do cavaleiro). Usa `L.poseServidor`: caído = `CaidoLado` quadro 0; atacante mordendo = clipe da mordida no tempo atual. Sem pose registrada, usa o osso como antes. Substitui `TransformedWorldCFrame` nas medidas de flanco, boca, patas e contato; a pose é limpa ao soltar, cancelar, terminar e levantar.
  2. `LoboIA`: o flanco e o tamanho do alvo usam `A.posOsso`. Na aproximação, chegando de costas ou ao longo do corpo (ângulo > 135° a < 2,5 studs do ponto), passa antes pelo ponto de preparo (2,5 studs para fora, andando) e entra de frente, uma vez por queda. Antes a IA travava ("abandonada ... ângulo −128").
  - Hashes: servidor 309992803 (108330 bytes), IA 826644918 (61255 bytes); local = Edit.
  - **Sem mudança:** dano, chance e duração da queda, porte, imunidade, proteção PvP e desfechos.
- **Teste:** sessão nova, 2 clientes reais, sem emulador. Os casos forçados aparecem marcados no rótulo do vídeo ("FORCADO" / "forcada por derrubar").

| Caso | Como | Resultado |
|---|---|---|
| NE lado E | queda forçada (`derrubar`); decisão, aproximação e mordida **naturais** da IA selvagem contra o lobo do Player2 (30%) | FINALIZAR ("ameaça 0,30, sozinho") → anúncio 316,96 → contato 318,39 → solta 319,74 → **RETIRADA** (vida mantida, Incapacitado) |
| ND lado D | idem | queda 327,18 → anúncio 328,36 → contato 329,79 → solta 331,14 → **RETIRADA** |
| F0 | ordem forçada (lobo do Player1) | RETIRADA |
| C1 alvo levantando | forçado | cancela "alvo levantou", sem dano |
| C2b contato perdido | alvo deslocado na mordida (forçado) | cancela "perdeu o contato com a barriga (2,90)" |
| C3 atacante interrompido | atacante ferido na mordida | "lobo ferido: soltou" |
| C6 proteção PvP | PvP desligado | "alvo protegido (PvP desligado)" |
| C8 humano | ordem forçada | recusada: "humano não é finalizável" |
| C9 alvo selvagem | ordem forçada | morte (Vida 0, Estado Morto, fica CaidoLado E) |
| P1 poupar | `DecisaoQueda=poupar` forçada | Vigiar, alvo levanta (Livre) |
| Poupar natural | IA | POUPAR "alvo não lutou com o lobo" |
| P2 alvo forte | IA, vida 100% | APROVEITA "alvo ainda forte (100% > 35%)", sem finalizar |
| Lobo de jogador sem ordem | — | nunca finaliza sozinho (só com a ordem do dono) |

- **Medidas nos 2 clientes (NE e ND):**
  - Rosnar L 2,4 e Hab_MordidaFlancoLado L 2,6 desde a 1ª amostra; nenhuma amostra com Length 0; peso 1,0.
  - `Contato`/`Solta`: P1 318,39/319,78 e 329,78/331,15; P2 318,40/319,77 e 329,80/331,17.
  - Boca→barriga (cápsula) −0,06 a −0,04 nos dois clientes.
  - Patas do atacante derivam ≤ 0,002. Pivô do alvo 0,000.
  - Sem congelamento, dano tardio ou estado preso.
- **Tempo em PvP (FALHA — não corrigida, por pedido):** queda de golpe real com o sorteio forçado; ordem do dono no 1º instante livre (+0,57 s).

| Queda | Duração | Resultado |
|---|---|---|
| T1 1ª PvP | 1,5 s | FALHA "alvo levantou (no bote)" |
| T2 2ª PvP | 0,75 s | FALHA "alvo levantou" |
| T3 alvo enfraquecido (30%) | 2,73 s | sucesso (boca 0,54) → RETIRADA |

  - Medido em NE/ND: queda → anúncio 1,2–2,1 s (inclui o tombo de 1,1 s e a aproximação) e anúncio → `Contato` 1,43 s. Somado, passa de 2,6 s: não cabe em 1,5 s nem em 0,75 s. Só o alvo enfraquecido (+2,5 s × porte, metade em PvP) dá tempo.
  - **Proposta separada (aguarda decisão; nada aplicado):**
    - (a) aceitar: em PvP só se finaliza alvo enfraquecido (a regra já dá a queda longa);
    - (b) anúncio mais curto em PvP (ex.: rosnado parcial durante a aproximação);
    - (c) a ordem do dono "arma" a finalização durante o golpe que derruba.
  - Nenhuma delas prolonga o controle.
- **Pendente:**
  - 3º jogador entrando durante a finalização (não tentado);
  - celular real e servidor publicado;
  - refúgio da retirada (simulado);
  - duelo de IA × IA com rolagem normal até a finalização (as quedas desta sessão foram forçadas por `derrubar`; a decisão, a aproximação e a mordida foram naturais).
- **Evidências** (`montaria/clipes_publicados/review_finalizacao/`):
  - `Finalizacao_2clientes.mp4`: NE, ND, T1, T2 e T3 em tempo real, mais NE/ND a 0,25×, lado a lado e sincronizados pela hora do servidor;
  - `prancha_finalizacao_2clientes.jpg`: queda → caído → aproximação → rosnado → contato → sacudidas → solta, com o Blender `fin_lateral_r1`, o Studio de 1 jogador e a referência oficial.

#### Finalização em PvP só com alvo enfraquecido — opção (a) (29/11/2026; escolhida pelo usuário; place salvo v163; sem commit)
- **Regra:** em PvP (lobo de jogador contra criatura de outro jogador), `K.finalizar` só aceita alvo com vida ≤ 35% (`finalizar.vidaAlvoMax`). Acima disso recusa logo, sem rosnar: "PvP: so alvo enfraquecido (vida X% > 35%)".
  - Motivo: a queda PvP de alvo forte (1,5 / 0,75 s) não dá tempo para a finalização. A do enfraquecido (2,73 s) dá.
  - Nada prolonga o controle.
- **Código:** `LoboKit_Servidor`, dentro de `pode("inicio")`, depois da checagem de proteção. Hash 356596374 (109018 bytes); local = Edit.
- **Backup:** `ServerStorage.Backup_FinPvP_v162_2026-11-29`.
- **Sem mudança:** PvE (lobo selvagem ou alvo selvagem), duração/chance da queda, imunidade, proteção PvP, dano e desfechos.
- **Teste:** Play de 1 jogador, ordens pelo gancho; a regra é só do servidor.

| Caso | Resultado |
|---|---|
| PvP, alvo 100%, caído | recusa "PvP: so alvo enfraquecido (vida 100% > 35%)", sem anúncio |
| PvP, alvo 30% (queda 2,75 s) | aceita → RETIRADA (vida 120 mantida, Incapacitado) |
| PvE: lobo do jogador × alvo selvagem 100% | aceita → morte (igual antes) |
| PvE: lobo selvagem × criatura de jogador 100% | aceita → RETIRADA (regra nova não se aplica; a IA já só decide finalizar enfraquecido) |

- **Pendente:**
  - O jogador ainda não tem botão ou comando de "finalizar": a ordem do dono existe só pelo gancho de teste. Por isso o aviso da recusa não aparece na tela.
  - Confirmação com 2 clientes não refeita (a regra não mexe em animação).

#### Finalização: duelo de IA com sorteio normal + entrada de jogador (29/11/2026; sessão nova com 3 clientes + Player4; place v163 sem mudança; nenhum arquivo do jogo alterado)
- **Sessão:** servidor local novo (código v163, hash 356596374), Player1–3 desde o início e Player4 adicionado durante o teste. Ferramentas temporárias: monitor de log no servidor, amostrador e câmera nos clientes, laço de teste. Tudo ficou só na sessão e foi removido; o Edit não foi tocado.
- **Duelo IA × IA (lobos sem dono, IA estratégica).** Só a vida inicial de B foi ajustada (150 ou 140/400); quedas e decisões ficaram livres.

| Caso | Natural? | Resultado |
|---|---|---|
| A cai 3× pelo sorteio (vida 91/79/93%) | sim | APROVEITA "alvo ainda forte", sem finalizar; A levanta e a luta segue |
| B (31%) cai pelo sorteio (Investida) — D2 | sim | FINALIZAR → **abandonada**: "levanta em 1,3 s (precisa 1,5; dist 7,0; ângulo 101)" → Vigiar → "levantou: retoma a luta (poupado)" |
| B (28%) cai pelo sorteio (Investida) — D3 | sim | FINALIZAR → anúncio 133,63 → contato 134,98 (boca −0,04) → segurou 1,4 s (−0,06 a −0,04; alvo 0,00) → morte do selvagem 136,36. Queda→mordida **4,75 s** em queda de 5,4 s |
| D1: B morre por golpes normais | sim | morreu antes de qualquer queda (3 Investidas sem derrubar) |
| R1, R4: queda forçada (`derrubar`) | decisão/aproximação/mordida naturais | morte; queda→mordida 5,0 s e 4,55 s |
| R3: queda forçada com B em Recuar | decisão natural | POUPAR "alvo já estava fugindo (Recuar): deixa ir" → Vigiar sem morder → retoma quando levanta |
| R2 | — | descartado: B já estava morto (erro do script de teste) |

- **Nos 3 clientes (D3 natural e R4):**
  - QuedaLado, CaidoLado, Rosnar e Hab_MordidaFlancoLado com os IDs publicados, Length > 0 desde a 1ª amostra, nenhuma amostra com Length 0, peso 1,0;
  - Contato/Sacudida/Solta iguais nos 3 (±0,03 s);
  - pivô do alvo e do atacante 0,000 durante a mordida.
- **Player4 entrando:** adicionado durante um laço **forçado** (46 ciclos: queda por `derrubar` + ordem do dono, alvo selvagem → morte).
  - O amostrador só pôde ser ligado no Player4 ~1 min depois da entrada: o LocalScript criado durante a sessão não roda no cliente, então não há medição do 1º quadro.
  - Ao ligar, o Player4 já via a faixa do caído em andamento (CaidoLadoD, L 4,0, posição 3,03, peso 1).
  - Nos 3 ciclos seguintes, os 4 clientes tiveram as mesmas faixas e marcadores (±0,03 s) e 0 amostras com Length 0.
  - **Pendente:** medir a partir do 1º quadro de quem entra (precisa de um LocalScript instalado no Edit antes da sessão).
- **Falha natural (não corrigida; proposta separada):** depois de uma Investida o atacante passa do alvo, faz uma volta larga trotando e chega ao flanco de costas. No D2 gastou a queda inteira. No R1 e no R4 chegou com 0,5–0,9 s de folga.
  - Propostas:
    - (a) depois da Investida, virar no lugar (VirarE/D) antes de ir ao flanco;
    - (b) ir ao ponto de preparo pelo lado em que já está, sem a volta larga;
    - (c) a IA só decide finalizar se a estimativa de tempo incluir o giro.
  - Nenhuma mexe na duração da queda.
- **Pendente (geral):**
  - medição do 1º quadro de quem entra;
  - lado do dono do alvo em PvP com dois jogadores reais (já coberto no lote anterior pelo gancho);
  - celular real e servidor publicado;
  - refúgio da retirada.
- **Evidências** (`montaria/clipes_publicados/review_finalizacao/`):
  - `Finalizacao_duelo_3clientes_entrada.mp4`: D1 aproveita, D2 abandonada, R3 poupar, R4 finalização, laço com o Player4 em 2×2; câmera lenta do R4 e do D2;
  - `prancha_R4_3clientes.jpg`: queda → caído → aproximação → rosnado → contato → sacudidas → solta nos 3 clientes, com o Blender r1, o Studio de 1 jogador e a referência oficial.
  - O D3 natural bem-sucedido não tem vídeo (aconteceu entre duas capturas); está provado por log e pelos 3 clientes.

#### Opção (a) "virar no lugar" após a Investida — testada e REVERTIDA (30/11/2026; place segue v163, nada salvo)
- **Pedido:** o usuário escolheu a opção (a) para a falha natural do D2 (depois da Investida o atacante chega tarde ao flanco).
- **Reprodução em Play** (lobo de IA × alvo sem IA que o atacou; queda forçada por `derrubar`; decisão e aproximação naturais), com rastreio de 0,2 s. Dois gargalos:
  1. um `VirarE/D` de alerta a 1× (2,4 s por 90°) já em curso quando a IA decide finalizar;
  2. a chegada de lado ao ponto do flanco: andando, o lobo gira só 30°/s e orbita o ponto até o alvo levantar ("abandonada ... dist 2,4–2,9, ângulo −96 a −145").
  - Também: com o atacante a ~8 studs, o caído tomba para o outro lado ("pernas batem" no atacante, regra existente), e a barriga fica longe dele.
- **Implementação testada** (kit do lobo):
  - parte 1: ponto atrás (> 100°) e longe (> 3 studs) → `VirarE/D` a 2,2× (ritmo da montaria), até 2 giros; giro lento em curso acelerado para 2,2× ao decidir finalizar;
  - parte 2: perto do ponto (≤ 3) e > 90° fora do flanco → giro a 2,2×.
- **Resultados:**
  - a parte 2 piorou: disparou no caso de frente (anúncio +1,47 → +3,26 s) e, quando ajudava, chegava tarde. Removida.
  - A/B da parte 1 com os mesmos 10 arranjos, em sequência:

| | Finalizou | Anúncio médio (sucessos) |
|---|---|---|
| Com o giro rápido | 8/10 | ~2,98 s |
| Sem (= v163) | 9/10 | ~2,90 s |

- **Conclusão:** a opção (a) não melhora de forma mensurável; a variação entre ensaios é maior que o efeito. Edit e arquivos locais restaurados (hashes 356596374 / 826644918 / 643280239); backup temporário removido; place não salvo.
- **Próxima proposta (aguarda decisão):** atacar o gargalo real, a chegada de lado. Opções:
  - (b) ir a um ponto de preparo alinhado ao flanco (curto, só quando a direção de chegada passa de ~60° da perpendicular), para entrar de frente;
  - (c) incluir na estimativa de tempo da decisão o ângulo de chegada, para poupar em vez de começar algo que não cabe.
  - Medir com o mesmo A/B (10+ arranjos, repetido).

#### Opção (b) "entrar pela linha do flanco" — testada e REVERTIDA (30/11/2026; place segue v163, nada salvo)
- **Implementação testada** (`LoboIA`, ramo de aproximação direta; config `linhaGanho/linhaLat/linhaMax`): em vez de mirar o ponto do flanco, o lobo mira um ponto-guia na linha de entrada, para fora do flanco a lateral × 0,8 (até 3 studs). O ponto escorrega até o flanco conforme o lobo se alinha. `linhaGanho = 0` reproduz a v163.
- **A/B em Play, mesma sessão de PC, os mesmos 10 arranjos × 2:**

| | Finalizou | Falhas |
|---|---|---|
| (b) linha do flanco | **11/20** | arranjos 3, 7, 8, 11, 12 (abandonadas a 2,8–5,6 studs) |
| v163 (`linhaGanho = 0`) | **14/20** | arranjos 8, 9 e 12, nas 2 repetições |

- **Conclusão:** a (b) alonga o caminho e piora. Revertida (Edit e arquivos com os hashes da v163; backup temporário removido).
- **Linha de base registrada:** com a queda forçada pelo gancho e o alvo sem IA, a v163 finaliza ~70% dos arranjos de teste. Falha sempre nos mesmos (alvo perpendicular ou atacante de lado a 10–13 studs). Duelos naturais desta semana: 1 finalização natural ok, 1 abandonada.
- **Próxima proposta (aguarda decisão):** (c) incluir na estimativa de tempo da decisão o caminho real até o flanco (ângulo de chegada e lado). Nos arranjos que não cabem, a IA decide POUPAR desde o início (decisão legível) em vez de começar e abandonar. Não aumenta as finalizações, mas elimina as tentativas abandonadas.

#### Opção (c) "a decisão estima o caminho real" — INSTALADA e testada em Play (30/11/2026; place salvo v171; sem commit; aguarda avaliação)
- **Pedido:** opção (c) escolhida pelo usuário depois de (a) e (b) não melhorarem.
- **Backup:** `ServerStorage.Backup_Caminho_v163_2026-11-30` (servidor + IA + config da v163).
- **`LoboIA`:** ao escolher o flanco (no mesmo instante da decisão FINALIZAR), estima o tempo do caminho real e compara com o tempo até o caído levantar (+ `caminhoMargem`). Se não cabe, a IA **poupa logo**: "QUEDA de X -> POUPAR (revisto ao escolher o flanco): caminho até o flanco não cabe (7,1 s > 5,0 s)". Ela rosna, vigia, não morde e retoma a luta quando o alvo levanta.
  - O tempo estimado soma:
    - o contorno pela cabeça ou cauda, quando o atacante está do lado das costas;
    - os giros trotando (110°/s);
    - o trajeto trotando (7,67 studs/s) e os últimos 2,5 studs andando;
    - o alinhamento com a barriga além de 45° (30°/s);
    - o anúncio, o contato e a folga.
  - A estimativa sai sempre no log, para calibração.
- **`ConfigKitLobo` (estilo):** `caminhoPoupa = true`, `caminhoTolAng = 45`, `caminhoFolga = 0.3`, `caminhoMargem = 1.8` (calibrada com 20 ensaios: abandonadas a ≥ +1,98 s; sucessos a ≤ +1,67 s).
- **Hashes:** servidor 356596374 (sem mudança), IA 889159934 (63761 bytes), config 128694395 (17521 bytes); local = Edit.
- **Sem mudança:** queda (chance, duração, lado), dano, porte, imunidade, proteção PvP, desfechos, clipes e o caminho em si.
- **A/B em Play** (os mesmos 10 arranjos × 2; queda forçada pelo gancho; decisão e aproximação naturais):

| | Finalizou | Poupou desde o início | Abandonou no meio |
|---|---|---|---|
| v163 (estimativa só no log) | 14/20 | 0 | 6/20 |
| (c) ligada | 13/20 | 6/20 (todos os previstos) | 1/20 (arranjo 9, que finalizou nas outras 3 rodadas) |

- **Limites:**
  - a estimativa é pessimista (daí a margem) e foi calibrada só nestes 20 ensaios: [A TESTAR] em duelos naturais e com outros portes;
  - não aumenta o número de finalizações;
  - 1 abandono por variação continua possível;
  - Play de 1 jogador; a mudança é só lógica do servidor (o poupar usa o Rosnar publicado), mas a confirmação com 2 clientes não foi refeita.

#### Opção (c) com 2 clientes reais (30/11/2026; sessão nova, servidor local v171; nada alterado no jogo)
- **Sessão:** IA com o hash da v171 (889159934); Player1 e Player2, sem emulador (1096×839, sem toque). Câmera, rótulo e amostradores temporários só na sessão, removidos depois.
- **Casos** (queda forçada por `derrubar`; decisão, estimativa e aproximação naturais da IA):

| Caso | Estimativa × tempo restante | Resultado |
|---|---|---|
| C1 alvo selvagem, de frente | 3,06 × 5,08 s: cabe | anúncio → mordida (boca −0,04) → morte |
| C2 alvo selvagem, atravessado | 7,96 × 5,00 s: não cabe (contorna) | POUPA no mesmo instante: rosna, vigia, não morde; alvo levanta; "retoma a luta (poupado)" |
| C3 diagonal | 4,83 × 5,15 s: cabe | finaliza (morte) |
| C4 de lado | 7,13 × 5,03 s: não cabe | POUPA desde o início |
| C5 alvo = lobo do Player2 | 3,06 × 4,97 s: cabe | finaliza → RETIRADA + Incapacitado, vida 119 mantida (refúgio pendente) |
| C6 alvo = lobo do Player2, atravessado | 7,96 × 5,40 s: não cabe | POUPA; levanta; luta normal depois |

- **Nos 2 clientes:**
  - QuedaLadoD, CaidoLadoD, Rosnar, Hab_MordidaFlancoLado e LevantarLadoD com os IDs publicados e Length correto desde o 1º uso, sem amostras com Length 0;
  - inícios e Contato/Solta iguais (±0,03 s);
  - nos casos de poupar, o Rosnar começa ~0,5 s depois da queda, não há faixa de mordida e o alvo toca LevantarLadoD nos dois clientes.
- **Evidência:** `montaria/clipes_publicados/review_finalizacao/Finalizacao_c_poupar_cedo_2clientes.mp4` (C1–C6 em tempo real lado a lado, mais C2 e C5 a 0,5×).
- **Pendente:**
  - margem calibrada só em ensaios forçados: [A TESTAR] em duelos naturais e com outros portes;
  - celular real e servidor publicado;
  - refúgio da retirada.
- **30/11/2026: APROVADO pelo usuário** ("Aprovar e commitar"): finalização em multiplayer com a opção (c) (place v171). Commit só dos arquivos do Lobo Ancestral; sem push.

#### Finalizar por comando do dono — decisões do usuário (30/11/2026; proposta aguardando "pode seguir")
- **Pedido:** o dono escolhe finalizar um alvo caído por um controle visível, sem o gancho de teste. Não agir = poupar. O lobo do dono nunca finaliza sozinho.
- **M0 (só leitura):**
  - o kit não tem botão de toque nem mapeamento de controle;
  - a trava T só pega humanoides da pasta `Alvos`;
  - a ordem do dono (gancho) só funciona com o lobo já no flanco, porque a aproximação existe só na IA;
  - a tecla G está livre (kit usa T/Z/X/C/V/B; montaria usa E/Espaço/Ctrl);
  - `K.pedido` já valida o dono, e o `PedidoKit` tem limite de spam de 0,1 s.
- **Decisões (30/11):**
  1. **Aproximação curta automática:** o botão aparece com o lobo a até ~10 studs do caído. Ao apertar, o servidor leva o lobo até o flanco (como a IA), e o dono perde o controle por ~1–2 s. Se o caminho não couber na queda, recusa com motivo.
  2. **Montado e a pé:** montado, o cavaleiro fica na sela; a montaria fica travada durante a sequência e volta ao fim.
  3. **Alvo:** marca automaticamente o caído mais à frente do lobo (contorno); T passa a incluir caídos e alterna entre eles.
  4. **Controle:** botão **Y** (escrito no botão da tela); teclado **G**; toque: botão contextual.
- **"Pode seguir" do usuário em 01/12.**

#### Finalizar por comando do dono — implementado e testado (01/12/2026; place salvo v176; sem commit; aguarda avaliação)
- **Backup:** `ServerStorage.Backup_OrdemFinalizar_v171_2026-12-01` (servidor + IA + montaria + config + cliente da v171).
- **Servidor (`LoboKit_Servidor`):**
  - as condições da finalização viram uma função só, `podeFinalizar` (`K.podeFinalizar`), usada por `K.finalizar` e pela ordem. A fase `"ordem"` confere humano, caído no prazo, proteção (PvP desligado, aliado, mesmo dono, zona segura), PvP só ≤ 35% e linha de visão, sem alcance/cone (o lobo ainda vai ao flanco);
  - nova ação `Finalizar` no `PedidoKit` → `K.ordemFinalizar`. Confere lobo livre (nem habilidade, giro, básico ou transição da montaria), alvo (Model no workspace, não o próprio, válido) e alcance da ordem até a superfície (`finalizar.ordemAlcance = 10` [PROVISÓRIO]);
  - "seguir o dono" pausa durante a ordem;
  - a IA ganha `avisar` (resposta ao dono no fim) e `ultimaFinalizacao`.
- **IA (`LoboIA`):** modo temporário `I.ordem` (`M.ordemFinalizar`), que usa o mesmo ramo `decidirQueda` (flanco, estimativa do caminho, contorno, encaixe e `A.finalizar`). Não decide combate nem troca de alvo. Encerra e devolve o lobo ao dono ao concluir, ser recusada/cancelada, o alvo levantar ou o lobo ser interrompido (timeout 9 s). O primeiro passo roda no próprio pedido: se não cabe, recusa na hora, sem rosnar nem mover. Ajustes **só para a ordem do dono** (a IA da v171 não muda):
  1. a silhueta do caído não barra o passo (barrava e disparava o giro lento de 2,4 s);
  2. último trecho **reto andando** até o ponto do flanco quando perto (≤ 3,5 studs) e de frente (≤ 45°); andando em curva ele passava do ponto e orbitava;
  3. o dono a pé não conta como "parede" no lado da barriga (falha achada no duelo natural);
  4. as recusas por flanco levam o motivo real (antes, "ordem do dono").
- **Montaria (`LoboMontaria`):** o passo da montaria pausa durante a ordem; o cavaleiro fica na sela.
- **Config:** `finalizar.ordemAlcance = 10`.
- **Cliente (`LoboKit_Cliente`):**
  - contorno no caído mais à frente do lobo (até 15 studs pivô a pivô): **laranja** = pode finalizar; **cinza** = caído, mas não (rótulo com o motivo: forte demais > 35% em PvP, PvP desligado, aliado, o próprio animal, montaria em transição);
  - botão **FINALIZAR [G / Y]** (176×64) acima dos botões de toque da montaria;
  - teclado **G**, controle **Y**, toque/clique no botão; **T** alterna entre caídos;
  - aviso curto com a resposta do servidor; debounce de 1 s; "Finalizando…" enquanto dura.
  - O cliente só pede; o servidor decide.
- **Hashes (local = Edit, v176):** servidor 1096723, IA 600738857, montaria 337179567, config 242330549, cliente 958384127.
- **Sem mudança:** dano, chance/duração da queda, porte, imunidade, proteção PvP, desfechos, refúgio, os 31 clipes e a decisão da IA selvagem.
- **Testes em Play de 1 jogador** (entradas reais pelo Studio: tecla G, `ButtonY`, clique no botão, montado):
  - bateria de 10 arranjos pelo caminho do pedido remoto: 3 recusas imediatas ("não cabe"), 5 finalizações, 2 encerradas sem dano;
  - recusas conferidas: PvP 36%, PvP desligado, aliado, mesmo dono, humano, alvo já levantado, pedido repetido (1 aceito, 2 "já em curso", 1 rosnado);
  - PvP 35%/30% (queda 2,75 s): RETIRADA com o pedido a +0,4 s; a +1,5 s recusa "não chega antes de levantar".
- **Teste com 2 clientes reais** (servidor local, sem emulador; cada jogador dono de um lobo; quedas forçadas por `derrubar` e rotuladas):

| Caso | Entrada real | Resultado |
|---|---|---|
| O1 selvagem | G | botão a +0,14 s da queda → "aproximando" → "Finalizando…" → morte |
| O2 PvP 36% | G | rótulo cinza "forte demais (36% > 35%)"; aviso local, nada enviado |
| O2b PvP 36% | pedido forjado (rotulado) | servidor recusa em 40 ms ("só alvo enfraquecido"); motivo na tela do dono |
| O3 PvP 35% | G | RETIRADA do lobo do Player2 (vida 140 mantida; humanos 100) |
| O4 PvP 30% | Y do controle | RETIRADA (lado E) |
| O5 poupar | nenhuma | levanta em 2,75 s, sem mordida |
| O6 tardio (+1,8 s) | G | recusa "não chega antes de levantar (0,8 s)", sem rosnar |
| O7 PvP desligado | G | rótulo cinza + aviso "PvP desligado" |
| O8 dois caídos | T + G | T troca para o 2º; só ele é finalizado |
| O9 G G G | G ×3 | 1 pedido, 1 sequência |
| O10 lobo do Player2 | clique no botão (Player2) | finaliza o selvagem |
| O11 atacante derrubado no rosnado | G | "CANCELADA: derrubado durante a finalização (sem dano)"; nada preso |
| O12 montado | G (montar pelo prompt, intervenção) | finaliza com o cavaleiro na sela; montaria volta (W: 8,6 studs) |
| D2 duelo PvP, sorteio normal | C (Investida) + G | queda natural; recusa "caminho não cabe (6,3 s > 1,7 s)" |
| D3 duelo PvE, sorteio normal | C + G | queda natural; flanco achado (correção do dono); recusa "caminho não cabe (6,3 s > 4,4 s)" |
| R1 regressão v176 | G, dono a pé ao lado | morte (boca −0,04) |

- **Nos 2 clientes:** mesmos IDs (Rosnar 2,4 s, Hab_MordidaFlancoLado 2,6 s), 0 amostras com Length 0 (~7.100 + ~4.360 por cliente), Contato/Solta iguais ±0,03 s. Servidor: boca −0,06 a −0,04 e alvo 0,00 em todas as mordidas. O dono do alvo não recebe botão; vê a mesma animação.
- **Limitações (propostas separadas, nada aplicado):**
  1. **Depois da Investida** o atacante passa do alvo (chegada ~110°), e a finalização quase nunca cabe, nem na queda PvE de 5,5 s (6,3 s estimados). Propostas:
     - (a) ao fim da Investida que derruba, frear ao lado do flanco;
     - (b) a estimativa da ordem usa a margem calibrada da IA (+1,8 s), e o D3 ficou a +1,95 s; calibrar uma margem própria para a ordem com mais ensaios.
  2. **PvP enfraquecido (2,75 s):** o dono tem ~1 s depois da queda e precisa já estar perto e de frente. Sem alongar o controle, só melhora com (a).
  3. Montar no teste usou `InputHoldBegin` no prompt (intervenção); a ordem em si foi sempre por entrada real.
  4. Toque real só como clique de mouse no botão; o emulador de toque e o celular físico não foram testados. Servidor publicado e refúgio da retirada pendentes.
- **Evidências** (`montaria/clipes_publicados/review_finalizacao/`):
  - `Finalizar_ordem_do_dono_2clientes.mp4`: O1–O12, D2, D3 e R1 em tempo real lado a lado, mais O3 e R1 a 0,5×;
  - `prancha_ordem_O3_PvP_2clientes.jpg`: queda → caído → comando → rosnado → contato → sacudidas → retirada nos 2 clientes, com as referências.

#### Passo lateral após a Investida (opção (a)) — testado e REVERTIDO (02/12/2026; place segue v176)
- **Decisões do usuário (02/12):** passo lateral automático de ~0,6 s quando a Investida derruba; só para o lobo do jogador. "Pode seguir" dado.
- **Correção do diagnóstico:** a Investida **não passa do alvo**: ela para no contato (`parado` ao morder). O problema dos duelos D2/D3 é o **golpe de frente**: o alvo cai de lado com o corpo na linha do golpe, e o ponto da barriga fica ao lado do corpo, a ~11 studs do atacante, que olha para a cabeça do caído.
- **Implementação testada:**
  - escolha do flanco extraída sem mudança para `escolherFlanco` + `M.flancoDe`;
  - na Investida do lobo do dono que derruba: 2 studs em direção ao ponto da barriga + giro de até 90° para ficar de frente para ela, em 0,6 s.
- **Resultado (Play, Investida real com C, queda forçada por `forcarControle`, G real):**

| Golpe | Passo lateral | Estimativa da ordem | Resultado |
|---|---|---|---|
| De frente (alvo olhando o atacante) | 2,0 studs, giro 83° | 6,86 s (antes 6,3 s) | recusa "não cabe" (piorou: de frente para a barriga, fica de lado para o caminho) |
| De lado (alvo atravessado) | 2,0 studs, giro −4° | 2,42 s | finaliza (morte; boca −0,04), mas nesse ângulo já cabia antes |

- **Conclusão:** do tamanho combinado, o passo lateral não resolve o golpe de frente e pode piorar. Revertido: Edit e arquivos locais com os hashes da v176 (servidor 1096723, IA 600738857, config 242330549); backup temporário removido.
- **Opções para decisão:**
  1. reposicionamento maior só no golpe de frente: um contorno automático de ~1 s até o lado da barriga, que muda mais o jeito da Investida;
  2. margem própria da ordem (b): deixar a ordem tentar caminhos mais longos e medir quantas terminam;
  3. aceitar: golpe de frente derruba, mas não dá para finalizar na mesma queda (o dono pode poupar ou continuar lutando).

#### Margem própria da ordem Finalizar (opção (b)) — instalada e testada (02/12/2026; place v179, sem commit)
- **Mudança:** só a ordem do dono usa `Controle.estilo.caminhoMargemOrdem = 2.3` na estimativa do caminho até o flanco; a IA sozinha continua com `caminhoMargem = 1.8`. Nenhuma outra regra mudou (dano, queda, PvP, 35%, checagem de meio de caminho "precisa X s").
- **Calibração (Play, 1 cliente, Investida real com C, G real; queda FORÇADA por `forcarControle`; alvo selvagem 30%):**

| Margem | Caso | Queda restante na ordem | Estimativa | Resultado |
|---|---|---|---|---|
| 99 (aberta) | de frente | 3,82 s | 6,36 s | termina (mordida 3,3 s após a ordem) |
| 99 | oblíquo 60° / 120° | 3,90 / 3,93 s | 5,03 / 5,09 s | terminam (2/2) |
| 99 | PvP de frente | 1,57 s | 6,37 s | começa e abandona 0,2 s depois |
| 2,7 | de frente, G tardio | 3,78–3,80 s | 6,37 s | 1 termina, 3 abandonam a ~3,7 studs (faltou 0,1 s) |
| 2,7 | de frente, G rápido | 4,25 s | 6,37 s | terminam (2/2) |
| **2,3** | de frente, G tardio | 3,73 s | 6,37 s | **recusa no pedido** ("caminho até o flanco não cabe (6,4 s > 3,7 s)") |
| **2,3** | de frente, G rápido | 4,32 s | 6,37 s | **termina** (mordida 3,5 s após a ordem, boca −0,04) |
| **2,3** | PvP de frente, G rápido | 1,50 s | 6,37 s | **recusa no pedido** (antes começava e abandonava) |

- **Leitura:** no golpe de frente, a ordem termina quando chega com ~4,1 s ou mais de queda (G apertado até ~1,3 s depois da queda no PvE); com menos, recusa logo, sem andar e desistir. No PvP o golpe de frente segue sem caber (queda curta), agora recusado no pedido. Esquiva passiva sorteada anulou 2 ensaios (descartados).
- **Confirmação com 2 clientes reais (02/12, servidor local Player1 + Player2, v179 conferida no servidor; C e G reais no cliente do Player1):**

| Caso | Queda | Resultado |
|---|---|---|
| E1 PvE de frente, G logo (4,28 s restantes) | FORÇADA | aceita, anuncia, morde (boca −0,04), morte; o Player2 vê o alvo morto |
| E2 PvE de frente, G tarde (3,78 s) | FORÇADA | recusa no pedido; HUD do Player1 mostra "Recusado: caminho até o flanco não cabe (6,4 s > 3,8 s)" |
| E3 duelo PvP, lobo do Player2 a 30% | **sorteio normal** (caiu na 2ª Investida, 2,8 s) | recusa no pedido (6,4 s > 1,5 s); lobo do Player2 levanta com a vida mantida (108) |
| E4 PvP, lobo do Player2 atravessado (de lado) | FORÇADA | **aceita e desiste 0,5 s depois** (estimativa 2,95 s vs 1,69 s + margem) |

- **E4 já ocorria na v176:** com a margem antiga (1,8) a mesma estimativa também passava (2,95 ≤ 3,49). Na queda curta do PvP o anúncio + contato sozinhos já não cabem; uma solução seria não usar margem quando a queda restante é curta (ex.: PvP) — **decisão pendente**, nada mudado.
- Vídeo lado a lado (tempo real + câmera lenta do E1): `BLENDER/Criaturas/Lobo_Ancestral_Ref/montaria/clipes_publicados/review_finalizacao/Finalizar_margem_ordem_2clientes.mp4`. Limitação: a câmera do Player1 deixa o lobo na borda do quadro; o Player2 mostra melhor o PvP.
- Script temporário `TESTE_Util` removido do servidor de teste; nada injetado no Edit.
- **Não testado:** celular/emulador de toque, servidor publicado.
- Hashes: servidor 1096723 (igual v176), IA 408217276, config 39285655. Backup no Edit: `ServerStorage.Backup_MargemOrdem_v176_2026-12-02`.

#### Margem da ordem só com queda restante >= 3 s (correção do PvP de lado) — instalada e testada (02/12/2026; place v180, sem commit)
- **Mudança:** a ordem do dono usa `caminhoMargemOrdem` (2,3) só quando restam `caminhoMargemOrdemMin` (3,0) s ou mais de queda; abaixo disso a margem é 0 (conta exata). A IA sozinha segue com `caminhoMargem` 1,8. Nada mais mudou.
- **Teste com 2 clientes reais (servidor local Player1 + Player2, v180 conferida no servidor; C e G reais no cliente do Player1):**

| Caso | Queda | Antes (v179) | Agora (v180) |
|---|---|---|---|
| F1 PvP, lobo do Player2 de lado, G rápido | FORÇADA | aceitava e desistia 0,5 s depois | **recusa no pedido** ("caminho até o flanco não cabe (3,0 s > 1,7 s)"); lobo do Player2 levanta com a vida mantida |
| F2 PvP de frente, G rápido | FORÇADA (4 sorteios normais seguidos não derrubaram: lento, lento, manca, lento) | recusa no pedido | recusa no pedido (6,4 s > 1,6 s) |
| F3 PvE de frente, G rápido (4,25 s) | FORÇADA | finaliza | **finaliza** (boca −0,04, morte) — PvE sem mudança |

- Vídeo lado a lado: `BLENDER/Criaturas/Lobo_Ancestral_Ref/montaria/clipes_publicados/review_finalizacao/Finalizar_margem_minima_PvP_2clientes.mp4`.
- **Não testado:** PvP com o lobo já no flanco (conta exata cabendo — deve finalizar, não montado), celular/emulador de toque, servidor publicado.
- Hashes: servidor 1096723, IA 935129429, config 968480294. Backup no Edit: `ServerStorage.Backup_MargemMin_v179_2026-12-02`.

#### Botão FINALIZAR no emulador de celular (02/12/2026; v180; nada alterado)
- **Ambiente:** servidor local com 2 jogadores, os dois no emulador **iPhone 16 em retrato** (391×758, inset 58). O toque foi simulado pelo MCP no cliente do Player1. Em todos os casos a queda foi **FORÇADA** (`derrubar`).
- **Resultados:**

| Caso | Resultado |
|---|---|
| C1, a pé, PvE | o toque chega como `Activated` (Touch); o servidor aceita; morte (boca −0,04) |
| C2, a pé, alvo a 14,5 studs | recusa "longe (10.9 > 10 studs)", com aviso no topo e no HUD |
| C3, **montado**, PvE | o toque finaliza com o cavaleiro na sela (fase "montado") |

- **Montaria:** a montagem foi feita pela tecla E, porque o emulador mantém o teclado ligado. O toque no prompt de montar não foi testado.
- **Disposição na tela (retrato):** o FINALIZAR (x 195–371, y 422–486) cabe na tela e não cobre o botão de pular (y 610–680). Montado, fica 24 px acima da fileira Passo/Correr/Pular/Descer (y 510–566).
- **Problemas encontrados (não corrigidos):**
  1. O aviso `AvisoFinalizar` tem 460 px de largura e passa da tela de 391 px. Avisos longos, como "caminho até o flanco não cabe (6,4 s > 3,8 s)", saem cortados.
  2. O botão mostra "[G / Y]" também no toque.
  3. Problemas que já existiam no HUD da montaria em retrato: o botão "Passo" começa em x = −45 (cortado); a legenda "Analógico: mover • …" vai de −124 a 515 e fica sobre o painel de texto do kit; esse painel (y 596–688) cobre a área do analógico.
- **Ferramenta:** no retrato, o toque por `instance_path` cai 58–59 px acima do botão (inset). Para acertar o botão, mirar por coordenada com +59 em Y.
- **Não testado:** PvP por toque (a queda de 2,8 s não coube na latência das ferramentas), celular em paisagem, aparelho físico, servidor publicado.
- Prancha: `BLENDER/Criaturas/Lobo_Ancestral_Ref/montaria/clipes_publicados/review_finalizacao/prancha_finalizar_celular_retrato.jpg`.

#### Tela do celular: montaria 2x2, painel compacto e avisos que cabem na tela (02/12/2026; place v183, sem commit)
- **Decisões do usuário (02/12):**
  - botões da montaria no padrão do Crocodilo: bloco 2×2 no canto inferior direito, acima do botão de pulo do Roblox;
  - painel compacto no topo, só com Vida e Energia; a legenda e as teclas do PC não aparecem no celular;
  - o aviso se adapta à tela e quebra a linha;
  - testar com o celular deitado e em pé.
  - "Pode seguir" dado.
- **Escolha pequena (minha):** o rótulo do botão mostra só a tecla do aparelho em uso: "[G]" no teclado, "[Y]" no controle e nada no toque.
- **O que mudou** (só o cliente: `LoboKit_Cliente` e `LoboMontaria_Cliente`; todos os números são [PROVISÓRIO]):
  - **Toque** (`TouchEnabled` e (sem teclado ou `PreferredInput == Touch`)):
    - Passo, Correr, Pular e Descer com 84×44 cada, em 2×2, com a base 10 px acima do pulo do Roblox (70 ou 120 px, pela regra do Roblox);
    - FINALIZAR (176×56) e o rótulo logo acima do bloco;
    - painel "Vida • Energia" no canto superior esquerdo;
    - aviso do Finalizar no topo (y 92) e aviso da montaria logo abaixo (y 144), com no máximo a largura da tela e até 2 linhas; deitado, os avisos não passam da coluna da direita.
  - **PC e controle:** layout de antes; o botão mostra "[G]" ou "[Y]".
- **Testes** (servidor local + 2 clientes abertos por mim com `StudioTestService:ExecuteMultiplayerTestAsync(2)`; emulador do iPhone 16 e do iPhone 17 Pro; quedas **forçadas**; o aviso da montaria foi injetado pelo servidor só para o teste visual; montar pelo prompt acionado por script):

| Tela | Caso | Resultado |
|---|---|---|
| Em pé 391×758 (v181/v182) | a pé, montado; FINALIZAR, Correr e Descer por toque | finaliza; Correr liga e desliga; Descer desmonta; 0 elementos fora da tela |
| Deitado 733×391 (v182) | a pé e montado (Player2) | finaliza; bloco em x 541–717; **o aviso de 460 px cobria o FINALIZAR** → corrigido na v182 |
| Deitado 750×381 (v182) | pior caso: os 9 elementos ao mesmo tempo | sobra 1 encontro: o painel no topo-centro encostava no rótulo → painel para o topo-esquerdo (v183) |
| **Deitado 750×381 (v183)** | pior caso (recusa longa + aviso da montaria + FINALIZAR + bloco) | **0 sobreposições**, tudo na tela |
| **Em pé 401×778 (v183)** | pior caso | **0 sobreposições**, tudo na tela; toque no FINALIZAR → recusa "caminho até o flanco não cabe (2.8 s > 1.6 s)" |
| Teclado no emulador | — | volta ao layout de PC, "FINALIZAR [G]" |

- Prancha: `BLENDER/Criaturas/Lobo_Ancestral_Ref/montaria/clipes_publicados/review_finalizacao/prancha_tela_celular_antes_depois.jpg`.
- **Limites:**
  - celular físico e servidor publicado não testados;
  - o HUD da montaria é montado quando o jogador monta: se a entrada trocar com ele montado (por exemplo, encaixar um teclado), o layout só muda na próxima montagem;
  - sem o lobo, o painel do Player2 mostra só "Lobo Ancestral" (comportamento que já existia);
  - toque simulado: em pé cai cerca de 60 px acima; deitado, cerca de 60 px à esquerda (iPhone 17 Pro: −62 em X e −20 em Y).
- **Incidente:** com várias sessões abertas, o `start_stop_play` parou o teste do Crocodilo (outro chat) em vez do meu. Depois disso, passei a encerrar só com `EndTest` no meu servidor. Quando abri meu teste com `ExecuteMultiplayerTestAsync`, a sessão do Crocodilo também saiu da lista; não confirmei se foi por isso.
- Hashes: cliente do kit 626251859, cliente da montaria 943925421 (servidor 1096723, IA 935129429 e configuração 968480294 sem mudança). Backup no Edit: `ServerStorage.Backup_TelaCelular_v180_2026-12-02`.

#### Lote de acabamento do HUD móvel (aprovado para execução em 02/12/2026; Edit com toque 48 px, place NÃO salvo, sem commit)
- **Origem:** pedido `DOCS/pedidos/2026-12-02-lobo-ancestral-acabamento-hud-celular-video.md`, enviado pelo Despachante; lote aprovado pelo usuário com "Aprovo".
- **Studio:** reservado com exclusividade em `studio-em-uso.md`. Testes abertos por mim com `ExecuteMultiplayerTestAsync(2)` e encerrados só no meu servidor com `EndTest`. Não usei `start_stop_play`.
- **Mudança (só no cliente; números [PROVISÓRIO]):**
  - `LoboMontaria_Cliente`: botões 84×44 → **84×48**, com 8 px entre eles.
  - `LoboKit_Cliente`: o FINALIZAR sobe 8 px, para ficar acima do bloco mais alto.
  - Edit e arquivos locais iguais: kit 909278268, montaria 221423574.
  - Backup no Edit: `ServerStorage.Backup_ToqueHUD_v183_2026-12-02`.
  - **O place não foi salvo** (o pedido proíbe salvar sem autorização).
- **Testes** (iPhone 17 Pro no emulador; em pé 401×778, deitado 750×381; toque simulado com a mira calibrada: em pé +62 Y, deitado +62 X e +20 Y):

| Item | Em pé | Deitado |
|---|---|---|
| 1 Área de toque | 18 toques em botões (centro e 4 bordas de Passo, Correr e Pular; centro e 2 bordas de Descer) = 18 certos; 7 em vãos ou fora = 0 acionamentos | 16 em botões = 16 certos; 7 em vãos ou fora = 0 |
| 2 Pior caso (9 elementos) | 0 sobreposições, nada fora da tela | 0 sobreposições, nada fora da tela; FINALIZAR em y 51–107 |
| 3 Comandos | analógico arrastado por toque: normal 7,7, Correr 17,6, Passo 3,0 studs/s; Pular = 5 pulos no servidor; Descer desmonta; FINALIZAR montado e a pé → morte | Pular = 5 pulos; Descer (borda de cima) desmonta; FINALIZAR montado e a pé → morte; recusa mostra o motivo |
| Jogador 2 | o cliente vê o alvo "Morto, vida 0" cerca de 4 s depois da ordem | idem |

- **Intervenções do teste:**
  - todas as quedas foram **forçadas** (`derrubar`);
  - aviso da montaria **injetado** pelo servidor (teste visual);
  - **montar pelo prompt acionado por script**. Depois da 2ª descida, isso só voltou a funcionar com 0,2 s de toque.
  - a velocidade com Passo e Correr ligados foi medida só em pé; deitado não foi medida.
- **Vídeo com capítulos:** `BLENDER/Criaturas/Lobo_Ancestral_Ref/montaria/clipes_publicados/review_finalizacao/Lobo_HUD_celular_lote_capitulos.mp4` (2 min 16 s). Capítulos 1–3, mais o 4 (antes×depois em pé e deitado). Script `video_lote_hud.py` na mesma pasta.
- **Limites:**
  - celular físico e servidor publicado **não testados**;
  - a câmera do Jogador 2 nem sempre enquadra o lobo, por isso a visão dele vai em números;
  - o HUD da montaria só muda de layout na próxima montagem.
- **Incidente de uso do PC:** ao trazer o Studio para a frente com `open_application`, uma janela nova e vazia do Roblox Studio foi aberta; eu a fechei (processo iniciado por mim). Girar o emulador foi feito pela interface, com a permissão do usuário.
- **Consultas ao Codex:** nenhuma.

#### Lote A — tela do celular no padrão do Crocodilo (APROVADO pelo usuário em 02/12/2026, todos os itens; place salvo v186; commit abaixo)
- **Decisões do usuário (02/12):**
  - tela igual à do Crocodilo, com os botões à direita;
  - Correr e Passo à direita, **em arco em volta do pulo**;
  - o pulo é o **botão normal do Roblox**;
  - Descer em **pílula no alto à direita**;
  - os poderes ficam para um **lote separado**, no mesmo padrão;
  - a queda do cavaleiro fica para o **Lote B**: só na queda do lobo, o cavaleiro é arremessado (~6 studs) e cai, sem dano, e só remonta quando o lobo levantar. **Não implementado.**
  - Este lote substitui os itens 1 e 2 do lote anterior (bloco 2×2 de 84×48).
- **Mudança (só nos dois scripts de interface; números [PROVISÓRIO]):**
  - **Pulo no toque:** o estado de pulo do personagem fica ligado, para o Roblox mostrar o botão. Montado, o cavaleiro está em PlatformStand e não pula; o `JumpRequest` (toque) manda "pular" para o LOBO, com intervalo mínimo de 0,35 s. No PC, Espaço continua pulando o lobo.
  - **Correr e Passo:** botões redondos de 56 px. O Correr fica a 180° (à esquerda) e o Passo a 120° (na diagonal) do centro do pulo, com raio = metade do pulo + 14 + 28. O realce verde com contorno indica ligado. O espaço logo acima do pulo fica livre para os poderes.
  - **Descer:** pílula de 96×48 em (direita −112, topo +8).
  - **FINALIZAR:** fica acima do arco. O rótulo tem a mesma largura dele (176) e até 2 linhas.
  - **Hashes:** cliente do kit 159800945, cliente da montaria 569896931 (Edit e local iguais). Backup no Edit: `ServerStorage.Backup_LoteA_Tela_2026-12-02`.
- **Testes** (iPhone 17 Pro no emulador; deitado 750×381 dos dois lados do entalhe e em pé 401×778; servidor local + 2 clientes abertos por mim; toque simulado com mira calibrada):

| Item | Deitado | Em pé |
|---|---|---|
| Pulo do Roblox montado | 3 toques (centro e bordas junto do Correr e do Passo) = 3 "PULO montado"; cavaleiro em PlatformStanding, fase "montado" | 3 toques = 3 pulos (+1 na gravação) |
| Correr e Passo | centro e 4 bordas: 10/10; 0 pulos acidentais | 8/8; 0 pulos acidentais |
| Vãos e fora do arco | 4 toques: 0 acionamentos, 0 pulos | 4 toques: 0 acionamentos |
| Velocidade (analógico arrastado por toque) | normal 7,7, Correr 21,1, Passo 3,1 studs/s | — |
| Descer | desmonta; o HUD da montaria some | desmonta; o HUD some |
| A pé | o pulo do Roblox pula o personagem (Jumping, Freefall, Landed); nada vai para o lobo | — |
| Pior caso (9 elementos e o pulo) | 0 sobreposições, nada fora da tela | 0 sobreposições, nada fora da tela |
| FINALIZAR montado e a pé | morte (boca −0,04); o Jogador 2 vê "Morto, vida 0" | idem |

- **Ajuste durante o teste:** com raio de +8, o retângulo do Passo encostava 2 px no do pulo. Passei para +14: o Passo ficou 3 px acima do pulo e o Correr 6 px à esquerda dele.
- **Achado do teste (não é do jogo):** o alvo de teste clonado do lobo montado herdava "CavaleiroUserId/FaseMontaria", e o cliente achava que o jogador continuava montado. O teste agora limpa esses atributos no clone.
- **Intervenções do teste:**
  - quedas FORÇADAS;
  - montar pelo prompt acionado por script;
  - aviso da montaria injetado pelo servidor.
- **Vídeo:** `BLENDER/Criaturas/Lobo_Ancestral_Ref/montaria/clipes_publicados/review_finalizacao/Lobo_HUD_padrao_Crocodilo_loteA.mp4` (2 min 11 s). Capítulos: 1 pulo, 2 Correr/Passo, 3 Descer, 4 FINALIZAR e pior caso, 5 antes×depois com referência do Crocodilo. Script `video_loteA.py`.
- **Limites e riscos:**
  - celular físico e servidor publicado não testados;
  - segurar o pulo repete o pulo do lobo a cada 0,35 s (o servidor ignora no ar);
  - a gravação contínua falhou depois da rotação: o trecho em pé foi regravado numa sessão curta.
- **Incidente:** a sessão de teste do Crocodilo (outro chat) sumiu da lista quando reiniciei o meu teste. Não sei se foi coincidência. Abrir e encerrar com `ExecuteMultiplayerTestAsync`/`EndTest` pode afetar outros testes abertos no Studio.
- **Consultas ao Codex:** nenhuma.

#### Lote B — a queda do lobo arremessa o cavaleiro (APROVADO pelo usuário em 02/12/2026; place salvo v190; commit abaixo)
- **Decisões do usuário (02/12):**
  - vale **só na queda**: manca e lento não derrubam;
  - o cavaleiro é **arremessado e cai**, para o lado de cima do tombo;
  - **sem dano**;
  - **remonta só quando o lobo levantar**.
- **Mudança:**
  - **`LoboMontaria` (servidor):** quando o atributo `Caido` liga num lobo montado (ou em subida), `arremessar` calcula o **ponto de pouso**: 7 studs para o lado de cima (oposto ao `CaidoLado`), no chão. Se houver obstáculo no caminho, o pouso fica antes dele. Depois disso:
    - o servidor desmonta na hora (`desmontar(..., true)`);
    - esconde o botão Montar até o `Caido` desligar ("lobo levantou: Montar liberado");
    - devolve a física do personagem ao cliente (`SetNetworkOwner`);
    - avisa o cliente pelo novo `RemoteEvent Montaria.Arremesso`.
  - **`LoboMontaria_Cliente`:** o cavaleiro faz o voo em arco (0,5 s), tombando até deitar, fica com o corpo mole (`PlatformStand`) por 1 s e levanta sozinho (`GettingUp`). Nada mexe na vida.
  - **Valores [PROVISÓRIO]:** `arremesso_dist` 7, `arremesso_voo` 0,5, `arremesso_chao` 1,0 (padrões no código; podem ir para a `ConfigKitLobo`).
  - **Hashes:** servidor 152605415, cliente da montaria 893541011 (Edit e local iguais). Backup no Edit: `ServerStorage.Backup_LoteB_Arremesso_2026-12-02`.
- **Versões descartadas no teste:**
  - **Velocidade física (h 11/14/10):** o pouso variava de 3 a 8 studs. O cavaleiro caía nas patas do lobo tombado e era arrastado de volta quando ele levantava. Logo depois de soltar a solda, o servidor ainda simulava o personagem como parte do lobo.
  - **Giro do corpo:** fazia o personagem rolar de volta.
- **Testes** (servidor local + 2 clientes no emulador, em pé; versão final):

| Caso | Queda | Resultado |
|---|---|---|
| B1: ataque pela direita | FORÇADA | tomba para a esquerda → pouso 7,0 studs à direita; parado a 6,7; 1,1 s no chão; vida 100→100; Montar desligado no cliente em 25/25 amostras; liberado ao levantar |
| B2: ataque pela esquerda | FORÇADA | tomba para a direita → pouso 7,0 à esquerda; parado a 6,6; 1,08 s no chão; vida 100; Montar desligado em 25/25 |
| B3: Investida do lobo do Jogador 2 | **sorteio normal** (PvP ligado; Investida pedida pelo servidor em nome do Jogador 2) | lento ×3, manca ×1 e imune ×2: o cavaleiro **continua montado**; 7ª tentativa = queda → pouso 6,6 studs, 1,12 s no chão, vida 100; o Jogador 2 vê o lobo sem cavaleiro e o Jogador 1 a 6,6 studs |
| Lobo caído sem cavaleiro | FORÇADA | nada acontece; o servidor continua recusando montar com o lobo caído (regra que já existia) |

- **Achados (não mudados):**
  - com o PvP ligado, uma Investida pelo **flanco** acerta o **cavaleiro** antes do lobo e tira vida dele; pela frente, acerta o lobo. A vida do Jogador 1 foi reposta entre as tentativas, como intervenção de teste;
  - o prompt do lobo de outro jogador aparece na tela (o servidor recusa quem não é o dono).
- **Vídeo:** `BLENDER/Criaturas/Lobo_Ancestral_Ref/montaria/clipes_publicados/review_finalizacao/Lobo_queda_arremessa_cavaleiro_loteB.mp4` (42 s), com os capítulos 1 arremesso (dois lados), 2 Montar bloqueado e 3 só a queda + Jogador 2. Script `video_loteB.py`.
- **Limites:**
  - celular físico e servidor publicado não testados;
  - testado só em chão plano. Com rampa, o pouso usa o chão do ponto de destino; com parede, pousa antes do obstáculo (o código existe, mas não foi testado com parede).
- **Consultas ao Codex:** nenhuma.
- **Correção (decisão do usuário "Corrigir e salvar", 02/12):** com obstáculo no caminho, o pouso fica a (distância até o obstáculo − 1,5), com piso **zero**. Antes, o piso de 2,5 podia pôr o pouso além de uma parede a menos de 4 studs. Servidor 239258551.
  - **Teste com paredes (2 clientes; queda forçada):**
    - parede a 4 studs do lado do lançamento: pouso calculado a 2,5; o cavaleiro chegou no máximo a 2,3 e parou a 1,2;
    - parede a 2 studs de um lado só: a regra da queda tomba o lobo para o lado da parede e o cavaleiro vai para o lado livre (7,0 studs);
    - **paredes dos dois lados** (2 e 2,5 studs; "nenhum lado livre"): pouso calculado a **1,0 stud**; o cavaleiro parou em −0,7, entre as paredes, sem atravessar;
    - vida 100 em todos os casos.
- **Place salvo v190** (Team Create).

### Lote "botões dos poderes no celular" (02/12/2026) — APROVADO pelo usuário (itens 1, 3 e 4 + item 2 refeito em grade); place salvo v196

- **Pedido:** Despachante (`DOCS/pedidos/2026-12-02-lobo-ancestral-botoes-poderes-celular.md`). Lote aprovado pelo usuário em 02/12.
- **Decisões do usuário:**
  - ícones desenhados por código (EditableImage, sem asset);
  - segundo arco em volta do pulo;
  - botões a pé e montado;
  - sem botão Travar;
  - o usuário ligou "Allow Mesh / Image APIs" no place (o EditableImage estava bloqueado).
- **O que mudou** (só o cliente: `LoboKit_Cliente.luau`, hash 821977632, mais o ModuleScript filho `IconesLobo`, gerado por `studio/ui/gerar_icones_lobo.py`):
  - **Botões:** 5 botões redondos de 56 px. Mordida a 70° no arco de dentro (raio do Correr/Passo). Garra a 80°, Investida a 108°, Salto a 136° e Uivo a 164° no arco de fora (raio + 64). Só para o dono e só no toque.
  - **Pedido:** cada botão envia o mesmo pedido da tecla (função única `pedirPoder`; as teclas Z X C V B passam por ela).
  - **Mira do Salto e da Investida pelo botão:** usa o alvo travado; sem alvo, a câmera. Assim é num celular sem mouse. No emulador, o "mouse" é o próprio ponto do toque, e o Salto saía "fora de alcance (5,4)".
  - **Retorno, só de sinais do servidor:**
    - `Energia` apaga o botão;
    - `Recarga_<poder>` escurece o botão e mostra a contagem a partir da gravação;
    - a resposta acende o botão em verde (aceito) ou em vermelho (recusado), com aviso do motivo.
  - **Salto encadeado:** depois do evento `SaltoPouso` (sem cadeia), o botão fica "encadeado" pela `cadeiaJanela`.
  - **FINALIZAR:** em pé, acima do arco de fora; deitado, à esquerda do arco (fora dos 40% do analógico).
- **Testes** (servidor local + 2 clientes; emulador iPhone 17 Pro; toques reais no emulador, salvo onde indicado):
  - **Em pé, a pé:** Mordida, Garra e Uivo (um recusado com "ocupado (Garra)"), recusas com "recarga 12.0s" e "recarga 3.3s" (a contagem do botão marcava 3–4), Investida, Salto e "Recusado: energia" (energia zerada por script).
  - **Montado parado:** as 5 ações foram aceitas.
  - **Montado andando:** Mordida, Garra e Uivo foram aceitos a cerca de 8 studs/s, medido no servidor. A direção foi forçada por `TESTE_MontariaDir`.
  - **Deitado:** Salto, Investida, Salto encadeado (aceito 0,95 s após o pouso) e, montado, Mordida, Garra, Uivo e Investida. O pulo do Roblox ainda pula o lobo (2,6 studs).
  - **Latência pedido → resposta:** 30 a 100 ms.
  - **Geometria:** centros 5/5; bordas no raio 25: 40/40; fora, no raio 32: 0/40; meio dos vãos: 0. Toque real no vão: nada; na borda da Garra: Garra. Menor vão: 9 px (Passo/Mordida). Nenhuma sobreposição em pé ou deitado, a pé ou montado.
  - **PC:** V e B enviam um pedido cada; os botões somem quando a entrada vira teclado. O controle não tem tecla de poder (só Y = Finalizar).
  - **Jogador 2:** não vê os botões e vê o lobo agir e andar montado.
- **Limites e achados:**
  - um toque logo no pouso do Salto recebe "ocupado" do servidor, embora o botão já mostre "encadeado";
  - a mãozinha do emulador aparece cerca de 60 px abaixo do toque real;
  - o lobo selvagem de teste atacou e derrubou o cavaleiro durante o teste: foi afastado e ancorado só na sessão;
  - celular físico e servidor publicado não foram testados.
- **Provisório:** ícones, posições, cores e o tempo da contagem.
- **Vídeo:** `montaria/clipes_publicados/review_finalizacao/Lobo_poderes_celular_lote.mp4`, gerado por `video_lote_poderes.py`.
- **Place:** NÃO salvo (Edit). Cópia anterior em `ServerStorage.Backup_BotoesPoderes_2026-12-02`. Nenhum asset enviado.
- **Consultas ao Codex:** nenhuma.
- **Item 2 refeito em GRADE — APROVADO pelo usuário em 02/12** (02/12; pedido do usuário "mais organização", padrão do Crocodilo, só ícone):
  - **Disposição:** colunas alinhadas à direita sobre o pulo do Roblox:
    - em cima: Salto | Uivo;
    - no meio: Investida | Garra | MORDIDA (64 px);
    - embaixo: Correr | Passo | PULO.
  - **Formato:** quadrados arredondados de 52 px. Correr e Passo (Lote A) saíram do arco e foram para a fileira de baixo, por escolha do usuário. A mesma conta (`gradeToque`) está nos dois clientes.
  - **FINALIZAR:** acima da grade em pé; à esquerda da grade deitado.
  - **Hashes:** LoboKit_Cliente 17895140; LoboMontaria_Cliente 217361201.
  - **Teste:** 2 clientes; emulador iPhone 16 deitado (733x391) e em pé (391x758), a pé e montado.
    - Todos os toques nos 5 poderes foram aceitos; Correr e Passo ligam e desligam; o pulo pula o lobo (2,6 studs).
    - O toque no vão entre Investida e Garra não enviou nada.
    - Medição em pé: centro + 6 pontos de borda dão 49/49 nos 7 botões quadrados.
    - Deitado: 54/56. As 2 falhas são cantos da pílula Descer, que é arredondada (Lote A).
    - Vão mínimo entre botões: 8 px. Nenhuma sobreposição.
  - **Vídeo:** `Lobo_poderes_celular_item2_grade.mp4` (48 s), gerado por `video_lote_poderes_grade.py`.
  - **Cópias anteriores:** `Backup_BotoesPoderes_2026-12-02/LoboKit_Cliente_r1arcos` e `LoboMontaria_Cliente_antesGrade`.
  - **Place:** NÃO salvo.

### Salto encadeado: botão r2 (03/12/2026), APROVADO pelo usuário; place salvo v197

- **Pendência que veio do lote dos botões:** o botão acendia "encadeado" no pouso, mas o servidor só fica livre e abre a janela em t0 + golpe + planeio + 0,49 (t0 = início do salto). Um toque nesse intervalo recebia "ocupado".
- **Mudança, só no cliente** (`LoboKit_Cliente.luau`, hash 411316348; escolha do usuário entre as opções):
  - a resposta "ok" do 1º salto marca t0;
  - o evento `SaltoPouso` (cadeia=false) confirma que o salto terminou;
  - o botão acende de t0 + 1,95 s até o fim da janela, menos 0,15 s de margem para a latência.
  - **Risco:** o 0,49 está copiado do servidor (`SALTO_FIM_EXTRA`). Se o servidor mudar, é preciso ajustar o cliente.
- **Teste** (2 clientes, iPhone 16 em pé, toques reais):
  - toque 0,25 s após o pouso, com o botão ainda em recarga → "ocupado", coerente com o botão;
  - o botão acendeu 0,48 s depois do pouso, a 0,07 s de quando o servidor libera;
  - toque com o botão aceso (2,9 s) → 2º salto aceito sem recarga;
  - toque perto do fim da janela (3,7 s) → aceito.
- **Vídeo:** `montaria/clipes_publicados/review_finalizacao/Lobo_salto_encadeado_r2.mp4` (24 s, câmera lenta), gerado por `video_salto_encadeado_r2.py`.
- **Place:** salvo v197.

### Lote "acertos no PvP montado" (03/12/2026) — itens 1 e 3 APROVADOS; 2 e 4 refeitos no lote corretivo de 07/12 (APROVADOS)

- **Pedido:** Despachante (`DOCS/pedidos/2026-12-03-lobo-ancestral-pvp-montado-alvo.md`). Lote aprovado pelo usuário em 03/12.
- **Decisões do usuário:**
  - lobo tem prioridade: se o lobo montado também está ao alcance do golpe de contato, o dano vai para ele, de qualquer ângulo, e o cavaleiro só leva se o lobo dele estiver fora do alcance;
  - Salto travado no cavaleiro acerta o cavaleiro;
  - nos testes, o atacante é o lobo do Jogador 2, comandado por toque.
- **Causa (M0 + medição):**
  - Mordida e Garra acertam o contato mais perto; a Investida acertava o primeiro da lista.
  - Pelo flanco, as pernas do cavaleiro ficam mais perto da boca do que o corpo do lobo.
  - Antes (toques reais do Jogador 2, PvP ligado):
    - **Mordida:** frente, flanco direito e trás acertaram o lobo. Flanco esquerdo: o cavaleiro na 1ª vez (100 → 90) e o lobo na 2ª.
    - **Garra:** o lobo nos 4 ângulos.
    - **Investida:** a 13 studs, o lobo nos 4 ângulos; flanco esquerdo a 9,5 studs, o cavaleiro (100 → 89).
- **Mudança** (só `LoboKit_Servidor.luau`, hash 740555752):
  - `montariaDe` e `montariaPrioritaria`: quando o golpe toca um cavaleiro montado cujo lobo é alvo permitido e está ao alcance do mesmo golpe (contato ≤ limite e linha de visão), o golpe vai para o lobo. Fora do alcance, vai para o cavaleiro. Os dois casos ficam no registro.
  - Aplicado em Mordida e Garra (`basico`) e na Investida.
  - **Investida:** passou a escolher o contato mais perto. Uma 2ª correção (r2) foi necessária: pelo flanco a boca tocava o cavaleiro a 0,91 e o lobo a 1,11–1,26, e a corrida parava antes. Agora um cavaleiro montado com lobo permitido não para nem recebe a Investida: a corrida segue até o lobo.
  - Um golpe acerta um corpo só. Alcance, recarga, dano e proteções não mudaram.
- **Depois** (toques reais; 2 clientes; iPhone 16 em pé):
  - Mordida, Garra e Investida acertaram o lobo pela frente, pelos 2 flancos e por trás; o cavaleiro ficou com 100.
  - PvP desligado: ninguém levou dano.
  - Jogador 1 a pé: a Mordida o acerta (100 → 90), sem imunidade.
  - Salto travado no cavaleiro montado (pedido pelo servidor em nome do Jogador 2): acertou o cavaleiro (100 → 87,8) e o lobo ficou intacto.
  - Golpes "lento" não desmontam.
  - Queda forçada (Investida pelo flanco direito): o lobo tomba, o cavaleiro é arremessado a 7,0 studs sem dano, o Montar fica escondido até o lobo levantar e a remontagem levou 5,3 s.
- **Intervenções de teste:**
  - posições, efeito "lento" (itens 1 e 2) e "queda" forçados por script;
  - câmera do Jogador 2 apontada por script na Investida;
  - montar via InputHold;
  - lobo selvagem afastado e cena afastada do `SpawnLocation` (ele parava a Investida como obstáculo);
  - script temporário `TESTE_PvP` (removido).
- **Não testado:**
  - IA selvagem contra o montado (em 28 s ela só rosnou);
  - celular físico e servidor publicado;
  - Salto mirando o cavaleiro por entrada real (a trava do cliente só aceita a pasta de alvos de teste).
- **Vídeo:** `montaria/clipes_publicados/review_finalizacao/Lobo_pvp_montado_lote.mp4` (78 s; 4 capítulos), gerado por `video_pvp_montado.py`. Os horários vêm do registro do servidor mais um deslocamento estimado (±0,5 s). O "antes" só tem a tela do Jogador 1.
- **Place:** NÃO salvo; base v197.
- **Consultas ao Codex:** nenhuma.

### Lote corretivo "PvP montado" — itens 2 e 4 (07/12/2026), APROVADOS pelo usuário (lote PvP montado completo: itens 1-4)

- **Pedido do usuário:** os itens 2 e 4 foram reprovados; os itens 1 e 3 continuam aprovados e não mudaram. Lote aprovado em 07/12.
- **Defeito da r2:** a Investida ignorava todo cavaleiro montado com lobo permitido, inclusive no raspão com o lobo fora do alcance. Ali a corrida passava sem acertar ninguém (gravado no "antes": lobo 400, cavaleiro 100).
- **Correção r3** (`LoboKit_Servidor.luau`, hash 611120628; só a Investida):
  - `cavaleiroSegue` só ignora o cavaleiro tocado enquanto a corrida ainda vai alcançar o lobo dele: o lobo fica mais perto a cada passo e cabe no avanço que falta (`restanteInvestida`, pela curva de velocidade) mais o limite de contato.
  - Se o lobo está ao alcance, o golpe vai para ele (`montariaPrioritaria`). Se está fora do alcance da corrida, o cavaleiro tocado recebe o golpe.
  - Um acerto por uso. Proteções, alcance, dano, recarga e obstáculos não mudaram.
- **Testes** (servidor local + 2 clientes, iPhone 16 em pé, Investida pelo toque real do Jogador 2; posições e câmera do Jogador 2 por script):
  - **Raspão** (lateral 2,8): cavaleiro tocado a 0,97, lobo fora do alcance (1,62); golpe no cavaleiro, 100 → 89, lobo 400. Repetido: igual. Com lateral 3,0, a corrida não chegou a tocar ninguém (contato mínimo de 0,96, no limite).
  - **Flanco esquerdo:** golpe no lobo, 400 → 388, cavaleiro 100.
  - **Zona segura de teste:** a corrida parou encostada no cavaleiro (protegido), sem dano.
  - **Parede de teste:** "investida parou em obstáculo", sem dano.
  - **PvP desligado:** a corrida parou encostada (protegido), sem dano.
  - **Regressão:** Mordida e Garra pelo flanco acertaram o lobo (cavaleiro 100). O Salto travado no cavaleiro foi pedido pelo servidor em nome do Jogador 2, sem toque, porque o cliente só trava alvos da pasta de teste; acertou o cavaleiro (100 → 87,8) e o lobo ficou intacto.
- **Vídeo:** `montaria/clipes_publicados/review_finalizacao/Lobo_pvp_corretivo_itens2e4.mp4` (96 s, 1920x1080, as duas telas grandes, tempo real e câmera lenta ×0,25), gerado por `video_pvp_corretivo.py`. Critérios em `criterios_pvp_corretivo.txt`.
- **Opinião do Codex sobre o vídeo (1/3):** "parece bom" em todos os capítulos. Ele pede para conferir no vídeo contínuo:
  - se o aviso coincide com o contato;
  - se há acertos extras entre os quadros;
  - se a Investida para mesmo na parede.
  - Também lembra que a conta do alcance restante é provisória e que o Salto não foi testado por entrada real.
- **Place:** salvo v205 (Team Create, 07/12; inclui o lote PvP montado completo). Script de teste removido.
- **Consultas ao Codex:** nenhuma.

### Lote "mira do Salto em alvos reais" (07/12/2026) — aguarda aprovação item por item

- **Pedido:** Despachante (`DOCS/pedidos/2026-12-07-lobo-ancestral-mira-alvos-reais.md`). Lote aprovado pelo usuário em 07/12.
- **Decisões do usuário:**
  - celular: toque curto no corpo seleciona exatamente esse corpo; o toque no vazio limpa; sem botão Travar;
  - PC: T trava o lobo montado, o 2º T passa ao cavaleiro e o 3º destrava;
  - alvo que o servidor recusaria fica com contorno cinza e o motivo.
- **Contrato (item 1, sem regra nova):** o cliente aceita os mesmos corpos que o `alvoValido` do servidor: personagem com Humanoid vivo; criatura com Criatura ou GuardiaoNinho, Vida > 0 e sem Incapacitado. Exclui o próprio jogador e os animais dele.
  - **Motivo estimado no cliente:** aliado; PvP desligado (jogador ou criatura de outro dono); zona segura (tag ZonaSegura); distância fora de 8–50 studs; sem visão (raio do peito ao centro, ignorando personagens).
  - **Quem decide:** o servidor continua decidindo tudo e envia a recusa real.
- **Mudança** (só `LoboKit_Cliente.luau`, hash 234582226; o servidor não mudou, hash 611120628):
  - `alvoValidoCli`, `modeloAlvoCli`, `motivoMira`, `selecionar`/`destravar` (Highlight Occluded + rótulo `BillboardGui`) e `travar` (T: lobo, cavaleiro, destrava; cone de 60° até 50 studs);
  - `TouchTapInWorld` (coordenadas de viewport, medido) e `atualizarMarcaMira` (5×/s; solta alvo inválido ou a mais de 80 studs);
  - registro `LoboMiraLog` e `LoboMiraAlvo` no jogador local.
- **Testes** (2 clientes; escolha e Salto por toque ou tecla reais do Jogador 2; posições e câmera do Jogador 2 por script):
  - **Toque em pé:** lobo montado acertado (400 → 386,8); cavaleiro montado (100 → 87,8); criatura real sem dono e sem IA (`clonarSemDono`; 400 → 386,8); Jogador 1 a pé (100 → 87,8).
  - **Toque deitado:** lobo (−13,2) e cavaleiro (−13,2).
  - **PC:** T, T, T = lobo, cavaleiro, destrava; T + Z acerta o lobo.
  - **Recusas:** parede (cinza "sem visão", depois "sem linha de visao" do servidor); zona segura (cinza; "alvo protegido (zona segura)"); PvP desligado (cinza; "alvo protegido (PvP desligado...)").
  - **Regressão:** toque no vazio limpa; Salto sem alvo continua sendo salto de mobilidade (30 studs); Mordida, Garra, Uivo e Investida por toque aceitas; Salto encadeado registrado.
  - **Desempenho:** 60 fps com alvo travado; atualização da mira ≈ 0,01 ms, 5×/s.
- **Achados de teste:**
  - o lobo selvagem com IA se move e ataca, por isso não serviu de alvo parado;
  - um clone feito com o cavaleiro montado herda CavaleiroUserId e FaseMontaria, e o cliente põe o cavaleiro no clone (atributos limpos na sessão);
  - no cliente do Jogador 2, `GetPlayers()[1]` é o próprio Jogador 2.
- **Não testado:** celular físico, servidor publicado, mouse passando sobre o alvo e seleção com câmera livre em combate.
- **Vídeo:** `montaria/clipes_publicados/review_finalizacao/Lobo_mira_alvos_reais.mp4` (106 s, 1920x1080), gerado por `video_mira_alvos.py`; critérios em `criterios_mira_alvos.txt`.
- **Opinião do Codex sobre o vídeo (1/3):** "parece bom" nos 6 capítulos. Ele pede para conferir:
  - a nitidez do contorno com corpos sobrepostos;
  - o contato onde o atacante encobre o alvo;
  - se o aviso cinza fica legível;
  - se o destaque some atrás da parede.
- **Place:** NÃO salvo; script de teste removido.
- **Consultas ao Codex:** nenhuma.

### Lote corretivo "rótulo da mira" (07/12/2026) — item 2 da mira; aguarda aprovação item por item

- **Pedido:** Despachante (`DOCS/pedidos/2026-12-07-lobo-ancestral-rotulo-mira-oclusao.md`). Lote aprovado pelo usuário em 07/12.
- **Mudança** (só `LoboKit_Cliente.luau`, hash 146379773; servidor sem mudança, hash 611120628; backup no Studio `ServerStorage.Backup_Mira_2026-12-07`):
  - o rótulo fica ancorado na parte-raiz, 1,5 stud acima do topo da silhueta visível (`topoVisivel`). Antes ele caía no RootPart, porque `Cabeca` do lobo é osso, e ficava dentro do corpo;
  - atrás de obstáculo, o contorno (Highlight Occluded) e o rótulo (AlwaysOnTop = false) continuam ocultos. A tela mostra só o aviso genérico `AvisoMiraSemVisao` ("Alvo sem visão", sem nome), no alto e no centro. Ele some ao trocar, perder ou limpar o alvo e quando a visão volta.
- **Testes** (2 clientes; escolha e Salto por toque real do Jogador 2; posições, câmera, parede, zona e PvP por script):
  - **deitado:** rótulo do lobo a Y 9,99 (topo 8,49); cavaleiro 11,3; parede → aviso, rótulo e contorno ocultos, Salto recusado "sem linha de visao"; sem a parede, o aviso some; zona/PvP mostram rótulo cinza com motivo e recusa;
  - **em pé, os dois jogadores** (câmera do Jogador 2 deslocada para o lado): Salto no lobo 400 → 386,8; no cavaleiro 100 → 97,9; troca lobo → cavaleiro → lobo com um rótulo por vez; parede + Salto recusado; toque no vazio destrava e apaga o aviso;
  - **HUD:** em pé o aviso ocupa 95,60–295,88 e não cobre o painel (12,6–232,30) nem o botão Descer.
- **Observação:** o Salto no cavaleiro em pé tirou 2,1 de vida (antes 12,2). O servidor não mudou neste lote; o dano depende da posição do contato e fica fora deste escopo.
- **Não testado:** celular físico e servidor publicado.
- **Vídeo:** `montaria/clipes_publicados/review_finalizacao/Lobo_rotulo_mira_corretivo.mp4` (131 s), gerado por `video_rotulo_mira.py`; critérios em `criterios_rotulo_mira.txt`.
- **Opinião do Codex sobre o vídeo (1/3):** "parece bom" nos 5 capítulos. Ele pede para conferir piscadas na troca de alvo e o instante em que o aviso some.
- **Place:** NÃO salvo; `TESTE_Mira` removido. **Consultas ao Codex:** nenhuma.

### Lote "mira circular e direção dos ataques" (07/12/2026) — revisão do lote de mira; aguarda aprovação item por item

- **Pedido:** Despachante (`DOCS/pedidos/2026-12-07-lobo-ancestral-mira-circular-ataques.md`). Lote aprovado pelo usuário em 07/12.
- **Decisões do usuário:** anel fino branco (~28 px, ponto no centro) no peito do alvo; protegido = anel cinza tracejado; sem alvo = anel menor (20 px, semitransparente) no chão, no ponto do Salto/Investida; Mordida e Garra viram até 45° em 0,15 s.
- **Mudança** (só o kit do Lobo; backup no Studio `ServerStorage.Backup_MiraCircular_2026-12-07`):
  - `LoboKit_Cliente.luau` (hash 349240568):
    - saíram o Highlight, o rótulo e o aviso "Alvo sem visão"; entraram `MiraAnelAlvo` e `MiraAnelChao` (Frame + UIStroke; tracejado = 8 traços);
    - âncora no peito, calculada uma vez na seleção e presa à parte-raiz (não treme com os ossos); posição suavizada a cada quadro;
    - visão da câmera e ponto do chão checados 10×/s; o anel some sem linha de visão;
    - Mordida/Garra enviam o alvo travado.
  - `LoboKit_Servidor.luau` (hash 566276486):
    - `basico(L, nome, alvoMira)`: com alvo válido vira até 45° em 0,15 s (em volta do meio do corpo) antes do contato;
    - só o pedido do jogador leva o alvo (ações internas `MordidaMira`/`GarraMira`, bloqueadas no remoto); a IA segue sem virada;
    - acerto, alcance, prioridade de corpo, dano e proteções: sem mudança.
- **Testes** (servidor local + 2 clientes iPhone 16; escolha e golpes por toque/tecla reais; posições, câmera, parede, zona e PvP por script):
  - **anel:** chão sem alvo; lobo, cavaleiro e troca; toque no vazio limpa; PC T/T/T e T+Z; deitado: lobo, cavaleiro e lobo;
  - **Salto:** no lobo 13,2; no cavaleiro 13,2 (Humanoid); sem alvo, 30 studs;
  - **Investida:** no lobo, contato 0,73, 12,0. **Uivo:** de área;
  - **Mordida:** sem alvo, a frente erra (1,82 > 1,0); com alvo vira -35° e acerta 10,0 (contato -0,03); mirando o cavaleiro, a boca encosta no lobo e dá 10,0 no lobo (cavaleiro 100);
  - **Garra:** com alvo a 7 studs vira e erra (1,71); a 5,5 acerta 8,0 (0,59);
  - **montado** (Jogador 1 mira o lobo do Jogador 2): Mordida vira 35° e acerta 10,0;
  - **estados:** parede → anel some e "sem linha de visao"; zona segura e PvP desligado → tracejado e recusa; alvo a mais de 80 studs → destrava; deitado igual;
  - **custo do anel:** 0,023–0,043 ms por quadro.
- **Diferença 2,1 x 12,2 no cavaleiro:** o Salto aplica 13,2 (10 × 1,2 × 1,1 com a presa marcada). O personagem regenera 1 de vida por segundo (script Health do Roblox, medido 1,01/s). A vida lida cerca de 10 s depois parecia 2,1. Não é regressão nem posição do contato.
- **Achados:** Salto deitado aplicou 0 (o lobo-alvo esquivou pelo próprio ReceberDano); nas cenas de Investida/Uivo, o boneco do Jogador 2 passa na frente da câmera fixa.
- **Não testado:** celular físico e servidor publicado.
- **Vídeo:** `montaria/clipes_publicados/review_finalizacao/Lobo_mira_circular_ataques.mp4`, gerado por `video_mira_circular.py`; critérios em `criterios_mira_circular.txt`.
- **Place:** NÃO salvo; `TESTE_Mira` removido.
- **Opinião do Codex sobre o vídeo (1/3):**
  - "parece bom" na abertura, nos itens 1, 3 e 4 e no fim;
  - item 2 "não dá para ver nos quadros": os quadros espaçados não permitem medir a virada de 45° em 0,15 s;
  - ele pede para conferir em movimento a estabilidade do anel e a virada dos golpes.
- **Consultas ao Codex:** nenhuma.

### Corretivo dos itens 1 e 2 da mira circular (07/12/2026) — aguarda aprovação item por item

Pedido do Despachante, lote aprovado pelo usuário. Itens 3 e 4 travados. Marca da Presa: "manter como está" (decisão do usuário).

- **Item 1 — texto acima do alvo** (`LoboKit_Cliente.luau`, hash 756865602): ao selecionar, o `Humanoid.DisplayDistanceType` do alvo vira `None` só no cliente de quem mira e volta ao valor anterior ao trocar, perder ou limpar. Lido no cliente do J2: lobo → Viewer; cavaleiro → None; T destrava → Viewer; T lobo → Viewer; T cavaleiro → None; parede → None (anel some); toque no vazio → Viewer. No cliente do J1, no mesmo momento: Viewer. Antes (lote anterior): anel + "Player1" em cima do cavaleiro.
  - **Limite:** na câmera da gravação nova o nome do Roblox não aparece nem com o lobo selecionado. A causa provável é a oclusão pelo pelo do lobo do J2 ou o texto pequeno em 608x272. Não há prova visual do "depois"; a prova é a leitura.
- **Item 2 — virada** (`LoboKit_Servidor.luau`, hash 640866739; só foi acrescentado o registro por quadro; 45°/0,15 s, dano, alcance e energia iguais). Câmera lateral do J2:
  - Mordida sem alvo: sem virada; contato 1,19 → sem alvo.
  - Mordida a 35°: -35,0° em 0,135 s, 9 quadros do servidor; o cavaleiro foi tocado (0,11) e o golpe foi no lobo montado (0,21) → 10,0.
  - Garra a 7 studs: virou -35,0° em 0,134 s e errou (1,10 > 1,0).
  - Garra a 5,5: contato 0,58 → 8,0.
  - Golpe montado (J1 morde o lobo do J2): pedido 46 → 45,0° em 0,133 s; contato -0,88 → 10,0.
- **Regressão:** toque e T entre lobo e cavaleiro, anel no peito, parede; zona segura → tracejado (lido); limpar → nome volta (lido).
- **Captura:** 15 quadros/s reais (pts.json), 608x272. A gravação a 54/s foi sobrescrita pela ferramenta, que guarda só a última. Na regravação o Studio ficou em 15/s mesmo em primeiro plano. A virada aparece em 2–3 quadros. O `video_capture` corta em 30 s. Com a janela minimizada, a captura sai em branco.
- **Incidente:** a internet caiu às 18:01. O Team Create não reconectou e o Studio fechou o place às 18:02. A cópia `AutoSaves/73543092389791_AutoRecovery_0.rbxl` (18:02) foi conferida e tem os scripts atuais e o TESTE_Mira. Ela foi copiada para o scratchpad. O place não foi salvo nem reaberto. TESTE_Mira continua nessa cópia (não removido).
- **Observação fora do escopo:** o anel fica tracejado com o motivo "perto demais (6)" (distância mínima do Salto) mesmo para Mordida/Garra a 5,5 studs.
- Vídeo: `montaria/clipes_publicados/review_finalizacao/Lobo_mira_corretivo_itens1e2.mp4` (95 s; capítulos 0 Abertura, 7 Texto acima do alvo, 19 Virada da Mordida/Garra, 59,5 Regressão, 89,4 Fim). Script: `video_mira_corretivo.py`; critérios: `criterios_mira_corretivo.txt`.
- **Opinião do Codex sobre o vídeo (1/3):**
  - abertura, virada, regressão e fim: "parece bom";
  - item 1: "não dá para ver nos quadros", porque o nome também está invisível quando deveria aparecer; a leitura None/Viewer apoia a ocultação local;
  - sem confirmação visual: o tracejado na zona e o nome voltando;
  - a captura a 15 fps pode esconder trancos curtos.
- **Consultas ao Codex:** nenhuma.

## 2º corretivo dos itens 1 e 2 da mira circular, após a queda de rede (07/12/2026)

- **Recuperação:**
  - Original preservado: `AutoSaves/73543092389791_AutoRecovery_0.rbxl` (18:02, 621.619 bytes, SHA-256 c0090dab…93f6).
  - Cópia de trabalho: `studio/recuperacao/Testes-loboancestral_TRABALHO_2026-12-07.rbxl`, com o mesmo SHA-256 e fora do git (`*.rbxl`).
  - TESTE_Mira foi removido só da cópia. O único script "teste" que sobra é `Teste_LoboSelvagem`, o cenário antigo.
  - A cópia não foi salva.
  - Remoto 73543092389791, versão 216 (autosave do Team Create): foi aberto só para ler e fechado sem salvar. Os scripts do kit são iguais aos do repositório (Cliente 756865602, Servidor 640866739, LoboMontaria_Cliente 217361201, LoboMontaria 239258551). **TESTE_Mira continua ATIVO no remoto.**
- **Teste:** Play da cópia com 3 jogadores (J1 alvo/cavaleiro, J2 mira, J3 observador).
  - O harness entrou só em tempo de execução (TESTE_Mira_PLAY).
  - O código do kit NÃO foi alterado.
- **Item 1 — prova em quadros reais (PrintWindow, cerca de 10 por segundo, J2 e J3 lado a lado):**
  - Montado:
    - toque no cavaleiro esconde o nome e o toque no vazio mostra de novo;
    - troca lobo ↔ cavaleiro: o nome volta com o lobo e some com o cavaleiro;
    - ciclo do T: destrava, lobo, cavaleiro (some) e limpar (volta).
  - A pé: toque, vazio, toque, T destrava, T seleciona, T destrava. **Sem troca para o lobo** nesta tomada (o lobo do J1 estava fora da câmera); a troca lobo ↔ cavaleiro só foi filmada montado.
  - Nas duas situações, o J3 vê "Player1" o tempo todo e o J2 continua vendo "Player3".
- **Item 2 — vídeo de lado, cliente do J2:**
  - Medição: 15 quadros/s reais (pts.json). Com a janela à frente também ficou em 15/s, com render de 5,9 ms; o limite é do Studio com 3 jogadores. **A suavidade visual não está comprovada.**
  - Sem alvo: sem virada; erro a 7,11 do focinho.
  - Mordida a 35°: -35,0° em 0,156 s, 9 passos — **6 ms acima do limite de 0,15 s** (o último passo chegou 1 quadro do servidor depois: 0,115 → 0,156). Nas outras viradas: 0,149, 0,134 e 0,134 s. A boca tocou o cavaleiro (0,24) com o lobo dele fora do alcance (1,25), então pela regra do raspão o golpe foi no cavaleiro: 10,0.
  - Garra a 7 studs: -30,0° em 0,149 s, 10 passos; errou (1,47 > 1,0).
  - Garra a 5,5 studs: -30,0° em 0,134 s; contato 0,48; 8,0 (vida 400 → 392).
  - Montado: pedido 46 → 45,0° em 0,134 s; contato -0,91; 10,0 no lobo do J2.
- **Regressão:** anel no peito, troca para o cavaleiro, anel some atrás da parede, tracejado na zona protegida.
- **Erros e limites do teste:**
  - Ao soltar a âncora, o lobo do J1 caiu no vazio e foi destruído (erro meu no teste). Recriei por clone de Lobo_J2, registrado pelo kit para o Player1, e a montaria funcionou.
  - O toque no vazio a y = 40 caía na faixa do topo; com a HUD de toque, o toque em y = 110 abre a caixa de chat do Roblox (o jogo também processou o toque).
  - Na cena montada, o lobo do J2 fica à frente na câmera.
- **Achado fora do escopo:**
  - A pé e ao lado do próprio lobo, a colisão da malha do lobo (Lobo_Ancestral_LOW, fidelidade Default) envolve a cabeça do jogador.
  - Por isso o nome dele fica oculto para observadores em vários ângulos (NameOcclusion OccludeAll padrão).
  - Pelo mesmo motivo, toques e raios a partir de câmeras próximas pegam o lobo em vez do jogador.
- Vídeo: `montaria/clipes_publicados/review_finalizacao/Lobo_mira_corretivo2_itens1e2.mp4`.
  - Script: `video_mira_corretivo2.py`.
  - Critérios: `criterios_mira_corretivo2.txt`.
- Capítulos: 0 Recuperação, 12 Nome antes/selecionado/restaurado, 74,6 Virada da Mordida/Garra, 117,3 Regressão, 135,3 Referência (141 s).
- **Opinião do Codex sobre o vídeo:**
  - recuperação, nome e virada: "não dá para ver nos quadros" (o nome a pé aparece nos recortes; montado depende da tomada contínua; virada depende dos registros; 15 fps sem fluidez comprovada);
  - regressão e referência: "parece bom" (pelagem mais escura; o ângulo dificulta comparar as patas).
- **Consultas ao Codex:** nenhuma.
- **Decisão do usuário (08/12/2026): itens 1 e 2 APROVADOS.** Com os itens 3 e 4 já aprovados, o lote "mira circular e direção dos ataques" está completo. O código do kit está no repositório (Cliente 756865602, Servidor 640866739). O remoto não foi salvo nesta rodada e ainda tem TESTE_Mira ativo.
- 08/12: commit b733932 + push. TESTE_Mira foi removido do remoto, e o place foi salvo como v218. No remoto, o kit tem os mesmos hashes do repositório; o único script ativo da área de teste é o Teste_LoboSelvagem. A cópia de recuperação foi fechada sem salvar e ficou com o SHA-256 original.
- 08/12: o usuário decidiu MANTER `Lobo_pvp_corretivo_capitulos.json` (capítulos do vídeo do corretivo PvP aprovado em 07/12) no commit b733932.

## Lote "jogador a pé junto ao lobo" (08/12/2026) — aguarda aprovação item por item

Pedido do Despachante: `DOCS/pedidos/2026-12-08-lobo-ancestral-jogador-a-pe-colisao-selecao.md`. Decisão do usuário: correção **só no Lobo** (regra geral do nome dos jogadores intacta).
Teste numa cópia local (`studio/recuperacao/Testes-loboancestral_LOTE_APE_2026-12-08.rbxl`, fora do git, NÃO salva); Play com 2 jogadores; remoto 73543092389791 não foi aberto nem salvo.

- **Item 1 — diagnóstico (2 clientes, antes):**
  - Raios do cliente observador até o Player1 (24 ângulos, 12 studs). Seguir natural: cabeça LOW 16 / Player1 8; tronco Player1 11 / LOW 12 / SELA 1. Flanco: cabeça Player1 22; tronco Player1 19 / LOW 2 / SELA 3.
  - Grade de pontos da tela no flanco: 1189 pontos do Player1 → toque pega Player1 708, LOW 453 (perna coberta de verdade), SELA 28.
  - Toque real no braço → `Lobo_Ancestral_Sela` → selecionou o lobo; no tronco → Player1.
  - **Causa principal:** o lobo do dono parava com o centro a 6 do dono, mas o focinho fica 7,02 à frente do centro; a cabeça do lobo ficava sobre o jogador (nome oculto pelo corpo do lobo; toques no lobo).
  - **Causa secundária:** a sela invisível (transparência 1) respondia a raios.
  - Não era colisão física (o corpo já tinha CanCollide falso) nem o formato da caixa de consulta (justa, ±1,85).
  - Limite: a caixa de consulta do lobo é a pose de repouso (não acompanha a animação).
- **Item 2 — correção (LoboKit_Servidor + ConfigKitLobo):**
  - `frenteDe(L)`: ponta da frente das partes visíveis (7,02), medida uma vez por lobo (0,126 ms; depois 0,00004 ms).
  - Folga = distância horizontal do pivô ao dono menos a extensão frontal do lobo (7,02). Equivale ao espaço focinho-dono só com o dono à frente do lobo; com o dono atrás ou ao lado à mesma distância do pivô a folga calculada é a mesma (não é a distância real ao corpo). O lobo segue se folga > `folgaSeguir` 5,5 e para com `folgaParar` 2,5 **[PROVISÓRIO]**; `distSeguir/distParar` ficam só como registro; corrida > 25 igual.
  - A folga 2,5 na parada foi observada no cenário de teste: o lobo vira para o dono ao segui-lo e parou com o dono à frente (posição local x 0,00, z -9,52 → espaço focinho-dono 2,50).
  - Em `registrar`: partes com transparência ≥ 0,99, sem colisão e que não são a RootPart ficam com CanQuery falso (hoje só a sela; a caixa dela fica dentro da do corpo).
  - Depois: lobo parou com folga 2,50; raios cabeça/tronco Player1 22/22 (LOW 2, vindos de trás do lobo); flanco Player1 21/21, SELA 0.
- **Item 3 — seleção nos dois clientes (toques/teclas reais):**
  - Celular deitado: braço → Player1 (mesmo ponto da tela que antes ia ao lobo), tronco → Player1, dorso do lobo → lobo, vazio destrava; nome some só na tela de quem mira.
  - Celular em pé (iPhone 16, giro pela barra do emulador do cliente): braço → Player1, corpo do lobo → lobo, vazio destrava.
  - PC (T) com lobo montado: lobo → cavaleiro → destrava; toques no cavaleiro → Player2, no lobo montado → Lobo_J2.
  - Perto e longe: seguir natural com nome visível; afastado continua visível.
- **Item 4 — regressões:** parede (toque pega a parede, nada selecionado; T atrás da parede sem anel); Mordida 10 / Garra 8 por contato; PvP desligado 0; zona segura 0; Salto 13,2 (12 × 1,10 presa); lobo montado leva a Mordida pedida no cavaleiro (cavaleiro 0); movimento curto (2 studs não move o lobo; 2,9/4/8 seguem e param com folga 2,46-2,48); pivô no chão 0,00; montar/descer 'montado' → 'livre'; nenhum CanCollide mudou.
- Erro pré-existente no log ao iniciar o Play: `LoboKit_Servidor:1811 attempt to index nil with 'modelo'` do Teste_LoboSelvagem (gancho chamado antes de o lobo registrar; tenta de novo e cria o lobo). Não mexido.
- NÃO testado: celular físico, servidor publicado, 3 jogadores (o observador foi o próprio Player2).
- Vídeo: `montaria/clipes_publicados/review_finalizacao/Lobo_ape_junto_lobo.mp4` (188 s; capítulos 0 Problema, 40,9 Correção, 68,9 Seleção nos dois clientes, 153,8 Regressões); script `video_ape_junto_lobo.py`; critérios `criterios_ape_junto_lobo.txt`.
- **Opinião do Codex sobre o vídeo:** Problema, Correção e Regressões "parece bom"; Seleção "não dá para ver nos quadros" (pede conferir no vídeo retrato, T no PC, lobo montado e nome só para quem mira); avisa ~10 quadros/s e teste só emulado/local.
- **Consultas ao Codex:** nenhuma.
- Código no repositório (sem commit): LoboKit_Servidor hash 811750131 (antes 640866739), ConfigKitLobo 502183421 (antes 968480294). Depois do teste só mudaram comentários (descrição da folga, revisão do Codex); o código testado na cópia era o mesmo, com hashes 576938669/815848033.

### Corretivo: distância de seguir/parar (08/12/2026) — APROVADO pelo usuário (itens 1, 2 e 3, "Approve all 3", 08/12)
Pedido do usuário: corrigir **só** a distância de seguir/parar do lote acima, preservando a correção da sela invisível (CanQuery falso) e o resto em avaliação. Mesma cópia local (NÃO salva); Play com 2 jogadores; remoto não aberto.

- **Item 1 — medida ANTES (código "radial − 7,02"):**
  - Bateria parada, espaço real 2/4/6/8, medido por raios do jogador até a malha, menos 1,0:
    - frente: fica / fica / segue (para a 1,81) / segue (1,88);
    - flancos: fica nos quatro casos (até 8,41);
    - trás: gira no lugar a 6 e a 8.
  - Teclas reais, afastando-se:
    - frente: segue a 6,32 e para a 1,84;
    - direita/esquerda: dono a 8,81 do corpo e o lobo não se mexe;
    - trás: a 7,58 gira no lugar (~2,4 s), anda em curva e para a 1,90 (~7,6 s).
  - Contorno real: o lobo orbita a 14–20 do corpo enquanto o dono corre em volta.
  - O salto de 90° no yaw ao fim do giro no lugar é a troca do clipe VirarE/D para o pivô; não aparece nos quadros.
  - Nome: o raio câmera→nome só foi bloqueado em 2/7 amostras num instante.
- **Item 2 — correção (LoboKit_Servidor; comentário no ConfigKitLobo):**
  - `caixaDe(L)` guarda a caixa das partes visíveis (transparência < 0,95) no espaço do pivô, uma vez por lobo: x ±1,85, z −7,02..+6,37.
  - `folgaDe(L, piv, pos)` = distância horizontal de pos até essa caixa (0 dentro). O laço de seguir usa `folga = folgaDe(L, piv, alvo)` em vez de `dist − frenteDe(L)`.
  - `frenteDe` passa a ser `−caixa.z0` (= 7,02, como antes).
  - `folgaSeguir` 5,5 / `folgaParar` 2,5 mantidos **[PROVISÓRIO]**. Com o dono à frente a conta é idêntica, e as paradas medidas ficam a 1,80–1,90 de espaço real, sem sobrepor e sem cabeça por cima.
  - Mantidos: histerese, velocidades (andar 3,02; corrida > 25), clipes, curva e giro no lugar (VIRAR_ANG 120°), montaria.
  - Custo: caixa 0,13 ms uma vez por lobo; folga 0,0004 ms por chamada.
- **Depois (mesmos testes):**
  - Bateria:
    - frente igual;
    - flancos a 6 seguem e param a 2,33/1,85; a 8, param a 2,45;
    - trás a 6/8 gira, segue e para a 2,00/1,84.
  - Teclas reais:
    - frente segue a 6,73 e para a 1,80;
    - direita/esquerda seguem a 7,21 e param a 2,57 (dono à frente-lado, 27°);
    - trás gira e para a 1,90.
  - Contorno: o lobo para a 2,58 cerca de 2 s depois do dono, com espaço mínimo 1,84.
  - Nenhuma sobreposição em nenhum teste.
- **Limite que fica (não pedido mudar):** o lobo só anda para a frente em curva (30°/s a 3,02).
  - Do flanco ele faz um arco de ~5,5 s; o espaço sobe de 6,4 para 7,4 antes de fechar.
  - Com o dono correndo em volta (~16/s), o lobo fica a 14–21 até o dono parar, como antes.
- **Item 3 — seleção e regressões (toques/teclas reais):**
  - Retrato, dono parado à frente depois de seguir: jogador → Player1, lobo → lobo, vazio destrava.
  - Retrato e paisagem, dono no flanco depois do arco: jogador → Player1, lobo → lobo, vazio destrava. Offset do toque em paisagem: (−59, +58).
  - PC: T → lobo, depois T → destrava.
  - Parede: o toque pega a parede.
  - Nome do Player1: `Viewer`.
  - Montar/descer: 'montado' → 'livre'. Depois de descer, o dono fica a 2,76 do flanco e o lobo não anda.
  - Combate:
    - Mordida 10;
    - Garra 8,8 (= 8 × 1,10, presa marcada; log do kit);
    - PvP desligado 0 e zona segura 0;
    - Salto aplicado 13,2.
  - Chão: pivô 0,00, chão 2,00, igual ao lote anterior.
  - Não refeitos (código não tocado): prioridade do lobo montado no PvP, anel atrás da parede, golpes montado, Investida.
- Vídeo: `montaria/clipes_publicados/review_finalizacao/Lobo_folga_corrigida.mp4`, com os capítulos "Frente, flancos e trás antes", "Folga corrigida" e "Seleção e regressões".
  - Script: `video_folga_lobo.py`.
  - Critérios: `criterios_folga_lobo.txt`.
- Código no repositório (sem commit): LoboKit_Servidor hash 787246719, ConfigKitLobo 785444198. A cópia do Studio foi testada com esses mesmos hashes.
- Capítulos do vídeo (242,7 s): 0 "Frente, flancos e trás antes", 80,3 "Folga corrigida", 167,5 "Seleção e regressões".
- **Opinião do Codex sobre o vídeo:**
  - Itens 1 e 2: "parece bom". No item 2 ele pede conferir a aproximação por trás e a separação nas curvas.
  - Item 3: "não dá para ver nos quadros". Pede conferir toques, T, parede, nome, montar/descer e referência.
- **Consultas ao Codex:** nenhuma.


## Lote "Lobo acompanha o dono em curvas" (08/12/2026) — itens 1-4 APROVADOS pelo usuário em 09/12/2026 (números seguem provisórios)

Base: commit 2b7dffa (folga até a pegada do lobo). Teste na cópia local `studio/recuperacao/Testes-loboancestral_LOTE_APE_2026-12-08.rbxl` (fora do git; NÃO salva). Remoto 73543092389791 (v218) não aberto nem salvo. Só o laço de seguir do lobo do dono a pé (`LoboKit_Servidor`, Heartbeat) e chaves novas em `ConfigKitLobo.Movimento` mudaram; IA de combate, montaria, golpes, clipes e outras criaturas intactos.

**Causa medida (item 1):** o lobo do dono andava a 3,02 até a folga passar de 25; só então galopava girando por Lerp enquanto andava para o dono (deslize lateral 9,05 no pivô, giro até 171°/s). Dono a 16 abria 13-23 de folga e o lobo levava 3,6-6,5 s para parar junto dele.

**Mudança (item 2, números [PROVISÓRIO]):**
- Marchas com histerese pela folga e pelo ângulo do dono: Andar → Trote (folga > 7, ou dono > 45° com folga > 3,5) → Corrida (folga > 12 e ângulo ≤ 45°). Volta: Corrida → Trote (folga < 6 ou ângulo > 60°); Trote → Andar (folga < 4, ângulo < 45° e dono abaixo de 1,3 × andar).
- Trote/Corrida sempre andam para onde o lobo olha e viram no máximo 110°/s (trote) e 75°/s (galope), sobre o mesmo ponto de giro da curva do Andar. Não há deslize lateral.
- Galope acompanha o dono: v = vDono + 1,5 × (folga − 8), entre 0,74 × e 1 × corrida. O trote faz o mesmo com o dono andando devagar (folgaTrote 4,5, mínimo 0,55 × trote; v6).
- Chegada: v ≤ vDono + √(2 × 14 × (folga − 2,5)). A freada sobe para 28 se a velocidade passar desse teto. O galope só é usado se esse teto ≥ 0,74 × corrida (sem galope em câmera lenta).
- Dono vindo de frente: as folgas de parar e seguir sobem 0,3 s × a velocidade de aproximação.
- A velocidade é zerada se o seguir ficou parado mais de 0,3 s.
- Ritmo do clipe = velocidade / velocidade do clipe. Os valores-base segue > 5,5 / para com 2,5 não mudaram e valem com o dono parado, andando ao lado ou se afastando; com o dono vindo de frente os DOIS limiares efetivos sobem 0,3 s × velocidade de aproximação (comportamento novo deste lote, aprovado com os itens 1-4). O giro no lugar (VirarE/D) não mudou.

**Resultados (2 clientes, teclas reais do dono, mesma cena/câmera; v4 nos takes, v6 conferida):**

| Percurso | Pico antes → depois | Retomada antes → depois |
|---|---|---|
| Flanco | 13,0 → 10,6 | 3,6 → 1,4 s |
| Meia-volta | 18,9 → 14,6 | 6,1 → 1,9 s |
| Zigue-zague | 18,4 → 12,7 (v6: 13,2) | 4,5 → 0,8 s (v6: 0,6) |
| Círculo | 22,9 → 10,9 | 6,5 → 0,8 s |
| Corre e para | 18,8 → 14,2 | 5,2 → 1,0 s |

- Parada final: 2,46-2,48 (antes 2,45-2,49).
- Deslize lateral (meio do corpo) ≤ 0,82; giro ≤ 112°/s.
- Passada × velocidade: mediana 1-5%, máximo 15-30% nas trocas de marcha.
- Dono lento (WalkSpeed 6): na v6, 3 trocas de clipe (na v5 eram 6). Pico 7,3, parada a 2,48.

**Regressões (item 3):**
- Bateria frente, flancos e trás: folga 4 fica parado; folga 7 segue e para a 2,46-2,49, liga/desliga 2 vezes.
- Paradas curtas: liga/desliga 2, parada a 2,46.
- Montar/descer (E): o seguir recomeça em Andar, para a 2,50.
- Lobo_J2 segue o Player2 e para a 2,48.
- Toques jogador/lobo/vazio OK em retrato e paisagem (emulador).
- Montado, a Garra acertou por contato 0,88 (vida 400 → 381,2).
- Custo: 5 lobos extras parados 0,158 ms; seguindo 0,873 ms (HeartbeatTimeMs do servidor).

**Limitações:**
- Dono correndo de frente a 16 (aproximação ~37 studs/s): folga mínima 0,97 no meio da meia-volta, e o lobo para vindo de ~15. É o limite do freio sem teleporte.
- Clipes Freada/Partida não usados: a Freada é uma rampa de trote com passos.
- Lateral do ANTES medida no pivô (o do DEPOIS, no meio do corpo).
- T com a câmera de teste de cima deu "nenhum alvo" (mira não tocada).
- Não testados: obstáculos/rampas no percurso, celular físico, servidor publicado, 3+ jogadores.
- Erro pré-existente `LoboKit_Servidor:1848` (Teste_LoboSelvagem) não mexido.

**Vídeo:** `montaria/clipes_publicados/review_finalizacao/Lobo_curvas_acompanha_dono.mp4` (179 s; capítulos Atraso atual 0 / Curvas e retomada 39,1 / Parada junto ao dono 87,3 / Regressões 127,4), script `video_curvas_lobo.py`, critérios `criterios_curvas_lobo.txt`, mais a opinião do Codex (1/3). Cópia e remoto NÃO salvos, sem commit.


## Lote "integrar o seguimento ao place" (09/12/2026) — salvamento autorizado pelo usuário; place remoto v221

Pedido: `DOCS/pedidos/2026-12-09-lobo-ancestral-integrar-seguimento-place.md`. Remoto 73543092389791 aberto só para leitura: v218, NÃO editado nem salvo. Sem commit/upload.

- **v218:** LoboKit_Servidor 640866739 e ConfigKitLobo 968480294 (= b733932). Todo o resto é igual à cópia local, exceto `TESTE_Mira` (só local). Recuperação: versão v218 no Roblox, git b733932 e a pasta `ServerStorage.Backup_Integra_v218_2026-12-09`, criada pelo patch. A restauração não foi ensaiada.
- **Patch:** `studio/recuperacao/integrar_seguimento_v218.luau` (fora do git; 6 blocos ancorados, tudo-ou-nada, hashes conferidos) → 923684739 / 194001676 (= f16833e). Conferido na cópia: só os 2 scripts mudam + a pasta de backup. A cópia `Testes-loboancestral_INTEGRA_2026-12-09.rbxl` em disco continua sendo v218 + TESTE_Mira (edições só em memória).
- **v218 → integrado (2 clientes, teclas reais):** flanco 11,5→10,8 e 4,2→1,2 s; meia-volta 17,9→14,1 e 5,5→1,7 s; zigue-zague 17,9→12,9 e 5,5→0,7 s; círculo 23,2→11,0 e 7,1→0,6 s; corre e para 18,2→14,4 e 6,2→0,9 s. Folga final 2,46-2,50 (v218: 0,0 em quatro percursos e 1,9 na meia-volta).
- **Espaço real dono-corpo animado (medido no cliente do dono):** mínimo 0,98-1,01 nos 5 percursos (v218: −1,1 a −1,3).
- **Dono de frente:** na meia-volta o mínimo foi 1,06 (antes 0,97), com 2,07 de espaço real. O lobo para com folga 4-6 e é o dono que encurta. Se o dono segue até a cabeça: folga 1,16 e espaço real −0,3 (o lobo não recua). Freada seca: de 12-20 studs/s a 0 em ~0,2 s.
- **Regressões OK:** dono parado a 4 e a 7 (4 lados), dono lento, passos curtos, montar/descer, lobo do Player2 (2,50), toques em paisagem e retrato (emulador), Mordida 10,0 e Garra 8,8 a pé por contato (posições por script).
- **Custo, 5 lobos extras seguindo (8 × 2 s):** v218 0,75 ms / 23 kbps; integrado 0,92 ms / 31 kbps.
- **Não testado:** obstáculos, rampas, celular físico, servidor publicado, 3+ jogadores; espaço real medido só no cliente do dono.
- **Vídeo:** `montaria/clipes_publicados/review_finalizacao/Lobo_integracao_seguimento.mp4` (197 s; 0 / 24,1 / 38,1 / 125,6), script `video_integracao_lobo.py`, critérios `criterios_integracao_lobo.txt`. Codex: 1 parece bom; 2 e 4 não dá para ver nos quadros; 3 ajustar (sobreposição de frente −0,3 e freada seca). Consultas ao Codex: nenhuma.
- **Salvamento (09/12, autorizado pelo usuário):** o remoto estava na v219, conferida com o mesmo conteúdo da v218. Uma v220 sem mudança nenhuma foi gravada por engano (o patch tinha falhado: o Studio bloqueia HTTP para 127.0.0.1). A **v221** tem os 2 scripts (923684739 / 194001676) e a pasta de backup; confirmada ao reabrir. Voltar: v219 no histórico.

## Lote "Lobo companheiro completo" (09/12/2026) — modo automático (regra 18); place remoto v222

Aprovação delegada ao Codex: itens **1, 3, 6 e 7 "aprovado pelo Codex (delegado)"**. Itens **2, 4 e 5 pendentes com o usuário**. Números provisórios.

- **1 Chegada e freada:** freia com a passada (28–45 studs/s², cerca de 0,5 s; antes ~0,2 s), abre para o lado se o dono vem de encontro e dá licença se o dono para dentro do corpo. Espaço real com os dois parados, nos 2 clientes: 2,80 (12 studs/s), 1,20 (16), 2,04 (20); dono dentro, 4,27. Enquanto o dono anda por dentro do corpo o espaço chega a −2,2 (colisão fora do lote).
- **2 Rampas e degraus (pendente, DESLIGADO: `Movimento.assentaChao = false`):** altura e inclinação pelo chão. Três rodadas: a pata traseira direita afunda até 0,64 no fim da descida. Com isso desligado o lobo do place segue 2 studs enterrado, como na v221.
- **3 Obstáculos:** rota do PathfindingService, freada antes da parede, espera sem caminho. Corpo e 60 ossos: 0 quadros dentro de parede (cercado montado antes: 752/188 quadros).
- **4 Poderes publicados (pendente):** publicação negada (`asset:read` não concedido em Assistant > MCP Permissions). 9 `.rbxm` prontos em `montaria/clipes_publicados/rbxm/`.
- **5 Gestos (pendente, DESLIGADO: `Gestos.ligado = false`):** param em ≤ 0,08 s no combate/ordem e 0,35 s quando o dono anda; com id temporário os clientes não veem (Length 0).
- **6 Cinco lobos:** 0,47–0,64 ms e 25 kbps (v221 no mesmo dia: 0,45–1,02 ms e 30–31 kbps). Rede menor; CPU equivalente.
- **7 Salvo:** v222 (LoboKit_Servidor 303243323, ConfigKitLobo 243690853), conferido ao reabrir. Voltar: v221.
- **Build salvo testado (itens 2 e 5 desligados, 2 clientes):** parede, beco, seguir/parar, montar, descer, Mordida andando e Garra executam. **Não retestado:** dano por contato, toques, celular físico, servidor publicado.
- Vídeo: `montaria/clipes_publicados/review_lote/lobo_companheiro_completo.mp4` (94,7 s; 0 / 24,7 / 31,8 / 43,3 / 67,4).

### Corretivo do item 2, rampas e degraus (09/12/2026) — APROVADO pelo usuário ("Aprovado", após o vídeo); antes, ok do Codex (delegado); place v223
- Pedido do usuário: "Sim, corrija". `Movimento.assentaChao = true`; supera o "desligado" acima, e o lobo deixa de ficar 2 studs enterrado.
- Causa: correndo, a pata alcança além (e aquém) do ponto de apoio. O servidor sonda essa faixa e levanta a ponta do corpo; 30 sondagens/s; inclinação e altura mais rápidas (provisório).
- Pata mais baixa, 16 studs/s, 2 clientes: rampa pior −0,22 (antes −0,64), escada pior −0,38 (antes −0,76; 1 de 320 quadros abaixo de −0,30). No galope sobre degrau o lobo chega a 1,15 acima do piso.
- Custo, 5 lobos: 0,68–0,95 ms (média 0,80; 1 de 8 janelas acima de 0,92) e 25 kbps.
- Salvo: v223 (LoboKit_Servidor 393692841, ConfigKitLobo 331330373), conferido ao reabrir. Voltar: v222. Vídeo: `review_lote/rampa_corrigida.mp4`.

### Itens 4 e 5, poderes e gestos (09/12/2026) — APROVADOS pelo usuário ("Aprovo", após o vídeo); antes, ok do Codex (delegado); place v225
- Usuário liberou a permissão de publicar. 9 clipes publicados (ids no MANIFESTO e em `ClipesPublicadosLobo`), iguais à fonte (pose <= 1,3e-5). `Gestos.ligado = true`; supera o "pendente/desligado" acima.
- 2 clientes: todos os 9 clipes com peso 1 e duração certa nas duas telas, já no primeiro uso. Gesto some em 0,52 s (dono anda), 0,15 s (poder) e 0,1 s (montar).
- Salvo v225 (ClipesPublicadosLobo 366997131, ConfigKitLobo 104989771; LoboKit_Servidor sem mudança). A v224 apareceu entre as duas, com os mesmos scripts da v223 (conferidos antes de aplicar). Voltar: v223.
- Não testado: gestos com poderes montado, celular físico, servidor publicado. Vídeo: `review_lote/poderes_gestos.mp4`.

## Pedido "Lobo vivo parado" (decisões do usuário, 09/12/2026) — usuário autorizou ("Pode seguir")
- Parado, o corpo se mexe sempre ("meio se mexendo, sem ficar totalmente estático, energético"); patas no lugar, sem andar.
- Gestos: frequência atual, nenhum novo. Vale só para o lobo a pé com o dono (montado e selvagem como hoje).

### Entrega "Lobo vivo parado" — APROVADA pelo usuário ("Aprovado", 10/12/2026); antes, ok do Codex (delegado); place v226
- Clipe novo RepousoVivo (91326868699007; fonte `comportamento/clipe_repouso_vivo.py`), 8 s em laço; força e ritmo [PROVISÓRIO]. No jogo: cabeça 1,36, peito 0,76, cauda 3,59 studs; patas 0,003.
- Só parado, a pé, com dono vivo (`RepousoVivo.ligado`). Montado, selvagem e dono morto: Repouso de antes.
- 2 clientes: andar, correr, Mordida, Uivo, gestos, montar e descer; 3915 quadros, 0 sem animação. No gesto Farejar a pata dianteira mexe até 0,17 stud.
- Salvo v226 (LoboKit_Servidor 399577580, ConfigKitLobo 627195011, ClipesPublicadosLobo 126960220, Dados/RepousoVivo novo). Voltar: v225.
- Não testado: celular físico, servidor publicado. Vídeo: `review_lote/lobo_vivo.mp4`.

## Pedido "Sons do lobo" (decisões do usuário, 10/12/2026) — usuário autorizou ("Pode seguir")
- Estilo: natural e grave; vento e folhas só nos poderes.
- Voz fora do combate: pouca (respiração leve, farejo e bocejo nos gestos, ofego ao correr). Rosnado só em combate.
- Uivo ouvido a cerca de 300 studs. Todos os lobos ancestrais (com dono e selvagem).
- **Entregue 10/12; aguarda o ouvido do usuário.** Itens 1 a 6 aprovados pelo Codex (delegado). Place isolado v227 (volta: v226).
  - `studio/kit/SonsLobo.luau` (biblioteca e ajustes) e `LoboSons_Cliente.luau` (só cliente: lê as animações e as patas; nada no servidor).
  - Teste com 2 jogadores: 60 sons pareados, diferença média de 3 ms e máxima de 18 ms; 51 de 51 áudios carregados; custo de 0,045 ms por quadro.
  - Uivo tocou a 290 studs; vento e folhas não chegaram lá. Sons, volumes e tons: PROVISÓRIOS.

**Sons escolhidos pelo usuário (10/12):** uivo B (9120789309), mordida D (bufada 9120791804, sem rosnado antes na mordida comum) e passo D (`studio/sons/passo_lobo.ogg`, ElevenLabs; plano grátis sem uso comercial, trocar ou pagar antes de monetizar). Uivo e mordida testados no Play local e salvos no place isolado **v229** (volta v228 = salvamento automático da v227). Passo enviado (áudio 102699130205844, em revisão do Roblox em 10/12), testado no Play local (28 passos andando, 37 correndo) e salvo na **v230**. Volume do passo 0,6 PROVISÓRIO. Nada commitado.

**Licença dos sons (verificada em 10/12):** biblioteca do Roblox (ProSoundEffects) = "Licensed Music" dos Termos de Uso, seção 5.a (vigência 19/12/2025): uso livre em experiências, sem crédito obrigatório, só dentro do Roblox, revogável, até 250 faixas por experiência, não exportar para uso fora. ElevenLabs grátis: sem uso comercial, mesmo assinando depois (ajuda oficial), e proíbe áudio isolado; o passo D (102699130205844) deve sair antes de monetizar, salvo se foi gerado em plano pago. Comparativo A/B/C dos outros sons: `studio/sons/opcoes_1012.json`, aguardando escolha do usuário.

### Sons calmos e passo por solo (10/12)
- Usuário rejeitou as opções A/B/C ("muito exagerados") e disse "Ficou bom" à versão calma; pediu que o passo dependa do solo.
- `studio/kit/SonsLobo.luau` e `LoboSons_Cliente.luau` (locais): sons calmos + `S.solo`/`S.material` (grama, terra, areia, pedra, madeira, neve, lama, água). Testado na cópia local com 2 jogadores; **água não testada**. **APROVADO pelo usuário ("Aprovo, pode salvar") e salvo no place v231 (volta v230)**, com os scripts idênticos aos testados. Código conferido pelo Codex. Modelo para outras criaturas: `DOCS/PASSOS-POR-SOLO.md`.
- Os passos novos são da biblioteca do Roblox: o passo "D" (ElevenLabs, licença) deixa de ser usado.
- Atenção: dois chats iniciando teste de 2 jogadores ao mesmo tempo podem abrir o mapa um do outro; conferir `workspace.Teste_LoboAncestral` antes de agir.

## Lote "Lobo e o chão" (10/12/2026) — APROVADO pelo usuário ("Aprovo o lote", após o vídeo); antes, ok do Codex (delegado); place v232 (volta v231)
- Rastro leve por pisada e por solo (`S.rastro` [PROVISÓRIO], só no cliente); tela de toque usa 70% das partículas.
- Passo testado na água, montado e em 4 lobos sem dono; 2 jogadores; 52/52 áudios; sem erro do lobo. Script dos sons e do rastro: 0,03–0,07 ms por quadro com 1 lobo, até 0,21 ms com vários.
- Corrigido o erro do gancho de teste ao iniciar o Play (`clonar*` sem lobo registrado).
- **Defeito antigo achado, não mexido:** o lobo anda na superfície da água. Decisão do usuário: pisar no fundo no raso; nadar ou não entrar no fundo.
- Não testado: celular físico, servidor publicado. Sem commit. Evidência: `studio/sons/teste_chao_1012.txt`.
- **Opinião do Codex sobre o vídeo:** andando, não dá para ver nos quadros; água, PROBLEMA (apoiado na superfície; ver se parece respingo ou poeira); correndo, ajustar (poeira comprida na terra); montado, parece bom.

## Pedido "Lobo na água" (decisões do usuário, 10/12/2026) — lista do lote APROVADA ("Aprovo, pode publicar")
- Água rasa: pisa no fundo. Água funda: **nada**, com a cabeça fora. Montado: **não entra na funda** (para na beira). Nadando: **só a mordida**.
- Publicação autorizada: só os dois clipes novos (nadar e boiar). Números provisórios.
- **Situação (10/12, fim do lote, aguarda o usuário):** itens 1, 2, 3 e 5 aprovados pelo Codex (delegado); item 4 (entrar/sair e sacudir) PENDENTE com o usuário, pois o Codex só vê quadros; item 6: teste com 2 jogadores feito, **place NÃO salvo** (remoto v233 = mesmos scripts da v232). Nada commitado.
- Publicados: Nadar 92539407767096 e Boiar 97671033922415 (comparados com o original: diferença 0,00001; 0,9 s e 1,6 s nos 2 clientes).
- `K.agua` em `LoboKit_Servidor.luau` + `ConfigKitLobo.Nado`. Nada a 7 studs/s (provisório); sola a 5,2 studs da superfície. Botão "Montar" some enquanto nada. Montado: barra o passo que leva o centro ou a frente à funda.
- Medido: no máximo 0,20 stud e 1,4 grau entre 2 quadros no percurso todo. Som do nado uns 9 dB abaixo do passo no raso.
- Não testado: lobo derrubado ou morto na água; celular físico; servidor publicado; lobos sem dono nadando.
- O envio de clipes só tem permissão no place isolado aberto no Studio; arquivo local responde "asset:read has not been granted".
- **Som da água r2 (10/12):** o usuário reprovou o respingo ("forçado, estourando bolhas"; quer natural). Trocado por uma água contínua (9112865271) que só varia de volume (`S.agua`, `aguaSom`), nadando e no raso. Testado em 1 jogador; aguarda o ouvido do usuário. Nada salvo no place nem commitado.
- **Som da água r2 APROVADO pelo usuário ("Sim, ficou bom", 10/12).**
- **Sacudida ao sair da água (10/12): clipe novo `SacudirAgua` (2 s; `comportamento/clipe_sacudir_agua.py`), só depois das quatro patas fora da água, gotas finas. O `Sacudir` antigo não mudou. AGUARDA o usuário: aprovar o item 4 e autorizar publicar o clipe; place ainda na v233.**
- **Lote "Lobo na água" SALVO (10/12): place isolado v237 (volta v234; 235/236 = salvamentos automáticos).** Sacudida APROVADA pelo usuário ("Aprovo, publica"); clipe `SacudirAgua` publicado = 116723200642974. Os 8 scripts conferidos por hash no place (LoboKit_Servidor 1569985463, LoboMontaria 606591251, LoboSons_Cliente 1616985269); Dados = 69.
- **Corrigido antes de salvar:** montado, girar parado na beira jogava o pivô para a água funda e o lobo nadava com o cavaleiro. Agora `K.agua.beira` (beira de margem trava; longe de toda margem, por acidente, deixa sair nadando). Teste: 14 direções na beira e 4 pulos = 0 quadros nadando; do meio do lago volta à terra. O outro jogador vê nadar, boiar, sacudir e som (teste com 2 clientes, antes desta correção).

## Pedido "Lobo selvagem vivo" (decisões do usuário, 10/12/2026) — lista do lote APROVADA ("Aprovo, pode publicar")
- Só o lobo sem dono. Itens: 1 patrulha; 2 bebe e lambe a pata; 3 deita e dorme; 4 uiva de noite; 5 avisa antes de atacar; 6 teste com 2 jogadores e salvar.
- **Sono:** cochila **de dia**; de noite patrulha mais e uiva. Acorda se alguém chega perto ou bate.
- **Aviso:** encara e rosna ~3 s; ataca quem continua perto ou avança; quem recua é deixado em paz; golpe = reação na hora.
- Publicação autorizada: Beber, LamberPata, Deitar, Deitado, LevantarDeitado, Adormecer, Descanso, Despertar, UivoEmPe, Alerta, RosnadoAmeaca, FarejarAndando, OlharTras.
- Não muda: dano, golpes, caça de presas, alcateia.
- **Entrega "Lobo selvagem vivo" (10/12): place salvo v240 (volta v239 = v237), sem commit. Itens 1 a 6 aprovados pelo Codex (delegado) e APROVADOS pelo usuário (10/12).** Acertos no teste: deitado encosta no chão (`deitaBaixa` 0,35); bebe com o focinho na água (`beberDesnivel` 0,6; trecho final reto); `avisoAvanca` 10. Dois jogadores: clipes tocam nos dois clientes, recuo sem dano, golpe de outro jogador corta o aviso, anoitecer acorda. Medido: patas apoiadas 0 a 0,6 stud/s com o corpo a 3; beber interrompido em 0,13 s. Não testado: jogador montado chegando, som ouvido. Vídeo: `montaria/clipes_publicados/review_lote/lobo_selvagem_vivo.mp4`.

**10/12 — Pata na beira da água (v242).** O usuário aprovou o lote "Lobo selvagem vivo" e pediu só este ajuste. O lobo sem dono e calmo agora inclina o corpo no declive (`patasNoChao` em `LoboIA.luau`, usando a `assentar` do lobo do dono); em briga volta a ficar reto. Para beber, prefere chegar de frente para a água. Medido: as quatro patas a 0,23 stud do fundo, a altura normal de apoio. Aprovado pelo Codex (delegado) e **APROVADO pelo usuário em 10/12**. Volta: v240. Sem commit.

## Lote "Lobo defende o dono" (10/12) — salvo na v243 do Testes-loboancestral (volta v242); APROVADO pelo usuário em 10/12 (4 itens)
Decisões do usuário (10/12): regra 19; H (PC) ou botão DESCANSAR (celular) deita o lobo para recuperar energia e, em combate, ele larga a briga e volta ao dono; um novo golpe no dono faz o lobo defender de novo.
- Lobos selvagens (Ancestral e Ártico) não se miram nem se ferem. Lado do Ártico depende do chat dele.
- O lobo do jogador, a pé, defende o dono ferido por outro lobo Ancestral ou pelo dono dele, sem limite de distância; montado, quem comanda é o jogador. Não finaliza caído sozinho.
- **Outras criaturas** avisam com `ServerStorage.Lobo_DonoAtacado:Fire(jogador, modeloQueBateu)` (servidor); sem o aviso, o lobo não sabe quem bateu.
- [PROVISÓRIO] energia 2x deitado; levanta com o dono a mais de 30 studs; 3 s sem defender depois da ordem.
- Testes: cópia local, servidor local com 2 jogadores e Play no place. Vídeo `lobo_defende_o_dono.mp4`.

## Pedido "Alcateia e caça" (decisões do usuário, 10–11/12/2026) — lista do lote APROVADA ("Aprovo, pode publicar": clipe Comer)
- 3 lobos por alcateia. Em briga com jogador: todos cercam, só um ou dois mordem por vez (revezam).
- Presa abatida: comem alguns segundos e voltam a patrulhar; o corpo fica no chão (pegar o resto depende do loot, que ainda não existe).
- **Entregue 11/12/2026** (place isolado Testes-loboancestral salvo **v245**; volta = v243, cópia em ServerStorage.Backup_Alcateia_v243_2026-12-11). Itens 1–5 aprovados pelo Codex (delegado) e **APROVADOS pelo usuário 11/12/2026 ("Aprovo todos")**; destravar lobos enroscados e folga contra presa ficam como estão.
  - Código: `studio/kit/LoboIA.luau` (bloco "11/12 ALCATEIA E CACA"), `LoboKit_Servidor.luau` (comando de teste `alcateia`/`fome`/`bando`; golpe básico do lobo sem dono na presa com 2,5 studs de folga e linha de visão), `ConfigKitLobo.luau` (`Alcateia`, tudo PROVISÓRIO), `kit/Teste_LoboSelvagem.server.luau` (3 lobos em 650,0,430), `ClipesPublicadosLobo.luau` (`Comer = 128898441020830`).
  - Presas = Cervo, CervoDoBosque, Lebre, JavaliSilvestre (ou atributo `Presa`), sem dono. Fome a cada 120–240 s (60 s depois de falhar); só caça com jogador perto e ninguém ameaçando.
  - Testes: cópia local (patrulha, uivo, sono, briga com no máximo 2 mordendo, 2 abates e 1 fuga do cervo a 14,5 studs/s, parede bloqueia mordida, lobo com vida crítica foge em vez de finalizar); 2 jogadores (briga ok, 60 Hz no servidor, fps igual com e sem lobos; as 3 caçadas desse teste falharam); Play no place real (alcateia nasce, briga ok, lobo do dono fora da alcateia). Evidências: `BLENDER/Criaturas/Lobo_Ancestral_Ref/review/alcateia_evidencias_11-12.txt`.
  - Limites: o cervo real fica no rpg_roblox (teste com boneco); loot da presa não existe; a pose Comer foi marcada pelo Codex para conferir (focinho alto).

## Pedido "Desempenho no celular" (decisões do usuário, 11/12/2026) — lista do lote APROVADA ("Aprovo a lista"); nenhum clipe a publicar
- Alcateia selvagem a mais de 300 studs de todos os jogadores pausa (IA e animações) e volta quando alguém chega [PROVISÓRIO].
- No celular só o que está longe perde detalhe (perto, até ~60 studs, igual ao PC): menos rastro/poeira, sem passos, animação atualizada com menos frequência [PROVISÓRIO].
- **APROVADO pelo usuário 11/12/2026 ("Aprovo todos", inclusive o item 3 parcial, sem a animação menos frequente).** Place `Testes-loboancestral` salvo **v246** (volta: v245; cópia em `ServerStorage.Backup_Desempenho_v245_2026-12-11`). Evidências: `BLENDER/Criaturas/Lobo_Ancestral_Ref/review/desempenho_evidencias_11-12.txt`; vídeo `review/desempenho_celular_11-12.mp4`.
  - Item 1 Medir antes e item 4 Medir depois (aprovados pelo Codex, delegado): 6 lobos longe voltando/alerta, IA de 0,342–0,460 para 0,012 ms/quadro; perto, igual (6 perto 0,229 → 0,210).
  - Item 2 Lobo longe pausa (aprovado pelo Codex, delegado): `LoboIA.luau` (`podePausar`/`pausar`), `ConfigKitLobo.Desempenho` (pausaDist 300). Só lobo sem dono; alcateia pausa só com os três fora de combate (Calmo/Alerta/Investigar/Desistir) e sem jogador a ≤300; golpe acorda.
  - Item 3 Celular (PENDENTE para o usuário): passos, rastro e brilho dos poderes só até 60 studs no celular (toque sem teclado) — testado. **Não feito:** "animação atualizada com menos frequência" no cliente (sem controle de taxa por modelo verificável); o usuário decide se aceita a entrega parcial.
  - Item 5 Testar e salvar (aprovado pelo Codex, delegado): 2 jogadores na cópia local (revezamento máx. 2 mordendo continua; pausa replicou nos 2 clientes), patch tudo-ou-nada no place real com hashes da v245 conferidos, Play sem erro novo, v246.
  - Celular físico: não medido.

## Pedido "Refúgio da retirada" (decisões do usuário, 11/12/2026) — lista do lote APROVADA ("Aprovo a lista"); nenhum clipe a publicar
- Base oficial (RPG_01): "criatura com vida zerada fica incapacitada e volta ao refúgio após o combate; cura com poções ou no refúgio". RPG_02 deixa pendente a retirada do campo. Refúgio pessoal e poções ainda não existem no jogo.
- Decisões do usuário (11/12):
  - Durante a luta, o lobo do jogador incapacitado **cai e fica deitado**; ninguém pode mais atacá-lo; o dono perde o apoio.
  - "Luta acabou" = **dono 10 s sem bater nem levar golpe** [PROVISÓRIO]; então o lobo some (vai ao refúgio).
  - Volta: **botão "Chamar lobo" depois de 60 s** [PROVISÓRIO], com pouca vida, recuperando devagar; quando o refúgio de verdade existir, entra no lugar.
  - **Só no Lobo, como piloto**, no place isolado; sem arquivos compartilhados.
- **Entregue 11/12/2026 (aguarda aprovação do usuário item por item).** Itens 1-5 aprovados pelo Codex (delegado). Place `Testes-loboancestral` salvo **v248** (volta: v246; a v247 não foi deste chat, provável salvamento automático do Team Create; backup `ServerStorage.Backup_Refugio_v246_2026-12-11`). Evidências: `BLENDER/Criaturas/Lobo_Ancestral_Ref/review/refugio_evidencias_11-12.txt`; vídeo `review/refugio_retirada_11-12.mp4`.
  - Código: `LoboKit_Servidor.luau` (`K.incapacitar`, `K.irRefugio`, `K.chamar`, vigia do combate do dono, vida que sobe depois do Chamar, dono religado pelo UserId ao voltar), `LoboKit_Cliente.luau` (botão CHAMAR LOBO / tecla R, aviso LOBO CAÍDO, poderes escondidos), `ConfigKitLobo.Refugio` [PROVISÓRIO].
  - Testado: montado (arremesso 7,2 studs), refúgio 10,1-10,4 s após o último combate, espera real de 60 s, recusas (cedo, outro jogador, lobo livre), dono morre, dono sai, 2 clientes (clipes publicados QuedaLado/CaidoLado nos dois).
  - Não testado: voltar ao jogo ao vivo; celular físico; ataques do próprio dono a pé (não existe arma humana; só contam se marcarem UltimoCombate).
- **Ajustes pedidos pelo usuário (11/12/2026, depois da entrega):** "assim que o lobo morrer, o dono clica nele e clica em Voltar ao refúgio, ou dá uma poção de revive". Decisões:
  - Ida ao refúgio: **clique + automático** — o dono pode mandar na hora pelo menu; sem clique, continua indo sozinho após 10 s sem combate.
  - Abrir o menu: **chegar perto do lobo caído e tocar/clicar** (E no PC, toque no celular), como o Montar; só o dono vê.
  - Poção de reviver: **opção pronta, sem poção ainda** — botão apagado "sem poção" até existirem inventário e poções (sem inventar regra de item agora).
  - Reviver (quando existir): **50% da vida, só fora de combate** [PROVISÓRIO].
  - Vídeos: **sem textos sobre a tela do jogo** — o usuário quer ver a tela do jogador como ela é.
- **Lote "Menu do lobo caído" (11/12/2026) — lista APROVADA pelo usuário ("Aprovo a lista"); entregue, aguarda aprovação item por item.** Itens 1-5 aprovados pelo Codex (delegado). Place `Testes-loboancestral` salvo **v250** (v249 sem 2 correções visuais; voltar ao antes do lote: v248; backup `ServerStorage.Backup_MenuCaido_v248_2026-12-11`). Evidências: `BLENDER/Criaturas/Lobo_Ancestral_Ref/review/menu_caido_evidencias_11-12.txt`; vídeo `review/menu_lobo_caido_11-12.mp4` (tela limpa do jogador).
  - Código: `LoboKit_Servidor.luau` (`K.voltarRefugio`, `K.reviver`, `K.pocaoReviver`, `K.temPocaoReviver` = false até existir inventário; gancho de teste `reviverTeste`), `LoboKit_Cliente.luau` (aviso `Prompt_LoboCaido` criado só no cliente do dono, menu `MenuLoboCaido`, Montar desligado na tela do dono enquanto o lobo está caído/no refúgio), `ConfigKitLobo.Refugio.menuDist/reviverVida/reviverSemCombateSeg` [PROVISÓRIO: 12 studs, 50%, 5 s].
  - "Fora de combate" do reviver = dono E lobo 5 s sem combate (decisão técnica minha; a queda conta como combate).
  - Não testado: celular físico (só emulador do Studio); poção real (não existe item).
- **Pedido "Interação ao tocar no lobo" (decisões do usuário, 11/12/2026):** "quero a interação igual ao Adopt Me, porém ao nosso jogo" (só o princípio: tocar no próprio animal abre a lista de ações; visual do nosso jogo).
  - Menu **sempre, único**: substitui o aviso "Montar" (E) e o aviso do lobo caído na tela do dono.
  - Abrir: **tocar/clicar no corpo do lobo**, perto; E continua como atalho no PC.
  - Visual: **lista ao lado do lobo**, acompanhando-o na tela, no estilo do jogo (fantasia natural), sem copiar cores do Adopt Me.
  - Poção (pendente do lote anterior): **a queda conta como combate** — a poção só funciona 5 s depois da queda (como implementado).
- **Lote "Tocar no lobo" (11/12/2026) — entregue, itens 1-5 aprovados pelo Codex (delegado); aguarda o usuário.** Place Testes-loboancestral **v251** (volta v250); backup `Backup_TocarLobo_v250_2026-12-11`.
  - `kit/LoboKit_Cliente.luau`: menu `MenuLobo` (couro/madeira, 176 px) ao lado do lobo, no lado com mais espaço; lobo fora da tela = menu no meio. Abre só para o dono a pé, a até 10 studs (menor entre `Refugio.menuDist` e `Montaria.raio`), quando o PRIMEIRO objeto do raio do toque é o corpo do lobo (parede/chão na frente = não abre); E = atalho. De pé: MONTAR (some nadando) / DESCANSAR-LEVANTAR / FECHAR; caído: VOLTAR AO REFÚGIO / POÇÃO (apagada) / FECHAR; no refúgio não abre. Tocar fora fecha. Poderes escondidos com o menu aberto. Aviso "Montar" da sela desligado na tela do dono; botão do HUD só no refúgio (CHAMAR LOBO).
  - `kit/LoboMontaria.luau`: Comando "montar" (menu) usa a mesma função `montar`; recusa nadando ("O lobo está nadando") e longe ("Chegue mais perto do lobo").
  - Testes: cópia local + servidor local com 2 jogadores (outro jogador não monta/descansa/manda ao refúgio; dono longe recusado; perto monta). Evidências: `BLENDER/Criaturas/Lobo_Ancestral_Ref/review/tocar_lobo_evidencias_11-12.txt`; vídeo `review/tocar_lobo_11-12.mp4`.
  - Limitações: celular físico não testado; o botão "Descer" não respondeu ao toque simulado no Studio (lote antigo; fora deste); provisórios: 10 studs e o visual.
  - **Decisões do usuário (11/12/2026, após a entrega):** "esse menu ta muito formal, tem que ser algo mais puxado ao rpg" → formato **roda de ícones em volta do lobo** (nome embaixo de cada ícone), material **madeira escura entalhada + aro de ferro envelhecido**, fonte de fantasia. Distância de abrir **10 studs** (provisório) e **bloqueio de montar nadando** (menu e sela) mantidos.
- **Lote "Menu do lobo em roda" (11/12/2026) — entregue; itens 1, 2, 3 e 5 aprovados pelo Codex (delegado), item 4 (testes) pendente para o usuário; aguarda o usuário.** Place Testes-loboancestral **v252** (volta v251); backup `Backup_MenuRoda_v251_2026-12-11`.
  - `kit/LoboKit_Cliente.luau`: `MenuLobo` virou roda — medalhões de 60 px em arco por cima do lobo (205° a 335°, raio 92 no celular / 112 em tela alta), placa de nome (fonte Fantasy), abre crescendo (0,16 s), ícone afunda ao tocar; Poção cinza "Sem poção"; roda inteira presa na tela; lobo fora da tela = roda no meio. Lógica (quem abre, estados, distância, nadando) igual ao lote "Tocar no lobo". Servidor sem mudança.
  - Imagens: `kit/icones_menu/` (gerador `desenhar_icones.py`; ids em `ASSETS.txt`): sela, lua, fogueira, frasco, X e placa — publicadas na conta do usuário com a autorização da lista.
  - Evidências: `BLENDER/Criaturas/Lobo_Ancestral_Ref/review/menu_roda_evidencias_11-12.txt`; vídeo `review/menu_roda_11-12.mp4`.
  - Pendências: item 4 — o Codex queria toque real em 2 clientes da mesma sessão (a ferramenta não alcança os clientes do teste multijogador; feito: avaliação nos 2 clientes + toque real visitante/dono no Play local); PC sem emulador e celular físico não verificados.
  - Achado fora do lote: o painel do HUD mostra a vida com muitas casas decimais depois da recuperação (ex.: "Vida 122.762105400000011"), vindo da regeneração do lote "Refúgio da retirada".
  - Lição de teste: no emulador, a ferramenta de toque do Studio desloca X em −59 px; compensar (+59) para tocar em botões.
- **Lote "Roda comum dos animais (base no Lobo)" (11/12/2026), entregue; itens 1 a 5 aprovados pelo Codex (delegado); aguarda o usuário.**
  - **Decisões do usuário:** os ícones estavam "muito grandes". Ele quer a mesma roda em todos os animais do jogador, com moldura e ícones mudando conforme o animal, feita por um módulo comum, e um pedido para o chat de cada criatura.
  - **Place:** Testes-loboancestral **v255**. As versões 253 e 254 foram salvamentos automáticos do Team Create durante os patches. Para voltar ao estado antes do lote, use a **v252**. Backup: `Backup_RodaComum_v252_2026-12-11`.
  - **Módulo** `BLENDER/Criaturas/_Comum/menu_roda/MenuRodaAnimal.luau`, em `ReplicatedStorage.Comum` no place:
    - medalhões de 44 px, raio de 70 ou 84 px e placa de 64×18 em fonte 12;
    - a roda encolhe para caber na tela, sem erro em tela estreita;
    - ela se redispõe quando a altura da tela muda com a roda aberta;
    - um rótulo escrito como função só é avaliado depois que o modelo existe.
  - **Cliente:** `kit/LoboKit_Cliente.luau` passou a usar o módulo, com as mesmas ações e regras. O servidor não mudou.
  - **Gerador e pedidos:**
    - gerador de temas em `_Comum/menu_roda/desenhar_roda.py` (prévia em `previa/folha_temas.png`; nada publicado);
    - ficha do padrão em `DOCS/MENU-RODA-ANIMAIS.md`;
    - 10 pedidos `DOCS/pedidos/2026-12-11-*-roda-de-acoes.md`, retidos. Leão e Búfalo não têm place registrado.
  - **Evidências:** `review/roda_comum_evidencias_11-12.txt`. Vídeo: `review/roda_comum_11-12.mp4`.

## Pedido "Meus animais" (decisões do usuário, 12/12/2026) — lista APROVADA ("Aprovo a lista"); lote entregue, itens 1-4 aprovados pelo Codex (delegado); aguarda o usuário
- **Pedido:** "Não quero o Chamar lobo na tela". Ele quer um lugar que mostre todos os animais do jogador (com ele, no mundo ou no refúgio), e de onde se chama o lobo, sem avisos na tela. Na poção, quando não há poção, não aparece nada: o botão só não deixa clicar.
- **Decisões:**
  - abrir por um **ícone discreto de pata no canto**; tocar abre o painel "Meus animais" e tocar fora fecha;
  - a espera depois da queda aparece como um **anel enchendo no Chamar, sem texto**;
  - os lugares são **Com você / No mundo / No refúgio**, mais Caído ou Descansando. "Fazenda" vira o refúgio, como no RPG_01 ("refúgios são espaços particulares instanciados");
  - o painel é um **módulo comum** em `_Comum`, como a roda.
- **Entrega (12/12):**
  - Place `Testes-loboancestral` salvo **v259** (256–259 = salvamentos automáticos do Team Create durante os patches). Para voltar ao antes do lote: **v255**. Backup `ServerStorage.Backup_MeusAnimais_v255_2026-12-12`.
  - Módulo novo `BLENDER/Criaturas/_Comum/menu_animais/PainelMeusAnimais.luau` (`ReplicatedStorage.Comum`):
    - pata de 40 px em (12,38), desenhada com círculos (nenhuma imagem enviada);
    - painel de 236 px que encolhe ou desce para caber na tela;
    - retrato tirado com o animal visível, o último fica guardado e, sem nenhum, aparece a pata;
    - laço de 0,1 s só com o painel aberto;
    - Chamar sem texto e apagado enquanto o anel de 20 contas enche.
  - `MenuRodaAnimal.luau`: um botão apagado não reage (não afunda, não age, sem aviso).
  - `LoboKit_Cliente.luau`:
    - sem o botão CHAMAR LOBO na tela; o cartão do lobo foi registrado no painel ("comigo" = montado ou até 40 studs [PROVISÓRIO]);
    - a tecla R só chama quando pode;
    - a poção mostra "Poção", apagada e sem aviso.
  - O servidor não mudou.
  - **Evidências:** `review/meus_animais_evidencias_12-12.txt`. Vídeo: `review/meus_animais_12-12.mp4`.
  - **Não verificado:** aparelho físico, PC sem emulador e 2 jogadores.

## Pedido "Mochila de animais" (decisões do usuário, 12/12/2026) — lista APROVADA ("Aprovo a lista"); lote entregue; itens 1-3 APROVADOS PELO USUÁRIO em 12/12 ("Aprovo todos"; item 3 incluído, apesar de o Codex não ter provado a ordem do salvamento automático); place v260
- **Pedido:** "Quero algo como um inventário mesmo, uma mochila de animais", com uma parte de animais ativos, dividida entre os de combate e os da fazenda, mas sem esses nomes.
- **Decisões:**
  - parte de cima "Ao seu lado", com 2 espaços: **Guardião** (luta) e **Ajudante** (suporte, não luta), conforme a regra oficial de 1 de combate + 1 de suporte (RPG_01);
  - parte de baixo **Refúgio**, com os animais guardados;
  - formato **mochila em grade**: os 2 espaços grandes em cima e uma grade de quadrados embaixo, em couro e madeira;
  - **só mostrar**: trocar animais fica para um pedido próprio, porque é regra oficial pendente.
- **Entrega (12/12):**
  - Place `Testes-loboancestral` na **v260**: o salvamento automático do Team Create, às 18:47Z, já tinha gravado os patches. Meu `save_place` depois das aprovações respondeu "NotNeeded". Para voltar ao antes deste lote: **v259**. Backup `ServerStorage.Backup_Mochila_v259_2026-12-12`.
  - `PainelMeusAnimais.luau` agora desenha a mochila:
    - título "Mochila", em couro com costura;
    - em cima, "Ao seu lado", com os espaços Guardião e Ajudante (138x120);
    - embaixo, "Refúgio", com 8 quadrados [PROVISÓRIO];
    - espaço vazio mostra a pata;
    - `registrar` recebe `espaco`;
    - tamanho base 304x330, que encolhe ou desce para baixo da pata para caber na tela.
  - `LoboKit_Cliente.luau`: só a linha `espaco = "guardiao"`. O servidor não mudou.
  - A ficha comum `DOCS/MENU-RODA-ANIMAIS.md` diz agora "Poção" (apagada, sem reação), e não mais "Sem poção".
  - Evidências: `review/mochila_animais_evidencias_12-12.txt`. Vídeo: `review/mochila_animais_12-12.mp4`, com 49,5 s e 4 capítulos.
  - Não verificado: aparelho físico, PC sem emulador e 2 jogadores.

## Lote "Acabamento do HUD" (lista aprovada pelo usuário em 12/12/2026) — entregue; itens 1-3 aprovados pelo Codex (delegado); aguarda o usuário
- **APROVADO PELO USUÁRIO em 12/12 ("Aprovo todos"):** os itens 1, 2 e 3, na versão final: barras embaixo, mochila no alto, place v264.
- **Barras embaixo, mochila no alto (refeito em 12/12, pedido do usuário "Não quero que cubra o andar, deixe a barra abaixo na tela, e a mochila acima").** As barras de Vida e Energia ficam embaixo, no centro, entre o controle de andar e o pulo. A pata fica no alto, em (12,6). A mochila abre logo abaixo dela e termina antes do topo do controle de andar: o módulo comum lê a posição do analógico. Place v264, gravada pelo salvamento automático do Team Create antes da aprovação do Codex; para voltar, use a v263. Vídeo: `review/barras_baixo_mochila_alto_12-12.mp4`.
- **Mochila abaixo da pata (refeito em 12/12, pedido do usuário "pode ser acima, ou abaixo, não do lado").** A mochila agora abre logo abaixo da pata, alinhada a ela. Acima não há espaço, por causa da barra do Roblox e das barras do lobo. Em tela muito pequena ela encolhe até caber; o mínimo é 5%. A mudança está no módulo comum `PainelMeusAnimais._medir`. Place v263. Vídeo: `review/mochila_abaixo_pata_12-12.mp4`.
- **Vida e Energia em barras (refeito em 12/12, depois que o usuário reprovou os números).** Ele pediu: "prefiro vida e energia em barras. que decrescem". Agora são só barras, sem número, em couro e madeira: Vida vermelha e Energia dourada, no alto à esquerda (220x26). Ao perder, a barra cai na hora e um rastro claro desce devagar; ao ganhar, enche suave. No PC, o texto de ajuda das teclas continua, sem os números. O servidor não mudou. Vídeo: `review/barras_vida_energia_12-12.mp4`.
- **Mochila abaixo da barra de Vida:** `PainelMeusAnimais._medir` (módulo comum) passa a começar a mochila na altura da pata (y 38), e não em y 8. No celular, a mochila tem 264x287 a partir de (60,38), e a barra de Vida (y 6..30) fica à vista.
- **Place:** v261 com os números inteiros. As barras ficaram na **v262**, que o salvamento automático do Team Create gravou às 19:27Z, antes da aprovação do Codex (19:28Z); o meu save depois disso não teve nada a acrescentar. Para voltar: v261 (números) ou v260 (antes do lote). Backup em `ServerStorage.Backup_HUD_v260_2026-12-12`.
- **Evidências:** `review/acabamento_hud_evidencias_12-12.txt`. Vídeo: `review/acabamento_hud_12-12.mp4` (20 s, 3 capítulos).
- **Não verificado:** aparelho físico, PC sem emulador e 2 jogadores.

## Lote "HUD montado" (12/12/2026) — APROVADO PELO USUÁRIO ("Aprovo todos"), place v266
- **Decisões do usuário:**
  - Correr e Passo com desenho, como os poderes.
  - Descer no mesmo lugar, em couro, com seta.
  - Só as barras do lobo, sem a Vida do cavaleiro.
  - Mochila igual montado.
- **Item 1 — Correr e Passo:** quadrados iguais aos dos poderes, com desenho e sem texto. Correr é uma pegada com linhas de velocidade; Passo são duas pegadas com uma seta para o lado. Acendem em verde quando ligados. Os desenhos são feitos por código (`IconesLobo`, gerados por `gerar_icones_lobo.py`), sem asset.
- **Item 2 — Descer:** moldura de couro com uma placa de madeira por dentro, como os espaços da mochila, seta para baixo e aro de ferro. Fica no alto à direita, na mesma borda de antes. Tem 64x48 (antes, uma pílula de texto de 96x48).
- **Item 3 — testes e salvamento:** testado no celular emulado; nada cobre o andar, o pulo, as barras ou os poderes. Place salvo na **v266**, depois das duas aprovações; para voltar, use a v264.
- **Vídeo:** `review/hud_montado_12-12.mp4`. **Evidências:** `review/hud_montado_evidencias_12-12.txt`.

## Lote "HUD no PC" (12/12/2026) — APROVADO PELO USUÁRIO ("Aprovo todos"), place v267; o teste num PC de verdade ainda não foi feito
- **Decisões do usuário:** "PROXIMO LOTE, APROVO A SUA SUGESTAO", com ícones e a letra da tecla; a barra de vida do Roblox fica como está.
- **Item 1 — a pé no PC:** o bloco de texto saiu (teclas, NOITE/dia e números do bônus). Os poderes ficam numa fileira embaixo à direita (Z X C V B, 48 px), com a tecla no canto, recarga e clique. O Descansar mostra "H", e as recusas aparecem no aviso.
- **Item 2 — montado no PC:** a faixa de texto saiu. Correr (Shift) e Passo (Ctrl) ficam acima da fileira e o Descer (E) no alto à direita, todos com a tecla no canto.
- **Item 3 — PENDENTE:** o teste num PC de verdade fica com o usuário, porque o Studio está no emulador. O PC foi simulado com o atributo `TesteForcarPC`.
- **Place:** v267, gravada pelo salvamento automático do Team Create com os scripts já aprovados. Para voltar, use a v266.
- **Vídeo:** `review/hud_pc_12-12.mp4`. **Evidências:** `review/hud_pc_evidencias_12-12.txt`.

## Lote "Lobo no mapa do jogo" (12/12/2026) — APROVADO PELO USUÁRIO ("Aprovo", 12/12, inclusive manter o ensaio do Lobo Ártico desligado); rpg_roblox com o Lobo na v671 (salvamento automático do Team Create)
- **Decisões do usuário:**
  - pacote limpo;
  - territórios por marcadores;
  - "1 alcateia, e lobos solitarios espalhados";
  - lobo do jogador ao entrar, como no teste, até existir o sistema de domar;
  - "Voce consegue importar no rpg_roblox e abrir tambem, lhe dou permissao para tud que precisa fazer".
- **Código** (`LoboKit_Servidor` hash 502320699; clientes e montaria):
  - A pasta do jogo agora é `Workspace.Fauna_LoboAncestral`.
  - O modelo-base fica em `ServerStorage.LoboAncestral_Modelo`, com o atributo `AlturaPivo`.
  - Cada jogador recebe o seu lobo ao entrar, e o lobo some quando ele sai. Se o dono volta com o lobo no refúgio, o tempo do refúgio continua.
  - A peça `TerritorioLobo` gera uma alcateia de 3; a peça `LoboSolitario` gera 1 lobo selvagem.
  - O corpo some em 15 s e a toca renasce em 90 s [PROVISÓRIO; `ConfigKitLobo.Mapa`]. Um marcador tirado do mapa leva os lobos dele.
- **Testes-loboancestral:**
  - Teste com 2 jogadores aprovado: cada jogador ganhou o seu lobo; quem saiu perdeu o lobo; o solitário morto renasceu em 111 s.
  - Place salvo na **v270** (para voltar: v267).
  - `ServerStorage.PACOTE_LoboAncestral` guarda a cópia do que vai para o jogo, com LEIA-ME.
- **rpg_roblox (114230639394991):**
  - O pacote foi copiado e distribuído (os hashes conferem).
  - Territórios nas tocas que o mapa já tinha: alcateia na `Habitats.Toca_Lobo_1` (1029,-520); solitários nos `Exp_Lobos.Territorio_Lobos` 11, 4, 7, 9 e 14.
  - O ensaio do Lobo Ártico (`Teste_LoboArtico`) cobria o HUD. Só `Controle_Cliente` e `Kit_Cliente` foram **desligados** (Enabled=false, atributo `DesligadoPor`).
  - O Team Create salvou sozinho a **v671**, já com tudo isso. Para voltar: v669 ou v670.
  - Não chamei `save_place` no rpg_roblox: o Codex pediu a autorização explícita do usuário.
- **Clipes:** 58 publicados. Os 13 não publicados não são usados pelo código.
- **Vídeo:** `review/lobo_no_mapa_12-12.mp4`. **Evidências:** `review/lobo_mapa_evidencias_12-12.txt`.
- **Fechamento (12/12):** o usuário aprovou e pediu para terminar tudo sem perguntar ("nao quero que me pergunte se aprova"). Reabri o rpg_roblox e conferi: o Lobo está lá (servidor com hash 502320699, 1 TerritorioLobo e 5 LoboSolitario, modelo-base presente) e o ensaio do Ártico está desligado. Salvei a **v672**. Para voltar: v669. O teste com 2 jogadores no rpg_roblox não foi feito: o place usa 9,6 GB e o PC tinha cerca de 8,7 GB livres. O teste com 2 jogadores foi no place de testes.

### Vídeo da vivência na floresta (14/12/2026, só leitura no rpg_roblox v672)
- Vídeo `BLENDER/Criaturas/Lobo_Ancestral_Ref/review/lobo_vivencia_floresta_14-12.mp4` (8 capítulos) e mapas `review/lobo_mapa_territorios_14-12.png` e `review/lobo_mapa_trilhas_14-12.png` (trilhas reais, 1 posição por segundo). Nada foi alterado nem salvo.
- Visto funcionando: lobo do jogador acompanha; alcateia calma na toca quando o jogador fica a ~120 studs (passeia, deita); alcateia avisa/cerca/pressiona quando o jogador chega perto; solitários patrulham, lambem e dormem (o Solitário 5 dorme na beira da água); lobos a mais de 300 studs de qualquer jogador ficam parados (pausa de desempenho).
- **Achado (a corrigir, não corrigido):** o lobo do jogador guarda "atacou o dono" sem limite de tempo/distância. Depois que um solitário atacou o jogador, o lobo do jogador saiu de perto do dono e foi atrás de lobos selvagens a 124 e até 1600 studs ("alvo -> Lobo_Solitario (atacou o dono)", "Perseguir (alvo a 1600.4)"), e puxou briga com a alcateia. Contraria a regra 19 (animal de jogador não começa briga; defende o dono). Os teleportes do teste exageram a distância, mas a falta de limite existe.
- Sem presas (cervo, lebre, Javali Silvestre) a menos de 250 studs de nenhum território: a caça da alcateia não tem o que caçar no mapa atual. Só o Solitário 5 tem água por perto (beber).
- Há 47 pontos antigos de lobo no mapa (Territorio_Lobos_1-16, Toca_Lobo_2-10, Ninho_Elevado_1-18) sem lobo; só 6 estão em uso.

### Decisões do usuário (14/12/2026) — lote "Lobos vivos na floresta e ovo"
- **Selvagens mordem parados:** o lobo selvagem para e morde o jogador, em vez de só rodear/cercar.
- **Passeio:** rotas entre pontos de lobo do mapa (os 47 pontos antigos); a alcateia anda junta; voltam à toca para dormir.
- **Agressão:** ao ver um jogador a até ~45 studs, corre e morde, sem rosnar antes [números PROVISÓRIOS].
- **Ovo:** ninho na Toca_Lobo_1, guardado pela alcateia; cada jogador pega 1 ovo; para ele, o ninho volta em 30–60 min (regra oficial).
- **Depois do ovo:** vai para a mochila; ao usar, choca em pouco tempo e nasce o Lobo Ancestral adulto do jogador (filhote/estágios ficam para outro lote).
- **Lobo inicial:** ninguém ganha lobo ao entrar; só pelo ovo (regra de 14/12).
- Também neste lote (correção da regra 19): o lobo do jogador não persegue longe quem atacou o dono.

## Lote "Lobos vivos na floresta e ovo" (14/12/2026) — modo automático: itens 1–5 APROVADOS PELO CODEX (delegado); aguarda o usuário
- **1. Seu lobo fica perto (aprovado pelo Codex, delegado, rodada 2).**
  - Na defesa, a "coleira" passa a ser o DONO: o lobo esquece o inimigo que está a mais de 35 studs do dono e volta (`ConfigKitLobo.Defesa.raio` [PROVISÓRIO]).
  - Se o dono está fora do mundo, morto ou renascendo, a defesa termina na hora.
  - Corrige o bug do vídeo de 14/12, em que o lobo perseguia o inimigo até 1600 studs.
- **2. Selvagens agressivos (aprovado pelo Codex, delegado, rodada 2).**
  - O selvagem que vê um jogador a até 45 studs (`Selvagem.ataqueRaio` [PROVISÓRIO]) corre até ele, sem rosnar antes (`VidaSelvagem.aviso=false`), e morde PARADO.
  - Contra jogador, Mordida e Garra ficam bloqueadas enquanto o lobo anda; ele não rodeia nem flanqueia.
  - Persegue até 70 studs do posto.
  - Lobo dormindo só acorda a 24 studs (regra de 10/12, mantida).
- **3. Passeio (aprovado pelo Codex, delegado, rodada 2).**
  - Nova atividade "viajar" (peso: dia 4, noite 5). O líder ou o solitário vai a um ponto de lobo do mapa entre 60 e 320 studs; a alcateia vai a no máximo 350 studs da toca.
  - Pontos: `Territorio_Lobos_*`, `Toca_Lobo_*`, `Ninho_Elevado_*`, `TerritorioLobo` e `LoboSolitario`.
  - O grupo acompanha o líder.
  - "Dormir" longe da toca vira "voltar". Ao chegar à toca, os lobos dormem sozinhos.
- **4. Ninho (aprovado pelo Codex, delegado, rodada 1).**
  - O servidor cria o `Ninho_LoboAncestral` na peça `NinhoLobo`, ou ao lado do 1º `TerritorioLobo`.
  - Com um selvagem vivo a até 40 studs, aparece "Os lobos protegem o ovo".
  - Pegar o ovo leva 1,5 s. Cada jogador pega 1 ovo; para ele, o ninho volta em 30–60 min.
  - O servidor recusa quem já tem ovo ou lobo, ou está longe.
- **5. Ovo choca (aprovado pelo Codex, delegado, rodada 1).**
  - `LoboInicial=false`: ninguém ganha lobo ao entrar.
  - Botão "Chocar ovo de lobo" no alto da tela. O ovo treme por 10 s (`Ninho.chocarSeg` [PROVISÓRIO]), a casca racha e nasce o Lobo Ancestral adulto do jogador. O servidor valida tudo.
- **Extra:** os lobos selvagens não mostram mais o botão "Montar". O modelo-base trazia o botão; o servidor já recusava.
- **6. Place.**
  - Testes-loboancestral salvo na **v275**. Para voltar: **v270**. As v271–v274 são salvamentos automáticos de hoje.
  - Hashes: Servidor 185038/973443262; LoboIA 115041/260663189; Config 27418/1188707368; Cliente 89325/2025178558.
  - **rpg_roblox NÃO alterado** (pendente com o usuário): precisa de nova autorização. Tirar o lobo grátis muda o jogo principal.
- **Pendências:**
  - o ovo e o lobo chocado só duram a sessão do servidor (falta salvar com DataStore, sistema novo);
  - o ovo tem botão próprio, fora da mochila comum (`_Comum` é compartilhado);
  - falta testar com 2 jogadores;
  - o place de testes só tem 3 pontos de rota; o rpg_roblox tem cerca de 53.
- **Vídeos:** `review/lobo_lote_vivos_ovo_14-12.mp4` (5 capítulos) e `review/lobo_lote_vivos_ovo_correcoes_14-12.mp4` (itens 2 e 3 refeitos).

### Decisões do usuário (14/12/2026) — Refúgio com portal
- "no caso ele vai para o refugio, que é acessivel ao jogador por um portal".
- O ovo pego no ninho vai direto ao Refúgio e choca lá; o lobo nasce no Refúgio e é chamado pela mochila.
- Refúgio = área própria de cada jogador (só ele entra), separada do mapa, no mesmo servidor.
- Salvar entre sessões (DataStore, com teste de falha): ovos e animais do Refúgio.
- Portais: o usuário pediu outras ideias (em aberto).
- Portais (decisão do usuário, 14/12): árvore-portal ancestral na Floresta Ancestral (ideia 1) + item portátil (pedra de chamado) que "so pode ser pego com missoes e materiais". Missões (M5) e crafting (M4.1) ainda não existem no jogo: a forma de conseguir o item fica para esses marcos.

### Lote "Refúgio com portal" (14/12/2026) — modo automático (regra 18)
Lista aprovada pelo usuário ("Aprovo"). Feito só no place `Testes-loboancestral`. Módulo novo `studio/kit/LoboRefugio.luau` (filho do `LoboKit_Servidor`) e `LoboRefugio_Cliente.luau` (StarterPlayerScripts); config `RefugioPortal` no `ConfigKitLobo` [números PROVISÓRIOS].
- **1. Árvore-portal ancestral.** Árvore de peças (tronco com musgo, raízes, copa, oco escuro com véu brilhante, luz, vagalumes). Fica no marcador `PortalRefugio`; sem ele, perto do SpawnLocation. Segurar 0,6 s entra. O servidor recusa: já dentro, dados não carregados, montado, em combate (8 s).
- **2. Refúgio de cada jogador.** Clareira própria longe do mapa (vaga por jogador; raio 70), cercada de árvores, com ninho e árvore de saída "Voltar à floresta". Lobo solto entra junto; lobo guardado aparece descansando. Chamar (mochila) dentro devolve o lobo com vida cheia. Saindo, o lobo vem junto e o jogador sai de costas para a árvore. Morrer dentro: renasce fora. Intruso é mandado ao início (código pronto, sem teste com 2 jogadores).
- **3. Ovo choca no Refúgio.** Pegar o ovo no ninho não dá mais o botão "Chocar" no mapa: o ovo vai ao Refúgio e choca em 180 s [PROVISÓRIO], com contagem. Ao nascer, troca ovo→lobo nos dados, o lobo nasce ao lado do ninho e fica guardado (Chamar liberado na hora).
- **4. Pedra de chamado.** Só pelo comando de teste `ref pedra` (missões/materiais não existem). Botão de pedra na tela; abre um arco de pedras com véu por 12 s, só o dono entra; recarga 180 s; recusa em combate, montado, no ar ou dentro do Refúgio.
- **5. Salvar entre sessões.** DataStore `LoboRefugio_v1`, chave `u_<userId>` = {ovo, lobo, pedra, ninhoVolta, v}. Leitura: 4 tentativas; se falhar, não salva nem recebe nada e tenta ler de novo a cada 60 s. Gravação: UpdateAsync, 3 tentativas, depois fica pendente (30 s); salva ao sair e no fechamento do servidor. Conflito de sessões: mescla (não perde lobo, pedra nem ovo). No Studio o DataStore é recusado (erro 7): o mesmo código usa uma memória. Testes T1–T7 passaram (sair no meio da chocagem, leitura falhando, gravação falhando, conflito, entrar com lobo salvo, releitura automática).
- **5 (correções do Codex).** Gravações em fila por jogador, com revisão local: uma gravação lenta não desfaz o que mudou durante ela (teste A: o lobo nasce no meio de uma gravação atrasada e fica). Se a gravação falha ao sair, os dados ficam pendentes no servidor (nova tentativa a cada 30 s e ao fechar); quem volta, mesmo durante as tentativas, recebe esses dados, e a saída antiga não apaga nada da sessão nova (testes B1, B2 e C).
- **Aprovação:** itens 1–6 **aprovados pelo Codex (delegado)**, não pelo usuário (item 5 na rodada 3; item 6 na rodada 2).
- **Place:** Testes-loboancestral salvo na **v282** (para voltar: **v275**; v276–v281 são salvamentos automáticos da mesma sessão). Hashes: LoboRefugio 34913/2101219816; LoboKit_Servidor 188608/843467566; LoboRefugio_Cliente 3773/1220601921; ConfigKitLobo 27943/73586194; LoboIA e LoboKit_Cliente sem mudança. rpg_roblox não foi tocado.
- **Comandos de teste** (`LoboKitTeste:Invoke("ref", ...)`): pedra, pedraReset, falhar n, atraso s, pendente, fimOvo s, dados, memoria, memoriaSet, versaoMemoria, limpar, salvar, recarregar, saiuDoJogo, sair.
- **Vídeo:** `review/lobo_refugio_portal_14-12.mp4` (5 capítulos).
- **Pendências com o usuário:** teste com DataStore real (ligar "Studio Access to API Services" é configuração de segurança) e de fechar o servidor; ovo e pedra fora da mochila comum (`_Comum` é compartilhado); conseguir a pedra por missões/materiais (M4.1/M5); marcador `PortalRefugio` e importação no rpg_roblox; teste com 2 jogadores; vento nas folhas (regra 11); visual das árvores em peças simples.


### Decisões do usuário (14/12/2026) — Refúgio no rpg_roblox
- O visual do place de testes era só demonstração; vale o funcionamento.
- Sem lobo grátis: "O jogador so tem o ninho no começo, e depois precisa colocar o ovo que conseguiu". O Refúgio começa com o ninho vazio; o ovo pego no ninho selvagem fica com o jogador até ele colocá-lo no ninho; só então choca.
- Portal: véu de luz no oco da Árvore Ancestral que já existe (`Floresta_Blender.Arvore_Ancestral`, `Oco_LOD0` em 1447, 68, −6), com vagalumes e o botão ao pé da árvore.
- Refúgio por dentro: montado com peças do próprio mapa (árvores, pedras e plantas de `Floresta_Blender`).
- Salvar o rpg_roblox no fim do lote: permitido pelo usuário (anotar a versão anterior; M0 viu v673).
- M0 (só leitura): o rpg_roblox tem o kit do Lobo de 12/12 (servidor 174263 bytes, sem ninho/ovo/Refúgio) e nenhum marcador `PortalRefugio`.

## Lote "Refúgio no rpg_roblox" (14/12/2026): modo automático (regra 18), itens 1–6 aprovados pelo Codex (delegado), aguarda o usuário
- Onde: rpg_roblox (place 114230639394991), Team Create. Salvo na **v681**; para voltar, use a **v673** (17:52, antes do lote). As v674–v680 são autosaves desta sessão, feitos pela mesma conta, que era a única no place.
- Backup das versões antigas: os 6 scripts do Lobo de 12/12 (commit 554772f) estão desligados em `ServerStorage.LoboAncestral_Backup_1412`.
- Scripts trocados pelos do repositório, com hash conferido no Studio:
  - LoboRefugio 50785/1177893449 (novo, ModuleScript em LoboKit_Servidor);
  - LoboRefugio_Cliente 4932/1660776906 (novo, StarterPlayerScripts);
  - LoboKit_Servidor 188752/1040071714;
  - ConfigKitLobo 29197/238229151;
  - LoboKit_Cliente 89325/2025178558;
  - LoboIA 115041/260663189.
- O que mudou:
  1. **Sem lobo grátis** (`LoboInicial=false`).
     - O marcador do ninho passou de `NinhoLobo` para `NinhoLoboAncestral`, porque o nome antigo já existe em `Montanhas_Altas.Territorios_Lobos.*` (outro sistema). Com o nome antigo, o ninho caía a 4100 studs da alcateia, sem guarda.
     - O ninho agora fica ao lado da toca da alcateia (1039, 35, −520), guardado pelos 3 lobos.
  2. **Ovo carregado.**
     - Quem pega o ovo sai com ele (ícone na tela, salvo como `ovo={carregando=true}`) e só ele aciona "Colocar ovo" no ninho do próprio Refúgio.
     - Depois de colocado, choca em 180 s (provisório) e o lobo nasce no ninho.
     - Ovo carregado não choca sozinho.
  3. **Portal na Árvore Ancestral** do mapa.
     - Véu verde-água no oco (centro 1450,8, 85, 11,3; virado a 62°; 24×36).
     - O botão "Entrar no Refúgio" fica no pé da árvore (≈1461, 19, 31), com luz e vagalumes que sobem.
     - **Limitação medida:** o oco fica ~65 studs acima do chão e nenhum ponto do chão o enxerga, porque raízes, tronco e árvores próximas tapam. A foto do véu no vídeo foi feita com as árvores escondidas só no cliente de teste. A entrada é marcada pela luz no pé.
  4. **Refúgio com peças do mapa.**
     - É uma clareira por jogador, acima da Floresta (origem 300, 900, −1200; grade de 6 colunas a cada 450 studs).
     - Chão de Terrain Grass. Árvores, arbustos, samambaias e capim vêm do `Floresta_Blender`, com as tags do vento. Flores e cogumelos vêm de `ServerStorage.Vegetacao`. Pedras, tronco e toco vêm da Biblioteca.
     - A saída é a `Raiz_Arco_A`, com véu e o botão "Voltar à floresta". O ninho é o `Ninho_Elevado_B`, sem os ovos que vinham na malha.
     - A clareira é montada ao entrar e apagada 20 s depois de o dono sair.
  5. **Pedra de chamado** igual ao lote anterior (dada só pelo comando de teste).
  6. **Salvamento entre sessões no DataStore real** (`LoboRefugio_v1`; o Studio do rpg_roblox tem acesso à API).
     - Correção pedida na conferência do Codex: quando uma gravação é refeita por mudança local, o ovo já colocado por outra sessão vence o ovo carregado local, e os atributos do jogador acompanham.
- Testes em Play, com o DataStore real e a chave da conta do usuário:
  - entrar sem lobo;
  - guardas recusam o ovo; derrotados pelo comando de teste `morrer`, o ovo pode ser pego;
  - entrar pelo pé da árvore;
  - colocar o ovo; nascimento com o comando de teste `fimOvo`;
  - Chamar, sair com o lobo, a pedra e o portal;
  - fechar e reabrir o Play mantém lobo, pedra e ovo carregado;
  - mescla concorrente (gravação lenta, outra sessão colocando o ovo e mudança local): fica o ovo colocado e a pedra.
  - O registro de teste foi zerado no fim (v38: sem lobo, sem pedra, sem ovo).
- Vídeo: `review/lobo_refugio_rpg_14-12.mp4` (124,7 s, 6 capítulos).
- Opinião do Codex sobre o vídeo: pede para conferir guardas ainda de pé na coleta (foi o comando de teste), a câmera tapada pelas raízes no pé da árvore e a falta de prova visual da reconexão.
- Pendente com o usuário: aprovar item por item; teste com 2 jogadores; ovo e pedra na mochila comum (`_Comum`); commit.

### Decisões do usuário (14/12/2026) — Refúgio com progressão (ideia nova)
- Pedido do usuário:
  - Refúgio maior, com menos árvores, mais espaço limpo e rios.
  - Os animais guardados vivem lá como na floresta.
  - Progressão por regiões. No nível 1 só existe a Floresta Ancestral. Para ter um animal da Montanha, a Montanha precisa estar liberada no Refúgio, por missões.
  - A Floresta também exige missões (exemplo dele: "mate N lobos e faça tal armadura").
- Decidido:
  - **Como liberar:** missão + moedas do jogo. A missão libera e as moedas pagam a obra. Isso concilia com o OFICIAL do RPG_01, "Refúgio privado... ampliações compráveis". Robux nunca libera região (regra 13).
  - **Antes da 1ª missão:** uma pequena clareira com o ninho (rio pequeno e saída). Dá para chocar o primeiro ovo. A missão amplia para a Floresta.
  - **Ovo de região não liberada:** espera no inventário e só choca depois de liberar a região. Nunca se perde.
  - **Tamanho da Floresta do Refúgio:** raio de 160 studs (hoje são 70).
  - **Regiões futuras:** ficam no mesmo Refúgio, ao lado. A Floresta fica no centro, e cada região nova abre na borda, com passagem natural. Os animais de cada região vivem nela.
  - **Primeira entrega:** o lote 1 é o Refúgio novo da Floresta (maior, campo aberto, rio, árvores nas bordas) com o lobo vivendo lá. Missões e desbloqueios ficam no lote 2.
- Atenção:
  - O OFICIAL "Nenhum bioma exige nível de desbloqueio" (RPG_01) vale para o MUNDO aberto. A trava é só da região dentro do Refúgio.
  - Sistema de missões e criação de armaduras ainda não existem (armaduras com estilos/peças OFICIAIS, receitas PENDENTES). A missão da Floresta (N lobos + armadura) depende deles. Os números são [A TESTAR].

## Lote 1 "Refúgio da Floresta r160" (14/12/2026): modo automático (regra 18). Itens 1, 2, 3, 4 e 6 aprovados pelo Codex (delegado); item 5 ACEITO PELO USUÁRIO como está (14/12)

Aprovação do lote pelo usuário: "Aprovo o lote 1". Clipes publicados: nenhum. O rpg_roblox foi salvo na **v692**. Para voltar, use a **v681**, o último save antes do lote; as versões 682 a 692 são autosaves do Team Create desta sessão. Vídeo: `review/lobo_refugio_r160_14-12.mp4` (2:19,7, 8 capítulos).

O que mudou nos scripts do kit:
- **ConfigKitLobo**: `RefugioPortal.raio = 160`, origem y 901,5, `rio` (rasos com meia largura 11 e fundura 4,5; trecho fundo com meia largura 14 e fundura 8,5 em x 20..70; beira 4), `passagens = 3`, `vida` (pesos passear 5, olhar 3, beber 2, lamber 2, dormir 1; passo 12..32; receber depois de 1,2 s; junto 7).
- **LoboRefugio.construirComMapa** foi reescrito.
  - Terreno: grama até R−14 e chão de mata, sem capim, de R−14 a R+30.
  - Barranco atrás da parede. Morro de grama em R+34 só atrás das 3 passagens.
  - Rio de água de verdade, cheio por voxels, com beira de lama.
  - 8 grupos de 3 árvores na borda, 10 árvores no fundo, 2 bosquetes na margem e 5 árvores atrás de cada passagem: 45 árvores no total.
  - Mata, flores e pedras do mapa.
  - Ninho perto do rio, a 26 studs do eixo.
  - Saída: arco de raízes com véu em (0, −130).
  - Passagens `Passagem_Regiao1..3` (L, S e O), com o atributo `RegiaoFutura`, fechadas por pedras e mata.
  - O lobo guardado vive na clareira.
  - `apagarArea` agora limpa até R+56.
- **LoboIA**: novo modo `refugio`.
  - Quando o dono entra, o lobo vai até ele.
  - Depois escolhe sozinho entre passear, olhar, beber na margem mais perto, lamber e dormir.
  - Para lamber ou dormir, primeiro se afasta da beira do rio.
  - O gancho de teste é `I.forcaRot`.
- **LoboKit_Servidor**: o Chamar tira o lobo do modo do Refúgio antes de mostrá-lo.

Testes no Play (rpg_roblox, emulador iPhone):
- Água do rio: 31 de 31 pontos. Fundura de 2 nos rasos e 6 no trecho fundo; o lobo nada a partir de 5,2.
- Log da vida do lobo, na ordem: vive na clareira → veio ao dono (8,5) → lamber → olhar → passear → beber (50 s) → dormir.
- Entrar funciona. Sair funciona com e sem Chamar; com Chamar, o lobo sai junto e fica a 6 studs.
- Os dados (lobo e pedra) continuam depois de reiniciar o Play.
- O prompt da saída some quando a câmera fica presa nas raízes do arco e não enxerga o véu. Isso só aconteceu no teletransporte do teste.

Desempenho (item 5, PENDENTE). Triângulos e draw calls com o mesmo método nos dois casos; o FPS do Studio em segundo plano fica preso em cerca de 14 e não serve para comparar:

| Refúgio | Triângulos (média) | Draw calls |
|---|---|---|
| Antigo (r70) | ~187 mil | ~101 |
| Novo (r160) | ~219–255 mil | ~138–157 |
| Floresta do mapa (referência) | 162–223 mil | 231–259 |

- O capim decorativo do terreno pesa cerca de 80 mil triângulos. As árvores pesam cerca de 80 mil.
- Para chegar ao critério "igual ou melhor que antes", seria preciso cortar o campo de grama ou a mata. Essa decisão fica com o usuário.

Opinião do Codex sobre o vídeo (não é aprovação):
- Pediu mais identidade visual para o ninho.
- Não deu para ver nos quadros a fundura do rio, as passagens nem o lobo deitado.

Decisão do usuário (14/12/2026) sobre o item 5: "Aceitar como está". O peso maior que o do Refúgio antigo fica aceito; não cortar o campo de grama nem a mata.

Pendentes com o usuário:
- Aprovar os itens 1–4 e 6 um por um.
- Teste com 2 jogadores.
- Commit.

## Lote "Árvore Ancestral no Refúgio e vegetação" (15/12/2026) — modo automático (regra 18). Itens 1–4 aprovados pelo Codex (delegado); item 5 (salvar) feito com autorização do usuário: v698

Pedido do usuário (15/12): "a mesma árvore ancestral que tem no mundo de verdade, deve ter no refúgio" e "vi que tem diversas rochas flutuando. Quero que deixe dez agentes para cuidar das árvores, matinhos, pedras e outras vegetações". Decisões do usuário no início: a árvore **vira a saída** (no lugar do arco de raízes); os **10 agentes só conferem**, e o chat principal corrige.

- **Árvore Ancestral como saída.** O Refúgio clona `Floresta_Blender.Arvore_Ancestral` com escala 0,3 (`RefugioPortal.arvoreRefugio`), com o oco virado para o centro e o tronco na borda norte. O véu `VeuSaida` fica no oco. O botão "Voltar à floresta" fica no pé (`PeSaida`). Sem a árvore no mapa, volta o arco antigo. Junto: chão sob as raízes de trás, barranco cortado só junto ao tronco, grama do campo devolvida e nenhuma árvore da borda sob a copa.
- **Conferência por 10 agentes** (somente leitura, por setor). Achados:
  - pedras grandes sobre a calha do rio nas passagens leste e oeste, e uma na beira do trecho fundo;
  - pedras e árvores do barranco assentadas pela altura do centro;
  - 7 pares de troncos sobrepostos;
  - ninho, uma flor e um arbusto enterrados num monte de terra (o `FillCylinder` do ninho);
  - mato dentro de pedras e dentro da água;
  - 2 árvores atravessando a Ancestral e raízes sobre o vazio.
- **Correções em `construirComMapa`:**
  - `por` desce a peça até o chão mais baixo sob o contorno (8 amostras, limite de 25% da altura);
  - `arvore()` impõe distância mínima de 17 entre troncos (`arvoreDistMin`);
  - `pedra()` afunda mais 15% da altura (`pedraAfundar`);
  - nas passagens com rio, as pedras vão para as duas margens e a calha fica livre;
  - as pedras da beira saem da calha e da lama;
  - plantas dentro de pedras são retiradas;
  - o ninho só troca grama por terra, sem mudar a altura;
  - flores e mato ficam longe do ninho.
- **Testes (Play, rpg_roblox):**
  - entrar e sair pela árvore funciona (o jogador volta a 5,1 studs do portal do mundo);
  - nenhuma peça tem água embaixo;
  - nenhum par de troncos fica a menos de 12;
  - o topo do ninho fica 2,5 acima do chão (antes, 1,5 abaixo);
  - ficaram 28 árvores (antes, 45).
- **Peso no centro:** 170–245 mil triângulos (antes, ~219 mil de média) e 136–218 draw calls (antes, 138–157). Os materiais da Árvore Ancestral sobem os draw calls.
- **Vídeo:** `review/lobo_refugio_arvore_15-12.mp4` (41 s, 11 capítulos). Aviso: `lobo_refugio_arvore_aviso1.mp4`.
- **Opinião do Codex sobre o vídeo:**
  - a árvore e as pedras corrigidas parecem boas;
  - o véu fica meio escondido pelas raízes;
  - o botão no pé não aparece nos quadros;
  - não houve quadros para os capítulos de matinhos e ninho.
- **Salvar:** o Codex barrou, porque a regra 18 só autoriza salvar `Testes-loboancestral`. Os scripts estão aplicados no Studio do rpg_roblox, mas sem `save_place`. Atenção: o Team Create faz autosave. A última versão salva conhecida é a v692, que serve de volta.

Decisão do usuário (15/12/2026), depois do lote acima: "tire todas as pedras, todas". Feito com `RefugioPortal.semPedras = true`:
- `pedra()` não coloca nenhuma `Pedra_*`, nem as da beira do rio nem as das passagens.
- A cópia da Árvore Ancestral perde a parte `Pedras_LOD0`.
- O tronco caído e o toco continuam, porque não são pedras.
- As passagens ficam fechadas só pelas paredes invisíveis e pelo mato.

Teste no Play: 0 peças "Pedra" no Refúgio, 716 peças no total. Vídeo: `review/lobo_refugio_sem_pedras_15-12.mp4`. Salvar: o usuário autorizou ("Sim, salvar", 15/12). rpg_roblox salvo na **v698** (as versões 693–697 são autosaves do Team Create), volta v692. Scripts conferidos antes de salvar: LoboRefugio 65733/1467218225, ConfigKitLobo 30510/738753871.

## Lote 2 do Refúgio: missões e desbloqueios (15/12/2026) [PROVISÓRIO]

Pedido do usuário: "Faça todos os lotes junto ao Codex, estes 6. Depois me mande" (modo delegado, regra 18).

**Bloqueio e decisão.** No rpg_roblox não existe arma do jogador nem moeda, então "derrotar N lobos + pagar moedas" seria impossível hoje. O usuário escolheu a "missão possível hoje": colocar o primeiro ovo de lobo no ninho do Refúgio abre a Floresta. Moedas e abates já são conferidos, mas valem 0 até existir economia e arma.

**Itens**
1. **Sem lobo de graça.** Já valia (`LoboInicial = false`, de 14/12). Testado: entra sem lobo.
2. **Floresta trancada.** O Refúgio r160 continua o mesmo. Enquanto `regioes.floresta` não abre, a pasta `CercaClareira` fecha uma cápsula entre (0,−106) e (−26,−18), com raio 30 (`RefugioPortal.clareira`). A cerca tem paredes invisíveis e árvores e mato da floresta. Dentro ficam a chegada, a Árvore Ancestral e o ninho, que tem uma placa explicando a missão. Quem já tem lobo nos dados recebe a Floresta aberta.
3. **Primeira missão.** O ovo da Floresta colocado no ninho cumpre a missão. Aí a cerca afunda e some em 2,5 s, aparece um aviso no alto da tela e o ovo choca. O contador `abates.lobo` conta só o lobo selvagem derrubado pelo jogador ou pelo lobo dele.
4. **Passagens.** Cada passagem tem uma placa com o nome da região e "Trancada: missão da região (em breve)". O mapeamento é provisório, pela geografia: L = Pântano Nebuloso, S = Planícies Douradas, O = Montanhas Altas.
5. **Ovo guardado.** O ovo de uma região trancada fica em `guardados[região] = {rec, lib}` e aparece na tela como um ovo escuro com cadeado. Quando a região abre, volta para a mão. Só o Lobo choca de verdade; os ovos das outras regiões são só o encaixe.
6. **Testes de falha.** Foram feitos com os dados só em memória (comando de teste `usarMemoria`), porque o DataStore real do Studio estava ativo:
   - sair no meio da missão;
   - abrir com a gravação falhando 3 vezes;
   - duas sessões gravando (junta sem perder nem duplicar);
   - sair e voltar com um ovo guardado.

   Todos passaram. **Defeito achado e corrigido:** a regra "se tem lobo, o ovo some" apagava ovos de outras regiões. Agora vale só para o ovo de lobo.

**Desempenho com a Floresta trancada:** de 167 mil a 274 mil triângulos e de 93 a 154 chamadas de desenho. Aberta: de 170 mil a 245 mil triângulos e de 136 a 218 chamadas.

**Limitação:** perto do ninho a cerca tem vãos sobre o rio. As paredes invisíveis fecham, mas por ali se vê o campo.

**Arquivos:** ConfigKitLobo, LoboRefugio, LoboKit_Servidor (contagem de lobos derrotados e comandos de teste) e LoboRefugio_Cliente (aviso e ovo guardado). Os scripts foram aplicados no rpg_roblox sem salvar o place; para voltar, use a v698. Vídeo: `review/lobo_refugio_lote2_15-12.mp4`.

**Conferência do Codex (delegado, 15/12):**
- Itens 1, 2, 3 e 4 aprovados pelo Codex (delegado) na 1ª rodada.
- Item 5 aprovado pelo Codex (delegado) na 2ª rodada. Na 1ª ele pediu para trocar o aviso "choca quando…" por "volta para a sua mão quando…", e isso foi feito.
- Item 6 está PENDENTE com o usuário. As saídas dos testes foram conferidas e estão coerentes, mas o capítulo 6 do vídeo não tem um quadro próprio (são testes de dados).

**Opinião do Codex sobre o vídeo:** os itens 1, 2, 3 e 5 parecem bons. No item 4 ele sugere letras maiores nas frases das placas; o quadro das Planícies é anterior ao aumento. O item 6 não dá para ver em quadros.

Nada do lote foi aprovado pelo usuário ainda. O place não foi salvo.

## 15/12 — Refúgio lote 3: missões da Floresta (modo delegado, rpg_roblox SEM salvar)

**Decisões do usuário (15/12):**
- Para abrir a Floresta do Refúgio valem todas as missões, em qualquer ordem: explorar, pegar o ovo sem ser pego, coletar ervas e penas, uma armadura de pele completa e o ovo no ninho.
- A lista fica na placa do ninho.
- Há duas armaduras, Pele de Lobo e Pele de Urso, com 3 peças cada (capuz, peitoral, botas). Basta uma completa.
- As peças são fabricadas na bancada do Refúgio. A pele só vem de animal derrotado.
- A armadura e os itens não mudam nada no combate.
- Lote aprovado com a missão da armadura **desligada** (`armaduraLigada = false`) até existir arma do jogador.

**O que foi feito** (`LoboRefugio`, `ConfigKitLobo.RefugioPortal.missoesFloresta/armaduras/bancada`, `LoboIA` e comandos de teste no `LoboKit_Servidor`):

- **Explorar:** chegar a 30 studs da Árvore Ancestral, pisar em água do rio e chegar perto de uma toca de lobos. As tocas do mapa são pastas; o ponto usado é o centro das peças de dentro.
- **Pegar o ovo sem ser pego:** conta quando o jogador pega o ovo no ninho selvagem e nenhum lobo selvagem o tem como alvo ou como ameaça de nível 2 ou mais. Se um lobo persegue, não conta e aparece um aviso.
- **Coleta:** 12 ervas e 8 penas perto da Árvore Ancestral, com brilho leve, longe da água e nunca embaixo de plantas ou troncos.
  - Somem ao coletar e voltam em 90 s.
  - O servidor confere a distância.
  - A missão conta o que foi recebido: gastar na bancada não desfaz.
- **Armadura:**
  - receitas provisórias em `armaduras`;
  - bancada de tronco no Refúgio: fabrica a primeira peça possível e gasta o material;
  - lobo selvagem derrotado pelo jogador dá 1 pele de lobo;
  - `R.darItem(uid, "peleUrso", n)` fica pronta para o chat do Urso.
- **Placa do ninho:** mostra "Para abrir a Floresta" com [x]/[ ] e o progresso, sobre fundo escuro. A armadura desligada não aparece na lista.
- **Lobo antes da abertura:** se o ovo for colocado antes das outras missões, a missão do ninho conta, mas a Floresta continua trancada. O lobo nascido vive só na clareira (`campoCentro/campoRaio`).
- **Dados:**
  - `tarefas` (lugares explorados por sub-chave), `itens` (recebido/gasto) e `pecas`;
  - na junção entre sessões, tarefas e peças se somam, e itens ficam com o máximo de recebido e de gasto (nenhum item gasto volta).

**Testes** (Play, dados em memoria):

| Teste | Resultado |
|---|---|
| Explorar | toca, rio e árvore marcados; lugar seco não marcou rio |
| Coleta | 5 ervas e 3 penas pelo botão real |
| Pegar o ovo sem perseguição | contou (botão real) |
| Pegar o ovo perseguido | não contou (por comando) |
| Bancada | 0 → 3 peças, material gasto certo, recusa sem material |
| Abertura | com tudo feito abriu; com só o ovo, não abriu e o lobo ficou na clareira (máx. 5,6 studs do eixo) |
| Falha de gravação ×3 | sujo → gravou na volta (v2) |
| Outra sessão (v50) | junção certa, v51 |
| Sair e voltar | tudo igual, v52 |

**Limites:**
- Nos testes, os lobos selvagens ficaram calmos perto do jogador. O caso "perseguido" foi provado por comando de teste.
- A pele só cai quando houver arma.
- Os modelos das peças não existem: só os dados.

Vídeo antigo (placa escrita, superado): `review/lobo_refugio_lote3_15-12.mp4`.

### r2 do lote 3 (pedido do usuário no meio do lote, 15/12)

Pedido: "Nao precisa mostrar escrito as coisas [...] pode fazer um placar mesmo, fisico [...] papeiszinhos [...] a bancada [...] pegue o item, e aparece um botao (E) [...] segurar e colocar o item la, juntando tudo ele faz a armadura, que tem uma animacao em cima da bancada de se formando."

- **Quadro de missões** (`M.construirQuadro`/`atualizarQuadro`, posição `RefugioPortal.quadro` = local (−12, −30)), no lugar da placa escrita:
  - postes, tábua, moldura e telhadinho, com um papel pregado por missão e desenho feito de peças, sem texto;
  - pontinhos de progresso (explorar 3, coleta 8) e selo vermelho com visto quando a missão está feita;
  - a armadura desligada não aparece.
- **Bancada de trabalho** (`M.construirBancada`, `colocarNaBancada`): tampo de tábuas, 4 pernas, prateleira, travessas, morsa, martelo, faca e rolo de couro.
  - Segurar E (0,9 s, só o dono) põe 1 item da receita na mesa.
  - Com a receita completa, a peça se forma: os itens sobem, aparece uma bola de luz, a peça cresce e surge o aviso "<Peça> de pele de lobo pronto".
  - O material só é gasto ao formar. Sair com itens na mesa devolve tudo.
  - Peças 3D provisórias (feitas de partes).
- **Correções do Codex:**
  - o rio só conta com raio para baixo batendo em água ou nadando;
  - golpe esquivado não credita a pele;
  - flag `legado`: só perfil antigo (sem `regioes`) com lobo abre a Floresta sozinho.
- **Testes r2** (Play, memória):

| Teste | Resultado |
|---|---|
| Margem seca | nada marcado |
| Dentro da água | rio marcado |
| Perfil novo com lobo | trancado |
| Perfil antigo com lobo | Floresta aberta |
| Capuz | 3 depósitos pelo botão E real; gasto 2 peles + 1 erva |
| Peitoral | formado com aviso |
| Sair com 3 itens na mesa | mesa vazia, itens iguais |
| Quadro | 2 → 3 → 4 selos; Floresta abriu |
| Falha de gravação ×3 | salvar → false, v53 mantida; seguinte → true, v54 |
| Outra sessão v50 | união certa, v52 após sair |

- **Codex (delegado):**
  - itens 1–5 aprovados pelo Codex (delegado);
  - item 6 ficou pendente para o usuário: na rodada 3, o teste de falha tinha sido rodado com o argumento errado; repetido certo depois, mas sem rodada restante.
- Vídeo final: `review/lobo_refugio_lote3_final.mp4` (6 capítulos). Aviso: `review/lobo_refugio_lote3_aviso2.mp4`.
- **Studio:** rpg_roblox com lotes 2+3 aplicados, **SEM salvar** (volta v698). Sem commit.


## 15/12 — Armaduras da Floresta Ancestral: decisões do usuário (lote proposto, aguardando aprovação da lista)

- Os papéis do quadro agora têm a missão escrita (SurfaceGui), com o progresso e "Feito" (pedido do usuário; aplicado no rpg_roblox sem salvar).
- Pedido: "quero uma armadura se formando aos poucos na bancada [...] armadura de rpg, bonita e chamativa, combinando com a pele de lobo e de urso".
- **Decisões do usuário (15/12):**
  - estilo **Caçador da floresta**: couro escuro com costuras, placas de couro endurecido, muita pelagem em ombros e golas, fivelas de bronze com folhas gravadas, pingente de presa ou garra e brilho leve (turquesa no Lobo, âmbar no Urso);
  - Lobo angular e prateado; Urso volumoso, castanho, com bronze velho;
  - **capuz = cabeça do animal** estilizada sobre a cabeça, com o rosto livre;
  - **formação num manequim de madeira** na bancada: cada item acrescenta uma camada da peça;
  - **depois de pronta, a peça fica num expositor** no Refúgio. Vestir fica para outro lote, mas as malhas já saem no tamanho R15.
- Consulta ao Codex (plano 1/5): concordou.
  - Sugeriu um motivo de folhas nas ferragens, botas separadas por pé e capuz como acessório rígido.
  - Riscos apontados: capuz de Urso com uma só pele (poucas etapas), peso da pelagem no celular, focinho caricato.

## 15/12 — Armaduras da Floresta Ancestral: execução (lista aprovada pelo usuário)
- **Malhas:** `BLENDER/Equipamentos/Armaduras_Floresta/` (`scripts/construir_armaduras.py`, `scripts/exportar_roblox.py`, `export/Armadura_Lobo.glb` e `Armadura_Urso.glb`).
  - Cada peça vem em camadas `<cid>_<pid>_E<n>_<camada>`; n é a etapa da formação.
  - Subidas pela nuvem com autorização do usuário: Lobo 138516843013606, Urso 118725564394093.
  - No jogo: `ReplicatedStorage.LoboAncestral.Armaduras.<cid>_<pid>`, com PrimaryPart `Origem` nos pés do R15. Os materiais do Roblox são aplicados por camada; os capuzes mantêm a textura das cabeças.
- **Bancada (`LoboRefugio.luau`):**
  - um manequim de madeira (escala 0,6) em cima da mesa;
  - cada item colocado voa até o manequim e revela as camadas até `ceil(i·G/N)`;
  - a última camada fica para o fechamento (luz e faíscas na cor do conjunto, brilho pulsando), e então a peça passa para o expositor;
  - o material só é gasto ao completar, e sair no meio devolve tudo;
  - sem a pasta de malhas, volta ao visual provisório antigo.
- **Expositor:** dois manequins em tamanho real (Lobo e Urso) no aberto da clareira (`bancada.x − 12, bancada.z + 10`), mostrando `d.pecas`.
- **Teste:** feito por um script temporário que roda sozinho e encerra o Play com `StudioTestService:EndTest`, porque o plugin do Assistant não carregou no Play. Os dados ficaram só na memória de teste, sem DataStore real. Todos os casos passaram:

  | Caso | Partes visíveis por item colocado | Resultado |
  |---|---|---|
  | Capuz de Lobo | 1/10 → 6/10 → 10/10 | foi para o expositor |
  | Peitoral de Lobo | 1 → 2 → 5 → 8 → 10 → 14 (de 14) | foi para o expositor |
  | Capuz de Urso | 6/10 → 10/10 | foi para o expositor |
  | Botas de Lobo, saindo no meio | 3/6 | nada gasto; peça não feita |

- **Vídeo:** `review/armaduras_floresta_lote.mp4`, com 6 capítulos, gravado no emulador de iPhone 16.
- **Pendências:** nada foi salvo no rpg_roblox (versão de volta: v698); o FPS no celular não foi medido; não houve teste em aparelho real.

## 15/12 — Armaduras r2: elementos e encaixe na cabeça quadrada (lote "Armaduras r2 elementos", lista aprovada pelo usuário)
Decisões do usuário: Lobo = Ar (vento + penas); Urso = Terra (pedra + veios de âmbar); brilho forte e sempre aceso; jogadores com corpo quadrado (R15 padrão).
- Corpo quadrado medido: cabeça em cubo de 1,16 com o centro a 4,87 dos pés. A v4 supunha 4,6, e por isso os cantos atravessavam o capuz. Os capuzes foram refeitos com uma casca arredondada em volta do cubo, o rosto livre e a nuca fechada com pelagem. A gola do peitoral cobre o pescoço.
- Lobo: fitas de vento em Neon azul-claro (no capuz só atrás e dos lados), penas de metal prateado, metal polido e runas acesas.
- Urso: pedra lascada (Slate) nos ombros, no peito e nas botas, e cristais e veios de âmbar laranja Neon.
- Manequins da bancada e do expositor com as proporções do jogador quadrado.
- Em `LoboRefugio.luau` (130904 bytes), as funções `efeitos()`/`ligarEfeitos()` criam partículas por camada (vento, penas, poeira, brasas) e uma luz própria. As partículas acendem quando a peça fica pronta na bancada e ficam sempre acesas no expositor.
- Malhas: Lobo r2c = 92723377490182, Urso r2c = 137875351709383 (Approved). Prova em `BLENDER/Equipamentos/Armaduras_Floresta/export/r2/upload_r2c.json`. Construtor: `scripts/construir_armaduras_r2.py`.
- Teste no Play (emulador iPhone 16, dados em memória): as 4 peças se formam camada por camada, cada peça pronta acende 2 emissores e o expositor fica com 8 partículas e 4 luzes. Sair no meio não gasta nada.
- Vídeo: `review/armaduras_r2_elementos.mp4`. Itens 1 a 6 aprovados pelo Codex (delegado), aguardando o usuário. rpg_roblox SEM salvar (volta v698). A pasta antiga ficou em `ServerStorage.Armaduras_v1_antiga`.


## 16/12 — Capacete do urso junto à cabeça + 6 lotes seguidos (modo delegado, sem perguntar ao usuário a pedido dele)
Pedido do usuário: "Quero a cabeça do urso encostado a cabeça do jogador, não longe, após fazer essa alteração, faça mais 6 lotes seguidamente, sem perguntar minha aprovação".
- **Capacete do urso:** a cabeça do urso foi baixada e encostada na cabeça do jogador (`construir_armaduras_r2.py`, versão r2d; malhas r3 no jogo: Lobo 109700463458392, Urso 119928438345632). Provas: `BLENDER/Equipamentos/Armaduras_Floresta/review/r2d_urso_frente.jpg` e `r2d_urso_lado.jpg`.
- **Lote A, vestir a armadura** (6/6 aprovados pelo Codex, delegado). Botão Vestir/Tirar no manequim do expositor (só o dono). As peças vão soldadas ao corpo (desvio 0,000 andando). A armadura continua ao renascer e ao voltar. Testes de falha: sem peça, conjunto errado e gravação falhando (marca "sujo" e grava depois). Vídeo `review/lote_A_vestir.mp4`; saída em `review/lote_A_teste_saida.txt`.
- **Lote B, manequim vira sombra** (3/3). Com a armadura vestida, o manequim dela fica quase transparente (0,86) e sem partículas; ao tirar ou trocar, volta. Saída em `review/lote_C/saida_teste_B.txt`.
- **Lote C, cerca sem vãos no rio** (2/2). A cerca da clareira não cruza o rio; os pontos da cerca na beira da água são fechados com árvore, mata e capim alto, a fundoMeia+6 do centro do rio. Sem tronco gigante. Fotos antes/depois em `review/lote_C/`. Vídeo `review/lote_BC.mp4`.
- **Lote D, placas e quadro legíveis no celular** (3/3). Placa de 440×150; títulos dos papéis maiores; o papel de coleta mostra o progresso em 2 linhas, sem pontinhos; desenhos mais baixos e maiores. Vídeo `review/lote_D.mp4`.
- **Lote E, desempenho dos efeitos** (2/2). Partículas "Elemento" e luzes "LuzElemento" recebem a etiqueta `EfeitoArmadura` e o atributo `Ligado`. O `LoboRefugio_Cliente` liga cada efeito só se o servidor quer e se está perto da câmera. Limites **[PROVISÓRIOS]**: no celular, 45 studs para partículas e 30 para luzes; no PC, 70 e 45. Medido no emulador: 27/27 efeitos perto, 0/27 a 55 e a 110 studs; com a armadura vestida, 27/40 (a sombra continua apagada). Ganho de FPS não medido. Vídeo `review/lote_E.mp4`; saída `review/lote_C/saida_teste_E.txt`.
- **Lote F, 2 jogadores** (itens 1–3 aprovados pelo Codex, delegado; item 4, o vídeo, pendente). Rodou com servidor local e 2 clientes. Cada jogador tem o seu Refúgio, a 450 studs um do outro. Quem é levado ao Refúgio alheio volta ao seu em menos de 3 s. O botão do manequim só responde ao dono (verificado no código). A armadura vestida aparece para o outro: 50/50 partes visíveis e soldadas, também depois de renascer; ao tirar, some. A tentativa direta (o 2º jogador segura o botão do 1º) não rodou: a memória do PC caiu para 2,5 GB e o vigia fechou o teste. Saída em `review/lote_C/saida_teste_F.txt`.
- **Vídeo final:** `review/lotes_AE_final.mp4` (142 s). Capítulos: A 0, B 64, C 78,1, D 99,6, E 115,1. O lote F não tem vídeo.
- rpg_roblox SEM salvar (volta v698), sem commit. Os scripts de teste foram apagados do Studio.
- **16/12, depois dos lotes: sem a touca** (pedido do usuário: "Essa touca embaixo da cabeça do animal", que ele não quer na cabeça). Saíram dos capuzes do Lobo e do Urso as peças `E1_couro`, `E2_nuca` e `E2_nucaClaro`. Ficaram a cabeça do animal, a juba de trás, a pelagem e os elementos. A cópia dos capuzes antigos está em `ServerStorage.Armaduras_Touca_Backup_1612`, e o `montar_no_studio.luau` pula essas peças. Teste no Play: 0 peças de touca no corpo com o urso e com o lobo. Aprovado pelo Codex (delegado). Na bancada, a 1ª camada do capuz ficou vazia: o 1º item solta só a faísca. A nuca do lobo fica descoberta. Provas: `review/touca/antes_depois.jpg` e `review/touca/touca_removida.mp4`. rpg_roblox SEM salvar.
- **16/12, capacete grudado e pescoço com pelo** (pedido do usuário: "cubra o pescoço com o pelo do lobo e do urso, e grude o capacete na cabeça"). A nuca de pelo (`E2_nuca`/`E2_nucaClaro`) voltou; a touca de couro (`E1_couro`) continua fora. A cabeça do animal, a juba de trás e os elementos do capuz desceram 0,35 stud. No Play, a base da cabeça do animal fica 0,53 stud (urso) e 0,50 stud (lobo) abaixo do topo da cabeça do jogador, sem vão, com o rosto livre. A cópia anterior está em `ServerStorage.Armaduras_SemTouca_Backup_1612`, e o `montar_no_studio.luau` faz o mesmo. Aprovado pelo Codex (delegado). Provas: `review/touca/pescoco_antes_depois.jpg` e `review/touca/capacete_pescoco.mp4`. rpg_roblox SEM salvar.
- **16/12, rosto todo coberto** (pedido do usuário: "Ainda está aparecendo a cabeça careca, tente cobrir o rosto todo"). A cabeça do animal desceu mais 0,7 stud (1,05 no total) e fica no lugar da cabeça do jogador, apoiada na gola de pelo. Com o capuz vestido, o servidor marca o personagem com `CapuzVestido`. O `LoboRefugio_Cliente` esconde só na tela (LocalTransparencyModifier) a cabeça, o rosto, o chapéu e o cabelo, mas só depois que a cabeça do animal chegou naquele cliente. Assim nunca fica sem cabeça nenhuma: esconder pelo servidor deixava ~0,8 s sem cabeça. Ao renascer, a armadura volta sem a espera de 0,5 s. Teste no Play: vestir, trocar, renascer 2 vezes e tirar sem nenhum instante sem cabeça; ao tirar, voltam cabeça, boné e cabelo. Aprovado pelo Codex (delegado, rodada 2). Cópia anterior dos capuzes em `ServerStorage.Armaduras_Pescoco_Backup_1612`. Provas: `review/touca/rosto_coberto_antes_depois.jpg`, `rosto_coberto.mp4` e `rosto_coberto_transicao.mp4`. rpg_roblox SEM salvar.
  - Correção depois da opinião do vídeo: no primeiro vestir ainda aparecia ~0,4 s sem cabeça (a peça chegava antes da malha). Agora o cliente espera todas as malhas do capuz carregarem e mais 0,35 s, e também esconde mechas de cabelo presas na cabeça. Quadro a quadro: nenhum quadro sem cabeça (`review/touca/primeiro_vestir_quadro_a_quadro.jpg`). No primeiro vestir, a cabeça do jogador aparece ~0,4–0,8 s junto com a armadura antes de sumir.
- **16/12, a cabeça do animal fica só como enfeite** (pedido do usuário: "Não quero que se transforme em um lobo a cara, mas deixe a estética somente"; das 3 opções mostradas, o usuário escolheu a "B: maior"). A cabeça do animal, a juba e os elementos ficaram 25% maiores e subiram 0,45 stud; o rosto do jogador aparece embaixo. O cliente não esconde mais a cabeça nem o rosto, só o chapéu, o cabelo e o que estiver preso na cabeça; óculos, sobrancelhas e cílios ficam. Isso só acontece depois que as malhas do capuz carregaram. Teste no Play: com o lobo e com o urso, o rosto fica à mostra; ao tirar, tudo volta. Aprovado pelo Codex (delegado). A cópia anterior está em `ServerStorage.Armaduras_RostoCoberto_Backup_1612`. Provas: `review/touca/opcoes_rosto_visivel.jpg`, `rosto_a_mostra_B.jpg` e `rosto_a_mostra_B.mp4`. rpg_roblox SEM salvar.
- **16/12, máscara no rosto** (pedido do usuário: "Mas quero que cubra o rosto" e "Não quero que a cabeça do animal cubra, mas sim alguma máscara". Escolhas do usuário: máscara do rosto inteiro e olhos com o brilho do elemento). O capuz do Lobo e o do Urso ganharam a camada E3 de máscara, com peças `*_capuz_E3_mascara_*`: placa de couro, bochechas, testa, furos escuros com fenda brilhante nos olhos, nariz de metal, risco de brilho na boca e pelo no queixo. Lobo: brilho azul-claro. Urso: âmbar, com testa de pedra. A cabeça do animal continua como enfeite em cima (tamanho B). O cliente esconde boné, cabelo e óculos. Teste no Play: máscara do lobo com 11 peças, do urso com 12; ao tirar, 0 peças e os 6 acessórios voltam. Aprovado pelo Codex (delegado). A cópia anterior está em `ServerStorage.Armaduras_SemMascara_Backup_1612`. **Pendente:** a máscara existe só nos moldes do Studio, e `montar_no_studio.luau` ainda não a recria. Provas: `review/touca/mascara_rosto.jpg` e `mascara_rosto.mp4`. rpg_roblox SEM salvar.
- **16/12, armadura nova pela imagem do usuário** (`BLENDER/Equipamentos/Armaduras_Floresta/referencias/ref_lobo_usuario_1612.png`). Decisões do usuário: conjunto inteiro; rosto à mostra na boca do lobo, como na imagem; brilhos do elemento por cima; o urso é a mesma armadura com outra cor e cabeça de urso; usar o gerador grátis do Roblox Studio, não o Meshy.
  - **Geração:** 3D feito de graça no Studio a partir da imagem, separado em capuz, gola, peito, cinto, ombreiras, braçadeiras, calça e botas, com lados E/D separados. O gerador subiu as malhas sozinho para a conta do usuário (assets 135872472505856 e 129943378066666).
  - **Moldes novos:** lobo/urso × capuz/peitoral/botas, versão `gerada_1612`. Os antigos estão em `ServerStorage.Armaduras_Antigas_Backup_1612`; a geração original, em `ServerStorage.ArmaduraGerada_Original_1612`.
  - **Camadas da bancada:** capuz E1 gola, E2 cabeça; peitoral E1 couro, E2 peito, E3 cinto, E4 braçadeiras, E5 ombreiras, E6 brilhos; botas E1 couro, E2 calça, E3 botas, E4 brilhos.
  - **Couro por baixo:** uma camada de couro escuro fica sob as peças, para a pele não aparecer pelas frestas.
  - **Urso:** tinta marrom por SurfaceAppearance.Color; cabeça de urso realista do capuz anterior; pedra e âmbar só nos ombros e nas botas; gema âmbar no peito. O capuz de urso que o gerador fez parecia de pelúcia e foi descartado.
  - **Código:** `LoboRefugio.luau` lê o atributo `Membro` da peça (calça na coxa, braçadeira no antebraço). `LoboRefugio_Cliente.luau` mostra os óculos de novo e esconde só chapéu e cabelo.
  - **Teste no Play:** lobo com 32 peças e urso com 35, todas soldadas; rosto visível; andando e pulando, as peças acompanham o corpo; ao tirar, tudo volta.
  - **Aprovação:** os 2 itens foram aprovados pelo Codex (delegado).
  - **Pendente:** `montar_no_studio.luau` ainda monta a armadura antiga; os moldes novos existem só no Studio.
  - **Provas:** `review/touca/armadura_gerada_lobo_urso.jpg` e `armadura_gerada.mp4`. rpg_roblox SEM salvar.
- **16/12, textura nova das armaduras** (pedido do usuário: "parece apagada, e a do urso ficou toda borrada"). O usuário autorizou o retexturizador grátis com IA do Studio, que sobe as texturas para a conta dele.
  - **O que mudou:** texturas 4K com relevo nas peças do lobo (feitas pela imagem dele) e do urso. A cabeça do lobo foi refeita à parte, porque a primeira saiu com o focinho marrom. O urso saiu amarelado e recebeu tinta marrom (`SurfaceAppearance.Color` 185,120,95). A cabeça de urso realista ficou como estava.
  - **Cópia anterior:** `ServerStorage.Armaduras_Geradas_TexturaVelha_1612`.
  - **Peças brancas:** a segunda armadura vestida ficava branca uns 10 s enquanto a textura carregava. Agora cada peça guarda a lista de texturas no atributo `TexIds`, e `LoboRefugio_Cliente.luau` (13154 bytes) carrega tudo ao entrar.
  - **Teste no Play:** lobo com 32 peças e urso com 35, todas soldadas, rosto visível, nenhum quadro branco. Na primeira vez, o lobo aparece cerca de 1 s com o couro escuro antes do detalhe fino.
  - **Aprovação:** os 3 itens foram aprovados pelo Codex (delegado).
  - **Provas:** `review/touca/textura_antes_depois.jpg`, `urso_close_antes_agora.jpg`, `vestir_quadro_a_quadro.jpg` e `textura_nova.mp4`. rpg_roblox SEM salvar.
- **16/12, enfeites grudados** (pedido do usuário: "cristais fora da armadura, pena flutuando"). Nos moldes, as penas do lobo e o âmbar e as pedras do urso ficavam ~1 bloco fora das ombreiras e das canelas. Agora cada enfeite encosta na peça e ficou um pouco menor (65–90%).
  - Cópia anterior: `ServerStorage.Armaduras_EnfeitesSoltos_Backup_1612`.
  - Teste no Play: lobo com 32 peças e urso com 35, todas soldadas, nenhuma longe do membro, parado e andando.
  - Aprovação: os 2 itens foram aprovados pelo Codex (delegado).
  - Provas: `review/touca/enfeites_grudados.jpg`, `penas_bota_lado.jpg` e `enfeites_grudados.mp4`. rpg_roblox SEM salvar.
- **17/12, volta da armadura sem 3D com elmo de máscara.** Pedido do usuário: "preferi a sem 3D, só peço que melhore a máscara, ou encaixe certinho o capacete de animal, sem deixar aparecer os lados e em cima da cabeça". Ele respondeu "Os dois".
  - **Moldes:** voltaram à armadura antiga. A gerada foi guardada em `ServerStorage.Armaduras_Geradas_Final_1712`.
  - **Elmo:** a máscara virou um elmo de couro com frente, lados, topo e nuca. Tem aros de bronze, rebites e uma runa do elemento em cada lado. Na frente: sobrancelhas bravas, olhos com o brilho do elemento, focinho com trufa, boca e presas, e na testa a runa (lobo) ou o âmbar (urso).
  - **Cabeça do animal:** fica apoiada no topo do elmo. Os enfeites de trás do capuz ficaram 30% menores e junto da nuca.
  - **Cliente:** com o elmo vestido, somem também os óculos e o resto preso na cabeça (`LoboRefugio_Cliente.luau`, 13469 bytes). O elmo é reconhecido pela peça `_capuz_E3_mascara_placa`.
  - **Enfeites soltos** da armadura antiga foram grudados.
  - **Teste no Play:** lobo com 82 peças e urso com 83, todas soldadas, nenhuma longe do membro, parado e andando. Acessórios visíveis: 4 de 6, só os do corpo.
  - **Aprovação:** os 3 itens foram aprovados pelo Codex (delegado).
  - **Provas:** `review/touca/elmo_antes_agora.jpg`, `elmo_no_jogo.jpg`, `elmo_corpo_andando.jpg` e `elmo_mascara.mp4`. rpg_roblox SEM salvar.
  - Na reabertura do Studio em 17/12, o trabalho de 16/12 continuava no Team Create.
- **17/12, elmo arredondado e máscara nova.** O usuário reprovou o elmo de placas ("parece uma caixa", "máscara feia") e escolheu "Elmo arredondado".
  - **Casco:** oval, de couro, com proteções de bochecha ovais e rebites de bronze. As peças usam SpecialMesh do tipo esfera e cunha, sem malha nova enviada.
  - **Cabeça do jogador:** some dentro do casco, só na tela, com `LocalTransparencyModifier`.
  - **Cabeça do animal:** desceu 0,22 e abraça o casco. A máscara fica sob o queixo de cima.
  - **Máscara:** placa curva (lobo prata, urso castanho) com olhos em lágrima, brilho do elemento, sobrancelhas, pintura de guerra, focinho oval com trufa, boca e presas, faixa de bronze e runa ou âmbar na testa.
  - **Cliente:** `LoboRefugio_Cliente.luau` (13727 bytes) devolve tudo ao tirar, mesmo se a armadura sumiu antes do quadro. Isso corrige o achado da revisão automática sobre os óculos.
  - **Cópia da versão de placas:** `ServerStorage.Armaduras_ElmoCaixa_1712`.
  - **Teste no Play:** lobo com 70 peças e urso com 71, todas soldadas, cabeça do jogador escondida. Ao tirar, os 6 acessórios e a cabeça voltam em 0,3 s.
  - **Aprovação:** os 3 itens foram aprovados pelo Codex (delegado).
  - **Provas:** `review/touca/elmo_redondo_no_jogo.jpg` e `elmo_redondo.mp4`. rpg_roblox SEM salvar.
- **17/12, só a cabeça do animal, bem encaixada.** Pedido do usuário: o elmo arredondado "parece com cara de triste"; "deixe sem capacete só a cabeça, mas encaixe muito bem na cabeça do personagem, sem deixar aparecer o lado da cabeça e em cima".
  - **Elmo e máscara:** saíram. A versão anterior está em `ServerStorage.Armaduras_ElmoRedondo_1712`.
  - **Cabeça do animal:** subiu e recuou (lobo +0,16/+0,16; urso +0,26/+0,22 em relação ao elmo), para o focinho ficar acima das sobrancelhas e o crânio cobrir o topo.
  - **Lados:** pelo do próprio animal (malha e textura da nuca, giradas de lado: peças `_E2_ladoE/D` e `Claro`) desce pelos dois lados da cabeça até a gola.
  - **Rosto:** fica à mostra. Os óculos aparecem; chapéu e cabelo somem. O cliente não mudou.
  - **Teste no Play:** lobo com 52 peças e urso com 53, todas soldadas, nenhuma longe do membro, rosto à mostra. Ao tirar, os 6 acessórios voltam.
  - **Aprovação:** os 3 itens foram aprovados pelo Codex (delegado).
  - **Provas:** `review/touca/so_cabeca_no_jogo.jpg` e `so_cabeca.mp4`. rpg_roblox SEM salvar.


### 17/12 — Lote "Armadura como a imagem (Lobo e Urso)" (Codex delegado, SEM salvar)
- Pedido do usuário: "Tente fazxer assim." com imagem de referência (BLENDER/Equipamentos/Armaduras_Floresta/referencias/ref_lobo_usuario_1712.png). Lista do lote aprovada pelo usuário.
- Capuz: malhas geradas grátis no Studio (lobo pela imagem, asset 75028123490184; urso por texto, asset 125512383295475, retexturizado marrom). Encaixadas na cabeça (Membro Head) com marcador invisível `<cid>_capuz_E3_mascara_placa`: o cliente esconde a cabeça quadrada e os acessórios do rosto. Também subiram para a conta, sem uso: 73239034264839 (urso de brinquedo) e 104953953666394 (repetiu a malha do lobo). Originais em ServerStorage.CapuzesGerados_1712.
- Peitoral (com braçadeiras) e botas refeitos em peças: couro, ombreiras com aro/rebites de ferro e garras de osso, alça cruzada com fivela, cinto, bolsa, cordão com presa, losango claro no peito, saia de pelo; braçadeiras com 2 faixas de ferro e garras; calça, joelheira de osso em losango, pelo na canela, bota com sola/bico/aro de ferro. Pelos de ombro, gola e canela vêm do conjunto antigo. Brilho do elemento provisório (vento/âmbar).
- Cópia anterior: ServerStorage.Armaduras_SoCabeca_1712.
- Teste Play G10: lobo 87 peças, urso 84; sem solda 0; longe 0; cabeça escondida vestida, visível e 6/6 acessórios ao tirar.
- Codex (delegado): 5/5 itens aprovados (item 4 na rodada 2). Prova: review/touca/armadura_imagem.mp4, armadura_imagem_no_jogo.jpg, armadura_imagem_pernas.jpg.
- rpg_roblox NÃO salvo (volta v698). Aguarda o usuário.
- Vídeo final com um capítulo por item (correção pedida pela revisão automática): review/touca/armadura_imagem_5itens.mp4 (0:00 Capuz, 0:13.6 Peitoral, 0:24.4 Braçadeiras, 0:32.3 Pernas e botas, 0:38.8 Urso).


### 17/12 — Lote "Armadura robusta do Lobo" (Codex delegado, SEM salvar)
- O usuário reprovou a armadura "como a imagem" ("Ficou horrivel") e pediu outro tipo: sem cabeça de animal, bonita, robusta, com cara de qualidade e um aspecto de lobo. Decisões dele: elmo de metal (frente aberta, orelhas pequenas, pelo na nuca); couro com placas de ferro, pele de lobo e insígnia; modelar no Blender; urso com as mesmas peças em cores de urso. Lista do lote aprovada (inclui subir as malhas).
- Blender: `BLENDER/Equipamentos/Armaduras_Floresta/scripts/construir_armadura_robusta.py` (r4) e `exportar_robusta.py`; blend `armadura_robusta_r4.blend`; prévias `review/robusta/previa_*.png`; GLB `export/robusta_r4/`. Cada objeto `<cj>_<peca>_E<n>_<camada>__<Membro R15>`; cerca de 35 mil tris por conjunto (maior malha 2.220).
- Assets (conta do usuário, Model, Approved): ArmaduraRobusta_Lobo = 123438958000609, ArmaduraRobusta_Urso = 103984707230435; revisão 2 (mesmo id) = elmo com orelhas mais altas e crista rente (pedido do Codex). Prova: `export/robusta_r3/upload_r3.json`.
- Studio: `ReplicatedStorage.LoboAncestral.Armaduras` remontado das malhas (capuz 9, peitoral 39, botas 22 por conjunto), atributo Membro pelo nome, cor do Blender em sRGB, ferro como aço escuro (lobo 84,88,96; urso 88,78,70) Metal, prata/bronze Metal, resto SmoothPlastic, brilho Neon mais baixo. A versão reprovada ficou em `ServerStorage.Armaduras_ImagemReprovada_1712`.
- O cliente não mudou: o elmo se chama `_E2_cabeca`, então chapéu e cabelo somem e o rosto fica à mostra.
- Teste Play G11: lobo e urso 70 peças, sem solda 0, longe 0, rosto à mostra; tirou = 6/6 acessórios.
- rpg_roblox NÃO salvo (volta v698). Aguarda o usuário.
- Codex (delegado): 6/6 itens aprovados (elmo na rodada 2). Vídeo com 6 capítulos: review/armadura_robusta/armadura_robusta.mp4 (0:00 Elmo, 0:08 Peitoral, 0:18 Ombreiras, 0:28 Braçadeiras e luvas, 0:38 Pernas e botas, 0:42 Urso). Opinião do Codex sobre o vídeo: elmo e pernas "ajustar" (orelhas discretas de frente; joelheira pouco se distingue), demais "parece bom".
- 17/12 (depois): o usuário reprovou de novo ("Nao quero que o rosto apareca, e nao ficou agressivo, quero algo mais ofensivo"); itens reabertos. Decisões dele: viseira de presas (frente fechada, focinho de lobo rosnando, olhos em fenda acesos, presas de metal), espinhos e garras grandes, bordas serrilhadas, placas angulosas. Durante o trabalho ele pediu mais: "Nao precisa dessa sobrancelha ... mais simplicidade e modernidade, esta com muitos riscos e linhas". Versão final r6: sem sobrancelha, faixas finas, rebites, serrilha, anéis das ombreiras e pelo da canela; elmo fechado com viseira de presas, ombreira facetada maior com 3 espinhos grandes, espinho no joelho, no cotovelo e no bico.
- Blender `armadura_robusta_r6.blend` (script com o conjunto REMOVER no fim; versão anterior do script em `construir_armadura_robusta_r4.py`); GLB `export/robusta_r6`; mesmos assets, revisão 5 (lobo 123438958000609, urso 103984707230435). ~21 mil tris por conjunto; 56 peças (capuz 10, peitoral 30, botas 16).
- Studio: viseira renomeada `<cid>_capuz_E3_mascara_placa`, então o cliente (sem mudança de código) esconde a cabeça e os acessórios do rosto. Ferro um pouco mais escuro (lobo 70,73,80; urso 74,65,58). A versão de rosto aberto ficou em `ServerStorage.Armaduras_RostoAberto_1712`.
- Teste Play G14: lobo e urso vestida/andando 56 peças, sem solda 0, longe 0, rosto escondido; tirou = acessórios 6/6, rosto à mostra.
- Codex (delegado): 6/6 aprovados (Braçadeiras na rodada 3, com foto do cotovelo). Vídeo `review/armadura_robusta/armadura_simples.mp4` (0:00 Elmo, 0:09 Peitoral, 0:15 Ombreiras, 0:23 Braçadeiras e luvas, 0:31 Pernas e botas, 0:37 Urso). Opinião do Codex: ombreiras "ajustar" (cúpula arredondada demais), braçadeiras "não dá para ver", demais "parece bom".
- rpg_roblox NÃO salvo (volta v698). Aguarda o usuário item por item.
- 17/12: **APROVADO PELO USUÁRIO** ("Aprovo") — armadura do jogador fechada/simples r6 (6 itens), depois dos vídeos andando e montado (review/armadura_robusta/andando_lobo_urso.mp4, montado_lobo_urso.mp4; montado no urso foi só montagem de vídeo, sem montaria real no rpg_roblox). Place NÃO salvo (volta v698); sem commit. Próximo lote pedido: armaduras PARA o lobo e o urso (animais).
- 17/12 decisão do usuário: armadura PARA o lobo e o urso fica para atualização (quando vier: só visual, estilo da armadura do jogador).
- 17/12 lote "Guardar a armadura" (Codex delegado): (1) `BLENDER/Equipamentos/Armaduras_Floresta/scripts/montar_robusta_no_studio.luau` recria os 6 moldes aprovados a partir dos modelos 123438958000609/103984707230435 (rev 5); rodado no Studio, assinatura das 112 peças igual antes/depois (491835617); aprovado pelo Codex. (2) Chapéu que piscava: `LoboRefugio_Cliente` (repo = Studio, 15.787 bytes; cópia em ServerStorage.LoboRefugio_Cliente_antes_1712b) — com o elmo fechado, a folga de 0,35 s virou 0, basta casco+viseira carregados, e com a viseira na tela some já o chapéu/cabelo; Play G20: 0 quadros de chapéu com a viseira na tela, ao tirar 6/6 acessórios e cabeça à mostra; aprovado pelo Codex na rodada 2. Limitação: na 1ª vez depois de entrar as malhas ainda baixam e a armadura demora a aparecer (já acontecia). (3) Salvar/commit aguardam o OK do usuário. ATENÇÃO: o rpg_roblox na nuvem já está na v769 (outro chat salvou depois da v698).
- Vídeo do lote "Guardar a armadura": review/armadura_robusta/guardar_armadura.mp4 (0:00 Script, 0:06 Chapéu, 0:20 Salvar/commit aguardando OK). Opinião do Codex: os 3 "parece bom" (não confirma 0 quadros nem a assinatura pelas imagens).
- 17/12: usuário autorizou "Salvar comit": rpg_roblox salvo v795 (volta v769), commit a250df1 (sem push). Lote "Guardar a armadura" fechado.
- 17/12 lote "Teste de falha dos dados" (Codex delegado; decisão do usuário: gaveta só de teste `LoboRefugio_v1_TESTE` do DataStore de verdade). LoboRefugio: `M.gaveta`/`usarTeste`/`lerGaveta`/`limparGaveta`/`gravarGaveta` (só no Studio, só na gaveta _TESTE aberta de fato; ligada por `workspace.RefugioGavetaTeste = true` antes do Play); comandos `ref usarTeste/gaveta/lerGaveta/limparGaveta/gravarGaveta` no LoboKit_Servidor. Correção achada pelo Codex: itens e abates agora somam os ganhos das duas sessões pela base da última gravação (antes ficava o maior: 5 +2 e +3 davam 8). Testes no Play com o DataStore real (gaveta de teste): 1 isolamento e bloqueio se divergir; 2 sair e voltar igual; 3 gravação falhando fica pendente e grava no ciclo; 4 leitura falhando não grava nada e lê de novo sozinha (14 s); 5 duas sessões somam (10, 3 e 16 como esperado); 6 servidor fechando grava (pena 10); 7 sair e voltar rápido sem perder. Os 7 aprovados pelo Codex (delegado; itens 1 e 5 na 2ª rodada). Repo = Studio (LoboRefugio 147.547, LoboKit_Servidor 192.133 bytes; cópias `_antes_1712d` em ServerStorage). Gaveta de teste deixada vazia. Place NÃO salvo; sem commit. Logs e vídeo: review/teste_dados/. Limite: a 2ª sessão foi simulada (UpdateAsync direto), não dois servidores reais.
- 17/12 decisão do usuário para o próximo lote "skins do lobo e do urso": aparência dos animais (pelagens), 3 por animal, estilo cores naturais + lendário brilhante, como obter fica para depois; no Urso Silvestre só textura (malha, ossos, clipes e IA do chat do Urso não mudam).
- 17/12 correção pedida pela revisão automática do Codex, opção do usuário "Descontar a repetida": a mesma peça fabricada nas duas sessões desde a última gravação fica uma só e o custo de uma receita volta (`descontarRepetidas`, base `basePc`). Repo = Studio (LoboRefugio 148.550 bytes). Teste na gaveta de teste (review/teste_dados/log_play_r3.txt): mesma peça = cobrou 1 vez (peleLobo 2, erva 1); peças diferentes = os dois custos (peleLobo 8, erva 3, pena 2); mesma peça durante gravação lenta = 1 vez (peleUrso 1); ganhos ainda somam (pena 15). A conferência do item 5 não foi refeita pelo script (o item já estava "ok"; só reabre se o usuário reprovar).
- 17/12 lote "Skins do lobo e do urso" (lista APROVADA pelo usuário; Codex delegado): texturas das 6 pelagens prontas em BLENDER/Criaturas/Lobo_Ancestral_Ref/skins/r3 (script pintar_pelagens.py; lobo: cinza-escuro, branco da neve, lendário com linhas verde-água que brilham; urso: negro, ruivo, lendário com musgo que brilha; urso = corpo + cabeça; garras e musgo preservados). Módulo Pelagens + comando de teste "pelagem" no Studio (= repo). Envio das 12 imagens BLOQUEADO: a pasta skins/r3 não está liberada para upload nas permissões MCP do Studio; aguarda o usuário.
- 18/12 decisão do usuário (skins do lobo e do urso): a 3ª skin de cada animal é a LENDÁRIA, mais difícil de conseguir, com aura do elemento. Lobo = aura de ar, só no visual (o elemento dele continua Natureza, decisão de 10/11); Urso = aura de terra, só no visual (o elemento oficial do Urso segue pendente). Aura sempre presente, discreta parado e mais forte ao correr. Raridade e forma de obter: conversar depois.
- 18/12 auras das lendárias PRONTAS e testadas no rpg_roblox (Edit, sem salvar; aguardam texturas, conferência do Codex e o usuário): script novo StarterPlayerScripts.AuraPelagem_Cliente (= repo) + módulo Pelagens marca o modelo. Lobo = fitas de vento + folhas; Urso = pedras lascadas com veio verde + poeira. Play de 1 jogador: poeira do urso 12 → 22 correndo; transparência do vento 0,48 → 0,33 correndo; some ao tirar a skin; nada colide; ~58 fps. NÃO testado: 2 jogadores, celular, aura junto com a pelagem lendária. Envio das 12 texturas continua recusado (pasta skins/r3 fora da lista liberada, conferido em get_permissions).
- 18/12 pedido do usuário: aura mais forte e aparente + pelagem lendária que combine com a aura (lobo e urso).
- 18/12 lendárias r6 + aura r2 (Edit do rpg_roblox, sem salvar; aguardam o usuário): skins/pintar_lendarias.py — Lobo de vento (azul-tempestade, pontas prateadas, espirais e correntes verde-água acesas) e Urso de pedra (pelo cinza em placas, rachaduras verdes acesas, musgo); os arquivos novos substituem os das lendárias em skins/r3. Aura: lobo 6 fitas largas + névoa + faíscas + luz; urso 12 pedras com veio aceso + 3 correntes verdes + poeira + luz. Play 1 jogador: cresce ao correr, some sem a skin, nada colide, ~57 fps. Skin e aura juntas no jogo ainda NÃO vistas: envio das texturas continua recusado (pasta skins/r3 não liberada, tentado de novo).
- 18/12 usuário: do urso lendário cinza com verde "não gostei"; escolheu "Obsidiana e ouro" entre 3 versões (skins/r8_urso_opcoes.jpg). Texturas em skins/r3 (= r8_obsidiana, URSO_VAR=obsidiana) e aura de terra nas mesmas cores (pedras pretas, veio/correntes/luz douradas, poeira cinza), Studio = repo (Edit, sem salvar). Play 1 jogador: 55 fps. Lobo lendário r6: sem objeção do usuário ("só não gostei da do urso"). Envio das texturas ainda recusado (pasta skins/r3 não liberada).
- 18/12 usuário liberou a pasta: 12 texturas ENVIADAS (aprovadas pela moderação; ids em BLENDER/Criaturas/Lobo_Ancestral_Ref/skins/ids_publicados.json) e montadas em ServerStorage.Pelagens (12 SurfaceAppearance; rpg_roblox em Edit, place NÃO salvo, v801). Play 1 jogador: 13 trocas certas pelo comando "pelagem", nome inválido recusado, sempre 1 SurfaceAppearance por peça, aura só na lendária, ~52 fps. Urso = cópia parada (não há urso jogável). Vídeo review/skins_lobo_urso/skins_lobo_urso.mp4 (46 s, 7 capítulos). NÃO testado: 2 jogadores, celular real.
- 18/12 lote "Skins do lobo e do urso": 8 itens aprovados pelo Codex (delegado; item 1 na 2ª rodada, com fotos do rosto), AGUARDA o veredito do usuário item por item. Opinião do Codex sobre o vídeo: tudo parece bom, menos o urso negro (clarear um pouco os tons médios); nada foi mudado por causa dela. Place NÃO salvo, sem commit.
- 18/12 as 6 skins do lobo e do urso foram APROVADAS PELO USUÁRIO ("Aprovo"), como estão (urso negro sem clarear). Place ainda NÃO salvo e sem commit: aguarda o ok do usuário para isso.
- 18/12: usuário autorizou "Pode salvar": rpg_roblox salvo v809 (volta v795, último salvamento pedido pelo usuário; 802-809 são gravações automáticas da sessão de equipe), com as 6 skins, auras e a correção do lote "Teste de falha dos dados" (este lote ainda aguarda o veredito do usuário). Commit local, sem push.
- 18/12 DECISÕES DO USUÁRIO sobre raridade das skins do Lobo: (a) a skin é desbloqueada uma vez e trocada quando quiser (não nasce com o animal); (b) lendária = desafio longo com dungeons da Floresta vencidas com o lobo + chefe, que pode soltar a "Essência do Vento" (garantida até a 5ª vitória válida); (c) naturais por missões mais difíceis: cinza-escuro = derrotar 25 lobos selvagens com o seu lobo; branco da neve = cruzar a Tundra Congelada com o lobo e derrotar 10 Lobos Árticos; (d) só visual, sem o bônus oficial de 1–5% da raridade de CRIATURA; (e) trocar no Refúgio; (f) enquanto não há dungeon nem chefe, a lendária aparece trancada, "em breve"; (g) skins do urso esperam o urso de jogador. Quantidades PROVISÓRIAS. Os 3 padrões oficiais (Cinza da Floresta, Marrom Selvagem, Areia do Bosque) não foram alterados: as skins são extras. Lote "Conquistar as skins do lobo" PROPOSTO, aguarda aprovação da lista; nada construído.
- 18/12 lista do lote "Conquistar as skins do lobo" APROVADA pelo usuário ("Aprovo a lista"); execução iniciada (Codex delegado; sem salvar e sem commit).
- 18/12 lote "Conquistar as skins do lobo" EM ANDAMENTO, no rpg_roblox em Edit, SEM salvar (volta v809) e sem commit. Itens 1 a 5 aprovados pelo Codex (delegado); item 6 (guardar tudo) testado em gaveta de teste; item 7 (2 jogadores) pendente. Novo módulo `studio/kit/ConquistaPelagem.luau` (filho de LoboKit_Servidor); mudaram ConfigKitLobo, LoboRefugio, LoboKit_Servidor e LoboKit_Cliente. Quantidades PROVISÓRIAS: 25 lobos, 3 territórios, 10 árticos.
- 18/12 correção no kit do Lobo (`caixaReal`): o modelo do Lobo Ártico guarda peças-molde (Molde_*) a ~2000 studs; a caixa dele dava 606x1807x612, a Mordida "encostava" a ~130 studs e a mira errava o centro. O kit agora ignora peças a mais de 45 studs quando a caixa passa de 90. O arquivo do Ártico não foi tocado (o certo é o chat dele tirar os moldes do modelo).
- 18/12 lote "Conquistar as skins do lobo" ENTREGUE, aguarda o usuário item por item. Codex (delegado) ok nos itens 1 a 6. Item 7 PENDENTE: dois clientes juntos não cabem na memória do PC (0,9 GB livres; o vigia fechou); com um cliente real por vez a pelagem aparece no cliente e o progresso não se mistura. Lobo Ártico nocauteado levanta em 61 s e conta de novo. ~56 fps no Refúgio (Studio). Vídeo: BLENDER/Criaturas/Lobo_Ancestral_Ref/review/conquistar_skins/conquistar_skins.mp4. Não salvo por mim no rpg_roblox (o Team Create pode gravar versões sozinho; volta v809), sem commit. Cópias: ServerStorage `*_antes_1812a`. Risco: até 30 s de abates podem se perder se o servidor cair de repente.
- 18/12 DECISÕES DO USUÁRIO sobre missões (valem para toda missão do jogo): (a) as missões ficam numa aba "Missões" do menu; a mochila da pata ganha as abas Animais, Missões e Inventário; (b) o jogador pode fixar UMA só missão em andamento na tela; (c) missão concluída não mostra aviso: sai da tela e vai para "Concluídas" na aba; (d) o progresso só aparece na missão fixada, as outras contam em silêncio; (e) a aba Inventário mostra, por enquanto, só os materiais que já existem (só ver). Lista do lote "Menu com abas e missões" proposta, aguarda aprovação; nada construído.
- 18/12 Lobo Ancestral / menu da pata — lote "Menu com abas e missões" APROVADO PELO USUÁRIO 18/12 (os 7 itens: "Aprovo os 7"); place rpg_roblox salvo v819 (última salva por este chat antes: v809; v810 a v819 vieram do salvamento automático) + commit, com o ok do usuário ("Salvar e commit"). Abas Animais / Missões / Inventário no módulo comum `PainelMeusAnimais` (só no jogo que chamar `Painel.missoes`; sem isso a mochila fica sem abas). Servidor novo `MissoesMenu.luau` (lista, materiais e missão fixada, validados; remoto `MissoesJogador`), cliente `MissoesJogador_Cliente.luau`, campo `fixada` no registro do Refúgio (mesma regra de duas sessões da pelagem). Avisos de missão removidos (Refúgio, pelagens, território, "lobo te perseguia"). Continuam: "+1 item (você tem N)", ovo guardado e bancada. Botão da Pedra e ovos passaram para baixo do menu. Testado no emulador de iPhone 16 com toques: fixar/trocar/tirar, 23→25 lobos com derrota real, região aberta sem aviso, sair e voltar, falha de gravação de 12 s, duas sessões, dado adulterado, segundo cartão. Não testado: celular real, dois jogadores, o place do Crocodilo (não foi tocado). Cópias `_antes_1812b` em ServerStorage. Vídeo: `BLENDER/Criaturas/Lobo_Ancestral_Ref/review/menu_missoes/menu_missoes.mp4`.
- 18/12 DECISÃO DO USUÁRIO (Lobo): os 5 poderes (Mordida, Garra, Investida, Salto, Uivo) só aparecem com o dono MONTADO; substitui a decisão de 02/12 ("a pé e montado"). Feito em `LoboKit_Cliente` (botões e teclas V/B/C/Z/X; a pé ficam barras, Descansar e Finalizar); servidor sem mudança. Testado no Play de 1 jogador, teclado e toque: a pé as 5 teclas não enviam pedido; subindo/descendo escondidos; montado Mordida e Garra respondem. No rpg_roblox salvo em 20/12 (v822 ou a seguinte; volta v819) + commit, com a permissão do usuário de 20/12; backup `LoboKit_Cliente_antes_1812c`. Visual ainda não conferido pelo usuário. Achado antigo, não corrigido: trocar de teclado para toque já montado deixa Correr/Passo sobre a Mordida até remontar.

## 20/12/2026 — Lote "Finalizar o Lobo Ancestral" (Codex delegado; aguarda o veredito do usuário)
Pedido do usuário: "faça todos os lotes restantes do lobo, para finalizá-lo por completo". Salvo no rpg_roblox v830 (volta v823; 824 a 829 são gravações automáticas da sessão).
- **Idades** (`studio/kit/IdadeLobo.luau`, `ConfigKitLobo.Idade`): Filhote, Jovem, Pré-adulto, Adulto, Ancião. Tamanho 0,40/0,65/0,85/1/1,10; vida 120/200/300/400/460; dano x0,30/0,55/0,80/1/1,10; Força 6/11/16/20/22. Montar só Adulto e Ancião (oficial). **[PROVISÓRIO]**: tempos 2 h / 8 h / 24 h / 8 dias, bônus 4x junto do dono, habilidades por idade (Filhote sem Salto, Investida e Uivo; Jovem sem Investida e Uivo; Pré-adulto sem Uivo), velocidade do Filhote 0,82.
- **Cores naturais** (RPG_02): Cinza da Floresta, Marrom Selvagem, Areia do Bosque; sorteio 50/35/15 **[PROVISÓRIO]**.
- **Animações**: 16 clipes publicados (4 do Filhote: ConviteBrincar, PulinhoBrincar, PerseguirRabo, RolarBarriga; 12 da vida: saudar, sentar, cavar, espreitar + bote, dormir enrolado, uivos, ganido, latido de aviso), em uso no selvagem, no Refúgio e com o dono parado.
- **Dados**: campo `cresc` na gaveta do Refúgio; nunca rejuvenesce; lobos antigos viram Adulto.
- Codex: itens 1 a 7 ok. **Pendentes do usuário**: item 1 (Import 3D dos 4 GLB em `idades/export`; até lá as idades usam o corpo do Adulto em outra escala), item 8 (Adulto: 3 rodadas, faltava uma saída, feita depois e ok), item 9 (2 jogadores: falta memória no PC).
- **Pergunta em aberto (regra)**: quando um selvagem bate só no lobo do jogador, o lobo não revida; a regra de 10/12 só manda defender o dono.
- Limitação: o capim alto do Refúgio esconde parte do Filhote.
- Provas: `review/finalizar/saida_testes.txt` e os vídeos da mesma pasta (fora do git).

### Idades r3 — mais pelo, menos pelo (20/12/2026) [VISUAL APROVADO pelo usuário em 20/12: Jovem, Pré-adulto, Ancião e Filhote r6]
**Pedido do usuário:** "alguma diferença de visual, igual ao lobo do ártico, por exemplo, mais pelo, menos pelo". Só no Blender; nada mudou no jogo.

| Idade | Pelo | Corpo | Cor |
|---|---|---|---|
| Filhote | liso e curto, sem tufos | cabeça, orelhas e patas grandes; focinho e rabo curtos | marrom-escura, sem marcas verdes |
| Jovem | juba baixa (95 de 380 tufos) | magro, rabo fino | parda, marcas quase apagadas |
| Pré-adulto | juba pela metade (225 tufos) | quase adulto | quase a do Adulto, marcas fracas |
| Adulto | igual ao aprovado | igual | igual |
| Ancião | juba, peito e rabo mais cheios e longos | pescoço mais grosso, com sela | rosto e juba grisalhos, marcas mais fortes |

- Arquivos: `idades/pelo_idades.py`, `idades/idades_lobo.py`; saída `idades/export_r3/` (a r2 continua em `idades/export/`); imagem `review/idades_r3/idades_novas.jpg`.
- Medido: no máximo 19.899 triângulos por malha, mesmos 60 ossos e UV, 68 clipes por idade. Maior diferença de chão contra o Adulto: Filhote caído de lado, −0,52 no modelo (0,21 stud no jogo); Ancião na Espreita, −0,37.
- **Falta:** aprovação; Import 3D dos 4 GLB; `IdadeLobo.trocarMalha` hoje mantém a textura do Adulto, então a cor por idade precisa ser ligada; teste em Play. Pelagens de missão cobrem a cor da idade, mas o volume do pelo continua mudando.

**Rosto do Filhote r4 (20/12/2026) [APROVADO junto com a r6].** Usuário sobre a r3: "a cara dele filhote esta muito feia deformada".
- **Causa:** a cabeça crescia 1,72× e só o focinho era espremido (0,66), o que entortava boca, dentes e olhos.
- **Correção (`pelo_idades.py`: `rosto` e `olhos`):** cabeça proporcional (1,34×), focinho mais curto, testa redonda, dentes menores, bochecha sem pontas.
- **Olhos:** peça própria `Lobo_Ancestral_Olhos` (880 triângulos, textura 256×128) com pálpebra presa a `PalpebraE/D`. O repouso desses dois ossos muda só no Filhote; os clipes são os mesmos.
- **Conferido no Blender:** rosto de perto; DormirEnrolado, Bocejar, Mordida e Uivo; olhos fechados; chão em 68 clipes (pior caso igual à r3, −0,52 no modelo).
- **Falta para o jogo:** `IdadeLobo.trocarMalha` precisa trazer também a peça dos olhos e o repouso das pálpebras. Imagem: `review/idades_r3/filhote_rosto_r4.jpg`.

**Pernas do Filhote r5 (20/12/2026) [AGUARDA O USUÁRIO].** Usuário: "suas pernas estao muito grossas". Espessura: da frente 1,14 → 0,60; de trás 1,14 → 0,74; coxa 1,00 → 0,84; patas 1,42 → cerca de 0,93–1,08. Comprimento igual. Chão em 68 clipes: Andar, Trote e Corrida até 0,06 do Adulto; pior caso Deitado −0,40 no modelo (0,16 stud no jogo). Imagem: `review/idades_r3/filhote_pernas_r5.jpg`.

**Pernas do Filhote r6 (20/12/2026) [APROVADAS pelo usuário: "a da direita"].** Usuário: "agora ficou muito fino, um pouco mais grosso". Espessura: da frente 0,77; de trás 0,87; coxa 0,90; patas cerca de 1,01–1,17. Imagem: `review/idades_r3/filhote_pernas_r6.jpg` (grossa, fina, atual).

**Código para receber os corpos (20/12/2026).** `IdadeLobo` (13579 bytes, Studio = repo; cópia `_Backup_Lobo_20dez.IdadeLobo_antes_visual`) agora troca também a textura da idade, os olhos do Filhote e o repouso dos ossos. Cores Cinza e Marrom usam a textura da idade; Areia só escurece por idade [PROVISÓRIO]; pelagem de missão continua por cima.
- Testado em Play com corpos falsos (cópias do Adulto) e gaveta de teste: 5 trocas × 3 cores, olhos só no Filhote, posição igual, pelagem de missão põe e tira. Não testado: os corpos verdadeiros no jogo.

**Corpos no jogo (20/12/2026) [APROVADOS pelo usuário em 20/12: "ok, aprovado"].** O usuário autorizou usar a tela e a pasta; o Claude importou os 4 GLB de `idades/export_r3` no rpg_roblox e montou `ServerStorage.LoboAncestral_Idades` com `studio/montar_idades.luau`.
- Conferido: 60 ossos por idade; 59 deles comparados com o GLB, diferença máxima de 0,03 grau e 0,0001 de posição. GLB com uma malha só entra sem RootPart: o script calcula a origem. O limite de giro subiu de 5 para 45 graus, porque o repouso do Filhote difere até 30 do Adulto.
- Play (1 jogador, gaveta de teste): as 5 idades trocam malha, tamanho e textura; base da malha a até 0,04 do chão; andar, gestos, bocejo com olhos fechados e rolar de barriga sem deformar; montar no Ancião. Nenhum erro de script do lobo.
- Não testado: 2 jogadores, nado dos jovens, celular real, corpo novo + pelagem de missão (só com corpos falsos).
- Place salvo v834 (volta: v831; 832 e 833 foram salvamentos automáticos da mesma sessão). Vídeo: `review/idades_r3/idades_no_jogo.mp4`.

**Altura do Filhote (20/12/2026) [APROVADA pelo usuário em 20/12: 0,27].** Pedido: "pode diminuir a altura do lobo filhote". `ConfigKitLobo.Idade` tamanho 0,40 → 0,33 (3,2 → 2,65 studs; jogador 5,6), proporções iguais. A tabela de combate `Controle.tamanhoIdade` ficou em 0,40: não mexi no balanceamento, e o porte continua "pequeno".
- Play (1 jogador): segue o dono, corre, gestos, base a ±0,01 do chão. ConfigKitLobo 36885 bytes, Studio = repo; cópia `_Backup_Lobo_20dez.ConfigKitLobo_antes_altura`. Imagem: `review/idades_r3/filhote_altura.jpg` (antes, agora, 0,27).
- Place salvo v836 (volta: v834; 835 foi salvamento automático da mesma sessão).
- Usuário: "Menor ainda" → tamanho 0,27 (2,17 studs). Play: base a ±0,02 do chão, segue, corre, gestos. Pernas: trote média 3,0 e corrida 4,3 ciclos/s; pico breve de 6,3 no trote. ConfigKitLobo 36871 bytes/584388212, Studio = repo. Place v837 (volta: v836 = 0,33; v834 = 0,40). Vídeo: `review/idades_r3/filhote_menor.mp4`.

## 20/12/2026 — Lote "Lobo companheiro" (lista aprovada pelo usuário; Codex delegado; aguarda o veredito do usuário)

Decisões do usuário (20/12):
- **Selvagem que ataca só o lobo:** o lobo revida. Luta perto do dono até o inimigo cair, fugir ou o dono mandar parar.
- **Filhote na briga:** não luta; foge para trás do dono. Começa a lutar como Jovem.
- **Crescimento:** "tem uma hora exata e longa, porém determinadas ações podem antecipar isso".

| Regra | Número **[PROVISÓRIO]** |
|---|---|
| Jovem / Pré-adulto / Adulto / Ancião | 6 h / 24 h / 72 h / 15 dias (conta com o jogador fora) |
| Vencer um animal selvagem | adianta 10 min |
| Completar missão ou conquistar pelagem | adianta 1 h |
| Andar 500 studs junto com o lobo | adianta 10 min (parado não conta) |
| Teto | 12 h adiantadas por dia |
| Medo do Filhote | passa 8 s depois do último golpe ou com o agressor a mais de 45 studs |
| Ordem de descansar na briga | larga aqueles inimigos até ficarem 8 s sem bater; inimigo novo: defende |

Implementação e provas (rpg_roblox, 1 jogador, gaveta de teste):
1. **Revidar.** `IdadeLobo.loboAtacado` → `K.donoAtacado(dono, agressor, true)`. Só contra selvagem (regra 19). Defeitos achados e corrigidos: o Jovem escolhia golpes que a idade ainda não tem; parava na distância do adulto; a boca baixa errava o corpo (0 acertos em 50 s → 5 em 40 s, `pontosGolpe`); a ordem de descansar não valia se o selvagem continuasse mordendo o dono (`L.largou`).
2. **Filhote.** Atacado de frente, dá a volta e fica atrás do dono em 6–10 s; nunca entra em defesa.
3. **Crescimento.** Vitória +600 s, 800 studs juntos +600 s, missão +3600 s no jogo. Registro antigo migra para a mesma idade (`v = 2`). Teto por dia vale também ao juntar duas sessões e na virada do dia (`ant`; achados do Codex). O cartão da mochila cortava o tempo; agora "Filhote 6h", "Jovem 18h", "Pré-ad. 2d".
4. **Nado.** Calado, margem e passo no tamanho da idade; cabeça fora da água nas 5 idades (0,6 a 2,9 studs). Respingo e poeira também no tamanho (`LoboSons_Cliente`).
5. **Pelagens.** Cinza, neve e lendário nos 5 corpos; tirar devolve a cor da idade; crescer vestindo mantém. A aura cobria o Filhote: agora segue o tamanho (`AuraPelagem_Cliente`).
6. **Dois jogadores: PENDENTE.** O Studio do Crocodilo estava em teste e a memória não comporta os dois.
7. **Salvo:** v849 (volta v837). As versões 838–848 são do salvamento automático durante o trabalho.

Itens 1–5 aprovados pelo Codex (delegado).

### 20/12 — Item 3, ajuste pedido pelo usuário: crescer aos poucos
Decisão do usuário: "quero que ele cresça progressivamente, sem crescer do nada pra jovem, mas sim ir aumentando o tamanho".
- O tamanho sobe sem parar: 0,27 ao nascer, 0,65 ao virar Jovem, 0,85 Pré-adulto, 1,0 Adulto, 1,10 Ancião (`I.tamanho`). Os ossos vão junto do repouso de uma idade para o da outra.
- Ação que adianta o tempo: cresce em passos de até 0,4% a cada 0,12 s (`passoTamanho`, `passoSeg`) **[PROVISÓRIO]**. Não cresce montado, nadando ou em golpe; retoma depois.
- Medido: ombro nas trocas 3,55→3,56, 4,57→4,58, 5,33→5,35, 5,89→5,90. Montar com tamanho 1,057: ok.
- Limite: corpo e pelo (textura) ainda trocam de uma vez na mudança de idade, já no mesmo tamanho. Vida, dano e poderes continuam por idade.
- O raio de acerto do corpo agora acompanha o tamanho (`corpoDe`). Aprovado pelo Codex (delegado); aguarda o usuário.

**APROVADO PELO USUÁRIO em 20/12/2026** ("aprovo"): lote "Lobo companheiro", itens 1 a 5, com o crescimento aos poucos (v851). Pendente só o teste com 2 jogadores (item 6).

## 20/12/2026 — Lote "Cuidar do lobo" (aprovado pelo Codex (delegado); o usuário respondeu "Certo" e pediu o carinho colado no lobo; refeito, place v866, volta v861)
Decisões do usuário (20/12):
- **Fome:** leve, nunca morre; só conta com o jogador no jogo; com fome o lobo fica um pouco mais lento e fraco e pede comida.
- **Comida:** vem da caça. Cervo e javali vencidos pelo jogador ou pelo lobo dele dão carne, que vai para o Inventário.
- **Vínculo:** gestos novos (sentar e uivar com o jogador) e um bônus pequeno, que não vale contra outros jogadores.
- **Jeito próprio:** brincalhão, calmo, corajoso ou desconfiado ao nascer; o cuidado muda aos poucos.
- Nome escolhido pelo jogador com o filtro de palavras do Roblox. Nenhum clipe novo publicado. Números provisórios.

Feito (módulo novo `CuidadoLobo.luau`; números em `ConfigKitLobo.Cuidado`, todos PROVISÓRIOS):
- **Roda em 3 páginas:** principal (Montar, Cuidar, Descansar, Fechar), cuidar (Carinho, Carne, Gestos, Voltar) e gestos (Sentar, Uivar, Voltar). Ficha com nome, jeito, fome e vínculo no alto da tela.
- **Nome:** 2 a 16 letras, filtro do Roblox no servidor, aparece sobre o lobo e na mochila.
- **Carinho (refeito a pedido do usuário, 20/12):** o jogador encosta no ombro do lobo, vira para ele e a mão alisa o pelo (alvo preso ao osso; largura medida na malha de cada idade); no Filhote ele se ajoelha. O lobo fica parado enquanto recebe e só depois reage. De longe o servidor recusa; se o jogador sai andando, o carinho para. Testado nas 5 idades e nos dois lados, com 1 jogador. Filhote rola a barriga, Jovem pula, Pré-adulto chama para brincar, Adulto saúda, Ancião senta; Desconfiado novo só observa.
- **Carne:** cervo (vida 60) dá 3, javali (vida 90) dá 4, só para quem derrubou; o animal volta em 120 s.
- **Fome:** 90 min de jogo do cheio ao vazio; carne enche 35; faminto (15 ou menos) = -8% velocidade e -10% dano, só em lobo que se monta.
- **Vínculo:** níveis em 0/100/300/700 com teto por dia; nível 2 senta junto, 3 uiva junto e +3% de dano, 4 +5%; zero contra jogador ou animal de jogador.
- **Jeito:** sorteado ao nascer; muda gestos e reação ao carinho.
- **Dados:** campo `cuida` no registro do Refúgio, juntado por sessão.

Testado em Play de 1 jogador, gaveta de teste: recusas do nome; carinho longe e sem pescoço recusado; cervo e javali caçados; carne 4 > 7; 1 h faminto sem morrer; bônus 0 contra jogador; duas sessões juntadas sem dobrar; 3 falhas seguidas e salvou depois; mudança no último instante voltou; fome não volta durante a gravação (70 passos).
Não testado: 2 jogadores, celular real, censura do filtro (o Studio não censura).
Limitações: só se caça montado (Adulto/Ancião), então lobo novo depende de carne já guardada; há só 2 cervos e 1 javali, na Lagoa 5.

### 20/12/2026: lobo com corpo sólido (usuário: "Aprovo, porem deixe colisao, sem entrar dentro do lobo")
- O carinho foi aprovado pelo usuário, com um pedido: o jogador não pode entrar dentro do lobo.
- **Como funciona.** O lobo continua ancorado e sem colisão física, para não empurrar o mundo nem o cavaleiro. Cada cliente empurra o próprio personagem para fora de duas cápsulas, que seguem a pose animada dos ossos (deitado e sentado acompanham):
  - tronco: da Pelve até a frente do peito (ombro + 0,9 × tamanho), com raio igual à meia largura do ombro de cada idade;
  - pescoço: de Pescoco1 até a Cabeça, com 55% desse raio.
- **Folgas.** O jogador fica a 0,9 do corpo. Com a mão no lobo, a folga cai para 0,6, para a respiração dele não empurrar o jogador. O empurrão roda antes e depois da física de cada quadro: com FPS baixo, entrava ~1 stud num quadro.
- **Onde vale.** Todos os Lobos Ancestrais (selvagens e de jogadores). Desliga com o jogador montado e para lobo no Refúgio. Só vale na altura do corpo: dá para pular por cima do filhote. Patas e rabo não são sólidos.
- **Erro antigo corrigido.** O atributo Idade "Pre-adulto" não batia com a tabela "PreAdulto" no cliente. A caminhada do carinho do Pré-adulto usava as medidas do Adulto.
- **Testado em Play com 1 jogador:**
  - atravessar pela anca, meio e ombro, dos dois lados, nas 5 idades: o jogador para no limite, com 0 quadros dentro;
  - o Filhote, que é curto, o jogador contorna;
  - lobo deitado e sentado: nunca entra;
  - dar a volta pela frente: nunca entra (pior caso −0,25);
  - carinho nas 5 idades: a mão fica no pelo (0,1 a 0,9);
  - montar: firme na sela; descer: cai ao lado.
- **Aprovação.** Aprovado pelo Codex (delegado) na rodada 2: o Codex retirou o apontamento da rodada 1, de que a pose seria a de repouso, depois das medidas no cliente.
- **Place e commit.** rpg_roblox salvo na versão 872 (para voltar: 866), com commit local.
- **Não testado:** 2 jogadores e celular real.
- **Usuário (20/12): "aprovo".** Corpo sólido APROVADO pelo usuário.

## 20/12/2026 — Decisões do usuário para o próximo lote
- **Regra (decisão do usuário, 20/12):** se um selvagem morde só o lobo do jogador (o dono não foi atacado), o lobo **revida o selvagem**. Ele continua sem começar briga e sem atacar jogador sozinho (regra 19). Correção de 21/12: já estava implementado desde 20/12 (lote "Lobo companheiro", item 1).
- **Próximo lote escolhido:** "Sons do lobo r2". Lista aprovada pelo usuário ("aprovo"). Já existe: sons calmos aprovados em 10/12; passo por solo; voz mais fina no Filhote. Falta: Comer, Beber, DormirEnrolado, Espreita, PerseguirRabo e Carinho sem som; Ganido e LatidoAviso usam suspiro e rosnado no lugar.

## 21/12/2026 — Lote "Sons do lobo r2" (lista aprovada pelo usuário; aguarda o ouvido dele)
- **Sons novos, só da biblioteca grátis do Roblox:** comer (mastiga e rasga), beber (lambidas), dormir (respiração de sono), carinho (suspiro), ganido e latido de verdade, perseguir o rabo (fôlego animado) e espreitar (passo a 35% e um roçar de folhas). Volumes e tons PROVISÓRIOS.
- **Arquivos:** `SonsLobo`, `LoboSons_Cliente` e uma linha no `CuidadoLobo` (avisa na hora que a mão parou).
- **Testado em Play com 1 jogador (gaveta de teste):** comer e carinho pelo pedido do dono; beber na beira do rio; ganido e latido nas 5 idades; carinho interrompido (suspiro some em 0,37 s e não começa outro); acordar (respiração some em até 0,41 s); selvagem dormindo sozinho. Custo 0,05 ms por quadro.
- **Aprovação.** Itens 1 a 6 aprovados pelo Codex (delegado). O Codex e o Claude não ouvem o som: a naturalidade e o volume dependem do usuário.
- **Place.** rpg_roblox salvo na versão 879 (para voltar: 872). Cópia no Studio: `ServerStorage._Backup_Lobo_21dez_sons`.
- **Não testado:** selvagem bebendo sozinho (não havia água perto), 2 jogadores e celular real.

### 21/12/2026 — Correção dos sons (pedido do usuário)
- **Usuário:** "sem som de dormir e de carinho, e o som de comer e beber estao muito forcados".
- **Dormir e carinho:** sem som do lobo (nem a respiração comum, nem o cheirinho logo depois do carinho).
- **Comer e beber:** uma gravação contínua e baixa (animal mastigando; água calma) no lugar de pedaços repetidos de ossos quebrando e de poça.
- **Aprovação.** Itens 1 a 3 aprovados pelo Codex (delegado); aguarda o usuário ouvir. Testado em Play com 1 jogador, só no Adulto.
- **Place.** rpg_roblox salvo na versão 883 (volta 879).
- **Usuário (21/12): "aprovo".** Lote "Sons do lobo r2" APROVADO pelo usuário.

## 21/12/2026 — Conferência do "lobo revida o selvagem" (só leitura e teste, nada mudado)
- A regra já funciona: golpe do selvagem no lobo (dono sem dano) → o lobo revida em menos de 0,5 s; Descansar encerra a briga.
- Achado: a briga entre lobos é lenta. Em 40 s, o lobo do jogador acertou 1 golpe (12) e o selvagem 2 (24). Os dois ficam colados, girando para se soltar, e a Mordida e a Garra são recusadas por ângulo ("fora do cone") ou distância. Proposta de lote enviada ao usuário; aguarda aprovação.

## 21/12/2026 — Lote "Briga entre lobos" (lista aprovada pelo usuário; aguarda o olho dele)
- **O que mudou.** Na briga a pé entre dois lobos (o do jogador e o selvagem), eles se encaram pisando no lugar, avançam, mordem e recuam um passo, um de cada vez. A cabeça acompanha a ladeira e a altura do rival. Colados, se separam em cerca de 1 s. Dano e vida iguais.
- **Números PROVISÓRIOS** em `ConfigKitLobo.IA_Lobo.duelo`: cada lobo tenta um golpe a cada 4 a 6 s; esquiva anunciada a cada 20 s.
- **Medido em 40 s, versão final, golpes certos (jogador/selvagem):** Jovem 6/6, Pré-adulto 8/5, Adulto 5/8, Ancião 7/4. Antes, no Adulto: 1/2. De frente um para o outro 82% a 97% do tempo.
- **Filhote:** não briga, fica com medo e foge. Descansar, dono longe e montar encerram a briga.
- **Contra pessoa:** código não mudou. Teste no mesmo ponto, 30 s: antigo 1 e 23 golpes; novo 2 e 22.
- **Falha antiga achada, não corrigida (fora do lote):** o selvagem às vezes para a cerca de meio passo da pessoa parada e quase não morde (1 a 2 golpes em 30 s).
- **Não testado:** 2 jogadores reais e celular.
- **Aprovação.** Itens 1 a 5 aprovados pelo Codex (delegado). Aguarda o usuário.
- **Place.** rpg_roblox salvo na versão 896 (volta 883). Cópia no Studio: `ServerStorage._Backup_Lobo_21dez_briga`.

### 21/12/2026 — Briga entre lobos r2 (usuário reprovou a primeira: "ta mto parado essas brigas")
- **Agora em rodadas:** os dois trotam em volta um do outro (1 a 1,8 s), um entra correndo e morde, às vezes o outro responde na hora (35%), e os dois saem e voltam a rodear. A roda fica presa perto de onde a briga começou. Dano e vida iguais. Números PROVISÓRIOS.
- **Medido em 40 s (lobo do jogador / selvagem):** tempo andando Jovem 88%/68%, Pré-adulto 86%/78%, Adulto 74%/70%, Ancião 84%/79%; golpes certos 6/5, 3/8, 4/4, 4/5 (o 3 do Pré-adulto ficou abaixo da meta de 4; em outra rodada deu 5).
- **Aprovação.** Itens 1 e 2 aprovados de novo pelo Codex (delegado). **APROVADO PELO USUÁRIO em 21/12/2026 ("aprovo").**
- **Place.** rpg_roblox salvo na versão 903 (volta 896 = briga parada; 883 = antes do lote).

## 22/12/2026 — Lote "Selvagem contra pessoa e 2 jogadores" (lista aprovada pelo usuário; aguarda o olho dele)
- **Mudança de regra pedida pelo usuário.** Em 14/12 ficou "selvagens mordem parados"; em 22/12 o usuário aprovou a lista nova: perto da pessoa (16 studs), o selvagem rodeia trotando, entra correndo, morde e sai, como na briga entre lobos. Longe, corre até ela como antes. `ConfigKitLobo.Selvagem.rodaPessoa = true`, `IA_Lobo.duelo.rodaPessoa = 1.15` (raio da roda) [PROVISÓRIO]. Dano e vida iguais.
- **Antes:** contra a pessoa parada, 1 a 2 mordidas em 30 s (parava ~0,6 stud antes).
- **Agora (30 s, pessoa parada):** 7 a 8 acertos (último teste: 4 Mordidas, 2 Garras, 1 Investida, todos com dano); lobo andando 83% a 88%; corpo do lobo dentro da pessoa 1% (o bote para no corpo dela). Pessoa andando devagar: 2 a 4 mordidas, lobo andando 93% a 95%.
- **Erro corrigido:** `mordendo(nil)` quando o rival é pessoa (7 erros da IA); depois, 0.
- **Briga entre lobos conferida de novo:** 7 e 4 golpes em 30 s, selvagem andando 79%.
- **2 jogadores: PENDENTE.** O servidor local + 2 jogadores abriu, mas a memória livre caiu de 8 para 2,3 GB, as janelas do teste não aparecem para a ferramenta e o Bootstrap expulsa jogadores de teste. Precisa ~14 GB livres.
- **Aprovação.** Itens 1 e 2 aprovados pelo Codex (delegado). Aguarda o usuário.
- **Place.** Não salvei por conta própria (o mapa tem o Crocodilo sem aprovação); o Team Create pode gravar versões sozinho. Vídeo: `review/selvagem_pessoa/pessoa.mp4`.

## 22/12/2026 — Investida que persegue (decisão do usuário: só os selvagens)
- **Pedido.** "a investida persegue". O usuário respondeu "aprovo" à proposta; a opção recomendada era **só os selvagens**, e foi a aplicada. A Investida do lobo do jogador continua reta.
- **Como ficou.** Durante a corrida, a Investida do selvagem vira até 90°/s atrás do alvo, se ele estiver até 100° à frente (`ConfigKitLobo.Investida.persegue = {giro = 90, cone = 100}` [PROVISÓRIO]; `LoboKit_Servidor.investida`). Dano igual. `K.investidaReta` (flag de teste) desliga a curva.
- **Medido (Play, lugar limpo, 14 studs, pessoa 6 ao lado fugindo a 8):** reta 0/5, persegue 5/5; no vídeo, 0/4 contra 4/4. Fugindo a 16 (correndo), os dois erram (0/5): dá para escapar. Até 17 studs, quem só corre de lado perto da linha é pego pelas duas (6/6), porque a corrida dura ~0,5 s.
- **Aprovação.** Aguarda o usuário (fora da lista do lote; sem conferência do Codex). Vídeo: `review/investida_persegue/investida.mp4`.
- **Incidente de teste.** Um Play abriu sem o código novo e com a gaveta de teste desligada e ficou aberto ~70 s antes de eu fechar; pode ter gravado o registro real do jogador de teste.

## 22/12 Investida mais longa (decisão do usuário: "para selvagem o 2,5x, para o lobo domestico 1,75x")
- A corrida da Investida ficou maior: selvagem 2,5x e lobo do jogador 1,75x a distância do clipe (12,4 studs). Números **[PROVISÓRIO]** em `ConfigKitLobo.Investida.alonga`.
- Como: no meio do galope (0,6 s) o clipe da Investida pausa por baixo e toca a Corrida (21,43 studs/s, a mesma passada); no fim o clipe volta para o bote. Selvagem +0,87 s, jogador +0,43 s. O cliente recebe o tempo extra e estica o vento e as faixas.
- A IA do selvagem usa a Investida até 34 studs (`IA_Lobo.investida.maxSelvagem`); a do lobo do jogador até 25.
- Medido (Play, gaveta de teste): corrida inteira do selvagem 31,6–32 studs; lobo do jogador 22–25. Pessoa fugindo devagar a 28 studs: o selvagem acertou de 22 e 26 studs. A IA escolheu sozinha a Investida a 26 studs.
- Teste: o Crocodilo companheiro do jogador de teste e o lobo do jogador atrapalhavam; foram guardados ou postos para descansar só no Play.
- Vídeo: `review/investida_longa/investida_longa.mp4` (0:00 selvagem, 0:13 seu lobo). Mapa não salvo. **APROVADO PELO USUÁRIO em 22/12 ("aprovo")**; os números continuam provisórios para balanceamento.

## 23/12 Lote "Alcateia contra pessoa" (lista aprovada pelo usuário: "aprovo"; modo delegado ao Codex, regra 18)
Teste: os 3 lobos da Alcateia1 contra uma pessoa parada e invulnerável junto da toca deles (1046, -520), 30 s por rodada, Play com gaveta de teste. Fora do território a alcateia não ataca (regra de antes); por isso o teste é na toca.
- **Item 1, cerco em lados diferentes.** Quem ataca a pessoa roda para o lado vazio do cerco (longe do companheiro mais perto; `Alcateia.cercoAfasta = 100` graus **[PROVISÓRIO]**). Cercado (os 3 a até 25 studs, sem vão maior que 180°): antes 18%; depois 53–70% em 7 rodadas. Aprovado pelo Codex (delegado).
- **Item 2, revezamento.** Já existia: no máximo 2 mordendo (`maxMordendo = 2`), vez de 7–11 s. Novo: quem espera anda de um lado para o outro no seu lugar, em vez de ficar parado rosnando (`cercoPasso = {22°, 2,2 s, +0–1,2 s}` **[PROVISÓRIO]**). Medido: nunca mais de 2 juntos; os 3 lobos acertam na maioria das rodadas (2 ou 3 lobos); 6–12 acertos em 30 s (antes 7); movimento de 62% a 90% por lobo. Aprovado pelo Codex (delegado).
- **Item 3, Investida em grupo.** Antes de saltar ou dar a Investida, o lobo confere se um companheiro já está no bote contra o mesmo alvo ou no corredor (`corredorLado = 3,2` **[PROVISÓRIO]**); se estiver, não vai junto (antes dois saltavam juntos e caíam um dentro do outro). Investidas de 16–18 studs com o corredor livre. Aprovado pelo Codex (delegado).
- **Item 4, sem atravessar.** Enroscado com o companheiro na briga, o lobo desliza para fora; e a cada quadro dois da mesma alcateia em briga com os corpos sobrepostos são afastados (`separaVel = 5` studs/s **[PROVISÓRIO]**; no bote só o outro sai). A regra antiga de "passar por dentro depois de 1,5 s" vale só fora da briga (achado do Codex). Encosto entre lobos: antes 2,6–12,4% das amostras, travados até 3 s; depois 0–1,4%.
- Vídeo: `review/alcateia_pessoa/alcateia.mp4` (30 s). Aviso de 20 min: `review/alcateia_pessoa/aviso1.mp4`.
- Fica de fora: teste com 2 jogadores (memória do PC). Mapa não salvo.
- **APROVADO PELO USUÁRIO em 23/12 ("aprovo")**, os 5 itens.

## 23/12 Lote "Alcateia contra quem foge" (lista aprovada pelo usuário: "alrovo"; modo delegado ao Codex, regra 18)
Teste: os 3 lobos da Alcateia1 contra uma pessoa invulnerável que corre (movida pelo próprio cliente, 15–17 studs/s) em círculo de raio 22 dentro do território, 20 s por rodada; e uma corrida reta para fora do território.
- **Item 1, perseguir em leque.** Contra pessoa que corre (> `leque.vel` 6 studs/s) e já está a mais de `leque.perto` (9) studs, a alcateia volta a Perseguir. Antes, o modo briga forçava Pressionar e os lobos rodavam atrás dela em fila. Cada lobo tem uma faixa: o mais perto vai direto, o 2º abre para o lado dele, o 3º vai pelo outro lado; o 2º guarda o lado por `leque.fixa` (3 s) e o 3º fica sempre do lado oposto ao do 2º (achado do Codex). Aprovado pelo Codex (delegado). O que um da alcateia vê, os outros sabem (quem corre na faixa fica de costas). A Investida agora para encostada num lobo que não é o alvo (antes atravessava o companheiro; `LoboKit_Servidor`). Encosto lobo × lobo 0,4–1,1% (4 rodadas antes da correção de lados) e 0,2 / 0,6 / 1,1 / 1,1% (4 rodadas da versão final) (antes até 4,5%).
- **Item 2, cortar pela frente. PENDENTE (decisão do usuário).** O 2º e o 3º lobo miram o ponto de encontro (até `leque.tMax` 2,5 s à frente) mais `leque.lado` 9 de lado e `frente2` 4 / `corte` 10 à frente. Quem espera a vez corre na faixa. Lobo ao lado ou na frente: antes 16–23%; versão final (lados corrigidos) 30/21/25/31%, acertos 2/3/2/0 em 20 s. Tentativas que pioraram e foram desfeitas: corte 14 (média 28,75%, 1,75 acertos) e o lobo do corte pelo lado de dentro da curva (16% e 20%). O Codex recusou nas rodadas 1 e 2 por ficar abaixo da meta. O que segura os acertos é a regra aprovada "selvagem contra jogador morde parado": correndo, só a Investida e o Salto acertam. Liberar morder andando contra quem foge é regra de jogo: fica com o usuário.
- **Item 3, desistir juntos.** Aprovado pelo Codex (delegado). Já existia (coleira comum da alcateia). Medido: os 3 desistem com até 1,1 s de diferença quando a pessoa passa de ~66–83 studs da toca, e voltam para a toca. Sem código novo.
- Todos os números novos **[PROVISÓRIO]**: `Alcateia.leque = {vel 6, lado 9, frente2 4, corte 10, tMax 2,5, perto 9, fixa 3}`.
- Contra pessoa parada (lote aprovado antes) nada piorou: 7–8 acertos em 20 s, encosto 0–1,3%.
- Consulta ao Codex (dúvida): recomendou faixas mais largas com lado estável antes de mexer na regra de morder parado. Feito.
- Vídeo: `review/alcateia_foge/alcateia_foge.mp4` (36 s, 3 capítulos; os capítulos 1 e 2 foram regravados com a versão final do commit 4bf4904). Aviso de 20 min: `review/alcateia_foge/aviso1.mp4`.
- **Situação:** itens 1, 3 e 4 aprovados pelo Codex (delegado); item 2 pendente (decisão do usuário sobre morder andando contra quem foge). Mapa não salvo. **APROVADO PELO USUÁRIO em 22/12 ("aprovo")**, os 4 itens como entregues; o item 2 vale como está e a regra "selvagem morde parado" continua (não foi liberado morder andando).
- Fica de fora: 2 jogadores; jogador montado no próprio lobo. Mapa não salvo.

### 23/12/2026 — Lote "Alcateia contra quem está montado" (lista aprovada pelo usuário: "aprovo"; modo delegado ao Codex)
**APROVADO PELO USUÁRIO em 23/12 ("aprovo"), os 5 itens como entregues.** Mapa não salvo.
Decisão do usuário (22/12, "aprovo" à recomendação): no montado, os selvagens mordem **os dois**, o cavaleiro e o lobo. Isso já vale pela regra aprovada de 07/12 (o golpe vai no lobo montado quando ele está ao alcance; senão, no cavaleiro), mantida sem mudança.
- **Item 1, medir como estava.** Trotando em círculo na toca: 4 / 8 / 7 acertos em 20 s; galopando, 0. Três ou mais lados ocupados em 0–12% do tempo. Selvagem dentro do lobo montado em 3,9–5,4% das amostras. Causas: (1) o passo montado (`LoboMontaria`) só olhava chão e parede e atravessava os selvagens; (2) cada selvagem trocava de alvo entre cavaleiro e lobo; (3) o passo da briga (`passoDuelo`) media a folga só até o cavaleiro e entrava no lobo dele. Aprovado pelo Codex (delegado).
- **Item 2, cercar e perseguir o montado.** `LoboMontaria`: o passo montado não entra em outro lobo (mesma silhueta da IA, `IA2.folgaCapsulas`/`pisoCorpo`): desliza ao longo dele ou para, e a velocidade cai para a do Andar. `LoboIA`: cavaleiro + lobo montado = um alvo só, o cavaleiro (`cavaleiroDe`/`montariaDoCav`); a ameaça do lobo montado é esquecida; a visão dividida vale também para quem vê só o lobo montado; `passoDuelo` mede a folga até o corpo do lobo montado. Depois: 3+ lados em 23–37% do tempo, lobo ao lado/frente 41–50%, 3–5 acertos em 20 s, lobo × lobo 0,0%, selvagem × lobo montado 0,0–3,9% (entrar de verdade, abaixo de −1,0: 0,9%, só a Investida que acerta e fica ~0,6 s encostada). Aprovado pelo Codex (delegado).
- **Item 3, morder o cavaleiro ou o lobo.** Sem código novo. Somando as rodadas: 6 acertos no cavaleiro e 11 no lobo. Aprovado pelo Codex (delegado).
- **Item 4, seu lobo revida com os poderes.** Sem código novo. Montado, Mordida/Garra/Investida/Salto acertam os selvagens (8, 3 e 7 acertos em rodadas de 19–28 s); quem leva o golpe sai da vez ou se esquiva e volta; uma Investida derrubou um selvagem (FINALIZAR). Limite: vencer leva muito tempo (8–12 de dano por golpe contra vida 400; números provisórios). Fugir galopando funciona. Aprovado pelo Codex (delegado).
- **Item 5, desistir juntos.** Sem código novo (coleira). Galopando para fora: 4,6 / 5,1 / 5,5 s e 4,6 / 5,0 / 5,3 s; diferença máxima 0,9 s; voltam para a toca. Aprovado pelo Codex (delegado).
- **Sem regressão a pé:** parado na toca 20 s, 6 acertos, IA_ERRO 0.
- **Decisão do usuário (23/12, opção 1):** montado, os selvagens usam os poderes também no seu lobo. Quando a vida do lobo chega a zero com você montado, **o lobo cai e vai ao Refúgio (não morre, regra de 11/12) e você é arremessado e continua a pé**; você só morre se a sua própria vida acabar. Já era assim no código; conferido em Play: lobo com 15 de vida perto da alcateia, duas mordidas, "DESMONTAR imediato (queda do lobo)" + "INCAPACITADO (vida zerada)", jogador em pé a 7,3 studs, vida própria intacta. Nada mudado no código.
- Vídeo: `review/alcateia_montado/alcateia_montado.mp4` (81 s, 5 capítulos). Aviso de 20 min: `review/alcateia_montado/mont12.mp4`. Mapa não salvo.

## 23/12/2026 — Decisões do usuário para o próximo lote ("os 3")
- Lote com os 3 assuntos: equilíbrio da luta contra a alcateia, teste com 2 jogadores, alcateia contra outras espécies.
- **Tempo da luta:** um jogador sozinho, com o lobo Adulto, vence os 3 selvagens em **cerca de 1 minuto**.
- **O que muda:** **só a vida dos selvagens** (o dano dos poderes e o PvP ficam iguais).
- **2 jogadores:** tentar com tudo aberto; se a memória cair demais, parar sozinho e avisar, sem fechar nada do usuário.
- **Outra espécie no território** (urso, javali-do-brejo selvagens): a alcateia **ataca como a uma pessoa** (cerca e morde quem entra; para na borda). Regra 19: presas continuam só fugindo.

### 23/12/2026 — Lote "Alcateia: equilíbrio, 2 jogadores e outras espécies" (lista aprovada pelo usuário: "aprovo"; modo delegado ao Codex)
- **Item 1, medir a luta.** Antes, todos os lobos tinham vida 400. Montado, com os poderes: o seu lobo caiu em 171 s, e os 3 selvagens perderam 295 de 1.200. A pé (o seu lobo defendendo): ele caiu em 119 s, depois de tirar só 38. Aprovado pelo Codex (delegado).
- **Item 2, vida dos selvagens.** `ConfigKitLobo.VidaLoboSelvagem = 35` **[PROVISÓRIO]**; `registrar` usa essa vida para lobo sem dono; lobo de jogador continua 400 + idade; dano e PvP iguais. Medidas montado (teste automático): 45 → 78 s; 40 → 91 s; 35 → 82 s com mira ruim; **35 com mira de jogador → 71,4 s** (meu lobo 317/400); gravação do vídeo: 37,4 s (337/400). Aprovado pelo Codex (delegado) na rodada 3.
  - **Correção do lote anterior** (`LoboIA`): o selvagem mordido pelo lobo montado "desistia" com vida cheia ("montado: o alvo e o cavaleiro"). Agora o golpe do lobo montado conta como ataque do cavaleiro, e a ameaça no lobo montado passa para o cavaleiro.
- **Item 3, outra espécie no território.** O ataque já existia por "perto/aproximando"; agora, como a uma pessoa, o selvagem ataca qualquer **Criatura que não seja lobo** vista a até 45 studs dentro do território (`SV.ataqueRaio`), selvagem ou de jogador. Lobo Ártico conta como a mesma espécie; presas continuam só caçadas. Teste com urso só de teste (sem gravar no mapa): visto a 37 studs, Salto/Investida/Mordida; ao sair, os 3 desistem com 0,8 s de diferença e voltam à toca. Urso de jogador também é atacado (regra 19). A IA dos lobos pausa sem jogador a menos de 300 studs (desempenho, já existia). Aprovado pelo Codex (delegado) na rodada 2.
- **Item 4, 2 jogadores: PENDENTE.** Servidor local + 2 jogadores: a memória livre caiu de 8,3 GB para 1,0 GB em 42 s (precisa ~14 GB). Parei e fechei só os processos do teste.
- Vídeo: `review/alcateia_equilibrio/alcateia_equilibrio.mp4` (87 s, 2 capítulos). Mapa não salvo.

- **23/12 r2 — usuário: "por que o urso ta andando parado, e nao foi atacado, e tambem a luta esta muito parada"** (itens 2 e 3 reabertos). Causas e correções:
  - Urso de teste: era um boneco sem animação; agora anda e reage com os clipes do próprio urso (Andar/Corrida/ReacaoImpacto), só no teste.
  - Só 1 lobo lutava com outra espécie e esquecia em 8 s: a ameaça de outra espécie agora é "pessoal" (a alcateia toda ajuda; só desiste na borda).
  - Corpo do alvo (urso) contava como chão ("passo recusado: degrau 27"): o alvo saiu do raio do chão.
  - Mordida encostada (-0,2 do focinho) dava "sem alvo" porque o tronco ao lado tapava a linha peito→meio: boca/pata encostada (≤ metade do limite) acerta sem essa linha.
  - Luta montado parada: contra cavaleiro o selvagem caía no "morde parado" e media a distância só até o cavaleiro; agora mede o corpo do lobo dele, roda/entra/sai como contra pessoa, e a boca pode pegar o lobo (o servidor já aceitava). O golpe do lobo montado vira ameaça do cavaleiro também na ajuda da alcateia.
  - Lobo empurrado contra o colisor de um Carvalho lia o topo do tronco (19 acima) como chão e travava: parte sólida bem acima do lobo não conta como chão. Travado numa borda na luta, o lobo pede um caminho ao PathfindingService e contorna.
  - Medidas (robô de teste montado): parado antes 28–95% do tempo; depois 11–40%. Urso: os 3 atacam, 11 golpes em 30 s, desistem juntos na borda e voltam.
  - `VidaLoboSelvagem` 35 → **40** [PROVISÓRIO]: com mais movimento a 35 deu 37–57 s; a 40 uma gravação passou de 80 s (último selvagem recuou para fora do território).
  - Vídeo: `review/alcateia_equilibrio/alcateia_equilibrio_r2.mp4`. Mapa não salvo.
- **23/12 — APROVADO PELO USUÁRIO** ("aprovo"): lote "Alcateia: equilíbrio, 2 jogadores e outras espécies" com a correção r2 (luta com mais movimento, urso atacado pela alcateia, vida selvagem 40 [PROVISÓRIO]). Item 4 (2 jogadores) segue PENDENTE por memória do PC. Mapa não salvo.

## 23/12/2026 — Lote "Testes com 2 jogadores" (modo automático, Codex delegado)
- Pedido do usuário: "faça diversos lotes agora, sem minha aprovação" (vai sair; permissão ampla). Lista: mesmo lobo para os dois, skins, sons, dois lobos companheiros, briga com dois donos, vídeo.
- **Todos PENDENTES:** servidor local + 2 jogadores derrubou a memória livre de 11,0 GB para 0,8 GB em 45 s (2ª vez). Parei e fechei só os 3 processos do teste. Precisa fechar o Roblox do usuário e o Studio do Crocodilo (não fecho coisas do usuário).

## 23/12/2026 — Lote "Equilíbrio fino e desempenho" (Codex delegado, sem mudar código)
- Robô de teste montado/a pé (módulo temporário, apagado). Saídas literais em `review/equilibrio_fino/medidas_23-12.txt`; vídeo `review/equilibrio_fino/equilibrio_fino.mp4`.
- Montado: 55,4 s (venceu) / 80 s com 1 restante / 80 s com 1 restante. O restante seguia lutando (duelo, Pressionar); o que alonga é a mira do robô ("fora do cone"). Parado 12–33%.
- A pé (jogador não ataca, o lobo defende): 60 s, selvagens parados 28–40%, o lobo do jogador perde 97/400.
- Vida 40 mantida (aprovada pelo usuário hoje) [PROVISÓRIO]; decidir com jogador real.
- Servidor (HeartbeatTimeMs, servidor inteiro): calmo 2,95–4,45 ms; luta média 2,7–4,0 ms, pico 8,1 ms (orçamento 16,7). Desvio por PathfindingService: 0 pedidos nas lutas.
- Itens 1–5 aprovados pelo Codex (delegado). Mapa não salvo.

## 23/12/2026 — Lote "Lobo do jogador contra outra espécie" (regra 19; Codex delegado)
- **Não começa briga:** urso de outra espécie andando a 13–24 studs do dono por 20 s: 0 golpes, 0 DEFESA (9 rodadas). Sem mudança de código.
- **Defende o dono:** o aviso é o evento `ServerStorage.Lobo_DonoAtacado:Fire(jogador, modelo)` (o Crocodilo já usa; **o urso de verdade ainda não avisa** — arquivo do urso, outro chat). Antes o lobo do jogador usava o ciclo entrar/abrir e acertava 0–1 vez em 25 s (investidas paravam nos troncos). Agora:
  - contra Criatura de outra espécie (não lobo, não presa, não jogador) o lobo DO JOGADOR usa o mesmo "roda, entra, morde e sai" aprovado contra pessoa; a alcateia selvagem contra outra espécie não muda;
  - a folga do passo da briga mede até a SUPERFÍCIE do bicho grande (antes: coluna no pivô);
  - briga travada (0,8 s sem passo, 1,5 s no andar normal, ou 5 s contra pessoa/outra espécie sem tentar golpe) sai da briga 2,5 s, contorna e volta. Vale também para a alcateia contra pessoa, só quando trava (regressão: 11 acertos em 40 s, parados 31–35%).
  - Clareira: 7 golpes em 25 s, parado 30%. Sob carvalho: 6, 6 e 1 (contornando troncos).
- **Para quando o dono manda:** "Descansar" encerra a defesa; 0 golpes depois. Sem mudança de código.
- Medidas: `review/outra_especie/medidas_23-12.txt`; vídeo `review/outra_especie/outra_especie.mp4`. Itens 1–3 aprovados pelo Codex (delegado). Mapa não salvo.
- **23/12 — APROVADO PELO USUÁRIO** ("aprovo"): lote "Lobo do jogador contra outra espécie" (commit 3923272). Mapa não salvo.

## 22/12/2026 — Lote "Testes com 2 jogadores" (FEITO; aguarda o usuário)
- Servidor + 2 clientes reais no place leve Testes-loboancestral, com o kit atual (hashes = repo). Medidas: `review/dois_jogadores/medidas_22-12.txt`; vídeo `review/dois_jogadores/dois_jogadores.mp4`.
- **Mesmo lobo / skin / idade / sons:** iguais nos dois clientes (posição até 0,4 stud correndo; nenhum clipe vazio; aura desenhada nos dois; sons com até 0,1 s de diferença, um passo com 0,5 s). O áudio gravado saiu de um cliente só; no outro a prova é o evento Played.
- **Dois companheiros juntos: FALHAVA** (74/313 amostras um dentro do outro, até 1,5 stud; o seguir só via o próprio dono). Correção: `desviaVizinho` + `separarCompanheiros` (`LoboKit_Servidor`), `Movimento.vizinhoDesde/Peso/Vel` [PROVISÓRIO]. Depois: 0 amostras dentro, inclusive em briga.
- **Alcateia contra os dois:** cada lobo defende só o próprio dono (20 de 22 s e 23 de 25 s); o outro fica parado (regra 19). 1 lobo contra 3 acerta pouco (1–4 golpes em 22–25 s); nada mudado nisso.
- Opinião do Codex sobre o vídeo: itens 1, 2, 4 e 6 "parece bom"; sons e a briga do jogador 2 "não dá para ver nos quadros". Não é aprovação.
- **Desempenho (só medição):** lobo no servidor ~1,5% de um núcleo (8 lobos). O gargalo do cliente é `Floresta_Vento` (compartilhado): percorre ~66 mil plantas a cada 0,6 s (~49 ms de uma vez = a "travada a cada 0,61 s" de 27/11) e 7,8 mil árvores 20x/s. Proposta com grade, mesmo visual: `review/desempenho/Floresta_Vento_V4_PROPOSTA.luau` (compila; protótipo com a mesma conta medido em Play: 214 → 21 ms/s; quadros acima de 40 ms 16 → 3 em 10 s e 21/22 → 5 em 12 s). NÃO aplicada.
- `ReplicatedStorage.Animacoes_LoboArtico` = 210 mil instâncias baixadas por cada jogador (109 mil em 20/11): publicar os clipes (chat do Lobo Ártico).
- Salvamento automático do Team Create durante o trabalho: rpg_roblox v975 → v978; Testes-loboancestral v282 → v287. Ninguém mandou salvar; para voltar, v975 e v282.
- **22/12 — APROVADO PELO USUÁRIO** ("Aprovo"): os 5 itens de "Testes com 2 jogadores" (commit b912827) e a troca do `Floresta_Vento` pela versão com grade.
- **22/12 — vento trocado** (`Floresta_Vento` V4 em Edit; fonte `DOCS/estado/Floresta_Vento_V4.luau`; V3 em `ServerStorage.Backup_Floresta_Vento_V3_2212`). Medido com o script instalado: spawn 0 quadros acima de 40 ms em 10 s (antes 16), pior 19 ms (antes 60); mata densa 1 em 12 s (antes 21–22). Plantas e copas mexem em Floresta, Montanhas e Costas e voltam ao lugar ao se afastar. Celular real não medido. Salvo sozinho pelo Team Create (v980).

## 23/12/2026 — Lote "Lobo contra alcateia" (lista aprovada pelo usuário: "aprovo"; modo delegado ao Codex, regra 18)
- **Decisões do usuário (23/12):** (1) lobo Adulto sozinho contra os 3 selvagens, com o dono a pé e sem atacar: **vence por pouco** (cerca de 1,5 a 2 min, bem machucado); (2) alvo: **quem ataca o dono**; se ninguém, continua no mesmo até derrubar; (3) com pouca vida: **recua poucos segundos perto do dono e volta**, sem abandonar.
- Lido no código (`LoboIA`, a confirmar em Play): `escolherAlvo` pesa nível e distância, com só 6 studs a favor do alvo atual, sem olhar quem morde o dono; em `vezDoDuelo`, se o rival olha para outro, o lobo ataca só a cada 3 s; se olha para ele, os dois se revezam, sem contar os outros selvagens.
- **O que mudou no código (só o lobo do dono contra 2+ lobos selvagens; `IA_Lobo.multi`, `ligado = false` volta ao de antes; números [PROVISÓRIO]):**
  - alvo: quem mordeu o dono nos últimos 4 s; senão, o mesmo até cair (`escolherAlvo`; `LoboKit_Servidor` marca `L.mordeuDono`);
  - sem revezamento contra vários (cada rival roubava a vez do outro): ataca a cada 2,1 s, revida quem encosta, roda para longe do outro selvagem;
  - preso entre os corpos: passo para trás; 2,5 s sem conseguir morder: abre e troca de alvo por 4 s;
  - vida abaixo de 35%: corre em volta do dono por poucos segundos e volta; pode repetir a cada 20 s.
- **Medidas** (`review/lobo_contra_alcateia/medidas_23-12.txt`): antes 0 de 3 vitórias; versão final 4 de 4 (91 a 198 s, vida final 143 a 238 de 400); a anterior, igual salvo o recuo, 7 de 7 (63 a 161 s). Termina com cerca de metade da vida.
- **Regras mantidas:** só entra depois da primeira mordida e larga quem passa de 35 studs do dono, por isso há pausas na luta.
- **Conferido:** pessoa a pé (13 acertos em 40 s), urso de teste (7 golpes em 25 s), Descansar (0 golpes depois), não começa briga (0 em 15 s), montado (venceu em 51 s). **PvP não testado de novo** (só leitura do código).
- Armadilha do teste: apagar a alcateia faz a toca renascer em 90 s; apague o marcador `TerritorioLobo` no Play. `reviverTeste` pede o jogador, não `true`.
- Volta no Studio: `ServerStorage._Backup_Lobo_23dez_alcateia`. Mapa não salvo por mim; o Team Create gravou sozinho v998 → v1008 (a v1008 saiu durante um teste e pode ter `RefugioGavetaTeste = true`; no Studio já está limpo).
- **Fechamento (23/12):** o Codex pediu prioridade maior para quem morde o dono (`pesoDono` 60 -> 200) e luta mais curta. **Versão final:** ataque a cada 1,8 s, revide 1,3 s, cada selvagem no lobo do dono a cada 2,4 s (`intervaloSelvagem`). **14 de 14 vitórias**, média 102 s (62 a 180) e 192 de 400 de vida (58 a 303). Mais apertado que isso (2,0 / 1,9) ele passou a perder (1 de 2): descartado.
- Dois selvagens mordendo o dono no mesmo segundo: ele fica no que já atacava (não alterna).
- Itens 1–7 aprovados pelo Codex (delegado). Vídeo `review/lobo_contra_alcateia/lobo_alcateia.mp4` (142 s, 5 capítulos; o 5, montado, é de antes do último ajuste). Descansar, montado, pessoa a pé e urso foram medidos na versão anterior ao último ajuste. **Aguarda o usuário.**
- Opinião do Codex sobre o vídeo: montado "parece bom"; alvo, poderes e pouca vida "não dá para ver nos quadros"; luta até o fim "ajustar" (corpos muito sobrepostos na imagem; medido 2,3–6,0% das amostras, antes 2,7–5,1%). Nada mudado por causa dela.
- Mapa: v998 no começo, v1022 no fim (salvo sozinho pelo Team Create; algumas dessas versões podem ter `RefugioGavetaTeste = true`; no Studio está nil).
- **24/12 — APROVADO PELO USUÁRIO** ("Aprovo"): lote "Lobo contra alcateia", os 8 itens. Os números continuam [PROVISÓRIO].
- **24/12 — decisão do usuário:** dano e vida NÃO se mexem agora; decidir depois, com todos os animais prontos e juntos.

## 24/12/2026 — Revisão final do Lobo, SÓ NOS ARQUIVOS (pedido do usuário: "pode começar com a revisão", sem mexer em dano e vida)
- **Situação:** correções prontas em `studio/kit` (10 arquivos, marcadas "24/12 revisao"), compiladas. **Testadas em Play no mapa Testes-loboancestral em 24/12 (ver abaixo); NÃO instaladas no rpg_roblox**, que continua igual ao commit 15ad46c.
- **Como instalar quando liberar:** backup em ServerStorage; conferir que cada script do Studio = `git show HEAD:<arquivo>`; trocar pelo arquivo do repo; comparar tamanho/hash; testar em Play com `RefugioGavetaTeste = true`.
- Tamanho/hash dos arquivos novos: LoboIA 158960/997715882; LoboKit_Servidor 218722/4052907551; LoboKit_Cliente 113143/2536786566; LoboMontaria 43684/3667509946; LoboMontaria_Cliente 40844/652656034; LoboSons_Cliente 20024/984023271; AuraPelagem_Cliente 12426/3157215174; LoboRefugio 154478/2418201163; MissoesMenu 5313/4100359433; CuidadoLobo 29891/2748791375; 
- **Corrigido (confirmado lendo o código):**
  - Dados: gravação aceita que volta como erro contava ganhos em dobro (campo `ult` + `reg.tent`); no máximo uma gravação em espera por jogador; trocar a missão fixada grava no ciclo de 30 s; o lobo aparece quando a leitura dos dados demora.
  - Refúgio: apertar E duas vezes ou sair do jogo durante a montagem deixava uma área presa no servidor; "desça antes" agora vale para quem está no lobo; sair com o lobo caído e voltar não pula os 60 s.
  - Luta: bônus do Uivo ficava preso se o lobo caísse no meio; Salto cortado deixava o corpo parado no ar; Investida acompanha o chão, para na borda e não fica travada quando acerta cedo; giro cortado não dá mais o tranco de 90 graus; contra vários, o alvo derrubado e fraco perde a vez para quem ainda luta; selvagem finalizado conta para as missões do Refúgio e dá a pele.
  - Entre jogadores (regra 19): defendendo o dono, o lobo não morde jogador nem animal de jogador que só estava ao lado.
  - Montado: o avanço da mordida só vale com golpe aceito e não atravessa parede; descer no meio de um golpe espera ele acabar; o script do lobo não religa mais o pulo das outras montarias; escrever no chat não move o lobo; Ctrl acende o botão Passo.
  - Visual e som: pegadas do Instinto no chão real, até 60 pares (24 no celular) [PROVISÓRIO] (ficavam na altura 0, debaixo do mapa: vão passar a aparecer); brilho dos poderes depois de crescer; aura some junto com o lobo; lobo que demora a carregar não fica mudo; "Uivar junto" não empilha.
  - Desempenho: percepção de um lobo por quadro e nenhuma para lobo pausado ou guardado; vegetação guardada 1 s; silhueta só entre lobos próximos; cavaleiro de outro jogador a mais de 200 studs não é calculado; sons a mais de 140 studs 8 vezes por segundo; aura no celular: 2 mais perto, até 90 studs [PROVISÓRIO]; clipes da marcha preparados antes de montar.
- **Prova fora do jogo (lune, só a gravação dos dados, mesma sequência nas duas versões):** antes 8 carnes viravam 11, 5 viravam 14 e 11 viravam 13; depois, valores certos nos 6 casos. Cem mudanças seguidas: 87 gravações antes, 7 depois.
- **Atenção ao instalar no jogo:** `MissoesMenu` do Studio é mais novo que o do repositório (o Crocodilo acrescentou as missões dele). Não sobrescrever: trocar só a linha de `S.fixar` (`R.mudou` -> `R.sujar`).
- **24/12 — Teste em Play no Testes-loboancestral** (autorizado: "Pode testar"; `RefugioGavetaTeste` ligado só durante o teste, hoje nil; volta = v287 ou `ServerStorage._Backup_Lobo_24dez_revisao`; o Team Create salvou sozinho v288–v290):
  - **Defeito antigo achado no teste e corrigido:** selvagem morto saía de `L.inimigos` e continuava em `I.ameacas`; com outro selvagem vivo e longe, o lobo ficava mordendo o corpo morto (caso visto: mais de 120 s). `defesaPasso` agora limpa a ameaça.
  - Contra a alcateia (Adulto, dono parado): **10 de 10 vitórias**, média 72 s (53 a 118) e 251 de 400 de vida (190 a 289). A versão aprovada dava 102 s e 192 de vida: **ficou mais rápida e mais fácil que o combinado ("vence por pouco", 1,5 a 2 min)**. Números não mexidos (equilíbrio só com todos os animais).
  - Uivo + queda: bônus some aos 8 s. Salto cortado a 7,2 do chão: no chão em menos de 1 s, também montado. Investida: ladeiras de 12, 20 e 28 graus (subida e descida), para na borda e na parede, recusa NaN/infinito; acertando cedo, livre em 1,23 s.
  - Montado: em recarga não avança; descer no meio da Investida/Salto espera o golpe acabar (lobo parado na descida); pulo desligado por outra montaria continua desligado.
  - PvP ligado, animal de outro jogador colado na boca em 391 amostras durante golpes: 0 mordidas nele. Pessoa a pé contra a alcateia: 17 mordidas em 40 s (antes 13).
  - Dono sem vida: os 6 ataques recusados, Descansar funciona, volta ao renascer. Finalizar conta abate para o Refúgio.
  - Refúgio: montado e descendo = recusado; dados que falham 4x e voltam: lobo aparece guardado (36 s); 30 trocas de missão = 0 gravações.
  - Depois do teste: altura na Investida (15 -> 25) e distância até a parede no bote (6 -> 7) ajustadas; não medidas de novo em ladeira/parede.
  - **Não provado aqui:** DataStore real (este mapa não tem acesso à API; rodou em memória), entrar 2x no Refúgio com a área grande, sair do jogo com o lobo caído, 2 jogadores, celular. Sem vídeo.
- **Falta conferir no rpg_roblox:** instalar, Refúgio com a área grande (entrar 2x), gravação real e uma luta. Lista original do que medir: luta contra a alcateia (a Investida, o giro e a troca de alvo mudaram o ritmo, sem mexer em dano nem vida), Investida em ladeira/borda/montado, desmontar no meio de golpes, entrar no Refúgio 2x, queda no Uivo e no Salto, pegadas, PvP ligado com um jogador neutro ao lado.
- **Decisão do usuário (24/12, "nao obedece"):** com o dono sem vida, o lobo recusa ordens de ataque (Mordida, Garra, Investida, Salto, Uivo e Finalizar) até ele renascer; Descansar, nome e cuidados seguem como eram. Feito em `K.pedido`; testar junto com o resto. **Fora desta revisão:** controle (gamepad) não monta, não desce e não pula com o lobo.
- Consultas ao Codex: 3 tentativas de conferência, indisponível (fila ocupada por outro chat).

## 26/12/2026 — Revisão final e ninho INSTALADOS no rpg_roblox pelo chat do Crocodilo (ordem do usuário: "Finalize os animais no que puder, os que ja estao feitos, como lobo, dragoes e crocodilo"; "LHE DOU PERMISSAO A QUALQUER COISA") — sem salvar
- **A revisão de 24/12 (commit aa758a8) está no rpg_roblox**, com os itens abaixo por cima. Volta: `ServerStorage.Lobo_ANTES_2612`.
- **Ninho difícil:** guardas com 170 de vida e dano 1,7x; o alarme chama a alcateia a 130 studs por 75 s, com pelo menos 2 de reforço. O ovo só é seu a 340 studs; quem cai antes perde. Os lobos perseguem o ladrão até lá.
- **Armadura:** a missão da armadura do Refúgio foi ligada (`armaduraLigada = true`), porque a mesa de criação já existe.
- **Preso na boca do crocodilo:** `SerPreso` em `LoboKit_Servidor` (Filhote e Jovem).
- **Tela:** a pé, as barras do lobo subiram e só aparecem se ele estiver ferido ou cansado; o botão Descansar saiu da tela (fica na roda). As regiões do Refúgio abrem também pelas histórias (`conferirHistorias`).
- **Conferido depois das mudanças:** montar, correr, Salto, Garra, descer; Descansar recusado montado; cair, voltar ao Refúgio e recusa de chamar cedo; roubo do ovo com 3 lobos atrás (~18 por mordida). 0 erro de script.
- **Não testado:** 2 jogadores e celular real depois destas mudanças.

### 29/12 — Revisão do Lobo (chat "Pântano — Crocodilo Primordial", a pedido do usuário) — ENTREGUE, aguarda aprovação
Pedido: "Pode cuidar do logo tambem, e verificar o que ainda falta dele, e melhorar i que puder". Este chat assumiu o Lobo; o chat antigo do Lobo não deve reaplicar cópias velhas.
- **Golpes encostam** (só visual, no cliente; dano e alcance iguais): `Contato_Dados`/`Contato_Cliente` agora incluem o Lobo. Medido: 0,4–4,1 studs de folga antes, 0,0 depois. Pessoa 12 de 12; lobo contra lobo 11 de 11. Teto de 6 studs para não esticar o corpo.
- **Voz com a boca** (`SonsLobo`, `LoboSons_Cliente`): mesmos sons e volumes aprovados; o som dura enquanto a boca está aberta e a mordida andando não atrasa mais 0,6 s.
- **Sela** (`IdadeLobo`): aparece no Adulto e no Ancião com dono. Estava invisível desde a importação e o jogador montava sem sela.
- **Rotina noturna** (`LoboKit_Servidor`): dormir de dia e acordar à noite segue `HoraDoMundo` (a hora da tela). O bônus "Caçador Noturno" continua desligado (decisão do usuário).
- **Guardar duas vezes** não deixa mais o lobo voltar invisível (testado).
- **Só visto, sem mudança:** lobo de graça ao entrar já está desligado; lobo solitário tem 40 de vida (provisório aprovado 23/12, antes da regra 20) e os da alcateia do ninho 170.
- **Não testado:** 2 jogadores, celular real, roubo do ovo e pele lendária nesta rodada.
- Volta: `ServerStorage.Lobo_ANTES_2912` e `DOCS/criaturas/antes_2912/`. Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/lobo29_2612.mp4`. Place não salvo por mim; sem commit.

## 29/12/2026: revisão APROVADA pelo usuário

Os 6 itens da revisão foram aprovados, com um ajuste: a linha na boca aberta. Corrigida nas 5 idades (ver `DOCS/mira/LEIA-ME.md`); correção aprovada em 29/12. Salto e investida sem mira agora saem à frente.
