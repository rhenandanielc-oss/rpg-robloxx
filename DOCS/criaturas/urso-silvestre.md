# Urso Silvestre — ficha-resumo do subchat (03/11/2026)

> **28/12/2026 — no jogo (rpg_roblox), sem salvar; aguarda a aprovação do usuário.** Ordem dele de 27/12: "crie os animais que ainda faltam". Esta nota vale sobre os trechos antigos que dizem "não existe no Studio".
> - Pronto: selvagem com território, ninho e roubo do ovo; ovo no Refúgio, idades, montaria no Adulto, poderes, defesa do dono, cores e pele lendária. Hoje com o corpo antigo aprovado. O Golpe Colossal acerta quando as patas chegam ao chão (1,93 s do movimento).
> - Código: `DOCS/bichos/src/servidor/Bichos_Mundo/Especies/Urso`. Modelo final: `BLENDER/Criaturas/Envio_2712/Urso` (espera a pasta ser liberada no Studio).
> - PROVISÓRIO: números; o ninho com ovo (em 10/11 a decisão era "sem ninho" na toca). Situação geral: `DOCS/criaturas/PROGRESSO-TODOS-OS-ANIMAIS.md`.

Subchat responsável: **Urso Silvestre** (grupo Floresta Ancestral). Mapa dos chats: `DOCS/ORGANIZACAO-CHATS.md`.
Fontes: RPG_01 e RPG_02 ATUALIZADOS (texto extraído nas notas da sessão principal). A **ATUALIZAÇÃO OFICIAL de 30/10/2026** prevalece sobre o histórico.
Esta ficha só resume. Em caso de dúvida, vale o documento oficial.

## 1. Identidade

| Item | Valor | Status |
|---|---|---|
| Espécie-base | Urso (1 das 13 espécies-base) | [OFICIAL] |
| Forma regional | Urso Silvestre (única forma do Urso) | [OFICIAL] |
| Bioma / habitat | Floresta Ancestral | [OFICIAL] |
| Categoria | Criatura **domesticável** (não é fauna de recursos) | [OFICIAL] |
| Papel | **Tanque protetor do treinador**: interceptação física de ameaças, baixa velocidade | [OFICIAL] |
| Porte adulto | **8–10 studs até os ombros** | [OFICIAL] |
| Montaria | Montável desde **Adulto**, com **sela reforçada** | [OFICIAL] |
| Ataques básicos | Golpes de patas, mordidas e combos pesados (não ocupam slots de habilidade) | [OFICIAL] |
| Estágios | Ovo, Bebê, Jovem, Pré-adulto, Adulto, Ancião (regra geral) | [OFICIAL] |
| Raridades | Comum, Incomum, Raro, Épico, Lendário; influência pequena (1–5%) e visual | [OFICIAL] |
| Padrões visuais (3) | **Castanho do Bosque**, **Negro da Floresta**, **Mel Dourado** (Etapa 23) | [OFICIAL] |

Os padrões são só cosméticos: não determinam elemento nem raridade.

## 2. Elemento

- **Regra vigente (30/10/2026):** cada criatura tem **um único elemento natural**. Não há segundo/terceiro elemento, alternância nem fusões elementais no sistema atual. [OFICIAL]
- O catálogo histórico lista para o Urso Silvestre os elementos permitidos **Terra, Luz, Natureza**. Pela atualização, essa lista não indica a escolha final.
- **[PENDENTE] Qual é o único elemento do Urso Silvestre.** A atualização só definiu os dos dragões (Fogo, Gelo, Sombra). Não presumir.

## 3. Habilidades

**Regra vigente (30/10/2026):** no mínimo **1 passiva + 3 ativas**, com nomes e efeitos aprovados criatura por criatura. A lista antiga de 4 habilidades vira referência, não obrigação. [OFICIAL]

Ficha histórica de combate (aprovada antes de 30/10, ainda não revista para o kit de elemento único):

| Habilidade | Função-base aprovada |
|---|---|
| Golpe Colossal | Ataque pesado das patas; dano em área e interrupção de aproximações |
| Rugido Protetor | Aumenta temporariamente a capacidade de proteger o treinador |
| Carga Selvagem | Avanço pesado de curto/médio alcance, com empurrão e quebra de formação |
| Fortaleza Viva | Proteção de área com movimento lento; o treinador pode ser interceptado pelo corpo do Urso |

