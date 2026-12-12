# Roda de ações dos animais do jogador (padrão comum)

Decisão do usuário em 11/12/2026, no chat "Floresta — Lobo Ancestral". Ele gostou da roda do Lobo e pediu o mesmo tipo de menu "em todos os animais, mudando conforme o animal". Os ícones do Lobo ficaram "muito grandes" e foram reduzidos.

## O que foi decidido
- **Quem tem roda:** todos os animais do jogador, os domesticáveis montáveis. A fauna selvagem de recurso não tem dono e não abre menu.
- **O que muda por animal:** a moldura, isto é, o material do disco, do aro e da placa, conforme o bioma ou elemento, e os ícones das ações daquele animal.
- **Construção:** um módulo comum só, `MenuRodaAnimal`. Cada animal informa apenas as suas ações, ícones e tema.
- **Quem faz:** o chat de cada criatura, a partir de um pedido em `DOCS/pedidos/`. O usuário aprova o lote lá.

## Arquivos
- `BLENDER/Criaturas/_Comum/menu_roda/MenuRodaAnimal.luau`: o módulo. No place, vai em `ReplicatedStorage.Comum.MenuRodaAnimal`. Fica fora do `src/` do jogo principal até o usuário decidir integrar.
- `BLENDER/Criaturas/_Comum/menu_roda/desenhar_roda.py`: gerador dos medalhões e da placa por tema.
  - `python desenhar_roda.py` gera a prévia de todos os temas em `previa/folha_temas.png`.
  - `python desenhar_roda.py <tema> <pasta>` gera os PNGs de um tema.
- Exemplo de uso: o bloco da roda em `BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/LoboKit_Cliente.luau`.

## Como o módulo funciona
- **Abrir:** o dono toca ou clica no corpo do próprio animal. O primeiro objeto que o raio da câmera atinge precisa ser o animal. A tecla de atalho é opcional, só no PC.
- **Fechar:** tocar fora fecha, e também o botão Fechar.
- **Arco:** os medalhões ficam em arco por cima do animal, de 205° a 335°. O raio é de 70 px em tela baixa e 84 px em tela alta.
- **Medalhão:** 44 px, com a plaquinha de nome (64×18) em fonte Fantasy 12. A roda abre crescendo, e o ícone afunda quando é tocado.
- **Sempre cabe na tela:** em tela estreita a roda encolhe e nunca dá erro. Isso foi testado com áreas de 270×480, 200×300, 140×140 e 733×333.
- **Regras:** a roda não decide regra de jogo. Cada ação chama o código do próprio animal, e o servidor do animal valida tudo.
- **Estados e ações:** cada animal define os seus. O Lobo tem:
  - de pé: Montar, Descansar/Levantar e Fechar;
  - caído: Refúgio, Poção (apagada e sem reação enquanto não houver poção) e Fechar;
  - no refúgio: não abre (o Chamar fica na mochila de animais).

## Temas propostos (provisórios; cada chat confirma o seu com o usuário antes de publicar)
| Animal | Tema no gerador | Material |
|---|---|---|
| Lobo Ancestral | `lobo` (**aprovado como base**) | madeira escura + aro de ferro envelhecido |
| Dragão das Montanhas (Fogo) | `fogo` | pedra vulcânica com rachaduras de brasa + ferro enferrujado |
| Dragão Glacial | `glacial` | gelo/pedra azul + prata |
| Dragão Sombrio | `sombrio` | obsidiana com veios roxos + ferro escuro |
| Wyvern | `wyvern` | ardósia + bronze esverdeado |
| Urso Silvestre | `urso` | madeira clara + aro de couro/ferro escuro |
| Crocodilo Primordial | `crocodilo` | escamas verdes úmidas + bronze com azinhavre |
| Leão Solar | `leao` | arenito + ouro |
| Búfalo Colossal | `bufalo` | couro + aro de chifre/osso |
| Cérbero Sombrio | `cerbero` | basalto com brasas vermelhas + ferro rubro |
| Lobo Ártico | sugestão: variação do `glacial` (gelo + madeira clara) | a definir com o usuário |

Os outros domesticáveis (Basilisco, Escorpião Colossal, Lagarto Cristalino, Serpente Marinha e Leviatã Jovem) entram quando forem produzidos.

## Cuidados para cada chat
- Publicar imagens exige autorização do usuário, que costuma vir junto com a lista do lote.
- Ícones de cada animal ficam na pasta da criatura (gerados com `desenhar_roda.py <tema> <pasta>`). Mudar o gerador comum também é arquivo compartilhado.
- Mudar o `MenuRodaAnimal.luau` afeta todas as criaturas, porque é um arquivo compartilhado. Para mudar algo nele, combine antes com o usuário. Para necessidades de um animal só, use as opções do módulo (`ignorar`, `porQuadro`, `aoAbrir` e `manterAberta`).
- Os testes de toque no emulador do Studio têm um desvio de −59 px em X: some 59 ao alvo.
- Se a ação do animal não existir no servidor dele, não invente regra. Deixe o botão de fora ou apagado e pergunte ao usuário.

## Painel "Meus animais" e poção apagada (decisões do usuário, 12/12/2026; piloto no Lobo Ancestral)
- **Sem botão de chamar na tela e sem avisos.** Um ícone discreto de pata no canto abre o painel "Meus animais", com um cartão por animal do jogador: retrato, nome, lugar (Com você / No mundo / No refúgio) e estado (Caído / Descansando).
- **O Chamar fica no cartão.** Ele só aparece quando o animal pode ser chamado. Enquanto espera, fica apagado, com um anel de contas que enche sem texto; cheio, mostra "Chamar".
- Módulo: `BLENDER/Criaturas/_Comum/menu_animais/PainelMeusAnimais.luau`, que no place vai em `ReplicatedStorage.Comum.PainelMeusAnimais`. Cada animal se registra com `Painel.registrar{ id, nome, modelo, lugar, estado, chamar = {visivel, progresso, acao} }`. O servidor do animal continua decidindo tudo.
- **Na roda, um botão apagado (ex.: poção sem estoque) não reage:** não afunda, não age e não mostra aviso.
- "Fazenda" não existe neste RPG: o lugar dos animais é o **refúgio** (RPG_01).
- Mudar esses módulos afeta todos os animais e precisa do usuário.
- **Mochila de animais (12/12/2026, lote do Lobo; decisões do usuário).** O painel virou uma mochila em grade:
  - em cima, **"Ao seu lado"**, com os espaços **Guardião** (o animal que luta) e **Ajudante** (o de suporte, que não luta), conforme a regra oficial de 1 + 1;
  - embaixo, a grade do **Refúgio**, com os animais guardados (8 quadrados, número provisório);
  - cada animal escolhe o seu espaço com `espaco = "guardiao" | "ajudante" | "refugio"`;
  - trocar animais entre os espaços ainda não existe: é regra oficial pendente e fica para um pedido próprio.

