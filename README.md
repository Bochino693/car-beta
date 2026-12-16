# Speed Kids

Jogo 3D infantil da **Lazer & Sport** para TV Box (GPU Mali-450) em máquina de ficha, feito em **Godot 3.6 / GLES2**.

Corrida pelo mundo contra 7 rivais com 7 carros de corrida maluca. O jogador gira o volante, ultrapassa todo mundo e tenta chegar em 1º.

- **Controle**: só a direção (volante / guidão / manche) e **um botão**.
- **O botão**: **Turbo** (carrega sozinho, até 3 guardados).
- **Coleta**: moedas de corrida (com estrela em relevo).
- **5 mundos**: Praia, Egito, Roma, Castelo, Japão.
- **Posições na corrida**: ultrapassar sobe de posição ("Subiu para 3º!"); bater faz os rivais passarem ("Caiu para 5º!").
- **Drift**: volante bem virado em velocidade solta fumaça dos pneus e vale moedas; **rampa de pirueta**: o carro salta e gira no ar.
- 7 carros, todos com desenho próprio: **Speed** (carro-bala vermelho com barbatana e o dardo colorido da Lazer & Sport), **Motor X** (monoposto verde-limão de rodas expostas com o dardo em preto), Bólido, Foguete, Tubarão, Monstrão e Calhambeque.
- **Obstáculos**: cone, poça e batida em rival fazem perder velocidade, deixam o carro meio transparente e cada um tem o seu som.
- **Efeitos próprios**: moedas douradas girando e labaredas ao pegar moedas e nas manobras.
- **Pódio no final**: os 3 primeiros sobem nos degraus de ouro, prata e bronze, com troféu girando, chafariz de faíscas e fogos.
- O piloto comemora só as jogadas boas, cada vez de um jeito (soco no ar, braços em V, aceno, dancinha, olhar para trás sorrindo). Quando bate, faz cara de "ai!".
- **Tela própria deste jogo**: faixa quadriculada de corrida: cartões dos cenários embaixo, placar no alto.
- **Som**: trilha própria (rock de corrida), motor próprio, efeitos e **som de ambiente de cada cenário** (`ambiente_N.ogg`: ondas, vento, pássaros, pinguins, grilos, cidade neon...).

## Como funciona na máquina
1. Tela de abertura com o logo da Lazer & Sport. No **modo livre** (padrão) já vai para a escolha; no **modo ficha** pede o crédito.
2. **Quem vai pilotar?** menino ou menina.
3. Escolha do **carro**: as miniaturas de todos ficam lado a lado, o volante passa de uma para outra e o botão confirma (o modelo grande gira na vitrine).
4. Escolha do **cenário**: a tela mostra a foto grande do cenário, com zoom lento, o nome, uma frase e o som daquele lugar.
5. Partida de **3 minutos** (`TEMPO_FASE`), sem vidas: só pontos e tempo. Bater só deixa o veículo meio transparente por um instante.
6. **Festa de chegada** própria do jogo e depois o resultado com estrelas. No modo livre o volante escolhe *Menu / De novo / Próxima* e o botão confirma; no modo ficha volta sozinho para o menu.

Se a criança não apertar nada, cada escolha confirma sozinha em `TEMPO_ESCOLHA` segundos (10).

## Arquivos prontos (pasta de downloads)
| Arquivo | Para quê |
|---|---|
| `SpeedKids.exe` | Windows 64 bits, um arquivo só, abre em **tela cheia** (F11 alterna), com o ícone do jogo |
| `SpeedKids.apk` | TV Box: aparece na lista de apps e também no início das caixas com **Android TV** |
| `SpeedKids_quiosque.apk` | TV Box em **modo quiosque**: o jogo vira a tela inicial da caixa (ligou, abriu o jogo) |

### Modo quiosque (TV Box abre direto no jogo)
O Android não deixa um app abrir sozinho só por ter sido instalado; o jeito certo é o jogo ser a **tela inicial**:
1. Instale o `SpeedKids_quiosque.apk` (no lugar do APK comum, não os dois).
2. Aperte a tecla **Home/Início** do controle remoto: a caixa pergunta qual tela inicial usar → escolha **Speed Kids** → **Sempre**.
3. Pronto: ao ligar a TV Box o jogo abre sozinho, em tela cheia imersiva, e a tecla Home volta para o jogo.

Para manutenção: no menu, aperte **Voltar/Esc 3 vezes em 2 segundos** para fechar o jogo. Para desfazer o quiosque: *Configurações → Apps → Speed Kids → Abrir por padrão → Limpar padrões*, ou pelo cabo: `adb uninstall br.com.lazersport.speedkids`.
Os APKs são assinados com chave de **depuração** (para instalar direto na caixa). Para vender em loja, gere a sua chave de release (veja abaixo).

## Controle com Raspberry Pi Pico (volante + 1 botão + ficheiro)
O jogo aceita o Pico de dois jeitos (os dois ao mesmo tempo):

