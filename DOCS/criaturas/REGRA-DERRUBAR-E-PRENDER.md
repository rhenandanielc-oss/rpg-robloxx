# Regra: derrubar, prender, bloquear e desviar (pedido do usuário, 25/12/2026)

Vale para todos os animais contra um jogador **a pé**. Código: `DOCS/equipamentos/src` (`Poderes.luau`, `Queda.luau`, `Config.luau` → `C.queda` e `C.dash`, servidor `Armas_Servidor`). Todos os números são **provisórios**.

| Tipo de ataque | Sem defesa | Bloqueio comum | Bloqueio perfeito | Dash |
|---|---|---|---|---|
| **Investida** (derruba) | joga para trás e cai com o corpo mole | **cai do mesmo jeito**, com menos dano | não cai, sem dano | desvia. Se o animal continuar correndo e alcançar depois do instante livre, derruba |
| **Prende** (agarrão e parecidos) | é agarrado | **é agarrado** | não é agarrado; no Crocodilo, ele fica 1,5 s aberto | escapa |
| **Normal** (mordida, garra, salto, sopro) | dano | menos dano | sem dano; o inimigo fica aberto | sem dano |

- **Tempo no chão:** 5 s sem armadura; cada uma das 5 peças tira 0,4 s; com as cinco, 3 s. Depois de levantar, 4 s sem poder ser derrubado de novo. Caído, continua podendo levar dano.
- **Arco** também bloqueia, inclusive o perfeito. O bloqueio é de frente.
- **Dash:** gasta 30 de 100 de stamina, anda cerca de 11 studs em 0,3 s e desvia nesse tempo. Não funciona caído, nadando, sentado ou montado. Agilidade encurta a espera e aumenta a distância, mas só terá efeito quando os pontos de atributo existirem.
- **PvP:** a investida do animal de outro jogador derruba igual. O agarrão do Crocodilo contra jogador continua curto (regra oficial).

## Cada poder
D = derruba, P = prende, N = normal, — = não bate.

| Animal | Poderes | No rpg_roblox |
|---|---|---|
| Lobo Ancestral | **Investida D**; Salto Predatório N; Uivo —; Instinto de Caça — | sim, testado |
| Crocodilo Primordial | **Mordida de Agarrão P**; **Emboscada P**; Cauda de Maré N; Submersão — | sim, testado |
| Lobo Ártico | **Avalanche D**; Cometa Glacial N; Uivo Boreal — | sim, testado (28/12) |
| Urso Silvestre | **Carga Selvagem D**; Golpe Colossal N; Rugido Protetor —; Fortaleza Viva — | sim, testado (28/12) |
| Basilisco | **Olhar Petrificante: só escapa virando as costas** (ou saindo da vista); dash e bloqueio perfeito não salvam (decisão do usuário, 26/12); Mordida Tóxica N; Emboscada N; Espiral Defensiva — | em teste (26/12) |
| Dragão das Montanhas | **Arremetida Dracônica D**; Sopro N; Tempestade de Asas N; Coração Infernal N | sim (26/12); parte testada |
| Dragão Glacial | **Congelar (Frostbite cheio) P**; Sopro N; Rajadas N; Zero Absoluto N; Nevasca N | sim (26/12); parte testada |
| Dragão Sombrio | **Correntes da Noite P**; Sopro Umbral N; Eclipse N; Passo Sombrio — | sim (26/12); parte testada |
| Wyvern | **Rasante Predatório D**; Ferrão Venenoso N; Sopro N; Lâmina de Vento N | sim, testado (28/12) |
| Leão Solar | Salto Solar N; Garra Circular N; Rugido de Comando —; Foco do Predador — | sim, testado (27/12) |
| Búfalo Colossal | **Carga de Chifres D**; Pisoteio Sísmico N; Guarda da Manada —; Ímpeto Selvagem — | sim, testado (27/12) |
| Escorpião Colossal | **Pinças Esmagadoras P**; Ferrão Perfurante N; Nuvem de Areia N; Escavação — | sim, testado (27/12) |
| Lagarto Cristalino | Golpe de Cauda N; Disparo Prismático N; Escamas —; Escalada — | sim, testado (28/12) |
| Serpente Marinha | **Espiral Aquática P**; **Investida Submersa D**; Mordida Profunda N; Correnteza N | sim, testado (28/12) |
| Leviatã Jovem | **Mergulho Abissal D**; Onda Titânica N; Rugido Oceânico N; Ruptura das Marés N | sim, testado (28/12) |
| Cérbero Sombrio | **Investida Sombria D**; Sol Infernal N; Fúria das Três Cabeças —; Rugido Infernal — | sim, testado (28/12) |

