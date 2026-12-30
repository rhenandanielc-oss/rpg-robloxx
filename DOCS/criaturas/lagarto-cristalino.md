# Lagarto Cristalino — ficha do subchat

> **28/12/2026 — no jogo (rpg_roblox), sem salvar; aguarda a aprovação do usuário.** Ordem dele de 27/12: "crie os animais que ainda faltam". Esta nota vale sobre os trechos antigos que dizem "não existe no Studio".
> - Pronto: selvagem com território, ninho e roubo do ovo; ovo no Refúgio, idades, montaria no Adulto, poderes, defesa do dono, cores e pele lendária. Sobe paredes de pedra e reflete com as escamas. Testado com corpo de blocos.
> - Código: `DOCS/bichos/src/servidor/Bichos_Mundo/Especies/Lagarto`. Modelo final: `BLENDER/Criaturas/Envio_2712/Lagarto` (espera a pasta ser liberada no Studio).
> - PROVISÓRIO: elemento Luz; números; nome da lendária ("Prisma da Aurora"). Situação geral: `DOCS/criaturas/PROGRESSO-TODOS-OS-ANIMAIS.md`.

Criatura **domesticável** do **Deserto de Cristal**. Espécie-base **Lagarto**, forma regional **Lagarto Cristalino** (a única da espécie).

Fontes: `RPG_02_Criaturas_Elementos_e_Poderes_ATUALIZADO` (§0, §1, §2, ficha "Lagarto — Lagarto Cristalino [FICHA-BASE FINALIZADA]", §10, §15.1–15.3, §19.2) e `RPG_01` (só cita o Lagarto no catálogo de 13 espécies-base). A **ATUALIZAÇÃO OFICIAL de 30/10/2026** prevalece sobre o que vem depois no documento.

Regras de convivência: `DOCS/ORGANIZACAO-CHATS.md`. Studio um chat por vez (`DOCS/estado/studio-em-uso.md`).

Ficha criada em 03/11/2026, só com leitura. Nada foi alterado no Studio nem em `src/`.

> **Não confundir:** o **Lagarto Costeiro** (fauna de recurso das Costas Selvagens; antes "Lagarto-da-Salina", provisório) **não** é esta criatura. Também não é o Basilisco (Pântano), que é "semelhante a lagarto" mas é outra espécie-base.

## 1. Identidade

| Item | Valor | Status |
|---|---|---|
| Bioma / habitat | Deserto de Cristal | [OFICIAL] |
| Anatomia | Réptil **quadrúpede robusto**, com **formações naturais de cristais nas costas e na cauda** | [OFICIAL] |
| Cristais | Físicos e naturais, presentes em **todos** os indivíduos **desde as fases iniciais**, e **crescem com a idade**. Não concedem Luz nem Raio por si só | [OFICIAL] |
| Papel | **Defesa cristalina, ataques de precisão e exploração rochosa** (escalada) | [OFICIAL] |
| Porte adulto | **18–26 studs de comprimento total, incluindo a cauda**. **Não** é altura até os ombros | [OFICIAL] |
| Altura nos ombros | Não fixada; não deduzir a partir do comprimento | [PENDENTE] |
| Estágios | Ovo, Bebê, Jovem, Pré-adulto, Adulto, Ancião (regra global) | [OFICIAL] |
| Montaria | **Só no Adulto**, com **sela adaptada entre as formações cristalinas**, sem eliminar os cristais e sem atravessar a geometria | [OFICIAL] |
| Fraquezas | **Velocidade reduzida** e **vulnerabilidade temporária quando a proteção cristalina é quebrada** | [OFICIAL] (mecânica geral); valor e tempo [PENDENTE] |
| Ataque básico | Fica fora dos slots de habilidade (regra global de 30/10) | [OFICIAL] |
| Padrões visuais | **Quartzo Claro**, **Âmbar Dourado**, **Ametista Rochosa**. São cosméticos e independentes da raridade; a cor dos cristais não garante Luz/Raio | [OFICIAL] |
| Cores exatas de cada padrão | Não confirmadas | [PENDENTE] |
| Painel de referência | `RPG_Referencias_Visuais_GitHub/REFERENCES/03_CREATURES/03-basilisco-crocodilo-escorpiao-lagarto.png`, painel 04 ("mountain · elemental · resilient"): corpo baixo e maciço, couraça de placas rochosas, aglomerados grandes de prismas do pescoço até a ponta da cauda, cabeça larga com cristais, patas fortes com garras. Detalhes: cristais naturais, corpo blindado, resistência elemental, quadrúpede poderoso | referência visual |