**Pico como joystick USB (recomendado)**
| Entrada do Pico | No jogo | Constante (topo do script) |
|---|---|---|
| Eixo X (potenciômetro/encoder do volante) | direção | `EIXO_VOLANTE := 0` |
| Botões 0 a 7 | **o botão** (turbo / tiro / pulo / confirmar) | `JOY_BOTAO` |
| Botões 8 a 11 | **ficha**: cada pulso do moedeiro = 1 crédito | `JOY_FICHA` |

- `CENTRO_AUTOMATICO := true`: ao ligar, o jogo lê onde o volante está parado e usa como centro (não precisa calibrar).
- `CURSO_VOLANTE := 0.85`: quanto do giro já vira tudo (menor = mais sensível). `ZONA_MORTA := 0.06`: folga no meio.
- `INVERTER_VOLANTE := true` se a direção sair trocada. Se o seu Pico manda o volante em outro eixo, troque `EIXO_VOLANTE` (1 = Y, 2 = Z...).
- `VOLANTE_MOUSE := true` se o seu Pico se apresenta como **mouse** (encoder que move o cursor para os lados).

**Pico como teclado**: setas ou A/D = direção; Enter, Espaço, X, Z, Ctrl ou Shift = o botão; **5**, **C**, **F1** ou **5 do teclado numérico** = ficha (`TECLAS_FICHA`).

**O padrão é o modo livre** (`MODO_FICHA := false`): joga sem ficha. Para máquina com moedeiro, ponha `MODO_FICHA := true`; aí `FICHAS_POR_PARTIDA := 1` define quantos créditos cada partida gasta.

## Como abrir e exportar no Godot
1. Abra o Godot **3.6** → *Importar* → escolha o `project.godot` desta pasta → **F5** para jogar.
2. Todo o jogo está em um único script (`speed_kids.gd`); o `Main.tscn` é só um nó vazio com o script. Imagens, fonte e sons são opcionais (sem o arquivo, o jogo usa uma versão feita por código).
3. Exportar: *Projeto → Exportar* → perfil **Windows Desktop** ou **Android (TV Box Mali-450)** (ARM 32 + 64 bits, OpenGL ES 2.0, tela cheia imersiva). Pela linha de comando:

```
godot --no-window --export "Windows Desktop" build/SpeedKids.exe
godot --no-window --export-debug "Android (TV Box Mali-450)" build/SpeedKids.apk
```

Para o APK, instale o Android SDK e um JDK e aponte em *Editor → Configurações do Editor → Exportar → Android*. Para a versão de loja, crie o **seu keystore de release** (não suba o keystore para o GitHub; o `.gitignore` já barra `*.keystore`).

## Ajustes (topo do script)
| Constante | O que faz |
|---|---|
| `MODO_FICHA` | `false` = jogo livre (padrão); `true` = só joga com crédito do moedeiro |
| `TEMPO_FASE` | duração da partida em segundos (180 = 3 minutos) |
| `TELA_CHEIA` / `ESCONDER_MOUSE` | Windows em tela cheia / sem a setinha do mouse |
| `SUAVIZAR` | anti-serrilhado MSAA 4x (ligado; na Mali-450 custa quase nada). Se a imagem falhar na sua caixa, ponha `false` |
| `NITIDEZ_TOTAL` | `true` = desenha na resolução da TV; `false` = 720p esticado (mais leve) |
| `CENARIO_CAPRICHADO` / `VER_LONGE` | cenário arredondado / distância de visão |
| `VOLUME_MUSICA` / `VOLUME_MOTOR` / `VOLUME_AMBIENTE` | volumes em dB |
| `BICHOS` | pássaros, baleias, dragões e outros bichos animados |

Como o jogo poupa a GPU: sem sombras em tempo real, luz por vértice, cenário fundido em blocos de 100 m (1 desenho por bloco), bichos parados que se mexem pela placa de vídeo (sem custo para o processador), peças longe da pista com menos polígonos e o veículo/piloto caprichados. Na escolha do cenário o 3D é desligado (só a foto aparece). Se o FPS cair abaixo de 24, o jogo reduz sozinho a distância de visão.

## Estado dos testes
- Testado no Godot 3.6 em PC Linux com renderizador por software: abertura, escolhas, os 5 mundos jogados por um piloto automático de teste, a festa de chegada e a tela final, sem erro de script.
- Exportação testada: o `.exe` e os `.apk` foram gerados e verificados (assinatura e manifesto). **O .exe não foi executado em Windows e o .apk não foi instalado em aparelho.**
- **Ainda não foi testado em uma TV Box Mali-450 real**, nem com o Pico e o moedeiro de verdade, e os sons foram gerados por síntese e **não foram ouvidos**: faça esses testes antes de vender e ajuste as constantes acima se precisar.

## Créditos
Fonte do jogo sob licença SIL Open Font License (Google Fonts). Trilha, ambientes e efeitos: composição original gerada por síntese. Logo: Lazer & Sport.
