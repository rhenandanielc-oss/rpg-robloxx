# Cérbero Sombrio — ficha do subchat

> **28/12/2026 — no jogo (rpg_roblox), sem salvar; aguarda a aprovação do usuário.** Ordem dele de 27/12: "crie os animais que ainda faltam". Esta nota vale sobre os trechos antigos que dizem "não existe no Studio".
> - Pronto: selvagem com território, ninho e roubo do ovo; ovo no Refúgio, idades, montaria no Adulto, poderes, defesa do dono, cores e pele lendária. Valem as decisões do laboratório (17 a 28/11): Sol Infernal, Investida Sombria, Fúria e Vigília. Corpo sem pele alaranjada: o fogo vem só das chamas. Testado com corpo de blocos.
> - Código: `DOCS/bichos/src/servidor/Bichos_Mundo/Especies/Cerbero`. Modelo final: `BLENDER/Criaturas/Envio_2712/Cerbero` (espera a pasta ser liberada no Studio).
> - PROVISÓRIO: números; nome da lendária ("Brasa Eterna"). Situação geral: `DOCS/criaturas/PROGRESSO-TODOS-OS-ANIMAIS.md`.

Criatura **domesticável** das **Terras Corrompidas**. Espécie-base **Cérbero** (espécie própria, separada do Lobo), com uma única forma regional: **Cérbero Sombrio**. A ficha-base está marcada como **FINALIZADA** no RPG_02.

Fontes: `RPG_02_Criaturas_Elementos_e_Poderes_ATUALIZADO` (topo de 30/10, §0, §2, §8 "Cérbero — Cérbero Sombrio", §10, §11, §12, §15, §18.2, §19.2) e `RPG_01` (só cita o Cérbero no catálogo). A **ATUALIZAÇÃO OFICIAL de 30/10/2026** prevalece sobre o que vem depois no documento.

Regras de convivência: `DOCS/ORGANIZACAO-CHATS.md`. Studio um chat por vez (`DOCS/estado/studio-em-uso.md`). Não confundir com o projeto Dragon Ranch.

Ficha criada em 03/11/2026, só com leitura. Nada foi alterado no Studio nem em `src/`.

## 1. Identidade

| Item | Valor | Status |
|---|---|---|
| Bioma | Terras Corrompidas (divide o bioma com o Dragão Sombrio) | [OFICIAL] |
| Anatomia | Corpo **canino quadrúpede musculoso**, **três cabeças**, **pelagem escura** | [OFICIAL] |
| Papel | **Predador agressivo** que persegue e elimina **UM alvo prioritário**, com pressão coordenada das três cabeças | [OFICIAL] |
| Porte adulto | **12–16 studs de altura até os ombros** (não é comprimento) | [OFICIAL] |
| Comprimento total | Não fixado | [PENDENTE] |
| Tamanho dos filhotes / por estágio | Não fixado | [PENDENTE] |
| Estágios | Ovo, Bebê, Jovem, Pré-adulto, Adulto, Ancião (regra global) | [OFICIAL] |
| Montaria | A partir do **Adulto**, com **sela reforçada atrás dos três pescoços** | [OFICIAL] |
| Toxina | **SEM veneno biológico inato.** Veneno ofensivo só com afinidade Veneno (não tratar como vantagem automática) | [OFICIAL] |
| Uma só criatura | Conta como **UMA criatura ativa**: habilidades, energia e recargas são **compartilhadas** entre as cabeças; o jogador controla uma criatura, não três | [OFICIAL] |
| Cabeças | Cada cabeça **pode reagir/atacar inimigos PRÓXIMOS diferentes**, mantendo o foco no alvo prioritário. Não triplica ataques, energia, recargas nem número de criaturas | [OFICIAL] |
| Fraquezas | **Alto gasto de energia** em ataques combinados; **alcance limitado contra voadores** (pouco antiaéreo) | [OFICIAL] |
| Ataque básico | Fica fora dos slots de habilidade (regra global de 30/10) | [OFICIAL] |
| Padrões visuais | **Negro Carbonizado**, **Cinza Sepulcral**, **Vermelho Sombrio**. Só cosméticos: não definem elemento nem raridade | [OFICIAL] |
| Cores exatas de cada padrão | Não confirmadas | [PENDENTE] |
| Painel de referência | `RPG_Referencias_Visuais_GitHub/REFERENCES/03_CREATURES/04-bufalo-serpente-marinha-leviata-cerbero.png`, painel 04 ("muscular · corrompido · caçador"): três cabeças de lobo escalonadas (a central mais alta, rugindo), olhos vermelhos brilhantes, pelo negro desgrenhado com **placas/armadura corrompida** e **fissuras vermelhas incandescentes**, garras grandes, ombros enormes. Legendas: *three heads, muscular build, corrupted fur & armor, aggressive hunter, blighted lands*. Paleta: negros, vermelho escuro/vivo, roxo acinzentado | referência visual |

## 2. Elemento e habilidades