- **[PENDENTE]** Kit final: quais ativas ficam (3 ou mais), **qual é a passiva** (nenhuma foi definida) e como cada uma fica com o elemento escolhido.
- **[PROPOSTA, histórico]** Transformações por elemento (ex.: Terra = tremor e pedras; Luz = impacto radiante; Natureza = raízes). Também as 6 fusões direcionais (Bastião Radiante, Muralha Enraizada, Santuário Vital etc.). As fusões estão **superadas** pela regra de elemento único.

### Comportamento e combate [OFICIAL]
- Protege o treinador **posicionando-se entre ele e o atacante**. A IA prioriza inimigos próximos que ameaçam o treinador, respeitando ordens manuais.
- Proteção **ativa** (interposição, bloqueio, controle, posição). **Não há transferência automática de dano** (Etapa 24.4).
- Interceptação automática de ameaças ao treinador é **exclusiva do Urso** (o Búfalo não a herda).
- Recuperação por habilidades é gradual e limitada.
- Fraquezas no PvP: lentidão e dificuldade contra alvos distantes ou rápidos.
- Criatura derrotada fica incapacitada; o PvP segue até a Vida do humano chegar a zero.
- **[PENDENTE]** Validar a interposição do Urso sem criar invulnerabilidade, com resistência a controle repetido.

### Atributos
- Seis atributos oficiais: Vida, Defesa, Força, Velocidade, Energia, Poder Elemental. [OFICIAL]
- **Números da Etapa 24.2 = [PROPOSTA, NÃO APROVADA]**, só para referência:
  - escala 1–5: Vida 5, Def 5, Força 4, Vel 1, Energia 3, P.Elem 3;
  - Adulto n100: 6.200 HP, Def 185, Força 165, Energia 120, P.Elem 135;
  - velocidade: terra 18 studs/s, água 14, sem voo; manobra terra 2, água 2.
- **[PENDENTE]** Cooldowns, energia, alcance, dano, animações finais e balanceamento.

## 4. Ninhos e ovos (regras gerais) [OFICIAL]
- Poucos ninhos; a quantidade varia com o número de jogadores. Reaparecem em 30–60 min, longe do anterior, em habitat coerente.
- Ninhos são achados por pistas naturais (rastros, sons, odores), sem marcador de coordenada.
- O primeiro jogador a concluir a coleta ganha o ovo. Guardiões adultos selvagens não podem ser capturados.
- **[PENDENTE de lore]** Justificativa narrativa/visual de mamíferos (Ursos inclusive) nascerem de ovos.
- **[PROPOSTA]** Faixas de quantidade de ninhos por número de jogadores.

## 4b. Modelo novo fiel à referência — 03/11/2026 (AGUARDANDO APROVAÇÃO VISUAL)
- Pedido: `DOCS/pedidos/2026-11-03-urso-silvestre-modelo-e-animacoes.md`.
- Referência do usuário: `REFERENCIAS/floresta-ancestral/urso-silvestre/urso-silvestre-referencia.png`.
- Pasta própria: `BLENDER/Criaturas/Urso_Silvestre_Ref/`. Lá estão os scripts reproduzíveis, o LEIA-ME com a tabela de triângulos e o LOD, e as revisões `review/r01..r08_low`.
- **Feito no Blender:**
  - corpo novo (metaballs → voxel), rosto, boca recortada que abre e fecha, dentes, língua, olhos âmbar e 5 garras por pata;
  - ~2.400 cartões de pelo com atlas próprio;
  - placas de casca, cipós, musgo, samambaias e folhas.
- **Malha de jogo:** `low/CR_Urso_Silvestre_LOW.glb`, 49,5k tris em 5 malhas ≤ 20k, 6 texturas 1024. LOD1 do pelo: total de 36,8k.
- **Export validado** por reimportação no Blender (`GLB_VALIDO`). Ombro com pelo: 8,91 studs.
- **Não feito:** rig final, animações, importação e teste no Roblox. Nenhum acesso ao Studio.
- Prancha para aprovação: `BLENDER/Criaturas/Urso_Silvestre_Ref/review/PRANCHA_APROVACAO_r08.png`.

