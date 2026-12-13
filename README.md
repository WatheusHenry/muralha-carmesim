# Muralha Carmesim — um mahjong roguelike (Godot 4)

Protótipo jogável com visual pixel art + filtro CRT. Tudo é desenhado por código
(peças, amuletos, mesa). O único arquivo externo é a fonte VT323 (licença OFL).

## Como abrir
1. Instale o **Godot 4.3** ou mais novo (versão padrão, não precisa ser a .NET).
2. No Project Manager: **Importar** → selecione `project.godot`.
3. Aperte **F5**.

## Como se joga
- A mão tem 13 peças. Selecione até 4 e **jogue** uma combinação:
  Par, Sequência (3 seguidas do mesmo naipe), Trinca ou Quadra.
- Pontuação = **Pontos × Multi**. Base da combinação + valor de cada peça + Amuletos.
- **Descartar** troca as peças selecionadas por novas da muralha.
- 4 combinações + 1 par na mesa = **MAHJONG** (x3 Multi e +$5).
- 8 estágios × 3 rodadas. A 3ª rodada de cada estágio tem um **Chefe** com uma regra.
- Entre rodadas, a **loja**: Amuletos (até 5, efeitos permanentes) e Pergaminhos
  (sobem o nível das combinações, encantam peças ou removem naipes da muralha).

Atalhos: `Espaço` jogar · `X` descartar · `S` ordenar · botão direito limpa a seleção.

## Estrutura
| Arquivo | O que faz |
|---|---|
| `scripts/run_state.gd` | Autoload `Run`: dinheiro, muralha, amuletos, estágio, metas e chefes |
| `scripts/mtile.gd` | Dados de uma peça (naipe, número, encantamento) |
| `scripts/melds.gd` | Reconhece combinações e guarda valores base e níveis |
| `scripts/scoring.gd` | Calcula Pontos × Multi e gera os passos da animação |
| `scripts/charms.gd` | Lista de Amuletos e seus efeitos |
| `scripts/scrolls.gd` | Lista de Pergaminhos da loja |
| `scripts/round_screen.gd` | Tela da rodada (mão, mesa, botões, fim da rodada) |
| `scripts/shop_screen.gd` | Tela da loja |
| `scripts/tile_view.gd` | Desenho da peça (procedural) |
| `scripts/main.gd` | Fundo animado, filtro CRT e troca de telas |
| `shaders/` | Fundo com manchas e filtro CRT |
| `tests/smoke_test.tscn` | Teste automático que valida regras e joga sozinho |

## Ampliando
- **Novo Amuleto:** adicione uma entrada em `Charms.DB` e um `match` em `Charms.apply()`.
- **Novo Chefe:** adicione em `Run.BOSSES` e verifique o id onde a regra se aplica
  (`run_state.gd` para mão/jogadas, `scoring.gd` para pontuação, `round_screen.gd` para bloqueios).
- **Balanceamento:** `STAGE_TARGETS`, `base_plays`, `base_discards` e `base_hand_size` em `run_state.gd`;
  valores das combinações em `melds.gd`.

## Teste automático
```
godot --headless --path . res://tests/smoke_test.tscn
```
