# Speed Kids

Jogo 3D infantil da **Lazer & Sport** para máquina de ficha com TV Box (GPU Mali-450), feito em **Godot 3.6 / GLES2**. Também exporta para Windows (.exe).

Corrida pelo mundo: o carro larga em 8º e a criança só vira o volante para ultrapassar todo mundo e chegar em 1º.

- **Controle**: só a direção (volante / guidão / manche) e **um botão**.
- **O botão**: **Turbo** (o carro dá uma arrancada com chamas no escapamento).
- **Coleta**: moedas douradas.
- **Escolha**: com crédito, a criança escolhe **menino ou menina**, depois o **veículo** e depois o **mundo**, sempre virando a direção e confirmando no botão.
- **Veículos**: Flecha (vermelho e branco com o dardo da Lazer & Sport no lugar do número), Bólido, Foguete, Tubarão, Monstrão, Calhambeque.
- **5 mundos** (nenhum se repete entre os 4 jogos):
  - **Praia**: farol, quiosques, pranchas de surfe, salva-vidas, guarda-sóis e gaivotas.
  - **Egito**: pirâmides, esfinge, faraó, camelos, obeliscos e o falcão de Hórus voando acima de todos, o espírito que está sobre os homens.
  - **Roma**: coliseu, templos, aquedutos, estátuas, fontes e pombos.
  - **Castelo**: castelo medieval, cavaleiros, moinhos, ovelhas e um dragão no céu.
  - **Japão**: pagodes, cerejeiras, portais torii, Monte Fuji e garças (o único mundo japonês dos 4 jogos).
- Drift nas curvas e pirueta nas rampas; cones e poças atrapalham.
- Rivais na pista: a posição aparece no card ("3º de 8").
- **Sem vida e sem derrota**: ao bater, o veículo fica meio transparente e piscando por um instante (um susto) e perde ritmo. A partida é só **pontos + tempo**.
- O piloto comemora as boas jogadas (sorri e levanta os braços).
- **Placar deste jogo**: cards inclinados de corrida com faixa vermelha e xadrez; barra do percurso com carrinho e bandeira quadriculada. Os números brilham quando mudam e o relógio pisca nos últimos 10 segundos.
- Telas com vida: partículas temáticas no menu, no carregamento e no resultado.
- Trilha própria (`musica.ogg`), efeitos (`som_*.wav`) e som de motor próprio (`som_motor.wav`).

## Como abrir
1. Abra o Godot **3.6** → *Importar* → escolha o `project.godot` desta pasta.
2. Aguarde a importação das imagens e sons (primeira vez) e aperte **F5**.

Todo o jogo está em um único script (`speed_kids.gd`), sem cenas prontas: o `Main.tscn` é só um nó vazio com o script.
As imagens, a fonte e os sons são opcionais: se algum arquivo faltar, o jogo usa uma versão simples feita por código.

## Exportar: APK (TV Box) e EXE (Windows)
O projeto já vem com o `export_presets.cfg` pronto, com dois perfis:

| Perfil | Saída | Detalhes |
|---|---|---|
| **Android (TV Box Mali-450)** | `build/speed_kids.apk` | ARM 32 bits (armeabi-v7a) + ARM 64 bits, OpenGL ES 2.0, tela cheia imersiva, Android 4.4 ou mais novo |
| **Windows Desktop** | `build/speed_kids.exe` | 64 bits, um arquivo só (o pacote do jogo vai embutido no .exe) |

Passo a passo no Godot 3.6:
1. *Editor → Gerenciar Modelos de Exportação* → baixe os modelos da versão 3.6.
2. Só para o APK: instale o **Android SDK** (platform-tools + build-tools) e um **JDK**; em *Editor → Configurações do Editor → Exportar → Android* aponte a pasta do SDK e o keystore de depuração.
3. *Projeto → Exportar* → escolha o perfil → **Exportar Projeto**.

Pela linha de comando:

```
godot --no-window --export "Windows Desktop" build/speed_kids.exe
godot --no-window --export-debug "Android (TV Box Mali-450)" build/speed_kids.apk
```

Para vender/instalar em definitivo, crie o **seu keystore de release** e preencha em *Exportar → Android → Keystore → Release* (não suba o keystore para o GitHub; o `.gitignore` já barra `*.keystore`).
Em caixas com a tela inicial "Android TV", um APK comum pode não aparecer na fileira principal: abra pela lista de aplicativos ou configure para iniciar sozinho.