## 4c. v2 — correção visual completa (03/11/2026, AGUARDANDO APROVAÇÃO VISUAL)
- A v1 (4b) foi **reprovada** pelo usuário (painel `BLENDER/Criaturas/Urso_Silvestre_Ref/review/v2_painel_reprovado/`). A v1 foi preservada.
- **Nova versão:** `BLENDER/Criaturas/Urso_Silvestre_Ref/v2/` (ver `LEIA-ME-v2.md`).
  - Gerada no **Meshy**, com autorização do usuário: Image to Image (pose neutra) + Multi-Image to 3D. **36 créditos.**
  - Finalizada no Blender: voxel, redução, boca recortada com gengivas/dentes/língua, bake de cor e normal.
- **Malha de jogo:** `v2/low/CR_Urso_Silvestre_v2_LOW.glb`, 36.524 tris em 4 malhas ≤ 20k, 3 materiais, sem transparência. Ombro 8,97 studs.
- **Boca e dentes ajustados** a pedido do usuário: recorte na malha densa, dentição maior, dentes escondidos com a boca fechada. Ver `v2/review/PRANCHAS_v2/07_boca_ajustada.png`.
- **Export validado** por reimportação no Blender.
- **Visual APROVADO** pelo usuário em 03/11/2026 ("Aprovado, seguir ao rig").
- **Rig feito** (`v2/rig/`): 31 ossos com nomes do jogo, pele deformável, testado em poses extremas no Blender (erguer-se, passada, cabeça baixa, torção, mandíbula).
  - GLB com rig `v2/rig/export/CR_Urso_Silvestre_v2_Rig.glb` validado por reimportação.
- **Clipes feitos** (`v2/rig/clipes/`, 18 JSON + ações no `CR_Urso_v2_Anim.blend`):
  - Repouso, Observar, Andar, Corrida, Arrancada, Frenagem, VirarE/D;
  - Sentar/LevantarSentado, Deitar/LevantarDeitado, Comer;
  - Rugir, Ameaca, GolpePata, Mordida, ReacaoImpacto.
  - QA no Blender: IK, escorregão, chão, loops. GIFs normal/lento em `v2/rig/clipes_render/gif/`.
  - Velocidades são PROPOSTA.
- **Revisão de apoio e deformação dos clipes** (03/11/2026, autorizada; clipes APROVADOS visualmente pelo usuário em 03/11/2026; Roblox ainda não testado). Ver `v2/LEIA-ME-v2.md`, seção "Revisão".
  - Deriva da pata apoiada no mundo ≤ 0,045 em todos os clipes (antes até 4,5 no Virar).
  - Garras ≤ 0,002 e solas ≤ 0,016 abaixo do chão.
  - Pesos ajustados (sola, boca, orelhas); GLB reexportado e validado.
  - Pendentes:
    - transições por mistura afundam até 0,19;
    - franja da barriga no Deitar 0,10;
    - arestas da boca.
  - Velocidades da simulação são parâmetros técnicos, não regras.
  - Cópia anterior em `v2/rig/antes_revisao/`.
- **Não feito:** Studio (importação e montagem das KeyframeSequences), teste em PC ou celular.
- **Piloto no Studio (04/11/2026, APROVADO pelo usuário; só PC, celular não testado):** o GLB v2 foi importado em `rpg_roblox`, em `Workspace.Teste_Urso_v2`, isolado.
  - 31 ossos, 4 malhas com skin, escala e texturas preservadas.
  - Repouso, Andar e Rugir tocados em Play no PC com id temporário (`RegisterAnimationClip`), sem publicar.
  - Poses iguais ao Blender (erro ≤ 0,0021 stud). Andar a 3,23 (parâmetro técnico): deriva 0,003–0,049.
  - Place salvo pelo usuário em 04/11. Ver `v2/LEIA-ME-v2.md`, seção "Piloto".
- **Lote 2 no Studio (04/11/2026, AGUARDANDO AVALIAÇÃO):** Corrida, Arrancada, Frenagem, VirarE e VirarD tocados em Play no PC com ids temporários, sem publicar.
  - Poses iguais ao Blender (erro ≤ 0,003).
  - Apoio firme ao vivo: deriva de 0,002–0,042.
  - Sequência Arrancada→Corrida→Frenagem contínua; deriva de 0,007–0,143 conforme o momento da troca.
  - Mudanças do laboratório **não salvas**. Ver `v2/LEIA-ME-v2.md`, seção "Lote 2".
