# Basilisco — ficha do subchat

Criatura **domesticável** do **Pântano Nebuloso**. Espécie-base **Basilisco**, com uma única forma regional (também chamada Basilisco).

Fontes: `RPG_02_Criaturas_Elementos_e_Poderes_ATUALIZADO` (§0, §1, §2, ficha do Basilisco da Etapa 14.1, §10, Etapa 24, §19.2) e `RPG_01` (só cita o Basilisco no catálogo). A **ATUALIZAÇÃO OFICIAL de 30/10/2026** prevalece sobre o que vem depois no documento.

Regras de convivência: `DOCS/ORGANIZACAO-CHATS.md`. Studio um chat por vez (`DOCS/estado/studio-em-uso.md`).

Ficha criada em 03/11/2026, só com leitura. Nada foi alterado no Studio nem em `src/`.

## 1. Identidade

| Item | Valor | Status |
|---|---|---|
| Bioma | Pântano Nebuloso | [OFICIAL] |
| Anatomia | Réptil **quadrúpede gigante**, parecido com lagarto, com escamas, **cristas** e **cauda longa** | [OFICIAL] |
| Papel | **Emboscadas, controle territorial e enfraquecimento**; ótimo em lama e água rasa | [OFICIAL] |
| Porte adulto | **7–10 studs de altura até os ombros** | [OFICIAL] |
| Comprimento total | **Não fixado.** Não deduzir o comprimento a partir da altura | [PENDENTE] |
| Estágios | Ovo, Bebê, Jovem, Pré-adulto, Adulto, Ancião (regra global) | [OFICIAL] |
| Montaria | A partir do **Adulto**, com **sela no dorso ajustada às cristas** | [OFICIAL] |
| Toxina | **Toxina biológica leve desde o nascimento**, independente do elemento | [OFICIAL] (status da Etapa 14.1) |
| Ataque básico | Fica fora dos slots de habilidade (regra global de 30/10) | [OFICIAL] |
| Padrões visuais | **Verde Pantanoso**, **Marrom Lamacento**, **Negro Musgo**. São só cosméticos: não definem elemento nem raridade | [OFICIAL] |
| Cores exatas de cada padrão | Não confirmadas | [PENDENTE] |
| Locomoção adaptada a lama, água rasa e vegetação, com pistas físicas do movimento | — | [PROPOSTA] |
| Painel de referência | `RPG_Referencias_Visuais_GitHub/REFERENCES/03_CREATURES/03-basilisco-crocodilo-escorpiao-lagarto.png`, painel 01 ("swamp · ambush · control"): corpo baixo e longo, cristas dorsais em lâmina do pescoço até a cauda, musgo pendendo das escamas, arcadas pesadas sobre os olhos, garras fortes, cauda longa com cristas. Detalhes do painel: escamas blindadas, olhar venenoso, camuflagem, cauda forte | referência visual |

## 2. Elemento e habilidades

### Elemento
- **[OFICIAL — 30/10/2026]** Cada criatura tem **um único elemento natural**. Não há 2º/3º elemento, alternância nem fusão elemental no sistema atual.
- **[PENDENTE]** O elemento único do Basilisco **ainda não foi escolhido**.
  - A lista antiga "Veneno, Terra, Sombra, até três afinidades por indivíduo" (§2 e ficha 14.1) é histórico. Ela não indica a escolha final.
  - Não presumir nenhum dos três.

### Habilidades
- **[OFICIAL — 30/10/2026]** Cada criatura tem no mínimo **1 passiva + 3 ativas**. Nomes, efeitos e quantidades são aprovados criatura por criatura.
- **Lista da ficha-base (Etapa 14.1).** Os nomes eram oficiais na ficha; depois de 30/10 viram referência anterior, e a lista final está **[PENDENTE]**:
  1. **Olhar Ameaçador**: intimidação e controle. **[OFICIAL]** No PvP pode causar **petrificação parcial ou lentidão breve**, com resistência a controle repetido. A progressão até imobilização total **não foi aprovada**. **[PROPOSTA]** Exige visada contínua e é interrompido ao quebrar a linha de visão; sinais visuais de preparo do olhar.
  2. **Mordida Tóxica**: mordida de curto alcance para enfraquecer. **[PROPOSTA]** O efeito varia com o elemento.
  3. **Espiral Defensiva**: postura defensiva que protege o espaço do Basilisco. **[PROPOSTA]** Enrola a cauda em parte e abaixa o tronco em arco, sem torção anatômica impossível.
  4. **Emboscada**: aproximação furtiva e ataque surpresa usando lama, água rasa e vegetação. **[PROPOSTA]** Camuflagem situacional; o tamanho grande ainda permite que um jogador atento o perceba.
- **[OFICIAL]** **Não** adicionar "Olhar Petrificante" como quinta habilidade.
- **Passiva:** nenhuma definida. **[PENDENTE]** A toxina leve inata é candidata natural, mas o documento não a chama de passiva; não presumir.
- **Possível conflito a esclarecer com o usuário:** a proposta da Mordida Tóxica diz "não presumir toxina biológica universal", mas o status da Etapa 14.1 declara a toxina leve inata como oficial.
- **[PROPOSTA — histórico, superada]** As versões por elemento (Veneno/Terra/Sombra) e as seis fusões direcionais contrariam a regra de elemento único. Não implementar.

## 3. Atributos (Etapa 24)
- **[OFICIAL — 24.1]** São 6 atributos: Vida, Defesa, Força, Velocidade, Energia e Poder Elemental. A comparação é entre Adultos de nível 100.
- **[PROPOSTA — 24.2, NÃO APROVADA]** Números do Basilisco:
  - escala 1–5: Vida 4, Defesa 4, Força 3, Velocidade 3, Energia 3, Poder Elemental 4;
  - valores absolutos: 4.800 HP, Defesa 165, Força 150, Energia 125, Poder Elemental 155;
  - velocidade: terra 23 studs/s (manobra 3), **água 25 studs/s** (manobra 4), sem voo.
