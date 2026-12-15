# Speed Kids

Jogo 3D infantil da **Lazer & Sport** para TV Box (GPU Mali-450) em máquina de ficha, feito em **Godot 3.6 / GLES2**.

Corrida pelo mundo com 6 carros de corrida maluca. O jogador gira o volante, ultrapassa os rivais e chega em 1º.

- **Controle**: só a direção (volante / guidão / manche) e **um botão**.
- **O botão**: **Turbo** (carrega sozinho, até 3 guardados).
- **Coleta**: moedas de corrida (com estrela em relevo).
- **5 mundos**: Praia, Egito, Roma, Castelo, Japão.
- **Drift**: volante bem virado em velocidade solta fumaça dos pneus, vale moedas ("Drift! +2") e dá um turbinho no final.
- **Rampa de pirueta**: o carro salta e gira no ar ("Pirueta! +3").
- 6 carros para escolher: Flecha, Bólido, Foguete, Tubarão, Monstrão e Calhambeque.
- O piloto comemora as boas jogadas (olha para trás sorrindo e levanta os braços).
- **Tela própria deste jogo**: faixa quadriculada de corrida: cartões dos cenários embaixo, placar no alto.
- **Trilha própria**: rock de corrida (`musica.ogg`) e efeitos sonoros próprios (`som_*.wav`).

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

## Máquina de ficha (crédito)
- `MODO_FICHA := true` (no topo do script): o jogo só começa com crédito.
- O crédito entra pelas teclas **5**, **C**, **5 do teclado numérico** ou **F1**, ou pelo botão **Select** do joystick (`TECLAS_FICHA` / `JOY_FICHA`). Ligue o moedeiro/noteiro em uma dessas entradas.
- Com crédito, o jogador **vira o volante** para escolher o carro e depois o cenário, e confirma no botão. Se não apertar nada, o jogo confirma sozinho em `TEMPO_ESCOLHA` segundos (10).
- No fim da partida a tela de resultado volta sozinha para o menu.
- Para uso em casa (sem ficha): `MODO_FICHA := false`.

## Controle
- Direção: volante/joystick USB (eixo 0), setas ou A/D, D-pad do controle remoto, ou dedo/mouse. O veículo acelera sozinho.
- O botão: Enter/Espaço/OK do controle, teclas X, Z, Ctrl, Shift (`TECLAS_BOTAO`) ou os botões 0, 1, 2, 3, 5, 7 do joystick (`JOY_BOTAO`).
- A tela não mostra instrução do botão. Se quiser mostrar, mude `MOSTRAR_DICA_BOTAO` para `true`.
- **Não existe vida nem derrota.** Quando bate, o veículo só fica meio transparente e piscando por um instante (um susto) e perde ritmo; nenhum ponto é tirado. A fase é só **pontos + tempo**.
- Cada fase dura `TEMPO_FASE` segundos (50) e o relógio aparece na tela. A pista é montada no tamanho certo para esse tempo; se aumentar muito, a fase demora mais para carregar.

## Ajustes (topo do script)
| Constante | O que faz |
|---|---|
| `NITIDEZ_TOTAL` | `true` = desenha na resolução real da TV; `false` = 720p esticado (mais leve) |
| `CENARIO_CAPRICHADO` | `true` = cenário com formas arredondadas; `false` = mais leve |
| `VER_LONGE` | distância de visão |
| `SUAVIZAR` / `SUAVIZAR_FXAA` | anti-serrilhado (MSAA / FXAA): desligados por padrão, teste na sua TV Box |
| `CEU_SIMPLES` | céu de cor única, sem sol e sem o painel de nuvens |
| `MUSICA` / `VOLUME_MUSICA` | liga a trilha / volume em dB |

Como o jogo poupa a GPU: sem sombras em tempo real, luz por vértice, cenário fundido em blocos de 100 m (1 desenho por bloco), peças longe da pista com menos polígonos e as de perto (veículo, piloto, objetos) caprichadas. Se o FPS cair abaixo de 24, o jogo reduz sozinho a distância de visão.

## Estado dos testes
- Testado no Godot 3.6 em PC Linux com renderizador por software: abertura, crédito, escolha, os 5 mundos jogados do início ao fim por um piloto automático de teste e a tela final, sem erro de script.
- Exportação testada: o `.exe` e o `.apk` (depuração) foram gerados a partir deste projeto e o pacote exportado abriu com todas as artes. **O .exe não foi executado em Windows e o .apk não foi instalado em aparelho.**
- **Ainda não foi testado em uma TV Box Mali-450 real**, nem com moedeiro de verdade, e a trilha/efeitos foram gerados por síntese e **não foram ouvidos**: faça esses testes antes de vender e ajuste as constantes acima se precisar.

## Créditos
Fonte do jogo sob licença SIL Open Font License (Google Fonts). Trilha e efeitos: composição original gerada por síntese. Logo: Lazer & Sport.
