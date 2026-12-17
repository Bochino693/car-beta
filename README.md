# Speed Kids

Jogo 3D infantil da **Lazer & Sport** para TV Box (padrão: **Aquário STV-3000 Plus**, 2 GB; também roda nas caixas Mali-450) em máquina de ficha, feito em **Godot 3.6 / GLES2**.

Corrida pelo mundo contra 7 rivais com 7 carros de corrida maluca. O jogador gira o volante, ultrapassa todo mundo e tenta chegar em 1º.

- **Controle**: só a direção (volante / guidão / manche) e **um botão**.
- **O botão**: **Turbo** (carrega sozinho, até 3 guardados).
- **Coleta**: moedas de corrida (com estrela em relevo).
- **5 mundos**: Praia, Egito, Roma, Castelo, Japão.
- **Largada no grid**: os 7 rivais já aparecem alinhados na frente durante a contagem própria do jogo (semáforo **LARGADA!**) e aceleram junto.
- **Posições na corrida**: ultrapassar sobe de posição; bater faz os rivais passarem.
- **Rivais que disputam**: cada rival tem o seu ritmo e a sua esperteza; eles desviam (ou não) dos cones e do óleo, rodam quando batem, batem entre si, pegam turbo e saltam nas rampas, e alguns fecham a sua passagem por um instante. Para ganhar é preciso pegar turbo e não errar.
- **Batida entre carros com física**: quem vem mais rápido empurra o outro (para a frente e para o lado), com faíscas e som de lataria.
- **Drift**: volante bem virado em velocidade solta fumaça dos pneus e vale moedas; **rampa de pirueta**: o carro salta e gira no ar.
- 7 carros, todos com desenho próprio: **Speed** (carro-bala branco com detalhes vermelhos, barbatana e o dardo da Lazer & Sport com as listras brancas), **Motor X** (monoposto verde-limão de rodas expostas com o dardo preto e branco), Bólido, Foguete, Tubarão, Monstrão e Calhambeque.
- **Obstáculos**: cone e batida forte em rival fazem perder velocidade, deixam o carro meio transparente e cada um tem o seu som; a **mancha de óleo** faz o carro derrapar (rabeia, solta fumaça e canta pneu).
- **Efeitos próprios**: moedas douradas girando, brilhinhos dourados ao pegar e estrelinhas coloridas nas piruetas.
- **Pódio no final**: os 3 primeiros sobem nos degraus de ouro, prata e bronze, com troféu girando, chafariz de faíscas e fogos.
- **Coleta caprichada**: a moeda brilha, dá um estouro colorido próprio do jogo e **voa até o placar**; 5 seguidas = **SEQUÊNCIA! +2**.
- O piloto comemora só as jogadas boas, cada vez de um jeito (soco no ar, braços em V, aceno, dancinha, olhar para trás sorrindo). Quando bate, faz cara de "ai!".
- **Tela própria deste jogo**: faixa quadriculada de corrida: cartões dos cenários embaixo, placar no alto.
- **Som**: trilha própria (rock de corrida), motor próprio, efeitos e **som de ambiente de cada cenário** (`ambiente_N.ogg`: ondas, vento, pássaros, pinguins, grilos, cidade neon...).