- **[SIMULAÇÃO ILUSTRATIVA, NÃO OFICIAL]** §19.2: Crocodilo Primordial × Basilisco (DPS 100, exposição 32%, cura 6 HP/s, ~115 s).
- **[PROPOSTA]** Contrajogo: forte no pântano e em terreno coberto; fraco contra evasão aérea em céu aberto. O Lobo foge da linha de visão; o Urso protege o treinador. Em relação ao Crocodilo, o Basilisco domina a terra e a água rasa, e o Crocodilo, as águas profundas.
- **[PENDENTE]** Proteger o treinador sem invulnerabilidade: os controles do Basilisco precisam de resistência a controle repetido e de interrupção por aliados (obrigatório, §19).

## 4. Mundo e habitat (segundo os registros do mapa)
- `DOCS/estado/mundo-pantano.md`, M3 de 22/10: em `Pantano_Nebuloso/Habitats` há marcadores do Basilisco, **sem IA**: 4 `Territorio`, 16 `Emboscada_Lama`, 12 `Descanso` e 4 `LocalNinhoElegivel` (inativos).
- Depois do M3c, os rios rasos foram aprofundados (5×). **Não verificado** se os pontos `Emboscada_Lama` continuam em lama ou água rasa. Conferir no Studio antes de usá-los.
- A IA do Basilisco não existe. Não há regras de ninho específicas dele nos documentos (só as globais).

## 5. O que já existe no projeto
Nada em `src/`. Nada do Basilisco foi testado no Roblox Studio.

**Blender (`BLENDER/Criaturas/`):**
- **C1 (26/10):** `Basilisco.blend/.glb/.fbx`, 3 texturas de cor (uma por padrão) e `Basilisco_Normal.png`.
  - 23 ossos, 7.760 tris, 10 animações: Repouso, Andar, Corrida, VirarEsquerda, VirarDireita, Observar, OlharAmeacador, MordidaToxica, EspiralDefensiva, Emboscada.
  - Medidas: ~8,3 de ombro (dentro do oficial), crista até 10,6, comprimento ~25 (provisório, **não oficial**).
  - Script: `scripts/repteis_crocodilo_basilisco_lagarto.py`.
- **V2 (27/10):** `Blockouts/Basilisco/Basilisco_refinado.blend` e `Basilisco_final.blend`; `Blockouts/_Export/Basilisco.glb`.
  - Cabeça canina trocada por crânio reptiliano baixo e largo; membros mais finos e semi-eretos; cristas em lâmina; arcadas pesadas.
  - 28 ossos, 28 animações, 22,7 mil tris.
- **V5 (27/10, a mais recente):** `Basilisco_refinado_v5.blend`, `Basilisco_final_v5.blend` e `_Export/Basilisco_v5.glb`.
  - Revestimento de placas e escamas em geometria, 71.716 tris (maior malha 16.000), 28 ossos, GLB de 7,5 MB.
  - Auditoria automática: 25 aprovadas, 3 com pequenos ajustes, 0 para refazer.
    - Ajustes: Arrancada, EspiralDefensiva, Emboscada.
  - Lista das 28 ações em `Blockouts/AUDITORIA-ANIMACOES-V2.csv`. Inclui Montar, Desmontar, 5 clipes montados, GuardarNinho, Alerta, Ameaca, Comer, Descanso e Morte.
  - Build: `Blockouts/build/build_Basilisco.py` (+ `revest.py`, `pipeline_final.py`, `esqueletos.py`).
- **Limitações registradas:**
  - É a criatura mais pesada junto com o Lagarto: precisa de LOD antes de aparecer em grupo.
  - Faltam o musgo pendente (bem visível no painel de referência), a cavidade da boca e os dentes.
  - As animações são procedurais. As formas foram feitas com primitivas e ainda podem "parecer manequim".
  - Nenhum modelo foi aprovado pelo criador.
- O Catálogo em `ServerStorage.Biblioteca_Criaturas.Catalogo` registra a forma com as 4 habilidades históricas (C1). Não foi conferido nesta sessão.

**Ainda não existe:** modelo no Studio, sela, IA, sons, VFX, montaria jogável, estágios (Bebê…Ancião), padrões aplicados no Roblox e regras de ninho.

## 6. Pendências de decisão (do usuário)
1. Elemento único do Basilisco.
2. Lista final de passivas e ativas: se os 4 nomes da Etapa 14.1 continuam como ativas e qual é a passiva (a toxina inata?).
3. Comprimento total do adulto.
4. Cores exatas dos 3 padrões.
5. Desenho da sela ajustada às cristas e postura do cavaleiro.
6. Como o Olhar Ameaçador funciona no PvE (o documento só fixa o PvP).
7. Qual pipeline usar: aproveitar a V5 do Blender ou refazer como os dragões atuais (modelo próprio, pose neutra, rig próprio; skill `pipeline-criatura`).

## 7. Próximos passos sugeridos (aguardando aprovação)
1. **Avaliação visual da V5:** renderizar capturas da `Basilisco_final_v5.blend` ao lado do painel de referência (só Blender, sem Studio) para o usuário decidir se aproveita a V5 ou refaz.
2. Se aprovado, refinar o modelo por etapas com capturas: musgo pendente, boca e dentes, cristas e LOD para celular.
3. Importar no Studio (pedindo a vez em `studio-em-uso.md`), testar escala (7–10 de ombro), contato dos pés e animações em Play.
4. Depois, com regras aprovadas: sela, montaria, IA de emboscada nos marcadores do pântano, sons e VFX, sempre com autoridade do servidor.

## 8. Pedidos do usuário anotados
- **10/12/2026 — som de passo por tipo de solo (todas as criaturas).** Recebido pelo chat do Lobo Ancestral, com as palavras do usuário: "passe essa funcao a todos os outros chats, dou permissão, deve ter som de passo a cada tipo de solo".
  - Guia e código modelo: `DOCS/PASSOS-POR-SOLO.md`.
  - Entra no próximo lote do Basilisco, pelas regras do `CLAUDE.md`. Depende de o modelo estar no Studio. **Não iniciado.**
  - Não libera salvar ou publicar o place, nem mexer em arquivo compartilhado.

