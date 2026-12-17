# code.py - controle do Speed Kids (Raspberry Pi Pico + CircuitPython)
# Ligacoes (veja MONTAGEM.png):
#   potenciometro 10k do volante: pernas das pontas no 3V3 (pino 36) e GND (pino 28), perna do meio no GP26 (pino 31)
#   BOTAO: GP15 (pino 20) e GND (pino 18)
#   moedeiro (pelo optoacoplador PC817): GP9 (pino 12) e GND (pino 13)
#   botao de servico (escondido dentro do gabinete): GP14 (pino 19) e GND (pino 18). Segurar 2 s abre as configuracoes
# Precisa da biblioteca adafruit_hid (pasta lib do CIRCUITPY), para o teclado (ficha e botao de servico).
import struct
import time

import analogio
import board
import digitalio
import usb_hid
from adafruit_hid.keyboard import Keyboard
from adafruit_hid.keycode import Keycode

INVERTER = False      # True = troca esquerda e direita (ou inverta as pontas do potenciometro)
TECLA_FICHA = Keycode.FIVE      # no jogo: TECLAS_FICHA (5, C, F1)
TECLA_CONFIG = Keycode.NINE     # no jogo: TECLAS_CONFIG (9, F9); segurar 2 s abre as configuracoes

gamepad = None
for dev in usb_hid.devices:
    if dev.usage_page == 0x01 and dev.usage == 0x05:
        gamepad = dev
teclado = Keyboard(usb_hid.devices)

pot = analogio.AnalogIn(board.GP26)
botao = digitalio.DigitalInOut(board.GP15)
botao.switch_to_input(pull=digitalio.Pull.UP)
moeda = digitalio.DigitalInOut(board.GP9)
moeda.switch_to_input(pull=digitalio.Pull.UP)
config = digitalio.DigitalInOut(board.GP14)  # botão de serviço escondido no gabinete: segure 2 s para abrir as configurações (tecla 9)
config.switch_to_input(pull=digitalio.Pull.UP)
led = digitalio.DigitalInOut(board.LED)
led.switch_to_output()

ultimo = None
moeda_antes = True
config_antes = True
moeda_t = 0.0
media = pot.value

while True:
    # volante: media suave para nao tremer
    media = media * 0.7 + pot.value * 0.3
    x = int((media - 32768) / 258)
    x = max(-127, min(127, -x if INVERTER else x))
    b = 0
    if not botao.value:      # apertado = ligado no GND
        b |= 1               # botao 1 do controle = o BOTAO do jogo
    rel = (x, b)
    if rel != ultimo:
        gamepad.send_report(struct.pack("<Hbb", b, x, 0))
        ultimo = rel
    # ficha: cada pulso do moedeiro (desce para o GND) = 1 toque na tecla 5
    agora = time.monotonic()
    m = moeda.value
    if moeda_antes and not m and agora - moeda_t > 0.05:
        moeda_t = agora
        teclado.send(TECLA_FICHA)
    moeda_antes = m
    # botao de servico: a tecla 9 fica apertada enquanto ele estiver apertado (o jogo pede 2 s)
    c = config.value
    if config_antes and not c:
        teclado.press(TECLA_CONFIG)
    elif c and not config_antes:
        teclado.release(TECLA_CONFIG)
    config_antes = c
    led.value = bool(b) or (agora - moeda_t < 0.3) or not c
    time.sleep(0.004)