### Elemento
- **[OFICIAL — 30/10/2026]** Cada criatura tem **um único elemento natural**. Não há 2º/3º elemento, alternância nem fusão elemental no sistema atual.
- **Histórico (ficha-base, superado no ponto do número de elementos):** "Sombra, Fogo e Veneno; uma afinidade inicial + até duas desbloqueadas por missões".
- **[PENDENTE]** Qual é o elemento único do Cérbero Sombrio. A lista Sombra/Fogo/Veneno é o conjunto **autorizado** histórico; **não presumir** qual dos três (nem "Sombra" só pelo nome da forma — só os três Dragões tiveram o elemento fixado por nome).
- Se o elemento escolhido não for Veneno, o Cérbero **não envenena** (não há toxina biológica).

### Habilidades
- **[OFICIAL — 30/10/2026]** Mínimo **1 passiva + 3 ativas**; nomes, efeitos e quantidades aprovados criatura por criatura. Ataques básicos não ocupam slots.
- **[OFICIAL — ficha-base]** Quatro habilidades com nomes e papéis aprovados (o §0 diz para **não substituir os nomes oficiais por propostas antigas**). Métricas **[PENDENTE]**:
  1. **Mordidas Tríplices** — sequência de mordidas das três cabeças; foco num adversário, com reação possível contra outros próximos. **Não** equivale a três habilidades independentes.
  2. **Rugido Infernal** — intimidação e pressão ofensiva no entorno. Efeitos exatos variam com a afinidade e são propostas.
  3. **Investida Sombria** — avanço agressivo que aproxima o Cérbero do alvo para continuar a caçada. **Não** é teletransporte inevitável.
  4. **Fúria das Três Cabeças** — estado de ofensiva coordenada com **elevado gasto de energia**; não ignora recargas nem multiplica dano de graça.
- **[PENDENTE]** Como as 4 se encaixam no formato de 30/10: quais são ativas, e qual é a **passiva** (nenhuma passiva foi nomeada). Não inventar passiva.
- **[PROPOSTA]** Reações laterais das cabeças com **alcance curto** e dano subordinado ao combo, sem ataques automáticos ilimitados; ataques com **telégrafos e janelas de esquiva**.
- **[PROPOSTA — histórico, superada]** Transformações por elemento (Sombra/Fogo/Veneno) de cada habilidade e as seis fusões direcionais (Sombra+Fogo etc.). Contrariam a regra de elemento único. Não implementar. Podem servir de inspiração visual só depois que o elemento único for escolhido e o usuário aprovar.

### Pendências oficiais da ficha (§8)
- [PENDENTE] Regras de escolha do alvo principal; direção de cada cabeça; custos por combo; animações finais; tamanho dos filhotes; duração de debuffs; valores de ataque, distâncias e IA dos alvos.
- Prioridades declaradas: **acessibilidade visual dos ataques** e **desempenho com várias criaturas em cena**.

## 3. Atributos e combate (todos [PROPOSTA] / ilustrativos)
- **[OFICIAL — 24.1]** 6 atributos: Vida, Defesa, Força, Velocidade, Energia, Poder Elemental. Comparação entre Adultos nível 100.
- **[PROPOSTA — 15.1/24.2, NÃO APROVADA]** Números do Cérbero Sombrio:
  - escala 1–5: Vida 4, Defesa 3, **Força 5**, Velocidade 4, **Energia 2**, Poder Elemental 4;
  - absolutos: 4.600 HP, Defesa 130, Força 205, Energia 105, Poder Elemental 170;
  - velocidade: terra 39 studs/s (manobra 4), água 13 studs/s (manobra 2), sem voo.
- **[SIMULAÇÃO ILUSTRATIVA, NÃO OFICIAL]** §19.2: Cérbero Sombrio × Lobo Ancestral (DPS 110, exposição 31%, cura 5 HP/s, ~103 s).
- **[PENDENTE — §18.2]** Proteger o treinador sem invulnerabilidade: validar a **perseguição do Cérbero**; resistência a controle repetido e interrupção por aliados são obrigatórias.

## 4. Desempenho
- **[PENDENTE — §12]** Produção e performance: 18 jogadores + até 36 companheiros + fauna e boss exigem orçamento de animação/IA, colisões simplificadas, LOD e testes de carga, **"sobretudo com 3 cabeças"**.
- **[PROPOSTA]** Olhar/mira de cada cabeça procedural no cliente (sem clipe), como em `DOCS/CRIATURAS-RIG-ANIMACOES-PLANO.md`; LOD que congele as cabeças laterais à distância.

## 5. Mundo e habitat (segundo os registros do mapa)
- `DOCS/estado/mundo-corrompidas-auditoria.md` (M8, 26/10): marcadores **sem IA** — 3 territórios (planície, garganta, borda da floresta), 2 covis elegíveis (**Covil do Cérbero Leste e Oeste**, nas paredes do cânion) + refúgios (Salão das Raízes; Grande Câmara). Definições das cavernas em `Dados_Montagem/TerrasCavernasDef`.
- Não verificado se os covis comportam um adulto de 14–16 de ombro + cavaleiro. Conferir no Studio antes de usar.
- A IA do Cérbero não existe. Não há regras de ninho específicas dele (só as globais).

## 6. O que já existe no projeto
Nada em `src/`.