**Conflitos do painel com a ficha (informar ao usuário; a ficha prevalece):**
- O painel diz "mountain dweller" e mostra montanhas. O habitat oficial é o **Deserto de Cristal**.
- Os cristais do painel são **azuis**. Nenhum dos 3 padrões oficiais é azul (Quartzo Claro é o mais próximo). Seguir os padrões oficiais; o painel vale para forma, volume e distribuição dos cristais.

## 2. Elemento e habilidades

### Elemento
- **[OFICIAL — 30/10/2026]** Cada criatura tem **um único elemento natural**. Não há 2º/3º elemento, alternância nem fusão elemental no sistema atual.
- **[PENDENTE]** O elemento único do Lagarto Cristalino **ainda não foi escolhido**.
  - A ficha-base dizia "afinidades permitidas Terra, Luz e Raio; nasce com uma e desbloqueia até mais duas por missões". Depois de 30/10 isso é histórico e **não indica a escolha final**.
  - Não presumir nenhum dos três.

### Habilidades
- **[OFICIAL — 30/10/2026]** Cada criatura tem no mínimo **1 passiva + 3 ativas**. Nomes, efeitos e quantidades são aprovados criatura por criatura.
- **Lista da ficha-base.** Os nomes eram oficiais na ficha; depois de 30/10 viram referência anterior, e a lista final (quais são ativas, qual é a passiva) está **[PENDENTE]**:
  1. **Escamas Cristalinas**: reforça a proteção com escamas e cristais. A proteção **pode ser quebrada** e expõe a fraqueza temporária, **sem destruir definitivamente o modelo cosmético**.
  2. **Golpe de Cauda**: golpe físico com a cauda longa contra inimigos próximos; protege os flancos e abre espaço.
  3. **Disparo Prismático**: ataque de precisão a **média distância**, canalizado pelos cristais, usando **só o elemento que a criatura já tem**.
  4. **Escalada**: mobilidade vertical em **terreno rochoso e paredões compatíveis**; **não** é escalada irrestrita em qualquer superfície.
- **[PROPOSTA — não oficializar]**
  - Variações de cada habilidade por Terra/Luz/Raio e as 6 fusões direcionais (superadas pela regra de elemento único).
  - O escudo mostra fissuras visíveis antes de quebrar e se recupera após um intervalo (favorece quem flanqueia).
  - Disparo Prismático exige linha de visão, com projeção visual clara e gestão de energia.
  - Escalar não torna o animal invulnerável.
- **[PENDENTE]** Dano, energia, resistência do escudo, tempo de regeneração dos cristais, alcance, linha de visão, quais paredes são escaláveis, recargas, durações, custo de rig/animação.

### Números de referência (todos [PROPOSTA], não homologados)
- §15.1 (escala 1–5): Vida 4, Defesa 5, Força 3, Velocidade 2, Energia 3, Poder elemental 5.
- §15.2 (Adulto nível 100): Vida 5.150, Defesa 195, Força 150, Energia 130, P. Elem. 190.
- §15.3: terra 20 studs/s, água 13 studs/s, sem voo; manobra terra 3, água 2.
- §19.2: simulação ilustrativa "Lagarto Cristalino × Escorpião Colossal" (não oficial).

