# Serpente Marinha — ficha do subchat

> **28/12/2026 — no jogo (rpg_roblox), sem salvar; aguarda a aprovação do usuário.** Ordem dele de 27/12: "crie os animais que ainda faltam". Esta nota vale sobre os trechos antigos que dizem "não existe no Studio".
> - Pronto: selvagem com território, ninho e roubo do ovo; ovo no Refúgio, idades, montaria no Adulto, poderes, defesa do dono, cores e pele lendária. Fora da água vai até cerca de 20 studs da parte funda e 9 acima do mar. Testado com corpo de blocos.
> - Código: `DOCS/bichos/src/servidor/Bichos_Mundo/Especies/Serpente`. Modelo final: `BLENDER/Criaturas/Envio_2712/Serpente` (espera a pasta ser liberada no Studio).
> - PROVISÓRIO: elemento Raio; números; nome da lendária ("Tempestade Marinha"). Situação geral: `DOCS/criaturas/PROGRESSO-TODOS-OS-ANIMAIS.md`.

Criatura **domesticável** das **Costas Selvagens**. Espécie-base **Serpente Marinha** (forma regional única: Serpente Marinha). A outra domesticável do bioma é o **Leviatã Jovem** (subchat próprio).

Fontes: `RPG_02_Criaturas_Elementos_e_Poderes_ATUALIZADO` (§1, §2, ficha-base da Serpente, §10, §12, §13, §15.1–15.3, §19.2) e `RPG_01` (só cita a Serpente Marinha no catálogo e na distinção A2). A **ATUALIZAÇÃO OFICIAL de 30/10/2026** prevalece sobre o que vem depois no documento.

Regras de convivência: `DOCS/ORGANIZACAO-CHATS.md`. Studio um chat por vez (`DOCS/estado/studio-em-uso.md`).

Ficha criada em 03/11/2026, só com leitura. Nada foi alterado no Studio nem em `src/`.

## 1. Identidade

| Item | Valor | Status |
|---|---|---|
| Bioma / habitat | Costas Selvagens; mar costeiro e águas profundas; pode subir parte dos rios navegáveis ligados ao oceano **se as medidas permitirem**; não atravessa obstáculos sólidos | [OFICIAL] |
| Anatomia | Serpente gigante **sem patas/membros**, com **nadadeiras e cristas naturais** | [OFICIAL] |
| Locomoção | Excelente em **movimento subaquático tridimensional**. Fora da água, **deslize sobre terra com auxílio de magia por períodos MODERADOS** (não ilimitado; não é tão ágil quanto Lobo/Leão) | [OFICIAL] |
| Especialidade | **Perseguição aquática, constrição e controle de correntes** | [OFICIAL] |
| Veneno | **SEM veneno biológico inato.** Não herda o veneno da Wyvern/Escorpião. Ataque tóxico só com o elemento Veneno (ver §2) | [OFICIAL] |
| Porte adulto | **30–45 studs de COMPRIMENTO** (medida longitudinal do corpo, **não altura**) | [OFICIAL] |
| Estágios | Ovo, Bebê, Jovem, Pré-adulto, Adulto, Ancião (regra geral) | [OFICIAL] |
| Tamanho por estágio | — | [PENDENTE] |
| Montaria | Somente **Adulto**; **arreios aquáticos** para navegar na **superfície E mergulhar com o cavaleiro** | [OFICIAL] |
| Mergulho montado — detalhes | Respiração/oxigênio do cavaleiro, câmera, profundidade mínima/máxima, segurança, obstáculos, interações | [PENDENTE] |
| Deslize terrestre — detalhes | Duração, energia, ações permitidas fora da água, transições de animação | [PENDENTE] |
| Padrões visuais | **Azul Oceânico**, **Verde Profundo**, **Prateado Marinho**. Só cosméticos: não definem elemento nem raridade | [OFICIAL] |
| Cores exatas, evolução estética por estágio, adornos por raridade | — | [PENDENTE] |
| Painel de referência | `RPG_Referencias_Visuais_GitHub/REFERENCES/03_CREATURES/04-bufalo-serpente-marinha-leviata-cerbero.png` (painel 02: "ágil · aquática · predadora"; cabeça dracônica com cristas em leque, mandíbula aberta com dentes, olhos vermelhos, dorso azul‑petróleo escamado, ventre claro em placas largas, nadadeiras/cristas em leque ao longo do dorso, corpo em S saindo da água) | referência visual |