**Roblox Studio (registro de 26/10, não reverificado agora):**
- `Laboratorio_Criaturas.Cerbero_Sombrio_PROVISORIO` — clone do Lobo Ancestral aprovado: tronco ×1,4, patas mais grossas, 2 pescoços/cabeças laterais em Motor6D próprios (±35°), 14,0 de ombro.
- 13 animações testadas em Play (MordidasTriplices com as cabeças em sequência centro → esquerda → direita; RugidoInfernal; Observar com as laterais olhando para fora). **Investida Sombria e Fúria das Três Cabeças sem animação.**
- 3 padrões tingidos. Play/PC: patas sem afundar, FPS 49,5 com × 49,7 sem (sem custo mensurável).
- **Aparência aguardando aprovação.** Bug de escala dupla do `PipelineQuadrupede` (deitava 13 studs abaixo) foi corrigido em 26/10.

**Blender (`BLENDER/Criaturas/`):**
- **Rascunho C1 reprovado** (`scripts/cerbero_sombrio_PROVISORIO.py`, `_Provisorios/`): focinho de foca, membros tubulares, dobra no peito. **Não importar.**
- **Blockout** (`Blockouts/Cerbero_Sombrio/Cerbero_Sombrio_blockout.blend`): base canina + 3 cabeças, ombro 14, 27,5 × 17,9; cabeças na mesma altura (falha).
- **V2 (27/10)** `Cerbero_Sombrio_refinado.blend` / `_final.blend` / `_Export/Cerbero_Sombrio.glb` (2,0 MB): raiz única e maciça dos três pescoços, cabeças escalonadas (central mais alta; esquerda baixa; direita baixa e em ataque), crânios largos com rugas. 40 ossos, 28 animações. Ainda "cabeças parecidas com as do lobo" (LEIA-ME-FINAL).
- **V5 (27/10, a mais recente)** `Cerbero_Sombrio_refinado_v5.blend` / `_final_v5.blend` / `_Export/Cerbero_Sombrio_v5.glb` (4,1 MB): pelo curto + cartões de pelo, 29.876 tris (maior malha 14.000), 40 ossos.
  - Auditoria (`Blockouts/AUDITORIA-ANIMACOES-V2.csv`): **7 aprovadas / 17 pequenos ajustes / 4 refazer** (recontado no CSV em 17/11; a 1ª versão desta ficha dizia 6/18 por engano).
    - Refazer: **DeitarDescanso, Descanso, LevantarDescanso, InvestidaSombria**.
    - Aprovadas: Repouso, ReacaoGolpe, AtaqueBasico, MontadoRepouso, Alerta, MordidasTriplices, RugidoInfernal.
  - Build: `Blockouts/build/build_Cerbero_Sombrio.py` (+ `lobo_base.py`, `esqueletos.py`, `revest.py`, `pipeline_final.py`).
  - Faltando (RELATORIO-PRODUCAO-V5): cavidade da boca/dentes/língua para o rugido; **fissuras vermelhas** (material/VFX, não geometria); LOD e colisores.
- **Nada do V2/V5 foi importado nem testado no Roblox.**

## 7. Pendências para decidir com o usuário
1. **Elemento único** (Sombra, Fogo ou Veneno?).
2. **Kit no formato 30/10**: as 4 oficiais viram ativas? Qual é a passiva?
3. Qual base seguir: o provisório do Studio (clone do lobo) ou o V5 do Blender (rig de 40 ossos, ainda com aparência "de lobo")? Ou refazer a cabeça/rosto pelo painel 04.
4. Regra de alvo prioritário e alcance das reações laterais das cabeças (ficha diz [PENDENTE]).
5. Cores exatas dos 3 padrões.