## 9. Decisões do usuário (21/12/2026)
Pedido no chat do Crocodilo: "faca o basilisco entao". Prevalecem sobre o que está acima.
- **Poderes:** valem os definidos pelo usuário em 16/11 (`REFERENCIAS_PODERES_E_EFEITOS.md` §4b): Olhar Petrificante, Espiral Defensiva, Emboscada, Toxicidade e Camuflagem do Pântano. A lista da seção 2 é anterior.
- **Elemento único:** Veneno.
- **Tamanho do adulto:** ombro 7,5 studs, comprimento total 32.
- **Modelo:** novo, pelo Meshy (~36 créditos; repetir só com nova pergunta). O V5 do Blender não será usado. Comparação em `BLENDER/Criaturas/Basilisco_Ref/review/v5_x_referencia.png`.
- **Musgo:** pintado nas escamas, com alguns fios que balançam (queixo, cristas, cauda), sem atrapalhar a sela.

## 10. Tentativa no Meshy (21/12/2026) — PARADA
- Script: `BLENDER/Criaturas/Basilisco_Ref/meshy/meshy_basilisco.py` (adaptado do Cérbero: imagem neutra ~6 cr + modelo 3D ~30 cr).
- Saldo: 350 créditos. A primeira etapa (imagem) foi recusada pelo Meshy com HTTP 402: "Task creation on the free plan is no longer supported". Nenhum crédito gasto.
- Para seguir no Meshy, a conta precisa de um plano pago (decisão e compra do usuário). Alternativa sem custo: modelar no Blender (o V5 foi descartado pelo usuário).

## 11. Modelagem no Blender — forma base r2 (21/12/2026)
- Pedido do usuário: "tente modelar" (depois do bloqueio do Meshy).
- Arquivos: `BLENDER/Criaturas/Basilisco_Ref/CR_Basilisco_master.blend`, `build/02_blockout.py` (reexecutável), `asset-brief.md`, folha `review/02_blockout/folha_blockout.jpg`.
- Medidas: comprimento 32,0; ombro 7,5; cauda reta; cristas grandes no pescoço, baixas no lugar da sela (y −6 a −1), menores na cauda.
- Diferenças que ainda ficam: a cabeça está fina e em cunha (na referência é um bloco largo); as pernas são tubos sem músculo; as cristas são lâminas planas (a referência tem leque com raios); não há escamas, musgo nem cor.
- Próxima etapa (se o usuário quiser seguir): formas (corpo fundido, cabeça, músculos das pernas, cristas em leque), depois cor e musgo.

## 12. Decisão do usuário (22/12/2026)
- A forma base feita no Blender (seção 11) foi REPROVADA: "ficou feio, tem que ser pelo meshy mesmo".
- O modelo do Basilisco será feito só pelo Meshy. Fica parado até a conta do Meshy ter um plano pago (compra do usuário). Depois disso, rodar `BLENDER/Criaturas/Basilisco_Ref/meshy/meshy_basilisco.py` (imagem neutra ~6 cr, depois modelo 3D ~30 cr).

## 13. Teste da cabeça no Blender com mouse simulado (22/12/2026) — ENTREGUE, aguarda o usuário
- Pedido: "conseguiria construir agora no blender o basilisco?" → "Pode com o mouse, dou permissao" (reabre a decisão da seção 12 só para este teste da cabeça).
- Método: traços de pincel do modo escultura com eventos de mouse simulados dentro da janela do Blender (`--enable-event-simulate`), sem usar o mouse nem a tela do PC. A tentativa pela tela inteira escondeu as janelas do Studio do chat do Lobo por cerca de 1 min; foram restauradas e o método foi trocado.
- Arquivos (`BLENDER/Criaturas/Basilisco_Ref/`): `build/10_cabeca_base.py` (base com perfil medido na referência), `build/mao.py` + `refazer.sh` + `esculpir/01..04` (escultura repetível, ~1 min), `build/20_cabeca_render.py` (dentes, olho, cor, musgo, imagens), `Basilisco_Cabeca_esculpida.blend`, `Basilisco_Cabeca_final.blend`, folha `review/cabeca/folha_cabeca.jpg`.
- Limites: ~1,38 milhão de triângulos (escultura, não é malha de jogo); larguras e vistas de frente/cima inferidas; cor só no Blender (falta assar textura); sem corpo, cristas em leque, boca que abre ou rig.
- **r2 (22/12), pedido do usuário: "achatar menos o focinho, deixe mais pontudo".** Focinho mais alto, com a largura caindo até a ponta e bico cerca de 0,2 unidade mais à frente; escamas menos alinhadas. Refazer tudo: `bash build/tudo.sh`. Versão anterior em `review/cabeca/r1/`; comparação em `review/cabeca/antes_depois_focinho.jpg`. Aguarda o usuário.
- **22/12: cabeça r2 APROVADA pelo usuário ("aprovo").** Segue o corpo no mesmo método (decisões da seção 9: ombro 7,5, comprimento 32, cauda reta, lugar da sela liso, poucos fios).