## Como funciona na máquina
1. Ao ligar já aparece o logo da Lazer & Sport (a tela do Godot não aparece mais, nem no PC nem na TV Box). Depois vem a abertura do jogo com a **barra de carregamento**: o jogo monta tudo antes (cenários, veículos, pilotos, efeitos), para não travar depois.
2. **Vitrine** (máquina parada): o jogo joga sozinho, trocando de veículo, piloto e cenário, com o nome do jogo e o chamado para jogar. O primeiro aperto do botão (ou a ficha, no modo ficha) começa.
3. **Quem vai pilotar?** menino ou menina.
4. Escolha do **carro**: as miniaturas de todos ficam lado a lado, o volante passa de uma para outra e o botão confirma (o modelo grande gira na vitrine).
5. Escolha do **cenário**: a tela mostra a foto grande do cenário, com zoom lento, o nome, uma frase e o som daquele lugar.
6. Partida de **3 minutos** (muda nas configurações), sem vidas: só pontos e tempo. Bater só deixa o veículo meio transparente por um instante.
7. **Festa de chegada** própria do jogo e depois o resultado com estrelas. O volante escolhe *Menu / De novo / Próxima* (no modo ficha: *Sair / De novo / Próxima*) e o botão confirma. **No modo ficha, De novo e Próxima pedem uma ficha nova** (aparece "Insira a ficha para jogar!"; colocou a ficha, o botão já fica em Próxima). Se ninguém apertar nada, aparece "Voltando ao início em N" e depois de 15 s o jogo volta para a **vitrine**.

Se a criança não apertar nada, cada escolha confirma sozinha em `TEMPO_ESCOLHA` segundos (10).

## Arquivos prontos (pasta de downloads)
| Arquivo | Para quê |
|---|---|
| `SpeedKids.exe` | Windows 64 bits, um arquivo só, abre em **tela cheia** (F11 alterna), com o ícone do jogo |
| `SpeedKids.apk` | TV Box: **um APK só**. Aparece na lista de apps e no início das caixas com **Android TV**; o **modo quiosque** liga e desliga nas configurações do jogo |

### Modo quiosque (TV Box abre direto no jogo)
O Android não deixa um app abrir sozinho só por ter sido instalado; o jeito certo é o jogo ser a **tela inicial**. Isso fica na opção **QUIOSQUE (TV BOX)** das configurações (vem **SIM** de fábrica):
1. Instale o `SpeedKids.apk` e abra o jogo.
2. Aperte a tecla **Home/Início** do controle remoto (ou saia das configurações com QUIOSQUE em SIM): a caixa pergunta qual tela inicial usar → escolha **Speed Kids** → **Sempre**.
3. Pronto: ao ligar a TV Box o jogo abre sozinho, em tela cheia imersiva, e a tecla Home volta para o jogo. Com o quiosque ligado, o botão **Voltar não fecha o jogo**.

A linha QUIOSQUE mostra se já está tudo certo: **"SIM: abre ao ligar"** ou **"SIM: ao sair, escolha o jogo e SEMPRE"**.
Para manutenção (voltar a ser um app comum): configurações → **QUIOSQUE → NÃO** → SALVAR E SAIR. O jogo deixa de ser tela inicial na hora e o Voltar volta a fechar o jogo (no modo ficha, 3 vezes em 2 segundos).
Os APKs são assinados com chave de **depuração** (para instalar direto na caixa). Para vender em loja, gere a sua chave de release (veja abaixo).

## Controle com Raspberry Pi Pico (volante + 1 botão + ficheiro)
**Montagem passo a passo, desenho das ligações e o programa pronto do Pico: [MONTAGEM.md](MONTAGEM.md)** (pasta `montagem/`).

O jogo aceita o Pico de dois jeitos (os dois ao mesmo tempo):

**Pico como joystick USB (recomendado)**
| Entrada do Pico | No jogo | Constante (topo do script) |
|---|---|---|
| Eixo X (potenciômetro/encoder do volante) | direção | `EIXO_VOLANTE := 0` |
| Botões 0 a 7 | **o botão** (turbo / tiro / pulo / confirmar) | `JOY_BOTAO` |
| Botões 8, 9 e 11 | **ficha**: cada pulso do moedeiro = 1 crédito | `JOY_FICHA` |
| Botão 10 (K11 da Zero Delay) | **botão de serviço**: segurar 2 s abre as configurações | `JOY_CONFIG` |