## 9. Pedido Meshy (17/11) — M0
- Pedido: `DOCS/pedidos/2026-11-17-cerbero-sombrio-meshy.md`. Referência proposta salva em `DOCS/pedidos/2026-11-17-cerbero-sombrio-referencia.png` (1536×1024, convertida do WebP enviado pelo usuário). Pedido seguinte (rig/animações): `DOCS/pedidos/2026-11-17-cerbero-sombrio-animacoes.md`, só depois do aceite da malha.
- **V5 conferida no Blender (segundo plano, Workbench):** 29.796 tris, 8 malhas, 4 materiais (Pelo, Pelagem, Garra, Olho), rig de 40 ossos com 3 cadeias Pescoço1-2/Cabeça/Mandíbula (C/E/D), 28 ações. A bbox vai até 21,2 de altura (cabeça central). Visualmente a V5 está longe da referência: massa arredondada, cabeças fundidas no volume da juba, pelo em cartões irregulares. **Não serve de base para a malha nova**; o esqueleto de 40 ossos serve de referência de nomes e cadeias.
- **Referência para Image to 3D — pontos bons:** pose neutra em pé, 4 apoios visíveis, bocas fechadas, cabeça central mais alta e laterais voltadas para fora, placas só nos ombros e no dorso, fissuras pintadas (ficam na textura), fundo liso, sem acessórios.
- **Riscos:** vista 3/4 única (o lado e as patas de trás ficam ocultos e o Meshy vai inventar); os três pescoços somem numa juba única, sem vão entre as cabeças — a separação das cadeias vai depender dos pesos, não da geometria; focinho curto (mais "mastim" do que lobo); a juba alta atrás das cabeças invade a área prevista para a sela.
- Comparação com o painel 04: o painel é de ataque (bocas abertas, brilho forte); a referência nova é a versão neutra, adequada para rig. Mantém três cabeças escalonadas, olhos vermelhos, placas corrompidas e fissuras.
- **m1 gerado em 17/11**, com o "aprovo" do usuário e 36 créditos (saldo antes: 376). Detalhes em `BLENDER/Criaturas/Cerbero_Sombrio_Ref/LEIA-ME.md`.
  - Resultado: 1,38 M tris, 1 material com textura 4K e frente em −Y.
  - Fiel à referência nas cabeças, nas placas, nas bocas fechadas e nos 4 apoios.
  - Riscos: pescoços fundidos na juba, placas do dorso na área da sela, boca sem interior e ponta da cauda em cone.
  - m1 aceito pelo usuário em 17/11 ("Aceito, seguir LOW").
  - **low_v2** (18 mil tris) aprovada.
  - **low_v3d** (17/11) aguarda revisão: 21.052 tris (Cabeças 11,5k + Corpo 6,5k + Bocas 3,1k), três bocas abríveis com dentes, gengiva e língua, e cauda arredondada.
  - As placas do dorso foram mantidas. **Decisão do usuário (17/11): a sela vai por cima da armadura do dorso.**
  - **Rig (17/11):** `BLENDER/Criaturas/Cerbero_Sombrio_Ref/rig/`.
    - 38 ossos; cada cabeça com Pescoco1/2, Cabeca e Mandibula próprios.
    - Escala proposta: ×12,7, ~14 studs de ombro.
    - Poses de teste medidas.
    - GLB `VALIDO` na reimportação.
    - r2: frente do lábio da C corrigida.
  - **Piloto de animações (17/11):** Repouso, Andar, Corrida e Mordida.
    - QA: IK ≤ 0,001, sem escorregar, patas sem atravessar o chão.
    - JSON conferidos por reimportação; vídeos em `rig/revisao_piloto/`.
    - **ACEITO pelo usuário em 17/11.** Studio não testado.
  - **Lote 2A (17/11):** Trote, Partida, Freada, VirarE/D e Salto em `rig/clipes_L2A/`.
    - QA: IK ≤ 0,001 e escorregão ≤ 0,03 stud/s.
    - Encaixes Partida→Corrida→Freada→Repouso conferidos.
    - Loop das cabeças na Corrida corrigido.
    - **ACEITO em 17/11.**
  - **Lote 2B (17/11):** Alerta, Observar, ReacaoGolpe, Deitar, Descanso e Levantar em `rig/clipes_L2B/`, que é a base com os 16 clipes.
    - Deitado esternal calibrado pela malha.
    - Encaixes conferidos.
    - **ACEITO pelo usuário** (deitado em "esfinge" mantido).
  - **Lote 3 (18/11):** `rig/clipes_L3/` com 26 clipes. **ACEITO pelo usuário**; é a base atual.
    - Ataques básicos em CAMADA para atacar em movimento (pedido do usuário): Mordida C/E/D e Garra E/D.
    - Poderes da v6.2: Chamas Tríplices (3 disparos marcados), Fúria (Rugido, loop e saída) e Investida Sombria (encaixa na Corrida).
    - Elemento único e kit oficial seguem pendentes.
  - **Aura permanente de FOGO A3 APROVADA (18/11).**
    - Está em `aura/CR_Cerbero_Fogo_A3.blend`.
    - Fogo na pelagem da juba à cauda, mais 49 chamas viradas para a câmera; segue a referência do usuário, que substitui as linhas discretas da v6.2 §5.9h.
    - Estimativa de partículas: PC ~235 (acima da meta de ~150) e celular ~70. Ainda a medir no Roblox.

## 8. Próximos passos sugeridos (aguardando aprovação)
1. Revisão visual do V5 (render em vistas) contra o painel 04: cabeças de predador distintas do lobo, placas corrompidas, boca aberta com dentes.
2. Refazer os 4 clipes reprovados e ajustar os 18 "pequenos ajustes"; criar Investida Sombria e Fúria das Três Cabeças no padrão de movimento das criaturas.
3. Importar no Studio (com o Studio livre e backup confirmado), validar escala 12–16, pelo, rig e FPS.
4. Só depois das decisões de elemento/kit: VFX das fissuras, sons (rugido de 3 vozes) e IA de caçada com foco prioritário + reações laterais curtas, autoridade no servidor.