## 14. Corpo inteiro esculpido no Blender (22/12/2026) — ENTREGUE, aguarda o usuário
- Mesmo método da seção 13 (pincel com mouse simulado dentro do Blender; sem usar a tela). Medidas: comprimento 31,97; ombro 7,5 (projeto); cauda reta; sem crista no lugar da sela (x 1,4 a 4,6) e escamas baixas ali.
- Refazer: `bash build/corpo.sh 01 02` (base, músculos, escamas) → `bash build/emenda.sh` (junta a cabeça aprovada) → `blender -b Basilisco_Esculpido.blend --python build/40_final.py -- 40` (cristas, garras, cor, musgo, imagens). Arquivo final: `Basilisco_Final.blend`. Folha: `review/corpo/folha_corpo.jpg`.
- A cabeça ficou proporcional ao corpo da referência (5 studs), maior que os 11% do brief, que contavam a cauda desenrolada.
- Limites: 2,43 milhões de triângulos no corpo (não é malha de jogo); dedos e parte de dentro das pernas com escamas só na textura; vista de cima e de frente inferidas; cor procedural (falta assar); boca não abre; sem rig, clipes, sela nem poderes.
- **22/12, usuário: "depois faco no blender, prossiga com o crocodilo".** O Basilisco fica PAUSADO com o corpo r1 entregue (ainda sem aprovação); retomar no Blender quando ele pedir.

## 15. Meshy pelo navegador (26/12/2026) — AGUARDA o usuário entrar na conta
- Pedido: "voce conseguiria entrar no meu navegador, ou entrar aqui pelo seu navegador para eu conectar o meshy para fazer os animais da fauna e o basilico?" (volta a decisão da seção 12: Meshy).
- Saldo lido em 26/12: 350 créditos (100 do mês + 250 permanentes). Conta no plano grátis; a chave (API) só cria com plano Pro ou maior.
- Site, plano grátis: até 10 modelos por mês, 10 downloads por mês só do modelo "Meshy 6 Lite", licença CC BY 4.0 (uso comercial com crédito ao Meshy). Ainda não confirmado dentro da conta.
- Faltam 9 modelos para os 4 biomas do lançamento: Basilisco; Garça-do-Pântano e Besouro Luminoso; Íbex Montanhês, Águia-real e Besouro Rochoso; Antílope-das-Planícies, Avestruz Selvagem e Tatu Rochoso.
- Nenhum crédito gasto. Nada de compra sem o usuário.
- **Teste pelo celular (26/12, usuário: "Pode preparar").** O usuário gera no site do Meshy pelo celular; o Claude manda a imagem. Imagem pronta: `BLENDER/Criaturas/Basilisco_Ref/meshy/imagem/basilisco_para_meshy.png` (Codex, a partir do painel e da cabeça r2 aprovada; pedido em `meshy/ped/tres_quartos.txt`). Comparação: `meshy/imagem/comparacao.jpg`. Ainda não aprovada por ele.
- Vista de lado do Codex REPROVADA por mim (saiu com 5 pernas); refazer só se usar várias vistas (recurso pago).
- Fios de musgo ficaram fora da imagem: serão peças separadas, para balançarem.
- Regras do plano grátis (ajuda do Meshy, lidas em 26/12): só baixa modelo **sem textura** do Meshy 6 Lite, 10 por mês; modelo com textura, Meshy 6/7 e a API exigem plano pago; licença CC BY 4.0 (crédito ao Meshy). Lite = 10 créditos; textura = +10. Modelos feitos durante o Pro continuam baixáveis depois de voltar ao grátis.
- **26/12, usuário reprovou a imagem r1:** "nao aprovo, deixe um ligar para a montaria, pois esta com escamas no lugar, quero mais detalhes, deixe o lagarto rico e bonito, que combine com armaduras e o jogo". r2 com duas cores: `meshy/imagem/opcao_1_roxo.png` (cristas roxas, como a armadura do Basilisco) e `opcao_2_ambar.png` (cristas âmbar, como a referência), as duas com 4 pernas e lugar da sela livre, ENTREGUES, aguardam a escolha dele (as primeiras saíram com 5 pernas e estão em `imagem/reprovadas/`); riqueza de detalhe guiada pela referência do Crocodilo.
- **26/12, usuário reprovou a r2 (roxa e âmbar), palavras dele (ditado por voz):** "meio magro", "parece que ele fazendo um costas e tá empinando o bumbum", "queria que ele fosse um pouquinho mais com cara de sério ele tá parecendo também um pouco roqueiro", "eu quero mais tentáculos mais escamas mais assustador", "tá muito muito Loser". r3: corpo muito pesado, costas retas com o ombro mais alto que o quadril, sem moicano nem crista colorida, presas à mostra com a boca fechada, tentáculos no queixo e no pescoço. Duas leituras de "tentáculos": `meshy/imagem/opcao_1_tentaculos.png` (de carne) e `opcao_2_musgo.png` (raízes e musgo grossos, como na referência). ENTREGUES, aguardam a escolha dele.
- **26/12, usuário reprovou a r3 (tentáculos e musgo), palavras dele:** "ele tem uns 200 anos de idade", "tá aparecendo uma rocha", "o meio termo seria melhor", tentáculos "parece minhoca", musgo "parece alface podre", "seria bom não deixar nada escorrido dele", "parece catarro seco". **Regra nova: nada pendurado ou escorrendo no Basilisco** (substitui a decisão "alguns fios que balançam" de 21/12). r4 = meio-termo entre r2 (escamas limpas) e r3 (corpo forte, costas retas, cara séria); imagens antigas em `meshy/imagem/reprovadas/`. ENTREGUES, aguardam a escolha dele: `opcao_1_ferro.png` (preto-ferro, lâminas roxas, como a armadura) e `opcao_2_bronze.png` (verde-escuro, crista baixa âmbar).
- **26/12, usuário reprovou a r4 (preto-ferro e verde-bronze), palavras dele:** "O pescoço dele tá gordo", "vamos voltar do início como se você nunca tivesse feito nada não edita faz um novo faz um desse mesmo um roxas e o outro dessa outra forma", "bem assustador bem bem legal", "bem bonito e com vários detalhes", "bem robusta e dura e Cascuda", "deixa ele com olhar assustador". r5 = desenho novo do zero, só por texto (sem usar imagem anterior): pescoço mais estreito que a cabeça, placas duras, olhar de ameaça, boca um pouco aberta com presas. ENTREGUES, aguardam a escolha dele: `meshy/imagem/opcao_1_roxo.png` (pedido `ped/g1.txt`) e `opcao_2_verde.png` (`ped/h1.txt`). A cabeça está virada para a câmera: depois da escolha, fazer a versão de pose reta para o modelo 3D.
- **26/12, sobre a r5 (roxo e verde do zero), usuário:** "faz mais igual a referência". r6 = o mesmo animal do painel original (cabeça longa de lagarto sem chifres, barbatanas de osso separadas, corpo baixo e comprido, cores escuras com âmbar), mantendo as correções dele: nada pendurado, cascudo, pescoço definido, costas retas, olhar assustador, lugar da sela livre. r5 guardada em `meshy/imagem/reprovadas/r5/`. ENTREGUES, aguardam a escolha dele: `meshy/imagem/opcao_1_cascudo.png` (`ped/j_cascudo.txt` + rosto em `ped/j2.txt`) e `opcao_2_fiel.png` (`ped/i_fiel.txt`); comparação em `comparacao_referencia.jpg`.
- **26/12, sobre a r6, usuário:** "Ricou muito fino, esta faltando os musgos, engrosse bem pouco a mais e adicione os musgos, igual a referencia". **O musgo pendurado volta, igual ao da referência** (vale sobre a regra "nada pendurado" da r4), mas sem parecer alface, catarro ou minhoca. Corpo ~15% mais grosso. O lugar da sela continua sem musgo. r7 ENTREGUE, aguarda a escolha dele: `meshy/imagem/opcao_1_cascudo_musgo.png` (`ped/k1.txt`) e `opcao_2_fiel_musgo.png` (`ped/k2.txt`); r6 sem musgo em `reprovadas/r6/` (serve de base para o modelo 3D: o musgo pendurado deve ser peça separada, para balançar).
- **26/12, sobre a r7, usuário:** "gostei da mais fina, me fale o que fazer o modelo e eu faco". Entendido como a opção 2 (`meshy/imagem/opcao_2_fiel_musgo.png`), a de corpo mais fino. Ele mesmo gera no Meshy, pelo celular.
  - Imagem para o Meshy: `meshy/imagem/basilisco_para_meshy.png` (mesmo bicho, sem os fios de musgo, sem sombra; `ped/modelo.txt`). O musgo pendurado será peça separada.
  - Passo a passo numerado: `meshy/imagem/passo_a_passo_meshy.jpg` (Toolkit > Model > Meshy 6 Lite > imagem > CC BY 4.0 > Generate, 10 créditos). Telas vistas sem entrar na conta; baixar pelo iPhone não foi testado.
  - Regras do plano grátis (central de ajuda do Meshy, 26/12): só o 6 Lite sem cor pode ser baixado; modelos 7.x ou com cor não. A página não diz se um modelo 7.x feito no grátis é liberado depois de assinar o Pro.
  - Falta: receber o arquivo GLB, conferir (pernas, espessura, costas da sela), corrigir no Blender, pintar as cores, musgo separado, malha de jogo.