## 3. O que já existe no projeto (levantamento de 03/11/2026, sem abrir o Studio)

### No mapa (Studio) — só habitats, **nenhum modelo da criatura**
Segundo `DOCS/ECOLOGIA-FAUNA.md` e `DOCS/estado/mundo-deserto-grutas.md` (M6, 23–25/10/2026). O "lagarto oficial" citado na memória do Deserto é isto: a espécie registrada nos marcadores de ecologia, não um modelo.
- Pasta `workspace.Deserto_de_Cristal.Habitats.Ecologia_Fauna`, 3 grupos:
  - **LC1** Campos_de_Cristal;
  - **LC2** Coracao_do_Deserto;
  - **LC3** Cavernas_Cristalinas.
- Abrigos: `Grota_Lagarto_Cratera` (5535, 18, 6332), Galeria dos Geodos (dentro de `Cavernas_Cristalinas`), Toca (6500, 5250).
- Marcadores do Lagarto: `Territorio`, `Toca`, `Poleiro_Rochoso` (pontos altos reais para escalada), `Zona_Caca`, `Arena_Combate`, `LocalNinhoElegivel` (Ativo=false); atributo `VarianteProvavel` por grupo.
- Os 90 aglomerados de cristal do deserto usam as paletas dos 3 padrões oficiais do Lagarto.
- Backup de terreno da grota: TerrainRegion `D_Grota_Lagarto_Cratera` em `Proto_Restore/Backup_Cavernas_M6_4`.
- **Não verificado nesta sessão** (Studio não foi aberto): se esses objetos ainda estão no place atual.

### No Blender — modelo pronto tecnicamente, **não aprovado**, **nunca importado no Roblox**
| Versão | Arquivos | Dados |
|---|---|---|
| C1 (26/10) | `BLENDER/Criaturas/Lagarto_Cristalino.blend/.glb/.fbx` + `_Cor_Quartzo_Claro`, `_Cor_Ambar_Dourado`, `_Cor_Ametista_Rochosa`, `_Normal` (PNG 2048) | 23 ossos; 19,9 studs de comprimento; 10 animações (Repouso, Andar, Corrida, VirarEsquerda, VirarDireita, Observar + as 4 habilidades); script `BLENDER/Criaturas/scripts/repteis_crocodilo_basilisco_lagarto.py`. Reprovado contra a referência (magro, patas altas, cristais em cones simétricos) |
| Blockout / V2 (26–27/10) | `BLENDER/Criaturas/Blockouts/Lagarto_Cristalino/` (`_blockout`, `_refinado`, `_final`.blend); `_Export/Lagarto_Cristalino.glb` (1,6 MB); build `Blockouts/build/build_Lagarto_Cristalino.py` | 23 ossos, 28 ações, 20.960 tris. Crânio reptiliano baixo e largo, membros semi-eretos, cristais em aglomerados de prismas hexagonais que nascem da pele. Auditoria V2: 25 aprovadas, 3 pequenos ajustes (Arrancada, GolpeDeCauda, Escalada) |
| V5 (27/10) | `_refinado_v5.blend`, `_final_v5.blend`, `_Export/Lagarto_Cristalino_v5.glb` (8,3 MB); módulo `Blockouts/build/revest.py` | 77.640 tris de alta / 16.460 de jogo, 23 ossos, auditoria 25/3/0. **A criatura mais pesada do lote**; precisa de LOD antes de usar em grupo |
- Capturas: `SCREENSHOTS/Blockouts_2026_10_26/Folha_Lagarto_Cristalino.png`, `SCREENSHOTS/Criaturas_Final_2026_10_26/Folha_Lagarto_Cristalino.png`; silhuetas em `Blockouts/ref/Lagarto_Cristalino_*.png`.
- As 28 ações incluem locomoção, montaria (Montar, Desmontar, MontadoRepouso/Andar/Corrida/Virar), GuardarNinho, Alerta, Ameaca, Comer, Descanso, Morte e as 4 habilidades. São **procedurais** e só animação (sem efeito, dano nem IA).
- Limitações registradas: "cabeça um pouco canina" e "corpo claro demais no Quartzo Claro" (C1, depois tratadas na V2); **crescimento dos cristais com a idade não modelado**; modelos por estágio não feitos; sela entre os cristais não modelada.