### Decisão do usuário (18/11): Bola Infernal substitui as Chamas Tríplices
- **Nova ideia:** as três cabeças formam juntas uma bola de fogo gigante que segue o alvo, "brilhante e real". Ela substitui o poder de projéteis (Chamas Tríplices).
- **Nome "Bola Infernal":** PROVISÓRIO.
- **Números:** dano, recarga, velocidade, curva, alcance e raio de acerto continuam [A TESTAR].
- **Prévia de Blender:** clipe `BolaInfernal` em `BLENDER/Criaturas/Cerbero_Sombrio_Ref/rig/clipes_L3r5`; efeitos em `aura/fx_bola_infernal/`.
- **Studio:** pendente; a perseguição real do alvo será validada lá.
- **18/11, r2 (pedido do usuário: maior, mais brilhante, três cabeças rugindo formam uma bola gigante):** clipe `BolaInfernalR2` (rig/clipes_L3r6) + `aura/fx_bola_infernal_r2.py`. Aguarda revisão.
- **19/11, r3 (pedido: maior, redonda e brilhante com aspecto de fogo):** esfera de raio 10 sem cauda, `aura/fx_bola_infernal_r3.py`. Aguarda revisão.
- **19/11:** r3 ACEITA pelo usuário, "porém mais rápido" → r3b (voo 30 studs/s, curva 130°/s), `aura/fx_bola_infernal_r3b.py`.
- **19/11:** velocidade da r3b APROVADA pelo usuário (30 studs/s, curva 130°/s, ainda a testar no Roblox). Visual oficial da Bola Infernal = r3/r3b.

### [PROPOSTA] 19/11 — nome e números da bola de fogo (aguarda decisão do usuário; NÃO oficial)
Base de comparação: Chamas Tríplices v6.2 (3 × 0,6× = 1,8× total, queimadura leve 3 s, recarga 8 s, energia 22), Mergulho Abissal (explosão 1,7×, recarga 26 s), Carga de Chifres (1,9×, recarga 10 s).
- **Nome:** recomendado **Sol Infernal**. Alternativas: Esfera das Três Chamas, Astro Infernal. Evitar "Coração Infernal" (já é do Dragão das Montanhas).
- **Carga:** 3,35 s até o disparo (clipe aprovado), visível a todos (telegrafada).
  - Pode andar a 60% da velocidade, sem correr nem saltar (versão em camada).
  - Atordoado/derrubado durante a carga → a bola se desfaz sem dano e a recarga fica pela metade.
- **Dano:** 1,8× no alvo atingido + explosão raio 12 studs com 1,0× nos demais (sem acumular no alvo principal) + queimadura leve 3 s.
- **Voo:** 30 studs/s, curva 130°/s (aprovados no Blender), alcance 50 studs (vida ~1,7 s), raio de acerto 8 studs (visual 10).
- **Mira:** alvo travado → mouse → câmera; sem alvo segue reto. Alvo morre/some → segue reto e explode no fim do alcance.
- **Obstáculos:** NÃO atravessa: explode ao tocar terreno ou parede sólida (contra-jogo: se esconder atrás de cobertura).
- **Uma bola só:** não divide alvos entre as cabeças (diferente das Chamas).
- **Recarga 14 s, energia 35** (era 8 s / 22: um golpe maior, mais lento e mais fácil de prever).
- Tudo validado no servidor (dano, acerto, recarga e energia); números [A TESTAR] no Studio, inclusive PvP.
- **19/11 — DECISÃO DO USUÁRIO: o poder se chama "Sol Infernal"** (substitui o nome provisório "Bola Infernal"). Os números acima continuam [PROPOSTA] até aprovação explícita.
- **19/11 — NÚMEROS APROVADOS pelo usuário** para o **Sol Infernal**:
  - **Carga e disparo:** carga de 3,35 s, andando a 60% da velocidade, sem correr nem saltar. Se for interrompida, a bola se desfaz e a recarga cai pela metade.
  - **Dano:** 1,8× no alvo, mais explosão de raio 12 studs com 1,0× nos demais, e queimadura leve por 3 s.
  - **Voo:** 30 studs/s, curva de 130°/s, alcance de 50 studs e raio de acerto de 8 studs.
  - **Mira:** alvo travado, depois mouse, depois câmera. Não atravessa obstáculos. É uma bola só.
  - **Custo:** recarga de 14 s e 35 de energia.
  - **Validação:** autoridade no servidor; valores sujeitos a ajuste de balanceamento no teste do Studio, inclusive PvP.

### [PROPOSTA] 19/11 — Investida Sombria por tamanho do alvo (aguarda decisão do usuário; NÃO oficial)
- **Métrica de tamanho (a confirmar):** cernelha (topo do dorso no meio do tronco) e comprimento. Cérbero: cernelha 13,72 e comprimento 24,15 studs.
- **Até metade do porte:** passa POR CIMA (clipe InvestidaSobre) e causa 1,0× na passagem (v6.2, sem mudança).
- **Maior que o Cérbero:** a Investida TERMINA no contato (clipe InvestidaImpacto).
  - Impacto 0,6× + mordidas C 0,7× · E 0,7× · D 0,7× = **2,7× no total** (com mordida básica 17: ~46).
  - Comparação: Carga de Chifres 1,9×, Sol Infernal 1,8× + explosão.
  - Justificativa: só contra alvo maior, exige acertar a corrida e deixa o Cérbero parado e exposto ~1,4 s.
  - Continua UMA ação: recarga 12 s e energia 25 inalteradas. Contatos validados no servidor; um acerto por boca.