- **26/12, o usuário gerou o modelo m1 no Meshy** e mandou prints (lado e costas). Conferência pelos prints em `meshy/modelo_m1/conferencia_prints.jpg`: 4 pernas, costas retas, meio das costas livre para a sela, barbatanas em 3 fileiras no pescoço, cauda reta. A corrigir no Blender: presas quase sumiram, pernas lisas (sem escamas), corpo um pouco mais fino que a imagem aprovada. Versão usada (Lite ou outra) e download: a confirmar. Pedido a ele: não aplicar textura no site e baixar o GLB.
- **26/12, usuário sobre baixar o m1:** "precisa de assinatura, mas se for melhor, e somente 40 reais". Preços lidos em meshy.ai/pricing (26/12, promoção de Natal):
  - Pro mensal: R$ 53,95 no primeiro mês, depois R$ 107,90/mês; 1.000 créditos, downloads ilimitados, API, licença privada. **Recomendado.**
  - Starter mensal: R$ 54; 250 créditos, 20 downloads, sem API. Starter anual: "R$ 43,20/mês", mas cobra R$ 518,40 de uma vez (provável origem dos "40 reais").
  - Cancelar mantém o plano até o fim do período pago, e os modelos feitos durante o plano continuam baixáveis (central de ajuda). A página não diz se o m1, feito no grátis, é liberado depois de assinar.
  - Quem assina e paga é o usuário. Gerar no Meshy 7.1 com cor custa 30 créditos: pedir o ok antes.
- **26/12, pergunta do usuário:** os créditos do Pro dão para todos os animais que faltam e a fauna? Conta: faltam 25 modelos = 5 criaturas (Basilisco, Escorpião Colossal, Lagarto Cristalino, Serpente Marinha, Leviatã Jovem) + 20 de fauna (Pântano: Garça-do-Pântano, Besouro Luminoso; Montanhas: Íbex Montanhês, Águia-real, Besouro Rochoso; Planícies: Antílope-das-Planícies, Avestruz Selvagem, Tatu Rochoso; Tundra: Lebre Ártica, Cabra-das-Neves, Mariposa Glacial; Deserto: Raposa-do-Deserto, Abutre Desértico, Escaravelho Cristalino; Costas: Gaivota Costeira, Caranguejo-de-Recife, Lagarto Costeiro; Corrompidas: Corvo Sombrio, Rato Espinhoso, Besouro-de-Cinzas). Imagem pelo Codex (0) + modelo 3D com cor (30) = 750 créditos; se a imagem for feita no Meshy (+6), 900. Saldo visto no print dele: 365; com o Pro, 1.000 a mais no mês. Os 9 do lançamento = 270 créditos. Os 3 do ovo premium + Serpente Abissal ficam fora desta conta (+120).
- **26/12, usuário:** "e de tudo, dos 8 biomas"; "Mas precisa ser certeiro, para nao ter que fazer o modelo mais de uma vez"; "Por agora, mande so do basilico, quando eu estiver no pc, voce faz as restantes e modela no meshy". Ou seja: agora só as vistas do Basilisco; os outros 24 e o Meshy quando ele estiver no PC.
  - Vistas para o Meshy (multi-view, 7.1 ou 7.5, plano pago; ordem da ajuda deles: frente, esquerda, costas, direita; mesma pose, tamanho e luz): `meshy/vistas/`. O lado direito é o esquerdo espelhado. A 1ª frente e as 1ªs costas saíram gordas (`vistas/descartadas/`).
  - API: 1 a 4 imagens, 30 créditos com textura 2K/4K, 35 com 8K. "4 free retries per task" do Pro: a ajuda não explica as condições nem se vale na API.
  - **Vistas ENTREGUES 26/12, aguardam o ok:** `vistas/frente.png`, `lado.png`, `costas.png`, `lado_direito.png` (espelhado) e `angulo.png`; folha `vistas/folha_vistas.jpg`. Frente e costas foram desenhadas sobre um molde medido na vista de lado (`molde.py`). Medidas conferidas: vão sob a barriga 0,20 a 0,22 da altura nas três; largura 0,84 (frente) e 0,85 (costas) da altura. Duas tentativas descartadas (gorda; pernas compridas).