Em aberto para o usuário: os **saltos** (Salto Predatório e Salto Solar) não derrubam. O pedido falou em investida.

## Como ligar um animal novo
1. **Investida:** durante a corrida, o modelo do animal tem o atributo `EmAtaque` com o nome da tabela em `Poderes.luau` (ex.: `Arremetida`). O dano que chegar nesse tempo já derruba. Nada mais no script do animal.
2. **Continuar correndo quando a pessoa desvia:** no ponto em que a investida confere quem atingiu, pular quem tem `EsquivaAte` maior que `workspace:GetServerTimeNow()` (é a linha posta no Lobo).
3. **Prende:** antes de segurar, o servidor pergunta `ServerStorage.Golpe_Especial:Invoke(jogador, "prende", modeloDoAnimal, segundosDesdeQueAbocanhou)`. Resposta `"esquivou"` ou `"perfeito"` = não segura. `nil` = segura.
4. Poder novo ou nome diferente: acrescentar em `Poderes.luau`.

## Acréscimos de 26/12
- **Costas de dragão selvagem:** quem sobe é sacudido em 1,2 s e derrubado (bloqueio perfeito ou dash livram).
- **Agarrão em animal:** o Crocodilo prende lobos pequenos (Filhote e Jovem) por 4 de vida por segundo; o adulto só leva mordida (decisão do usuário: "Só lobos pequenos"). O animal preso expõe `SerPreso(modelo, "pode" | segundos | 0)`.
- **Armas:** todo animal que pode ser ferido expõe `ReceberDano(valor, elemento, modeloQueBateu)`.

## Agarrão por tamanho: regra única (pedida pelo usuário em 29/12/2026, "Pode criar"; aprovada e salva na v1696)
Contra pessoa a pé nada mudou: só bloqueio perfeito ou dash livram. Entre animais, todos os agarrões usam `ServerScriptService.AgarraoPorTamanho` (fonte em `DOCS/agarrao/src`). O tamanho é o do corpo inteiro do alvo dividido pelo do atacante.

| Alvo | Razão (provisória) | O que acontece |
|---|---|---|
| Bem menor | até 0,65 | preso o tempo todo |
| Parecido | até 1,25 | preso por 60% do tempo |
| Maior | até 1,9 | não fica preso; anda a 40% da velocidade |
| Colossal | acima de 1,9 | não é preso nem fica lento |

- Vale para: Crocodilo (Mordida de Agarrão; maior só leva mordida), Escorpião (Pinças), Serpente (Espiral), Dragão Sombrio (Correntes), Dragão Glacial (congelar).
- Exceção mantida (decisão do usuário, 21/12): Filhote e Jovem do Lobo Ancestral continuam presos pela boca do Crocodilo como antes.
- O animal preso ainda vira o corpo e revida. A boca do Crocodilo acompanha o corpo preso.
- Correção do registro anterior: as Correntes e o congelar não prendiam animais comuns; só afetavam pessoas e outros dragões. Agora seguem a regra.
- Detalhes, medidas e como voltar atrás: `DOCS/agarrao/LEIA-ME.md`.
- **Corrigido 29/12:** depois do ajuste de tamanhos, Leão e Búfalo adultos caíam em "médio" no atributo `Porte`. Limite: Leão 0,85 e Búfalo 0,87 (era 0,94). Backup `ServerStorage.Porte_ANTES_2912`.