- **Lote 3 no Studio (04/11/2026, AGUARDANDO AVALIAÇÃO):** os 10 clipes restantes foram tocados em Play/PC. O Comer→Repouso ficou pendente. Ver `v2/LEIA-ME-v2.md`, seção "Lote 3".
- **Situação dos 18 clipes** (Blender = QA da revisão aprovada; Studio = Play/PC em `rpg_roblox`; sem celular e sem publicação):

| Clipe | Blender | Studio isolado | Transições testadas no Studio | Resultado | Evidência | Pendência |
|---|---|---|---|---|---|---|
| Repouso | ok | ok (piloto, regressão) | base das 8 sequências | ok | piloto, lote 3 | — |
| Andar | ok | ok (3,23) | — | ok | piloto | transições Andar↔Virar (Blender) |
| Rugir | ok | ok | — | ok | piloto | faixas escuras da boca |
| Corrida | ok | ok | Arrancada→Corrida→Frenagem | ok | lote 2 | troca A→C (0,143) |
| Arrancada | ok | ok | idem | ok | lote 2 | troca A→C |
| Frenagem | ok | ok | idem | ok | lote 2 | — |
| VirarE / VirarD | ok | ok (±60°/s) | — | ok | lote 2 | transições com Andar |
| Observar | ok | ok | Repouso→Observar→Repouso | ok | lote 3 | — |
| Sentar / LevantarSentado | ok | ok | Repouso→Sentar→Levantar→Repouso | ok | lote 3 | r2 (garupa assentada) no Blender e no Studio em 04/11 (pranchas 17 e 18); place salvo pelo usuário (informado) |
| Deitar / LevantarDeitado | ok (franja −0,10) | ok | Repouso→Deitar→Levantar→Repouso | ok, com ressalva | lote 3 | franja da barriga |
| Comer | ok | ok | Repouso→Comer→Repouso | **falha na transição** | lote 3 | passo de entrada/saída |
| Ameaça | ok | ok | Repouso→Ameaça→Repouso | ok | lote 3 | — |
| GolpePata | ok | ok | Repouso→GolpePata→Repouso | ok | lote 3 | — |
| Mordida | ok | ok | Repouso→Mordida→Repouso | ok | lote 3 | faixas escuras da boca |
| ReaçãoImpacto | ok | ok | Repouso→Reação→Repouso | ok | lote 3 | — |

  - **Os 18 clipes NÃO estão finalizados.** Pendências: transição do Comer, franja do Deitar, boca, troca A→C, celular e publicação.
- Elemento continua [PENDENTE]. A vegetação é só aparência.

## 5. O que já existe no projeto (registros anteriores; o place `rpg_roblox` não tem urso provisório — conferido no M0 de 04/11)

### Blender (`BLENDER/Criaturas/Blockouts/`)
- `Urso_Silvestre/`: `_blockout.blend` (26/10), `_refinado.blend` (V2), `_final.blend`, `_refinado_v5.blend`, `_final_v5.blend` (27/10).
- `_Export/Urso_Silvestre.glb` (V2, 1,6 MB) e `_Export/Urso_Silvestre_v5.glb` (4,9 MB).
- Script `build/build_Urso_Silvestre.py`; referências `ref/Urso_Silvestre_matte.png` e `ref/Urso_Silvestre_silhueta_x4.png`. No git estão **só o script e as 2 referências**; `.blend` e `.glb` não estão versionados.
- Blockout: corcova 9,0 (dentro de 8–10), comprimento 14,9, IoU 0,802 contra a silhueta oficial (`LEIA-ME-BLOCKOUTS.md`).
- Refino V2 (`LEIA-ME-FINAL.md`):
  - plantígrado com 5 garras longas, focinho alongado, testa inclinada;
  - **25 ossos, 28 animações**: pacote base, montaria, territorial (GuardarNinho, Alerta, Ameaça, erguendo-se nas patas traseiras) e as 4 habilidades históricas como clipes.
- Auditoria V2 (`AUDITORIA-ANIMACOES-V2.csv`):
  - **Ameaca = Refazer**;
  - em "pequenos ajustes": Corrida, Arrancada, Frenagem, Comer, Deitar/Descanso/Levantar, Montar/Desmontar, MontadoCorrida, GuardarNinho, GolpeColossal, CargaSelvagem.