## 16. Modelo, IA, habitat e ninho (26/12/2026, noite)

Pedido do usuário: "Ok, prossiga com a criacao do basilico, junto aos musgos, e apos isso ja prossiga a sua IA, seu habitat, ninho, e poderes me consulte."

**Modelo (feito, só no PC; falta enviar ao Roblox).** Meshy 7.5 com 4 vistas, 30 créditos (saldo 1.335). Correções no Blender, musgo pendurado em peças separadas, malha leve (~27 mil triângulos em 4 peças), esqueleto de 47 ossos e 24 movimentos. Arquivos: `BLENDER/Criaturas/Basilisco_Ref/export/CR_Basilisco.glb` e `export/clipes/*.rbxmx`. Convenção de ossos gerada: "bruta" (medir de novo depois de importar).

**Código.** Fontes em `DOCS/basilisco/src/`; no Studio (rpg_roblox): `ServerScriptService.Basilisco_Mundo` (módulos Config, Mapa, Corpo, IA, Casa, Dados), `StarterPlayerScripts.Basilisco_Cliente`, `ReplicatedStorage.Basilisco_Clipes` (ids vazios até publicar) e `ServerStorage.Basilisco_Pacote` (Modelo provisório de caixas + moldes da Casa). **O script está DESLIGADO (Enabled=false) até o modelo entrar.**

- **Vida no pântano:** 1 por território (4). Patrulha, deita para descansar, enterra-se na lama e espera; segue em silêncio quem está de costas, avisa quem o encara, dá o bote; morde andando, varre com a cauda, abre espaço quando alguém cola nele, desiste de quem não alcança e não entra em água funda.
- **Habitat:** marcadores P2 e P4 mudaram para terra firme (posição antiga no atributo `PosAnterior`), 10 descansos novos (atributo `Criado=2612`) e 12 camas de lama com juncos, raízes, troncos e ossos em `Pantano_Nebuloso.Habitats.Camas_Basilisco`.
- **Ninho:** 1 a cada 10 jogadores, nos 4 lugares elegíveis; mãe com vida ×1,35 e dano ×1,2, ao lado do ninho; chão de lama e enfeites montados junto com o ninho. Pegar o ovo leva 3 s e avisa a mãe; o ovo é do jogador depois de 270 studs; se ele morrer antes, o ovo volta. O ninho reaparece em outro lugar em 30–60 min.
- **Morte:** corpo no chão 22 s, some, a pele aparece no lugar (`Peles_Derrotado`, criado em `PelesArmaduras_Servidor`).
- **Números PROVISÓRIOS** (só a vida 600 é oficial): mordida 17, cauda 15, ~30 golpes de espada para matar o adulto.

**Testado em Play, com o corpo provisório:** briga com pessoa parada e fugindo; mãe avisa, ataca e não pisa no ninho (20 s, 0 leituras do corpo sobre a coroa); roubo, fuga, gravação do ovo na gaveta de teste e volta do ovo quando a pessoa morre; morte em 32 golpes, pele no lugar do corpo e renascimento; patrulha nos 4 territórios sem atravessar árvore; 132 peças das camas, 0 soltas.
**Não testado:** movimentos (dependem do envio), 2 jogadores, celular, briga com outras espécies.
**Conhecido:** numa cova funda perto de (5883,−312) ele leva até ~10 s para manobrar; o ovo fica guardado, mas chocar, criar e montar o Basilisco ainda não existem.

**Volta:** `ServerStorage.Basilisco_ANTES_2612` (PelesArmaduras_Servidor e `Terreno_Camas`, cada TerrainRegion com o atributo `Canto`); apagar `Camas_Basilisco`, os descansos `Criado=2612` e voltar `PosAnterior`/`RaioAnterior`. Place **não salvo** por mim depois da versão 1383 (o Team Create guarda sozinho).

**Falta:** (1) o usuário liberar a pasta `Basilisco_Ref/export` na lista de arquivos do assistente do Studio; (2) enviar modelo e movimentos; (3) testar com o modelo real e gravar o vídeo; (4) conversar sobre os poderes (§4b das referências, definidos em 16/11).

### 16.1 Decisões do usuário sobre envio e poderes (26/12/2026)
- Envio ao Roblox: "Pode liberar e enviar" — só a pasta `BLENDER/Criaturas/Basilisco_Ref/export`.
- **Olhar Petrificante:** escapa **só virando as costas** (perder a linha de visão também cancela, como em 16/11). O dash e o bloqueio perfeito **não** salvam. Exceção à regra geral dos golpes que prendem.
- **Basilisco selvagem usa os três poderes desde o início** (Olhar, Espiral Defensiva e Emboscada invisível).
- **Cor do veneno e do brilho:** verde-escuro doentio; os olhos âmbar acendem no Olhar.

