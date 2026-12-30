# Leviatã Jovem — ficha do subchat

> **28/12/2026 — no jogo (rpg_roblox), sem salvar; aguarda a aprovação do usuário.** Ordem dele de 27/12: "crie os animais que ainda faltam". Esta nota vale sobre os trechos antigos que dizem "não existe no Studio".
> - Pronto: selvagem com território, ninho e roubo do ovo; ovo no Refúgio, idades, montaria no Adulto, poderes, defesa do dono, cores e pele lendária. Só em água funda; na areia arrasta devagar e pouco. Testado com corpo de blocos.
> - Código: `DOCS/bichos/src/servidor/Bichos_Mundo/Especies/Leviata`. Modelo final: `BLENDER/Criaturas/Envio_2712/Leviata` (espera a pasta ser liberada no Studio).
> - PROVISÓRIO: elemento Água; números; idades; nome da lendária ("Maré Abissal"). Situação geral: `DOCS/criaturas/PROGRESSO-TODOS-OS-ANIMAIS.md`.

Criatura **domesticável** das **Costas Selvagens**. Espécie-base **Leviatã** (forma regional única: Leviatã Jovem). A outra domesticável do bioma é a **Serpente Marinha**, que tem subchat próprio.

Fontes: `RPG_02_Criaturas_Elementos_e_Poderes_ATUALIZADO`:
- §0: catálogo e regra de montaria;
- §1: tabela de formas;
- ficha "Leviatã — Leviatã Jovem [FICHA-BASE FINALIZADA]";
- §10: padrões visuais;
- §11 e §12: auditoria;
- §15.1 a §15.3: atributos e velocidades propostos;
- §19.2: simulação de duelo.

O `RPG_01` só cita o Leviatã no catálogo. A **ATUALIZAÇÃO OFICIAL de 30/10/2026** prevalece sobre o que vem depois no documento.

Regras de convivência: `DOCS/ORGANIZACAO-CHATS.md`. O Studio é usado por um chat por vez (`DOCS/estado/studio-em-uso.md`).

Ficha criada em 03/11/2026, só com leitura. Nada foi alterado no Studio nem em `src/`.

## 1. Identidade

| Item | Valor | Status |
|---|---|---|
| Bioma / habitat | Costas Selvagens, **oceano** (mar fundo e largo) | [OFICIAL] |
| Nome | "Jovem" é o **nome da forma regional**, não o estágio de vida. A criatura também cresce até Adulto e Ancião | [OFICIAL] |
| Anatomia | Réptil oceânico colossal com **corpo alongado**, **quatro nadadeiras** e **cauda poderosa/musculosa** | [OFICIAL] |
| Especialidade | **Ataques aquáticos colossais, ondas, choque de área e domínio do oceano**; grande pressão em campo oceânico | [OFICIAL] |
| Porte adulto | **55–80 studs de comprimento** (medida ao longo do corpo, **não** altura) | [OFICIAL] |
| Estágios | Ovo, Bebê, Jovem, Pré-adulto, Adulto, Ancião (regra geral) | [OFICIAL] |
| Tamanho por estágio | — | [PENDENTE] |
| Locomoção na água | Nado; superfície e mergulho | [OFICIAL] |
| Locomoção em terra | **Só deslizamento mágico, CURTO e LENTO**, para atravessar pequenas faixas secas. É mais restrito que o da Serpente Marinha. Tempo e energia do deslize estão pendentes | [OFICIAL] / valores [PENDENTE] |
| Fraquezas | **Tamanho colossal**, **espaços confinados** (canais estreitos), **alto consumo de energia** e dificuldade de manobra | [OFICIAL] |
| Rios | Rios de 35–90 studs de largura **não garantem passagem**. Largura, profundidade e curvas precisam ser testadas | [OFICIAL] |
| Montaria | **Só no estágio Adulto**, com arreios de navegação na **superfície** e **mergulho com cavaleiro** | [OFICIAL] |
| Mergulho montado: regras finas | Faltam respiração e segurança do cavaleiro, câmera, profundidade máxima, oxigênio e interações | [PENDENTE] |
| Padrões visuais | **Azul Abissal**, **Negro Oceânico**, **Prateado Profundo**. São só cosméticos: não definem elemento nem raridade | [OFICIAL] |
| Cores exatas, evolução estética por estágio, adornos por raridade | — | [PENDENTE] |
| Painel de referência | `RPG_Referencias_Visuais_GitHub/REFERENCES/03_CREATURES/04-bufalo-serpente-marinha-leviata-cerbero.png` (não tem miniatura de silhueta; o blockout usou a imagem principal) | referência visual |