Papel ecológico em relação aos vizinhos:
- **[OFICIAL]** Leviatã = grande ofensiva oceânica; **Serpente Marinha = perseguição, constrição e mobilidade aquática mais fina**; Crocodilo = emboscada de margens e rios. A Serpente se diferencia do Crocodilo pelas manobras submersas 3D e pelo corpo sem patas.
- **[OFICIAL — RPG_01, A2]** A Serpente Marinha **não** é a "Serpente das Profundezas" (criatura premium do ovo, que mergulha sob o solo) nem a Serpente Abissal (evolução premium). **Não dar habilidade subterrânea à Serpente Marinha.**
- **Não confundir com o Dragon Ranch.**

## 2. Elemento e habilidades

### Elemento
- **[OFICIAL — 30/10/2026]** Cada criatura tem **um único elemento natural**. Não há 2º/3º elemento, desbloqueio por missão, alternância nem fusão elemental no sistema atual.
- **[PENDENTE]** O elemento único da Serpente Marinha **ainda não foi escolhido**.
  - A ficha-base antiga dizia "Água, Raio, Veneno — nasce com uma e aprende as outras por missões, máximo três". Isso é **histórico superado** pela regra de 30/10. Não presumir nenhuma das três.
  - Consequência para o veneno: a regra "veneno ofensivo só com afinidade Veneno" continua; no sistema atual isso significa **só se o elemento único escolhido for Veneno**. Até a decisão, nada de toxina.

### Habilidades
- **[OFICIAL — 30/10/2026]** Cada criatura tem no mínimo **1 passiva + 3 ativas**; nomes, efeitos e quantidades são aprovados criatura por criatura. Ataques básicos físicos não ocupam slots.
- **Lista da ficha-base** (era OFICIAL — "funções-base, números pendentes"; após 30/10 vale como referência anterior; a lista final está **[PENDENTE]**):
  1. **Espiral Aquática** — o corpo envolve/pressiona a presa e manipula a corrente local; limita o deslocamento de forma balanceável, **sem aprisionamento permanente no PvP** (é a constrição).
  2. **Investida Submersa** — aceleração ofensiva/evasiva em diferentes profundidades, para perseguir ou evitar ataques. Alcance/energia pendentes.
  3. **Mordida Profunda** — golpe concentrado da mandíbula; **sem veneno inato**.
  4. **Correnteza** — altera fluxos aquáticos de forma **localizada** (deslocamento, perseguição, controle de espaço); **não altera permanentemente rios ou oceano**.
- **Passiva:** nenhuma definida. **[PENDENTE]**
- **[PROPOSTA — histórico, superada]** Tabela de transformações por afinidade (Água/Raio/Veneno × 4 habilidades) e as seis fusões direcionais (Água+Raio, Raio+Água, Água+Veneno, Veneno+Água, Raio+Veneno, Veneno+Raio). Contrariam a regra de elemento único. **Não implementar.** Podem servir de inspiração para a versão de cada habilidade **depois** que o elemento for escolhido.
- **[PROPOSTA]** Espiral com duração curta e resistência temporária após repetição no PvP; ondas mágicas não bloqueiam rotas fluviais; VFX reduzidos à distância.
- **[OFICIAL — regra global, §18.2]** Imobilização PvP é de curta duração, com resistência a controle repetido.

## 3. Atributos (Etapa 24)
- **[OFICIAL — 24.1]** 6 atributos: Vida, Defesa, Força, Velocidade, Energia, Poder Elemental. Comparação entre Adultos nível 100. Velocidade/manobra separadas por terra, água e ar.
- **[PROPOSTA — 24.2, NÃO APROVADA]** Números da Serpente Marinha:
  - escala 1–5: Vida 3, Defesa 2, Força 3, Velocidade 5 (no meio favorável), Energia 4, Poder Elemental 4;
  - valores absolutos: 4.000 HP, Defesa 100, Força 155, Energia 135, Poder Elemental 180;
  - velocidade: terra 9 studs/s (manobra 1; **só o deslize mágico**), água 55 studs/s (manobra 5), sem voo.
- **[SIMULAÇÃO ILUSTRATIVA, NÃO OFICIAL]** §19.2: duelo Serpente Marinha × Leviatã Jovem ≈ 117,9 s.

