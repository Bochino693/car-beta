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
| *Opcional*: moedeiro/noteiro 12 V + fonte 12 V + optoacoplador **PC817** + resistor **2,2 kΩ** | ficha (modo com crédito) |

## Ligações
| De | Para o Pico |
|---|---|
| Potenciômetro: perna 1 (ponta) | **3V3** (pino 36) |
| Potenciômetro: perna do meio | **GP26 / ADC0** (pino 31) |
| Potenciômetro: perna 2 (ponta) | **GND** (pino 28) |
| Botão: um terminal | **GP15** (pino 20) |
| Botão: outro terminal | **GND** (pino 18) |
| PC817 pino 4 (coletor) | **GP9** (pino 12) |
| PC817 pino 3 (emissor) | **GND** (pino 13) |
| PC817 pino 1 (ânodo) | +12 V da fonte, passando pelo resistor de 2,2 kΩ |
| PC817 pino 2 (cátodo) | fio **COIN** do moedeiro |
| Moedeiro DC +12 V / GND | fonte 12 V (+12 V / GND) |

O optoacoplador separa os 12 V do moedeiro do Pico (o Pico só aguenta 3,3 V). Sem moedeiro, deixe essa parte de fora: o jogo vem no **modo LIVRE**.

## Programa do Pico (CircuitPython)
1. Instale o **CircuitPython** no Pico (segure BOOTSEL, ligue o USB e arraste o arquivo `.uf2` do site circuitpython.org).
2. Copie a pasta `adafruit_hid` (do pacote de bibliotecas do CircuitPython) para `CIRCUITPY/lib/`.
3. Copie `montagem/pico/boot.py` e `montagem/pico/code.py` para o drive `CIRCUITPY`.
4. Tire e ponha o cabo USB. O Pico aparece como **controle** (eixo X = volante, botão 1 = BOTÃO) e como **teclado** (cada moeda = tecla **5**).

No jogo isso já está configurado: `EIXO_VOLANTE := 0`, `JOY_BOTAO` (botões 0 a 7), `TECLAS_FICHA` (5, C, F1). O centro do volante é lido sozinho ao ligar (`CENTRO_AUTOMATICO`) e o curso é aprendido nas primeiras viradas (`CURSO_AUTOMATICO`).

## Configurações (só o operador)
- **Entrar**: segure o **BOTÃO por 4 segundos na abertura** (tela com o logo da Lazer & Sport, logo depois de ligar). Aparece "CONTINUE SEGURANDO" e depois "JÁ VAI ABRIR". Com teclado: **F2**; no controle remoto da TV Box: tecla **MENU**.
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
| *Opcional*: moedeiro 12 V + fonte 12 V + optoacoplador **PC817** + resistor **2,2 kΩ** | ficha |

| De | Para a Zero Delay |
|---|---|
| Microswitch da esquerda: C (comum) | conector do joystick: **GND** |
| Microswitch da esquerda: NA | conector do joystick: **LEFT** |
| Microswitch da direita: C (comum) | conector do joystick: **GND** |
| Microswitch da direita: NA | conector do joystick: **RIGHT** |
| Botão (os 2 terminais) | conector **K1** (sinal e GND) |
| PC817 pino 4 / pino 3 | conector **K12**: sinal / GND |
| PC817 pino 1 (ânodo) | +12 V da fonte, passando pelo resistor de 2,2 kΩ |
| PC817 pino 2 (cátodo) | fio **COIN** do moedeiro |

- **Não precisa programar**: a placa já é um controle USB no Windows e no Android. UP e DOWN do conector ficam sem uso.
- A Zero Delay não lê potenciômetro, então volante vira **digital**: o jogo percebe sozinho e vira aos poucos enquanto a criança segura (um toque vira só um pouco; segurando ~0,4 s vira tudo; soltou, volta para o meio). Ajuste fino no topo do script: `RAMPA_DIGITAL` (tempo da virada) e `VOLANTE_DIGITAL` (1 = força digital).
- Direção trocada: **INVERTER VOLANTE** nas configurações (ou troque os fios LEFT e RIGHT). Se a placa tiver chave de modo, qualquer posição serve.
- Os botões K1 a K8 valem como o BOTÃO e K9 a K12 como ficha, no Windows e no Android.