Papel em relação aos vizinhos:
- **[OFICIAL]** Leviatã = grande ofensiva aquática e impacto no oceano.
- Serpente Marinha = perseguição, constrição e mobilidade aquática mais fina.
- Crocodilo = emboscada em margens e rios.
- O tamanho enorme limita acessos e manobras. O alto gasto de energia impede repetir ondas e movimentos sem parar.

## 2. Elemento e habilidades

### Elemento
- **[OFICIAL — 30/10/2026]** Cada criatura tem **um único elemento natural**. No sistema atual não existe 2º ou 3º elemento, troca de elemento nem fusão elemental.
- **[PENDENTE]** O elemento único do Leviatã Jovem **ainda não foi escolhido**.
  - A ficha-base cita a lista "Água, Sombra, Raio, Gelo": nasce com um e desbloqueia até mais dois por missões. A auditoria §12 repete essa regra. **As duas viraram histórico superado.** Não presumir nenhum dos quatro, nem mesmo Água.

### Habilidades
- **[OFICIAL — 30/10/2026]** Cada criatura tem no mínimo **1 passiva + 3 ativas**. Nomes, efeitos e quantidades são aprovados criatura por criatura. Ataques básicos físicos não ocupam slots.
- **Lista da ficha-base.** Antes era OFICIAL; depois de 30/10 vale como referência anterior. Os papéis gerais são oficiais e os números estão pendentes. A lista final está **[PENDENTE]**:
  1. **Onda Titânica** — onda ofensiva de grande área que desloca inimigos. Não altera de forma permanente o litoral, os rios nem as estruturas. Aviso visual e contrajogo ainda a definir.
  2. **Mergulho Abissal** — mergulho até profundidades apropriadas, reposicionamento e preparo de uma subida ofensiva. **Não atravessa terreno sólido** e **não é fuga invulnerável**.
  3. **Rugido Oceânico** — emissão de pressão aquática com efeito ofensivo e local nos inimigos próximos. Duração, alcance e limiares de interrupção pendentes.
  4. **Ruptura das Marés** — impacto do corpo e/ou da cauda que gera turbulência e desloca o entorno. **Não equivale a uma onda global contínua.**
- **Passiva:** nenhuma definida. **[PENDENTE]**
- **[PROPOSTA — histórico, superada]** A tabela "4 habilidades × 4 afinidades" e as **doze fusões direcionais** (Água+Sombra, Raio+Gelo etc.) contrariam a regra de elemento único. **Não implementar.**
- **[PROPOSTA]** Ataques em escala devem ter preparação perceptível e permitir contrajogo. Efeitos são locais e temporários, sem dano permanente ao ecossistema.
- **[OFICIAL]** A imobilização no PvP segue a regra global: curta duração e resistência a controles repetidos.

## 3. Atributos (Etapa 24)
- **[OFICIAL — 24.1]** 6 atributos: Vida, Defesa, Força, Velocidade, Energia e Poder Elemental. A comparação é entre Adultos de nível 100.
- **[PROPOSTA — 24.2, NÃO APROVADA]** Números do Leviatã Jovem:
  - escala 1–5: Vida 5, Defesa 4, Força 5, Velocidade 3, Energia 2, Poder Elemental 5;
  - valores absolutos: **7.600 HP** (o maior da tabela), Defesa 165, Força 220, Energia 105, Poder Elemental 215;
  - velocidade: terra **5 studs/s** (só o deslize; manobra 1), água **36 studs/s** (manobra 2), sem voo.
- **[SIMULAÇÃO ILUSTRATIVA, NÃO OFICIAL]** §19.2: duelo Serpente Marinha × Leviatã Jovem ≈ 117,9 s.

