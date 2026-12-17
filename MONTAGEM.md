# Speed Kids — montagem do controle

![Fotos do Speed Kids](montagem/FOTOS.png)

Duas opções de placa, o mesmo jogo serve para as duas: **Raspberry Pi Pico** (volante com potenciômetro, precisa gravar o programa) ou **Zero Delay** (volante com 2 microswitches, sem programar nada; veja a Opção 2 no fim).

## Opção 1: Raspberry Pi Pico

![Montagem](montagem/MONTAGEM.png)

## O que precisa
| Peça | Para quê |
|---|---|
| Raspberry Pi Pico (ou Pico W) | vira o controle USB da máquina |
| Potenciômetro **10 kΩ linear** preso no eixo do volante | direção |
| Botão arcade (2 terminais) | o BOTÃO: **TURBO** (e confirmar nas escolhas) |
| Cabo USB de **dados** | Pico → TV Box (ou PC) |
| Botão pequeno (push-button) **escondido dentro do gabinete** | botão de serviço: abre as **configurações** (segure 2 s) |
| *Opcional*: moedeiro/noteiro 12 V + fonte 12 V + optoacoplador **PC817** + resistor **2,2 kΩ** | ficha (modo com crédito) |

## Ligações
| De | Para o Pico |
|---|---|
| Potenciômetro: perna 1 (ponta) | **3V3** (pino 36) |
| Potenciômetro: perna do meio | **GP26 / ADC0** (pino 31) |
| Potenciômetro: perna 2 (ponta) | **GND** (pino 28) |
| Botão: um terminal | **GP15** (pino 20) |
| Botão: outro terminal | **GND** (pino 18) |
| Botão de serviço: um terminal | **GP14** (pino 19) |
| Botão de serviço: outro terminal | **GND** (pino 18, junto com o do botão) |
| PC817 pino 4 (coletor) | **GP9** (pino 12) |
| PC817 pino 3 (emissor) | **GND** (pino 13) |
| PC817 pino 1 (ânodo) | +12 V da fonte, passando pelo resistor de 2,2 kΩ |
| PC817 pino 2 (cátodo) | fio **COIN** do moedeiro |
| Moedeiro DC +12 V / GND | fonte 12 V (+12 V / GND) |

O optoacoplador separa os 12 V do moedeiro do Pico (o Pico só aguenta 3,3 V). Sem moedeiro, deixe essa parte de fora: o jogo vem no **modo LIVRE**. No modo LIVRE a ficha é ignorada; no modo COM FICHA cada ficha entra com som e efeito próprios do jogo.

## Programa do Pico (CircuitPython)
1. Instale o **CircuitPython** no Pico (segure BOOTSEL, ligue o USB e arraste o arquivo `.uf2` do site circuitpython.org).
2. Copie a pasta `adafruit_hid` (do pacote de bibliotecas do CircuitPython) para `CIRCUITPY/lib/`.
3. Copie `montagem/pico/boot.py` e `montagem/pico/code.py` para o drive `CIRCUITPY`.
4. Tire e ponha o cabo USB. O Pico aparece como **controle** (eixo X = volante, botão 1 = BOTÃO) e como **teclado** (cada moeda = tecla **5**; o botão de serviço = tecla **9**, apertada enquanto você segura).

No jogo isso já está configurado: `EIXO_VOLANTE := 0`, `JOY_BOTAO` (botões 0 a 7), `TECLAS_FICHA` (5, C, F1), `TECLAS_CONFIG` (9, F9). O centro do volante é lido sozinho ao ligar (`CENTRO_AUTOMATICO`) e o curso é aprendido nas primeiras viradas (`CURSO_AUTOMATICO`).

## Configurações (só o operador)
- **Entrar**: segure o **botão de serviço** por **2 segundos**. É um botão pequeno **escondido dentro do gabinete** (GP14 na Pico, K11 na Zero Delay), fora do alcance das crianças; o BOTÃO do jogo não abre as configurações. Com teclado no PC ou na TV Box: segure **9** ou **F9**. Durante uma partida valendo, espere ela acabar.
- **Usar**: volante para os lados muda o valor; o **BOTÃO** vai para o próximo item; no último item, **SALVAR E SAIR**, o botão salva e volta para o jogo. (Teclado: setas, Enter, Esc salva e sai.)
- **Itens**: tempo da partida (1 a 5 min), modo de jogo (LIVRE / COM FICHA), fichas por partida, volume, música, inverter volante, vitrine (o jogo jogando sozinho na espera), **teste do volante** (a bolinha anda junto com o volante), **contador** de partidas e fichas (segure o volante virado 1,5 s para zerar) e **padrão de fábrica** (idem).
- Fica salvo na TV Box/PC e vale nas próximas vezes. Se ninguém mexer por 2 minutos, a tela salva e fecha sozinha.

## Opção 2: placa Zero Delay (sem programar nada)

![Montagem Zero Delay](montagem/MONTAGEM_ZERO_DELAY.png)

| Peça | Para quê |
|---|---|
| Placa **Zero Delay** (USB, "DragonRise Generic USB Joystick") com os cabos | vira o controle USB da máquina |
| **2 microswitches** (chave fim de curso com alavanca) + um ressalto (came) no eixo do volante + molas para voltar ao meio | direção (esquerda / direita) |
| Botão arcade | o BOTÃO: **TURBO** |
| Botão pequeno **escondido dentro do gabinete** | botão de serviço: abre as **configurações** (segure 2 s) |
| *Opcional*: moedeiro 12 V + fonte 12 V + optoacoplador **PC817** + resistor **2,2 kΩ** | ficha |

| De | Para a Zero Delay |
|---|---|
| Microswitch da esquerda: C (comum) | conector do joystick: **GND** |
| Microswitch da esquerda: NA | conector do joystick: **LEFT** |
| Microswitch da direita: C (comum) | conector do joystick: **GND** |
| Microswitch da direita: NA | conector do joystick: **RIGHT** |
| Botão (os 2 terminais) | conector **K1** (sinal e GND) |
| Botão de serviço (os 2 terminais) | conector **K11** (sinal e GND) |
| PC817 pino 4 / pino 3 | conector **K12**: sinal / GND |
| PC817 pino 1 (ânodo) | +12 V da fonte, passando pelo resistor de 2,2 kΩ |
| PC817 pino 2 (cátodo) | fio **COIN** do moedeiro |

- **Não precisa programar**: a placa já é um controle USB no Windows e no Android. UP e DOWN do conector ficam sem uso.
- A Zero Delay não lê potenciômetro, então volante vira **digital**: o jogo percebe sozinho e vira aos poucos enquanto a criança segura (um toque vira só um pouco; segurando ~0,4 s vira tudo; soltou, volta para o meio). Ajuste fino no topo do script: `RAMPA_DIGITAL` (tempo da virada) e `VOLANTE_DIGITAL` (1 = força digital).
- Direção trocada: **INVERTER VOLANTE** nas configurações (ou troque os fios LEFT e RIGHT). Se a placa tiver chave de modo, qualquer posição serve.
- Os botões K1 a K8 valem como o BOTÃO, K9, K10 e K12 como ficha e **K11 é o botão de serviço** (configurações), no Windows e no Android.