## 17. Poderes do selvagem (26/12) — feitos e testados no servidor

**Decisões do usuário (26/12):** o selvagem usa os três poderes desde o início; do Olhar só se escapa virando as costas (sair da vista também cancela; dash e bloqueio perfeito não salvam); cor verde-escuro doentio, sem roxo, e os olhos âmbar acendem no Olhar.

| Poder | O que faz | Números (provisórios, de 16/11) |
|---|---|---|
| Olhar Petrificante | Encara 0,5 s. Quem olha para ele fica 60% mais lento por 1,5 s enquanto a pedra sobe; depois vira pedra por 1,5 s. De pedra, não leva dano: o primeiro golpe só quebra a pedra | alcance 20, cone de 90°, recarga 18 s, energia 25, 6 s sem poder ser petrificado de novo |
| Espiral Defensiva | Enrola-se por 4 s, só gira, recebe 60% menos dano e devolve um golpe por segundo em quem encosta | recarga 18 s, energia 20, alcance 6, 10,2 de dano |
| Emboscada | Fica invisível; só as pegadas aparecem (somem em 4 s). O primeiro golpe tira 50% a mais e atordoa 1,5 s | 10 s, recarga 16 s, energia 25 |
| Toxina | +1 por acerto, até 5. Cada uma: 1 de vida por segundo e 3% menos velocidade. Nunca mata sozinha | 5 s |
| Camuflagem do Pântano | +15% de velocidade na lama e na água rasa; 5% menos dano físico | redução total máxima 65% |

**Quando ele usa:** Olhar, em quem o encara de perto; Espiral, quando leva 4 golpes em 4 s, ou 2 com mais de um inimigo em volta; Emboscada, para chegar pelas costas antes da briga e entre as sequências de mordidas.

**Código:** `Basilisco_Mundo/Efeitos` (o que acontece em quem é atingido), `Basilisco_Mundo/IA` (quando usar), `Basilisco_Efeitos` (tela), `Basilisco_Imagens`. Nas armas: golpe em quem virou pedra não fere e quebra a pedra; `Golpe_Especial` ganhou "atordoa" e "veneno"; a ajuda da mira e a barra de vida não entregam quem está invisível. Cópias de antes: `ServerStorage.Basilisco_ANTES_2612.Armas_antes_dos_poderes`.

**Testado no Play com o corpo provisório:** Olhar completo (1,5 s de pedra subindo, 1,5 s de pedra, mordida 1 s depois); virar as costas cancelou na hora; golpe de 50 em quem estava de pedra tirou 0 e quebrou a pedra; na Espiral o dano caiu 65% e o contra-golpe saiu a cada 1 s; invisível por 6,5 s, o primeiro golpe tirou 25,5 e atordoou; Toxina chegou a 5 e passou sozinha.

**Limites desta versão:** o Olhar só pega quem está a pé (montado e animais não viram pedra); a Espiral dá uma volta de cauda em torno do corpo, e não 2 a 3 voltas, porque o corpo tem patas; ainda sem sons próprios.

## 18. Modelo de verdade no jogo (26/12/2026) — ENTREGUE, aguarda o usuário

**No rpg_roblox, sem salvar por mim** (o Team Create guarda sozinho; última versão aprovada: 1383).

- **Envio:** modelo v2 `118927441964452` (musgo com duas faces; o v1 `114624880584547` não é usado), 28 movimentos (`Basilisco_Clipes`), cor do corpo clareada `104276886106135`, pegada `96086249313963`, onda `117513540866505`, veias `118287125499197`. Corpo + musgo: cerca de 31 mil triângulos.
- **Modelo:** `ServerStorage.Basilisco_Pacote.Modelo`; sem mapa de metal (deixava o corpo preto).

**Consertos feitos ao testar com o corpo real:**
1. O Olhar falhava quando ele estava perto e um pouco de lado: o ângulo agora é medido do corpo, não do focinho.
2. Parado no flanco, ele repetia caudadas (algumas no vazio). Agora só usa a cauda quando alcança, no máximo uma a cada 2,6 s, e se vira para morder de frente.
3. Pegadas da Emboscada estavam fracas: maiores, mais escuras e com respingo de lama ou de água.
4. Ovo: a distância para pegar passou de 11 para 14 (pelo lado oposto do ovo não dava para pegar).

**Testado no Play (1 jogador, armadura do Soldado):** aviso → mordidas (17, Toxina 1 a 5) → Olhar (pedra em 2 de 2; virar as costas cancelou) → Espiral (4 s; golpe de 16,5 caiu para 6,1; contra-golpe de 10,2 por segundo) → Emboscada (golpe de 25,5) → caudada (15); mãe no ninho, ovo pego, ovo nas costas, perseguição; morte de barriga no chão, corpo some em 23,6 s e a pele aparece. Nenhum erro de script do Basilisco.

**Não testado / falta:** 2 jogadores, celular, FPS; sons próprios; ovo chocar e Basilisco do jogador; animação de "defesa" contra outros animais com o corpo real; números finais só com todos os animais juntos.

**Vídeo:** `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/basilisco_2612.mp4`.

## 19. Roubo do ovo, espiral fechada e Basilisco do jogador (27/12/2026) — ENTREGUE, aguarda o usuário

Pedido do usuário em 27/12: usar a Emboscada e ficar mais rápido quando roubam o ovo, passar rios para recuperá-lo, espiral "bem fechada" e "finalize tudo que precisa dele, sem minha aprovação". No rpg_roblox, sem salvar por mim.