- V5 (`RELATORIO-PRODUCAO-V5.md`):
  - revestimento de pelo (subpelo + cartões) com **folhas e samambaias**;
  - 41.619 tris (maior malha 16.000), 25 ossos, animações 8 A / 15 PA / 5 R, validado por reimportação no Blender.
  - **Não testado no Roblox e não aprovado pelo criador.**
- Análise de refino (`DOCS/CRIATURAS-REFINAMENTO-ANALISE.md`): alvo de crânio ursídeo, corcova muscular, patas plantígradas largas com garras longas. Musgo e folhas como superfície.

### Roblox Studio (segundo `DOCS/estado/criaturas-gerais.md` e `DOCS/CRIATURAS-C1-MATRIZ.md`)
- **Urso provisório** da 3ª geração do gerador do Studio, **estilizado**, 9,14 de ombro, em `Laboratorio_Criaturas`.
  - Rig Motor6D (segmentos rígidos, sem pele deformável) com animações.
  - Aparência **pendente de aprovação**.
  - 2 gerações anteriores reprovadas, em `ServerStorage.Proto_Restore.Retirados_C1` (atributo `Motivo`).
- `ServerStorage.Biblioteca_Criaturas.Catalogo` registra a forma (medidas, elementos, montaria, 4 habilidades). **Escrito antes de 30/10**: ainda tem a lista de 3 elementos e 4 habilidades.
- Captura: `SCREENSHOTS/C1_Criaturas/C1_08_urso_PROVISORIO_estilizado.jpg`.
- **Nenhum script de IA, combate, montaria ou som do Urso** em `src/`. Os sistemas existentes (`Combate_Dragao`, `Montaria_Cliente` etc.) são dos dragões.

### Mapa: habitats de urso (só marcadores e estruturas, sem criatura nem IA)
- **Floresta Ancestral** (`DOCS/estado/mundo-floresta.md`):
  - cavernas de urso `Caverna_Urso_1..6/7` (Habitats / `Exp_Ursos`);
  - arenas R≈46 e marcadores `SpawnUrsoGigante` / `PontoCovil`;
  - `Caverna_Montanha_Urso`, esculpida na montanha NO **dentro da floresta** (reservada);
  - reservas `Reserva_CavernaUrso_*`;
  - vila oculta `Aldeia_Carvalho` com atributo `Guardiao = Urso_Gigante`.
  - Caminhada a pé testada nas 6 cavernas novas. Nenhum teste com IA, celular ou multijogador.
- **Montanhas Altas** (`DOCS/estado/mundo-montanhas.md`, memória `bioma-montanhas-urso`): foram criadas as tocas `Toca_Urso_Norte/Sul/Cumes` (antes também Leste).
  - Na **V8 (22/10)**, por decisão do criador, **os ursos foram retirados das Montanhas** ("urso é da Floresta"). A fauna oficial de lá é só Dragão das Montanhas e Wyvern.
  - As cavernas ficaram como exploráveis/refúgio genérico. **Registrado apenas, nada mudado.**
- **Ninho do urso (10/11/2026, AGUARDANDO AVALIAÇÃO):** `Caverna_Montanha_Urso.Ninho_Urso` no `rpg_roblox` (fundo da câmara). Raios: defesa 22, alerta 40, perseguição 60. Sem IA nem coleta. Ver `v2/LEIA-ME-v2.md`.
- **Caverna do ninho remodelada pela foto (10/11/2026, AGUARDANDO AVALIAÇÃO):** teto rebaixado em lajes (folga 18 no corredor, 20–25 na câmara), bloco da boca retirado, laje de abrigo, luz neutra. Urso real sem toques com agente raio 5/altura 16. Ver `v2/LEIA-ME-v2.md`.
- **Refino exterior/interior da caverna pela prancha (10/11/2026, AGUARDANDO AVALIAÇÃO):** lajes na fachada, estratos/sulcos/alcovas no interior, pilar e ninho preservados; Play ida/volta OK; urso r5 sem toques com ponto intermediário (156,−1122). Ver `v2/LEIA-ME-v2.md`.
- **Ajuste "medo + detalhes" da caverna (10/11/2026, AGUARDANDO AVALIAÇÃO):** vestígios (estalactites, ossos, pegadas, arranhões), piso escuro, escuridão mais forte. Ver `v2/LEIA-ME-v2.md`.
- **Desgaste da caverna (10/11/2026, AGUARDANDO AVALIAÇÃO):** umidade, erosão, rachaduras, talude, desmoronamentos; rota do urso r5 sem toques. Ver `v2/LEIA-ME-v2.md`.
- **Sem ninho (10/11/2026, pedido do usuário):** a caverna é a toca onde a ursa cria os filhotes, como na vida real. `Ninho_Urso` → `Toca_Urso` (sem ovo/cama). Filhotes ainda não definidos. Ver `v2/LEIA-ME-v2.md`.
- **Ovo na toca, sem ninho; sem filhotes selvagens (10/11/2026, pedido do usuário):** `Toca_Urso.Ovo_Urso` no chão, Ovos=1, reaparecimento 30–60 min. Estágios Bebê/Jovem/Pré-adulto/Ancião: ADIADOS (usuário 10/11: decidir junto com todas as próximas criaturas).
- Observação: "Urso Gigante" (guardião/raid) aparece nos marcadores do mapa, mas **não está** no RPG_02 como forma. Tratar como [PENDENTE]: guardião adulto selvagem do Urso Silvestre ou coisa à parte? Não inventar.

