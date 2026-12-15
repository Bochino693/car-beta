# Speed Kids

Jogo 3D infantil da **Lazer & Sport** para TV Box (GPU Mali-450), feito em **Godot 3.6 / GLES2**.

Corrida pelo mundo: largue em 8º, ultrapasse os rivais, pegue moedas e turbos e desvie de cones e poças. **6 carros originais** (Flecha, Bólido, Foguete, Tubarão, Monstrão e Calhambeque) e 5 cenários (Praia, Egito, Roma, Castelo, Japão).

## Como abrir
1. Abra o Godot **3.6** → *Importar* → escolha o `project.godot` desta pasta.
2. Aguarde a importação das imagens (primeira vez) e aperte **F5**.
3. Para a TV Box: *Projeto → Exportar → Android* (modelos de exportação do Godot 3.6).

Todo o jogo está em um único script (`speed_kids.gd`). As imagens (logo, título, capa, miniaturas, texturas) e a fonte são opcionais: se algum arquivo faltar, o jogo desenha uma versão simples por código.

## Máquina de ficha (crédito)
- `MODO_FICHA := true` (no topo do script): o jogo só começa com crédito.
- O crédito entra pelas teclas **5**, **C**, **5 do teclado numérico** ou **F1**, ou pelo botão **Select** do joystick (`TECLAS_FICHA` / `JOY_FICHA`). Ligue o moedeiro/noteiro em uma dessas entradas.
- Com crédito: o jogador gira o volante para escolher o carro e depois o cenário. Se não apertar nada, o jogo confirma sozinho em `TEMPO_ESCOLHA` segundos (10). Botão OK/Enter confirma na hora.
- No fim da partida a tela de resultado volta sozinha para o menu.
- Para uso em casa (sem ficha): `MODO_FICHA := false`.

## Controle
Só a direção: volante/joystick USB (eixo 0), setas ou A/D, D-pad do controle remoto, ou dedo/mouse. O veículo acelera sozinho.

## Ajustes de desempenho (topo do script)
| Constante | O que faz |
|---|---|
| `NITIDEZ_TOTAL` | `true` = desenha na resolução real da TV; `false` = 720p esticado (mais leve) |
| `CENARIO_CAPRICHADO` | `true` = cenário com formas arredondadas; `false` = mais leve |
| `VER_LONGE` | distância de visão |
| `SUAVIZAR` / `SUAVIZAR_FXAA` | anti-serrilhado (MSAA / FXAA): desligados por padrão, teste na sua TV Box |
| `CEU_SIMPLES` | céu de cor única, sem o sol |

O jogo já reduz sozinho a distância de visão se o FPS cair abaixo de 24.

## Estado dos testes
Testado no Godot 3.6 em PC (renderizador por software): menu, crédito, corrida e tela final sem erros. **Ainda não foi testado em uma TV Box Mali-450 real** — faça esse teste antes de vender e ajuste as constantes acima se precisar.

## Créditos
Fonte do jogo sob licença SIL Open Font License (Google Fonts). Logo: Lazer & Sport.