- **Entre metade e o tamanho do Cérbero (inclusive iguais):** A DEFINIR pelo usuário.
- **20/11 — APROVADO pelo usuário:** a Investida r5 (rastro rente ao chão, InvestidaSobre e InvestidaImpacto em `rig/clipes_L3r7`) e o dano proposto vs alvo maior: impacto 0,6× + mordidas C/E/D 0,7× cada = **2,7×**, numa única ação (recarga 12 s, energia 25). Passagem por cima segue 1,0×. Faixa entre metade e o tamanho do Cérbero e a métrica de tamanho continuam A DEFINIR. Valores a validar no Roblox.
- **20/11 — Vigília das Três Cabeças:** prévia no Blender (`aura/fx_vigilia.py`). Pupilas das 3 cabeças brilham 1 s ao detectar uma criatura invisível a até 15 studs; contorno laranja só para o dono (Highlight local no Roblox [PROPOSTA]). **APROVADA pelo usuário em 20/11** (cor laranja-fogo mantida); detecção real a testar no Roblox.
- **20/11 — Fúria roxa APROVADA pelo usuário** (com as brasas da marca de explosão corrigidas para roxo):
  - Durante os 8 s de Fúria, o Sol Infernal e a Investida (rastro e impacto) saem em fogo roxo, com núcleo branco-lilás e bordas roxo-escuro.
  - Só a cor muda; os números continuam iguais.
  - A cor é decidida no lançamento [PROPOSTA].
  - Prévia em `aura/fx_furia_roxo.py` (sem alterar os aprovados). Ainda não testado no Roblox.
- **20/11 — Studio, 1ª ida (modelo + animações):**
  - Place local `Cerbero-testes.rbxl` (backup antes).
  - GLB importado: 38 ossos, 13 × 20,6 × 24,1 studs. Convenção `giro180y` medida (≤ 0,002 stud).
  - 34 clipes montados e tocados em Play, com duração e pose iguais às do Blender. Vídeos em `BLENDER/Criaturas/Cerbero_Sombrio_Ref/studio/video_2011/`. Aguarda revisão.
  - Aura, VFX, poderes, IA e celular ainda não foram feitos no Roblox.
- **20/11 — Studio, aura A3:**
  - 49 chamas (ParticleEmitters nos ossos, 4/s) + pele com línguas de fogo (r2: máscara de emissão + cor) + script do cliente (pulso de 1,8 s, celular com metade das chamas, LOD por distância).
  - Testada em Play de dia e à noite; vídeo em `studio/video_2011/`. Aguarda revisão.
  - A r1 da pele (região inteira acesa) foi reprovada no próprio teste.
  - Celular e FPS com várias criaturas: não medidos.
- **20/11 — aura r3 no Studio** (pedido: menos "pintura", mais fogo, "porém não tanto"):
  - pele com a cor original e brilho de brasa discreto;
  - chamas maiores e acima das placas;
  - 8 emissores de brasas;
  - ~195 partículas no PC.
  - Aguarda revisão.
- **20/11 — aura r4 no Studio** (pedido: brilho mais intenso): chamas e brasas mais brilhantes, sem estourar em branco; pele 2,4. Aguarda revisão.
- **20/11 — aura r5 no Studio** (pedido: corpo não alaranjado, só o fogo): pele natural sem brilho; só as 49 chamas + 8 brasas. Aguarda revisão.
- **20/11 — aura r6 no Studio** (pedido: mais fogo): 61 chamas (6/s, 30% maiores) + 8 brasas; pele natural; ~330 partículas no PC (acima da meta, por pedido); FPS 59,8 no Studio com uma criatura. Aguarda revisão.
- **20/11 — Aura A4 (Blender)**, pedido de fogo mais realista e impactante:
  - 120 pontos de fogo pelo corpo (240 línguas com ciclo próprio: nascem, crescem, dividem e somem);
  - inclinação com atraso na corrida;
  - luz local; pele sem pintura (decisão r5);
  - Fúria violeta.
  - Evidências em `BLENDER/Criaturas/Cerbero_Sombrio_Ref/aura/A4/`. Aguarda revisão; nada no Roblox.