- `CENTRO_AUTOMATICO := true`: ao ligar, o jogo lê onde o volante está parado e usa como centro (não precisa calibrar).
- `CURSO_VOLANTE := 0.85`: quanto do giro já vira tudo (menor = mais sensível). `ZONA_MORTA := 0.06`: folga no meio.
- Se a direção sair trocada: **INVERTER VOLANTE** nas configurações (ou troque as pontas do potenciômetro). Se o seu Pico manda o volante em outro eixo, troque `EIXO_VOLANTE` (1 = Y, 2 = Z...).
- `VOLANTE_MOUSE := true` se o seu Pico se apresenta como **mouse** (encoder que move o cursor para os lados).

**Pico como teclado**: setas ou A/D = direção; Enter, Espaço, X, Z, Ctrl ou Shift = o botão; **5**, **C**, **F1** ou **5 do teclado numérico** = ficha (`TECLAS_FICHA`); **9**, **F9** ou **9 do teclado numérico** segurado 2 s = configurações (`TECLAS_CONFIG`; a Pico manda o 9 pelo botão de serviço no GP14).

## Controle com a placa Zero Delay (sem programar nada)
A **Zero Delay** (placa USB de fliperama, a "DragonRise Generic USB Joystick") também serve: liga no USB e o Windows e a TV Box já reconhecem como controle. Desenho das ligações: **`montagem/MONTAGEM_ZERO_DELAY.png`** (detalhes no [MONTAGEM.md](MONTAGEM.md)).

| Na placa Zero Delay | No jogo |
|---|---|
| Conector do joystick: **LEFT** e **RIGHT** (+ GND) ligados a **2 microswitches** no eixo do volante | direção |
| **K1** | **o botão** (K1 a K8 servem) |
| **K12** (pelo optoacoplador PC817) | **ficha** (K9, K10 e K12 servem) |
| **K11** (botão escondido no gabinete) | **botão de serviço**: segure 2 s para abrir as configurações |

- A Zero Delay não tem entrada para potenciômetro: o volante dela é **digital** (esquerda / meio / direita). O jogo percebe isso sozinho e **vira aos poucos enquanto a criança segura** (um toque vira só um pouco; segurando ~0,4 s vira tudo; soltou, volta para o meio). `RAMPA_DIGITAL` ajusta esse tempo; `VOLANTE_DIGITAL` força digital (1) ou analógico (2) se precisar.
- Funciona igual no Windows e no Android: o jogo aceita a numeração de botões das duas plataformas (no Android a placa conta os botões a partir de 20).
- Se a placa tiver chave de modo (analógico/digital), qualquer posição serve. Direção trocada: **INVERTER VOLANTE** nas configurações (ou troque os fios LEFT e RIGHT).

**O padrão é o modo livre**: joga sem ficha. Para máquina com moedeiro, mude **MODO DE JOGO → COM FICHA** nas configurações (e **FICHAS POR PARTIDA**). No modo **LIVRE** a ficha não faz nada (nem som, nem pula a abertura), então o moedeiro pode ficar ligado. No modo **COM FICHA**, cada ficha cai no contador de créditos com uma festinha própria do jogo: som e efeito (na vitrine, no menu, durante a partida e no placar, onde ela acende o botão **Próxima**).

## Configurações (só o operador)
- **Entrar**: segure o **botão de serviço** por **2 segundos**. É um botão pequeno **escondido dentro do gabinete**, fora do alcance das crianças: **GP14** na Pico (vira a tecla 9) ou **K11** na Zero Delay. O BOTÃO do jogo não abre as configurações. Com teclado no PC ou na TV Box: segure **9** ou **F9**. Durante uma partida valendo, espere ela acabar.
- **Usar**: volante para os lados muda o valor; o **BOTÃO** vai para o próximo item; no último item, **SALVAR E SAIR**, o botão salva e volta para o jogo. (Teclado: setas, Enter; Esc salva e sai.)
- **Itens**: tempo da partida (1 a 5 min), modo de jogo (LIVRE / COM FICHA), fichas por partida, volume, música, inverter volante, vitrine (o jogo jogando sozinho na espera), **quiosque** (o jogo vira a tela inicial da TV box), **teste do volante** (a bolinha anda junto com o volante), **contador** de partidas e fichas (segure o volante virado 1,5 s para zerar) e **padrão de fábrica** (idem).
- Fica salvo na TV Box/PC e vale nas próximas vezes. Se ninguém mexer por 2 minutos, a tela salva e fecha sozinha.