## 6. Pendências
1. **[PENDENTE — criador]** Único elemento do Urso Silvestre, entre os históricos Terra/Luz/Natureza.
2. **[PENDENTE — criador]** Kit final: passiva(s) e ativas (manter as 4 históricas? quais nomes e efeitos com o elemento único?).
3. **[PENDENTE]** Aprovação artística do modelo: V5 do Blender vs. provisório estilizado do Studio. Nenhum foi aprovado.
4. Animações: refazer Ameaca e ajustar os clipes marcados. Validar no Roblox (nenhum teste até agora).
5. Importar a malha com pele deformável no Studio (pipeline C1: Bone/skin, KeyframeSequence).
   - Atenção à memória `roblox-skin-nomes-ossos`: não renomear ossos e alinhar o pivô aos pés.
6. Catálogo do Studio (`Biblioteca_Criaturas.Catalogo`) desatualizado em relação à regra de 30/10. Atualizar só com autorização.
7. Estágios de crescimento (proporções Bebê → Ancião), sela reforçada (modelo/ajuste), sons, IA de proteção e montaria: nada feito.
8. Papel do "Urso Gigante" nos marcadores do mapa (ver §5).
10. **Poderes (04/11, em andamento):** decisões do usuário registradas para os 4 poderes; números todos provisórios.
    - Etapa 1, Golpe Colossal: clipe feito no Blender (contato em 1,10 s), módulos de servidor/cliente e testes prontos.
    - **Ainda não instalado nem testado no Studio** (ocupado).
    - Sem sistema oficial de PvP, alianças, energia ou sons no place.
    - Golpe Colossal APROVADO pelo usuário em 04/11 (rugido no alto, rachaduras em volta do corpo, raio LAB 76).
    - Etapa 2, Rugido Protetor: APROVADO pelo usuário em 04/11 (visual v3 azul).
    - Etapa 3, Carga Selvagem: 3 clipes, servidor e cliente instalados e testados em Play/PC (04/11).
      - Testes: travar o alvo, alvo móvel, parede, erro, impacto único, imunidade, morte na queda, spam/recarga/energia, validação do alvo, interrupção e jogador como alvo.
      - Aguardando avaliação. Dano, empurrão e som estão pendentes.
    - 05/11, Carga v3 no Studio: cabeça baixa e ombro exposto, ombro sobe no impacto, arrancada que racha o chão; bug do 1º uso corrigido; vídeos em `poderes/review/`. Lançamento de alvos pequenos (até 6,5 de altura; arco de 12, cortado antes de parede/barranco) aprovado e testado em Play/PC, inclusive com jogador.
    - Etapa 4, Fortaleza Viva (05/11): decisões do usuário aplicadas (reserva 300 compartilhada, raio 12 acompanhando, golpe de dentro −75%, 8 s, recarga 25); 4 clipes e servidor instalados; v3 (05/11): DOMO de LINHAS amarelas (raio 18) que se desenham em 4 s, trincas coladas na superfície, anel de retenção e som provisório, testado em Play/PC. Aguardando avaliação.
    - Passivas (05/11, escolha do usuário; números LAB): Fúria do Protetor (treinador ≤ 30% perto: +30% velocidade, +15% força por 6 s, recarga 30) e Faro do Protetor (marca inimigos escondidos a até 25 studs para o treinador, 3 s, recarga 15), testadas em Play/PC; visual da Fúria (aura dourada + olhos acesos) APROVADO 05/11.
    - Ver `v2/LEIA-ME-v2.md`, seção "Poderes do Urso".
