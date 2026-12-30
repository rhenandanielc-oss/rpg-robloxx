# Arvore-Mae do Pantano solida (30/12, "Pode corrigir") - APROVADA pelo usuario ("Aprovo, pode salvar"), SALVA v1735; sem commit
Modelo: `Workspace.Pantano_Nebuloso.Pontos_Interesse.P7_Coracao_do_Pantano.Arvore_Mae_do_Pantano`. Versao anterior salva por ordem: 1732. Voltar: `ServerStorage.ArvoreMae_ANTES_SOLIDA_3012`.
- `Tronco` visivel: identico ao original (sem colisao, com consulta).
- `CascaPessoas`: copia invisivel do tronco e raizes com `PreciseConvexDecomposition` (erro medio 0,14 stud da aparencia; o modo Default errava ate 43), CanQuery desligado.
- `ObstaculoAnimais/Contorno` (4 cilindros, etiqueta `ColisorEscondido`, grupo `ObstaculoCamera`): so os animais respeitam. Liso de proposito.
- `SemSubir`: disco invisivel entre 27 e 30 de altura; sem ele a pessoa subia andando ate 59.
- `Colisor` antigo: desligado.

Testes: pessoa por 15 lados, 0 quadros dentro da madeira; altura maxima pulando 24 (chao 15); 30 saidas de vaos e 19 mergulhos, ninguem preso. Um caso a -32 veio do teste (soltava a pessoa dentro da terra; o terreno e macico). Urso montado: nao entra nem escala.
Licoes: malha com CanQuery ligado vira PISO para os animais (escalaram ate 37); blocos seguindo as raizes prenderam o urso (0 studs em 8 direcoes); `ApplyMesh` apaga a TextureID.
Limites: animal para ate ~5 studs antes da madeira em alguns lados; pontas de raiz alem do contorno, debaixo da agua, ainda sao atravessadas por animais. Urso de frente para tronco nem sempre sai na direcao oposta (12 s); sai virando de lado. Igual em outra arvore antiga (7820, -376).
Nao mexido: as outras arvores gigantes do Pantano com a mesma malha (so um cilindro no meio; raizes atravessaveis).
Nao testado: 2 jogadores, celular, Crocodilo e Basilisco nesta arvore.
Video: `review_arvore_mae/arvore_mae_solida.mp4` (fora do git). Codex: 1 e 4 parecem bons; 2 e 3 nao da para ver nos quadros.