### Em `src/` e no jogo
- **Nada.** Nenhum script, IA, som, VFX ou configuração do Lagarto em `src/`.

## 4. Pendências

**De decisão do usuário (não inventar):**
1. Elemento único (Terra, Luz ou Raio — ou outro).
2. Lista final: quais habilidades são ativas (mín. 3) e qual é a passiva (mín. 1).
3. Altura nos ombros; números de escudo, dano, energia, recargas, alcance.
4. Cores exatas dos 3 padrões; como tratar os cristais azuis do painel.
5. Aprovação artística de qual versão seguir (V2 ou V5) ou se refaz.

**Técnicas:**
- Importar no Studio e conferir escala, ossos, animações e FPS (nada foi testado no Roblox).
- LOD/custo da V5 (16,5 mil tris de jogo, 8,3 MB).
- Crescimento dos cristais por estágio; modelos de Bebê a Ancião.
- Sela entre os cristais (Adulto); quebra visual do escudo sem destruir o modelo.
- Escalada: definir quais superfícies são compatíveis (os `Poleiro_Rochoso` do mapa ajudam).
- Refazer as 3 ações com "pequenos ajustes" e aprovar visualmente as demais.

**Pedido do usuário para o próximo lote (10/12/2026) — som de passo por tipo de solo:**
- Palavras do usuário, no chat do Lobo Ancestral (repassadas por ele em mensagem entre chats): "passe essa funcao a todos os outros chats, dou permissão, deve ter som de passo a cada tipo de solo".
- Guia e código modelo: `DOCS/PASSOS-POR-SOLO.md`. Estilo aprovado no Lobo: baixo, calmo, simples.
- **Não iniciado.** Depende de o Lagarto existir no Studio com animações de locomoção: a batida da pata precisa ser medida no rig dele, e o tom ajustado ao porte. O deserto usa principalmente areia e pedra.
- Entra no próximo lote, pelas regras do `CLAUDE.md`. Não autoriza salvar, publicar nem mexer em arquivo compartilhado.

## 5. Próximos passos sugeridos (aguardando aprovação)
1. Mostrar ao usuário as folhas V2 e V5 lado a lado com o painel 04, para escolher a base.
2. Pedir ao usuário o elemento único e a lista final de passiva/ativas.
3. Com o Studio livre (`studio-em-uso.md`), inspeção **só leitura** dos habitats LC1–LC3 no place atual.
4. Depois disso: importação de teste no `Laboratorio_Criaturas` seguindo o pipeline (`pipeline-criatura`), com backup antes.

## Desenho novo para o modelo (27/12/2026) — [PROPOSTA], aguarda o usuário
- Imagem: `BLENDER/Criaturas/Quatro_Criaturas_Ref/imagem/lagarto_2.png` (feita no gerador grátis do Codex, a partir do painel oficial; pedido em `ped/`).
- Cristais de Quartzo Claro (o painel é azul, mas nenhum padrão oficial é azul; vale a ficha); cara de predador, pernas dobradas de réptil; dorso sem cristais entre ombros e quadril para a sela. A 1ª versão (`lagarto_1`) ficou mansa e com pernas de elefante.
- **Nada foi modelado e nenhum crédito do Meshy foi gasto.** Regra do usuário (26/12): um animal por vez, com as vistas aprovadas antes de gastar. Aprovado o visual, faltam frente, lado e costas, e só então o modelo.
