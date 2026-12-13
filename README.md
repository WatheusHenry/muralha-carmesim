# Muralha Carmesim — um roguelike de mahjong (Godot 4)

Monte mãos com peças de mahjong, multiplique pontos e vença rodadas cada vez mais
difíceis. A mesa e as peças são em **3D pixelado** (renderizadas em baixa resolução,
com filtro CRT). A interface fica nítida em cima disso. Tudo é desenhado por código.
O único arquivo externo é a fonte **Jersey 10** (licença OFL, em `assets/fonts/`).

![Rodada](screenshots/rodada.png)

## Como abrir
1. Instale o **Godot 4.3** ou mais novo (versão padrão, não precisa ser a .NET).
2. No Project Manager: **Importar** → selecione `project.godot`.
3. Aperte **F5**.

## Como se joga
- A muralha tem 108 peças (Círculos, Bambus e Caracteres, de 1 a 9, quatro de cada).
- Você recebe **8 peças**. Selecione **até 5** e jogue uma mão:

| Mão | Pontos × Multi | Como formar |
|---|---|---|
| Peça Solta | 5 × 1 | nada combina: só a peça mais alta conta |
| Par | 10 × 2 | 2 peças iguais |
| Dois Pares | 20 × 2 | 2 pares diferentes |
| Sequência | 30 × 3 | 3 números seguidos do mesmo naipe |
| Trinca | 35 × 3 | 3 peças iguais |
| Mão Pronta | 45 × 4 | uma Sequência + um Par |
| Casa Cheia | 50 × 4 | uma Trinca + um Par |
| Escada | 70 × 5 | 5 números seguidos do mesmo naipe |
| Quadra | 80 × 7 | 4 peças iguais |

- Pontuação = (Pontos da mão + número de cada peça que pontua) × Multi.
- Cada rodada dá **4 mãos** e **3 descartes**. Alcance a meta para vencer.
- **8 estágios × 3 rodadas** (Pequena, Grande e **Chefe**, que tem uma regra especial).
- Na **loja**: **Amuletos** (até 5, efeitos permanentes) e **Pergaminhos**
  (Manuais sobem o nível de uma mão; encantamentos dão Jade, Ouro, Fogo ou Pedra às peças).
- Dinheiro: recompensa da rodada + $1 por mão que sobrou + juros ($1 a cada $5, até $5).

### Para quem nunca jogou
- A primeira partida começa com um **tutorial** guiado pelo Mestre Bigode (pode
  repetir pelo menu).
- O **Livro de Mãos** mostra todas as mãos. As que você ainda não fez aparecem como `???`
  com uma dica, e são reveladas quando você as joga pela primeira vez.
- O jogo é **progressivo**: Amuletos raros e Chefes mais cruéis só aparecem em
  estágios mais altos, e dicas novas surgem quando cada sistema aparece pela primeira vez.

Atalhos: `Espaço`/`Enter` jogar · `X`/`D` descartar · botão direito limpa a seleção.

| | |
|---|---|
| ![Título](screenshots/titulo.png) | ![Tutorial](screenshots/tutorial.png) |
| ![Loja](screenshots/loja.png) | ![Livro de Mãos](screenshots/livro.png) |

## Estrutura
| Pasta / arquivo | O que faz |
|---|---|
| `scripts/core/` | Regras puras: `tile.gd` (peça), `hands.gd` (reconhece mãos, valores e níveis), `scoring.gd` (Pontos × Multi e passos da animação), `charms.gd` (Amuletos), `scrolls.gd` (Pergaminhos) |
| `scripts/autoload/` | `Run` (estado da partida, metas, chefes, loja), `Save` (progresso e recordes), `Sfx` (sons sintetizados), `Faces` (texturas das peças), `Tip` (tooltip) |
| `scripts/world/` | Mesa 3D (`table3d.gd`: câmera, luz, muralha) e peça 3D (`tile3d.gd`) |
| `scripts/ui/` | HUD, telas de rodada, loja e título, tutorial, Mestre Bigode, Livro de Mãos |
| `scripts/main.gd` | Monta a cena 3D pixelada, a interface e o filtro CRT, e troca as telas |
| `shaders/` | Feltro da mesa e filtro CRT |
| `tests/smoke_test.tscn` | Teste automático: valida as regras, joga o tutorial, a loja e algumas rodadas |

## Ampliando
- **Novo Amuleto:** adicione uma entrada em `Charms.DB` (com `tier` para definir em que
  estágio ele aparece) e o efeito em `Charms.on_tile()` ou `Charms.on_hand()`.
- **Novo Chefe:** adicione em `Run.BOSSES` e aplique a regra em `scoring.gd` ou `round_screen.gd`.
- **Balanceamento:** `STAGE_TARGETS`, `ROUND_FACTOR` e `ROUND_REWARD` em `run_state.gd`;
  valores das mãos em `Hands.DB`.

## Teste automático
```
godot --headless --path . res://tests/smoke_test.tscn
```
Com janela (ou Xvfb), `-- --shots=/pasta` salva capturas de cada etapa.
