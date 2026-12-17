# Pacote do Crocodilo Primordial selvagem (mapa do jogo)

Lote "Crocodilo no mapa do jogo", 14/12/2026. A lista do lote foi aprovada pelo usuário ("Pode seguir").
Atualizado em 16/12/2026 com o que foi feito depois: selvagem discreto (fundo/boiando), "um de cada vez", mais agressivo, morde mais e agarra o jogador, apoio no chão ao morder em encosta, som de dor e barra de vida em luta. Os módulos dessas mudanças estão em `Crocodilo_Piloto`; o pacote ganhou `BarraVidaCrocodilo_Cliente` e o `SonsCrocodilo_Cliente` novo.
No place do Crocodilo (132737040932713), a pasta `ServerStorage.PACOTE_CrocodiloPrimordial` tem uma cópia de cada peça abaixo.

## O que faz
- **Crocodilos selvagens nos territórios do mapa.**
  - São 2 por marcador (decisão do usuário). O atributo `Populacao` no marcador muda esse número.
  - Cada crocodilo tem a sua pasta em `workspace.Fauna_CrocodiloPrimordial`, com o modelo e uma `Arena` vazia.
  - Cada um também recebe uma cópia própria dos módulos em `ServerStorage.CrocodiloMapa_Mods/<nome>`. Um não depende do outro.
- **Jogador como alvo, igual aos bonecos** (decisão do usuário):
  - em terra, o crocodilo avisa; quem recua não é mordido;
  - quem insiste é atacado;
  - na água, o crocodilo embosca sem avisar;
  - ele só reage a quem está dentro do território: raio do marcador + 10 studs.
- **Morte e volta.** O corpo fica 20 s, some e o crocodilo vai para o refúgio; isso já vinha do lote Morte. Depois de 180 s ele volta curado ao próprio território. É o mesmo crocodilo: nenhuma cópia nova é criada.
- **Sono.** Sem jogador a menos de 220 studs, o crocodilo dorme e a IA fica parada. Ele acorda quando alguém chega a menos de 180 studs.
- **Brigas com outras espécies (regra 19):** ficam para um lote depois (decisão do usuário).
- O jogador continua sem ganhar crocodilo ao entrar.

Números provisórios: corpo 20 s, volta 180 s, sono 220/180 studs, raio padrão 46 studs. Os tempos ficam em `C`, no topo de `CrocodiloMapa_Servidor`.

## Como instalar num place
1. **ServerStorage**
   - `Crocodilo_Piloto`: a pasta inteira, com `Animacoes` (cerca de 162 mil objetos). Ela não vai dentro do pacote para o place não dobrar de tamanho; traga do place do Crocodilo como está.
   - `CrocodiloPrimordial_Modelo`, que está no pacote. É o crocodilo sem sela nem assento.
2. **ServerScriptService:** `CrocodiloMapa_Servidor`, que está no pacote.
3. **StarterPlayer.StarterPlayerScripts:** `CrocodiloFX_Cliente`, `OlhosCrocodilo_Cliente`, `PatasNoChao_Cliente`, `SonsCrocodilo_Cliente`, `PreCargaAnimCrocodilo_Cliente`, `BarraVidaCrocodilo_Cliente` (barra só durante a luta; some 8 s depois do último golpe [PROVISÓRIO]).
4. **ReplicatedStorage:** `CrocodiloSons`, a pasta com o módulo `SonsCrocodilo`.
5. **Marcadores de território**, de um destes dois jeitos:
   - peças ou modelos chamados `TerritorioCrocodilo`, em qualquer lugar do workspace;
   - os filhos da pasta `Territorios` dentro de `.../Habitats/Crocodilo_Primordial`, que é o formato do Pântano Nebuloso no rpg_roblox.
   - Atributos opcionais: `Raio` (studs) e `Populacao`. Ponha o marcador no meio da água do território.

**Não instale** o crocodilo de teste nem as peças dele:
- `Teste_Crocodilo`;
- os scripts de montaria, painel, roda, religar, soltar aliado e vibração;
- `EspadaTeste_Servidor` (arma provisória só para testar o dano no place do Crocodilo).

Esses scripts são do crocodilo de jogador, e o jogador não ganha crocodilo neste lote.

## Golpe vindo do servidor
Para causar dano, outro script do servidor usa:
```lua
ServerStorage.CrocodiloMapa_Mods["<nome do crocodilo>"].ReceberGolpe:Fire(dano, ponto, passiva, opcoes)
```
É a mesma conta de dano e morte do crocodilo (`receberGolpe`). O cliente não alcança esse evento. Passe `opcoes = {de = jogador.Name, agressor = personagem}` para o crocodilo revidar em quem bateu. As armas do jogo ainda não existem; no place do Crocodilo a `EspadaTeste_Servidor` mostra como chamar (servidor confere alcance e intervalo).

## Testes feitos (place do Crocodilo, 14/12)
| Teste | Resultado |
|---|---|
| Crocodilos independentes | 4 crocodilos em 2 territórios patrulham cada um por si; o que estava longe dormiu |
| Aviso em terra | os 2 do lago avisaram; o jogador recuou; eles se acalmaram; vida continuou 100 |
| Quem insiste | foi atacado: emboscada na água, sem aviso |
| Pegada na água | numa rodada, pegou o jogador pelo braço e deu mordida; vida foi de 100 a 82 |
| Morte e volta | `ReceberGolpe` com 99999: caiu, o corpo sumiu, voltou curado 179,5 s depois a cerca de 6 studs do centro do território |
| Servidor com 22 crocodilos | dormindo: 0,8–0,96 ms por quadro; 21 acordados: 2,5 ms; 60 quadros/s nos dois |
| Jogador perto de 21 acordados | CPU de render 4,5 ms (longe de todos: 4,2 ms); sons 0,35 ms por quadro (longe: 0,05) |
| Cópia limpa | sem `Teste_Crocodilo` e com os scripts de fora do pacote desligados: 4 crocodilos sem erro no servidor e no jogador; sons 36/36 carregados e tocando (água, lama, estalo); olhos animados |

## Para voltar atrás
- Desligue `CrocodiloMapa_Servidor` (`Enabled = false`) e apague `workspace.Fauna_CrocodiloPrimordial`.
- Versões anteriores dos scripts:
  - neste repositório, em `studio/versao_antes_mapa_1412/`;
  - no Studio, em `ServerStorage.Crocodilo_ANTES_Mapa_1412`.