## Ícones
- `icon.png` (256) é o ícone da janela e do projeto; `icone_192.png` é o ícone do APK; `icone_frente.png` + `icone_fundo.png` formam o ícone adaptativo do Android 8+.
- O `.exe` exportado pelo Godot 3.6 sai com o ícone padrão do Godot (trocar exige rcedit + wine). Os `.exe` prontos desta entrega já vêm com o ícone do jogo gravado (16 a 256 px).

## Máquina de ficha (crédito)
- `MODO_FICHA := true`: o jogo só começa com crédito.
- O crédito entra pelas teclas **5**, **C**, **5 do teclado numérico** ou **F1**, ou pelo botão **Select** do joystick. Ligue o moedeiro/noteiro em uma dessas entradas.
- Se a criança não apertar nada, cada escolha confirma sozinha em `TEMPO_ESCOLHA` segundos.
- No fim da partida a tela de resultado volta sozinha para o menu.

## Controle
- Direção: volante/joystick USB (eixo 0), setas ou A/D, D-pad do controle remoto, ou dedo/mouse. O veículo acelera sozinho.
- O botão: Enter/Espaço/OK do controle, teclas X, Z, Ctrl, Shift ou os botões 0, 1, 2, 3, 5, 7 do joystick.

## Configurações (no topo do script)
| Constante | Padrão | O que faz |
|---|---|---|
| `MODO_FICHA` | `true` | só joga com crédito (máquina). `false` = jogo livre, para uso em casa |
| `TEMPO_FASE` | `180.0` | duração de cada partida em segundos (180 = 3 min). A pista é montada no tamanho certo |
| `VOLTAS` | `0` | voltas no circuito por partida; 0 = automático (uma volta a cada ~50 s) |
| `TEMPO_ESCOLHA` | `10.0` | segundos em cada tela de escolha; depois confirma sozinho |
| `TECLAS_FICHA` / `JOY_FICHA` | 5, C, 5 numérico, F1 / Select | entradas que contam crédito (ligue o moedeiro/noteiro numa delas) |
| `TECLAS_BOTAO` / `JOY_BOTAO` | X, Z, Ctrl, Shift / 0,1,2,3,5,7 | o que vale como "o botão" (além de Enter/Espaço/OK) |
| `MOSTRAR_DICA_BOTAO` | `false` | `true` escreve a função do botão na tela |
| `MUSICA` / `VOLUME_MUSICA` | `true` / `-7.0` | trilha sonora e volume em dB |
| `MOTOR` / `VOLUME_MOTOR` | `true` / `-13.0` | som do motor (cada jogo tem o seu) e volume em dB |
| `BICHOS` | `true` | bichos animados no céu e na água |
| `DETALHE_PERTO` | `150.0` | metros à frente em que os enfeites pequenos aparecem (menos = mais leve) |
| `VER_LONGE` | `250.0` | alcance da câmera / começo da neblina |
| `NITIDEZ_TOTAL` | `true` | desenha na resolução real da TV (sem pixelado); `false` = 720p esticado, mais leve |
| `SUAVIZAR_FXAA` / `SUAVIZAR` | `false` | anti-serrilhado FXAA / MSAA 4x: teste na sua TV box antes de ligar |
| `CENARIO_CAPRICHADO` | `true` | cenário com formas arredondadas; `false` = mais leve |
| `CEU_SIMPLES` | `false` | céu de cor única (ainda mais leve) |

## Desempenho na Mali-450
- O cenário é montado em blocos de 100 m (um desenho por bloco) e **só o que está perto da câmera é desenhado**; os enfeites pequenos só aparecem nos últimos `DETALHE_PERTO` metros.
- Peças de fundo (montanhas, florestas, cidades distantes) usam versões mais simples: não se vê de perto, então não gastam polígono.
- Veículos, pilotos e bichos ficam com a malha mais caprichada (são o que a criança olha).
- Se o FPS cair abaixo de 24 por alguns segundos, o jogo diminui sozinho o alcance da visão para não travar.
- Os cards do placar, a barra do percurso e as partículas das telas são desenhados em vetor (nítidos em 720p e 1080p, sem imagem pixelada).