## 4. Mundo e habitat (segundo os registros do mapa)
- `DOCS/estado/mundo-costas.md` (M7–M7.3, 25–26/10): marcadores de habitat da Serpente (**sem IA**):
  - **SM1** Enseada dos Recifes;
  - **SM2** Grutas Marinhas (refúgio e **ninho elegível** em câmaras de ar);
  - **SM3** Canal e Estuário + rota subindo o **Rio dos Cânions do Deserto** (profundidade mínima 22 nos pontos; **vaus exigem deslize**);
  - **SM4** Paredão (refúgio na **Gruta do Paredão**, totalmente submersa a ~−95; caça a ~42).
- Oceano: Zona A 0–12, Zona B 12–45 (kelp/recifes), paredão para Zona C 120–180, Zona D 250–420. O Leviatã fica só nas Zonas C/D; a Serpente usa recifes, canais, estuário e rios.
- **[OFICIAL]** Ninhos reaparecem em 30–60 min; quantidade por jogador é [PROPOSTA].
- **Conferir no Studio** se os marcadores continuam lá antes de usar (não conferido nesta sessão). O registro avisa que o place só fica salvo com Ctrl+S do usuário.
- **Atenção (Floresta):** `DOCS/biomas/floresta-ancestral.md` aponta 10 "poços de serpente" na Floresta, que **não têm base oficial** (a Serpente Marinha é das Costas). Decisão de limpeza é do chat da Floresta com o usuário; não usar esses poços para esta criatura.

## 5. O que já existe

### Roblox Studio (segundo os registros; não conferido nesta sessão)
- `ServerStorage.Biblioteca_Criaturas.Catalogo` registra a forma (medidas, elementos históricos, locomoção, montaria, 4 habilidades) — `DOCS/estado/criaturas-gerais.md`, 26/10.
- **Nenhum modelo da Serpente foi importado nem testado no Studio.**
- `SCREENSHOTS/254_rev_serpente_lagoa.jpg` existe, sem registro associado encontrado nos `.md` (provável revisão dos poços de serpente da Floresta; não conferido).

### Blender
Três gerações, nenhuma aprovada artisticamente pelo criador:
1. **C1 (26/10)** — `BLENDER/Criaturas/Serpente_Marinha.blend/.glb/.fbx` + `_Cor_Azul_Oceanico`, `_Cor_Verde_Profundo`, `_Cor_Prateado_Marinho`, `_Normal` (.png). 15 ossos em cadeia, 7.680 tris, **39 de comprimento** (oficial 30–45). 10 animações: Repouso, Natacao, NatacaoRapida, Subir, Descer, VirarEsquerda, VirarDireita, DeslizeTerrestre + EspiralAquatica, MordidaProfunda (faltavam Investida Submersa e Correnteza). Script: `BLENDER/Criaturas/scripts/aquaticos_serpente_leviata.py`. Folha `SCREENSHOTS/Criaturas_Final_2026_10_26/Folha_Serpente_Marinha.png`: corpo achatado e reto, cabeça pequena, longe do painel (sem pose em S, sem cristas em leque).
2. **V2 refinada (27/10)** — `BLENDER/Criaturas/Blockouts/Serpente_Marinha/` (`_blockout`, `_refinado`, `_final` .blend) e `_Export/Serpente_Marinha.glb` (2,3 MB). Script `build/build_Serpente_Marinha.py` (+ `esqueletos.py`, `pipeline_final.py`). Rig serpentino de **27 ossos**, **34 animações**. Refino: seção oval vertical, cabeça dracônica maior, dentes, nadadeiras maiores. Referências de silhueta: `Blockouts/ref/Serpente_Marinha_matte.png`, `_silhueta_x4.png`.
   - Auditoria numérica `AUDITORIA-ANIMACOES-V2.csv`: 31 aprovadas, 3 "pequenos ajustes" (**Comer, Ameaca, AtaqueSubaquatico**). Inclui pacote base (Andar/Corrida = deslize em terra), Montar/Desmontar, Montado* (5), GuardarNinho, Alerta, Ameaca, **NadoParado, NadoCruzeiro, NadoRapido, NadoSuperficie, Mergulho, Emersao, Desacelerar** e as 4 habilidades.
3. **V5 (27/10)** — `_refinado_v5.blend`, `_final_v5.blend`, `_Export/Serpente_Marinha_v5.glb` (4,5 MB). 47.424 tris (maior malha 15.000), 27 ossos, animações 33/3/0. Revestimento de escamas, mas a anatomia ainda é a silhueta V2; problema registrado: **postura**.
- Renders/pranchas `review/Serpente_Marinha/` citados no relatório V5 **não foram encontrados** no repositório.

