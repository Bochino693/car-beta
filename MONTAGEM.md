# Speed Kids — montagem do controle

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