## 4. Mundo e habitat (segundo os registros do mapa)
Fonte: `DOCS/estado/mundo-costas.md`. Os marcadores estão em `Costas_Selvagens/Habitats/Ecologia_Fauna`, **sem IA**.
- **Versão inicial (M7):**
  - LV1 Abismo Norte: território a 138 de profundidade, refúgio na fossa a 235;
  - LV2 Abismo Sul: 210 / 224;
  - só mar fundo e largo, por causa da fraqueza oficial em espaços confinados.
- **Revisão posterior:**
  - o Leviatã fica **só nas Zonas C/D**;
  - territórios LV1/LV2 de 250–343, refúgios nas fossas de 353–359;
  - corredor ao longo do paredão (mínimo 126);
  - **sem canais estreitos**;
  - a rota do leviatã sobre a plataforma foi corrigida na auditoria.
- Há `LocalNinhoElegivel` com `Ativo=false`. **[OFICIAL]** Ninhos reaparecem em 30–60 min.
- Visão subaquática por profundidade: o alcance cai de 70 (raso) para ~11 (abismo). Isso afeta a câmera do mergulho montado.
- **Conferir no Studio** se os marcadores continuam lá antes de usar (não foi conferido nesta sessão).

## 5. O que já existe

### Roblox Studio (segundo os registros; não conferido nesta sessão)
- `ServerStorage.Biblioteca_Criaturas.Catalogo` registra a forma: medidas, elementos históricos, locomoção, montaria e 4 habilidades. Fonte: `DOCS/estado/criaturas-gerais.md`, 26/10.
- **Nenhum modelo do Leviatã foi importado nem testado no Studio.**

### Blender
Três gerações. Nenhuma foi aprovada artisticamente pelo criador.
1. **C1 (26/10)**
   - Arquivos: `BLENDER/Criaturas/Leviata_Jovem.blend/.glb/.fbx`, mais `_Cor_Azul_Abissal`, `_Cor_Negro_Oceanico`, `_Cor_Prateado_Profundo` e `_Normal` (.png).
   - 22 ossos, 7.216 tris, **69,7 de comprimento** (dentro do oficial).
   - 11 animações: Repouso, Natacao, NatacaoRapida, Subir, Descer, VirarEsquerda, VirarDireita, DeslizeTerrestre, mais MergulhoAbissal, RugidoOceanico e RupturaDasMares.
   - **Falta a Onda Titânica.**
   - Script: `BLENDER/Criaturas/scripts/aquaticos_serpente_leviata.py` (argumento `Leviata`).
2. **V2 refinada (27/10)**
   - Arquivos: `BLENDER/Criaturas/Blockouts/Leviata_Jovem/` (`_blockout`, `_refinado`, `_final` .blend) e `_Export/Leviata_Jovem.glb`.
   - Scripts: `build/build_Leviata_Jovem.py` (alvo de 70 de comprimento), `esqueletos.py` e `pipeline_final.py`.
   - Comprimento do blockout: 74,4.
   - Mudanças: cabeça massiva de réptil marinho com dentes, 4 nadadeiras em remo com raios ósseos, couraça em placas, cristas em leque e cauda com nadadeira vertical.
   - **36 animações** na auditoria numérica `AUDITORIA-ANIMACOES-V2.csv`:
     - locomoção;
     - Arrancada e Frenagem;
     - ReacaoGolpe, AtaqueBasico e Morte;
     - Comer e Descanso (3);
     - Montar, Desmontar e Montado* (5);
     - GuardarNinho, Alerta e Ameaca;
     - nado: NadoParado, NadoCruzeiro, NadoRapido, NadoSuperficie, Mergulho, Emersao, AtaqueSubaquatico e Desacelerar;
     - as **4 habilidades**.
   - "Pequenos ajustes" em AtaqueBasico, Comer, DeitarDescanso, Descanso, LevantarDescanso, GuardarNinho, Ameaca, AtaqueSubaquatico e RugidoOceanico.
   - Andar e Corrida são o deslize terrestre.
3. **V5 (27/10)**
   - Arquivos: `_refinado_v5.blend`, `_final_v5.blend` e `_Export/Leviata_Jovem_v5.glb` (2,6 MB).
   - Revestimento de placas (`build/revest.py`).
   - 29.784 tris (maior malha 16.000), 22 ossos.
   - Animações regeneradas sem retoque manual: 27 aprovadas, 9 com pequenos ajustes, 0 a refazer.