### Código (`src/`)
- Nada específico da Serpente: sem IA, combate, nado, mergulho, montaria nem sons. A IA, os sons e a montaria existentes são dos dragões e ficam em arquivos compartilhados (`Cerebro`, `EstadosDragao`, `ConfigCombate`, `SonsConfig`…).

## 6. Pendências
1. **Decisões do criador:**
   - elemento único (Água, Raio, Veneno ou outro) — define se existe toxina;
   - lista final de passivas e ativas e seus efeitos (as 4 antigas são referência);
   - **mergulho com cavaleiro**: respiração/oxigênio, câmera, profundidades, segurança, saída de emergência;
   - **deslize terrestre**: duração, energia, ações permitidas fora da água;
   - duração da constrição (Espiral) no PvE e no PvP; tamanho máximo de presa;
   - números (24.2 é só proposta); cores exatas dos 3 padrões; tamanhos por estágio.
2. **Modelo:** escolher a base (V2 ou V5) e revisar contra o painel 04 — postura em S, cabeça dracônica com cristas em leque, nadadeira dorsal contínua, ventre em placas, boca/dentes/língua. 47 mil tris precisam de LOD.
3. **Estágios:** só existe o Adulto. Faltam Bebê, Jovem, Pré-adulto, Ancião e ovo.
4. **Roblox:** importar (Import 3D manual), conferir escala (30–45 de comprimento), linha d'água, SurfaceAppearance e FPS. Publicar animações exige a conta do usuário.
5. **Animações:** auditadas só numericamente; Comer, Ameaca e AtaqueSubaquatico com ajustes. Seguir `padrao-movimento-criaturas`: onda sinuosa que percorre a coluna da cabeça à cauda, nadadeiras atrasadas em relação ao corpo, antecipação→contato→recuperação nos ataques.
6. **Sistemas (não iniciados):** IA selvagem (território no recife/canal, perseguição submersa, refúgio em gruta, ninho em câmara de ar), companheiro domesticado, montaria de superfície e de mergulho, deslize terrestre limitado, sons (sibilo, rugido aquático, respingos, bolhas), VFX (esteira, bolhas, corrente local). Tudo com validação no servidor; constrição com autoridade do servidor e regra PvP/PvE separada.

7. **Som por tipo de solo — pedido do usuário (10/12/2026, repassado pelo chat do Lobo Ancestral):** "deve ter som de passo a cada tipo de solo", em todas as criaturas. Guia: `DOCS/PASSOS-POR-SOLO.md`.
   - **Passo de pata: não se aplica** (a Serpente não tem patas).
   - **[PROPOSTA]** Equivalente no deslize terrestre: som de arrasto conforme o solo, só fora da água, baixo e calmo. Perguntar ao usuário no lote em que o deslize for feito.

## 7. Próximos passos sugeridos (aguardam aprovação)
1. **Pedir ao criador** o elemento único + kit (passiva + ativas) e as regras básicas de mergulho montado/deslize antes de qualquer VFX, combate ou montaria.
2. **Revisar V2 × V5** com prancha lado a lado com o painel 04 (só leitura e renders no Blender) e listar correções de postura, cabeça, cristas e nadadeiras.
3. **Teste de importação num place vazio local** (sem tocar no mapa): escala, nado na linha d'água, Mergulho/Emersão, deslize curto em terra.
4. **Só depois:** clipes refinados, sons, IA selvagem e montaria de superfície → mergulho. Um sistema por vez.

## Desenho novo para o modelo (27/12/2026) — [PROPOSTA], aguarda o usuário
- Imagem: `BLENDER/Criaturas/Quatro_Criaturas_Ref/imagem/serpente_1.png` (feita no gerador grátis do Codex, a partir do painel oficial; pedido em `ped/`).
- Azul-petróleo com ventre claro (perto do Azul Oceânico); sem patas, com um par de nadadeiras pequenas atrás do pescoço; trecho sem nadadeira alta para o arreio.
- **Nada foi modelado e nenhum crédito do Meshy foi gasto.** Regra do usuário (26/12): um animal por vez, com as vistas aprovadas antes de gastar. Aprovado o visual, faltam frente, lado e costas, e só então o modelo.