9. **[REQUISITO FUTURO — registrado 04/11/2026, NÃO IMPLEMENTADO]** Pelo ao vento.
   - O pelo deve se mover de forma sutil e natural com o vento, preservando a aparência aprovada.
   - A pelagem da v2 é integrada à malha (geometria + textura assada), então a solução técnica ainda precisa ser estudada e validada no Roblox. Não há promessa de movimento independente de cada fio.
   - **Objetivo:**
     - mechas expostas se movem discretamente, conforme direção e intensidade do vento;
     - corpo, rosto, boca, patas e cascas firmes;
     - compatível com os 18 clipes e com o apoio no chão;
     - desempenho adequado em PC e celular, com várias criaturas.
   - **Antes de implementar:** proposta técnica (separar malha? ossos novos? pesos? como preservar o rig e os clipes) com aprovação específica.
   - **Demonstração:** sem vento × intensidades diferentes, lado a lado, fiel a `REFERENCIAS/floresta-ancestral/urso-silvestre/urso-silvestre-referencia.png`, com o custo de desempenho.
   - Detalhes em `v2/LEIA-ME-v2.md`, seção "Requisito futuro: pelo ao vento" (opção A feita no Blender em 04/11, variante `rig/vento/`, deformação dos clipes idêntica; aguardando avaliação; Roblox não testado).

- **Passos por tipo de solo (pedido do usuário, repassado pelo chat do Lobo Ancestral em 10/12/2026; PENDENTE, nada feito):** "passe essa funcao a todos os outros chats, dou permissão, deve ter som de passo a cada tipo de solo". Guia e código modelo: `DOCS/PASSOS-POR-SOLO.md`. Fazer no próximo lote do urso; medir `pataSobe`, `pataBate` e `pataAr` no rig do urso e usar tom grave, calmo e baixo. O pedido não libera salvar, publicar nem mexer em arquivo compartilhado.
- **Sons do urso (10/12/2026; pedido "Faca um video com os sons"; AGUARDA aprovação do usuário).** Só cliente: `src/ReplicatedStorage/SonsUrso.luau` (9883/446251435) e `src/StarterPlayer/StarterPlayerScripts/UrsoSons_Cliente.client.luau` (8893/680471826), instalados iguais no rpg_roblox (Edit); place NÃO salvo, sem commit. Passos em 7 solos (peso grave + solo), respiração, farejada, sacudida, ronco, bufo e estalo de dentes (aviso), rosnado, mordida, patada e rugido (urso polar + leão grave). Desligar: `S.ligado = false`. Números e sons provisórios. Vídeo: `review/urso_ia/IA_Urso_9_Sons.mp4`. Teste: Play de 1 jogador, 39/39 áudios carregados, ~0,03 ms por quadro. Achado: o chão da toca usa o material Mud, então lá o passo soa como lama. Não testado: 2 jogadores, celular real, água, som de acerto do golpe (não existe) e sons dos poderes/montaria.

## 7. Próximos passos sugeridos (aguardando aprovação; nada iniciado)
- **A.** O criador define elemento + kit (passiva/ativas). Esta ficha é atualizada com [OFICIAL].
- **B.** Inspeção M0 **somente leitura** no Studio (reservando `DOCS/estado/studio-em-uso.md`): o que existe do urso em `Laboratorio_Criaturas`, `Biblioteca_Criaturas` e `Retirados_C1`, com capturas.
- **C.** Escolher a base do modelo final (V5 Blender ou nova geração), seguindo o painel `RPG_Referencias_Visuais_GitHub/REFERENCES/03_CREATURES/01-lobos-urso-leao.png` e a skill `pipeline-criatura`. Mostrar etapa por etapa com capturas.
- **D.** Depois do modelo aprovado: rig, clipes (locomoção plantígrada pesada, balanço lateral, ergue-se para ameaçar), montaria com sela reforçada e IA de interposição. Tudo com o servidor autoritativo para dano e recargas.