- **20/11 — A4 r4 (dorso sem fileira de espinhos: menos chamas na crista, altura/inclinação variadas) APROVADA pelo usuário.** Vídeos refeitos em modo ultraleve (r3 guardada em `aura/A4/r3_antes_dorso/`). Ainda só Blender; Studio continua com a aura r6.
- **23/11 — A4 no Studio (Cerbero-testes):** 90 chamas + 8 brasas, inclinação pela velocidade, Fúria violeta pelo atributo `Furia`, sem luzes; testado em Play (≈290 partículas). r3 (chamas presas ao corpo) APROVADA 24/11. Medição 24/11: ~0,23 ms de CPU de render por Cérbero (metade: ~0,13 ms); celular real não testado.
- **26/11 — Sol Infernal no Studio (protótipo r3, Cerbero-testes; bola acima das cabeças, explosão com chão em chamas, fumaça e marca):** números de 19/11 + queimadura 0,1×/s [PROPOSTA]; ensaios em Play: 30,6 no alvo, 17,0 na explosão, 3 × 1,7 de queimadura, parede bloqueia a bola e a explosão, Fúria roxa. **r3 APROVADO pelo usuário 26/11.** Fontes em `BLENDER/Criaturas/Cerbero_Sombrio_Ref/studio/sol/`.
- **26/11 — DECISÕES DO USUÁRIO (Investida Sombria):** alvo de porte MÉDIO (entre metade e o tamanho do Cérbero, inclusive iguais) = **para e morde (2,7×)**, igual ao alvo maior. **Métrica de porte = altura do corpo** (caixa do modelo, sem efeitos) comparada à cernelha do Cérbero (13,72): até 50% = pequeno (passa por cima, 1,0×); acima de 50% = para no contato (impacto 0,6× + mordidas C/E/D 0,7×).
- **26/11 — Investida no Studio (protótipo r1, Cerbero-testes):** pequeno passa por cima (17,0), médio e grande param e mordem (45,9), parede para sem dano, rastro −15% e Fúria roxa testados em Play. **r1 APROVADO pelo usuário 26/11.** Fontes em `BLENDER/Criaturas/Cerbero_Sombrio_Ref/studio/investida/`.
- **26/11 — DECISÕES DO USUÁRIO (Vigília + Fúria no Studio):** Fúria com tudo que dá para testar (tecla F, FuriaRugidoR4, Rugido −15% velocidade/−15% dano a 25 studs por 4 s nos bonecos, +20% de dano no Sol Infernal e na Investida por 8 s, roxo com fade no último 1,5 s; velocidade de ataque e cabeças independentes ficam para a mordida básica); visual com 3 faixas de vento no tronco + estouro de fogo em cada boca no rugido; Vigília testada com boneco invisível entrando/saindo de 15 studs; pupilas = pontos de brilho nos 6 olhos medidos no Blender.
- **26/11 — Vigília + Fúria no Studio (protótipo r1, Cerbero-testes):** Vigília detecta invisível a ≤15 studs (pupilas 1 s, contorno só para o dono); Fúria na tecla F com 3 rugidos de fogo, Rugido −15% a 25 studs, +20% de dano (Sol 36,7) por 8 s e vento roxo. **r1 APROVADO pelo usuário 26/11.** Fontes em `BLENDER/Criaturas/Cerbero_Sombrio_Ref/studio/vigilia/`.
- **26/11 — DECISÕES DO USUÁRIO (mordida básica + poder ativo):** cada clique morde com a cabeça (C, E ou D) mais perto do alvo, clipe em camada (anda mordendo); na Fúria as 3 cabeças mordem por conta própria, cada uma no alvo mais perto dela, 15% mais rápidas; intervalo 0,8 s [PROPOSTA] (Fúria ~0,7 s); só mordidas (garras guardadas); um poder por vez, e a mordida fica bloqueada só na carga do Sol, no impacto/salto da Investida e no rugido da Fúria.
- **27/11 — Mordida básica + poder ativo no Studio (protótipo r1):** cabeça mais perto morde (17), Fúria com 3 cabeças sozinhas (20,4, ~0,7 s), poder ativo recusa sobreposição e bloqueia a mordida nos momentos combinados; ensaio em Play OK. **r1 APROVADO pelo usuário 27/11.** Fontes em `BLENDER/Criaturas/Cerbero_Sombrio_Ref/studio/mordida/`.

- **27/11 — Montaria no Blender (M0–M3):** Cérbero deita para subir e descer; sela de couro e ferro com costura vermelha, por cima da armadura; cavaleiro sentado com as mãos na alça; GLB da sela com 5.368 tris. **APROVADA pelo usuário 27/11** (commit e08dfce). Fontes em `BLENDER/Criaturas/Cerbero_Sombrio_Ref/montaria/`.
- **27/11 — Montaria no Studio r2 (Cerbero-testes): APROVADA pelo usuário 27/11.**
  - **Controles:** G monta e desce, só o dono; W trota, Shift corre, Espaço salta; poderes funcionam montado.
  - **Colisão:** volume do corpo contra paredes e bonecos (desliza, para no canto, não passa por vão estreito).
  - **Descida e recuperação:** descida segura pelo outro lado quando um lado está bloqueado; Cérbero removido solta o cavaleiro em pé.
  - **Evidência:** `studio/video_2011/Cerbero_Studio_montaria_r2_etapas.mp4`, com entrada injetada pela ferramenta do Studio; as partes 4–8 foram gravadas no emulador iPhone XR.
  - **Limitações que continuam:**
    - no PC, sem prova de câmera girando/zoom, mordida montada por clique e perda de foco (fechamento de PC em andamento);
    - celular físico e 2 sessões PENDENTES;
    - clipes por id temporário + repetição no cliente são solução de teste (o jogo final precisa publicar os clipes).
  - Fontes em `BLENDER/Criaturas/Cerbero_Sombrio_Ref/studio/montaria/`.
