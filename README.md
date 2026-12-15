# Turbo Turminha (carro)

Jogo infantil 3D da Lazer e Sport para TV Box (Godot 3.6, GLES2, Mali-450).

Projeto Godot 3.6 pronto: abra o `project.godot`, aperte F5.
Todo o jogo está em **um único script** (`.gd`); a `Main.tscn` só tem um nó
`Spatial` com o script anexado. Cenário, veículos, HUD, sons e logo são
criados por código — não há texturas, modelos nem áudios para importar.

## Controle (só esquerda / direita)
Controle remoto da TV Box, D-pad, volante ou joystick USB (eixo X),
teclado (setas ou A/D) e toque/mouse. OK/Enter escolhe no menu; Voltar sai.

## Personalizar
- **Logo de verdade:** coloque `logo.png` (quadrado) na pasta do projeto.
- **Nome da marca:** constante `MARCA` no script.
- **Fonte:** coloque `fonte.ttf` na pasta do projeto (senão usa a Roboto do Android).
- **Mais leve:** `NITIDEZ_TOTAL := false` (renderiza em 720p), `CEU_SIMPLES := true`.
- **Anti-serrilhado:** `SUAVIZAR := true` liga MSAA 4x. Teste na TV Box; se a imagem falhar, volte para `false`.
- **Música:** `MUSICA := false` desliga a trilha gerada por código.

## Exportar para a TV Box
Projeto > Exportar > Android, arquitetura **armeabi-v7a**, renderizador GLES2
(já configurado). O `project.godot` já vem com sombreamento por vértice e
sem efeitos de pós-processamento.