## Como abrir e exportar no Godot
1. Abra o Godot **3.6** → *Importar* → escolha o `project.godot` desta pasta → **F5** para jogar.
2. Todo o jogo está em um único script (`speed_kids.gd`); o `Main.tscn` é só um nó vazio com o script. Imagens, fonte e sons são opcionais (sem o arquivo, o jogo usa uma versão feita por código).
3. Exportar: *Projeto → Exportar* → perfil **Windows Desktop** ou **Android (TV Box Mali-450)** (ARM 32 + 64 bits, OpenGL ES 2.0, tela cheia imersiva; serve para a Aquário também). Pela linha de comando:

```
godot --no-window --export "Windows Desktop" build/SpeedKids.exe
godot --no-window --export-debug "Android (TV Box Mali-450)" build/exportado.apk
python3 quiosque/apk_quiosque.py build/exportado.apk build/SpeedKids.apk --build-tools CAMINHO/build-tools/33.0.2
```

O último passo **não cria outra versão**: o APK continua um só. Ele coloca a peça Android que faz a opção **QUIOSQUE** das configurações funcionar, porque a exportação comum do Godot não a coloca. Sem esse passo o jogo roda normal, mas a opção QUIOSQUE fica sem efeito. Assinatura e detalhes estão em [`quiosque/LEIA-ME.md`](quiosque/LEIA-ME.md).

Para o APK, instale o Android SDK e um JDK e aponte em *Editor → Configurações do Editor → Exportar → Android*. Para a versão de loja, crie o **seu keystore de release** (não suba o keystore para o GitHub; o `.gitignore` já barra `*.keystore`).

## Ajustes (topo do script)
| Constante | O que faz |
|---|---|
| `MODO_FICHA`, `TEMPO_FASE`, `FICHAS_POR_PARTIDA`, `INVERTER_VOLANTE`, `VITRINE` | **valores de fábrica**; o que o operador muda na tela de configurações vale por cima deles |
| `PRECARREGAR` | `true` = monta tudo na abertura (trocar de cenário/veículo fica instantâneo) |
| `PERFIL_PC` | `true` = no Windows enxerga mais longe e mostra mais detalhes |
| `PERFIL_AQUARIO` / `ALCANCE_AQUARIO` | TV box padrão (Aquário, Mali-G31): enxerga 25% mais longe que a Mali-450. Caixas antigas (Mali-400/450) entram sozinhas no perfil leve |
| `QUIOSQUE` | valor de fábrica da opção QUIOSQUE (o jogo como tela inicial da TV box) |
| `ESCALA_3D_MIN` | `1.0` = o cenário 3D **nunca** perde resolução (sempre 1080p cheio, nada pixelado) |
| `TELA_CHEIA` / `ESCONDER_MOUSE` | Windows em tela cheia / sem a setinha do mouse |
| `SUAVIZAR` | anti-serrilhado MSAA 4x (ligado; na Mali-450 custa quase nada). Se a imagem falhar na sua caixa, ponha `false` |
| `NITIDEZ_TOTAL` | `true` = desenha na resolução da TV; `false` = 720p esticado (mais leve) |
| `CENARIO_CAPRICHADO` / `VER_LONGE` | cenário arredondado / distância de visão |
| `VOLUME_MUSICA` / `VOLUME_MOTOR` / `VOLUME_AMBIENTE` | volumes em dB |
| `BICHOS` | pássaros, baleias, dragões e outros bichos animados |