- **27/11 — Fechamento de PC da montaria r2** (entrada INJETADA a pedido do usuário; vídeo `studio/video_2011/Cerbero_Studio_montaria_r2_PC.mp4`):
  - **OK:** montar, mover, correr, saltar; zoom; câmera para antes da parede; descer devolve o controle.
  - **FALHAS:**
    - a mordida não alcança alvos do tamanho de gente (contato na boca em repouso, a 13–16 studs);
    - a rampa baixa de peça bloqueia a marcha montada (colisão por caixa envolvente).
  - Correções em proposta, aguardando aprovação.
  - Perda de foco e teclado físico NÃO testados.
- **27/11 — r2e da montaria:** a colisão montada passou a usar a forma real das peças (`GetPartsInPart`). A rampa baixa passa; parede, vão estreito e boneco continuam bloqueando (ensaio em Play, entrada injetada; vídeo `Cerbero_Studio_montaria_r2e_rampa.mp4`).
  - **Mordida:** os clipes MordidaC/E/D mordem a 12,8–15 studs de altura, e alvos do tamanho de gente ficam fora de alcance também no visual. Precisa de decisão do usuário (clipe de mordida baixa ou contato estendido).
- **27/11 — DECISÕES DO USUÁRIO (mordida baixa):**
  - clipes novos **MordidaBaixaC/E/D**, só com pescoço e cabeça em CAMADA, para morder andando, trotando ou correndo; a boca desce até ~5 studs;
  - escolha **automática pela altura do alvo**, com o mesmo clique esquerdo;
  - **as três cabeças**; a mais perto morde, e na Fúria cada uma usa a baixa quando o alvo for baixo.
- **27/11 — DECISÃO DO USUÁRIO (mordida baixa, depois das poses de teste):**
  - só pescoço e cabeça leva o queixo a ~6–7 studs, com a cabeça enrolada no peito;
  - escolhido **"os dois juntos"**: andando, a camada só de pescoço morde até onde dá (cabeça e ombros do alvo); parado ou bem devagar, entra um **bote baixo de corpo inteiro** (patas da frente dobram, boca a ~4–5 studs).
- **27/11 — Poses de contato do bote baixo r3 ACEITAS** (C 4,13 / E 4,46 / D 4,60 studs; mandíbula abre e fecha sem interseção; 4 apoios estáveis). Próximo: clipes.
- **28/11 — Mordida baixa em camada (MordidaBaixaC/E/D, Blender):**
  - só pescoço sobre o Andar; a boca alcança 8,0–8,6 studs (alvos médios de ~9); o avatar de 5,2 fica fora → BoteBaixo parado;
  - passada intacta, 0 interseções, reimportação OK;
  - aguarda avaliação; seleção por altura e limiar de velocidade (≤ 2 studs/s) em [PROPOSTA].
  - BoteBaixo: estalo das canelas traseiras no quadro 14; correção mínima proposta, não aplicada.
- **28/11 — DECISÕES DO USUÁRIO (integração das mordidas por altura no Studio):**
  - BoteBaixo só até **2 studs/s**;
  - acima disso, com alvo baixo fora do alcance da camada, o servidor **freia (~0,4 s) e dá o bote**;
  - contato = **esfera de 1,5 na boca do clipe** no quadro do contato (sem a esfera de 3,5 à frente da boca em repouso);
  - teste com 2 sessões fica para um lote próprio.
- **28/11 — Mordida por altura no Studio (Cerbero-testes, r2d; aguarda avaliação):**
  - **clipes:** os 6 novos importados;
  - **regras:** escolha Alta / Camada / Bote pela altura real do alvo; freio até 2 studs/s antes do bote; contato = esfera de 1,5 na boca do clipe no evento; parede bloqueia;
  - **testes em Play** (entrada por script, sem entrada física): 16 de 16 na matriz de alturas, montado trotando (camada) e correndo (freio + bote), rampa e casos de falha;
  - **ainda não feito:** entrada física, celular físico, 2 sessões, publicar os clipes;
  - vídeo `studio/video_2011/Cerbero_Studio_mordida_altura.mp4`.
- **28/11 — Mordida por altura r2d APROVADA pelo usuário.**
  - Pendências: entrada física, celular físico, 2 sessões, Fúria gravada, clipes publicados (hoje id temporário + repetição no cliente, só teste).
  - Próximo lote: servidor local com 2 jogadores.
- **28/11 — DECISÕES DO USUÁRIO (depois do teste com 2 jogadores):**
  - publicar só os clipes que o piloto usa (Open Cloud, como no Lobo Ancestral);
  - a mordida só aceita pedidos do dono ou do cavaleiro (mesma regra da montaria).
- **10/12 — PEDIDO DO USUÁRIO (repassado pelo chat "Floresta — Lobo Ancestral"; não dito neste chat):** som de passo diferente a cada tipo de solo, em todas as criaturas. Guia e modelo: `DOCS/PASSOS-POR-SOLO.md`.
  - Estado: NÃO iniciado; entra na lista do próximo lote do Cérbero (regras 16–17 do `CLAUDE.md`).
  - No Cérbero: medir `pataSobe`/`pataBate`/`pataAr` próprios; tom mais grave e um pouco mais alto que o do lobo, sem exagero.