- Não foi encontrado nenhum render de revisão do Leviatã em `review/`.

### Código (`src/`)
- Não há nada específico do Leviatã: nem IA, combate, montaria, nado/mergulho ou sons. A IA, os sons e a montaria que existem são dos dragões e estão em arquivos compartilhados (`Cerebro`, `EstadosDragao`, `ConfigCombate`, `SonsConfig`…).

## 6. Pendências
1. **Decisões do criador:**
   - elemento único;
   - lista final de passivas e ativas e seus efeitos;
   - **regras do mergulho montado** (respiração e segurança do cavaleiro, câmera, profundidade máxima);
   - tempo e energia do deslize terrestre;
   - tamanho permitido das ondas;
   - números (a 24.2 é só proposta);
   - tamanhos por estágio;
   - cores dos 3 padrões.
2. **Modelo:**
   - escolher a base, V2 ou V5 (a V5 é leve: 29,8 mil tris);
   - revisar contra o painel 04;
   - conferir a cavidade da boca para o rugido;
   - conferir as 4 nadadeiras e a cauda com nadadeira vertical.
3. **Estágios:** só existe o Adulto. Faltam Bebê, Jovem, Pré-adulto, Ancião e o ovo.
4. **Roblox:**
   - importar (Import 3D manual) e conferir a escala de 55–80;
   - conferir a linha d'água (superfície × submerso);
   - conferir SurfaceAppearance;
   - medir o FPS de uma criatura de 70 studs, inclusive no celular, e o LOD.
   - Publicar animações exige a conta do usuário.
5. **Animações:**
   - foram auditadas só numericamente, com 9 "pequenos ajustes" na V5;
   - seguir `padrao-movimento-criaturas`: ondulação lenta e enorme que percorre a coluna, nadadeiras em remo, antecipação → contato → recuperação nos ataques.
6. **Sistemas (não iniciados):**
   - IA selvagem: território no abismo, refúgio na fossa, desvio de canais estreitos;
   - companheiro domesticado;
   - montaria de superfície e mergulho;
   - deslize curto em terra;
   - sons: canto/rugido grave, pressão e respingos enormes;
   - VFX: onda, turbulência, bolhas e espuma, com redução por distância.
   - Tudo validado no servidor.

## 7. Próximos passos sugeridos (aguardam aprovação)
1. **Pedir ao criador** o elemento único e o kit (passiva + ativas), e as regras básicas do mergulho montado, antes de qualquer VFX, combate ou montaria.
2. **Revisar V2 × V5** numa prancha lado a lado com o painel 04 (só leitura e renders no Blender) e listar as correções.
3. **Testar a importação num place vazio local**, sem tocar no mapa: escala, nado na linha d'água, Mergulho/Emersão e FPS.
4. **Só depois:** clipes refinados, sons, IA selvagem e montaria de superfície/mergulho, um sistema por vez.

## 8. Pedido do usuário: som de passo por tipo de solo (10/12/2026)
- Recado do chat "Floresta — Lobo Ancestral", com as palavras do usuário: "passe essa funcao a todos os outros chats, dou permissão, deve ter som de passo a cada tipo de solo". Guia: `DOCS/PASSOS-POR-SOLO.md`.
- **Passos: não se aplica.** O Leviatã não tem patas; tem quatro nadadeiras e em terra só desliza.
- **[PROPOSTA]** Um som de arrasto por tipo de solo no deslize terrestre (só fora da água, baixo e calmo). Perguntar ao usuário no próximo lote.

## Desenho novo para o modelo (27/12/2026) — [PROPOSTA], aguarda o usuário
- Imagem: `BLENDER/Criaturas/Quatro_Criaturas_Ref/imagem/leviata_2.png` (feita no gerador grátis do Codex, a partir do painel oficial; pedido em `ped/`).
- Azul-abissal; quatro nadadeiras, como manda a ficha; costas baixas atrás da cabeça para o arreio. A 1ª versão (`leviata_1`) saiu com uma nadadeira a mais.
- **Nada foi modelado e nenhum crédito do Meshy foi gasto.** Regra do usuário (26/12): um animal por vez, com as vistas aprovadas antes de gastar. Aprovado o visual, faltam frente, lado e costas, e só então o modelo.