- **Roubo:** a mãe some na hora (Emboscada), corre a 31 studs/s (era 25), nada a 22, corta a frente do ladrão e só desiste se ele escapar. Se o ladrão morre, o ovo volta ao ninho.
- **Espiral:** corpo enrolado de verdade, com cabeça e patas para dentro (`Enrolar` `102639520206623`, `Espiral` `124502532301389`, `Desenrolar` `137461886576540`).
- **Do jogador:** o ovo choca no ninho do Pântano, no Refúgio, em 15 minutos; "Cobrir com musgo" adianta 1 minuto a cada 45 s; nasce com veneno; cresce aos poucos (Filhote, Jovem, Pré-adulto, Adulto, Ancião); carinho, descansar, roda, mochila; defende o dono; monta a partir do Adulto (anda, corre, nada, mordida e os três poderes).
- **Três padrões de cor oficiais:** Verde Pantanoso, Marrom Lamacento e Negro Musgo, sorteados no selvagem; o filhote puxa a mãe do ovo. As cores exatas são PROPOSTA (`Config.padroes`).
- **Sons e passos:** `ReplicatedStorage.Sons_Bichos` (só efeitos da biblioteca do Roblox). Volume provisório.

**Testado no Play:** tudo acima; formato de celular (iPhone 14 simulado: botões do lado direito, sem tapar o animal); **2 jogadores** (o outro vê cada golpe; sem PvP nada fere; com PvP a mordida tira vida e o Olhar petrifica; ninguém vê botões que não são seus).

**Falhas achadas ao gravar o vídeo e corrigidas (`Corpo.luau`, `IA.luau`):**
- barranco íngreme na beira do rio contava como parede e segurava a mãe por uns 7 s; agora ela sobe (árvore, pedra e construção continuam barrando);
- depois de passar do ladrão ela demorava 4 s para virar; agora vira 1,8 vez mais rápido durante a caça;
- ela podia escorregar para o fundo do lago e ficar presa lá; agora não entra no fundo sem motivo e, se cair, boia e nada para fora (5 s no teste);
- ao ser chamado, o Basilisco do jogador subia de 5 a 35 studs no ar por cerca de 2 s, porque pisava no próprio corpo; agora aparece direto no chão nas cinco idades.

**Não testado:** celular de verdade; sons ouvidos por uma pessoa.

**Fica para depois:** corpo próprio de filhote (feito depois, §21), armadura para ele, skins compradas, missões próprias, números com todos os animais juntos.

**Vídeo:** `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/basilisco2_2712.mp4`.

## 20. Pele lendária "Rei da Peçonha" (27/12/2026) — ENTREGUE, aguarda o usuário

Pedido: "So faltou a skin lendaria dk basilisco"; "Entao faga a skin, va fazendo outra coisa, enquanto nao posso". Segue as regras já decididas para as lendárias (skin extra com aura do elemento, só aparência, "Em breve"). Nome [PROVISÓRIO]. **No rpg_roblox, sem salvar.**

- **Visual:** escama verde-escura com desenho próprio, crista e cauda com brilho discreto, olhos amarelos, musgo mantido. Cor `70721256359069`, máscara de brilho `75518178069426` (gerador `build/m10_lendaria.py`). Texturas prontas em `ServerStorage.Basilisco_Pacote.Peles` (base e lendario).
- **Aura de veneno** (`Basilisco_Aura`): fraca parado, forte ao correr e nos poderes; some na Emboscada e quando ele cai; mais fraca para quem está montado; menos partículas no celular. Nada escorre.
- **Poderes só na lendária:** baforada verde na mordida e no Olhar, anéis na Espiral, nuvem ao sair da Emboscada. Dano, tempo e alcance iguais.
- **Trocar:** roda do animal → "Aparência", só no Refúgio e só com a pele conquistada; o servidor confere. Ninguém ganha a pele ainda: a forma de obter não foi decidida.
- **Testado no Play:** cinco idades; 5 selvagens sem a pele; troca na hora; caído sem aura; celular simulado (painel cabe, aura mais leve); aparência vista por quem não é o dono (simulado com 1 jogador). Custo da aura: 0,02 a 0,06 ms por quadro.
- **Corrigido no fim:** erro no `Basilisco_Efeitos` quando a idade ou a pele trocava muito rápido.
- **Não testado:** 2 jogadores de verdade com a pele (o teste abriu, mas a memória do PC caiu para 1,3 GB e foi encerrado); celular real.
- Volta: `ServerStorage.BasiliscoPele_ANTES_2712`. Vídeo: `review/rpg_2112/video/lendaria_leve.mp4`.

## 21. Corpos próprios de Filhote, Jovem e Pré-adulto (27/12/2026) — ENTREGUE, aguarda o usuário

Antes as idades eram o adulto encolhido. Agora cada uma tem corpo próprio, feito a partir da malha aprovada: mesmos ossos, movimentos e texturas, só as proporções mudam. Sem gastar crédito do Meshy. **No rpg_roblox, sem salvar.**

| Idade | Cabeça | Olhos | Crista | Fios de musgo | Cauda |
| --- | --- | --- | --- | --- | --- |
| Filhote | +42% | grandes | 36% da altura | 34% | 80% |
| Jovem | +22% | maiores | 60% | 58% | 90% |
| Pré-adulto | +9% | quase adulto | 82% | 80% | 96% |

- Gerador `build/m11_idades.py`; envios: Filhote `105225921143287`, Jovem `95615544708167`, Pré-adulto `124125667582385`; moldes em `ServerStorage.Basilisco_Pacote.Corpos`. `Jogador.luau` escolhe o molde da idade; se faltar, usa o adulto. Ancião continua o adulto um pouco maior.
- Tamanho no mundo, vida, dano e tempos não mudaram.
- **Testado no Play:** quatro idades na cor natural e cinco na lendária, patas no chão, andar atrás do dono, boca aberta (Filhote e Jovem), sem erro no console. **Não testado:** 2 jogadores, celular real.
- Volta: `ServerStorage.BasiliscoIdades_ANTES_2712.Jogador` (e apagar `Corpos`). Vídeo: `review/rpg_2112/video/idades_leve.mp4`.
- **2 jogadores (27/12, segunda tentativa): não feito.** A memória livre caiu de 12,5 para 0,9 GB com o Studio e o jogo do usuário abertos. Precisa do Studio recém-aberto e do Roblox do usuário fechado.