## PC e TV Box (padrão: Aquário)
- **PC (Windows, `.exe`)**: perfil alto. Enxerga cerca de 60% mais longe, mostra os enfeites de mais longe e usa anti-serrilhado 4x.
- **TV Box Aquário STV-3000 Plus (`.apk`)**: perfil padrão. Amlogic S905W2 (4 núcleos A35), GPU **Mali-G31**, 2 GB, Android 11: cenário 3D sempre em **1080p cheio**, anti-serrilhado 4x e **25% mais distância de visão** que a Mali-450 (no Sky Kids os itens do céu aparecem de mais longe e a névoa começa mais longe).
- **TV Box antiga (Mali-450/400)**: o mesmo APK percebe a placa e entra sozinho no perfil leve.

O mesmo projeto gera tudo: o jogo vê sozinho onde está rodando. A tela do operador mostra o **perfil** e a **placa de vídeo** em uso.

Como o jogo poupa a GPU: sem sombras em tempo real, luz por vértice, cenário fundido em blocos de 100 m (1 desenho por bloco), bichos parados que se mexem pela placa de vídeo (sem custo para o processador), peças longe da pista com menos polígonos, efeitos animados só nas coisas que chamam atenção (moedas, portais, nuvem de raio) e o veículo/piloto caprichados. Tudo é montado na abertura, então a partida não para para carregar. Moedas e enfeites da pista são criados aos poucos, à frente do jogador, e o que ficou para trás é desmontado em pedacinhos a cada quadro, então trocar de cenário ou recomeçar não dá engasgo. Os rivais longe usam versões mais leves do veículo e o mais próximo usa a completa. **Regulador de quadros**: se o jogo não acompanhar a taxa da tela por alguns segundos, ele alivia em degraus, um por vez, e para no primeiro que resolver: perfil PC/Aquário → enfeites pequenos mais perto → menos distância de visão → anti-serrilhado desligado (último). **A resolução nunca baixa: cenário 3D, placar, textos, logo e menus ficam sempre na resolução cheia da TV (1080p), nada pixelado.** A tela do operador mostra a resolução, o perfil, a placa de vídeo, os quadros por segundo e o degrau de economia. Se a imagem da TV box estiver em 720p, ponha a saída de vídeo do aparelho em 1080p (a tela do operador avisa).

## Estado dos testes
- Testado no Godot 3.6 em PC Linux com renderizador por software: abertura, vitrine, escolhas, os 5 mundos jogados por um piloto automático de teste, coleta e efeitos, a festa de chegada, a tela final e a tela de configurações (entrar pelo botão de serviço / tecla 9, mudar valores, salvar e sair), sem erro de script.
- Exportação testada: o `.exe` e o `.apk` foram gerados e verificados (assinatura, manifesto e plugin do quiosque). **Esta versão do .exe não foi executada em Windows e este .apk ainda não foi instalado em aparelho** (a versão anterior rodou lisa na Aquário, segundo o dono).
- **O dono testou na TV Box Aquário e rodou liso.** O APK único com o quiosque nas configurações **ainda não foi instalado em aparelho** (foi verificado: assinatura, manifesto e plugin dentro do APK). **Ainda não foi testado** nem com o Pico e o moedeiro de verdade (o programa do Pico em `montagem/pico` não foi rodado numa placa), e os sons foram gerados por síntese e **não foram ouvidos**: faça esses testes antes de vender e ajuste as constantes acima se precisar.

## Créditos
Feito com o motor **Godot Engine 3.6** (licença MIT, © 2007-2014 Juan Linietsky, Ariel Manzur; © 2014-presente colaboradores do Godot Engine). A abertura do Godot foi trocada pela da Lazer & Sport (logo na cor do jogo, no mesmo lugar da abertura do jogo); o aviso de licença do motor e dos componentes dele fica no arquivo `LICENCAS.txt`, que deve acompanhar o jogo. Fonte do jogo sob licença SIL Open Font License (Google Fonts). Trilha, ambientes e efeitos: composição original gerada por síntese. Logo: Lazer & Sport.
