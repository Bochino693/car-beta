extends Spatial
# =====================================================================
#  SPEED KIDS 3D - Corrida pelo Mundo  -  Godot 3.6 / GLES2 (TV Box Mali-450)
#  Como usar: crie uma cena com um no Spatial vazio, anexe este script
#  e defina a cena como principal. Todo o resto e criado por codigo.
#  Controle: SO O VOLANTE -> esquerda/direita no controle remoto,
#  D-pad, volante/joystick USB, teclado (setas ou A/D) ou dedo/mouse.
#  O BOTAO solta o turbo. O carro acelera sozinho.
#  Objetivo: largar em 8o, ultrapassar os rivais e chegar em 1o,
#  pegando moedas, fazendo drift e pirueta na rampa e desviando
#  de cones e pocas.
# =====================================================================

const TITLE := "SPEED KIDS"
const SUBTITLE := "Corrida pelo mundo: gire o volante e ultrapasse todo mundo!"
const SAVE_PATH := "user://speed_kids.cfg"
# identidade visual propria deste jogo (cores do menu, cantos dos botoes, faixa)
const UI_DARK := Color(0.09, 0.09, 0.12)
const UI_ACCENT := Color(1.0, 0.22, 0.16)
const UI_OUTLINE := Color(0.06, 0.06, 0.08)
const UI_RADIUS := 10
const UI_STRIPE := 0
const UI_LAYOUT := 0      # desenho das telas deste jogo (menu, placar, resultado)
const CRED_Y := 150.0       # altura do contador que aparece quando entra uma ficha (fora do menu)
const COIN_KIND := 0       # o que se coleta neste jogo: 0 moeda, 1 cristal, 2 estrela, 3 perola
const COIN_NAME := "moedas"
const CARD_H := 124
const ACTION_HINT := "BOTÃO = TURBO"
const ARM_REST := -0.45
const KID_PIRATA := false      # piloto vestido de pirata (so no barco)
const KID_CAM := Vector3(2.5, 0.42, -0.42)   # camera da escolha do piloto: distancia, altura, ajuste vertical
const KID_FADE := true      # true = na escolha do piloto o veiculo fica translucido (capo, teto e para-brisa nao tampam a crianca)
const FAUNA := [["gull", "gull", "gull", "gull"], ["horus", "falcon", "falcon", "falcon"], ["eagle", "eagle", "pigeon", "pigeon"], ["dragon", "raven", "raven"], ["crane", "crane", "crane"]]   # bichos animados de cada cenario (na ordem de THEMES)
const FAUNA_Y := 0.0
const ARM_LEN := 0.42
const ROAD := true
const ROAD_HALF := 7.0
const ROAD_EDGE := 7.8
const EDGE := 7.0
const SCENERY_OFF := 3.0
const BASE_SPEED := 26.0
const CURVE := 1.0
const CAM_BACK := 9.0
const CAM_UP := 4.2
const MUSIC_PITCH := 1.0
const BLOB_SIZE := Vector2(3.6, 6.0)
const WHEEL_RING := Color(0.82, 0.83, 0.88)
const TRAIL_COLOR := Color(1.0, 0.6, 0.15)
const TRAIL_POS := Vector3(0, 0.55, 2.3)
const LANES := [-4.4, 0.0, 4.4]
const CHEER_ARMS := 2
const GRAVITY := 22.0
const JUMP := 9.0
const RIVAL_COLORS := [Color("ff9800"), Color("9ccc65"), Color("f06292"), Color("26c6da"), Color("7e57c2"), Color("ffee58"), Color("3949ab")]

# mundos deste jogo: circuitos de dia em lugares famosos
# frase de cada cenario na vitrine do menu
const THEME_DESC := [
	"Coqueiros, farol e arco-íris à beira-mar!",
	"Pirâmides, Esfinge e camelos no deserto dourado.",
	"Coliseu, aquedutos e estátuas de gladiadores.",
	"Muralhas, cavaleiros e dragões do reino encantado.",
	"Cerejeiras, pagodes e portais vermelhos do Oriente.",
]
const THEMES := [
	{"name": "Praia", "btn": Color("26a6d1"), "sky": Color(0.14, 0.48, 0.95), "hor": Color(0.72, 0.9, 1.0),
		"ground": Color(0.96, 0.86, 0.6), "water": true, "small": ["palm", "umbrella", "ball", "palm", "palm"], "big": ["lighthouse"], "gate": "rainbow",
		"mid": ["kiosk", "surf", "lifeguard", "chairs"], "sea": ["dolphin", "boat", "dolphin"], "mass": "mjungle"},
	{"name": "Egito", "btn": Color("e0a030"), "sky": Color(0.22, 0.52, 0.95), "hor": Color(1.0, 0.9, 0.7),
		"ground": Color(0.93, 0.77, 0.45), "water": false, "small": ["palm", "obelisk", "rock", "cactus"], "big": ["pyramid"], "gate": "pylon",
		"mid": ["tent", "camel", "sphinx", "pharaoh"], "mass": "mdunes", "ptint": Color(1.0, 0.96, 0.88)},
	{"name": "Roma", "btn": Color("c0504d"), "sky": Color(0.2, 0.5, 0.92), "hor": Color(0.85, 0.92, 1.0),
		"ground": Color(0.5, 0.75, 0.35), "water": false, "small": ["cypress", "column", "cypress", "bush"], "big": ["coliseum"], "gate": "arch",
		"mid": ["temple", "statue", "aqueduct", "fountain"], "mass": "mgrove"},
	{"name": "Castelo", "btn": Color("6a7fb8"), "sky": Color(0.25, 0.5, 0.9), "hor": Color(0.8, 0.9, 0.95),
		"ground": Color(0.36, 0.66, 0.3), "water": false, "small": ["pine", "pine", "rock", "bush"], "big": ["castle"], "gate": "cgate",
		"mid": ["hut", "wtower", "windmill", "tentm", "hay", "sheep", "hut", "knight"], "mass": "mforest"},
	{"name": "Japão", "btn": Color("e86a9a"), "sky": Color(0.35, 0.55, 0.95), "hor": Color(1.0, 0.87, 0.92),
		"ground": Color(0.55, 0.78, 0.45), "water": false, "small": ["cherry", "cherry", "lantern", "bush"], "big": ["pagoda"], "gate": "torii",
		"mid": ["teahouse", "bamboo", "bridge", "zen"], "peak": "fuji", "mass": "msakura", "ptint": Color(1.0, 0.9, 0.95)},
]

var rivals := []
var turbo_t := 0.0
var safe_t := 0.0
var spin := 0.0
var skid_t := 0.0     # derrapando no oleo
var skid_s := 1.0     # para que lado o rabo do carro saiu primeiro
var rank := 8
var boosts := 3
var boost_t := 0.0
var last_rank := 8
var drift_t := 0.0     # ha quanto tempo esta derrapando
var drift_pay := 0.0
var drifts := 0
var vy := 0.0
var roll_p := -1.0     # pirueta no ar (0..1)
var air_T := 1.0
var smoke := []


# BOLIDO: formula cartoon de rodas de fora, com piloto de capacete
func _car_bolido(c: Color) -> void:
	var dark := Color(0.1, 0.1, 0.13)
	var metal := Color(0.82, 0.83, 0.88)
	var glass := Color(0.35, 0.7, 0.95)
	var c2 := c.lightened(0.12)
	# carroceria (perfil lateral: bico em -Z)
	_extrude([Vector2(-2.25, 0.42), Vector2(-2.3, 0.62), Vector2(-1.9, 0.86), Vector2(-0.9, 1.0), Vector2(-0.2, 1.1), Vector2(1.3, 1.16),
			Vector2(1.95, 1.05), Vector2(2.1, 0.7), Vector2(1.95, 0.36), Vector2(-1.9, 0.32)], 1.7, 0.22, c)
	# laterais (capsulas) com faixa
	for sx in [-1.0, 1.0]:
		_extrude([Vector2(-0.9, 0.36), Vector2(-1.0, 0.62), Vector2(-0.6, 0.86), Vector2(1.0, 0.9), Vector2(1.35, 0.7), Vector2(1.3, 0.34)],
				0.5, 0.14, c.darkened(0.12), Vector3(sx * 0.98, 0, 0))
		_box(Vector3(0.04, 0.12, 1.7), Vector3(sx * 1.235, 0.68, 0.15), Color.white)
		_cyl(0.3, 0.3, 0.04, Vector3(sx * 1.235, 0.62, -0.25), Color.white, Vector3(0, 0, 90), 14)       # numero
		_cyl(0.19, 0.19, 0.06, Vector3(sx * 1.235, 0.62, -0.25), c, Vector3(0, 0, 90), 14)
	# faixas de corrida, bico e farois
	_box(Vector3(0.42, 0.03, 1.1), Vector3(0, 0.95, -1.42), Color.white, Vector3(8, 0, 0))
	_box(Vector3(0.42, 0.03, 0.9), Vector3(0, 1.165, 1.2), Color.white, Vector3(-2, 0, 0))
	_extrude([Vector2(-2.5, 0.28), Vector2(-2.5, 0.4), Vector2(-1.9, 0.44), Vector2(-1.9, 0.26)], 2.3, 0.1, dark)       # spoiler dianteiro
	_extrude([Vector2(-2.32, 0.5), Vector2(-2.3, 0.66), Vector2(-2.2, 0.66), Vector2(-2.2, 0.48)], 0.9, 0.05, dark)    # grade
	for sx in [-1.0, 1.0]:
		_ball(0.2, Vector3(sx * 0.6, 0.78, -2.02), Color(1.0, 0.97, 0.7), 10, 6)
		_cyl(0.23, 0.23, 0.08, Vector3(sx * 0.6, 0.78, -1.98), metal, Vector3(78, 0, 0), 12)
	# cabine aberta, banco, para-brisa e santantonio
	_box(Vector3(0.95, 0.06, 1.15), Vector3(0, 1.12, 0.25), dark)
	_extrude([Vector2(0.55, 1.1), Vector2(0.7, 1.75), Vector2(0.95, 1.75), Vector2(1.05, 1.1)], 0.8, 0.14, dark)
	_extrude([Vector2(-0.62, 1.04), Vector2(-0.3, 1.5), Vector2(-0.22, 1.48), Vector2(-0.45, 1.04)], 1.2, 0.2, glass)
	_cyl(0.07, 0.07, 0.9, Vector3(-0.45, 1.55, 1.0), metal, Vector3(), 6)
	_cyl(0.07, 0.07, 0.9, Vector3(0.45, 1.55, 1.0), metal, Vector3(), 6)
	_cyl(0.07, 0.07, 1.0, Vector3(0, 2.0, 1.0), metal, Vector3(0, 0, 90), 6)
	_cyl(0.2, 0.2, 0.05, Vector3(0, 1.42, -0.3), dark, Vector3(65, 0, 0), 10)
	# asa dianteira com aletas, suspensao e retrovisores
	_extrude([Vector2(-2.75, 0.3), Vector2(-2.75, 0.36), Vector2(-2.2, 0.42), Vector2(-2.2, 0.3)], 2.5, 0.05, c2)
	for sx in [-1.0, 1.0]:
		_extrude([Vector2(-2.8, 0.28), Vector2(-2.8, 0.66), Vector2(-2.3, 0.56), Vector2(-2.2, 0.28)], 0.07, 0.02, c, Vector3(sx * 1.24, 0, 0))
		_cyl(0.035, 0.035, 0.75, Vector3(sx * 0.72, 0.62, -1.4), metal, Vector3(0, 0, 78), 5)
		_cyl(0.035, 0.035, 0.75, Vector3(sx * 0.72, 0.42, -1.4), metal, Vector3(0, 0, 100), 5)
		_cyl(0.045, 0.045, 0.6, Vector3(sx * 0.95, 0.72, 1.35), metal, Vector3(0, 0, 80), 5)
		_cyl(0.02, 0.02, 0.3, Vector3(sx * 0.72, 1.22, -0.5), dark, Vector3(0, 0, sx * -35), 4)
		_extrude([Vector2(-0.58, 1.3), Vector2(-0.58, 1.42), Vector2(-0.44, 1.42), Vector2(-0.44, 1.3)], 0.22, 0.04, c, Vector3(sx * 0.86, 0, 0))
		_box(Vector3(0.3, 0.16, 0.5), Vector3(sx * 1.0, 0.78, -0.55), dark, Vector3(0, sx * 12, 0))           # entrada de ar
		_cyl(0.06, 0.06, 0.03, Vector3(sx * 0.4, 0.985, -1.0), metal, Vector3(8, 0, 0), 6)                     # pinos do capo
	for k in 8:   # faixa quadriculada no aerofolio
		_box(Vector3(0.27, 0.05, 0.14), Vector3(-0.96 + k * 0.274, 1.98, 2.02 if k % 2 == 0 else 2.3), Color(0.08, 0.08, 0.1))
	_cyl(0.22, 0.22, 0.06, Vector3(0, 1.165, 1.25), Color.white, Vector3(-2, 0, 0), 14)                        # tampa do tanque
	_cyl(0.14, 0.14, 0.08, Vector3(0, 1.17, 1.25), Color(1.0, 0.82, 0.15), Vector3(-2, 0, 0), 5)
	# motor, escapamentos e aerofolio
	_extrude([Vector2(1.1, 1.14), Vector2(1.2, 1.42), Vector2(1.8, 1.36), Vector2(1.95, 1.08)], 0.7, 0.12, metal)
	for sx in [-1.0, 1.0]:
		_cyl(0.11, 0.13, 0.7, Vector3(sx * 0.5, 0.62, 2.25), metal, Vector3(90, 0, 0), 8)
		_cyl(0.08, 0.08, 0.72, Vector3(sx * 0.5, 0.62, 2.26), Color(1.0, 0.5, 0.1), Vector3(90, 0, 0), 6)
		_extrude([Vector2(1.75, 1.1), Vector2(1.9, 1.9), Vector2(2.4, 1.95), Vector2(2.35, 1.1)], 0.08, 0.02, c2, Vector3(sx * 1.05, 0, 0))
		_box(Vector3(0.38, 0.16, 0.06), Vector3(sx * 0.55, 0.9, 2.08), Color(1.0, 0.15, 0.15))
	_extrude([Vector2(1.8, 1.8), Vector2(1.85, 1.92), Vector2(2.45, 1.98), Vector2(2.45, 1.84)], 2.2, 0.08, c2)
	_box(Vector3(2.2, 0.04, 0.2), Vector3(0, 1.97, 2.2), Color.white)


# Garagem: cada modelo e um carro original, com formato e personalidade proprios
const MODELS := [
	{"name": "Speed", "col": Color(0.92, 0.0, 0.04)}, {"name": "Motor X", "col": Color("7ccf1c")}, {"name": "Bólido", "col": Color("1e88e5")}, {"name": "Foguete", "col": Color("fdd835")},
	{"name": "Tubarão", "col": Color("00a3b4")}, {"name": "Monstrão", "col": Color("8e24aa"), "roof": true}, {"name": "Calhambeque", "col": Color("ff7043"), "roof": true}]
const PICK_TXT := "ESCOLHA O SEU CARRO"
const C_DARK := Color(0.1, 0.1, 0.13)
const C_METAL := Color(0.82, 0.83, 0.88)
const C_GLASS := Color(0.62, 0.86, 1.0)
const C_GOLD := Color(1.0, 0.8, 0.2)


func _build_vehicle(c: Color) -> void:
	match _bm:
		0:
			_car_speed(c)
		1:
			_car_motorx(c)
		3:
			_car_foguete(c)
		4:
			_car_tubarao(c)
		5:
			_car_monstrao(c)
		6:
			_car_calhambeque(c)
		_:
			_car_bolido(c)


func _wheel_defs() -> Array:
	var f := [1.02, 0.44, -1.4, 0.44, 0.4]     # x, y, z, raio, largura (dianteiras)
	var r := [1.02, 0.54, 1.35, 0.54, 0.5]     # traseiras
	match _bm:
		0:
			f = [0.98, 0.44, -1.5, 0.44, 0.34]
			r = [0.98, 0.5, 1.55, 0.5, 0.42]
		1:
			f = [1.1, 0.42, -1.62, 0.42, 0.34]
			r = [1.12, 0.52, 1.5, 0.52, 0.5]
		3:
			f = [0.92, 0.34, -1.0, 0.34, 0.28]
			r = [1.05, 0.42, 1.25, 0.42, 0.36]
		4:
			f = [0.95, 0.42, -1.35, 0.42, 0.36]
			r = [0.95, 0.46, 1.3, 0.46, 0.4]
		5:
			f = [1.3, 0.88, -1.5, 0.88, 0.72]
			r = [1.3, 0.88, 1.5, 0.88, 0.72]
		6:
			f = [0.98, 0.55, -1.5, 0.55, 0.2]
			r = [0.98, 0.62, 1.3, 0.62, 0.22]
	var out := []
	for sx in [-1.0, 1.0]:
		out.append([Vector3(sx * f[0], f[1], f[2]), f[3], f[4]])
		out.append([Vector3(sx * r[0], r[1], r[2]), r[3], r[4]])
	return out


# onde o piloto senta em cada carro: [posicao do quadril, inclinacao]
func _seat() -> Array:
	match _bm:
		0:
			return [Vector3(0, 0.94, 0.25), 0.0]
		1:
			return [Vector3(0, 0.86, 0.3), 0.0]
		3:
			return [Vector3(0, 1.38, -0.2), 0.0]
		4:
			return [Vector3(0, 0.95, 0.0), 0.0]
		5:
			return [Vector3(0, 2.4, 0.03), 0.0]
		6:
			return [Vector3(0, 1.3, 0.42), 0.0]
	return [Vector3(0, 1.15, 0.32), 0.0]


# o botao: turbo (3 cargas que recarregam sozinhas)
func _action() -> void:
	if boosts <= 0 or turbo_t > 0.4:
		_play_snd("no")
		return
	boosts -= 1
	turbo_t = 2.0
	squash = 0.6
	_play_snd("turbo")
	_say("TURBO!")


# capacete do piloto (com viseira e faixa)
func _pilot(y: float, z: float, c: Color) -> void:
	_ball(0.34, Vector3(0, y, z), C_GOLD, 12, 7)
	_box(Vector3(0.5, 0.16, 0.14), Vector3(0, y + 0.02, z - 0.3), C_DARK)
	_box(Vector3(0.08, 0.28, 0.56), Vector3(0, y + 0.2, z), c)


# SPEED: carro-bala vermelho dos anos 50 (desenho proprio). Bico redondo com grade cromada,
# rodas da frente soltas com para-lamas de moto, traseira larga escondendo as rodas,
# barbatana dorsal com o dardo da Lazer & Sport e escapes laterais cromados.
func _car_speed(c: Color) -> void:
	# pintura classica de corrida: carroceria branca com detalhes vermelhos (faixa no capo,
	# faixa baixa nas laterais, para-lamas e barbatana); o vermelho do piloto/HUD continua em c
	var red := c
	var white := Color(0.97, 0.97, 0.98)
	var dark := Color(0.2, 0.2, 0.24)
	_loft([[-2.78, 0.6, 0.08, 0.08, 0.08, 2, 2], [-2.58, 0.6, 0.4, 0.24, 0.2, 2.4, 2.4], [-2.0, 0.64, 0.55, 0.29, 0.26, 2.8, 3],
			[-1.2, 0.68, 0.6, 0.29, 0.3, 3.2, 3.5], [-0.3, 0.71, 0.7, 0.28, 0.32, 3.5, 4], [0.6, 0.74, 0.94, 0.3, 0.34, 3.5, 4],
			[1.4, 0.76, 1.1, 0.33, 0.36, 3.5, 4], [2.1, 0.76, 1.08, 0.31, 0.34, 3.2, 3.5], [2.55, 0.74, 0.8, 0.25, 0.28, 2.8, 3],
			[2.8, 0.72, 0.3, 0.12, 0.14, 2.2, 2.4], [2.88, 0.72, 0.05, 0.04, 0.05, 2, 2]],
			white, Vector3(), Vector3(), 30, [[0.43, dark], [0.55, red]], [0.17, red])
	# grade cromada de barras deitadas e para-choque
	_ell(Vector3(0.27, 0.12, 0.05), Vector3(0, 0.56, -2.66), C_DARK, 14, 6)
	for k in 3:
		_tube([Vector3(-0.25 + k * 0.03, 0.5 + k * 0.06, -2.69), Vector3(0.25 - k * 0.03, 0.5 + k * 0.06, -2.69)], 0.022, C_METAL, 6)
	_tube([Vector3(-0.55, 0.37, -2.42), Vector3(-0.3, 0.34, -2.62), Vector3(0.3, 0.34, -2.62), Vector3(0.55, 0.37, -2.42)], 0.045, C_METAL, 8)
	for sx in [-1.0, 1.0]:
		# farol redondo no bico, com aro cromado
		_ell(Vector3(0.11, 0.11, 0.05), Vector3(sx * 0.38, 0.72, -2.4), Color(1.0, 0.97, 0.75), 12, 6, Vector3(0, sx * -38, 0))
		_xf_push(Vector3(sx * 0.385, 0.72, -2.4), Vector3(0, sx * -38, 0))
		_torus(0.12, 0.022, Vector3(), C_METAL, C_METAL)
		_xf_pop()
		# para-lama de moto em cima da roda da frente + haste
		var fz := -1.5
		var arc := []
		for k in 9:
			var a: float = lerp(-1.25, 1.25, k / 8.0)
			arc.append([fz + sin(a) * 0.58, 0.44 + cos(a) * 0.58, 0.2, 0.03, 0.015, 3, 3])
		_loft(arc, red, Vector3(sx * 0.98, 0, 0), Vector3(), 12, [], [0.05, white])
		_tube([Vector3(sx * 0.55, 0.78, fz), Vector3(sx * 0.98, 1.0, fz)], 0.035, C_METAL, 6)
		# bracos da suspensao da frente
		_tube([Vector3(sx * 0.5, 0.5, fz - 0.12), Vector3(sx * 0.8, 0.44, fz)], 0.03, C_METAL, 6)
		_tube([Vector3(sx * 0.5, 0.5, fz + 0.12), Vector3(sx * 0.8, 0.44, fz)], 0.03, C_METAL, 6)
		# tres escapes laterais saindo antes da roda de tras
		for k in 3:
			var z0: float = 0.05 + k * 0.17
			_tube([Vector3(sx * 0.8, 0.56, z0), Vector3(sx * 1.02, 0.66, z0 + 0.2)], 0.042, C_METAL, 8)
			_ell(Vector3(0.035, 0.035, 0.02), Vector3(sx * 1.03, 0.665, z0 + 0.21), C_DARK, 6, 4)
		# lanterna traseira
		_ell(Vector3(0.1, 0.1, 0.04), Vector3(sx * 0.5, 0.84, 2.68), Color(1.0, 0.15, 0.12), 10, 5, Vector3(0, sx * 25, 0))
		# retrovisor
		_tube([Vector3(sx * 0.52, 1.0, -0.48), Vector3(sx * 0.66, 1.12, -0.52)], 0.018, C_METAL, 5)
		_ell(Vector3(0.09, 0.065, 0.04), Vector3(sx * 0.7, 1.14, -0.52), C_METAL, 8, 5)
	# cabine aberta: borda escura, para-brisa envolvente com aro cromado, volante
	_ell(Vector3(0.42, 0.05, 0.62), Vector3(0, 1.0, 0.2), C_DARK, 16, 5)
	_loft([[-0.66, 1.0, 0.04, 0.02, 0.01], [-0.56, 1.0, 0.5, 0.17, 0.01, 2.2, 4], [-0.42, 1.0, 0.6, 0.22, 0.01, 2.4, 4],
			[-0.38, 1.0, 0.6, 0.2, 0.01, 2.4, 4], [-0.36, 1.0, 0.02, 0.02, 0.01]], C_GLASS, Vector3(), Vector3(), 16)
	_tube([Vector3(-0.6, 1.02, -0.38), Vector3(-0.42, 1.17, -0.44), Vector3(0, 1.23, -0.47), Vector3(0.42, 1.17, -0.44), Vector3(0.6, 1.02, -0.38)], 0.022, C_METAL, 6, [], C_METAL, false)
	_tube([Vector3(0, 1.0, -0.2), Vector3(0, 1.18, -0.28)], 0.03, C_METAL, 6)
	_xf_push(Vector3(0, 1.2, -0.3), Vector3(65, 0, 0))
	_torus(0.18, 0.03, Vector3(), C_DARK, C_DARK)
	_xf_pop()
	# encosto e barbatana dorsal (o dardo vai dos dois lados dela)
	_loft([[0.72, 1.0, 0.08, 0.1, 0.02, 2.2, 4], [0.95, 1.0, 0.22, 0.3, 0.02, 2.4, 4], [1.4, 1.02, 0.16, 0.2, 0.02, 2.4, 4], [1.9, 1.02, 0.06, 0.05, 0.02]],
			white, Vector3(), Vector3(), 16, [], [0.06, red])
	_extrude([Vector2(1.05, 1.02), Vector2(1.7, 1.3), Vector2(2.45, 1.74), Vector2(2.74, 1.74), Vector2(2.8, 1.0)], 0.07, 0.03, red)
	_tube([Vector3(0, 1.3, 1.7), Vector3(0, 1.74, 2.45), Vector3(0, 1.75, 2.74)], 0.04, white, 6)
	# escape central e tampa do tanque
	_tube([Vector3(-0.18, 0.42, 2.5), Vector3(-0.2, 0.42, 2.86)], 0.05, C_METAL, 8)
	_tube([Vector3(0.18, 0.42, 2.5), Vector3(0.2, 0.42, 2.86)], 0.05, C_METAL, 8)
	_cyl(0.11, 0.11, 0.05, Vector3(0.5, 1.07, 1.7), C_METAL, Vector3(), 12)


# MOTOR X: monoposto de rodas expostas, verde-limao e preto (desenho proprio).
# Asa na frente e atras, pontoes com entrada de ar, suspensao cromada, cornetas do motor
# e o dardo da Lazer & Sport em preto (adesivos em _vehicle_extras).
func _car_motorx(c: Color) -> void:
	var lime := c
	var blk := Color(0.08, 0.08, 0.1)
	_loft([[-2.88, 0.48, 0.05, 0.05, 0.05, 2, 2], [-2.62, 0.5, 0.2, 0.12, 0.12, 2.4, 2.4], [-1.8, 0.56, 0.32, 0.2, 0.18, 2.8, 3],
			[-0.8, 0.64, 0.42, 0.28, 0.24, 3, 3], [0.2, 0.68, 0.48, 0.3, 0.28, 3, 3.5], [1.1, 0.7, 0.46, 0.36, 0.3, 3, 3.5],
			[1.9, 0.68, 0.36, 0.3, 0.26, 3, 3], [2.42, 0.64, 0.22, 0.18, 0.18, 2.5, 2.5], [2.62, 0.62, 0.05, 0.05, 0.05, 2, 2]],
			lime, Vector3(), Vector3(), 26, [[0.42, blk]])
	_ell(Vector3(0.1, 0.1, 0.16), Vector3(0, 0.48, -2.86), blk, 10, 6)      # ponta do bico
	# asa dianteira
	_box(Vector3(2.3, 0.05, 0.42), Vector3(0, 0.27, -2.62), blk)
	_box(Vector3(2.1, 0.04, 0.2), Vector3(0, 0.36, -2.5), blk, Vector3(-14, 0, 0))
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.05, 0.28, 0.52), Vector3(sx * 1.16, 0.36, -2.6), lime)
		_box(Vector3(0.05, 0.2, 0.06), Vector3(sx * 0.16, 0.38, -2.62), blk)
	# pontoes laterais com entrada de ar
	for sx in [-1.0, 1.0]:
		_loft([[-0.5, 0.56, 0.04, 0.04, 0.04], [-0.36, 0.56, 0.2, 0.17, 0.16, 2.5, 3], [0.3, 0.58, 0.24, 0.21, 0.2, 3, 3.5],
				[0.95, 0.58, 0.2, 0.18, 0.17, 3, 3], [1.15, 0.56, 0.05, 0.05, 0.05]], lime, Vector3(sx * 0.6, 0, 0), Vector3(), 16, [[0.42, blk]])
		_ell(Vector3(0.15, 0.12, 0.05), Vector3(sx * 0.6, 0.58, -0.4), blk, 10, 5)
		# suspensao cromada (dois bracos em cada roda)
		_tube([Vector3(sx * 0.28, 0.52, -1.75), Vector3(sx * 0.94, 0.42, -1.62)], 0.028, C_METAL, 6)
		_tube([Vector3(sx * 0.26, 0.64, -1.5), Vector3(sx * 0.94, 0.48, -1.62)], 0.028, C_METAL, 6)
		_tube([Vector3(sx * 0.34, 0.5, 1.35), Vector3(sx * 0.88, 0.52, 1.5)], 0.03, C_METAL, 6)
		_tube([Vector3(sx * 0.32, 0.7, 1.62), Vector3(sx * 0.88, 0.6, 1.5)], 0.03, C_METAL, 6)
		# retrovisor
		_tube([Vector3(sx * 0.36, 0.86, -0.45), Vector3(sx * 0.5, 0.98, -0.48)], 0.018, blk, 5)
		_ell(Vector3(0.08, 0.055, 0.035), Vector3(sx * 0.53, 1.0, -0.48), blk, 8, 5)
	# cabine: borda preta, para-brisa baixinho e volante
	_ell(Vector3(0.32, 0.05, 0.56), Vector3(0, 0.96, 0.25), C_DARK, 14, 5)
	_ell(Vector3(0.3, 0.14, 0.04), Vector3(0, 1.02, -0.36), C_GLASS, 12, 6, Vector3(-30, 0, 0))
	_tube([Vector3(0, 0.95, -0.2), Vector3(0, 1.12, -0.26)], 0.028, C_METAL, 6)
	_xf_push(Vector3(0, 1.14, -0.28), Vector3(65, 0, 0))
	_torus(0.16, 0.028, Vector3(), C_DARK, C_DARK)
	_xf_pop()
	# santo-antonio preto e entrada de ar em cima da cabeca
	_tube([Vector3(-0.3, 0.98, 0.95), Vector3(-0.26, 1.4, 0.98), Vector3(0, 1.5, 1.0), Vector3(0.26, 1.4, 0.98), Vector3(0.3, 0.98, 0.95)], 0.05, blk, 8, [], blk, false)
	_tube([Vector3(0, 1.48, 1.0), Vector3(0, 1.08, 1.6)], 0.04, blk, 6)
	# motor aparente: tampa preta e quatro cornetas cromadas
	_loft([[1.2, 1.02, 0.3, 0.07, 0.02, 3, 4], [2.0, 0.98, 0.26, 0.06, 0.02, 3, 4]], blk, Vector3(), Vector3(), 12)
	for k in 2:
		for sx in [-1.0, 1.0]:
			var mp := Vector3(sx * 0.13, 1.06, 1.42 + k * 0.3)
			_cyl(0.07, 0.055, 0.2, mp + Vector3(0, 0.1, 0), C_METAL, Vector3(), 10)
			_cyl(0.045, 0.045, 0.02, mp + Vector3(0, 0.205, 0), C_DARK, Vector3(), 8)
	# asa traseira com placas laterais verdes (o dardo preto vai nelas)
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.06, 0.6, 0.12), Vector3(sx * 0.3, 1.18, 2.3), blk, Vector3(-12, 0, 0))
		_box(Vector3(0.05, 0.46, 0.66), Vector3(sx * 1.02, 1.42, 2.42), lime)
		_tube([Vector3(sx * 0.12, 0.5, 2.4), Vector3(sx * 0.14, 0.52, 2.78)], 0.05, C_METAL, 8)
	_box(Vector3(2.0, 0.06, 0.52), Vector3(0, 1.52, 2.42), blk, Vector3(-8, 0, 0))
	_box(Vector3(2.0, 0.04, 0.22), Vector3(0, 1.38, 2.6), blk, Vector3(-20, 0, 0))
	_ell(Vector3(0.08, 0.08, 0.03), Vector3(0, 0.66, 2.64), Color(1.0, 0.15, 0.12), 8, 5)      # luz de chuva


# FOGUETE: carro-foguete maluco, com bico, propulsores e aletas
func _car_foguete(c: Color) -> void:
	var c2 := c.lightened(0.35)
	var white := Color(0.97, 0.97, 0.97)
	var fire := Color(1.0, 0.55, 0.1)
	var along := Vector3(90, 0, 0)
	_loft([[-1.05, 0.98, 0.62, 0.62, 0.62], [0.25, 0.98, 0.64, 0.64, 0.64], [1.55, 0.98, 0.6, 0.6, 0.6]], c, Vector3(), Vector3(), 22, [], [], false)
	_loft([[-2.52, 0.98, 0.04, 0.04, 0.04], [-2.3, 0.98, 0.26, 0.26, 0.26], [-1.8, 0.98, 0.48, 0.48, 0.48], [-1.05, 0.98, 0.62, 0.62, 0.62]], white, Vector3(), Vector3(), 22, [], [], false)      # bico
	_ell(Vector3(0.12, 0.12, 0.14), Vector3(0, 0.98, -2.5), Color(1.0, 0.2, 0.2), 10, 6)
	_cyl(0.645, 0.645, 0.22, Vector3(0, 0.98, -0.95), white, along, 16)
	_cyl(0.645, 0.645, 0.22, Vector3(0, 0.98, 1.3), white, along, 16)
	for k in 6:      # faixa quadriculada
		_box(Vector3(0.2, 0.02, 0.21), Vector3(0, 0.98, 1.3) + Vector3(sin(k * TAU / 6.0), cos(k * TAU / 6.0), 0) * 0.648, C_DARK, Vector3(0, 0, -k * 60.0))
	_cyl(0.58, 0.4, 0.55, Vector3(0, 0.98, 1.8), C_METAL, along, 14)                                     # bocal
	_cyl(0.48, 0.34, 0.1, Vector3(0, 0.98, 2.06), fire, along, 12)
	_cyl(0.3, 0.2, 0.1, Vector3(0, 0.98, 2.1), Color(1.0, 0.92, 0.4), along, 10)
	_ell(Vector3(0.42, 0.34, 0.26), Vector3(0, 1.58, -0.82), C_GLASS, 12, 7)                             # para-brisa
	_cyl(0.46, 0.5, 0.12, Vector3(0, 1.58, -0.2), C_DARK, Vector3(), 12)                                 # borda da cabine
	_extrude([Vector2(0.75, 1.5), Vector2(1.75, 2.35), Vector2(2.1, 2.35), Vector2(1.85, 1.5)], 0.1, 0.03, c2)   # aleta de cima
	_cyl(0.02, 0.02, 0.6, Vector3(0, 2.2, 0.3), C_METAL, Vector3(), 4)                                   # antena
	_ball(0.09, Vector3(0, 2.52, 0.3), Color(1.0, 0.2, 0.2), 8, 5)
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.95, 0.09, 1.0), Vector3(sx * 0.95, 0.72, 1.2), c2, Vector3(0, sx * -18, sx * -8))  # asas
		_cyl(0.2, 0.2, 1.5, Vector3(sx * 1.05, 0.95, 1.15), white, along, 10)                            # propulsores
		_cyl(0.2, 0.03, 0.45, Vector3(sx * 1.05, 0.95, 0.18), c, along, 10)
		_cyl(0.24, 0.17, 0.2, Vector3(sx * 1.05, 0.95, 1.98), C_METAL, along, 10)
		_cyl(0.17, 0.12, 0.06, Vector3(sx * 1.05, 0.95, 2.08), fire, along, 8)
		_cyl(0.2, 0.2, 0.05, Vector3(sx * 0.625, 1.02, 0.45), white, Vector3(0, 0, 90), 12)              # escotilhas
		_cyl(0.14, 0.14, 0.07, Vector3(sx * 0.625, 1.02, 0.45), C_GLASS, Vector3(0, 0, 90), 12)
		_cyl(0.05, 0.05, 0.5, Vector3(sx * 0.72, 0.5, -1.0), C_METAL, Vector3(0, 0, sx * 50), 6)
		for k in 4:   # rebites
			_ball(0.045, Vector3(sx * 0.6, 1.2, -0.55 + k * 0.4), C_METAL, 6, 4)
	_cyl(0.06, 0.06, 1.9, Vector3(0, 0.34, -1.0), C_METAL, Vector3(0, 0, 90), 6)
	_cyl(0.07, 0.07, 2.1, Vector3(0, 0.42, 1.25), C_METAL, Vector3(0, 0, 90), 6)


# TUBARAO: carro-tubarao com dentes, olhos, barbatana e cauda
func _car_tubarao(c: Color) -> void:
	var cd := c.darkened(0.18)
	var white := Color(0.97, 0.97, 0.97)
	_extrude([Vector2(-2.6, 0.78), Vector2(-2.2, 1.06), Vector2(-1.0, 1.32), Vector2(0.6, 1.32), Vector2(1.8, 1.02), Vector2(2.4, 0.86),
			Vector2(2.4, 0.62), Vector2(1.6, 0.44), Vector2(-1.8, 0.44), Vector2(-2.5, 0.6)], 1.6, 0.36, c)
	_extrude([Vector2(-2.42, 0.5), Vector2(-2.46, 0.66), Vector2(1.7, 0.68), Vector2(2.25, 0.62), Vector2(1.6, 0.36), Vector2(-1.8, 0.34)], 1.66, 0.32, white)   # barriga
	_box(Vector3(1.15, 0.2, 0.5), Vector3(0, 0.66, -2.3), Color(0.55, 0.05, 0.1))                         # boca
	for k in 6:
		_cyl(0.075, 0.01, 0.17, Vector3(-0.47 + k * 0.188, 0.7, -2.54), white, Vector3(), 5)
		_cyl(0.01, 0.065, 0.14, Vector3(-0.38 + k * 0.188, 0.6, -2.5), white, Vector3(), 5)
	for sx in [-1.0, 1.0]:
		_ball(0.21, Vector3(sx * 0.66, 1.06, -1.72), white, 10, 6)                                        # olhos
		_ball(0.11, Vector3(sx * 0.76, 1.09, -1.86), C_DARK, 8, 5)
		_box(Vector3(0.3, 0.06, 0.34), Vector3(sx * 0.66, 1.27, -1.74), cd, Vector3(18, 0, sx * -28))     # sobrancelha brava
		for k in 3:   # guelras
			_box(Vector3(0.03, 0.36, 0.07), Vector3(sx * 0.805, 0.94, -0.95 + k * 0.22), cd, Vector3(12, 0, 0))
		_box(Vector3(0.8, 0.07, 0.55), Vector3(sx * 1.1, 0.72, -0.25), cd, Vector3(0, sx * 24, sx * -16)) # nadadeiras
		_cyl(0.1, 0.11, 0.45, Vector3(sx * 0.45, 0.5, 2.3), C_METAL, Vector3(90, 0, 0), 8)
		_cyl(0.07, 0.07, 0.47, Vector3(sx * 0.45, 0.5, 2.31), Color(1.0, 0.5, 0.1), Vector3(90, 0, 0), 6)
	_extrude([Vector2(0.55, 1.26), Vector2(1.4, 2.2), Vector2(1.68, 2.2), Vector2(1.62, 1.0)], 0.14, 0.05, cd)   # barbatana
	_extrude([Vector2(2.0, 0.98), Vector2(2.85, 1.95), Vector2(3.02, 1.9), Vector2(2.55, 0.76), Vector2(2.0, 0.66)], 0.14, 0.05, cd)   # cauda
	_extrude([Vector2(2.0, 0.72), Vector2(2.55, 0.78), Vector2(2.92, 0.32), Vector2(2.76, 0.26), Vector2(2.0, 0.5)], 0.14, 0.05, cd)
	_box(Vector3(0.78, 0.05, 0.85), Vector3(0, 1.325, 0.05), C_DARK)                                     # cabine
	_extrude([Vector2(-0.52, 1.3), Vector2(-0.3, 1.68), Vector2(-0.22, 1.66), Vector2(-0.38, 1.3)], 0.9, 0.16, C_GLASS)


# MONSTRAO: caminhonete de rodas gigantes
func _car_monstrao(c: Color) -> void:
	var c2 := c.lightened(0.35)
	var flame := Color(1.0, 0.85, 0.15)
	_box(Vector3(1.3, 0.22, 3.7), Vector3(0, 1.08, 0), C_DARK)                                           # chassi
	for sz in [-1.5, 1.5]:
		_cyl(0.11, 0.11, 2.5, Vector3(0, 0.88, sz), C_METAL, Vector3(0, 0, 90), 8)
		_ball(0.24, Vector3(0, 0.88, sz), C_METAL, 8, 5)
		for sx in [-1.0, 1.0]:      # molas amarelas
			_cyl(0.11, 0.11, 0.62, Vector3(sx * 0.66, 1.22, sz), flame, Vector3(0, 0, sx * 24), 8)
			_cyl(0.05, 0.05, 0.8, Vector3(sx * 0.5, 1.2, sz + 0.2), C_METAL, Vector3(0, 0, sx * 30), 5)
	_extrude([Vector2(-2.2, 1.42), Vector2(-2.26, 1.9), Vector2(-2.0, 2.1), Vector2(2.2, 2.1), Vector2(2.26, 1.46), Vector2(2.0, 1.34), Vector2(-2.0, 1.34)], 1.95, 0.22, c)
	_extrude([Vector2(-0.88, 2.02), Vector2(-0.5, 2.86), Vector2(0.56, 2.86), Vector2(0.78, 2.02)], 1.72, 0.22, c)   # cabine
	_extrude([Vector2(-0.92, 2.14), Vector2(-0.6, 2.76), Vector2(-0.5, 2.76), Vector2(-0.8, 2.14)], 1.5, 0.16, C_GLASS)   # para-brisa
	_extrude([Vector2(0.6, 2.76), Vector2(0.78, 2.18), Vector2(0.7, 2.18), Vector2(0.52, 2.76)], 1.4, 0.14, C_GLASS)
	_box(Vector3(1.55, 0.05, 1.25), Vector3(0, 2.11, 1.45), C_DARK)                                      # cacamba
	_box(Vector3(0.95, 0.04, 0.8), Vector3(0, 2.865, 0.03), C_DARK)                                      # teto solar
	_box(Vector3(1.45, 0.42, 0.08), Vector3(0, 1.72, -2.27), C_DARK)                                     # grade
	for k in 5:
		_box(Vector3(0.06, 0.4, 0.1), Vector3(-0.5 + k * 0.25, 1.72, -2.28), C_METAL)
	_box(Vector3(2.2, 0.24, 0.28), Vector3(0, 1.32, -2.36), C_METAL)                                     # para-choques
	_box(Vector3(2.2, 0.2, 0.22), Vector3(0, 1.34, 2.32), C_METAL)
	_box(Vector3(1.0, 0.03, 0.9), Vector3(0, 2.115, -1.45), c2)                                          # capo
	_extrude([Vector2(-1.75, 2.1), Vector2(-1.7, 2.34), Vector2(-1.15, 2.34), Vector2(-1.05, 2.1)], 0.6, 0.1, C_METAL)   # tomada de ar
	for sx in [-1.0, 1.0]:
		_ball(0.2, Vector3(sx * 0.72, 1.82, -2.22), Color(1.0, 0.97, 0.7), 10, 6)
		_box(Vector3(0.04, 0.46, 0.78), Vector3(sx * 0.865, 2.46, 0.02), C_GLASS)                         # janelas
		_cyl(0.1, 0.1, 1.3, Vector3(sx * 1.0, 2.6, 0.95), C_METAL, Vector3(), 8)                          # escapamentos altos
		_cyl(0.13, 0.1, 0.16, Vector3(sx * 1.0, 3.28, 0.95), C_DARK, Vector3(), 8)
		_cyl(0.07, 0.07, 1.25, Vector3(sx * 0.7, 2.7, 0.85), C_METAL, Vector3(), 6)                       # santantonio
		_box(Vector3(0.24, 0.16, 0.06), Vector3(sx * 0.78, 1.78, 2.27), Color(1.0, 0.15, 0.15))
		# chamas pintadas na lateral
		_extrude([Vector2(-2.0, 1.5), Vector2(-0.3, 1.72), Vector2(-2.0, 1.98)], 0.03, 0.0, flame, Vector3(sx * 0.985, 0, 0))
		_extrude([Vector2(-2.0, 1.58), Vector2(-0.9, 1.72), Vector2(-2.0, 1.88)], 0.04, 0.0, Color(1.0, 0.45, 0.1), Vector3(sx * 0.99, 0, 0))
		_extrude([Vector2(-0.9, 1.5), Vector2(0.5, 1.62), Vector2(-0.9, 1.74)], 0.03, 0.0, flame, Vector3(sx * 0.985, 0, 0))
		_cyl(0.3, 0.3, 0.04, Vector3(sx * 0.985, 1.72, 1.35), Color.white, Vector3(0, 0, 90), 14)         # numero
		_cyl(0.19, 0.19, 0.06, Vector3(sx * 0.985, 1.72, 1.35), c2, Vector3(0, 0, 90), 14)
	_cyl(0.07, 0.07, 1.47, Vector3(0, 3.3, 0.85), C_METAL, Vector3(0, 0, 90), 6)
	for k in 4:      # farois de milha
		_ball(0.15, Vector3(-0.54 + k * 0.36, 3.46, 0.82), Color(1.0, 0.95, 0.6), 8, 5)
		_cyl(0.17, 0.17, 0.12, Vector3(-0.54 + k * 0.36, 3.46, 0.9), C_DARK, Vector3(90, 0, 0), 8)


# CALHAMBEQUE: carro antigo maluco, com buzina, chamine e bau
func _car_calhambeque(c: Color) -> void:
	var c2 := c.lightened(0.35)
	var wood := Color(0.55, 0.34, 0.16)
	_box(Vector3(1.3, 0.16, 3.7), Vector3(0, 0.62, -0.05), C_DARK)                                       # chassi
	_extrude([Vector2(-2.0, 0.68), Vector2(-2.0, 1.3), Vector2(-1.85, 1.44), Vector2(-0.8, 1.44), Vector2(-0.8, 0.68)], 1.0, 0.14, c)   # capo
	_box(Vector3(0.05, 0.03, 1.15), Vector3(0, 1.45, -1.4), C_GOLD)
	for sx in [-1.0, 1.0]:
		for k in 4:   # respiros do motor
			_box(Vector3(0.03, 0.4, 0.07), Vector3(sx * 0.505, 1.05, -1.75 + k * 0.24), C_DARK)
	_box(Vector3(0.98, 0.8, 0.12), Vector3(0, 1.06, -2.04), C_GOLD)                                      # radiador
	_box(Vector3(0.76, 0.58, 0.05), Vector3(0, 1.04, -2.11), C_DARK)
	_ball(0.09, Vector3(0, 1.52, -2.02), C_GOLD, 8, 5)
	_extrude([Vector2(-0.8, 0.68), Vector2(-0.8, 1.58), Vector2(1.25, 1.58), Vector2(1.45, 0.68)], 1.55, 0.16, c)   # cabine
	_box(Vector3(1.2, 0.05, 1.3), Vector3(0, 1.585, 0.3), C_DARK)
	_extrude([Vector2(0.55, 1.5), Vector2(0.6, 1.95), Vector2(0.85, 1.95), Vector2(0.95, 1.5)], 1.15, 0.12, wood)   # banco
	_box(Vector3(1.36, 0.78, 0.05), Vector3(0, 2.0, -0.76), C_GLASS)                                     # para-brisa
	_box(Vector3(1.46, 0.07, 0.07), Vector3(0, 2.4, -0.76), C_GOLD)
	for sx in [-1.0, 1.0]:
		_cyl(0.045, 0.045, 0.95, Vector3(sx * 0.7, 2.05, -0.76), C_GOLD, Vector3(), 6)                    # colunas do teto
		_cyl(0.045, 0.045, 0.95, Vector3(sx * 0.7, 2.05, 1.15), C_GOLD, Vector3(), 6)
		_extrude([Vector2(-2.22, 1.08), Vector2(-2.0, 1.28), Vector2(-1.0, 1.28), Vector2(-0.8, 1.08), Vector2(-0.85, 1.02), Vector2(-2.17, 1.02)],
				0.36, 0.08, C_DARK, Vector3(sx * 0.98, 0, 0))                                                  # para-lamas
		_extrude([Vector2(0.56, 1.22), Vector2(0.78, 1.42), Vector2(1.82, 1.42), Vector2(2.04, 1.22), Vector2(1.98, 1.16), Vector2(0.62, 1.16)],
				0.36, 0.08, C_DARK, Vector3(sx * 0.98, 0, 0))
		_box(Vector3(0.34, 0.06, 1.45), Vector3(sx * 0.98, 0.72, -0.1), wood)                             # estribo
		_cyl(0.2, 0.22, 0.24, Vector3(sx * 0.74, 1.18, -1.98), C_GOLD, Vector3(90, 0, 0), 12)             # farois de latao
		_ball(0.17, Vector3(sx * 0.74, 1.18, -2.08), Color(1.0, 0.97, 0.7), 10, 6)
		_cyl(0.18, 0.18, 0.04, Vector3(sx * 0.78, 1.15, 0.3), Color.white, Vector3(0, 0, 90), 12)
		_box(Vector3(0.2, 0.2, 0.06), Vector3(sx * 0.55, 1.0, 1.47), Color(1.0, 0.15, 0.15))
	_extrude([Vector2(-1.0, 2.5), Vector2(-0.94, 2.64), Vector2(1.36, 2.64), Vector2(1.42, 2.5)], 1.7, 0.1, c2)   # teto
	for k in 7:      # franja do teto
		_ball(0.07, Vector3(-0.78 + k * 0.26, 2.47, -0.98), C_GOLD, 6, 4)
	_cyl(0.05, 0.2, 0.42, Vector3(0.86, 1.62, -0.95), C_GOLD, Vector3(90, 0, 0), 10)                     # buzina
	_ball(0.13, Vector3(0.86, 1.62, -0.66), C_DARK, 8, 5)
	_cyl(0.08, 0.08, 0.75, Vector3(-0.3, 1.8, -1.35), C_METAL, Vector3(), 8)                             # chamine
	_cyl(0.11, 0.08, 0.12, Vector3(-0.3, 2.2, -1.35), C_DARK, Vector3(), 8)
	_ball(0.17, Vector3(-0.3, 2.45, -1.3), Color(0.92, 0.92, 0.95), 8, 5)                                 # fumacinha
	_ball(0.23, Vector3(-0.28, 2.78, -1.16), Color(0.92, 0.92, 0.95), 8, 5)
	_ball(0.15, Vector3(-0.34, 3.05, -0.98), Color(0.92, 0.92, 0.95), 8, 5)
	_box(Vector3(1.05, 0.55, 0.55), Vector3(0, 1.0, 1.78), wood)                                         # bau
	_box(Vector3(1.09, 0.08, 0.59), Vector3(0, 1.1, 1.78), C_GOLD)
	_box(Vector3(0.14, 0.16, 0.04), Vector3(0, 1.0, 2.07), C_GOLD)
	_cyl(0.3, 0.3, 0.06, Vector3(0, 1.55, -0.42), C_DARK, Vector3(62, 0, 0), 10)                         # volante


# fumaca dos pneus traseiros (aparece no drift)
func _vehicle_extras() -> void:
	if model_i == 0:      # Speed: dardo colorido da Lazer & Sport na barbatana e no capo
		var dt := _tex_mip("res://dardo.png")
		for sx in [-1.0, 1.0]:
			_decal(model, dt, Vector3(sx * 0.045, 1.37, 2.36), Vector3(sx, 0, 0), 0.4)
		_decal(model, dt, Vector3(0, 0.962, -1.55), Vector3(0, 1, -0.06), 0.4)
	elif model_i == 1:    # Motor X: o dardo em preto no bico, nos pontoes e nas placas da asa
		var db := _tex_mip("res://dardo_preto.png")
		_decal(model, db, Vector3(0, 0.818, -1.5), Vector3(0, 1, -0.16), 0.3)
		for sx in [-1.0, 1.0]:
			_decal(model, db, Vector3(sx * 0.845, 0.6, 0.32), Vector3(sx, 0, 0), 0.34)
			_decal(model, db, Vector3(sx * 1.05, 1.42, 2.42), Vector3(sx, 0, 0), 0.36)
	smoke.clear()
	for sx in [-1.0, 1.0]:
		var p := _particles(10, 0.55, 1.5, Color(0.95, 0.95, 0.98, 0.75))
		p.local_coords = false
		p.direction = Vector3(0, 0.6, 1)
		p.spread = 30.0
		p.initial_velocity = 2.5
		p.gravity = Vector3(0, 2.0, 0)
		p.translation = Vector3(sx * 0.95, 0.3, 1.7)
		player.add_child(p)
		smoke.append(p)


func _center(c0: float, c1: float, _ground: Color) -> void:
	_road(c0, c1)


func _start_vars() -> void:
	turbo_t = 0.0
	safe_t = 0.0
	spin = 0.0
	skid_t = 0.0
	rank = 8
	last_rank = 8
	boosts = 3
	boost_t = 0.0
	drift_t = 0.0
	drift_pay = 0.0
	drifts = 0
	vy = 0.0
	roll_p = -1.0
	win_speed = 0.0
	rivals.clear()
	# grade de largada: os rivais em pares na frente do jogador (ele larga em ultimo, no meio).
	# Corrida de verdade: cada rival tem o seu ritmo (os da frente sao mais rapidos), desvia ou
	# bate nos obstaculos, roda no oleo, pula as rampas e se esbarra com os outros.
	# Para ganhar e preciso usar o turbo, pegar as rampas de turbo e fugir dos cones.
	var vn: float = BASE_SPEED + theme_i * 1.5
	for k in 7:
		var gap: float = 8.0 + int(k / 2) * 8.0 + (4.0 if k % 2 == 1 else 0.0)
		var n := MeshInstance.new()
		var mi: int = (k + 1) % MODELS.size()
		var hi := _vehicle_mesh(RIVAL_COLORS[k], true, mi)
		var mid := _vehicle_mesh(RIVAL_COLORS[k], true, mi, false, true)
		var lo := _vehicle_mesh(RIVAL_COLORS[k], true, mi, true)
		n.mesh = lo
		n.material_override = gmat
		objs_root.add_child(n)
		var gl: float = -2.7 if k % 2 == 0 else 2.7
		rivals.append({"n": n, "d": gap, "v": vn * RIVAL_RITMO[k], "ph": randf() * TAU, "lat": gl, "hi": hi, "mid": mid, "lo": lo,
				"surge": 0.0, "s": 0.0, "gl": gl, "go": 0.0, "off": 0.0, "pv": 0.0,
				"spin": 0.0, "spt": 1.0, "sd": 1.0, "oi": 0, "dg": 0.0, "dgt": 0.0, "dgk": 0.0, "blk": 0.0, "bo": 0.0,
				"skill": RIVAL_ESPERTO[k], "agr": k % 3 == 1, "jy": 0.0, "jv": 0.0, "roll": -1.0, "bk": 0.0})
	_bm = model_i      # os rivais usam outras malhas: o piloto volta a sentar no carro escolhido
	_rivals(0.0)


func _gen_level() -> void:
	var d := 70.0
	while d < level_len - 60.0:
		var li := randi() % 3
		var lane: float = LANES[li]
		var other: float = LANES[(li + 1 + randi() % 2) % 3]
		match randi() % 7:
			6:      # zigue-zague de cones: escolher a brecha certa
				_obj("cone", d + 6.0, LANES[0], 0.0, 0.5)
				_obj("cone", d + 14.0, LANES[2], 0.0, 0.5)
				_obj("cone", d + 22.0, LANES[1], 0.0, 0.5)
				for i in 6:
					_coin(d + 4.0 + i * 3.4, [2.2, 2.2, -2.2, -2.2, 2.2, 2.2][i])
			0, 1:
				for i in 6:
					_coin(d + i * 3.0, lane)
			2:
				for i in 9:
					_coin(d + i * 2.6, sin(i * 0.75) * 4.2)
			3:
				_obj("cone", d + 8.0, lane, 0.0, 0.5)
				_obj("cone", d + 8.0, lane + (1.3 if lane <= 0.0 else -1.3), 0.0, 0.5)
				for i in 5:
					_coin(d + i * 3.0, other)
			4:
				_obj("turbo", d + 6.0, lane, 0.0, 1.3, umat)
				for i in 4:
					_coin(d + 12.0 + i * 3.5, lane)
			5:
				if randf() < 0.5:
					_obj("puddle", d + 8.0, lane, 0.0, 1.2)
					for i in 5:
						_coin(d + i * 3.0, other)
				else:      # rampa de pirueta, com moedas no ar
					_obj("jump", d + 4.0, lane, 0.0, 1.4)
					for i in 6:
						var t: float = 0.1 + i * 0.12
						_coin(d + 6.0 + BASE_SPEED * t, lane, 1.0 + JUMP * t - 0.5 * GRAVITY * t * t)
		d += 30.0


func m_cone() -> void:
	_box(Vector3(0.9, 0.08, 0.9), Vector3(0, 0.04, 0), Color(1.0, 0.45, 0.1))
	_cyl(0.19, 0.38, 0.5, Vector3(0, 0.33, 0), Color(1.0, 0.45, 0.1))
	_cyl(0.13, 0.19, 0.2, Vector3(0, 0.68, 0), Color.white)
	_cyl(0.04, 0.13, 0.3, Vector3(0, 0.93, 0), Color(1.0, 0.45, 0.1))


func m_turbo() -> void:
	_box(Vector3(3.2, 0.06, 4.0), Vector3(0, 0.04, 0), Color(0.1, 0.8, 1.0))
	for k in 3:
		_box(Vector3(1.6, 0.08, 0.35), Vector3(-0.55, 0.08, -1.0 + k * 1.1), Color(1.0, 0.95, 0.2), Vector3(0, 40, 0))
		_box(Vector3(1.6, 0.08, 0.35), Vector3(0.55, 0.08, -1.0 + k * 1.1), Color(1.0, 0.95, 0.2), Vector3(0, -40, 0))


func m_jump() -> void:
	_box(Vector3(3.6, 0.25, 4.4), Vector3(0, 0.66, 0), Color(0.95, 0.2, 0.2), Vector3(17, 0, 0))
	for k in 4:
		_box(Vector3(0.45, 0.27, 4.4), Vector3(-1.35 + k * 0.9, 0.67, 0), Color.white, Vector3(17, 0, 0))
	_box(Vector3(3.6, 1.3, 0.2), Vector3(0, 0.65, -2.05), Color(0.12, 0.12, 0.15))
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.2, 1.3, 0.2), Vector3(sx * 1.7, 0.65, -2.05), Color(1.0, 0.85, 0.2))


func m_puddle() -> void:      # mancha de oleo: preta, irregular, com brilho furta-cor por cima
	var oil := Color(0.035, 0.03, 0.05)
	_cyl(1.55, 1.55, 0.04, Vector3(0, 0.025, 0), oil, Vector3(), 14)
	_cyl(1.05, 1.05, 0.04, Vector3(1.0, 0.026, 0.7), oil, Vector3(), 12)
	_cyl(0.95, 0.95, 0.04, Vector3(-0.9, 0.027, -0.8), oil, Vector3(), 12)
	_cyl(0.6, 0.6, 0.04, Vector3(1.55, 0.028, -0.6), oil, Vector3(), 10)
	_cyl(0.5, 0.5, 0.04, Vector3(-1.3, 0.029, 0.9), oil, Vector3(), 10)
	for p in [[0.18, Vector3(2.1, 0.0, 0.2)], [0.14, Vector3(-1.9, 0.0, -0.1)], [0.12, Vector3(0.3, 0.0, 1.95)], [0.15, Vector3(-0.4, 0.0, -1.95)]]:
		_cyl(p[0], p[0], 0.04, p[1] + Vector3(0, 0.025, 0), oil, Vector3(), 8)      # respingos
	# reflexo de arco-iris do oleo (roxo, azul-petroleo e dourado bem escuros)
	_cyl(0.75, 0.75, 0.04, Vector3(-0.3, 0.05, 0.2), Color(0.2, 0.08, 0.3), Vector3(), 12)
	_cyl(0.45, 0.45, 0.04, Vector3(0.45, 0.06, -0.25), Color(0.05, 0.24, 0.26), Vector3(), 10)
	_cyl(0.3, 0.3, 0.04, Vector3(1.0, 0.055, 0.8), Color(0.3, 0.24, 0.05), Vector3(), 8)
	_cyl(0.12, 0.12, 0.04, Vector3(-0.55, 0.07, 0.45), Color(0.55, 0.55, 0.65), Vector3(), 6)      # brilho


func _hit(o: Dictionary) -> void:
	match o.t:
		"cone":
			if py > 0.9:
				return
			o.on = false
			var n: MeshInstance = o.n
			var tw := n.create_tween()
			tw.tween_property(n, "translation", n.translation + Vector3(rand_range(-4, 4), 5.0, -10.0), 0.5)
			tw.parallel().tween_property(n, "rotation", Vector3(5, 3, 4), 0.5)
			tw.tween_callback(self, "_hide_obj", [o])
			if safe_t <= 0.0:
				speed *= 0.5
				shake = 0.5
				squash = 1.0
				safe_t = 0.8
				_hurt(0.9)
				_play_snd("cone", rand_range(0.92, 1.08))
				_say("Ops!")
		"turbo":
			o.on = false
			turbo_t = 2.2
			squash = 0.6
			_portal_fx(player.translation + Vector3(0, 1.4, -2.5))
			_play_snd("turbo")
			_say("TURBO!")
		"jump":
			if py <= 0.05:
				vy = JUMP
				air_T = 2.0 * JUMP / GRAVITY
				roll_p = 0.0
				_play_snd("turbo", 1.3)
				_say("Uhuu!")
		"puddle":      # oleo: derrapa, rabeia e perde velocidade
			if py > 0.6:
				return
			o.on = false
			skid_s = 1.0 if randf() < 0.5 else -1.0
			skid_t = 1.3
			speed *= 0.55
			push_v = skid_s * 6.0      # escorrega de lado
			m_roll_v += skid_s * 0.8
			shake = 0.3
			if safe_t <= 0.0:
				safe_t = 0.7
				_hurt(0.8)
			_play_snd("oleo", rand_range(0.95, 1.05))


# batida: quem vinha logo atras aproveita e passa (perde posicao, mas da para recuperar)
func _on_hurt() -> void:
	var n := 0
	for r in rivals:
		var gap: float = pd - r.d
		if gap > 0.0 and gap < 40.0 and n < 2:
			r.surge = 2.6
			n += 1


# ritmo de cada rival (o ultimo da lista larga na pole) e a chance de desviar de um obstaculo
const RIVAL_RITMO := [1.04, 1.07, 1.1, 1.13, 1.16, 1.2, 1.24]
const RIVAL_ESPERTO := [0.8, 0.85, 0.78, 0.9, 0.82, 0.92, 0.88]


func _rivals(dt: float) -> void:
	rank = 1
	bump_t = max(0.0, bump_t - dt)
	var racing: bool = state != PLAY or count_t <= 0.0      # na contagem ficam parados na grade
	var live: bool = racing and dt > 0.0
	# so o rival mais perto usa a malha caprichada; os outros a media ou a leve
	var near_i := -1
	var near_d := 11.0
	for i in rivals.size():
		var a: float = abs(rivals[i].d - pd)
		if a < near_d:
			near_d = a
			near_i = i
	var ri := 0
	for r in rivals:
		r.surge = max(0.0, r.surge - dt)
		r.bk = max(0.0, r.bk - dt)
		if live:      # arrancam do zero e vao saindo da grade para a sua linha
			var rel: float = r.d - pd
			# longe na frente alivia um pouco, longe atras aperta: a disputa fica sempre por perto
			var band: float = clamp(-rel / 2000.0, 0.0, 0.06) - clamp(rel / 2600.0, 0.0, 0.06)
			var want: float = r.v * (1.0 + band) + (15.0 if r.surge > 0.0 else 0.0)
			if r.spin > 0.0:
				want = r.v * 0.5
			r.s = move_toward(r.s, want, dt * (22.0 if r.surge > 0.0 or r.s > want else 9.0))
			r.go = min(1.0, r.go + dt * 0.3)
			if state == PLAY:
				_rival_road(r, dt)
		r.d += r.s * pace * dt      # o mesmo ajuste de ritmo do jogador: quem anda mais rapido chega na frente
		r.pv = lerp(r.pv, 0.0, min(1.0, dt * 4.0))
		r.off = (r.off + r.pv * dt) * (1.0 - min(1.0, dt * 0.7))      # depois do empurrao volta devagar
		r.dgk -= dt
		if r.dgk <= 0.0:
			r.dgt = 0.0
		r.dg = move_toward(r.dg, r.dgt, dt * 5.0)
		var g: float = r.go * r.go * (3.0 - 2.0 * r.go)
		r.lat = _rv_lat(r, lerp(r.gl, sin(t_all * 0.6 + r.ph) * 4.2, g) + r.off + r.dg + r.bo)
		# pulo da rampa (alguns dao pirueta)
		if r.jy > 0.0 or r.jv > 0.0:
			r.jv -= GRAVITY * dt
			r.jy += r.jv * dt
			if r.jy <= 0.0:
				r.jy = 0.0
				r.jv = 0.0
				r.roll = -1.0
		var n: MeshInstance = r.n
		n.translation = _pos(r.d, r.lat, r.jy + abs(sin(t_all * 15.0 + r.ph)) * 0.03 * min(1.0, r.s * 0.2))
		# os rivais tambem viram o carro para onde vao e balancam na curva
		var dl: float = cos(t_all * 0.6 + r.ph) * 2.5 * g + r.pv
		var sa := 0.0
		if r.spin > 0.0:      # rodando: um giro inteiro, rapido no comeco e freando no fim
			r.spin = max(0.0, r.spin - dt)
			var u: float = 1.0 - r.spin / r.spt
			sa = r.sd * TAU * (1.0 - (1.0 - u) * (1.0 - u))
		var rz := 0.0
		if r.roll >= 0.0 and r.jy > 0.0:
			var pu: float = clamp((JUMP - r.jv) / (2.0 * JUMP), 0.0, 1.0)
			rz = TAU * pu * pu * (3.0 - 2.0 * pu)
		n.rotation = Vector3(clamp(-r.jv * 0.02, -0.2, 0.2) if r.jy > 0.0 else 0.0, _yaw(r.d) - atan(dl / max(r.s, 6.0)) + sa, dl * 0.014 + rz)
		n.visible = r.d - pd < cam.far and r.d - pd > -CAM_BACK - 6.0
		var m_want: Mesh = r.lo
		if ri == near_i:
			m_want = r.hi
		elif abs(r.d - pd) < 30.0:
			m_want = r.mid
		if n.mesh != m_want:
			n.mesh = m_want
		ri += 1
		if r.d > pd:
			rank += 1
		if state == PLAY and count_t <= 0.0:
			var hit: float = _esbarra(r, 4.0, 2.0, "lataria", 1.0)
			if hit > 9.0 and safe_t <= 0.0:
				safe_t = 1.0      # batida forte: o susto (meio transparente) e quem vem atras aproveita
				_hurt(0.8)
			if hit > 11.0 and r.spin <= 0.0 and r.d > pd:      # pancada forte por tras: o rival roda
				_rival_spin(r, 0.9, 1.0 if r.lat > lat else -1.0)
	if live and state == PLAY:
		_rivals_bump(dt)


# o rival na pista: olha os obstaculos da frente, desvia (se for esperto) ou bate e roda;
# rampa de turbo da um tiro, rampa de pulo faz voar. Alguns "fecham a porta" para o jogador.
func _rival_road(r: Dictionary, dt: float) -> void:
	var n_objs := objs.size()
	while r.oi < n_objs and objs[r.oi].d < r.d - 2.0:
		r.oi += 1
	var i: int = r.oi
	while i < n_objs:
		var o: Dictionary = objs[i]
		i += 1
		var dd: float = o.d - r.d
		if dd > 22.0:
			break
		if not o.on or o.t == "coin":
			continue
		var dl: float = o.lat - r.lat
		var wid: float = o.r + 1.1
		var bad: bool = o.t == "cone" or o.t == "puddle"
		if bad and dd > 5.0 and abs(dl) < wid + 0.6 and r.dgk <= 0.0:
			r.dgk = 1.5      # decide uma vez: desvia ou nao
			if randf() < r.skill:
				var away: float = -sign(dl) if abs(dl) > 0.2 else (1.0 if r.lat < 0.0 else -1.0)
				r.dgt = clamp(r.dg + away * (wid + 0.9 - abs(dl)), -4.5, 4.5)
		if abs(dd) > 1.3 or abs(dl) > wid or r.jy > 0.6:
			continue
		var near: bool = abs(r.d - pd) < 45.0
		match o.t:
			"cone":
				o.on = false
				var cn: MeshInstance = o.n
				var tw := cn.create_tween()
				tw.tween_property(cn, "translation", cn.translation + Vector3(rand_range(-4, 4), 5.0, -10.0), 0.5)
				tw.parallel().tween_property(cn, "rotation", Vector3(5, 3, 4), 0.5)
				tw.tween_callback(self, "_hide_obj", [o])
				_rival_spin(r, 1.1, 1.0 if dl < 0.0 else -1.0)
				if near:
					_play_snd("cone", rand_range(0.85, 0.95))
			"puddle":      # oleo continua la: o jogador tambem pode escorregar
				if r.spin <= 0.0:
					_rival_spin(r, 1.3, 1.0 if randf() < 0.5 else -1.0)
					if near:
						_play_snd("oleo", rand_range(0.9, 1.0))
			"turbo":
				r.surge = max(r.surge, 1.8)
			"jump":
				if r.jy <= 0.0:
					r.jv = JUMP
					r.jy = 0.01
					r.roll = 0.0 if randf() < 0.6 else -1.0
	# fecha a porta: o jogador vem mais rapido logo atras e o rival entra na frente dele
	# (no maximo 2 s, depois descansa 3 s: da para passar com jeito)
	r.blk -= dt
	var ahead: float = r.d - pd
	var can: bool = r.agr and r.spin <= 0.0 and r.jy <= 0.0 and ahead > 3.5 and ahead < 16.0 and speed > r.s + 1.0
	if can and r.blk <= -3.0:
		r.blk = 2.0
	var want_bo := 0.0
	if can and r.blk > 0.0:
		var g: float = r.go * r.go * (3.0 - 2.0 * r.go)
		var base_l: float = lerp(r.gl, sin(t_all * 0.6 + r.ph) * 4.2, g) + r.off + r.dg
		want_bo = clamp(lat - base_l, -2.6, 2.6)
	r.bo = move_toward(r.bo, want_bo, dt * 2.2)
	r.blk = max(r.blk, -3.0)


func _rival_spin(r: Dictionary, t: float, side: float) -> void:
	r.spin = t
	r.spt = t
	r.sd = side
	r.s *= 0.65
	r.pv += side * 3.0


# rivais esbarram entre si: empurram para o lado, o de tras perde velocidade e, se vier muito rapido, o da frente roda
func _rivals_bump(_dt: float) -> void:
	_rivals_touch(3.8, 1.9, 3.2, 1.07)


func _menu_tick(_dt: float) -> void:
	if state == PLAY:      # contagem: a grade de largada aparece parada na frente
		_rivals(0.0)
		return
	for r in rivals:      # no menu os rivais saem da frente da vitrine
		r.n.visible = false


func _play(dt: float) -> void:
	turbo_t -= dt
	if boosts < 3:
		boost_t += dt
		if boost_t > 7.0:
			boost_t = 0.0
			boosts += 1
	safe_t -= dt
	var target := BASE_SPEED + theme_i * 1.5 + (12.0 if turbo_t > 0.0 else 0.0)
	speed = move_toward(speed, target, dt * (24.0 if turbo_t > 0.0 else 10.0))
	pd += speed * dt
	_drive(12.0, ROAD_HALF - 1.1, dt)
	spin = move_toward(spin, 0.0, dt * 9.0)
	if skid_t > 0.0:      # derrapando no oleo: o rabo vai e volta, cada vez menos, e o carro escorrega
		skid_t = max(0.0, skid_t - dt)
		var k: float = skid_t / 1.3
		spin = sin((1.3 - skid_t) * 11.0) * 0.55 * k * skid_s
		speed = min(speed, BASE_SPEED * (0.55 + 0.45 * (1.0 - k)))
	# pulo com pirueta
	var roll_z := 0.0
	if py > 0.0 or vy > 0.0:
		vy -= GRAVITY * dt
		py += vy * dt
		if roll_p >= 0.0:
			roll_p = min(1.0, roll_p + dt / air_T)
			roll_z = TAU * _ease(roll_p)
		if py <= 0.0:
			py = 0.0
			vy = 0.0
			squash = 0.7
			shake = 0.2
			m_susp_v = -2.6      # a suspensao afunda no pouso e volta
			m_pitch_v -= 0.8
			if roll_p >= 0.0:
				roll_p = -1.0
				run_coins += 3
				drifts += 1
				_burst_at(player.translation + Vector3(0, 1.0, 0))
				_play_snd("good", 1.2)
				_say("Pirueta! +3")
				_pop_txt(player.translation + Vector3(0, 2.2, 0), "+3")
				_cheer(1.3, 2)
	# drift: volante bem virado em velocidade = derrapagem com fumaca, moedas e turbinho no final
	var sliding: bool = abs(steer) > 0.7 and speed > BASE_SPEED * 0.8 and py <= 0.0
	if sliding:
		if drift_t < 0.3 and drift_t + dt >= 0.3:      # so quando a curva firma (som de vento, nao de freio)
			_play_snd("stunt", rand_range(0.96, 1.06))
		drift_t += dt
		drift_pay += dt
		if drift_pay > 0.9:
			drift_pay = 0.0
			run_coins += 2
			_say("Drift! +2")
	else:
		if drift_t > 1.0:      # soltou depois de um bom drift: ganha um empurrao
			turbo_t = max(turbo_t, 0.9)
			drifts += 1
			_play_snd("turbo", 1.2)
			if drift_t > 1.8:
				_cheer(1.0, 4)
		drift_t = 0.0
		drift_pay = 0.0
	for p in smoke:
		p.emitting = sliding or skid_t > 0.35      # pneu cantando no oleo tambem solta fumaca
	var slide: float = clamp(drift_t * 2.0, 0.0, 1.0)
	# carroceria: rola para fora na curva, empina na arrancada/turbo, mergulha na freada
	var air_pitch: float = clamp(vy * 0.018, -0.22, 0.25) if py > 0.0 else 0.0
	_body(dt, steer * (0.05 + 0.05 * slide) + clamp(lat_a * 0.0035, -0.06, 0.06),
			(0.045 if turbo_t > 0.0 else 0.0) + clamp(m_acc * 0.006, -0.1, 0.09))
	model.rotation = Vector3(m_pitch + air_pitch, spin - head_a * (0.8 + 0.9 * slide), m_roll + roll_z)
	m_lift = sin(PI * clamp(roll_p, 0.0, 1.0)) * 0.6 if py > 0.0 else 0.0
	trail.color = Color(0.3, 0.8, 1.0) if turbo_t > 0.0 else TRAIL_COLOR
	_rivals(dt)
	if rank < last_rank:
		_play_snd("pass")
		_say("%dº lugar!" % rank)
		if rank == 1:
			_cheer(1.6, 0)      # assumiu a ponta: olha para tras sorrindo
		elif rank <= 3:
			_cheer(1.1)
	elif rank > last_rank and state == PLAY:
		_play_snd("no")
		_say("Caiu para %dº!" % rank)
	last_rank = rank


func _win_tick(dt: float) -> void:
	var skid: float = _ease(win_t / 1.1)
	model.rotation = model.rotation.linear_interpolate(Vector3(m_pitch, -1.25 * skid, m_roll + sin(skid * PI) * 0.09), min(1.0, dt * 8.0))
	for p in smoke:
		p.emitting = win_t < 1.2 and speed > 2.0
	var keep := rank
	_rivals(dt)
	rank = keep


# festa de chegada: podio com os tres primeiros (o jogador no seu degrau)
func _finale_start() -> void:
	var rs := rivals.duplicate()
	rs.sort_custom(self, "_by_d")
	rs.invert()
	var top := []
	var ri := 0
	for k in 3:
		if k + 1 == rank:
			top.append("me")
		else:
			top.append(rs[ri].hi)
			ri += 1
	_podium_start(top, rank, 1.0)


func _finale_tick(dt: float) -> void:
	for r in rivals:
		r.n.visible = false
	for p in smoke:
		p.emitting = false
	_podium_tick(dt)


func _hud_text() -> String:
	return "%dº de 8   Turbo x%d" % [rank, boosts]


func _finish_stars() -> int:
	return 3 if rank == 1 else (2 if rank <= 3 else 1)


func _finish_text() -> String:
	return "Campeão! 1º lugar!" if rank == 1 else "Você chegou em %dº lugar!" % rank

# =====================================================================
#  BASE COMUM (igual nos 3 jogos): controle, cenarios, HUD, sons, save
#  Feito para Godot 3.6 + GLES2 em TV Box fraca (Mali-450):
#   - sem sombras, luz por vertice, 1 material para quase tudo
#   - cenario fundido em blocos de 100 m (poucas draw calls)
#   - neblina + camera com alcance curto, render em 1280x720
#   - sombras e degrades "assados" na cor dos vertices (custo zero)
#   - qualidade adaptativa: se o FPS cair, reduz a distancia de visao
# =====================================================================

enum { MENU, PLAY, WIN, SPLASH, LOAD }

const MARCA := "LAZER & SPORT"   # nome que aparece na abertura e no menu
# Para usar o seu logotipo de verdade, coloque um arquivo logo.png na pasta do projeto.

# ---- maquina de ficha ----
const MODO_FICHA := false          # false = jogo livre (padrao); true = so joga com credito (maquina com moedeiro/ficheiro)
const TEMPO_ESCOLHA := 10.0        # segundos para escolher; depois o jogo confirma sozinho
const TECLAS_FICHA := [KEY_5, KEY_C, KEY_KP_5, KEY_F1]   # teclas que o moedeiro/noteiro aciona (Pico como teclado)
const JOY_FICHA := [8, 9, 11, 28, 29, 31]  # botoes ligados ao moedeiro: cada pulso = 1 credito (Zero Delay: K9, K10 e K12; no Android a placa conta a partir de 20)
const TECLAS_CONFIG := [KEY_9, KEY_KP_9, KEY_F9]   # botao de servico (escondido no gabinete): segurar abre as CONFIGURACOES. A Pico manda a tecla 9 (GP14)
const JOY_CONFIG := [10, 30]       # Zero Delay: K11 = botao de servico (no Android 30)
const CONFIG_SEGURAR := 2.0        # segundos segurando o botao de servico para abrir as configuracoes
const FICHAS_POR_PARTIDA := 1      # creditos gastos em cada partida
const VITRINE := true              # tela parada de fliperama: o jogo joga sozinho ate apertarem o botao (ou porem ficha)
const QUIOSQUE := true             # TV box: o jogo pode ser a tela inicial (abre sozinho ao ligar) e o Voltar nao fecha. Liga/desliga nas configuracoes
const PRECARREGAR := true          # true = monta todos os cenarios, veiculos e efeitos na abertura (trocar de cenario fica instantaneo; usa mais memoria). false = monta cada cenario so quando for escolhido
const PERFIL_PC := true            # no Windows/PC: enxerga mais longe e mostra os detalhes de mais longe
const PERFIL_AQUARIO := true       # TV box padrao (Aquario STV-3000 Plus, Mali-G31, 2 GB): enxerga mais longe. As caixas antigas (Mali-450/400) ficam no perfil leve sozinhas
const ALCANCE_AQUARIO := 1.25      # quanto a Aquario enxerga a mais que a Mali-450 (1.0 = igual)
const VITRINE_CENA := 32.0         # segundos de cada cena da vitrine (depois troca veiculo, piloto e cenario)
const VOLTA_VITRINE := 15.0        # placar final parado esse tempo (ou menu parado 3x esse tempo): volta para a vitrine
const CENARIO_CAPRICHADO := true   # true = cenario com formas arredondadas; false = mais leve
const TECLAS_BOTAO := [KEY_X, KEY_Z, KEY_CONTROL, KEY_SHIFT]   # alem de Enter/Espaco/OK do controle
const JOY_BOTAO := [0, 1, 2, 3, 4, 5, 6, 7, 20, 21, 22, 23, 24, 25, 26, 27]   # botoes que valem como "o botao" (Pico, Zero Delay K1 a K8)
# ---- volante: Raspberry Pi Pico (joystick USB), volante USB, controle ou teclado (setas / A e D) ----
const EIXO_VOLANTE := 0            # eixo do joystick que o volante gira (0 = X, 1 = Y, 2 = Z, 3 = Rx...)
const VOLANTE_DIGITAL := 0         # 0 = descobre sozinho; 1 = sempre digital (placa Zero Delay: volante com 2 microswitches); 2 = sempre analogico (Pico com potenciometro)
const RAMPA_DIGITAL := 0.42        # volante digital (Zero Delay, setas): segundos segurando para virar tudo (um toque vira so um pouco)
const INVERTER_VOLANTE := false    # true = troca esquerda e direita
const CURSO_VOLANTE := 0.85        # parte do curso do eixo que ja vira tudo (menor = volante mais sensivel)
const ZONA_MORTA := 0.06           # folga no meio do volante (o veiculo nao "puxa" sozinho)
const CENTRO_AUTOMATICO := true    # ao ligar, le onde o volante esta parado e usa como centro
const CURSO_AUTOMATICO := true     # aprende sozinho ate onde o volante/guidao gira (guidao de moto gira pouco)
const VOLANTE_MOUSE := false       # true = Pico/encoder que se apresenta como mouse: andar para o lado vira o volante
const TELA_CHEIA := true           # Windows: abre em tela cheia (F11 alterna). No Android a tela cheia e imersiva
const ESCONDER_MOUSE := true       # esconde a setinha do mouse na maquina
const TELA := Vector2(1280, 720)
const NITIDEZ_TOTAL := true        # true = desenha na resolucao real da TV (sem pixelado); false = 720p esticado (mais leve)
const SUAVIZAR_FXAA := false       # anti-serrilhado FXAA (bordas lisas); custa um pouco de desempenho: teste na TV box
const ESCALA_3D_MIN := 1.0         # 1.0 = o 3D NUNCA perde resolucao (sempre 1080p cheio, nada pixelado). 0.72 deixava o regulador baixar o 3D em caixa fraca
const SUAVIZAR := true             # anti-serrilhado MSAA 4x (na Mali-450 sai quase de graca); se a imagem falhar na TV box, ponha false
const MOSTRAR_DICA_BOTAO := false   # true = escreve "BOTAO = ..." na tela durante o jogo
const TEMPO_FASE := 180.0         # duracao de cada partida, em segundos (180 = 3 minutos). O relogio aparece na tela
const DETALHE_PERTO := 150.0     # metros a frente em que os enfeites pequenos aparecem (menos = mais leve)
const CENARIO_PERTO := 100.0     # blocos do cenario que comecam ate essa distancia usam as pecas caprichadas; os de longe, as simplificadas
const VOLTAS := 0                 # voltas no circuito por partida; 0 = automatico (uma volta a cada ~50 segundos)
const MUSICA := true
const VOLUME_MUSICA := -7.0        # volume da trilha em dB (0 = maximo)
const MOTOR := true                # som do motor (cada jogo tem o seu: carro, moto, aviao, lancha)
const VOLUME_AMBIENTE := -10.0     # som de fundo de cada cenario (ambiente_N.ogg): ondas, vento, bichos...
const VOLUME_MOTOR := -13.0        # volume do motor em dB
const BICHOS := true               # bichos animados no ceu e no mar (passaros, baleia, dragao...)
const CEU_SIMPLES := false         # true = ceu de cor unica (ainda mais leve)
const VER_LONGE := 250.0           # alcance da camera / fim da neblina
const BLOCO := 100.0
const DEG := PI / 180.0

const COLORS := [Color("e53935"), Color("1e88e5"), Color("fdd835"), Color("43a047"), Color("8e24aa"), Color("ff7043")]
const COLOR_PRICES := [0, 40, 80, 140, 220, 320]

# ---- ajustes do operador (tela secreta de CONFIGURACOES). Comecam com os valores de fabrica acima;
# o que for mudado na tela fica salvo no arquivo do jogo e vale nas proximas vezes.
# Entrar: segurar 2 s o botao de servico (escondido no gabinete; tecla 9 ou F9, ou K11 da Zero Delay).
var modo_ficha: bool = MODO_FICHA
var tempo_fase: float = TEMPO_FASE
var fichas_partida: int = FICHAS_POR_PARTIDA
var inverter_volante: bool = INVERTER_VOLANTE
var vitrine_on: bool = VITRINE
var quiosque_on: bool = QUIOSQUE
var qk = null            # plugin Android do quiosque (so existe no APK)
var qk_ini := false      # o jogo ja e a tela inicial da TV box?
var op_qk0 := true
var op_vol := 10              # volume geral 0..10
var op_music := true
var op_custom := false        # true = o operador mudou algo (grava a secao "op")
var op_games := 0             # contador de partidas
var op_coins := 0             # contador de fichas
var op_on := false
var op_want := false          # pediu na abertura: abre assim que tudo estiver pronto
var op_i := 0
var op_idle := 0.0
var op_hold := 0.0            # tempo segurando o botao de servico (segundos de relogio)
var op_hold_ms := -1          # quando comecou a segurar (-1 = solto)
var op_latch := 0
var op_rep := 0.0
var op_act := 0.0             # volante segurado nos itens de "zerar"/"restaurar"
var op_tempo0 := 0.0
var op_box: Control
var op_rows := []
var op_title: Label
var op_help: Label
var op_note: Label
var op_note_t := 0.0
var op_splash_lbl: Label
const OP_NAMES := ["TEMPO DA PARTIDA", "MODO DE JOGO", "FICHAS POR PARTIDA", "VOLUME", "MÚSICA", "INVERTER VOLANTE",
		"VITRINE (DEMONSTRAÇÃO)", "QUIOSQUE (TV BOX)", "TESTE DO VOLANTE", "CONTADOR", "PADRÃO DE FÁBRICA", "SALVAR E SAIR"]


# passos da escolha: 1 piloto, 2 veiculo, 3 cenario (a crianca ve onde esta e o que falta)
# demonstracao animada de como jogar (sem texto): o volante gira para os lados e o veiculo
# acompanha; depois o botao e apertado e o veiculo responde (turbo, tiro de estrela ou pulo)
class StepBar extends Control:
	var step := 0
	var t := 0.0
	var acc := Color(1, 0.8, 0.2)
	var dark := Color(0.05, 0.1, 0.3)
	var f_num: Font
	var f_txt: Font
	var names := ["PILOTO", "VEÍCULO", "CENÁRIO"]

	func _draw() -> void:
		var n := 3
		var gap: float = rect_size.x / n
		var cy := 30.0
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(dark.r, dark.g, dark.b, 0.62)
		sb.set_corner_radius_all(22)
		sb.draw(get_canvas_item(), Rect2(Vector2(), rect_size))
		for i in n - 1:
			var x0: float = gap * (i + 0.5) + 26.0
			var x1: float = gap * (i + 1.5) - 26.0
			draw_line(Vector2(x0, cy), Vector2(x1, cy), Color(0.35, 0.9, 0.45) if i < step else Color(1, 1, 1, 0.35), 6.0)
		for i in n:
			var c := Vector2(gap * (i + 0.5), cy)
			var r := 21.0
			var col := Color(1, 1, 1, 0.3)
			if i < step:
				col = Color(0.3, 0.82, 0.4)
			elif i == step:
				col = acc
				r += 4.0 * abs(sin(t * 4.0))
			draw_circle(c, r + 4.0, Color(1, 1, 1, 0.95) if i == step else dark)
			draw_circle(c, r, col)
			if i < step:
				draw_polyline(PoolVector2Array([c + Vector2(-10, 0), c + Vector2(-3, 8), c + Vector2(11, -9)]), Color.white, 5.0, true)
			elif f_num:
				var s1 := str(i + 1)
				var z1: Vector2 = f_num.get_string_size(s1)
				draw_string(f_num, c + Vector2(-z1.x * 0.5, f_num.get_ascent() * 0.5 - 3.0), s1, Color.white if i != step else dark)
			if f_txt:
				var s2: String = names[i]
				var z2: Vector2 = f_txt.get_string_size(s2)
				draw_string(f_txt, Vector2(c.x - z2.x * 0.5, cy + 34.0 + f_txt.get_ascent() * 0.5), s2, acc if i == step else Color(1, 1, 1, 0.85 if i < step else 0.6))


# setas pulsando em volta da opcao em foco: girar o volante troca a opcao
class NavArrows extends Control:
	var r := Rect2()
	var t := 0.0
	var on := false
	var vert := false
	var col := Color(1, 0.85, 0.2)
	var dark := Color(0.05, 0.1, 0.3)

	func _tri(tip: Vector2, back: Vector2, half: float) -> void:
		var d: Vector2 = (tip - back).normalized()
		var nn := Vector2(-d.y, d.x)
		var o := 5.0
		draw_colored_polygon(PoolVector2Array([tip + d * o * 1.6, back - d * o + nn * (half + o), back - d * o - nn * (half + o)]), dark)
		draw_colored_polygon(PoolVector2Array([tip, back + nn * half, back - nn * half]), col)

	func _draw() -> void:
		if not on or r.size.x < 2.0:
			return
		var b: float = 12.0 + 9.0 * abs(sin(t * 5.0))
		var h := 22.0
		var c: Vector2 = r.position + r.size * 0.5
		if vert:      # lista em pe: setas ao lado do cartao (em cima/embaixo cobririam o titulo e o vizinho)
			var x: float = r.end.x + 30.0
			var bb: float = 4.0 + 5.0 * abs(sin(t * 5.0))
			_tri(Vector2(x, c.y - 8.0 - bb - h * 1.1), Vector2(x, c.y - 8.0 - bb), h * 0.8)
			_tri(Vector2(x, c.y + 8.0 + bb + h * 1.1), Vector2(x, c.y + 8.0 + bb), h * 0.8)
		else:
			_tri(Vector2(r.position.x - b - h * 1.3, c.y), Vector2(r.position.x - b, c.y), h)
			_tri(Vector2(r.end.x + b + h * 1.3, c.y), Vector2(r.end.x + b, c.y), h)


# Logotipo desenhado por codigo (ou a imagem res://logo.png, se existir)
class Logo extends Control:
	var tex: Texture
	func _disc(c: Vector2, r: float, col: Color) -> void:
		var pts := PoolVector2Array()
		for k in 64:
			var a: float = k * TAU / 64.0
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		draw_colored_polygon(pts, col, PoolVector2Array(), null, null, true)
	func _draw() -> void:
		if tex:      # logotipo oficial solto (sem cartao), com sombra suave para aparecer em qualquer fundo
			var pad := rect_size.y * 0.03
			var box := rect_size - Vector2(pad, pad) * 2.0
			var ts := tex.get_size()
			var k: float = min(box.x / ts.x, box.y / ts.y)
			var r := Rect2((rect_size - ts * k) * 0.5, ts * k)
			var o: float = max(2.0, rect_size.y * 0.022)
			draw_texture_rect(tex, Rect2(r.position + Vector2(o * 0.6, o * 1.2), r.size), false, Color(0, 0, 0, 0.22))
			draw_texture_rect(tex, Rect2(r.position + Vector2(o * 0.25, o * 0.5), r.size), false, Color(0, 0, 0, 0.22))
			draw_texture_rect(tex, r, false)
			return
		var c := rect_size * 0.5
		var r: float = min(rect_size.x, rect_size.y) * 0.5
		_disc(c, r, Color("ff8a00"))
		_disc(c, r * 0.87, Color.white)
		_disc(c, r * 0.79, Color("1565c0"))
		_disc(c + Vector2(0, -r * 0.2), r * 0.52, Color("1e7be0"))
		draw_arc(c, r * 0.63, -2.75, -0.4, 40, Color("7fd3ff"), r * 0.08, true)
		draw_arc(c, r * 0.63, 0.4, 2.75, 40, Color("ff8a00"), r * 0.08, true)
		var pts := PoolVector2Array()
		for k in 10:
			var a: float = -PI / 2.0 + k * PI / 5.0
			pts.append(c + Vector2(cos(a), sin(a)) * (r * 0.5 if k % 2 == 0 else r * 0.22))
		draw_colored_polygon(pts, Color("ffd21f"), PoolVector2Array(), null, null, true)


# camera do 3D reduzido: copia a camera do jogo no fim de cada quadro
class CamSync extends Node:
	var src: Camera
	var dst: Camera
	var vp: Viewport
	var k := 1.0
	func _process(_dt: float) -> void:
		if src == null or dst == null:
			return
		dst.global_transform = src.global_transform
		dst.fov = src.fov
		dst.near = src.near
		dst.far = src.far
		dst.h_offset = src.h_offset
		dst.v_offset = src.v_offset
		var want: Vector2 = (get_viewport().size * k).floor()
		if vp.size != want:
			vp.size = want


# cronometro do HUD: a fatia vai esvaziando junto com o tempo da fase
class ClockIcon extends Control:
	var frac := 1.0
	var col := Color.white
	func _draw() -> void:
		var c := rect_size * 0.5
		var r: float = min(c.x, c.y) - 3.0
		draw_rect(Rect2(c.x - 5.0, c.y - r - 5.0, 10.0, 7.0), col)
		draw_circle(c, r, col)
		draw_circle(c, r - 4.0, Color(0.08, 0.1, 0.2))
		if frac > 0.02:
			var pts := PoolVector2Array([c])
			var n := int(max(3.0, 28.0 * frac))
			for k in n + 1:
				var a: float = -PI * 0.5 - TAU * frac * k / n
				pts.append(c + Vector2(cos(a), sin(a)) * (r - 7.0))
			draw_colored_polygon(pts, col)


# cartao do placar (moedas / tempo / arcos): cada jogo tem o seu desenho
# 0 corrida (faixa inclinada + xadrez) | 1 neon (chanfrado com brilho) | 2 nuvem fofinha | 3 placa de madeira pirata
class HudCard extends Control:
	var style := 0
	var col := Color(0.1, 0.2, 0.4)
	var acc := Color(1.0, 0.8, 0.2)
	var flash := 0.0      # brilho quando o numero muda
	var warn := 0.0       # pisca vermelho no fim do tempo
	var t := 0.0
	var seed_k := 0.0
	func _pp(pts: Array, off := Vector2()) -> PoolVector2Array:
		var pp := PoolVector2Array()
		for q in pts:
			pp.append(q + off)
		return pp
	func _fill(pts: Array, c: Color, off := Vector2()) -> void:
		draw_colored_polygon(_pp(pts, off), c, PoolVector2Array(), null, null, true)
	func _outline(pts: Array, c: Color, w: float) -> void:
		var pp := _pp(pts)
		pp.append(pts[0])
		draw_polyline(pp, c, w, true)
	func _disc(c: Vector2, r: float, cl: Color) -> void:
		var pts := []
		var n := int(clamp(r * 1.2, 10.0, 28.0))
		for k in n:
			var a: float = k * TAU / n
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		_fill(pts, cl)
	func _draw() -> void:
		var w := rect_size.x
		var h := rect_size.y
		if w < 48.0 or h < 24.0:
			return
		var base: Color = col.linear_interpolate(Color(0.9, 0.12, 0.1), warn)
		var fl: float = flash
		match style:
			0:      # corrida
				var sk: float = h * 0.28
				var body := [Vector2(sk, 0), Vector2(w, 0), Vector2(w - sk, h), Vector2(0, h)]
				_fill(body, Color(0, 0, 0, 0.3), Vector2(4, 5))
				_fill(body, Color(base.r, base.g, base.b, 0.88))
				_fill([Vector2(sk, 0), Vector2(w, 0), Vector2(w - sk * 0.5, h * 0.42), Vector2(sk * 0.5, h * 0.42)], Color(1, 1, 1, 0.1 + fl * 0.3))
				_fill([Vector2(sk, 0), Vector2(sk + 13.0, 0), Vector2(13.0, h), Vector2(0, h)], acc)
				_fill([Vector2(sk + 17.0, 0), Vector2(sk + 22.0, 0), Vector2(22.0, h), Vector2(17.0, h)], Color.white)
				var cs := 6.0
				var x0: float = 30.0
				var x1: float = w - sk - 6.0
				var i := 0
				while x0 + i * cs + cs < x1:
					for j in 2:
						if (i + j) % 2 == 0:
							draw_rect(Rect2(x0 + i * cs, h - 2.0 * cs - 2.0 + j * cs, cs, cs), Color(1, 1, 1, 0.8))
					i += 1
				_outline(body, Color(1, 1, 1, 0.4 + fl * 0.6), 2.0)
			1:      # neon
				var c := 14.0
				var body := [Vector2(c, 0), Vector2(w - c, 0), Vector2(w, c), Vector2(w, h - c), Vector2(w - c, h), Vector2(c, h), Vector2(0, h - c), Vector2(0, c)]
				_fill(body, Color(base.r * 0.55, base.g * 0.55, base.b * 0.7, 0.84))
				var y := 5.0
				while y < h - 3.0:
					draw_line(Vector2(5, y), Vector2(w - 5, y), Color(acc.r, acc.g, acc.b, 0.07), 1.0)
					y += 5.0
				var span: float = w - 2.0 * c - 30.0
				var u: float = fmod(t * 0.35 + seed_k, 1.8)
				if u < 1.0 and span > 0.0:
					var sx: float = c + u * span
					_fill([Vector2(sx + 12.0, 2), Vector2(sx + 30.0, 2), Vector2(sx + 18.0, h - 2), Vector2(sx, h - 2)], Color(1, 1, 1, 0.13))
				var gc: Color = acc.linear_interpolate(Color.white, fl * 0.7)
				var pulse: float = 0.75 + 0.25 * sin(t * 3.0 + seed_k * 5.0)
				_outline(body, Color(gc.r, gc.g, gc.b, 0.14 * pulse + fl * 0.2), 10.0)
				_outline(body, Color(gc.r, gc.g, gc.b, 0.38 * pulse), 4.5)
				_outline(body, gc, 2.0)
				draw_line(Vector2(0, c), Vector2(c, 0), Color.white, 3.0, true)
				draw_line(Vector2(w, h - c), Vector2(w - c, h), Color.white, 3.0, true)
			2:      # nuvem
				var r: float = h * 0.5
				var fill: Color = base.lightened(0.22).linear_interpolate(Color(0.55, 0.85, 1.0), 0.3)
				var n := int(max(2.0, floor((w - h) / (h * 0.5))))
				var blobs := [[Vector2(r, r), r * 0.86], [Vector2(w - r, r), r * 0.86]]
				for k in n + 1:
					var x: float = r + (w - 2.0 * r) * float(k) / n
					blobs.append([Vector2(x, r * 0.62 + sin(k * 2.3 + seed_k) * 2.0), r * (0.58 + 0.08 * ((k + 1) % 2))])
					blobs.append([Vector2(x + r * 0.3, r * 1.32), r * 0.5])
				for b in blobs:
					_disc(b[0] + Vector2(3, 5), b[1] + 3.0, Color(0.05, 0.15, 0.4, 0.12))
				for b in blobs:
					_disc(b[0], b[1] + 3.5, Color(1, 1, 1, 0.97))
				draw_rect(Rect2(r, r * 0.45, w - 2.0 * r, r * 1.1), Color(1, 1, 1, 0.97))
				for b in blobs:
					_disc(b[0], b[1], fill)
				draw_rect(Rect2(r, r * 0.45 + 3.5, w - 2.0 * r, r * 1.1 - 7.0), fill)
				_disc(Vector2(r * 1.1, r * 0.6), r * 0.22, Color(1, 1, 1, 0.35 + fl * 0.4))
				_disc(Vector2(r * 1.55, r * 0.48), r * 0.12, Color(1, 1, 1, 0.3 + fl * 0.4))
				if fl > 0.01:
					for b in blobs:
						_disc(b[0], b[1], Color(1.0, 0.95, 0.5, 0.25 * fl))
			_:      # placa de madeira pirata
				var wood := Color(0.56, 0.34, 0.17).linear_interpolate(Color(0.78, 0.16, 0.1), warn)
				draw_rect(Rect2(4, 5, w, h), Color(0, 0, 0, 0.3))
				var ph: float = h / 3.0
				var offs := [0.0, 6.0, -3.0]
				var ends := [0.0, -5.0, 3.0]
				for k in 3:
					var o: float = offs[k]
					var e: float = ends[k]
					var cw: Color = wood.lightened(0.05 * ((k + 1) % 3)).darkened(0.04 * k)
					draw_rect(Rect2(o, k * ph, w - o + e, ph - 1.5), cw)
					for g in 2:
						var pts := PoolVector2Array()
						for q in 9:
							var x: float = o + 6.0 + (w - o + e - 12.0) * q / 8.0
							pts.append(Vector2(x, k * ph + ph * (0.3 + g * 0.38) + sin(q * 1.3 + k * 2.0 + g) * 1.5))
						draw_polyline(pts, cw.darkened(0.22), 1.2, true)
					draw_line(Vector2(o, (k + 1) * ph - 1.0), Vector2(w + e, (k + 1) * ph - 1.0), wood.darkened(0.55), 2.0)
					draw_line(Vector2(o, k * ph + 1.0), Vector2(w + e, k * ph + 1.0), cw.lightened(0.2), 1.0)
				for p in [Vector2(9, 8), Vector2(w - 10, 8), Vector2(10, h - 9), Vector2(w - 8, h - 9)]:
					_disc(p, 4.6, Color(0.42, 0.3, 0.08))
					_disc(p + Vector2(-0.7, -0.7), 3.4, Color(1.0, 0.8, 0.22))
					_disc(p + Vector2(-1.4, -1.4), 1.3, Color(1.0, 1.0, 0.85))
				if fl > 0.01:
					draw_rect(Rect2(0, 0, w, h), Color(1.0, 0.85, 0.3, 0.32 * fl))


# enfeite da barra do percurso: bandeira de chegada + marcador do veiculo
class BarDeco extends Control:
	var style := 0
	var frac := 0.0
	var acc := Color.white
	func _fill(pts: Array, c: Color) -> void:
		var pp := PoolVector2Array()
		for q in pts:
			pp.append(q)
		draw_colored_polygon(pp, c, PoolVector2Array(), null, null, true)
	func _disc(c: Vector2, r: float, cl: Color) -> void:
		var pts := []
		for k in 22:
			var a: float = k * TAU / 22.0
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		_fill(pts, cl)
	func _draw() -> void:
		var w := rect_size.x
		var h := rect_size.y
		if w < 60.0 or h < 4.0:
			return
		var s: float = max(5.0, h * 0.42)
		var fx: float = w - 3.0 * s - 3.0
		var fy: float = h * 0.5 - s
		draw_rect(Rect2(fx - 2.0, fy - 2.0, 3.0 * s + 4.0, 2.0 * s + 4.0), Color(0.1, 0.1, 0.12))
		for i in 3:
			for j in 2:
				draw_rect(Rect2(fx + i * s, fy + j * s, s, s), Color.white if (i + j) % 2 == 0 else Color(0.12, 0.12, 0.14))
		var r: float = clamp(h * 0.85, 9.0, 17.0)
		var p := Vector2(r + clamp(frac, 0.0, 1.0) * max(0.0, fx - 2.0 * r - 4.0), h * 0.5)
		_disc(p + Vector2(2, 3), r, Color(0, 0, 0, 0.3))
		_disc(p, r, Color.white)
		_disc(p, r - 2.5, acc)
		var k: float = r * 0.62
		var wc := Color.white
		match style:
			0:      # carrinho
				_fill([p + Vector2(-k, -k * 0.05), p + Vector2(-k * 0.6, -k * 0.35), p + Vector2(k * 0.5, -k * 0.35), p + Vector2(k, -k * 0.05), p + Vector2(k, k * 0.3), p + Vector2(-k, k * 0.3)], wc)
				_disc(p + Vector2(-k * 0.55, k * 0.35), k * 0.26, Color(0.1, 0.1, 0.12))
				_disc(p + Vector2(k * 0.55, k * 0.35), k * 0.26, Color(0.1, 0.1, 0.12))
			1:      # raio neon
				_fill([p + Vector2(k * 0.2, -k), p + Vector2(-k * 0.55, k * 0.12), p + Vector2(-k * 0.02, k * 0.12), p + Vector2(-k * 0.25, k), p + Vector2(k * 0.55, -k * 0.15), p + Vector2(k * 0.05, -k * 0.15)], wc)
			2:      # aviaozinho
				_fill([p + Vector2(k, 0), p + Vector2(k * 0.6, -k * 0.16), p + Vector2(-k * 0.9, -k * 0.12), p + Vector2(-k * 0.9, k * 0.12), p + Vector2(k * 0.6, k * 0.16)], wc)
				_fill([p + Vector2(k * 0.25, -k * 0.1), p + Vector2(-k * 0.15, -k), p + Vector2(-k * 0.35, -k), p + Vector2(-k * 0.2, 0), p + Vector2(-k * 0.35, k), p + Vector2(-k * 0.15, k), p + Vector2(k * 0.25, k * 0.1)], wc)
			_:      # barquinho
				_fill([p + Vector2(-k, k * 0.1), p + Vector2(k, k * 0.1), p + Vector2(k * 0.6, k * 0.6), p + Vector2(-k * 0.6, k * 0.6)], wc)
				_fill([p + Vector2(-k * 0.1, -k), p + Vector2(k * 0.65, 0.0), p + Vector2(-k * 0.1, 0.0)], wc)


# vida nas telas (menu, carregando, resultado): particulas tematicas leves, desenhadas a mao
# 0 serpentinas e bandeirinhas de corrida | 1 faiscas neon | 2 nuvens e brilhos | 3 bolhas
class UiFx extends Control:
	var style := 0
	var acc := Color.white
	var t := 0.0
	var parts := []
	func _seed(p: Array, sz: Vector2, top: bool) -> void:
		p[0] = randf() * sz.x
		p[1] = (randf() * sz.y) if top else -20.0
		if style == 2:
			p[0] = (randf() * sz.x) if top else -160.0
			p[1] = randf() * sz.y * 0.8
		p[2] = randf()
		p[3] = randf() * TAU
		if style == 1 or style == 3:      # nascem em qualquer lugar da tela, acendem, vivem um pouco e somem
			p[1] = randf() * sz.y
			p[5] = rand_range(2.2, 4.5)
			p[4] = (randf() * p[5]) if top else 0.0
	func _process(dt: float) -> void:
		if not is_visible_in_tree():
			return
		t += dt
		var sz := rect_size
		if sz.x < 10.0:
			return
		if parts.empty():
			for k in [22, 22, 7, 18][style]:
				var p := [0.0, 0.0, 0.0, 0.0, 0.0, 1.0]
				_seed(p, sz, true)
				parts.append(p)
		for p in parts:
			var sp: float = 0.5 + p[2]
			match style:
				0:
					p[0] -= 900.0 * sp * dt
					p[1] += 60.0 * sp * dt
					if p[0] < -200.0:
						p[0] = sz.x + randf() * 300.0
						p[1] = randf() * sz.y
				1:      # brilho neon: anda devagar para o lado
					p[4] += dt
					p[0] -= (14.0 + 30.0 * p[2]) * dt
					if p[4] > p[5]:
						_seed(p, sz, false)
				2:
					p[0] += 22.0 * sp * dt
					if p[0] > sz.x + 160.0:
						_seed(p, sz, false)
				_:      # bolha de sabao: sobe devagar balancando e estoura (some)
					p[4] += dt
					p[1] -= 16.0 * sp * dt
					p[0] += sin(t * 1.6 + p[3]) * 10.0 * dt
					if p[4] > p[5]:
						_seed(p, sz, false)
		update()
	func _draw() -> void:
		for p in parts:
			var pos := Vector2(p[0], p[1])
			var k: float = p[2]
			match style:
				0:
					if k < 0.5:      # risco de velocidade
						draw_line(pos, pos + Vector2(120.0 + k * 160.0, -8.0), Color(1, 1, 1, 0.12 + k * 0.2), 2.0 + k * 3.0)
					else:      # bandeirinha xadrez girando
						var s: float = 7.0 + k * 6.0
						var a: float = t * 2.0 + p[3]
						var ux := Vector2(cos(a), sin(a)) * s
						var uy := Vector2(-sin(a), cos(a)) * s
						for i in 2:
							for j in 2:
								var o: Vector2 = pos + ux * (i - 1) + uy * (j - 1)
								var cl: Color = Color.white if (i + j) % 2 == 0 else Color(0.1, 0.1, 0.12)
								draw_colored_polygon(PoolVector2Array([o, o + ux, o + ux + uy, o + uy]), Color(cl.r, cl.g, cl.b, 0.75))
				1:      # brilhinho neon de 4 pontas, fino e nitido
					var cl2: Color = [acc, Color(1.0, 0.3, 0.85), Color(0.3, 0.95, 1.0)][int(k * 2.99)]
					var life: float = sin(PI * clamp(p[4] / p[5], 0.0, 1.0))
					var a2: float = life * (0.65 + 0.35 * sin(t * 7.0 + p[3]))
					var s: float = 6.0 + k * 10.0
					var c2 := Color(cl2.r, cl2.g, cl2.b, a2 * 0.85)
					draw_line(pos - Vector2(s, 0), pos + Vector2(s, 0), c2, 2.0, true)
					draw_line(pos - Vector2(0, s * 1.25), pos + Vector2(0, s * 1.25), c2, 2.0, true)
					var d2: float = s * 0.38
					draw_line(pos - Vector2(d2, d2), pos + Vector2(d2, d2), Color(cl2.r, cl2.g, cl2.b, a2 * 0.5), 1.4, true)
					draw_line(pos - Vector2(d2, -d2), pos + Vector2(d2, -d2), Color(cl2.r, cl2.g, cl2.b, a2 * 0.5), 1.4, true)
					draw_circle(pos, 1.6 + k * 0.8, Color(1, 1, 1, a2))
				2:
					var s2: float = 40.0 + k * 50.0
					var ca := Color(1, 1, 1, 0.22 + k * 0.12)
					draw_circle(pos, s2 * 0.6, ca)
					draw_circle(pos + Vector2(s2 * 0.6, s2 * 0.12), s2 * 0.48, ca)
					draw_circle(pos + Vector2(-s2 * 0.55, s2 * 0.18), s2 * 0.4, ca)
					var tw: float = 0.5 + 0.5 * sin(t * 4.0 + p[3])
					var st := pos + Vector2(s2 * 1.4, -s2 * 0.6)
					draw_line(st - Vector2(7, 0), st + Vector2(7, 0), Color(1, 1, 0.8, tw), 2.0)
					draw_line(st - Vector2(0, 7), st + Vector2(0, 7), Color(1, 1, 0.8, tw), 2.0)
				_:
					var life3: float = clamp(p[4] / p[5], 0.0, 1.0)
					var a3: float = min(1.0, life3 * 5.0) * (1.0 - pow(life3, 6.0))      # aparece rapido, some no fim
					var r: float = (5.0 + k * 11.0) * (0.6 + 0.4 * min(1.0, life3 * 5.0))
					draw_arc(pos, r, 0.0, TAU, 24, Color(0.85, 1.0, 1.0, 0.6 * a3), 2.0, true)
					draw_arc(pos, r * 0.72, 3.6, 4.6, 8, Color(1, 1, 1, 0.45 * a3), 1.5, true)
					draw_circle(pos + Vector2(-r * 0.35, -r * 0.35), r * 0.2, Color(1, 1, 1, 0.75 * a3))


class CoinIcon extends Control:
	var kind := 0
	func _poly(c: Vector2, pts: Array, col: Color) -> void:
		var pp := PoolVector2Array()
		for q in pts:
			pp.append(c + q)
		draw_colored_polygon(pp, col, PoolVector2Array(), null, null, true)
	func _disc(c: Vector2, r: float, col: Color) -> void:
		var pts := []
		for k in 32:
			var a: float = k * TAU / 32.0
			pts.append(Vector2(cos(a), sin(a)) * r)
		_poly(c, pts, col)
	func _star(c: Vector2, r: float, col: Color) -> void:
		var pts := []
		for k in 10:
			var a: float = -PI / 2.0 + k * PI / 5.0
			pts.append(Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.46))
		_poly(c, pts, col)
	func _draw() -> void:
		var c := rect_size * 0.5
		var r: float = min(rect_size.x, rect_size.y) * 0.5
		match kind:
			1:      # cristal
				_poly(c, [Vector2(0, -r), Vector2(r * 0.72, 0), Vector2(0, r), Vector2(-r * 0.72, 0)], Color(0.1, 0.6, 0.75))
				_poly(c, [Vector2(0, -r * 0.84), Vector2(r * 0.58, 0), Vector2(0, r * 0.84), Vector2(-r * 0.58, 0)], Color(0.3, 1.0, 1.0))
				_poly(c, [Vector2(0, -r * 0.84), Vector2(r * 0.58, 0), Vector2(0, 0)], Color(0.75, 1.0, 1.0))
			2:      # estrela
				_star(c, r * 1.08, Color(0.85, 0.5, 0.05))
				_star(c, r * 0.86, Color(1.0, 0.82, 0.12))
				_star(c, r * 0.46, Color(1.0, 0.94, 0.5))
			3:      # moedinha pirata com ancora
				_disc(c, r, Color(0.8, 0.45, 0.02))
				_disc(c, r * 0.84, Color(1.0, 0.72, 0.1))
				var an := Color(0.72, 0.4, 0.02)
				_poly(c, [Vector2(-r * 0.07, -r * 0.42), Vector2(r * 0.07, -r * 0.42), Vector2(r * 0.07, r * 0.4), Vector2(-r * 0.07, r * 0.4)], an)
				_poly(c, [Vector2(-r * 0.3, -r * 0.2), Vector2(r * 0.3, -r * 0.2), Vector2(r * 0.3, -r * 0.08), Vector2(-r * 0.3, -r * 0.08)], an)
				_poly(c, [Vector2(-r * 0.46, r * 0.12), Vector2(-r * 0.34, r * 0.1), Vector2(0, r * 0.42), Vector2(r * 0.34, r * 0.1), Vector2(r * 0.46, r * 0.12), Vector2(0, r * 0.58)], an)
				_disc(c + Vector2(0, -r * 0.52), r * 0.12, an)
				_disc(c + Vector2(-r * 0.3, -r * 0.3), r * 0.14, Color(1.0, 0.95, 0.7))
			_:
				_disc(c, r, Color(0.85, 0.55, 0.05))
				_disc(c, r * 0.84, Color(1.0, 0.8, 0.1))
				_star(c, r * 0.6, Color(1.0, 0.95, 0.55))


# Ficha entrando (modo COM FICHA): a moeda do jogo cai no contador de creditos com uma festinha
# diferente em cada jogo. Tudo desenhado em 2D; parado fica escondido e sem _process.
class CreditFx extends Control:
	signal chegou
	var kind := 0
	var font: Font
	var t := -1.0                 # tempo desde a ultima ficha (-1 = parado)
	var land := 0.42              # quando a moeda chega no contador
	var dur := 2.6                # quanto tempo o contador fica na tela
	var dst := Vector2(960, 80)
	var src := Vector2()
	var pill := true              # contador proprio (fora do menu, que ja tem o seu)
	var meia := 60.0              # meia largura do contador (o +1 sobe ao lado dele)
	var n := 0
	var n_new := 0
	var pop := 0.0
	var ring := -1.0
	var plus := -1.0
	var parts := []               # [pos, vel, vida, vida_max, tam, rot, rotv, cor, tipo, extra]
	var coin: Control
	var mini: Control
	var sb: StyleBoxFlat
	var acc := Color.white

	func setup(k: int, f: Font, c1: Control, c2: Control) -> void:
		kind = k
		font = f
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		coin = c1
		mini = c2
		for c in [coin, mini]:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
			c.visible = false
			add_child(c)
		sb = StyleBoxFlat.new()
		var bg: Color = [Color(0.72, 0.04, 0.08), Color(0.16, 0.05, 0.3), Color(0.05, 0.2, 0.55), Color(0.02, 0.27, 0.36)][kind]
		acc = [Color(1, 1, 1), Color(0.3, 1.0, 1.0), Color(1.0, 0.84, 0.2), Color(1.0, 0.8, 0.25)][kind]
		sb.bg_color = Color(bg.r, bg.g, bg.b, 0.92)
		sb.border_color = acc
		sb.set_border_width_all(4)
		sb.set_corner_radius_all(36)
		sb.anti_aliasing = true
		sb.shadow_color = Color(0, 0, 0, 0.35)
		sb.shadow_size = 6
		visible = false
		set_process(false)

	func ficha(total: int) -> void:
		n_new = total
		if t < 0.0:
			n = total - 1
		if t < 0.0 or t >= land:      # moeda nova caindo (as fagulhas da anterior continuam)
			t = 0.0
			src = Vector2(dst.x - 170.0, -140.0)
			land = clamp(0.3 + (dst.y + 140.0) / 2400.0, 0.42, 0.75)
			dur = land + 2.2
		visible = true
		set_process(true)

	func _rnd(a: float, b: float) -> float:
		return a + randf() * (b - a)

	func _add(p: Vector2, v: Vector2, life: float, sz: float, col: Color, tp: int, ex = null) -> void:
		if parts.size() >= 96:
			parts.pop_front()
		parts.append([p, v, 0.0, life, sz, _rnd(0.0, TAU), _rnd(-9.0, 9.0), col, tp, ex])

	func _burst() -> void:
		var c := dst
		match kind:
			0:      # largada: quadradinhos quadriculados + riscos de velocidade
				for i in 24:
					var a := _rnd(0.0, TAU)
					var col: Color = [Color(1, 1, 1), Color(0.08, 0.08, 0.1), Color(0.95, 0.1, 0.12)][i % 3]
					_add(c, Vector2(cos(a), sin(a) * 0.8 - 0.35) * _rnd(300.0, 600.0), _rnd(0.85, 1.15), _rnd(10.0, 16.0), col, 0)
				for i in 12:
					var a2: float = i * TAU / 12.0 + _rnd(-0.12, 0.12)
					_add(c, Vector2(cos(a2), sin(a2)), _rnd(0.3, 0.42), _rnd(4.0, 6.0), Color(1, 1, 1) if i % 2 == 0 else Color(1.0, 0.2, 0.2), 1)
			1:      # neon: raios eletricos + lascas de cristal
				for i in 7:
					var a3: float = i * TAU / 7.0 + _rnd(-0.2, 0.2)
					var zz := []
					for k in 6:
						zz.append(_rnd(-16.0, 16.0))
					_add(c, Vector2(cos(a3), sin(a3)), _rnd(0.38, 0.5), _rnd(150.0, 230.0), Color(0.3, 1.0, 1.0) if i % 2 == 0 else Color(1.0, 0.35, 0.95), 2, zz)
				for i in 18:
					var a4 := _rnd(0.0, TAU)
					_add(c, Vector2(cos(a4), sin(a4)) * _rnd(300.0, 680.0), _rnd(0.7, 1.0), _rnd(8.0, 14.0), Color(0.35, 1.0, 1.0).linear_interpolate(Color(0.8, 0.5, 1.0), randf()), 3)
			2:      # ceu: estrelas em redemoinho colorido + brilhinhos
				for i in 18:
					_add(c, Vector2(i * TAU / 18.0, _rnd(220.0, 320.0)), _rnd(1.0, 1.25), _rnd(11.0, 19.0), Color.from_hsv(float(i) / 18.0, 0.6, 1.0), 4)
				for i in 10:
					var a5 := _rnd(0.0, TAU)
					_add(c + Vector2(cos(a5), sin(a5)) * _rnd(60.0, 230.0), Vector2(_rnd(0.0, 0.35), 0), 0.55, _rnd(14.0, 24.0), Color(1.0, 0.97, 0.75), 5)
			_:      # mar: respingos com gravidade + bolhas subindo + espuma
				for i in 24:
					var a6 := _rnd(-PI * 0.92, -PI * 0.08)
					_add(c, Vector2(cos(a6), sin(a6)) * _rnd(360.0, 720.0), _rnd(0.9, 1.2), _rnd(6.0, 11.0), Color(0.55, 0.9, 1.0).linear_interpolate(Color(1, 1, 1), randf() * 0.5), 6)
				for i in 10:
					_add(c + Vector2(_rnd(-90.0, 90.0), _rnd(-10.0, 30.0)), Vector2(0, _rnd(-230.0, -120.0)), _rnd(1.0, 1.4), _rnd(8.0, 16.0), Color(1, 1, 1, 0.9), 7, _rnd(0.0, TAU))
		ring = 0.0
		plus = 0.0
		pop = 1.0

	func _process(dt: float) -> void:
		dt = min(dt, 0.05)
		var t0 := t
		t += dt
		if t0 < land and t >= land:
			n = n_new
			_burst()
			emit_signal("chegou")
		if ring >= 0.0:
			ring += dt
			if ring > 0.6:
				ring = -1.0
		if plus >= 0.0:
			plus += dt
			if plus > 0.9:
				plus = -1.0
		pop = max(0.0, pop - dt * 3.2)
		var i := 0
		while i < parts.size():
			var q: Array = parts[i]
			q[2] += dt
			if q[2] >= q[3]:
				parts.remove(i)
				continue
			match q[8]:
				0, 6:
					var vv: Vector2 = q[1]
					vv.y += (1100.0 if q[8] == 0 else 1500.0) * dt
					q[1] = vv
					q[0] += vv * dt
				3:
					q[1] *= pow(0.06, dt)
					q[0] += q[1] * dt
				7:
					q[0] += q[1] * dt
			q[5] += q[6] * dt
			i += 1
		# moeda caindo (gira de lado; a estrela gira de frente)
		if t < land:
			var u: float = t / land
			var p := Vector2(lerp(src.x, dst.x, u), lerp(src.y, dst.y, u * u))
			var s: float = lerp(1.0, 0.55, u)
			coin.visible = true
			coin.rect_position = p - coin.rect_size * 0.5
			if kind == 2:
				coin.rect_scale = Vector2(s, s)
				coin.rect_rotation = t * 900.0
			else:
				coin.rect_scale = Vector2(max(0.14, abs(cos(t * 17.0))) * s, s)
				coin.rect_rotation = 0.0
		else:
			coin.visible = false
		var a := _pill_a()
		mini.visible = pill and a > 0.0
		if mini.visible:
			var sc: float = (1.0 + 0.28 * sin(pop * PI)) * (0.6 + 0.4 * min(1.0, t / 0.18))
			var w := _pill_w()
			mini.rect_pivot_offset = mini.rect_size * 0.5
			mini.rect_scale = Vector2(sc, sc)
			mini.rect_position = dst + Vector2(-w * 0.5 + 44.0, 0.0) * sc - mini.rect_size * 0.5
			mini.modulate.a = a
		if t > dur and parts.empty() and ring < 0.0:
			t = -1.0
			coin.visible = false
			mini.visible = false
			visible = false
			set_process(false)
		update()

	func _pill_a() -> float:
		if t < 0.0:
			return 0.0
		return clamp(t / 0.15, 0.0, 1.0) * clamp((dur - t) / 0.4, 0.0, 1.0)

	func _pill_w() -> float:
		var tw: float = font.get_string_size("x%d" % n).x if font else 60.0
		return 52.0 + tw + 46.0

	func _star(c: Vector2, r: float, rot: float, col: Color) -> void:
		var pts := PoolVector2Array()
		for k in 10:
			var a: float = rot - PI / 2.0 + k * PI / 5.0
			pts.append(c + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
		draw_colored_polygon(pts, col)

	func _draw() -> void:
		var c := dst
		# brilho e onda de choque na chegada
		if ring >= 0.0:
			var u: float = ring / 0.6
			draw_circle(c, 70.0 + 60.0 * u, Color(acc.r, acc.g, acc.b, 0.28 * (1.0 - u)))
			var rr: float = 40.0 + 170.0 * sqrt(u)
			if kind == 3:      # espuma: anel achatado
				draw_set_transform(c, 0.0, Vector2(1.0, 0.42))
				draw_arc(Vector2(), rr, 0.0, TAU, 48, Color(1, 1, 1, 0.8 * (1.0 - u)), 6.0 * (1.0 - u) + 1.0, true)
				draw_set_transform(Vector2(), 0.0, Vector2.ONE)
			else:
				draw_arc(c, rr, 0.0, TAU, 48, Color(acc.r, acc.g, acc.b, 0.85 * (1.0 - u)), 7.0 * (1.0 - u) + 1.0, true)
				if kind == 1:
					draw_arc(c, rr * 0.7, 0.0, TAU, 40, Color(1.0, 0.35, 0.95, 0.7 * (1.0 - u)), 4.0, true)
		# contador proprio (fora do menu)
		var a := _pill_a()
		if pill and a > 0.0:
			var sc: float = (1.0 + 0.28 * sin(pop * PI)) * (0.6 + 0.4 * min(1.0, t / 0.18))
			var w := _pill_w()
			draw_set_transform(c, 0.0, Vector2(sc, sc))
			var m := Color(1, 1, 1, a)
			draw_style_box(sb, Rect2(Vector2(-w * 0.5, -36.0), Vector2(w, 72.0)))
			if font:
				var tx := "x%d" % n
				var ts := font.get_string_size(tx)
				draw_string(font, Vector2(-w * 0.5 + 80.0, (font.get_ascent() - font.get_descent()) * 0.5), tx, m)
			draw_set_transform(Vector2(), 0.0, Vector2.ONE)
		# +1 subindo
		if plus >= 0.0 and font:
			var u2: float = plus / 0.9
			var tp := "+1"
			var ps := font.get_string_size(tp)
			draw_string(font, c + Vector2(meia + 22.0, 16.0 - 46.0 * u2), tp, Color(acc.r, acc.g, acc.b, 1.0 - u2 * u2))
		for q in parts:
			var u3: float = q[2] / q[3]
			var col: Color = q[7]
			var al: float = col.a * (1.0 - u3 * u3)
			var cc := Color(col.r, col.g, col.b, al)
			var p: Vector2 = q[0]
			var s: float = q[4]
			match q[8]:
				0:      # quadradinho girando
					draw_set_transform(p, q[5], Vector2.ONE)
					draw_rect(Rect2(-s * 0.5, -s * 0.5, s, s), cc)
					draw_set_transform(Vector2(), 0.0, Vector2.ONE)
				1:      # risco de velocidade
					var d: Vector2 = q[1]
					var r0: float = 50.0 + 360.0 * u3
					var r1: float = r0 + 90.0 * (1.0 - u3) + 20.0
					draw_line(c + d * r0, c + d * r1, cc, s, true)
				2:      # raio eletrico em zigue-zague
					var d2: Vector2 = q[1]
					var nn := Vector2(-d2.y, d2.x)
					var zz: Array = q[9]
					var ln: float = s * (0.4 + 0.6 * min(1.0, u3 * 4.0))
					var pts := PoolVector2Array([c + d2 * 40.0])
					for k in zz.size():
						var f: float = float(k + 1) / zz.size()
						pts.append(c + d2 * (40.0 + ln * f) + nn * float(zz[k]) * (1.0 if k < zz.size() - 1 else 0.0))
					var fl: float = 0.55 + 0.45 * sin(q[2] * 70.0 + q[4])
					draw_polyline(pts, Color(cc.r, cc.g, cc.b, al * fl * 0.45), 9.0, true)
					draw_polyline(pts, Color(1, 1, 1, al * fl), 3.0, true)
				3:      # lasca de cristal
					var r := s
					var rot: float = q[5]
					var pp := PoolVector2Array()
					for k in 4:
						var aa: float = rot + k * PI / 2.0
						pp.append(p + Vector2(cos(aa), sin(aa)) * (r if k % 2 == 0 else r * 0.5))
					draw_colored_polygon(pp, cc)
				4:      # estrela em redemoinho
					var v: Vector2 = q[1]
					var ang: float = v.x + 2.4 * u3
					var rad: float = 30.0 + v.y * sqrt(u3)
					var tw: float = 0.85 + 0.3 * sin(q[2] * 22.0 + v.x * 5.0)
					_star(c + Vector2(cos(ang), sin(ang)) * rad, s * tw, q[5], cc)
				5:      # brilhinho em cruz (aparece e some)
					var k5: float = sin(min(1.0, q[2] / 0.55) * PI)
					var ln5: float = s * k5
					var w5 := Color(1, 1, 0.85, k5)
					draw_line(p - Vector2(ln5, 0), p + Vector2(ln5, 0), w5, 3.0, true)
					draw_line(p - Vector2(0, ln5), p + Vector2(0, ln5), w5, 3.0, true)
					draw_circle(p, 3.5 * k5, w5)
				6:      # gota
					draw_circle(p, s, cc)
					draw_circle(p + Vector2(-s * 0.3, -s * 0.3), s * 0.35, Color(1, 1, 1, al))
				7:      # bolha subindo e balancando
					var px: float = p.x + sin(q[2] * 6.0 + float(q[9])) * 10.0
					draw_arc(Vector2(px, p.y), s, 0.0, TAU, 20, Color(1, 1, 1, al * 0.9), 2.5, true)
					draw_circle(Vector2(px - s * 0.35, p.y - s * 0.35), s * 0.22, Color(1, 1, 1, al))


# Icone de cada cenario nos cartoes do menu (ou cadeado, se bloqueado)
class ThemeIcon extends Control:
	var kind := 0
	var locked := false
	var has_img := false
	func _tri(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
		draw_colored_polygon(PoolVector2Array([a, b, c]), col)
	func _draw() -> void:
		var w := rect_size.x
		var h := rect_size.y
		var white := Color(1, 1, 1, 0.95)
		if has_img:
			if locked:
				draw_rect(Rect2(0, 0, w, h), Color(0.1, 0.1, 0.18, 0.72))
			else:
				return
		if locked:
			draw_arc(Vector2(w * 0.5, h * 0.42), h * 0.2, PI, TAU, 16, white, 7.0)
			draw_rect(Rect2(w * 0.5 - h * 0.3, h * 0.42, h * 0.6, h * 0.48), white)
			draw_circle(Vector2(w * 0.5, h * 0.64), h * 0.07, Color(0.35, 0.35, 0.4))
			return
		match kind:
			0:
				draw_circle(Vector2(w * 0.74, h * 0.28), h * 0.2, Color("ffe14d"))
				draw_rect(Rect2(0, h * 0.8, w, h * 0.2), Color("ffe9a8"))
				draw_line(Vector2(w * 0.3, h * 0.85), Vector2(w * 0.38, h * 0.3), Color("8d5a2b"), 6.0)
				for a in [-2.7, -2.0, -1.1, -0.4]:
					draw_line(Vector2(w * 0.38, h * 0.3), Vector2(w * 0.38, h * 0.3) + Vector2(cos(a), sin(a) * 0.6 + 0.3) * h * 0.38, Color("2fb344"), 6.0)
			1:
				draw_circle(Vector2(w * 0.22, h * 0.25), h * 0.15, Color("ffe14d"))
				_tri(Vector2(w * 0.1, h * 0.95), Vector2(w * 0.5, h * 0.15), Vector2(w * 0.9, h * 0.95), Color("ffd98a"))
				_tri(Vector2(w * 0.5, h * 0.15), Vector2(w * 0.9, h * 0.95), Vector2(w * 0.62, h * 0.95), Color("d9a94e"))
			2:
				_tri(Vector2(w * 0.1, h * 0.34), Vector2(w * 0.5, h * 0.05), Vector2(w * 0.9, h * 0.34), white)
				for k in 4:
					draw_rect(Rect2(w * (0.17 + k * 0.19), h * 0.4, w * 0.1, h * 0.45), white)
				draw_rect(Rect2(w * 0.1, h * 0.86, w * 0.8, h * 0.1), white)
			3:
				for x in [0.16, 0.66]:
					draw_rect(Rect2(w * x, h * 0.35, w * 0.18, h * 0.6), white)
					_tri(Vector2(w * (x - 0.03), h * 0.36), Vector2(w * (x + 0.09), h * 0.05), Vector2(w * (x + 0.21), h * 0.36), Color("ff5a5f"))
				draw_rect(Rect2(w * 0.34, h * 0.55, w * 0.32, h * 0.4), Color(0.88, 0.9, 0.96))
				draw_rect(Rect2(w * 0.44, h * 0.7, w * 0.12, h * 0.25), Color("7a4a22"))
			4:
				var red := Color("ff4438")
				draw_rect(Rect2(w * 0.24, h * 0.3, w * 0.09, h * 0.65), red)
				draw_rect(Rect2(w * 0.67, h * 0.3, w * 0.09, h * 0.65), red)
				draw_rect(Rect2(w * 0.1, h * 0.14, w * 0.8, h * 0.11), red)
				draw_rect(Rect2(w * 0.18, h * 0.38, w * 0.64, h * 0.08), red)
				draw_circle(Vector2(w * 0.5, h * 0.7), h * 0.13, Color("ffb7d0"))


# Faixa decorativa do menu: cada jogo tem a sua (0 = quadriculada, 1 = neon, 2 = nuvens)
class Stripe extends Control:
	var kind := 0
	var col := Color.white
	var flip := false
	func _draw() -> void:
		var w := rect_size.x
		var h := rect_size.y
		match kind:
			0:
				var q := h * 0.5
				for i in int(w / q) + 1:
					for r in 2:
						draw_rect(Rect2(i * q, r * q, q, q), Color.white if (i + r) % 2 == 0 else Color(0.06, 0.06, 0.08))
			1:
				draw_rect(Rect2(0, -h, w, h * 3.0), Color(col.r, col.g, col.b, 0.18))
				draw_rect(Rect2(0, -h * 0.4, w, h * 1.8), Color(col.r, col.g, col.b, 0.35))
				draw_rect(Rect2(0, 0, w, h), col)
				draw_rect(Rect2(0, h * 0.35, w, h * 0.3), Color.white)
			2:
				var r2 := h * 1.5
				var n := int(w / (r2 * 1.5)) + 2
				for i in n:
					var rr: float = r2 * (1.0 if i % 2 == 0 else 0.72)
					draw_circle(Vector2(i * r2 * 1.5, 0.0 if flip else h), rr, Color.white)
			3:      # ondas com espuma
				var n3 := int(w / (h * 1.6)) + 2
				var y0: float = 0.0 if flip else h
				var dy: float = -h * 0.3 if flip else h * 0.3
				for i in n3:
					draw_circle(Vector2(i * h * 1.6, y0), h * 1.08, Color.white)
				for i in n3:
					draw_circle(Vector2(i * h * 1.6 + h * 0.18, y0 + dy), h * 0.98, col)


# Fileira de 3 estrelas
class Stars extends Control:
	var n := 0
	var off := Color(1, 1, 1, 0.22)
	func _draw() -> void:
		var r := rect_size.y * 0.5
		for i in 3:
			var c: Vector2 = Vector2(rect_size.x * 0.5 + (i - 1) * r * 2.2, r)
			var pts := PoolVector2Array()
			for k in 10:
				var a: float = -PI / 2.0 + k * PI / 5.0
				pts.append(c + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
			draw_colored_polygon(pts, Color(1.0, 0.82, 0.1) if i < n else off, PoolVector2Array(), null, null, true)


var state := MENU
var theme_i := 0
var steer := 0.0
var touch_steer := 0.0
var touching := false
var pd := 0.0        # distancia percorrida na pista
var lat := 0.0       # posicao lateral
var py := 0.0        # altura
var speed := 0.0
var run_coins := 0
var bank := 0
var stars_by_theme := [0, 0, 0, 0, 0]
var owned := [true, false, false, false, false, false]
var color_i := 0
var model_i := 0     # modelo do veiculo escolhido
var owned_m := [true]
var rider: Spatial
var arms := []
var head: MeshInstance
var head_meshes := []
var cheer_t := 0.0
var cheer_k := 0.0
var burst: CPUParticles
var hint2_lbl: Label
var _xf_stack := []
var sun_light: DirectionalLight
var sun_mat: ShaderMaterial
var pano_mat: ShaderMaterial
var sun_texs := []
var pano_texs := []
var music: AudioStreamPlayer
var _bm := 0         # modelo que esta sendo construido
var pick_btns := []
var veh_box: Control       # fileira dos cartoes de veiculo (foto + nome)
var veh_imgs := []
var veh_base := []
var veh_kid := -1
var credits := 0
var sel_step := 0    # 0 = esperando credito, 3 = menino ou menina, 1 = escolhendo o veiculo, 2 = escolhendo o cenario
var sel_t := 0.0
var theme_focus := 0
var hint_lbl: Label
var cred_lbl: Label
var menu_btn: Button
var t_all := 0.0
var win_t := 0.0
var shake := 0.0
var objs := []       # objetos do jogo (moedas, obstaculos...)
var items := []      # enfeites fixos do cenario
var _meshes := {}
var _snd := {}
var _fonts := {}
var _font_data: DynamicFontData
var _st: SurfaceTool
var _xf := Transform()
var decal_mats := {}
var _hq_min := 0.08   # caixas menores que isto ficam simples (retas)
var _lod := 0        # distancia da peca ate a pista: 0 = perto (caprichada), 1 = meio, 2 = fundo (bem leve); -1 = objetos do jogo
var _hq := 0         # capricho da malha: 0 = cenario (leve), 1 = rivais e objetos, 2 = veiculo do jogador
var shadow_col := Color(0, 0, 0)
var _sway := 0.0     # quanto a peca balanca com o vento (shader)
var _anim_m := 0.0   # bicho parado que ginga (shader): modo + fase; 0 = nada
var _anim_w := 0.0
var _wat := 0.0      # 1 = agua (brilho animado no shader)
var smat: ShaderMaterial    # cenario: vento + agua + textura de detalhe
var gmat: ShaderMaterial    # veiculos e moedas: brilho de pintura (reflexo + contorno de luz)
var blob_mat: SpatialMaterial
var glow_mat: SpatialMaterial
var star_mat: SpatialMaterial
var burst2: CPUParticles      # segunda camada do estouro (labaredas, anel de energia, bolhas)
var glint_mat: SpatialMaterial      # brilhinho de 4 pontas (coleta)
var tex_title: Texture
var tex_cover: Texture
var tex_thumbs := []
var title_node: Control
var sparkle: CPUParticles
var glitter: CPUParticles      # estrelinhas arco-iris de cada moeda
var coin_mat: ShaderMaterial    # pintura da moeda com brilho proprio que cintila
var halo_mesh: QuadMesh         # aureola com raios atras de cada moeda (sempre de frente)
var coin_glint: CPUParticles    # clarao girando quando pega
var fx_follow: Spatial          # efeitos de coleta andam junto com o veiculo
var coin_fly := []              # moedinhas 2D que voam ate o placar
var cred_fx: Control            # festinha da ficha entrando (modo COM FICHA)
var cred_pop := 0.0
var cred_alvo_lbl: Control      # o texto de creditos que recebe a moeda (vitrine ou menu)
var coin_fly_k := 0
var coin_air := 0               # quantas estao voando (o numero do placar sobe quando chegam)
var coin_streak := 0            # pegas seguidas sem deixar nenhuma passar
var coin_ring: CPUParticles    # anel que abre na moeda (cada moeda de uma cor)
var portal_stars: CPUParticles # chuva de estrelas do portal / arco / turbo
var portal_rings: CPUParticles # aneis de choque do portal
var bump_fx: CPUParticles     # faiscas da batida entre veiculos
var bump_t := 0.0             # intervalo entre dois sons de batida
var fx_flash: ColorRect        # clarao colorido na tela
var fx_flash_tw: SceneTreeTween
var hud_logo: Control          # dardo L&S discreto no canto do jogo
var trail: CPUParticles
var wheels := []     # rodas do jogador (giram de verdade)
var squash := 0.0    # efeito "amassa e estica" em batidas e pousos
var hill_col := Color(0, 0, 0)
var count_t := 0.0
var count_n := 0
var quality := 2      # 2 = longe, 1 = medio, 0 = perto (ajusta sozinho pelo FPS)
# regulador de quadros: mede o jogo rodando e, se nao alcancar a taxa da tela, alivia um degrau
# por vez (alcance do PC -> enfeites -> resolucao do 3D -> distancia -> anti-serrilhado).
# Se depois a maquina folgar (1 min de partida liso), o 3D volta um degrau para cima; se a volta
# engasgar, ele desce de novo e nao tenta mais ate desligar (sem ficar pisca-pisca).
var gov_lvl := 0
var gov_good_t := 0.0     # segundos de partida lisa seguidos
var gov_up_t := -1.0      # tempo desde a ultima subida (-1 = nenhuma em teste)
var gov_up_fail := false
var gov_bad := 0          # janelas de 3 s ruins seguidas
var gov_fps := 0.0        # quadros por segundo medidos (tela do operador)
var hz_tela := 60.0       # taxa da tela (lida uma vez: no Windows a consulta engasga)
var det_k := 1.0          # alcance dos enfeites pequenos (o regulador diminui se a maquina sofrer)
var rider_body: MeshInstance
var rider_ms := []        # [[corpo, braco, cabeca, cabeca feliz] caprichado, [...] leve]
var rider_lo := false
var coin_hi: Mesh
var coin_lo: Mesh
var op_info: Label
var lat_half := 99.0      # beirada do jogador (o _drive guarda)
var gov_t := 0.0
var gov_n := 0
var blob_hook := false    # o jogo ajusta a propria sombra depois do _place (aviao)
var obj_far_max := 0.0    # limite de distancia dos itens (0 = sem limite proprio)
var gov_wait := 3.0
var fps_t := 0.0
var fps_n := 0

var world: Spatial
var player: Spatial
var model: MeshInstance
var blob: MeshInstance
var blob_y := 0.06      # altura do chao embaixo do jogador (a sombra fica em cima dele)
var cam: Camera
var vp3d: Viewport = null      # 3D desenhado um pouco menor (so quando a maquina pede); a interface fica em 1080
var cam3d: Camera = null
var view3d: TextureRect = null
var cam_sync: CamSync = null
var esc3d := 1.0
var esc3d_off := false
var env: Environment
var sky: ProceduralSky
var confetti: CPUParticles
var vmat: SpatialMaterial   # cor por vertice + luz por vertice
var umat: SpatialMaterial   # cor por vertice sem luz (brilhante)

var ui: CanvasLayer
var hud: Control
var menu: Control
var result: Control
var coin_lbl: Label
var info_lbl: Label
var msg_lbl: Label
var msg_zoom := 1.0      # animacao do recado grande (a contagem de cada jogo)
var say_bg: Panel        # faixa das jogadas especiais (super salto, looping...)
var say_lbl: Label
var say_tw: SceneTreeTween
var say_dx := 0.0
var msg_dy := 0.0
var bank_lbl: Label
var res_title: Label
var res_coins: Label
var res_stars: Stars
var next_btn: Button
var again_btn: Button
var res_need_t := 0.0      # placar: aviso "insira a ficha" piscando
var bar: ProgressBar
var msg_tw: SceneTreeTween
var theme_btns := []
var theme_icons := []
var theme_names := []
var splash: Control
var splash_tw: SceneTreeTween
var logo_tex: Texture
var hud_p1: HudCard
var hud_ci: Control
var exit_btn: Button
var sub_lbl: Label
var menu_logo: Control
var pick_row: Control
var theme_box: Control
var hint_box: Control
var nav_t := 0.0
var nav_dir := 0
var nav_arm := true      # volante voltou para o meio: a proxima virada anda uma opcao
var nav_hold := 0.0      # ha quanto tempo esta segurando virado
var back_lbl: Label      # placar final: "volta ao inicio em N"
var hud_p2: HudCard
var hud_p3: HudCard
var bar_deco: BarDeco
var hud_last_c := -1
var hud_last_i := ""
var hud_clk: ClockIcon
var time_lbl: Label
var time_w := 80.0
var level_len := 1300.0   # comprimento da fase, calculado a partir de TEMPO_FASE
var ring_len := 1200.0    # comprimento de uma volta do circuito (o cenario se repete a cada volta)
var laps := 1
var lap_now := 0
var cx_w1 := 0.011
var cx_w2 := 0.027
var chunks := []          # blocos do cenario: [malha, distancia inicial]
var worlds := {}          # cenarios ja montados, guardados fora da cena (trocar de cenario e instantaneo)
var booting := false      # abertura: preparando tudo
var boot_n := 0
var boot_total := 1
var boot_bar: ProgressBar
var boot_lbl: Label
var pc_k := 1.0           # 1 = TV box (Mali-450); maior na Aquario e no PC: enxerga mais longe
var gpu_nome := ""
var perfil_nome := "Mali-450"
var amb_cache := {}       # sons de ambiente ja carregados
var world_theme := -1     # mundo que esta montado (nao monta de novo sem precisar)
var props_theme := -1
var _props := {}          # pecas de cenario prontas (malhas), copiadas para dentro dos blocos
var objs_root: Spatial    # moedas e obstaculos da partida
var demo_on := false      # vitrine rodando (piloto automatico)
var demo_t := 0.0
var demo_k := 0.0         # volante do piloto automatico
var demo_n := 0
var demo_act := 0.0
var demo_fading := false
var demo_tw: SceneTreeTween
var idle_t := 0.0         # tempo sem ninguem mexer
var att: Control          # camada da vitrine
var att_title: Control
var att_logo: Control
var att_cta: Label
var att_cta_bg: Panel
var att_sub: Label
var att_scn: Label
var att_desc: Label
var att_scn_bg: Panel
var att_tag: Label
var att_fade: ColorRect
var att_flash := 0.0
var att_top: ColorRect
var att_bot: ColorRect
const DEMO_BAD := ["cone", "puddle", "hole", "cloud", "log", "rocks"]
var step_bar: StepBar
var nav_arrows: NavArrows
var kid_fade_on := false
var obj_lo := 0           # primeiro objeto que ainda interessa (a lista fica em ordem de distancia)
var obj_mk := 0           # ate onde as moedas ja ganharam o seu no (sao criadas so quando chegam perto)
var obj_trash := []       # objetos da partida anterior: apagados aos poucos, alguns por quadro
var shadow_rim := Color(0.5, 0.5, 0.5)      # cor do chao: a borda da sombra some nele (sombra macia)
var building := false
var load_k := 0.0
var splash_wait := false
var load_box: Control
var load_pic: TextureRect
var load_name: Label
var load_txt: Label
var load_tip: Label
var load_bar: ProgressBar
var lap_ticks := []
var time_left := 0.0      # relogio da fase
var end_gap := 0.0        # quanto faltava para a chegada quando a fase acabou
var pace := 1.0           # ajuste fino do ritmo para a chegada casar com o relogio
# ---- movimento natural: molas simples (inercia, balanco, suspensao, camera com atraso) ----
var head_a := 0.0      # angulo do veiculo em relacao a pista: ele anda para onde aponta
var lat_v := 0.0       # velocidade lateral
var lat_a := 0.0       # aceleracao lateral (suavizada)
var push_v := 0.0      # empurrao lateral (esbarrao)
var m_roll := 0.0      # balanco lateral da carroceria
var m_roll_v := 0.0
var m_pitch := 0.0     # mergulho / empinada
var m_pitch_v := 0.0
var m_susp := 0.0      # suspensao
var m_susp_v := 0.0
var m_acc := 0.0       # aceleracao para frente (suavizada)
var m_lift := 0.0      # altura extra do modelo nas manobras
var cam_side := 0.0    # o jogo pode abrir a camera para o lado / baixar (para mostrar uma manobra)
var cam_drop := 0.0
var rider_lean := 0.0  # o jogo pode inclinar o piloto para frente/tras (ex.: grau da moto)
var speed_last := 0.0
var win_speed := 7.0   # velocidade depois da chegada
var cam_lat := 0.0
var cam_y := 0.0
var cam_look := 0.0
var cam_roll := 0.0
var hurt_t := 0.0         # "susto" da batida: veiculo meio transparente
var ghost_on := false
var ghost_mat: ShaderMaterial
var theme_stars := []
var color_btns := []


func _ready() -> void:
	randomize()
	hz_tela = OS.get_screen_refresh_rate()
	if not (hz_tela >= 30.0):
		hz_tela = 60.0
	gpu_nome = VisualServer.get_video_adapter_name()
	if PERFIL_PC and OS.has_feature("pc") and not OS.has_feature("mobile"):
		pc_k = 1.6
		perfil_nome = "PC"
	elif PERFIL_AQUARIO and not _gpu_antiga(gpu_nome):
		pc_k = ALCANCE_AQUARIO
		perfil_nome = "Aquário"
	get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_2D if NITIDEZ_TOTAL else SceneTree.STRETCH_MODE_VIEWPORT, SceneTree.STRETCH_ASPECT_EXPAND, TELA)
	if SUAVIZAR:
		get_viewport().msaa = Viewport.MSAA_4X
	if SUAVIZAR_FXAA:
		get_viewport().fxaa = true
	get_tree().set_quit_on_go_back(false)
	if not OS.has_feature("editor"):      # na maquina: tela cheia e sem a setinha do mouse
		if TELA_CHEIA and not OS.has_feature("mobile"):
			OS.window_fullscreen = true
		if ESCONDER_MOUSE:
			Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	_load()
	_qk_init()
	_find_font()
	_make_sounds()
	if MOTOR:
		_make_engine()
	if MUSICA:
		_make_music()
	_make_env()
	if esc3d < 0.999:      # a maquina ja pediu 3D menor numa partida anterior: comeca assim
		_set_esc3d(esc3d)
	_make_fx()
	_make_ui()
	_make_load_ui()
	_make_attract()
	_make_op_ui()
	_op_audio()
	_set_quality(quality)
	_ring_setup(theme_i)
	_show_splash()
	_boot()      # monta tudo enquanto a abertura aparece


func _notification(what: int) -> void:
	if what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()


func _back() -> void:
	if op_on:
		_op_close()
		return
	if state == LOAD:
		return
	if modo_ficha:
		back_n = back_n + 1 if t_all - back_t < 2.0 else 1
		back_t = t_all
		if back_n < 3:
			return
		back_n = 0
	if state == MENU or state == SPLASH or demo_on:
		if quiosque_on and qk != null:      # quiosque: o Voltar nunca fecha o jogo (desligue o quiosque nas configuracoes)
			return
		get_tree().quit()
	else:
		_go_menu()


# ------------------------------------------------ efeitos de impacto
# explosao: pedacos coloridos voando + bola de fogo + onda de choque + tremida + "bum"
var boom: CPUParticles
var boom_fire: CPUParticles
var boom_ring: MeshInstance
var boom_ring_mat: SpatialMaterial
var boom_tw: SceneTreeTween
var pops := []            # textos que sobem do lugar do acerto (+5, +3...)
var show_disc: MeshInstance   # vitrine giratoria da escolha do veiculo
var menu_spin := 0.0
var menu_cam_a := 0.0
var joy_seen := {}        # quando cada joystick apareceu (para ler o centro do volante)
var joy_center := {}
var mouse_steer := 0.0
var back_n := 0
var back_t := -9.0


func _make_fx() -> void:
	boom = CPUParticles.new()
	var bm := CubeMesh.new()
	bm.size = Vector3(0.32, 0.32, 0.32)
	bm.material = umat
	boom.mesh = bm
	boom.amount = 16
	boom.lifetime = 1.0
	boom.one_shot = true
	boom.explosiveness = 1.0
	boom.emitting = false
	boom.spread = 180.0
	boom.initial_velocity = 13.0
	boom.initial_velocity_random = 0.5
	boom.flag_rotate_y = true
	boom.angular_velocity = 500.0
	boom.angular_velocity_random = 1.0
	boom.gravity = Vector3(0, -18, 0)
	boom.scale_amount_random = 0.7
	boom.hue_variation = 0.08
	boom.hue_variation_random = 1.0
	add_child(boom)
	boom_fire = _particles(12, 0.5, 3.2, Color(1.0, 0.62, 0.2))
	boom_fire.one_shot = true
	boom_fire.explosiveness = 1.0
	boom_fire.spread = 180.0
	boom_fire.initial_velocity = 5.0
	boom_fire.gravity = Vector3(0, 3, 0)
	boom_fire.hue_variation = 0.06
	boom_fire.hue_variation_random = 1.0
	add_child(boom_fire)
	boom_ring_mat = SpatialMaterial.new()
	boom_ring_mat.flags_unshaded = true
	boom_ring_mat.flags_transparent = true
	boom_ring_mat.vertex_color_use_as_albedo = true
	boom_ring_mat.params_billboard_mode = SpatialMaterial.BILLBOARD_ENABLED
	_begin()
	_torus(1.0, 0.07, Vector3(), Color(1.0, 0.95, 0.7), Color(1.0, 0.8, 0.35))
	boom_ring = MeshInstance.new()
	boom_ring.mesh = _done()
	boom_ring.material_override = boom_ring_mat
	boom_ring.visible = false
	add_child(boom_ring)
	# vitrine: disco com aro neon e luzinhas (so na escolha do veiculo)
	_begin()
	_cyl(3.5, 3.6, 0.14, Vector3(0, -0.08, 0), UI_ACCENT, Vector3(), 32)
	_cyl(3.2, 3.25, 0.16, Vector3(0, -0.07, 0), Color(UI_DARK.r, UI_DARK.g, UI_DARK.b).lightened(0.12), Vector3(), 32)
	_cyl(2.2, 2.2, 0.17, Vector3(0, -0.065, 0), Color(UI_DARK.r, UI_DARK.g, UI_DARK.b).lightened(0.2), Vector3(), 28)
	for k in 16:
		var a: float = k * TAU / 16.0
		_ball(0.11, Vector3(cos(a) * 3.38, 0.02, sin(a) * 3.38), Color.white if k % 2 == 0 else UI_ACCENT.lightened(0.4), 6, 3)
	show_disc = MeshInstance.new()
	show_disc.mesh = _done()
	show_disc.material_override = umat
	show_disc.visible = false
	add_child(show_disc)


func _explode(p: Vector3, col: Color, size := 1.0) -> void:
	boom.translation = p
	boom.color = col
	boom.scale = Vector3.ONE * size
	boom.restart()
	boom_fire.translation = p
	boom_fire.scale = Vector3.ONE * size
	boom_fire.restart()
	_burst_at(p)
	boom_ring.translation = p
	boom_ring.scale = Vector3.ONE * 0.3 * size
	boom_ring.visible = true
	boom_ring_mat.albedo_color = Color(1, 1, 1, 1)
	if boom_tw and boom_tw.is_valid():
		boom_tw.kill()
	boom_tw = create_tween()
	boom_tw.tween_property(boom_ring, "scale", Vector3.ONE * 4.2 * size, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	boom_tw.parallel().tween_property(boom_ring_mat, "albedo_color", Color(1, 1, 1, 0), 0.38)
	boom_tw.tween_callback(boom_ring, "hide")
	shake = max(shake, 0.28 * size)
	_play_snd("boom", rand_range(0.9, 1.12))


# texto que sobe de onde aconteceu a jogada (+5, +3...) e some
func _pop_txt(p: Vector3, txt: String, col := Color(1.0, 0.95, 0.3)) -> void:
	if pops.size() >= 6:
		var old: Dictionary = pops.pop_front()
		old.l.queue_free()
	var l := _label(hud, txt, 46, col)
	l.rect_size = l.get_minimum_size()
	pops.append({"l": l, "p": p, "t": 0.0})


func _pops_tick(dt: float) -> void:
	var i := pops.size() - 1
	while i >= 0:
		var pp: Dictionary = pops[i]
		pp.t += dt
		var l: Label = pp.l
		var p: Vector3 = pp.p + Vector3(0, pp.t * 3.0, 0)
		if pp.t > 1.0 or state != PLAY:
			l.queue_free()
			pops.remove(i)
		elif cam.is_position_behind(p):
			l.visible = false
		else:
			l.visible = true
			var sp: Vector2 = cam.unproject_position(p)
			var k: float = clamp(pp.t / 0.15, 0.0, 1.0)
			l.rect_pivot_offset = l.rect_size * 0.5
			l.rect_scale = Vector2.ONE * (0.5 + 0.7 * k - 0.2 * clamp((pp.t - 0.15) / 0.2, 0.0, 1.0))
			l.rect_position = sp - l.rect_size * 0.5
			l.modulate.a = clamp((1.0 - pp.t) / 0.35, 0.0, 1.0)
		i -= 1


# vitrine da escolha do veiculo: o veiculo gira no disco e a camera fica de frente, em 3/4
func _showroom(dt: float) -> bool:
	var on: bool = state == MENU and sel_step == 1
	if on:
		menu_spin += dt * 1.1
	else:
		menu_spin = lerp(menu_spin, round(menu_spin / TAU) * TAU, min(1.0, dt * 3.0))
	if show_disc:
		show_disc.visible = on and UI_LAYOUT != 3
		if show_disc.visible:
			var low := 0.0
			for w in wheels:
				low = min(low, w[2].y - w[1])
			if wheels.empty():
				low = -1.18
			show_disc.translation = player.translation + Vector3(0, low, 0)
			show_disc.rotation.y = -t_all * 0.5
	return on


# volante: le o eixo do Pico/volante USB com centro automatico, curso e folga ajustaveis
var joy_span := {}


var joy_analog := {}      # joystick que ja mandou um valor do meio do curso = volante analogico (Pico)
var joy_an_v := 0.0       # ultimo valor dos volantes analogicos
var joy_dig_v := 0.0      # ultimo valor dos volantes digitais (Zero Delay: -1, 0 ou 1)
var dig_steer := 0.0      # volante digital depois da rampa


func _joy_steer() -> float:
	var best := 0.0
	joy_an_v = 0.0
	joy_dig_v = 0.0
	for j in Input.get_connected_joypads():
		# Zero Delay com a chave no modo "hat": esquerda/direita chegam como setas do controle
		var hat: float = (1.0 if Input.is_joy_button_pressed(j, JOY_DPAD_RIGHT) else 0.0) - (1.0 if Input.is_joy_button_pressed(j, JOY_DPAD_LEFT) else 0.0)
		if hat != 0.0 and VOLANTE_DIGITAL != 2:
			if inverter_volante:
				hat = -hat
			joy_dig_v = hat
			if abs(hat) > abs(best):
				best = hat
		var raw: float = Input.get_joy_axis(j, EIXO_VOLANTE)
		if CENTRO_AUTOMATICO:
			if not joy_seen.has(j):
				joy_seen[j] = t_all
			if not joy_center.has(j):
				if t_all - joy_seen[j] < 0.6:
					continue
				joy_center[j] = raw if abs(raw) < 0.4 else 0.0
			raw -= joy_center[j]
		# volante analogico passa pelos valores do meio; a Zero Delay so manda -1, 0 ou 1
		if abs(raw) > 0.12 and abs(raw) < 0.85:
			joy_analog[j] = true
		var digital: bool = VOLANTE_DIGITAL == 1 or (VOLANTE_DIGITAL == 0 and not joy_analog.has(j))
		if digital:
			var dv: float = sign(raw) if abs(raw) > 0.5 else 0.0
			if inverter_volante:
				dv = -dv
			if abs(dv) > abs(joy_dig_v):
				joy_dig_v = dv
			if abs(dv) > abs(best):
				best = dv
			continue
		var curso: float = CURSO_VOLANTE
		if CURSO_AUTOMATICO:      # o maior giro ja visto vira o "fim do curso" (nunca menos de 0.22)
			var span: float = max(float(joy_span.get(j, 0.0)), abs(raw))
			joy_span[j] = span
			curso = clamp(span * 0.9, 0.22, CURSO_VOLANTE)
		var ax: float = raw / max(0.2, curso)
		if inverter_volante:
			ax = -ax
		if abs(ax) <= ZONA_MORTA:
			continue
		ax = sign(ax) * min(1.0, (abs(ax) - ZONA_MORTA) / (1.0 - ZONA_MORTA))
		if abs(ax) > abs(joy_an_v):
			joy_an_v = ax
		if abs(ax) > abs(best):
			best = ax
	return best


# direcao na partida: o que e liga/desliga (Zero Delay, setas, teclado) vira aos poucos enquanto segura;
# o volante analogico (Pico) vale direto
func _play_steer(dt: float) -> float:
	if demo_on:
		return demo_k
	var kd := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	if Input.is_key_pressed(KEY_A):
		kd -= 1.0
	if Input.is_key_pressed(KEY_D):
		kd += 1.0
	_joy_steer()
	if abs(joy_dig_v) > abs(kd):
		kd = joy_dig_v
	kd = clamp(kd, -1.0, 1.0)
	if kd == 0.0:
		dig_steer = move_toward(dig_steer, 0.0, dt / 0.16)      # soltou: volta para o meio
	elif dig_steer * kd < 0.0:
		dig_steer = move_toward(dig_steer, 0.0, dt / 0.07)      # virou para o outro lado: passa rapido pelo meio
	else:
		if abs(dig_steer) < 0.12:
			dig_steer = 0.12 * sign(kd)      # resposta na hora, mesmo num toque curtinho
		dig_steer = move_toward(dig_steer, kd, dt / max(0.05, RAMPA_DIGITAL))
	var k: float = dig_steer
	var ka: float = joy_an_v
	if VOLANTE_MOUSE and abs(mouse_steer) > abs(ka):
		ka = mouse_steer
	if abs(ka) > abs(k):
		k = ka
	if k == 0.0 and touching:
		k = touch_steer
	return clamp(k, -1.0, 1.0)



# ---- vitrine dos cenarios (etapa 2 do menu) ----
# foto grande do cenario em foco, com zoom lento ("Ken Burns") e troca suave.
# Enquanto a foto cobre a tela, o 3D nem e desenhado: o menu fica levinho na Mali.
var vista_root: Control
var vista_a: TextureRect
var vista_b: TextureRect
var vista_texs := []
var vista_cur := -1
var vista_fade := 1.0
var vista_k := 0.0
var vista_on := 0.0
var vista_tag: PanelContainer
var vista_sb: StyleBoxFlat
var vista_name: Label
var vista_desc: Label
var vista_pop := 0.0
var menu_bot: ColorRect


func _vista_make() -> void:
	for i in THEMES.size():
		var tx := _opt_tex("res://vista_%d.jpg" % i)
		vista_texs.append(tx if tx else tex_thumbs[i])
	vista_root = Control.new()
	vista_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(vista_root)
	menu.move_child(vista_root, 0)
	vista_root.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	vista_root.visible = false
	for k in 2:
		var tr := TextureRect.new()
		tr.expand = true
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vista_root.add_child(tr)
		if k == 0:
			vista_b = tr
		else:
			vista_a = tr
	# plaquinha com o nome e a frase do cenario, logo abaixo do "ESCOLHA O CENARIO"
	vista_tag = PanelContainer.new()
	vista_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vista_tag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vista_sb = StyleBoxFlat.new()
	vista_sb.set_corner_radius_all([26, 8, 40, 14][UI_LAYOUT])
	vista_sb.set_border_width_all(4)
	vista_sb.border_color = Color.white if UI_LAYOUT != 1 else UI_ACCENT
	vista_sb.shadow_color = Color(0, 0, 0, 0.3)
	vista_sb.shadow_size = 8
	vista_sb.content_margin_left = 30
	vista_sb.content_margin_right = 30
	vista_sb.content_margin_top = 2
	vista_sb.content_margin_bottom = 6
	vista_tag.add_stylebox_override("panel", vista_sb)
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_constant_override("separation", -6)
	vista_tag.add_child(vb)
	vista_name = _label(vb, "", 40)
	vista_desc = _label(vb, "", 22)
	var hp: Node = hint_lbl.get_parent()
	hp.add_child(vista_tag)
	hp.move_child(vista_tag, hint_lbl.get_index() + 1)
	vista_tag.visible = false


func _vista_tick(dt: float) -> void:
	if vista_root == null:
		return
	var in_menu: bool = state == MENU and sel_step == 2 and not (splash != null and splash.visible)
	if in_menu:
		vista_on = min(1.0, vista_on + dt * 3.0)
	elif state != MENU:
		vista_on = 0.0      # saiu do menu: o 3D volta na hora
	else:
		vista_on = max(0.0, vista_on - dt * 4.0)
	vista_root.visible = vista_on > 0.0
	vista_root.modulate.a = vista_on
	if menu_bot:      # a faixa de baixo fica mais clarinha: a foto aparece inteira
		menu_bot.modulate.a = 1.0 - 0.55 * vista_on
	vista_tag.visible = in_menu and UI_LAYOUT != 2      # no aviao a escolha fica so nos cartoes (bolhas)
	var off3d: bool = in_menu and vista_on >= 1.0
	if off3d != esc3d_off:
		_set_3d_off(off3d)
	if not vista_root.visible:
		return
	var vs := get_viewport().get_visible_rect().size
	if theme_focus != vista_cur:
		if vista_cur >= 0:      # a foto antiga fica atras, parada, enquanto a nova aparece
			vista_b.texture = vista_a.texture
			vista_b.rect_position = vista_a.rect_position
			vista_b.rect_scale = vista_a.rect_scale
			vista_fade = 0.0
		else:
			vista_b.texture = null
			vista_fade = 1.0
		vista_cur = theme_focus
		vista_a.texture = vista_texs[vista_cur]
		vista_k = 0.0
		var th: Dictionary = THEMES[vista_cur]
		vista_name.text = th.name
		var ds: String = THEME_DESC[vista_cur] if vista_cur < THEME_DESC.size() else ""
		vista_desc.text = ds
		vista_desc.visible = ds != ""
		_fit_font(vista_desc, ds, 22, 760.0)
		var bc: Color = th.btn
		vista_sb.bg_color = Color(bc.r, bc.g, bc.b, 0.9) if UI_LAYOUT != 1 else Color(UI_DARK.r, UI_DARK.g, UI_DARK.b, 0.88)
		vista_pop = 1.0
	vista_fade = min(1.0, vista_fade + dt * 3.2)
	vista_a.modulate.a = vista_fade
	vista_k += dt
	# zoom lento e um passeio de lado, como camera de documentario
	var z: float = 1.04 + 0.07 * (0.5 - 0.5 * cos(vista_k * 0.4))
	vista_a.rect_size = vs
	vista_b.rect_size = vs
	vista_a.rect_pivot_offset = vs * 0.5
	vista_b.rect_pivot_offset = vs * 0.5
	vista_a.rect_scale = Vector2(z, z)
	vista_a.rect_position = Vector2(sin(vista_k * 0.27) * vs.x * 0.015, -sin(vista_k * 0.21) * vs.y * 0.01)
	vista_pop = max(0.0, vista_pop - dt * 4.0)
	vista_tag.rect_pivot_offset = vista_tag.rect_size * 0.5
	vista_tag.rect_scale = Vector2.ONE * (1.0 + 0.1 * vista_pop * vista_pop)


# ---- som de ambiente de cada cenario (ambiente_N.ogg, loop de 12 s): ondas, vento, passaros,
# pinguins, grilos, cidade neon... Toca na corrida e baixinho na vitrine de cenarios.
var amb: AudioStreamPlayer
var amb_i := -1
var amb_db := -60.0


func _ogg(path: String) -> AudioStream:
	var st: AudioStream = null
	if ResourceLoader.exists(path):
		st = load(path) as AudioStream
	if st == null:
		var f := File.new()
		if f.file_exists(path) and f.open(path, File.READ) == OK:
			var og := AudioStreamOGGVorbis.new()
			og.data = f.get_buffer(f.get_len())
			f.close()
			st = og
	if st is AudioStreamOGGVorbis:
		st.loop = true
	return st


func _amb_tick(dt: float) -> void:
	if amb == null:
		amb = AudioStreamPlayer.new()
		amb.volume_db = -60.0
		add_child(amb)
	var want_i := -1
	var want_db := -60.0
	if state == PLAY or state == WIN:
		want_i = theme_i
		want_db = VOLUME_AMBIENTE
	elif state == MENU and sel_step == 2 and not (splash != null and splash.visible):
		want_i = theme_focus
		want_db = VOLUME_AMBIENTE - 4.0
	if want_i >= 0 and want_i != amb_i:
		amb_i = want_i
		amb.stream = amb_cache[amb_i] if amb_cache.has(amb_i) else _ogg("res://ambiente_%d.ogg" % amb_i)
		amb_db = -36.0
		if amb.stream:
			amb.play()
	amb_db = lerp(amb_db, want_db, min(1.0, dt * 2.5))
	amb.volume_db = amb_db
	if want_i < 0 and amb_db < -50.0 and amb.playing:
		amb.stop()
		amb_i = -1


# ---------------------------------------------------------------- save
func _load() -> void:
	owned_m = []
	for i in MODELS.size():
		owned_m.append(i == 0)
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) != OK:
		return
	_op_load(cf)
	bank = int(cf.get_value("s", "bank", 0))
	quality = int(cf.get_value("s", "quality", 2))
	esc3d = float(clamp(float(cf.get_value("s", "esc3d", 1.0)), ESCALA_3D_MIN, 1.0))
	color_i = int(clamp(int(cf.get_value("s", "color", 0)), 0, COLORS.size() - 1))
	var st: Array = cf.get_value("s", "stars", [])
	for i in int(min(st.size(), stars_by_theme.size())):
		stars_by_theme[i] = int(st[i])
	var ow: Array = cf.get_value("s", "owned", [])
	for i in int(min(ow.size(), owned.size())):
		owned[i] = bool(ow[i])
	owned[0] = true
	var om: Array = cf.get_value("s", "owned_m", [])
	for i in int(min(om.size(), owned_m.size())):
		owned_m[i] = bool(om[i])
	owned_m[0] = true
	model_i = int(clamp(int(cf.get_value("s", "model", 0)), 0, MODELS.size() - 1))
	credits = int(max(0, int(cf.get_value("s", "credits", 0))))


func _save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("s", "bank", bank)
	cf.set_value("s", "quality", quality)
	cf.set_value("s", "esc3d", esc3d)
	cf.set_value("s", "color", color_i)
	cf.set_value("s", "stars", stars_by_theme)
	cf.set_value("s", "owned", owned)
	cf.set_value("s", "model", model_i)
	cf.set_value("s", "credits", credits)
	cf.set_value("s", "owned_m", owned_m)
	_op_store(cf)
	cf.save(SAVE_PATH)


# ---------------------------------------------------------------- configuracoes do operador
func _op_load(cf: ConfigFile) -> void:
	if cf.has_section("op"):
		op_custom = true
		modo_ficha = bool(cf.get_value("op", "ficha", MODO_FICHA))
		tempo_fase = float(clamp(float(cf.get_value("op", "tempo", TEMPO_FASE)), 60.0, 300.0))
		fichas_partida = int(clamp(int(cf.get_value("op", "fichas", FICHAS_POR_PARTIDA)), 1, 5))
		inverter_volante = bool(cf.get_value("op", "inverter", INVERTER_VOLANTE))
		vitrine_on = bool(cf.get_value("op", "vitrine", VITRINE))
		quiosque_on = bool(cf.get_value("op", "quiosque", QUIOSQUE))
		op_vol = int(clamp(int(cf.get_value("op", "volume", 10)), 0, 10))
		op_music = bool(cf.get_value("op", "musica", true))
	op_games = int(cf.get_value("contador", "partidas", 0))
	op_coins = int(cf.get_value("contador", "fichas", 0))


func _op_store(cf: ConfigFile) -> void:
	if op_custom:
		cf.set_value("op", "ficha", modo_ficha)
		cf.set_value("op", "tempo", tempo_fase)
		cf.set_value("op", "fichas", fichas_partida)
		cf.set_value("op", "inverter", inverter_volante)
		cf.set_value("op", "vitrine", vitrine_on)
		cf.set_value("op", "quiosque", quiosque_on)
		cf.set_value("op", "volume", op_vol)
		cf.set_value("op", "musica", op_music)
	cf.set_value("contador", "partidas", op_games)
	cf.set_value("contador", "fichas", op_coins)


func _op_audio() -> void:
	AudioServer.set_bus_mute(0, op_vol <= 0)
	AudioServer.set_bus_volume_db(0, linear2db(max(0.05, op_vol / 10.0)))
	if music:
		music.volume_db = VOLUME_MUSICA if op_music else -80.0
		music.stream_paused = not op_music


func _make_op_ui() -> void:
	op_box = _full(ui, Control.new())
	op_box.visible = false
	op_box.mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color(UI_DARK.r * 0.45, UI_DARK.g * 0.45, UI_DARK.b * 0.45, 0.94)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full(op_box, bg)
	op_title = _label(op_box, "CONFIGURAÇÕES  |  " + TITLE, 34, UI_ACCENT)
	for k in OP_NAMES.size():
		var row := ColorRect.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		op_box.add_child(row)
		var nm := _label(row, str(OP_NAMES[k]), 25)
		nm.align = Label.ALIGN_LEFT
		nm.valign = Label.VALIGN_CENTER
		var vl := _label(row, "", 25, UI_ACCENT)
		vl.align = Label.ALIGN_RIGHT
		vl.valign = Label.VALIGN_CENTER
		op_rows.append({"bg": row, "n": nm, "v": vl})
	op_help = _label(op_box, "VOLANTE: muda o valor   |   BOTÃO: próximo item   |   no último item o BOTÃO salva e sai", 20, Color(0.85, 0.92, 1.0))
	op_note = _label(op_box, "", 22, Color(0.55, 1.0, 0.55))
	op_info = _label(op_box, "", 18, Color(0.75, 0.82, 0.95))
	op_splash_lbl = _label(splash, "", 30, UI_ACCENT)
	op_splash_lbl.visible = false


func _op_layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	var n: int = OP_NAMES.size()
	var w: float = min(1000.0, vs.x - 60.0)
	var rh := 38.0
	var gap := 5.0
	var x0: float = (vs.x - w) * 0.5
	var y0: float = max(76.0, (vs.y - n * (rh + gap) - 120.0) * 0.5 + 4.0)      # embaixo: ajuda + aviso + 2 linhas de informacao
	op_title.rect_size = op_title.get_minimum_size()
	op_title.rect_position = Vector2((vs.x - op_title.rect_size.x) * 0.5, y0 - 64.0)
	for k in n:
		var r: Dictionary = op_rows[k]
		var bg: ColorRect = r.bg
		var sel: bool = k == op_i
		bg.rect_position = Vector2(x0, y0 + k * (rh + gap))
		bg.rect_size = Vector2(w, rh)
		bg.color = Color(UI_ACCENT.r, UI_ACCENT.g, UI_ACCENT.b, 0.34 + 0.08 * sin(t_all * 6.0)) if sel else Color(1, 1, 1, 0.07)
		var nm: Label = r.n
		nm.rect_position = Vector2(20, 0)
		nm.rect_size = Vector2(w * 0.5, rh)
		var vl: Label = r.v
		vl.rect_position = Vector2(w * 0.42, 0)
		vl.rect_size = Vector2(w * 0.58 - 20.0, rh)
		var tx := _op_val(k)
		if sel and k <= 7:
			tx = "<   " + tx + "   >"
		if vl.text != tx:
			vl.text = tx
		vl.add_color_override("font_color", Color.white if sel else UI_ACCENT)
	var yb: float = y0 + n * (rh + gap) + 6.0
	op_help.rect_size = op_help.get_minimum_size()
	op_help.rect_position = Vector2((vs.x - op_help.rect_size.x) * 0.5, yb)
	op_note.rect_size = op_note.get_minimum_size()
	op_note.rect_position = Vector2((vs.x - op_note.rect_size.x) * 0.5, yb + 30.0)
	if op_info:
		var ws: Vector2 = OS.window_size
		var gn: String = gpu_nome if gpu_nome.length() <= 30 else gpu_nome.substr(0, 28) + "…"
		var tx2 := "Imagem: %dx%d   |   %s   |   perfil %s   |   placa: %s\núltima partida: %d quadros/s   |   economia: %d" % [ws.x, ws.y,
				"anti-serrilhado ligado" if get_viewport().msaa != Viewport.MSAA_DISABLED else "anti-serrilhado desligado", perfil_nome, gn, int(round(gov_fps)), gov_lvl]
		if esc3d < 0.999:
			tx2 += "   |   cenário 3D em %d%% (placar e textos em resolução cheia)" % int(round(esc3d * 100.0))
		if ws.y < 1000.0:
			tx2 += "   (TV box em 720p: ponha a saída de vídeo em 1080p nas configurações do aparelho)"
		if op_info.text != tx2:
			op_info.text = tx2
		op_info.rect_size = op_info.get_minimum_size()
		op_info.rect_position = Vector2((vs.x - op_info.rect_size.x) * 0.5, vs.y - op_info.rect_size.y - 14.0)


func _op_val(k: int) -> String:
	match k:
		0:
			return "%d:%02d MIN" % [int(tempo_fase) / 60, int(tempo_fase) % 60]
		1:
			return "COM FICHA" if modo_ficha else "LIVRE"
		2:
			return str(fichas_partida) + ("" if modo_ficha else "  (só no modo ficha)")
		3:
			return "MUDO" if op_vol <= 0 else "%d / 10" % op_vol
		4:
			return "LIGADA" if op_music else "DESLIGADA"
		5:
			return "SIM" if inverter_volante else "NÃO"
		6:
			return "LIGADA" if vitrine_on else "DESLIGADA"
		7:
			if qk == null:
				return ("SIM" if quiosque_on else "NÃO") + "  (só na TV box)"
			if not quiosque_on:
				return "NÃO (app comum)"
			return "SIM: abre ao ligar" if qk_ini else "SIM: ao sair, escolha o jogo e SEMPRE"
		8:      # o volante ao vivo: a bolinha anda junto
			var pos := int(round((_op_steer() + 1.0) * 0.5 * 20.0))
			var bar := ""
			for i in 21:
				bar += "O" if i == pos else "-"
			return "ESQ " + bar + " DIR"
		9:
			if k == op_i and op_act > 0.0:
				return "ZERANDO... %d%%" % int(op_act / 1.5 * 100.0)
			return "%d PARTIDAS  |  %d FICHAS" % [op_games, op_coins]
		10:
			if k == op_i and op_act > 0.0:
				return "RESTAURANDO... %d%%" % int(op_act / 1.5 * 100.0)
			return "SEGURE O VOLANTE VIRADO" if k == op_i else ""
		11:
			return "APERTE O BOTÃO" if k == op_i else ""
	return ""


func _op_steer() -> float:
	var k := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	if Input.is_key_pressed(KEY_A):
		k -= 1.0
	if Input.is_key_pressed(KEY_D):
		k += 1.0
	var ax := _joy_steer()
	if abs(ax) > abs(k):
		k = ax
	return clamp(k, -1.0, 1.0)


func _btn_down() -> bool:
	if Input.is_action_pressed("ui_accept"):
		return true
	for kk in TECLAS_BOTAO:
		if Input.is_key_pressed(kk):
			return true
	for j in Input.get_connected_joypads():
		for b in JOY_BOTAO:
			if Input.is_joy_button_pressed(j, b):
				return true
	return false


# segurar o botao de servico (tecla 9 / F9 / K11) abre as configuracoes; na abertura, abre quando tudo estiver pronto
func _cfg_down() -> bool:
	for k in TECLAS_CONFIG:
		if Input.is_key_pressed(k):
			return true
	for j in Input.get_connected_joypads():
		for b in JOY_CONFIG:
			if Input.is_joy_button_pressed(j, b):
				return true
	return false


func _op_hold_tick(dt: float) -> void:
	if op_want and not op_on and state != SPLASH and state != LOAD and not booting and not building and player != null:
		op_want = false
		_op_open()
	if op_splash_lbl:
		var show: bool = state == SPLASH and op_want
		op_splash_lbl.visible = show
		if show:
			op_splash_lbl.text = "CONFIGURAÇÕES: JÁ VAI ABRIR..."
			op_splash_lbl.rect_size = op_splash_lbl.get_minimum_size()
			var vs := get_viewport().get_visible_rect().size
			op_splash_lbl.rect_position = Vector2((vs.x - op_splash_lbl.rect_size.x) * 0.5, 44.0)      # no alto: nao cobre o logo nem a barra
	if op_on or not _cfg_down():
		op_hold = 0.0
		op_hold_ms = -1
		return
	var agora := OS.get_ticks_msec()
	if op_hold_ms < 0:
		op_hold_ms = agora
	var antes := op_hold
	op_hold = (agora - op_hold_ms) / 1000.0
	if op_hold >= CONFIG_SEGURAR and antes < CONFIG_SEGURAR:
		_play_snd("good")
		_op_request()


func _op_request() -> void:
	if op_on:
		return
	if state == SPLASH or state == LOAD or booting or building or player == null:
		op_want = true
		return
	if state == PLAY and not demo_on:      # partida valendo: espera acabar
		return
	_op_open()


func _op_open() -> void:
	op_on = true
	op_i = 0
	op_idle = 0.0
	op_act = 0.0
	op_latch = 0
	op_tempo0 = tempo_fase
	op_qk0 = quiosque_on
	if qk != null:
		qk_ini = bool(qk.e_inicio())
	op_note.text = ""
	if not demo_on:      # o jogo fica rodando sozinho atras da tela (nada de escolha correndo o tempo)
		_demo_start()
	op_box.visible = true
	_op_layout()
	_play_snd("good")


func _op_close() -> void:
	op_on = false
	op_box.visible = false
	_save()
	_qk_apply()
	if tempo_fase != op_tempo0:      # o circuito depende do tempo da partida: monta tudo de novo
		get_tree().reload_current_scene()
		return
	exit_btn.visible = false
	_refresh_menu()
	if vitrine_on:
		_demo_start()
	else:
		_go_menu()


# quiosque no Android: liga/desliga a "tela inicial" do jogo. Ligado e ainda nao escolhido:
# o Android pergunta qual tela inicial usar (o operador marca o jogo e "Sempre")
func _qk_init() -> void:
	if OS.get_name() == "Android" and Engine.has_singleton("LazerQuiosque"):
		qk = Engine.get_singleton("LazerQuiosque")
		qk.definir(quiosque_on)


func _qk_apply() -> void:
	if qk == null:
		return
	qk.definir(quiosque_on)
	if quiosque_on and not bool(qk.e_inicio()):
		qk.escolher_inicio()


func _op_note(tx: String) -> void:
	op_note.text = tx
	op_note_t = 2.5


func _op_input(e: InputEvent) -> void:
	if not e.is_pressed() or e.is_echo():
		return
	op_idle = 0.0
	if e.is_action("ui_up"):
		op_i = (op_i - 1 + OP_NAMES.size()) % OP_NAMES.size()
		op_act = 0.0
		_play_snd("click")
		return
	if e.is_action("ui_down"):
		op_i = (op_i + 1) % OP_NAMES.size()
		op_act = 0.0
		_play_snd("click")
		return
	if e is InputEventKey and e.scancode == KEY_ESCAPE:
		_op_close()
		return
	if e.is_action("ui_accept") or (e is InputEventKey and e.scancode in TECLAS_BOTAO) \
			or (e is InputEventJoypadButton and e.button_index in JOY_BOTAO) or e is InputEventMouseButton or e is InputEventScreenTouch:
		if op_i == OP_NAMES.size() - 1:
			_op_close()
			return
		op_i = (op_i + 1) % OP_NAMES.size()
		op_act = 0.0
		_play_snd("click")


func _op_change(d: int) -> void:
	match op_i:
		0:
			tempo_fase = clamp(tempo_fase + 30.0 * d, 60.0, 300.0)
		1:
			modo_ficha = not modo_ficha
		2:
			fichas_partida = int(clamp(fichas_partida + d, 1, 5))
		3:
			op_vol = int(clamp(op_vol + d, 0, 10))
			_op_audio()
		4:
			op_music = not op_music
			_op_audio()
		5:
			inverter_volante = not inverter_volante
		6:
			vitrine_on = not vitrine_on
		7:
			quiosque_on = not quiosque_on
		_:
			return
	op_custom = true
	_play_snd("click", 1.0 + 0.05 * d)


func _op_tick(dt: float) -> void:
	_op_layout()
	op_idle += dt
	if op_note_t > 0.0:
		op_note_t -= dt
		if op_note_t <= 0.0:
			op_note.text = ""
	var k := _op_steer()
	if abs(k) > 0.35:
		op_idle = 0.0
	if op_idle > 120.0:      # esqueceram aberta: salva e volta para o jogo sozinha
		_op_close()
		return
	# zerar contador / padrao de fabrica: segurar o volante virado 1,5 s (nao acontece sem querer)
	if op_i == 9 or op_i == 10:
		if abs(k) > 0.6:
			op_act += dt
			if op_act >= 1.5:
				op_act = 0.0
				if op_i == 9:
					op_games = 0
					op_coins = 0
					_op_note("CONTADOR ZERADO")
				else:
					modo_ficha = MODO_FICHA
					tempo_fase = TEMPO_FASE
					fichas_partida = FICHAS_POR_PARTIDA
					inverter_volante = INVERTER_VOLANTE
					vitrine_on = VITRINE
					quiosque_on = QUIOSQUE
					op_vol = 10
					op_music = true
					op_custom = false
					_op_audio()
					_op_note("VALORES DE FÁBRICA RESTAURADOS")
				_play_snd("good")
				op_latch = 2      # so volta a contar depois de soltar
		elif abs(k) < 0.3:
			op_act = 0.0
			op_latch = 0
		return
	if abs(k) < 0.35:
		op_latch = 0
		return
	var d := 1 if k > 0.0 else -1
	if op_latch == 0:
		op_latch = d
		op_rep = 0.5
		_op_change(d)
	elif op_latch == d and (op_i == 0 or op_i == 2 or op_i == 3):      # numeros: segurando, continua mudando
		op_rep -= dt
		if op_rep <= 0.0:
			op_rep = 0.2
			_op_change(d)


# ---------------------------------------------------------------- sons
func _tone(freqs: Array, dur: float, vol: float) -> AudioStreamSample:
	var rate := 16000
	var n := int(dur * rate)
	var seg := int(max(1, n / freqs.size()))
	var data := PoolByteArray()
	data.resize(n * 2)
	for i in n:
		var f: float = freqs[int(min(i / seg, freqs.size() - 1))]
		var fade: float = 1.0 - float(i % seg) / seg
		var v := int(sin(TAU * f * i / rate) * fade * vol * 32000.0)
		if v < 0:
			v += 65536
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamSample.new()
	wav.format = AudioStreamSample.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav


# som de um arquivo WAV da pasta do projeto (importado ou lido direto do disco)
func _wav(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		var s = load(path)
		if s is AudioStream:
			return s
	var f := File.new()
	if f.file_exists(path) and f.open(path, File.READ) == OK:
		var buf := f.get_buffer(f.get_len())
		f.close()
		if buf.size() > 44:
			var w := AudioStreamSample.new()
			w.format = AudioStreamSample.FORMAT_16_BITS
			w.mix_rate = 22050
			w.data = buf.subarray(44, buf.size() - 1)
			return w
	return null


# cada jogo tem os seus efeitos (som_*.wav); sem os arquivos, usa bipes gerados por codigo
func _make_sounds() -> void:
	var defs := {
		"coin": [[988.0, 1319.0], 0.16, 0.35, "moeda"], "bump": [[170.0, 110.0], 0.28, 0.6, "batida"],
		"turbo": [[440.0, 660.0, 880.0], 0.3, 0.4, "turbo"], "good": [[784.0, 988.0, 1175.0], 0.27, 0.4, "bom"],
		"win": [[523.0, 659.0, 784.0, 1047.0, 1047.0], 0.9, 0.45, "vitoria"], "click": [[660.0], 0.08, 0.35, "clique"],
		"no": [[220.0, 196.0], 0.2, 0.4, "nao"], "cheer": [[523.0, 659.0, 784.0, 1047.0, 1319.0], 0.32, 0.35, "festa"],
		"stunt": [[330.0, 494.0, 660.0], 0.3, 0.4, "manobra"], "shot": [[1400.0, 900.0], 0.12, 0.3, "tiro"],
		"boom": [[95.0, 70.0, 55.0], 0.45, 0.6, "explosao"], "whoosh": [[520.0, 780.0], 0.22, 0.25, "arco"],
		"arrow": [[1900.0, 1500.0, 1100.0], 0.3, 0.22, "flecha"], "pass": [[660.0, 880.0], 0.18, 0.3, "ultrapassa"],
		"splash": [[300.0, 520.0], 0.18, 0.3, "respingo"],
		# batidas: cada obstaculo com o seu som
		"cone": [[430.0, 260.0], 0.2, 0.5, "cone"], "poca": [[600.0, 1200.0, 800.0], 0.3, 0.3, "poca"],
		"oleo": [[980.0, 1100.0, 860.0], 0.6, 0.3, "oleo"],
		"lataria": [[523.0, 1187.0, 110.0], 0.35, 0.5, "lataria"], "buraco": [[90.0, 50.0], 0.3, 0.6, "buraco"],
		"trovao": [[70.0, 55.0, 45.0], 0.9, 0.55, "trovao"], "tronco": [[330.0, 150.0], 0.2, 0.5, "tronco"],
		"pedra": [[120.0, 70.0], 0.3, 0.55, "pedra"], "flechada": [[210.0, 190.0], 0.3, 0.45, "flechada"],
		"guincho": [[300.0, 420.0], 0.5, 0.3, "guincho"], "corrente": [[410.0, 160.0], 0.4, 0.5, "corrente"],
		"fogos": [[880.0, 1320.0, 1760.0], 0.5, 0.3, "fogos"],
		"credito": [[988.0, 1319.0, 1568.0, 2093.0], 0.5, 0.4, "credito"],
	}
	for k in defs:
		var p := AudioStreamPlayer.new()
		var d: Array = defs[k]
		var st := _wav("res://som_%s.wav" % d[3])
		p.stream = st if st else _tone(d[0], d[1], d[2])
		p.volume_db = -3.0
		add_child(p)
		_snd[k] = p
	for k in ["fogos1", "fogos2"]:      # fogos em sequencia: um nao corta o estalinho do outro
		var p2 := AudioStreamPlayer.new()
		p2.stream = _snd["fogos"].stream
		add_child(p2)
		_snd[k] = p2
	for k in ["fogos", "fogos1", "fogos2"]:
		_snd[k].volume_db = -5.0


# som do motor em loop (res://som_motor.wav): o tom sobe com a velocidade e com o turbo
var eng: AudioStreamPlayer
var eng_db := -60.0
var eng_rev := 0.0


func _make_engine() -> void:
	var st = _wav("res://som_motor.wav")
	if st == null or not (st is AudioStreamSample):
		return
	var smp: AudioStreamSample = st
	if smp.format == AudioStreamSample.FORMAT_IMA_ADPCM:
		return
	var bps: int = 2 if smp.format == AudioStreamSample.FORMAT_16_BITS else 1
	var frames: int = smp.data.size() / (bps * (2 if smp.stereo else 1))
	smp.loop_mode = AudioStreamSample.LOOP_FORWARD
	smp.loop_begin = 0
	smp.loop_end = frames
	eng = AudioStreamPlayer.new()
	eng.stream = smp
	eng.volume_db = -60.0
	add_child(eng)
	eng.play()


func _engine_tick(dt: float) -> void:
	if eng == null:
		return
	var want := -60.0
	var pit := 0.72
	var mp: float = 1.0 + 0.07 * float((model_i * 3) % 5 - 2)      # cada modelo com o seu tom
	eng_rev = max(0.0, eng_rev - dt * 1.6)
	if state == PLAY:
		want = VOLUME_MOTOR
		if count_t > 0.0:      # acelerando na largada: vrum, vrum!
			pit = 0.72 + 0.25 * pow(abs(sin(t_all * 4.0)), 4.0)
		else:
			pit = 0.7 + 0.55 * clamp(speed / (BASE_SPEED * 1.4), 0.0, 1.3)
	elif state == WIN:
		want = VOLUME_MOTOR - 5.0
		pit = 0.65 + 0.25 * clamp(win_speed / BASE_SPEED, 0.0, 1.0)
	elif state == MENU and sel_step == 1:      # escolhendo o veiculo: motor ligado em marcha lenta
		want = VOLUME_MOTOR - 3.0
		pit = 0.7 + 0.03 * sin(t_all * 2.0)
	pit += eng_rev * 0.45
	eng_db = lerp(eng_db, want, min(1.0, dt * 3.0))
	eng.volume_db = eng_db
	eng.pitch_scale = clamp(lerp(eng.pitch_scale, pit * mp, min(1.0, dt * 5.0)), 0.3, 3.0)


# trilha do jogo: res://musica.ogg (cada jogo tem a sua). Sem o arquivo, toca
# uma musiquinha simples gerada por codigo.
func _make_music() -> void:
	music = AudioStreamPlayer.new()
	music.volume_db = VOLUME_MUSICA
	var st: AudioStream = null
	if ResourceLoader.exists("res://musica.ogg"):
		st = load("res://musica.ogg") as AudioStream
	if st == null:
		var f := File.new()
		if f.file_exists("res://musica.ogg") and f.open("res://musica.ogg", File.READ) == OK:
			var og := AudioStreamOGGVorbis.new()
			og.data = f.get_buffer(f.get_len())
			f.close()
			st = og
	if st is AudioStreamOGGVorbis:
		st.loop = true
	if st == null:
		st = _music_fallback()
		music.volume_db = -9.0
	music.stream = st
	add_child(music)
	music.play()


func _music_fallback() -> AudioStream:
	var rate := 11025
	var lead := [0, 4, 7, 12, 9, 7, 4, 7, 5, 9, 12, 14, 12, 9, 7, 4, 0, 4, 7, 12, 14, 16, 14, 12, 9, 12, 9, 7, 5, 7, 4, 2]
	var bass := [0, 0, 5, 5, 0, 0, 5, 7]
	var step := int(rate * 0.19)
	var n := step * lead.size()
	var data := PoolByteArray()
	data.resize(n * 2)
	var base: float = 261.63 * MUSIC_PITCH
	var p1 := 0.0
	var p2 := 0.0
	for i in n:
		var k: int = i / step
		var f1: float = base * pow(2.0, lead[k] / 12.0)
		var f2: float = base * 0.5 * pow(2.0, bass[k / 4] / 12.0)
		p1 += TAU * f1 / rate
		p2 += TAU * f2 / rate
		var e := 1.0 - float(i % step) / step
		var s := (sin(p1) + 0.35 * sin(p1 * 2.0)) * e * 0.28 + sin(p2) * (0.5 + 0.5 * e) * 0.22
		var v := int(s * 32000.0)
		if v < 0:
			v += 65536
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamSample.new()
	wav.format = AudioStreamSample.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	wav.loop_mode = AudioStreamSample.LOOP_FORWARD
	wav.loop_end = n
	return wav


func _play_snd(k: String, pitch := 1.0) -> void:
	var p: AudioStreamPlayer = _snd[k]
	p.pitch_scale = pitch
	p.play()


# ------------------------------------------------------------ ambiente
func _make_env() -> void:
	env = Environment.new()
	if CEU_SIMPLES:
		env.background_mode = Environment.BG_COLOR
	else:
		sky = ProceduralSky.new()
		sky.texture_size = ProceduralSky.TEXTURE_SIZE_256
		sky.sun_latitude = 38.0
		sky.sun_longitude = 150.0
		sky.sun_angle_min = 0.1      # o sol do ceu procedural fica pixelado:
		sky.sun_angle_max = 0.2      # desligado aqui e desenhado nitido mais abaixo
		sky.sun_energy = 0.0
		sky.sun_color = Color(1.0, 0.97, 0.85)
		env.background_mode = Environment.BG_SKY
		env.background_sky = sky
	env.ambient_light_color = Color(0.55, 0.57, 0.64)
	env.ambient_light_sky_contribution = 0.0
	env.fog_enabled = true
	env.fog_depth_begin = 70.0
	env.fog_depth_end = VER_LONGE
	env.fog_sun_amount = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun_light = DirectionalLight.new()
	sun_light.rotation_degrees = Vector3(-50, -35, 0)
	sun_light.light_energy = 0.62
	sun_light.light_color = Color(1.0, 0.97, 0.9)
	add_child(sun_light)
	cam = Camera.new()
	cam.fov = 62.0
	# sol nitido: um quadro com textura de 256 px sempre no fundo do ceu,
	# atras dos morros (profundidade maxima) e sem sofrer com a neblina
	var ss := Shader.new()
	ss.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, skip_vertex_transform;
uniform sampler2D tex;
uniform vec3 dir;
uniform float vflip = 0.0;
void vertex() {
	if (vflip > 0.5) {
		UV.y = 1.0 - UV.y;
	}
	vec3 c = normalize((INV_CAMERA_MATRIX * vec4(dir, 0.0)).xyz) * 10.0;
	VERTEX = c + vec3(VERTEX.xy * 3.5, 0.0);
	vec4 p = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	POSITION = vec4(p.xy, p.w * 0.9999, p.w);
}
void fragment() {
	vec4 t = texture(tex, UV);
	ALBEDO = t.rgb;
	ALPHA = t.a;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = ss
	# sol.png = astro principal do jogo; sol_1.png, sol_2.png = outros astros (lua, planeta...)
	sun_texs = [_file_tex("res://sol.png", Texture.FLAG_MIPMAPS | Texture.FLAG_FILTER, "sun", 96)]
	for k in [1, 2, 3]:
		sun_texs.append(_file_tex("res://sol_%d.png" % k, Texture.FLAG_MIPMAPS | Texture.FLAG_FILTER, "sun", 96) if ResourceLoader.exists("res://sol_%d.png" % k) else sun_texs[0])
	sm.set_shader_param("tex", sun_texs[0])
	sm.set_shader_param("dir", Vector3(0.62, 0.4, -1.0).normalized())
	sun_mat = sm
	var sun_q := MeshInstance.new()
	sun_q.mesh = QuadMesh.new()
	sun_q.material_override = sm
	sun_q.extra_cull_margin = 16000.0
	sun_q.translation = Vector3(0, 0, -10)
	sun_q.visible = not CEU_SIMPLES
	cam.add_child(sun_q)
	# painel do ceu: uma faixa em volta da camera com nuvens (ou estrelas) pintadas.
	# 1 draw call, fica sempre no fundo e so pinta onde nao tem cenario na frente.
	var ps := Shader.new()
	ps.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, skip_vertex_transform;
uniform sampler2D tex;
uniform vec4 tint : hint_color = vec4(1.0);
uniform vec4 htint : hint_color = vec4(1.0, 1.0, 1.0, 0.0);
void vertex() {
	VERTEX = (INV_CAMERA_MATRIX * vec4(VERTEX, 0.0)).xyz * 60.0;
	vec4 p = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	POSITION = vec4(p.xy, p.w * 0.9998, p.w);
	UV.x += TIME * 0.0016;
}
void fragment() {
	vec4 t = texture(tex, UV);
	vec3 c = t.rgb;
	float hz = smoothstep(0.62, 0.7, UV.y) * htint.a;
	c = mix(c, htint.rgb * (0.68 + 0.42 * dot(c, vec3(0.3, 0.59, 0.11))), hz);
	ALBEDO = c * tint.rgb;
	ALPHA = t.a * tint.a;
}
"""
	pano_mat = ShaderMaterial.new()
	pano_mat.shader = ps
	pano_mat.render_priority = 1
	for k in 2:
		pano_texs.append(_pano_tex("res://fundo_%d.png" % k))
	pano_mat.set_shader_param("tex", pano_texs[0])
	var pst := SurfaceTool.new()
	pst.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pseg := 24
	for k in pseg:
		var a0: float = k * TAU / pseg
		var a1: float = (k + 1) * TAU / pseg
		var u0: float = k * 2.0 / pseg
		var u1: float = (k + 1) * 2.0 / pseg
		var quad := [[a0, 0.62, u0, 0.0], [a1, 0.62, u1, 0.0], [a1, -0.04, u1, 1.0], [a0, 0.62, u0, 0.0], [a1, -0.04, u1, 1.0], [a0, -0.04, u0, 1.0]]
		for q in quad:
			pst.add_uv(Vector2(q[2], q[3]))
			pst.add_vertex(Vector3(cos(q[0]), q[1], sin(q[0])))
	var pano := MeshInstance.new()
	pano.mesh = pst.commit()
	pano.material_override = pano_mat
	pano.extra_cull_margin = 16000.0
	pano.translation = Vector3(0, 0, -10)
	pano.visible = not CEU_SIMPLES
	cam.add_child(pano)
	cam.near = 1.0
	cam.far = VER_LONGE + 10.0
	add_child(cam)
	cam.current = true

	vmat = SpatialMaterial.new()
	vmat.vertex_color_use_as_albedo = true
	vmat.flags_vertex_lighting = true
	vmat.roughness = 1.0
	vmat.metallic_specular = 0.0
	# material do cenario: luz por vertice + vento e brilho da agua calculados
	# na GPU + uma textura de detalhe pequena (128 px) que da "grao" ao chao
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode vertex_lighting, specular_disabled;
uniform sampler2D detail;
uniform vec3 warm = vec3(1.1, 1.04, 0.93);
uniform vec3 cool = vec3(0.76, 0.83, 1.02);
varying vec2 wuv;
varying vec2 wuv2;
varying float wat;
varying vec3 glow;
void vertex() {
	float w = UV.x;
	wuv = VERTEX.xz * 0.085 + vec2(VERTEX.y * 0.1);
	// o brilho da agua corre aqui no vertice: na Mali-450 a conta no pixel perde precisao
	wuv2 = wuv * 1.9 + fract(TIME * vec2(0.06, 0.13));
	wat = step(0.5, UV.y) * step(UV.y, 1.5);
	if (UV.y < 1.5) {
		VERTEX.x += sin(TIME * 1.9 + VERTEX.z * 0.31 + VERTEX.y * 0.4) * w;
		VERTEX.z += cos(TIME * 1.4 + VERTEX.x * 0.23) * w * 0.5;
	} else {      // bichos parados: gingado leve e, de vez em quando, a nadadeira bate
		float ph = fract(UV.y) * 6.98;
		float fq = UV.y < 3.5 ? 1.6 : 3.3;
		float hy = max(VERTEX.y, 0.0);
		VERTEX.x += sin(TIME * fq + ph) * w * hy;
		VERTEX.z += cos(TIME * fq * 0.73 + ph) * w * 0.45 * hy;
		if (UV.y > 5.5) {
			VERTEX.y += sin(TIME * 15.0 + ph) * 0.06 * smoothstep(0.7, 0.95, sin(TIME * 0.8 + ph * 1.3));
		}
	}
	glow = COLOR.rgb * (1.0 - COLOR.a);
	// luz "pintada": faces de cima quentes, de baixo frias, e a base das pecas mais escura
	COLOR.rgb *= mix(cool, warm, NORMAL.y * 0.5 + 0.5);
	if (VERTEX.y > 0.08) {
		COLOR.rgb *= mix(0.72, 1.06, clamp(VERTEX.y * 0.2, 0.0, 1.0));
	}
	if (wat > 0.5) {
		COLOR.rgb += vec3(0.07) * sin(TIME * 2.2 + VERTEX.z * 0.35 + VERTEX.x * 0.12);
	}
}
void fragment() {
	float d = texture(detail, wuv).r;
	vec3 c = COLOR.rgb * (0.76 + 0.48 * d);
	if (wat > 0.5) {
		float s = texture(detail, wuv2).r;
		c += vec3(0.85, 0.95, 1.0) * smoothstep(0.56, 0.74, s * 0.55 + d * 0.5) * 0.5;
	}
	ALBEDO = c;
	EMISSION = glow;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
"""
	smat = ShaderMaterial.new()
	smat.shader = sh
	smat.set_shader_param("detail", _file_tex("res://tex_detalhe.png", Texture.FLAG_MIPMAPS | Texture.FLAG_REPEAT | Texture.FLAG_FILTER, "detail", 128))
	# pintura brilhante dos veiculos: reflexo do sol e contorno de luz, tudo
	# calculado por vertice (barato) e somado como brilho
	var gs := Shader.new()
	gs.code = """shader_type spatial;
render_mode vertex_lighting, specular_disabled;
uniform sampler2D reflexo;
varying vec2 muv;
varying float shine;
varying float skin;
void vertex() {
	vec3 n = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 v = normalize((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	vec3 r = reflect(v, n);
	float m = 2.0 * sqrt(r.x * r.x + r.y * r.y + (r.z + 1.0) * (r.z + 1.0)) + 0.0001;
	muv = vec2(r.x / m + 0.5, 0.5 - r.y / m);
	shine = 0.3 + 0.7 * smoothstep(0.12, 0.5, max(COLOR.r, max(COLOR.g, COLOR.b)));
	skin = 0.0;
	if (abs(COLOR.a - 0.5) < 0.05) {      // pele: brilho suave e um calor por dentro
		shine *= 0.45;
		skin = 1.0;
	}
}
void fragment() {
	ALBEDO = COLOR.rgb;
	EMISSION = texture(reflexo, muv).rgb * shine + COLOR.rgb * vec3(0.2, 0.13, 0.1) * skin;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
"""
	gmat = ShaderMaterial.new()
	gmat.shader = gs
	var cs := Shader.new()      # moeda: a mesma pintura + brilho proprio que pulsa (cada uma no seu ritmo)
	cs.code = gs.code.replace("varying float skin;", "varying float skin;\nvarying float tw;\nuniform float glow_k = 0.3;") \
			.replace("	skin = 0.0;", "	skin = 0.0;\n	tw = 0.7 + 0.3 * sin(TIME * 5.0 + (WORLD_MATRIX[3].x + WORLD_MATRIX[3].z) * 0.37);") \
			.replace("EMISSION = texture(reflexo, muv).rgb * shine + COLOR.rgb * vec3(0.2, 0.13, 0.1) * skin;", "EMISSION = texture(reflexo, muv).rgb * shine + COLOR.rgb * glow_k * tw;")
	coin_mat = ShaderMaterial.new()
	coin_mat.shader = cs
	coin_mat.set_shader_param("glow_k", [0.32, 0.4, 0.62, 0.34][COIN_KIND])
	# a mesma pintura, meio transparente e clareada: usada so no "susto" da batida
	var hs := Shader.new()
	hs.code = gs.code.replace("specular_disabled;", "specular_disabled, blend_mix, depth_draw_always;") \
			.replace("varying vec2 muv;", "uniform float alpha = 0.5;\nvarying vec2 muv;") \
			.replace("ALBEDO = COLOR.rgb;", "ALBEDO = mix(COLOR.rgb, vec3(1.0), 0.3);\n\tALPHA = alpha;")
	ghost_mat = ShaderMaterial.new()
	ghost_mat.shader = hs
	gmat.set_shader_param("reflexo", _file_tex("res://tex_reflexo.png", Texture.FLAG_FILTER, "matcap", 48))
	ghost_mat.set_shader_param("reflexo", gmat.get_shader_param("reflexo"))
	coin_mat.set_shader_param("reflexo", gmat.get_shader_param("reflexo"))
	_fauna_mat_make(gs.code)
	var sprite_flags := Texture.FLAG_MIPMAPS | Texture.FLAG_FILTER
	glow_mat = _sprite_mat(_make_tex(32, "glow", sprite_flags))
	star_mat = _sprite_mat(_make_tex(128, "star", sprite_flags))
	blob_mat = SpatialMaterial.new()
	blob_mat.flags_unshaded = true
	blob_mat.flags_transparent = true
	blob_mat.albedo_texture = _make_tex(64, "blob", sprite_flags)
	umat = SpatialMaterial.new()
	umat.vertex_color_use_as_albedo = true
	umat.flags_unshaded = true

	sparkle = _particles(12, 0.5, 0.75, Color(1.0, 0.95, 0.4), star_mat)
	sparkle.one_shot = true
	sparkle.explosiveness = 1.0
	sparkle.spread = 180.0
	sparkle.initial_velocity = 7.0
	sparkle.gravity = Vector3(0, -14, 0)
	add_child(sparkle)

	burst = _particles(28, 0.8, 1.3, Color(1.0, 0.9, 0.3), star_mat)
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.spread = 180.0
	burst.initial_velocity = 13.0
	burst.gravity = Vector3(0, -8, 0)
	burst.hue_variation = 1.0
	burst.hue_variation_random = 1.0
	add_child(burst)

	_fx_style()
	_fx_color_make()

	confetti = CPUParticles.new()
	var cm := CubeMesh.new()
	cm.size = Vector3(0.16, 0.16, 0.03)
	cm.material = umat
	confetti.mesh = cm
	confetti.amount = 60
	confetti.lifetime = 3.0
	confetti.emission_shape = CPUParticles.EMISSION_SHAPE_BOX
	confetti.emission_box_extents = Vector3(6, 0.3, 2)
	confetti.direction = Vector3.DOWN
	confetti.spread = 25.0
	confetti.initial_velocity = 2.0
	confetti.gravity = Vector3(0, -3, 0)
	confetti.color = Color(1.0, 0.3, 0.3)
	confetti.hue_variation = 1.0
	confetti.hue_variation_random = 1.0
	confetti.translation = Vector3(0, 4, -7)
	confetti.emitting = false
	cam.add_child(confetti)


# ---- texturas pequenas geradas por codigo (nao dependem de arquivo) ----
func _make_tex(size: int, kind: String, flags: int) -> ImageTexture:
	var img := Image.new()
	img.create(size, size, true, Image.FORMAT_RGBA8)
	img.lock()
	var grid := []
	for k in 256:
		grid.append(randf())
	var h := size * 0.5
	for y in size:
		for x in size:
			var c := Color(1, 1, 1, 1)
			if kind == "detail":      # granulado suave e repetivel para chao e pista
				var fx: float = x * 16.0 / size
				var fy: float = y * 16.0 / size
				var x0 := int(fx) % 16
				var y0 := int(fy) % 16
				var x1 := (x0 + 1) % 16
				var y1 := (y0 + 1) % 16
				var tx: float = fx - int(fx)
				var ty: float = fy - int(fy)
				var a: float = lerp(grid[y0 * 16 + x0], grid[y0 * 16 + x1], tx)
				var b: float = lerp(grid[y1 * 16 + x0], grid[y1 * 16 + x1], tx)
				var v: float = lerp(a, b, ty) * 0.75 + randf() * 0.25
				c = Color(v, v, v, 1)
			else:
				var dx: float = (x + 0.5 - h) / h
				var dy: float = (y + 0.5 - h) / h
				var d := sqrt(dx * dx + dy * dy)
				if kind == "matcap":  # reflexo da pintura: ceu, horizonte, chao e brilho do sol
					var nz := sqrt(max(0.0, 1.0 - d * d))
					var rv := Vector3(2.0 * nz * dx, -2.0 * nz * dy, 2.0 * nz * nz - 1.0)
					var env := Color(0.42, 0.36, 0.3).linear_interpolate(Color(0.06, 0.05, 0.05), clamp(-rv.y * 3.0, 0.0, 1.0))
					if rv.y > 0.0:
						env = Color(0.95, 0.97, 1.0).linear_interpolate(Color(0.2, 0.42, 0.9), pow(rv.y, 0.55))
					var sd: float = max(0.0, rv.dot(Vector3(0.35, 0.62, 0.7).normalized()))
					var hl: float = pow(sd, 70.0) * 2.2 + pow(sd, 7.0) * 0.22
					var fr: float = (0.2 + 0.8 * pow(1.0 - nz, 1.6)) * 0.62
					c = Color(min(1.0, (env.r + hl) * fr), min(1.0, (env.g + hl * 0.97) * fr), min(1.0, (env.b + hl * 0.85) * fr), 1.0)
				elif kind == "sun":     # sol de desenho: disco nitido, brilho em volta e raios
					var ang2 := atan2(dy, dx)
					var core: float = clamp((0.4 - d) * size * 0.5, 0.0, 1.0)
					var ray: float = 0.5 + 0.5 * cos(ang2 * 12.0)
					var halo: float = clamp(1.0 - (d - 0.36) / (0.42 + 0.2 * ray), 0.0, 1.0)
					halo = halo * halo * (0.45 + 0.25 * ray)
					var warm := Color(1.0, 0.9, 0.45).linear_interpolate(Color(1.0, 0.99, 0.86), clamp(1.0 - d / 0.4, 0.0, 1.0))
					c = Color(1.0, 0.93, 0.6).linear_interpolate(warm, core)
					c.a = max(core, halo * clamp((1.0 - d) * 6.0, 0.0, 1.0))
				elif kind == "blob":    # sombra redonda e macia
					c = Color(0, 0, 0, clamp(1.0 - d, 0.0, 1.0) * 0.55)
				elif kind == "halo":  # brilho de estrela: miolo macio, raios em cruz e raios menores na diagonal
					var gl: float = clamp(1.0 - d, 0.0, 1.0)
					var ry: float = max(exp(-abs(dx) * 22.0) * exp(-abs(dy) * 1.7), exp(-abs(dy) * 22.0) * exp(-abs(dx) * 1.7))
					var ry2: float = max(exp(-abs(dx - dy) * 15.0), exp(-abs(dx + dy) * 15.0)) * exp(-d * 2.8) * 0.6
					c = Color(1, 1, 1, clamp(gl * gl * 0.5 + (ry + ry2) * gl, 0.0, 1.0))
				elif kind == "glow":  # bolinha de luz
					var g: float = clamp(1.0 - d, 0.0, 1.0)
					c = Color(1, 1, 1, g * g)
				elif kind == "coin":  # moedinha dourada com aro, relevo e brilho
					var shade: float = 0.82 + 0.3 * (-dx - dy) * 0.5
					c = Color(1.0, 0.8, 0.2) * shade
					if d > 0.74:
						c = Color(0.9, 0.62, 0.1) * (0.9 + 0.2 * (-dx - dy) * 0.5)
					elif abs(d - 0.46) < 0.06:
						c = Color(1.0, 0.92, 0.55)
					if abs(dx + dy + 0.3) < 0.13 and d < 0.74:
						c = c.linear_interpolate(Color.white, 0.55)
					c.a = clamp((0.94 - d) * size * 0.4, 0.0, 1.0)
				elif kind == "gem":   # cristal facetado (losango): faces claras e escuras
					var e: float = abs(dx) / 0.62 + abs(dy) / 0.95
					var f: float = 1.0 if dy < 0.0 else 0.62
					if dx > 0.0:
						f *= 0.82
					if e < 0.42:
						f = 1.15
					c = Color(f, f, f, clamp((1.0 - e) * size * 0.25, 0.0, 1.0))
				elif kind == "ring":  # anel de energia
					var a1: float = exp(-pow((d - 0.78) / 0.07, 2)) + 0.35 * exp(-pow((d - 0.75) / 0.2, 2))
					c = Color(1, 1, 1, clamp(a1, 0.0, 1.0))
				elif kind == "glint": # brilhinho de 4 pontas: raios bem finos, raiozinhos na diagonal e miolo quente
					var rx: float = exp(-abs(dx) * 46.0) * exp(-abs(dy) * 2.6)
					var ry3: float = exp(-abs(dy) * 46.0) * exp(-abs(dx) * 2.6)
					var rd: float = max(exp(-abs(dx - dy) * 34.0), exp(-abs(dx + dy) * 34.0)) * exp(-d * 5.5) * 0.55
					var core2: float = exp(-d * d * 70.0)
					c = Color(1, 1, 1, clamp(max(max(rx, ry3), rd) * 1.25 + core2 + exp(-d * d * 9.0) * 0.18, 0.0, 1.0))
				elif kind == "spark": # faisca eletrica (cruz fininha com miolo brilhante)
					var a2: float = max(exp(-abs(dx) * 14.0) * exp(-abs(dy) * 2.4), exp(-abs(dy) * 14.0) * exp(-abs(dx) * 2.4))
					a2 = max(a2, exp(-d * d * 18.0))
					c = Color(1, 1, 1, clamp(a2 * 1.2, 0.0, 1.0))
				elif kind == "bubble":   # bolha: contorno, miolo quase transparente e um brilho
					var a3: float = 0.9 * exp(-pow((d - 0.8) / 0.08, 2)) + (0.16 if d < 0.8 else 0.0)
					var hl2: float = clamp((0.2 - Vector2(dx + 0.36, dy + 0.36).length()) * size * 0.25, 0.0, 1.0)
					c = Color(1, 1, 1, clamp(max(a3, hl2), 0.0, 1.0))
				elif kind == "drop":     # gotinha d'agua (ponta para cima) com brilho
					var cd: float = Vector2(dx, dy - 0.28).length()
					var inside: float = clamp((0.56 - cd) * size * 0.3, 0.0, 1.0)
					if dy < 0.28 and dy > -0.9:
						var wdt: float = 0.56 * (dy + 0.9) / 1.18
						inside = max(inside, clamp((wdt - abs(dx)) * size * 0.3, 0.0, 1.0))
					var shine: float = clamp((0.14 - Vector2(dx + 0.2, dy - 0.15).length()) * size * 0.3, 0.0, 1.0)
					c = Color(0.85, 0.95, 1.0).linear_interpolate(Color.white, shine)
					c.a = inside * (0.85 + 0.15 * shine)
				else:                 # estrela de 5 pontas
					var ang := atan2(dx, -dy)
					var seg: float = abs(fmod(abs(ang), TAU / 5.0) - PI / 5.0) / (PI / 5.0)
					var rad: float = lerp(0.95, 0.42, 1.0 - seg)
					c = Color(1, 1, 1, clamp((rad - d) * size * 0.35, 0.0, 1.0))
			img.set_pixel(x, y, c)
	img.unlock()
	img.generate_mipmaps()
	var tex := ImageTexture.new()
	tex.create_from_image(img, flags)
	return tex


# painel do ceu (nuvens / estrelas): se o arquivo nao existir, fica transparente
func _pano_tex(path: String) -> Texture:
	var img: Image = null
	if ResourceLoader.exists(path):
		var src = load(path)
		if src is Texture:
			img = src.get_data()
	if img == null or img.is_compressed():
		img = Image.new()
		img.create(4, 4, false, Image.FORMAT_RGBA8)
		img.fill(Color(1, 1, 1, 0))
	var tex := ImageTexture.new()
	tex.create_from_image(img, Texture.FLAG_FILTER | Texture.FLAG_REPEAT)
	return tex


# cor que brilha sozinha no cenario (neon, janelas acesas, lava...)
func _neon(col: Color) -> Color:
	return Color(col.r, col.g, col.b, 0.0)


# copa / macico arredondado barato (para encher o fundo)
func _blob(r: float, pos: Vector3, col: Color, sy := 0.8) -> void:
	_ell(Vector3(r, r * sy, r), pos, col, 7, 4)


# textura de um arquivo PNG da pasta do projeto; se nao existir, gera uma mais simples por codigo
func _file_tex(path: String, flags: int, kind: String, size: int) -> Texture:
	if ResourceLoader.exists(path):
		var src = load(path)
		if src is Texture:
			var img: Image = src.get_data()
			if img and not img.is_compressed():
				if flags & Texture.FLAG_MIPMAPS:
					img.generate_mipmaps()
				var tex := ImageTexture.new()
				tex.create_from_image(img, flags)
				return tex
	return _make_tex(size, kind, flags)


# estilo dos efeitos de cada jogo: aviao = estrelas; corrida = moedinhas e labaredas;
# moto neon = cristais, faiscas e anel de energia; lancha = bolhas e gotas d'agua
func _fx_style() -> void:
	var fl := Texture.FLAG_MIPMAPS | Texture.FLAG_FILTER
	burst2 = null
	# coleta: brilhinhos pequenos e nitidos que piscam em volta do veiculo (nao tapam a pista)
	glint_mat = _sprite_mat(_make_tex(128, "glint", fl))
	glint_mat.params_billboard_mode = SpatialMaterial.BILLBOARD_PARTICLES
	glint_mat.params_blend_mode = SpatialMaterial.BLEND_MODE_ADD
	_fx_set(sparkle, glint_mat, 24, 0.55, 0.4, Color.white, 5.5, Vector3(0, -4, 0))
	sparkle.damping = 5.0
	sparkle.initial_velocity_random = 0.6
	sparkle.scale_amount_random = 0.65
	sparkle.angle_random = 1.0
	sparkle.angular_velocity = 140.0
	sparkle.angular_velocity_random = 1.0
	sparkle.emission_shape = CPUParticles.EMISSION_SHAPE_SPHERE
	sparkle.emission_sphere_radius = 0.5
	sparkle.scale_amount_curve = _fx_twinkle()
	sparkle.color_ramp = _fx_ramp([Color(1.0, 1.0, 0.85, 1.0), Color(0.75, 1.0, 1.0, 1.0), Color(1.0, 1.0, 0.8, 1.0), Color(1.0, 1.0, 0.9, 1.0)][COIN_KIND],
			[Color(1.0, 0.7, 0.1, 0.0), Color(1.0, 0.2, 0.9, 0.0), Color(1.0, 0.55, 0.1, 0.0), Color(0.2, 0.85, 1.0, 0.0)][COIN_KIND])
	# saltos, piruetas e flips: estrelinhas coloridas (menores e mais nitidas que as de antes)
	var bs := _sprite_mat((star_mat as SpatialMaterial).albedo_texture)
	bs.params_billboard_mode = SpatialMaterial.BILLBOARD_PARTICLES
	_fx_set(burst, bs, 30, 0.9, 0.62, Color.white, 11.0, Vector3(0, -9, 0))
	burst.hue_variation = 0.0
	burst.color_initial_ramp = _fx_rainbow()
	burst.damping = 3.0
	burst.initial_velocity_random = 0.45
	burst.scale_amount_random = 0.55
	burst.angle_random = 1.0
	burst.angular_velocity = 260.0
	burst.angular_velocity_random = 1.0
	match COIN_KIND:
		0:      # corrida: chuva de brilhinhos dourados junto com as estrelas
			burst2 = _particles(18, 0.7, 0.4, Color(1.0, 0.85, 0.35), glint_mat)
			burst2.color_ramp = _fx_ramp(Color(1.0, 1.0, 0.85, 1.0), Color(1.0, 0.6, 0.1, 0.0))
			burst2.scale_amount_curve = _fx_twinkle()
			burst2.scale_amount_random = 0.6
			burst2.angle_random = 1.0
			_fx_shot(burst2, 8.0, Vector3(0, -10, 0))
			burst2.initial_velocity_random = 0.5
			burst2.damping = 3.0
		1:
			sparkle.hue_variation = 0.25      # neon: ciano puxando para o rosa
			sparkle.hue_variation_random = 1.0
			burst2 = _particles(3, 0.55, 1.0, Color(1.0, 0.3, 0.95), _sprite_mat(_make_tex(128, "ring", fl)))
			burst2.color_ramp = _fx_ramp(Color(1, 1, 1, 1), Color(1, 1, 1, 0))
			burst2.scale_amount = 7.0
			burst2.scale_amount_curve = _fx_curve(0.12, 1.0)
			_fx_shot(burst2, 0.0, Vector3())
			burst2.explosiveness = 0.55
		2:      # aviao: estrelinhas douradas nitidas girando (a estrela e o simbolo do Sky Kids)
			var sm2 := _sprite_mat((star_mat as SpatialMaterial).albedo_texture)
			sm2.params_billboard_mode = SpatialMaterial.BILLBOARD_PARTICLES
			sm2.params_blend_mode = SpatialMaterial.BLEND_MODE_ADD
			_fx_set(sparkle, sm2, 20, 0.65, 0.42, Color(1.0, 0.85, 0.3), 7.0, Vector3(0, -3, 0))
			sparkle.hue_variation = 0.08
			sparkle.hue_variation_random = 1.0
			sparkle.angular_velocity = 300.0
			sparkle.angular_velocity_random = 0.6
		3:
			var bb := _sprite_mat(_make_tex(64, "bubble", fl))
			burst2 = _particles(16, 1.2, 0.5, Color(0.85, 0.97, 1.0), bb)
			burst2.scale_amount_random = 0.6
			burst2.scale_amount_curve = _fx_curve(0.5, 1.0)
			burst2.color_ramp = _fx_ramp(Color(1, 1, 1, 1), Color(1, 1, 1, 0))
			_fx_shot(burst2, 4.0, Vector3(0, 4.5, 0))
	if burst2:
		add_child(burst2)


# efeitos arco-iris de todos os jogos (moeda e portal). Particulas prontas desde o comeco: so reiniciam.
func _fx_color_make() -> void:
	var fl := Texture.FLAG_MIPMAPS | Texture.FLAG_FILTER
	var htex := _make_tex(64, "halo", fl)
	var hm := _sprite_mat(htex)
	hm.params_billboard_keep_scale = true      # mistura (nao soma): aparece ate no ceu claro
	hm.albedo_color = [Color(1.0, 0.78, 0.25, 0.62), Color(0.3, 1.0, 1.0, 0.6), Color(1.0, 0.8, 0.22, 0.85), Color(1.0, 0.78, 0.3, 0.62)][COIN_KIND]
	halo_mesh = QuadMesh.new()
	halo_mesh.size = Vector2.ONE * [2.2, 2.3, 3.4, 2.2][COIN_KIND]
	halo_mesh.material = hm
	# os efeitos da coleta ficam num no que segue o veiculo: nao ficam para tras na velocidade
	fx_follow = Spatial.new()
	add_child(fx_follow)
	var gm2 := _sprite_mat(glint_mat.albedo_texture)
	gm2.params_blend_mode = SpatialMaterial.BLEND_MODE_ADD
	gm2.params_billboard_mode = SpatialMaterial.BILLBOARD_PARTICLES
	coin_glint = _particles(1, 0.3, 1.0, [Color(1.0, 0.95, 0.7), Color(0.6, 1.0, 1.0), Color(1.0, 0.97, 0.75), Color(1.0, 0.95, 0.75)][COIN_KIND], gm2)
	_fx_shot(coin_glint, 0.0, Vector3())
	coin_glint.scale_amount = [1.5, 1.5, 1.8, 1.5][COIN_KIND]      # um brilho rapido no lugar da moeda
	coin_glint.scale_amount_curve = _fx_curve(0.3, 1.0)
	coin_glint.color_ramp = _fx_ramp(Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	coin_glint.angle = 15.0
	coin_glint.angle_random = 1.0
	coin_glint.angular_velocity = 200.0
	fx_follow.add_child(coin_glint)
	glitter = _particles(16, 0.6, 0.26, Color.white, glint_mat)      # pontinhos coloridos miudos
	_fx_shot(glitter, 4.5, Vector3(0, -5, 0))
	glitter.color_initial_ramp = _fx_rainbow()
	glitter.initial_velocity_random = 0.6
	glitter.scale_amount_random = 0.5
	glitter.damping = 3.0
	glitter.angle_random = 1.0
	glitter.scale_amount_curve = _fx_twinkle()
	glitter.emission_shape = CPUParticles.EMISSION_SHAPE_SPHERE
	glitter.emission_sphere_radius = 0.6
	fx_follow.add_child(glitter)
	var rm := _sprite_mat(_make_tex(64, "ring", fl))
	coin_ring = _particles(1, 0.4, 1.0, Color(1, 1, 1), rm)
	_fx_shot(coin_ring, 0.0, Vector3())
	coin_ring.scale_amount = 2.6
	coin_ring.scale_amount_curve = _fx_curve(0.2, 1.0)
	coin_ring.color_ramp = _fx_ramp(Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	fx_follow.add_child(coin_ring)
	remove_child(sparkle)
	fx_follow.add_child(sparkle)
	portal_stars = _particles(36, 1.0, 1.0, Color(1, 1, 1), star_mat)
	_fx_shot(portal_stars, 15.0, Vector3(0, -6, 0))
	portal_stars.hue_variation = 1.0
	portal_stars.hue_variation_random = 1.0
	portal_stars.initial_velocity_random = 0.45
	portal_stars.scale_amount_random = 0.6
	portal_stars.damping = 4.0
	portal_stars.angular_velocity = 260.0
	portal_stars.angular_velocity_random = 1.0
	add_child(portal_stars)
	portal_rings = _particles(4, 0.65, 1.0, Color(1, 1, 1), rm)
	_fx_shot(portal_rings, 0.0, Vector3())
	portal_rings.explosiveness = 0.55
	portal_rings.scale_amount = 11.0
	portal_rings.scale_amount_curve = _fx_curve(0.15, 1.0)
	portal_rings.hue_variation = 1.0
	portal_rings.hue_variation_random = 1.0
	portal_rings.color_ramp = _fx_ramp(Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	add_child(portal_rings)
	var bm := _sprite_mat(_make_tex(64, "spark", fl))
	bm.params_billboard_mode = SpatialMaterial.BILLBOARD_PARTICLES
	bm.params_blend_mode = SpatialMaterial.BLEND_MODE_ADD
	bump_fx = _particles(26, 0.45, 0.34, Color(1.0, 0.82, 0.4), bm)
	_fx_shot(bump_fx, 9.0, Vector3(0, -16, 0))
	bump_fx.initial_velocity_random = 0.6
	bump_fx.scale_amount_random = 0.6
	bump_fx.angle_random = 1.0
	bump_fx.color_ramp = _fx_ramp(Color(1.0, 0.95, 0.75, 1.0), Color(1.0, 0.35, 0.05, 0.0))
	add_child(bump_fx)


# moeda pega: clarao girando, estrelinhas arco-iris e um anel que muda de cor a cada moeda.
# Tudo no fx_follow (posicao relativa ao veiculo): a festa acompanha quem pegou.
func _coin_fx(p: Vector3) -> void:
	fx_follow.translation = player.translation if player else Vector3()
	var lp: Vector3 = p - fx_follow.translation
	sparkle.translation = lp
	sparkle.restart()
	coin_glint.translation = lp
	coin_glint.restart()
	glitter.translation = lp
	glitter.restart()
	_coin_fly(p)


# moedinhas 2D que voam do lugar da coleta ate o placar (um pequeno lote reaproveitado)
func _coin_fly_make() -> void:
	for k in 6:
		var c := CoinIcon.new()
		c.kind = COIN_KIND
		c.rect_size = Vector2(48, 48)
		c.rect_pivot_offset = Vector2(24, 24)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.visible = false
		hud.add_child(c)
		coin_fly.append(c)


func _coin_fly(p: Vector3) -> void:
	if coin_fly.empty() or not hud.visible or cam == null or cam.is_position_behind(p):
		return
	var c: Control = coin_fly[coin_fly_k]
	coin_fly_k = (coin_fly_k + 1) % coin_fly.size()
	if c.has_meta("tw"):
		var old = c.get_meta("tw")
		if old and old.is_valid():
			old.kill()
			coin_air = int(max(0, coin_air - 1))
	var a: Vector2 = cam.unproject_position(p) - Vector2(24, 24)
	var b: Vector2 = hud_ci.rect_position
	var mid: Vector2 = a.linear_interpolate(b, 0.3) + Vector2(0, -90)
	c.rect_position = a
	c.rect_scale = Vector2.ONE * 0.85
	c.rect_rotation = 0.0
	c.modulate = Color(1.6, 1.6, 1.6, 1.0)
	c.visible = true
	coin_air += 1
	var tw := c.create_tween()
	c.set_meta("tw", tw)
	tw.tween_property(c, "rect_position", mid, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(c, "rect_scale", Vector2.ONE * 0.8, 0.16)
	tw.tween_property(c, "rect_position", b, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(c, "rect_scale", Vector2.ONE * 0.62, 0.34)
	tw.parallel().tween_property(c, "rect_rotation", 360.0, 0.5)
	tw.parallel().tween_property(c, "modulate", Color(1, 1, 1, 1), 0.34)
	tw.tween_callback(self, "_coin_land", [c])


func _coin_land(c: Control) -> void:
	c.visible = false
	c.remove_meta("tw")
	coin_air = int(max(0, coin_air - 1))
	hud_ci.rect_pivot_offset = hud_ci.rect_size * 0.5
	hud_ci.rect_scale = Vector2.ONE * 1.45      # o icone do placar "engole" a moeda


func _coin_fly_clear() -> void:
	coin_air = 0
	coin_streak = 0
	for c in coin_fly:
		if c.has_meta("tw"):
			var old = c.get_meta("tw")
			if old and old.is_valid():
				old.kill()
			c.remove_meta("tw")
		c.visible = false


# sequencia: a cada 5 pegas seguidas (sem deixar nenhuma passar) ganha +2 e uma festinha
func _coin_streak_up() -> void:
	coin_streak += 1
	if coin_streak % 5 == 0:
		run_coins += 2
		_say("SEQUÊNCIA DE %d! +2" % coin_streak)
		_play_snd("good", 1.0 + min(coin_streak / 5.0, 6.0) * 0.06)
		if player:
			_burst_at(player.translation + Vector3(0, 1.2, 0))


# portal / arco / turbo: chuva de estrelas coloridas, aneis de choque e clarao na tela
func _portal_fx(p: Vector3, leve := false) -> void:
	portal_stars.translation = p
	portal_stars.restart()
	if leve:      # portal: so as estrelinhas (sem clarao na tela inteira nem aneis gigantes)
		return
	portal_rings.translation = p
	portal_rings.restart()
	var hc := Color.from_hsv(fmod(t_all * 0.37, 1.0), 0.55, 1.0)
	_screen_flash(Color(hc.r, hc.g, hc.b, 0.22), 0.4)


# clarao rapido na tela inteira (portal, relampago...): some sozinho e fica escondido depois
func _screen_flash(c: Color, dur: float) -> void:
	fx_flash.color = c
	fx_flash.visible = true
	if fx_flash_tw and fx_flash_tw.is_valid():
		fx_flash_tw.kill()
	fx_flash_tw = create_tween()
	fx_flash_tw.tween_property(fx_flash, "color:a", 0.0, dur)
	fx_flash_tw.tween_callback(fx_flash, "hide")      # escondido nao custa nada na Mali


# o logotipo da Lazer & Sport fica sempre no canto durante a partida (solto, sem cartao)
func _hud_logo_tick() -> void:
	if hud_logo == null:
		return
	var on := state == PLAY and not demo_on and hud.visible
	hud_logo.visible = on
	if on:
		hud_logo.modulate.a = 0.92
		hud_logo.rect_position = Vector2(14, hud.rect_size.y - hud_logo.rect_size.y - 10)


func _fx_set(q: CPUParticles, mat: Material, n: int, life: float, size: float, col: Color, vel: float, grav: Vector3) -> void:
	(q.mesh as QuadMesh).material = mat
	(q.mesh as QuadMesh).size = Vector2(size, size)
	q.amount = n
	q.lifetime = life
	q.color = col
	q.initial_velocity = vel
	q.gravity = grav


func _fx_shot(q: CPUParticles, vel: float, grav: Vector3) -> void:
	q.one_shot = true
	q.explosiveness = 1.0
	q.spread = 180.0
	q.initial_velocity = vel
	q.gravity = grav


func _fx_ramp(a: Color, b: Color) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, a)
	g.set_color(1, b)
	return g


# cores de nascimento das particulas: arco-iris de verdade (vermelho, laranja, amarelo, verde, azul, rosa)
func _fx_rainbow() -> Gradient:
	var g := Gradient.new()
	var cs := [Color(1.0, 0.3, 0.35), Color(1.0, 0.62, 0.15), Color(1.0, 0.92, 0.2), Color(0.35, 1.0, 0.4), Color(0.3, 0.75, 1.0), Color(1.0, 0.4, 0.9)]
	g.set_color(0, cs[0])
	g.set_offset(1, 1.0)
	g.set_color(1, cs[5])
	for k in range(1, 5):
		g.add_point(k / 5.0, cs[k])
	return g


# pisca: nasce pequeno, abre rapido e vai sumindo
func _fx_twinkle() -> Curve:
	var cv := Curve.new()
	cv.add_point(Vector2(0, 0.25))
	cv.add_point(Vector2(0.18, 1.0))
	cv.add_point(Vector2(1, 0))
	return cv


func _fx_curve(a: float, b: float) -> Curve:
	var cv := Curve.new()
	cv.add_point(Vector2(0, a))
	cv.add_point(Vector2(1, b))
	return cv


func _sprite_mat(tex: Texture) -> SpatialMaterial:
	var m := SpatialMaterial.new()
	m.flags_unshaded = true
	m.flags_transparent = true
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tex
	m.params_billboard_mode = SpatialMaterial.BILLBOARD_ENABLED
	return m


func _opt_tex(path: String) -> Texture:
	if ResourceLoader.exists(path):
		return load(path) as Texture
	return null


func _particles(amount: int, life: float, size: float, col: Color, mat: Material = null) -> CPUParticles:
	var p := CPUParticles.new()
	var m := QuadMesh.new()
	m.size = Vector2(size, size)
	m.material = mat if mat else glow_mat
	p.mesh = m
	p.amount = amount
	p.lifetime = life
	p.color = col
	var cv := Curve.new()
	cv.add_point(Vector2(0, 1))
	cv.add_point(Vector2(1, 0))
	p.scale_amount_curve = cv
	p.emitting = false
	return p


# ------------------------------------ construtor de malhas (low-poly)
# Tudo e desenhado no mesmo SurfaceTool e vira UM mesh so (1 draw call).
func _begin() -> void:
	_sway = 0.0
	_wat = 0.0
	_anim_m = 0.0
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_xf = Transform()
	_hq = 0
	_lod = 0
	_hq_min = 0.08


# fecha a malha juntando vertices repetidos (menos trabalho para a GPU)
# bicho parado que ginga sozinho na GPU (custo zero na CPU). modo 2 = devagar,
# 4 = gingado rapido (pinguim, ovelha), 6 = nadadeira/braco batendo de vez em quando.
# w = quanto inclina por metro de altura. Cada chamada sorteia uma fase nova.
func _anim(mode: int, w: float) -> void:
	_anim_m = 0.0 if mode == 0 else mode + randf() * 0.9
	_anim_w = w


func _anim_mode(mode: int) -> void:      # muda o jeito de mexer mantendo a fase (mesmo bicho)
	_anim_m = mode + fposmod(_anim_m, 1.0)


func _done() -> Mesh:
	_st.index()
	return _st.commit()


func _commit(parent: Node, mat: Material) -> MeshInstance:
	var mi := MeshInstance.new()
	mi.mesh = _done()
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color) -> void:
	_tri_s(a, b, c, n, n, n, col, col, col)


# triangulo com normal e cor por vertice (sombreamento suave e degrade)
func _tri_s(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	if (b - a).cross(c - a).dot(na + nb + nc) > 0.0:
		var t := b
		b = c
		c = t
		var tn := nb
		nb = nc
		nc = tn
		var tc := cb
		cb = cc
		cc = tc
	var uv := Vector2(_anim_w, _anim_m) if _anim_m > 0.0 else Vector2(_sway, _wat)
	_st.add_color(ca)
	_st.add_normal(na)
	_st.add_uv(uv)
	_st.add_vertex(a)
	_st.add_color(cb)
	_st.add_normal(nb)
	_st.add_uv(uv)
	_st.add_vertex(b)
	_st.add_color(cc)
	_st.add_normal(nc)
	_st.add_uv(uv)
	_st.add_vertex(c)


func _local(pos: Vector3, rot: Vector3) -> Transform:
	return _xf * Transform(Basis(rot * DEG), pos)


func _box(s: Vector3, pos: Vector3, col: Color, rot := Vector3()) -> void:
	var t := _local(pos, rot)
	var h := s * 0.5
	var lo := col.darkened(0.2) if s.y > 0.5 else col   # base mais escura = volume
	var mn: float = min(s.x, min(s.y, s.z))
	if _hq > 0 and _lod <= 0 and mn >= _hq_min:      # pecas principais: cantos arredondados
		_rbox(t, h, col, lo, min(0.05, mn * 0.3))
		return
	for ax in 3:
		for sg in [-1.0, 1.0]:
			var n := Vector3()
			n[ax] = sg
			var u := Vector3()
			u[(ax + 1) % 3] = 1.0
			var v := Vector3()
			v[(ax + 2) % 3] = 1.0
			var q := [(n - u - v) * h, (n + u - v) * h, (n + u + v) * h, (n - u + v) * h]
			var cs := []
			for k in 4:
				var lp: Vector3 = q[k]
				cs.append(col if lp.y > 0.0 else lo)
				q[k] = t.xform(lp)
			var wn: Vector3 = t.basis.xform(n)
			_tri_s(q[0], q[1], q[2], wn, wn, wn, cs[0], cs[1], cs[2])
			_tri_s(q[0], q[2], q[3], wn, wn, wn, cs[0], cs[2], cs[3])


# caixa de cantos arredondados (so nas pecas principais)
func _rbox(t: Transform, h: Vector3, col: Color, lo: Color, b: float) -> void:
	var E := [Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)]
	for ax in 3:
		var a1: int = (ax + 1) % 3
		var a2: int = (ax + 2) % 3
		for sg in [-1.0, 1.0]:
			var n: Vector3 = E[ax] * sg
			var wn: Vector3 = t.basis.xform(n)
			var q := []
			var cs := []
			for k in [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]:
				var lp: Vector3 = n * h[ax] + E[a1] * (k[0] * (h[a1] - b)) + E[a2] * (k[1] * (h[a2] - b))
				cs.append(col if lp.y > 0.0 else lo)
				q.append(t.xform(lp))
			_tri_s(q[0], q[1], q[2], wn, wn, wn, cs[0], cs[1], cs[2])
			_tri_s(q[0], q[2], q[3], wn, wn, wn, cs[0], cs[2], cs[3])
		for s1 in [-1.0, 1.0]:      # arestas paralelas ao eixo ax
			for s2 in [-1.0, 1.0]:
				var n1: Vector3 = E[a1] * s1
				var n2: Vector3 = E[a2] * s2
				var p1: Vector3 = n1 * h[a1] + n2 * (h[a2] - b)
				var p2: Vector3 = n1 * (h[a1] - b) + n2 * h[a2]
				var e: Vector3 = E[ax] * (h[ax] - b)
				var w1: Vector3 = t.basis.xform(n1)
				var w2: Vector3 = t.basis.xform(n2)
				var c1: Color = col if p1.y > 0.0 else lo
				var c2: Color = col if p2.y > 0.0 else lo
				var ca: Color = c1 if ax != 1 else lo
				var cb: Color = c2 if ax != 1 else lo
				var cc: Color = c1 if ax != 1 else col
				var cd: Color = c2 if ax != 1 else col
				_tri_s(t.xform(p1 - e), t.xform(p1 + e), t.xform(p2 + e), w1, w1, w2, ca, cc, cd)
				_tri_s(t.xform(p1 - e), t.xform(p2 + e), t.xform(p2 - e), w1, w2, w2, ca, cd, cb)
	for sx in [-1.0, 1.0]:          # cantos
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var cc2: Color = col if sy > 0.0 else lo
				_tri_s(t.xform(Vector3(sx * h.x, sy * (h.y - b), sz * (h.z - b))), t.xform(Vector3(sx * (h.x - b), sy * h.y, sz * (h.z - b))),
						t.xform(Vector3(sx * (h.x - b), sy * (h.y - b), sz * h.z)),
						t.basis.xform(Vector3(sx, 0, 0)), t.basis.xform(Vector3(0, sy, 0)), t.basis.xform(Vector3(0, 0, sz)), cc2, cc2, cc2)


func _cyl(rt: float, rb: float, h: float, pos: Vector3, col: Color, rot := Vector3(), seg := 6) -> void:
	if _hq == 2 and seg >= 6:
		seg = int(min(seg * 2, 28))
	elif _hq == 1 and seg >= 8 and _lod <= 0:
		seg = int(min(seg + seg / 2, 20))
	elif _lod == 1:
		seg = int(min(seg, 8))
	elif _lod == 2:
		seg = int(min(seg, 5))
	var t := _local(pos, rot)
	var top: Vector3 = t.xform(Vector3(0, h * 0.5, 0))
	var bot: Vector3 = t.xform(Vector3(0, -h * 0.5, 0))
	var up: Vector3 = t.basis.xform(Vector3.UP)
	var lo := col.darkened(0.22) if h > 0.5 else col
	var smooth := seg >= 6
	var slope := (rb - rt) / h
	for i in seg:
		var a0: float = i * TAU / seg
		var a1: float = (i + 1) * TAU / seg
		var am := (a0 + a1) * 0.5
		var n0: Vector3 = t.basis.xform(Vector3(cos(a0 if smooth else am), slope, sin(a0 if smooth else am)).normalized())
		var n1: Vector3 = t.basis.xform(Vector3(cos(a1 if smooth else am), slope, sin(a1 if smooth else am)).normalized())
		var b0: Vector3 = t.xform(Vector3(cos(a0) * rb, -h * 0.5, sin(a0) * rb))
		var b1: Vector3 = t.xform(Vector3(cos(a1) * rb, -h * 0.5, sin(a1) * rb))
		var t0: Vector3 = t.xform(Vector3(cos(a0) * rt, h * 0.5, sin(a0) * rt))
		var t1: Vector3 = t.xform(Vector3(cos(a1) * rt, h * 0.5, sin(a1) * rt))
		if rb > 0.0:
			_tri_s(b0, b1, t0, n0, n1, n0, lo, lo, col)
			_tri(bot, b0, b1, -up, lo)
		if rt > 0.0:
			_tri_s(b1, t1, t0, n1, n1, n0, lo, col, col)
			_tri(top, t0, t1, up, col)


func _ball(r: float, pos: Vector3, col: Color, seg := 8, rings := 5) -> void:
	if _hq == 2:
		seg = int(min(seg * 2, 24))
		rings = int(min(rings * 2, 14))
	elif _lod == 2:
		seg = int(min(seg, 6))
		rings = int(min(rings, 3))
	elif _lod == 1:
		seg = int(min(seg, 8))
		rings = int(min(rings, 4))
	elif _hq == 1 and _lod == 0:
		seg += 2
		rings += 1
	elif _hq == 1:
		seg += 4
		rings += 2
	var t := _local(pos, Vector3())
	var lo := col.darkened(0.28)
	for j in rings:
		var v0: float = -PI * 0.5 + j * PI / rings
		var v1: float = -PI * 0.5 + (j + 1) * PI / rings
		var c0 := lo.linear_interpolate(col, clamp(sin(v0) * 0.8 + 0.6, 0.0, 1.0))
		var c1 := lo.linear_interpolate(col, clamp(sin(v1) * 0.8 + 0.6, 0.0, 1.0))
		for i in seg:
			var a0: float = i * TAU / seg
			var a1: float = (i + 1) * TAU / seg
			var d00 := Vector3(cos(a0) * cos(v0), sin(v0), sin(a0) * cos(v0))
			var d10 := Vector3(cos(a1) * cos(v0), sin(v0), sin(a1) * cos(v0))
			var d01 := Vector3(cos(a0) * cos(v1), sin(v1), sin(a0) * cos(v1))
			var d11 := Vector3(cos(a1) * cos(v1), sin(v1), sin(a1) * cos(v1))
			var p00: Vector3 = t.xform(d00 * r)
			var p10: Vector3 = t.xform(d10 * r)
			var p01: Vector3 = t.xform(d01 * r)
			var p11: Vector3 = t.xform(d11 * r)
			var n00: Vector3 = t.basis.xform(d00)
			var n10: Vector3 = t.basis.xform(d10)
			var n01: Vector3 = t.basis.xform(d01)
			var n11: Vector3 = t.basis.xform(d11)
			if j > 0:
				_tri_s(p00, p10, p11, n00, n10, n11, c0, c0, c1)
			if j < rings - 1:
				_tri_s(p00, p11, p01, n00, n11, n01, c0, c1, c1)


# bola achatada/esticada (capotas, narizes, corpos arredondados)
func _ell(rad: Vector3, pos: Vector3, col: Color, seg := 10, rings := 6, rot := Vector3()) -> void:
	var keep := _xf
	_xf = _local(pos, rot) * Transform(Basis().scaled(rad), Vector3())
	_ball(1.0, Vector3(), col, seg, rings)
	_xf = keep


# sombra "assada" no chao: um disco mais escuro, sem transparencia (custo zero)
func _shadow(r: float, off := Vector3()) -> void:
	var c: Vector3 = _xf.xform(off)
	c = Vector3(c.x + r * 0.3, 0.05, c.z + r * 0.2)
	if _lod >= 2:      # bem longe: disquinho simples
		for i in 6:
			var b0: float = i * TAU / 6.0
			var b1: float = (i + 1) * TAU / 6.0
			_tri(c, c + Vector3(cos(b0), 0, sin(b0) * 0.8) * r * 0.8, c + Vector3(cos(b1), 0, sin(b1) * 0.8) * r * 0.8, Vector3.UP, shadow_col)
		return
	var ri: float = r * 0.5
	for i in 10:      # miolo escuro + anel que clareia ate a cor do chao (borda macia, sem transparencia)
		var a0: float = i * TAU / 10.0
		var a1: float = (i + 1) * TAU / 10.0
		var d0 := Vector3(cos(a0), 0, sin(a0) * 0.8)
		var d1 := Vector3(cos(a1), 0, sin(a1) * 0.8)
		_tri(c, c + d0 * ri, c + d1 * ri, Vector3.UP, shadow_col)
		_tri_s(c + d0 * ri, c + d0 * r, c + d1 * r, Vector3.UP, Vector3.UP, Vector3.UP, shadow_col, shadow_rim, shadow_rim)
		_tri_s(c + d0 * ri, c + d1 * r, c + d1 * ri, Vector3.UP, Vector3.UP, Vector3.UP, shadow_col, shadow_rim, shadow_col)


# solido arredondado: um perfil lateral (z, y) esticado na largura, com as
# bordas chanfradas e normais suaves. Da o visual de "brinquedo" moderno.
func _extrude(prof: Array, w: float, bev: float, col: Color, pos := Vector3(), rot := Vector3()) -> void:
	var t := _local(pos, rot)
	if _hq > 0 and bev >= 0.08 and prof.size() >= 4:      # pecas principais: perfil com curvas suaves
		for _it in _hq:
			var sm := []
			var m: int = prof.size()
			for i in m:
				var pa: Vector2 = prof[i]
				var pb: Vector2 = prof[(i + 1) % m]
				sm.append(pa.linear_interpolate(pb, 0.22))
				sm.append(pa.linear_interpolate(pb, 0.78))
			prof = sm
	var n := prof.size()
	var cen := Vector2()
	var ymin := 1e9
	var ymax := -1e9
	for p in prof:
		cen += p
		ymin = min(ymin, p.y)
		ymax = max(ymax, p.y)
	cen /= n
	var en := []
	for i in n:
		var a: Vector2 = prof[i]
		var b: Vector2 = prof[(i + 1) % n]
		var e: Vector2 = (b - a).normalized()
		var nn := Vector2(e.y, -e.x)
		if nn.dot((a + b) * 0.5 - cen) < 0.0:
			nn = -nn
		en.append(nn)
	var vn := []
	var vc := []
	var lo := col.darkened(0.25)
	for i in n:
		var s: Vector2 = en[i] + en[(i + n - 1) % n]
		vn.append(s.normalized())
		var p: Vector2 = prof[i]
		vc.append(lo.linear_interpolate(col, clamp((p.y - ymin) / max(0.01, ymax - ymin) * 1.6, 0.0, 1.0)))
	var hw := w * 0.5
	for i in n:
		var j: int = (i + 1) % n
		var a: Vector2 = prof[i]
		var b: Vector2 = prof[j]
		var na: Vector2 = vn[i]
		var nb: Vector2 = vn[j]
		var ca: Color = vc[i]
		var cb: Color = vc[j]
		var NA: Vector3 = t.basis.xform(Vector3(0, na.y, na.x))
		var NB: Vector3 = t.basis.xform(Vector3(0, nb.y, nb.x))
		var A0: Vector3 = t.xform(Vector3(-hw + bev, a.y, a.x))
		var A1: Vector3 = t.xform(Vector3(hw - bev, a.y, a.x))
		var B0: Vector3 = t.xform(Vector3(-hw + bev, b.y, b.x))
		var B1: Vector3 = t.xform(Vector3(hw - bev, b.y, b.x))
		_tri_s(A0, A1, B1, NA, NA, NB, ca, ca, cb)
		_tri_s(A0, B1, B0, NA, NB, NB, ca, cb, cb)
		var ai: Vector2 = a - na * bev
		var bi: Vector2 = b - nb * bev
		for sx in [-1.0, 1.0]:
			var X: Vector3 = t.basis.xform(Vector3(sx, 0, 0))
			var A: Vector3 = A1 if sx > 0.0 else A0
			var B: Vector3 = B1 if sx > 0.0 else B0
			var AC: Vector3 = t.xform(Vector3(sx * hw, ai.y, ai.x))
			var BC: Vector3 = t.xform(Vector3(sx * hw, bi.y, bi.x))
			var C: Vector3 = t.xform(Vector3(sx * hw, cen.y, cen.x))
			_tri_s(A, B, BC, NA, NB, X, ca, cb, cb)
			_tri_s(A, BC, AC, NA, X, X, ca, cb, ca)
			_tri_s(C, AC, BC, X, X, X, ca.linear_interpolate(cb, 0.5), ca, cb)


func _torus(R: float, r: float, pos: Vector3, col: Color, col2: Color) -> void:
	var t := _local(pos, Vector3())
	var seg: int = int(clamp(R * 260.0, 12, 40))
	var tube: int = 10 if r > 0.05 else (8 if r > 0.02 else 6)
	if _lod >= 1 or _hq == 0:
		seg = int(min(seg, 14))
		tube = 5
	for i in seg:
		var c: Color = col if (i / 2) % 2 == 0 else col2
		for j in tube:
			var q := []
			var ns := []
			for k in [[0, 0], [1, 0], [1, 1], [0, 1]]:
				var u: float = (i + k[0]) * TAU / seg
				var v: float = (j + k[1]) * TAU / tube
				var nn: Vector3 = Vector3(cos(v) * cos(u), cos(v) * sin(u), sin(v))
				ns.append(t.basis.xform(nn))
				q.append(t.xform(Vector3(cos(u) * R, sin(u) * R, 0) + nn * r))
			_tri_s(q[0], q[1], q[2], ns[0], ns[1], ns[2], c, c, c)
			_tri_s(q[0], q[2], q[3], ns[0], ns[2], ns[3], c, c, c)


# ================================================= modelagem organica (sem cara de caixa)
# _loft: casco/carroceria lisa feita de secoes transversais ao longo do eixo Z.
# Cada secao: [z, y_centro, meia_largura, altura_em_cima, altura_embaixo, curva_cima, curva_baixo]
#   curva 2 = redondo (elipse); 3-5 = quadrado arredondado; 1-1.5 = em V (quilha de barco)
# bands: [[y_limite, cor], ...] em ordem crescente: pinta por altura (faixa d'agua, saia...)
# top_col: [meia_largura, cor] pinta uma faixa no meio, por cima (faixa de corrida)
func _loft(secs: Array, col: Color, pos := Vector3(), rot := Vector3(), seg := 20, bands := [], top_col := [], caps := true) -> void:
	var t := _local(pos, rot)
	var steps := 3
	if _hq >= 2:
		seg = int(seg * 1.25)
		steps = 4
	elif _hq == 1:
		steps = 4
	if _lod >= 1:
		seg = int(max(8, seg / 2))
		steps = 1
	seg = int(seg / 2) * 2
	# secoes intermediarias suaves (Catmull-Rom em todos os numeros)
	var ss := []
	var m := secs.size()
	for i in m - 1:
		var p0: Array = secs[max(0, i - 1)]
		var p1: Array = secs[i]
		var p2: Array = secs[i + 1]
		var p3: Array = secs[min(m - 1, i + 2)]
		for k in steps:
			var u: float = float(k) / steps
			var s := []
			for f in 7:
				var a0: float = p0[f] if p0.size() > f else (2.0 if f >= 5 else 0.0)
				var a1: float = p1[f] if p1.size() > f else (2.0 if f >= 5 else 0.0)
				var a2: float = p2[f] if p2.size() > f else (2.0 if f >= 5 else 0.0)
				var a3: float = p3[f] if p3.size() > f else (2.0 if f >= 5 else 0.0)
				var v: float = 0.5 * ((2.0 * a1) + (-a0 + a2) * u + (2.0 * a0 - 5.0 * a1 + 4.0 * a2 - a3) * u * u + (-a0 + 3.0 * a1 - 3.0 * a2 + a3) * u * u * u)
				if f >= 2 and f <= 4:
					v = max(0.0, v)
				if f >= 5:
					v = max(0.6, v)
				s.append(v)
			ss.append(s)
	var last: Array = secs[m - 1]
	var lfix := []
	for f in 7:
		lfix.append(last[f] if last.size() > f else 2.0)
	ss.append(lfix)
	# grade de pontos. As colunas ficam presas nas divisas da listra de cima e das faixas,
	# assim a borda da pintura fica nitida (cor por quadrado, sem borrao entre vertices).
	var half: int = int(seg / 2)
	var cutsets := []
	for s in ss:
		var cs := []
		if not top_col.empty():
			var rr: float = top_col[0] / max(0.0001, s[2])
			cs.append(PI * 0.5 if rr >= 1.0 else asin(pow(rr, s[5] * 0.5)))
		for b in bands:
			var yb: float = b[0]
			var th := 0.0
			if yb >= s[1] + s[3]:
				th = 0.0
			elif yb <= s[1] - s[4]:
				th = PI
			elif yb >= s[1]:
				th = acos(clamp(pow((yb - s[1]) / max(0.0001, s[3]), s[5] * 0.5), 0.0, 1.0))
			else:
				th = PI - acos(clamp(pow((s[1] - yb) / max(0.0001, s[4]), s[6] * 0.5), 0.0, 1.0))
			cs.append(th)
		cs.sort()
		cutsets.append([0.0] + cs + [PI])
	var nreg: int = cutsets[0].size() - 1
	var ncol := []
	if nreg <= 1:
		ncol = [half]
	else:
		var wts := []
		var wsum := 0.0
		for r in nreg:
			var sm := 0.0
			var mx := 0.0
			for cs in cutsets:
				var sp: float = cs[r + 1] - cs[r]
				sm += sp
				mx = max(mx, sp)
			var w: float = 0.0 if mx < 0.02 else (0.5 * sm / cutsets.size() + 0.5 * mx)
			wts.append(w)
			wsum += w
		for r in nreg:
			ncol.append(0 if wts[r] <= 0.0 else int(max(1, round(half * wts[r] / max(0.0001, wsum)))))
	var grid := []
	for i in ss.size():
		var s: Array = ss[i]
		var cs: Array = cutsets[i]
		var ths := []
		for r in nreg:
			for k in ncol[r]:
				ths.append(lerp(cs[r], cs[r + 1], float(k) / ncol[r]))
		ths.append(PI)
		var left := []
		var right := []
		for th in ths:
			var up: bool = th <= PI * 0.5
			var e: float = s[5] if up else s[6]
			var h: float = s[3] if up else s[4]
			var sx: float = s[2] * pow(max(0.0, sin(th)), 2.0 / e)
			var cy: float = cos(th)
			var y: float = s[1] + h * sign(cy) * pow(abs(cy), 2.0 / e)
			left.append(Vector3(-sx, y, s[0]))
			right.append(Vector3(sx, y, s[0]))
		var ring := left.duplicate()
		for j in range(right.size() - 2, 0, -1):
			ring.append(right[j])
		grid.append(ring)
	seg = grid[0].size()
	var nr := grid.size()
	var norms := []
	var dark := []
	for i in nr:
		var nrow := []
		var drow := []
		for j in seg:
			var p: Vector3 = grid[i][j]
			var pa: Vector3 = p
			var pb: Vector3 = p
			for k in range(1, 4):
				pa = grid[i][(j + k) % seg]
				if pa.distance_squared_to(p) > 0.0000001:
					break
			for k in range(1, 4):
				pb = grid[i][(j + seg - k) % seg]
				if pb.distance_squared_to(p) > 0.0000001:
					break
			var pc: Vector3 = grid[min(nr - 1, i + 1)][j]
			var pdn: Vector3 = grid[max(0, i - 1)][j]
			var nn: Vector3 = (pa - pb).cross(pc - pdn)
			var cen := Vector3(0, ss[i][1], ss[i][0])
			if nn.length() < 0.000001:
				nn = p - cen
			if nn.dot(p - cen) < 0.0:
				nn = -nn
			nrow.append(t.basis.xform(nn.normalized()).normalized())
			drow.append(0.12 * clamp((ss[i][1] - p.y) / max(0.01, ss[i][4]), 0.0, 1.0))
		norms.append(nrow)
		dark.append(drow)
	for i in nr - 1:
		var cy0: float = (ss[i][1] + ss[i + 1][1]) * 0.5
		for j in seg:
			var j2: int = (j + 1) % seg
			var g0: Vector3 = grid[i][j]
			var g1: Vector3 = grid[i][j2]
			var g2: Vector3 = grid[i + 1][j2]
			var g3: Vector3 = grid[i + 1][j]
			if g0.distance_squared_to(g1) < 0.0000001 and g3.distance_squared_to(g2) < 0.0000001:
				continue      # coluna vazia (divisa de faixa que nao existe nesta secao)
			var zc: Color = _loft_zone((g0 + g1 + g2 + g3) * 0.25, cy0, col, bands, top_col)
			var a: Vector3 = t.xform(g0)
			var b: Vector3 = t.xform(g1)
			var c: Vector3 = t.xform(g2)
			var d: Vector3 = t.xform(g3)
			var c0: Color = zc.darkened(dark[i][j])
			var c1: Color = zc.darkened(dark[i][j2])
			var c2: Color = zc.darkened(dark[i + 1][j2])
			var c3: Color = zc.darkened(dark[i + 1][j])
			_tri_s(a, b, c, norms[i][j], norms[i][j2], norms[i + 1][j2], c0, c1, c2)
			_tri_s(a, c, d, norms[i][j], norms[i + 1][j2], norms[i + 1][j], c0, c2, c3)
	if caps:
		for e2 in [0, nr - 1]:
			if ss[e2][2] < 0.02 and ss[e2][3] < 0.02:
				continue
			var cen2: Vector3 = t.xform(Vector3(0, ss[e2][1], ss[e2][0]))
			var nz: Vector3 = t.basis.xform(Vector3(0, 0, -1.0 if e2 == 0 else 1.0)).normalized()
			var cc0: Vector3 = Vector3(0, ss[e2][1], ss[e2][0])
			for j in seg:
				var j2: int = (j + 1) % seg
				if grid[e2][j].distance_squared_to(grid[e2][j2]) < 0.0000001:
					continue
				var zc2: Color = _loft_zone((cc0 + grid[e2][j] + grid[e2][j2]) / 3.0, ss[e2][1], col, bands, top_col)
				_tri_s(cen2, t.xform(grid[e2][j]), t.xform(grid[e2][j2]), nz, nz, nz, zc2, zc2.darkened(dark[e2][j]), zc2.darkened(dark[e2][j2]))


# cor da pintura num ponto do _loft (faixas por altura; listra de cima por largura)
func _loft_zone(p: Vector3, cy: float, col: Color, bands: Array, top_col: Array) -> Color:
	var cc: Color = col
	for b in bands:
		if p.y < b[0]:
			cc = b[1]
			break
	if not top_col.empty() and abs(p.x) < top_col[0] and p.y > cy:
		cc = top_col[1]
	return cc


# _tube: tubo liso seguindo um caminho (boias, canos, pescoco, guidao).
# radii: um numero ou um raio para cada ponto. marks: trechos [inicio, fim] (0..1) pintados com col2
func _tube(pts: Array, radii, col: Color, seg := 10, marks := [], col2 := Color.white, cap := true) -> void:
	var t := _local(Vector3(), Vector3())
	var sub := 4 + _hq * 2
	if _lod >= 1:
		sub = 2
		seg = int(max(6, seg / 2))
	if _hq >= 2:
		var rmax: float = radii if typeof(radii) != TYPE_ARRAY else 0.0
		if typeof(radii) == TYPE_ARRAY:
			for rr in radii:
				rmax = max(rmax, rr)
		seg = int(seg * (1.4 if rmax > 0.035 else 1.1))
	var n := pts.size()
	var P := []
	var R := []
	for i in n - 1:
		var p0: Vector3 = pts[max(0, i - 1)]
		var p1: Vector3 = pts[i]
		var p2: Vector3 = pts[i + 1]
		var p3: Vector3 = pts[min(n - 1, i + 2)]
		var r1: float = radii[i] if typeof(radii) == TYPE_ARRAY else radii
		var r2: float = radii[i + 1] if typeof(radii) == TYPE_ARRAY else radii
		# trecho curto pede poucos aneis; trecho longo e grosso fica bem redondo
		var step_len: float = [0.09, 0.06, 0.04][int(clamp(_hq, 0, 2))]
		var sb: int = int(clamp(ceil((p2 - p1).length() / step_len), 2, sub))
		for k in sb:
			var u: float = float(k) / sb
			P.append(0.5 * ((2.0 * p1) + (-p0 + p2) * u + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u * u + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u * u * u))
			R.append(lerp(r1, r2, u))
	P.append(pts[n - 1])
	R.append(radii[n - 1] if typeof(radii) == TYPE_ARRAY else radii)
	var total := 0.0
	var acc := [0.0]
	for i in range(1, P.size()):
		total += (P[i] - P[i - 1]).length()
		acc.append(total)
	# moldura que acompanha o caminho sem torcer
	var T0: Vector3 = (P[1] - P[0]).normalized()
	var N0: Vector3 = T0.cross(Vector3.UP if abs(T0.y) < 0.9 else Vector3.RIGHT).normalized()
	var rings := []
	var nrm := []
	var cl := []
	var Nk := N0
	for i in P.size():
		var Ti: Vector3
		if i == 0:
			Ti = T0
		elif i == P.size() - 1:
			Ti = (P[i] - P[i - 1]).normalized()
		else:
			Ti = (P[i + 1] - P[i - 1]).normalized()
		Nk = (Nk - Ti * Nk.dot(Ti)).normalized()
		var B: Vector3 = Ti.cross(Nk)
		var ring := []
		var rn := []
		var f: float = acc[i] / max(0.001, total)
		var cc: Color = col
		for mk in marks:
			if f >= mk[0] and f <= mk[1]:
				cc = col2
		for j in seg:
			var a: float = TAU * j / seg
			var d: Vector3 = Nk * cos(a) + B * sin(a)
			ring.append(t.xform(P[i] + d * R[i]))
			rn.append(t.basis.xform(d).normalized())
		rings.append(ring)
		nrm.append(rn)
		cl.append(cc)
	for i in rings.size() - 1:
		for j in seg:
			var j2: int = (j + 1) % seg
			_tri_s(rings[i][j], rings[i][j2], rings[i + 1][j2], nrm[i][j], nrm[i][j2], nrm[i + 1][j2], cl[i], cl[i], cl[i + 1])
			_tri_s(rings[i][j], rings[i + 1][j2], rings[i + 1][j], nrm[i][j], nrm[i + 1][j2], nrm[i + 1][j], cl[i], cl[i + 1], cl[i + 1])
	if cap:      # pontas arredondadas
		_ball(R[0], P[0], cl[0], seg, 4)
		_ball(R[R.size() - 1], P[P.size() - 1], cl[cl.size() - 1], seg, 4)


# adesivo com textura (logo) colado na carroceria: no filho do modelo, fora da malha
func _decal(parent: Spatial, tex: Texture, pos: Vector3, normal: Vector3, size: float, spin := 0.0) -> void:
	if tex == null:
		return
	var qi := MeshInstance.new()
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	qi.mesh = q
	var key: String = tex.resource_path if tex.resource_path != "" else str(tex.get_instance_id())
	if not decal_mats.has(key):
		var dm := SpatialMaterial.new()
		dm.flags_transparent = true
		dm.flags_vertex_lighting = true
		dm.albedo_texture = tex
		decal_mats[key] = dm
	var mt: SpatialMaterial = decal_mats[key]
	qi.material_override = mt
	parent.add_child(qi)
	var nn := normal.normalized()
	var up := Vector3.UP if abs(nn.y) < 0.9 else Vector3(0, 0, -1)
	qi.transform = Transform(Basis(), pos).looking_at(pos - nn, up)
	qi.rotate_object_local(Vector3(0, 0, 1), spin)


func _mesh_of(key: String) -> Mesh:
	if not _meshes.has(key):
		_begin()
		_hq = 1
		_lod = -1
		call("m_" + key)
		_meshes[key] = _done()
	return _meshes[key]


# --------------------------------------------------------------- pista
func _cx(d: float) -> float:
	return (sin(d * cx_w1) * 22.0 + sin(d * cx_w2 + 1.3) * 7.0) * CURVE


func _pos(d: float, l: float, y := 0.0) -> Vector3:
	return Vector3(_cx(d) + l, y, -d)


func _yaw(d: float) -> float:
	return atan2(-(_cx(d + 1.0) - _cx(d - 1.0)), 2.0)


# Faixa que acompanha a pista, entre as laterais l0 e l1, de d0 ate d1
func _strip(l0: float, l1: float, y: float, cols: Array, d0: float, d1: float, step := 4.0, skip_odd := false) -> void:
	var d := d0
	while d < d1 - 0.01:
		var i := int(round((d + 400.0) / step))
		if not (skip_odd and i % 2 == 1):
			var c: Color = cols[i % cols.size()]
			var a := _pos(d, l0, y)
			var b := _pos(d, l1, y)
			var e := _pos(d + step, l0, y)
			var f := _pos(d + step, l1, y)
			_tri(a, b, e, Vector3.UP, c)
			_tri(b, f, e, Vector3.UP, c)
		d += step


func _item(name: String, d: float, l: float, yaw: float) -> void:
	items.append({"name": name, "d": d, "lat": l, "yaw": yaw})


func _obj(t: String, d: float, l: float, y: float, r: float, mat: Material = null) -> Dictionary:
	var n := MeshInstance.new()
	n.mesh = _mesh_of(t)
	n.material_override = mat if mat else vmat
	n.translation = _pos(d, l, y)
	n.rotation.y = _yaw(d)
	n.visible = false
	objs_root.add_child(n)
	var o := {"n": n, "t": t, "d": d, "lat": l, "y": y, "r": r, "on": true, "show": true}
	objs.append(o)
	return o


func _coin(d: float, l: float, y := 1.0) -> void:
	# so os dados: o no da moeda nasce quando ela chega perto (_objs_make)
	objs.append({"t": "coin", "d": d, "lat": l, "y": y, "r": 0.9, "on": true, "show": true, "yaw": _yaw(d)})


func _coin_make(o: Dictionary) -> void:
	if coin_lo == null:
		coin_hi = _mesh_of("coin")
		_begin()
		_hq = 0
		_lod = 1
		call("m_coin")
		coin_lo = _done()
	var n := MeshInstance.new()
	n.mesh = coin_lo
	n.material_override = coin_mat
	n.translation = _pos(o.d, o.lat, o.y)
	n.rotation.y = o.yaw
	n.visible = false
	objs_root.add_child(n)
	var h := MeshInstance.new()
	h.mesh = halo_mesh
	h.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	n.add_child(h)
	o["n"] = n
	o["h"] = h


# cria os nos das moedas que estao chegando (poucas por quadro: nada de pico)
func _objs_make(upto: float) -> void:
	var n_objs := objs.size()
	if obj_mk < obj_lo:
		obj_mk = obj_lo
	while obj_mk < n_objs and objs[obj_mk].d < upto:
		var o: Dictionary = objs[obj_mk]
		if not o.has("n"):
			_coin_make(o)
		obj_mk += 1


# objetos da partida que acabou: escondidos na hora e apagados aos poucos
func _trash_tick() -> void:
	var budget := 14
	while budget > 0 and not obj_trash.empty():
		var r = obj_trash[0]
		if not is_instance_valid(r):
			obj_trash.pop_front()
			continue
		var cc: int = r.get_child_count()
		if cc == 0:
			r.free()
			obj_trash.pop_front()
			continue
		r.get_child(cc - 1).free()
		budget -= 1


# estrela de 5 pontas em relevo, de frente para o eixo Z
func _star3d(r0: float, r1: float, thick: float, col: Color, z := 0.0) -> void:
	var prof := []
	for k in 10:
		var a: float = PI * 0.5 + k * PI / 5.0
		var r: float = r0 if k % 2 == 0 else r1
		prof.append(Vector2(cos(a) * r, sin(a) * r))
	_xf_push(Vector3(0, 0, z), Vector3(0, 90, 0))
	_extrude(prof, thick, thick * 0.3, col)
	_xf_pop()


# o "dinheirinho" de cada jogo (COIN_KIND): moeda de corrida, cristal de energia, estrela ou moedinha pirata
func m_coin() -> void:
	match COIN_KIND:
		1:      # cristal de energia com anel
			var cy := Color(0.3, 1.0, 1.0)
			_cyl(0.0, 0.4, 0.58, Vector3(0, 0.29, 0), cy, Vector3(), 6)
			_cyl(0.4, 0.0, 0.58, Vector3(0, -0.29, 0), cy.darkened(0.18), Vector3(), 6)
			_cyl(0.0, 0.2, 0.34, Vector3(0, 0.62, 0), Color.white, Vector3(0, 30, 0), 6)
			for k in 6:
				var a: float = k * TAU / 6.0
				_box(Vector3(0.62, 0.07, 0.07), Vector3(cos(a) * 0.56, sin(a) * 0.56, 0), Color(1.0, 0.3, 0.85) if k % 2 == 0 else Color(1.0, 0.9, 0.3), Vector3(0, 0, a / DEG + 90.0))
		2:      # estrela dourada gordinha
			_star3d(0.74, 0.35, 0.2, Color(1.0, 0.62, 0.05))
			_star3d(0.68, 0.32, 0.28, Color(1.0, 0.84, 0.12))
			_star3d(0.42, 0.2, 0.38, Color(1.0, 0.97, 0.6))
			for sx in [-1.0, 1.0]:      # olhinhos dos dois lados
				for sz in [-1.0, 1.0]:
					_ball(0.05, Vector3(sx * 0.1, 0.04, sz * 0.19), Color(0.25, 0.14, 0.05), 5, 3)
		3:      # moedinha pirata: dobrao de ouro com borda serrilhada, ancora em relevo e rubi
			var au := Color(1.0, 0.7, 0.08)
			_cyl(0.64, 0.64, 0.1, Vector3(), au.darkened(0.2), Vector3(90, 0, 0), 18)
			_cyl(0.55, 0.55, 0.15, Vector3(), au, Vector3(90, 0, 0), 18)
			for k in 12:      # serrilhado da borda
				var a3: float = k * TAU / 12.0
				_box(Vector3(0.1, 0.1, 0.13), Vector3(cos(a3) * 0.62, sin(a3) * 0.62, 0), au.lightened(0.15), Vector3(0, 0, a3 / DEG))
			var an := Color(1.0, 0.9, 0.5)
			for sz in [-1.0, 1.0]:      # ancora dos dois lados
				var zz: float = sz * 0.085
				_box(Vector3(0.07, 0.5, 0.04), Vector3(0, -0.02, zz), an)
				_box(Vector3(0.26, 0.06, 0.04), Vector3(0, 0.12, zz), an)
				_cyl(0.07, 0.07, 0.04, Vector3(0, 0.27, zz), an, Vector3(90, 0, 0), 8)
				for sx in [-1.0, 1.0]:
					_box(Vector3(0.2, 0.06, 0.04), Vector3(sx * 0.12, -0.22, zz), an, Vector3(0, 0, sx * 35))
				_ball(0.07, Vector3(0.0, -0.28, zz * 1.1), Color(1.0, 0.15, 0.3, 0.3), 6, 4)      # rubi
		_:      # moeda de corrida com estrela em relevo
			_cyl(0.62, 0.62, 0.1, Vector3(), Color(0.95, 0.68, 0.05), Vector3(90, 0, 0), 16)
			_cyl(0.52, 0.52, 0.16, Vector3(), Color(1.0, 0.82, 0.12), Vector3(90, 0, 0), 16)
			_star3d(0.36, 0.16, 0.24, Color(1.0, 0.95, 0.55))


# tamanho do circuito: a partida dura TEMPO_FASE e e feita de voltas no mesmo circuito
func _ring_setup(i: int) -> void:
	var v: float = BASE_SPEED + i * 1.3
	laps = VOLTAS if VOLTAS > 0 else int(max(1.0, round(tempo_fase / 48.0)))
	ring_len = max(800.0, stepify(tempo_fase * v * 1.03 / laps, 200.0))
	level_len = ring_len * laps
	cx_w1 = TAU * max(1.0, round(0.011 * ring_len / TAU)) / ring_len
	cx_w2 = TAU * max(2.0, round(0.027 * ring_len / TAU)) / ring_len


# Monta o cenario do mundo i. E um circuito fechado (uma volta), feito em blocos de 100 m que
# vao sendo reposicionados na frente do jogador: a partida pode durar o quanto quiser sem gastar
# mais memoria. Monta um pouco por quadro (yield), para a tela de carregamento continuar viva.
func _build_world(i: int) -> void:
	building = true
	load_k = 0.0
	theme_i = i
	_ring_setup(i)
	if world:
		if PRECARREGAR and world_theme >= 0:
			_world_park()
		else:
			world.queue_free()
	world_theme = -1
	world = Spatial.new()
	add_child(world)
	chunks = []
	items = []
	fauna = []
	if props_theme != i:
		_props.clear()
		props_theme = i
	var th: Dictionary = THEMES[i]
	var hor: Color = th.hor
	var ground: Color = th.ground
	_theme_env(i)

	# enfeites pequenos dos dois lados
	var small: Array = th.small
	var big: Array = th.big
	var d := -40.0
	while d < ring_len:
		for side in [-1.0, 1.0]:
			var reach := 12.0 if (th.water and side < 0.0) else 24.0
			_item(small[randi() % small.size()], d + randf() * 8.0, side * (EDGE + SCENERY_OFF + randf() * reach), randf() * TAU)
		d += 14.0
	# monumentos grandes, colinas e nuvens ao fundo
	d = 70.0
	var side2 := 1.0
	while d < ring_len:
		if th.water and side2 < 0.0:
			_item("boat", d, -(EDGE + 45.0 + randf() * 40.0), randf() * TAU)
		else:
			_item(big[randi() % big.size()], d, side2 * (EDGE + 45.0 + randf() * 20.0), _yaw(d) + (-PI * 0.5 if side2 < 0.0 else PI * 0.5) + rand_range(-0.35, 0.35))
		side2 = -side2
		d += 150.0
	d = 0.0
	while d < ring_len:
		_item("hill", d + randf() * 30.0, 105.0 + randf() * 50.0, randf() * TAU)
		if not th.water:
			_item("hill", d + randf() * 30.0, -105.0 - randf() * 50.0, randf() * TAU)
		if not th.has("nopuff"):
			_item("puff", d, rand_range(-110.0, 110.0), randf() * TAU)
		d += 65.0
	# macicos de fundo (mata, predios, dunas...): baratos, enchem o cenario
	if th.has("mass"):
		d = -30.0
		while d < ring_len:
			for side in [-1.0, 1.0]:
				if not (th.water and side < 0.0):
					_item(th.mass, d + randf() * 9.0, side * (EDGE + SCENERY_OFF + th.get("massoff", 36.0) + randf() * 46.0), randf() * TAU)
			d += th.get("massstep", 12.0)
	# vida no cenario: pecas do tema viradas para a pista
	var mid: Array = th.mid
	var nm := 0
	d = 16.0
	while d < ring_len:
		for side in [-1.0, 1.0]:
			if th.water and side < 0.0:
				var sea: Array = th.sea
				_item(sea[nm % sea.size()], d + randf() * 15.0, -(EDGE + 30.0 + randf() * 26.0), randf() * TAU)
			else:
				_item(mid[(nm + (0 if side < 0.0 else 2)) % mid.size()], d + randf() * 8.0, side * (EDGE + SCENERY_OFF + th.get("midoff", 15.0) + randf() * th.get("midr", 20.0)),
						_yaw(d) + (-PI * 0.5 if side < 0.0 else PI * 0.5) + rand_range(-0.4, 0.4))
		nm += 1
		d += 30.0
	# torcida na beira da pista
	d = 26.0 if not th.has("nocrowd") else ring_len + 99.0
	while d < ring_len:
		var sd3 := -1.0 if randf() < 0.5 else 1.0
		_item("crowd", d, sd3 * (ROAD_EDGE + 3.6), _yaw(d) + (-PI * 0.5 if sd3 < 0.0 else PI * 0.5))
		d += 40.0 + randf() * 25.0
	if th.has("bank"):      # pecas na margem do rio (pier, barquinhos, vitorias-regias...)
		var bk: Array = th.bank
		var nb := 0
		d = 34.0
		while d < ring_len:
			var sb := -1.0 if nb % 2 == 0 else 1.0
			_item(bk[nb % bk.size()], d + randf() * 8.0, sb * (ROAD_EDGE + 0.5), _yaw(d) + (-PI * 0.5 if sb < 0.0 else PI * 0.5))
			nb += 1
			d += 21.0
	var shp = th.get("ships", true)
	if not ROAD and typeof(shp) == TYPE_BOOL and shp:
		shp = "ship"
	if not ROAD and typeof(shp) == TYPE_STRING:      # barcos navegando no rio (cada mundo tem o seu)
		d = 130.0
		while d < ring_len - 120.0:
			_item(shp, d, rand_range(-1.5, 1.5), _yaw(d))
			d += 150.0 + randf() * 60.0
	if th.has("peak"):
		_item(th.peak, ring_len * 0.35, 170.0, 0.0)
		_item(th.peak, ring_len * 0.8, -180.0, 0.0)
	# bandeirolas e baloes na beira da pista (balancam com o vento)
	d = 12.0
	var n_dec := 0
	while d < ring_len:
		var sd := -1.0 if n_dec % 2 == 0 else 1.0
		_item("balloons" if n_dec % 4 == 3 else "flag", d, sd * (ROAD_EDGE + 1.7), _yaw(d))
		n_dec += 1
		d += 22.0
	# portais por cima da pista
	if th.gate != "":
		d = 180.0
		while d < ring_len - 60.0:
			_item(th.gate, d, 0.0, _yaw(d))
			d += 260.0
	if UI_LAYOUT != 2:      # arco de largada e chegada: passa por ele a cada volta
		_item("finish", 0.0, 0.0, _yaw(0.0))
	if has_method("_gen_scenery"):
		call("_gen_scenery")
	if has_method("_items_filter"):      # cada jogo pode abrir espaco para algo so dele (ex.: o aeroporto do aviao)
		call("_items_filter")

	# pecas pequenas (enfeites, torcida, bandeiras...) vao para o bloco de detalhe, que so aparece perto
	var fine := {"crowd": true, "flag": true, "balloons": true, "ship": true, "pship": true, "mcanoe": true, "raft": true, "skyboat": true, "cboat": true}
	for nm2 in small + th.mid + th.get("bank", []) + th.get("sea", []):
		fine[nm2] = true
	fine.erase("pbrig")      # navio grande: aparece de longe junto com o cenario (nao "brota" perto)
	# cada peca vira uma malha pronta (3 variacoes); os blocos so copiam as malhas (bem mais rapido)
	var nb := int(round(ring_len / BLOCO))
	var buckets := []
	for kb in nb:
		buckets.append([])
	var todo := {}
	for it in items:
		it.d = fposmod(it.d, ring_len)
		it["key"] = "%s|%d|%d" % [it.name, _item_lod(it), randi() % 3]
		buckets[int(min(nb - 1, int(it.d / BLOCO)))].append(it)
		if not _props.has(it.key):
			todo[it.key] = it
	var n_done := 0
	for key in todo:
		var it0: Dictionary = todo[key]
		var kv: PoolStringArray = key.split("|")
		var sd: int = hash(it0.name) + int(kv[2]) * 7919
		seed(sd)      # a versao de longe sai igual a de perto (so com menos lados)
		_begin()
		_hq = 1 if CENARIO_CAPRICHADO else 0
		_hq_min = 0.4
		_lod = _item_lod(it0)
		call("p_" + it0.name)
		_props[key] = _done()
		var fk: String = it0.name + "|F|" + kv[2]
		if not _props.has(fk):
			seed(sd)
			_begin()
			_hq = 0
			_hq_min = 0.4
			_lod = 2
			call("p_" + it0.name)
			_props[fk] = _done()
		n_done += 1
		if n_done % 8 == 0:
			load_k = 0.3 * n_done / todo.size()
			yield(get_tree(), "idle_frame")
	yield(get_tree(), "idle_frame")

	# funde tudo em blocos de 100 m (cada bloco = 1 draw call)
	var g1 := [ground, ground.darkened(0.045)]
	var g2 := [ground.darkened(0.045), ground]
	var w1: Array = th.get("wcol", [Color(0.1, 0.55, 0.85), Color(0.13, 0.6, 0.9)])
	var ocean: bool = th.get("ocean", false)
	for kb in nb:
		var c0: float = kb * BLOCO
		var c1 := c0 + BLOCO
		_begin()
		_hq = 1 if CENARIO_CAPRICHADO else 0
		_hq_min = 0.4
		var shore := -EDGE - 22.0
		# faixas distantes: mais baixas e sobrepostas, para nao aparecer emenda
		_wat = 1.0 if (th.water or ocean) else 0.0
		_strip(-420.0, -150.0, -0.2, w1 if (th.water or ocean) else g1, c0, c1, 20.0)
		_wat = 1.0 if ocean else 0.0
		_strip(150.0, 420.0, -0.2, w1 if ocean else g1, c0, c1, 20.0)
		if ocean:      # mar aberto dos dois lados
			_strip(-156.0, -ROAD_EDGE, 0.0, w1, c0, c1, 5.0)
			_strip(ROAD_EDGE, 156.0, 0.0, w1, c0, c1, 5.0)
			_wat = 0.0
		elif th.water:
			_wat = 1.0
			_strip(-156.0, shore, 0.0, w1, c0, c1, 5.0)
			_wat = 0.0
			_strip(shore, shore + 2.0, 0.0, [Color(0.92, 0.98, 1.0), Color(0.7, 0.9, 0.97)], c0, c1, 5.0)
			_strip(shore + 2.0, -ROAD_EDGE, 0.0, g1, c0, c1, 5.0)
		else:
			_strip(-156.0, -60.0, 0.0, g2, c0, c1, 5.0)
			_strip(-60.0, -ROAD_EDGE, 0.0, g1, c0, c1, 5.0)
		if not ocean:
			_strip(ROAD_EDGE, 60.0, 0.0, g1, c0, c1, 5.0)
			_strip(60.0, 156.0, 0.0, g2, c0, c1, 5.0)
		_center(c0, c1, ground)
		if th.has("hedge"):
			_hedge(c0, c1, th.hedge)
		_sway = 0.0
		_st.index()
		var st_fine: SurfaceTool = null
		var st_co: SurfaceTool = null      # pecas grandes, caprichadas (bloco perto)
		var st_far: SurfaceTool = null     # as mesmas pecas simplificadas (bloco longe)
		for it in buckets[kb]:
			var pm: Mesh = _props[it.key]
			if pm.get_surface_count() > 0:
				var xf := Transform(Basis(Vector3(0, it.yaw, 0)), _pos(it.d, it.lat))
				if fine.has(it.name):
					if st_fine == null:
						st_fine = SurfaceTool.new()
						st_fine.begin(Mesh.PRIMITIVE_TRIANGLES)
					st_fine.append_from(pm, 0, xf)
				else:
					if st_co == null:
						st_co = SurfaceTool.new()
						st_co.begin(Mesh.PRIMITIVE_TRIANGLES)
						st_far = SurfaceTool.new()
						st_far.begin(Mesh.PRIMITIVE_TRIANGLES)
					st_co.append_from(pm, 0, xf)
					var pf: Mesh = _props.get(it.name + "|F|" + it.key.split("|")[2], pm)
					if pf.get_surface_count() > 0:
						st_far.append_from(pf, 0, xf)
		var mi := MeshInstance.new()
		mi.mesh = _st.commit()
		mi.material_override = smat
		world.add_child(mi)
		var fi: MeshInstance = null
		if st_fine:
			fi = MeshInstance.new()
			fi.mesh = st_fine.commit()
			fi.material_override = smat
			mi.add_child(fi)
		var co: MeshInstance = null
		var fa: MeshInstance = null
		if st_co:
			co = MeshInstance.new()
			co.mesh = st_co.commit()
			co.material_override = smat
			mi.add_child(co)
			fa = MeshInstance.new()
			fa.mesh = st_far.commit()
			fa.material_override = smat
			fa.visible = false
			mi.add_child(fa)
		chunks.append([mi, c0, fi, co, fa])
		load_k = 0.3 + 0.7 * (kb + 1) / nb
		yield(get_tree(), "idle_frame")
	randomize()
	_fauna_build(i)
	world_theme = i
	building = false


# clima do tema: cores do ceu, sol, neblina, luz (vale tambem para um cenario que ja estava guardado)
func _theme_env(i: int) -> void:
	var th: Dictionary = THEMES[i]
	var hor: Color = th.hor
	var ground: Color = th.ground
	shadow_col = ground.darkened(0.26)
	shadow_rim = ground
	hill_col = th.get("hill", ground.darkened(0.12))
	# clima do tema: dia, por do sol ou noite (luz mais fraca e neon aceso)
	var night: float = th.get("night", 0.0)
	env.ambient_light_color = Color(0.55, 0.57, 0.64).linear_interpolate(Color(0.3, 0.3, 0.55), night)
	sun_light.light_energy = lerp(0.62, 0.3, night)
	sun_light.light_color = th.get("light", Color(1.0, 0.97, 0.9))
	sun_mat.set_shader_param("tex", sun_texs[int(th.get("sun", 0))])
	pano_mat.set_shader_param("tex", pano_texs[int(th.get("pano", 0))])
	pano_mat.set_shader_param("tint", th.get("ptint", Color.white))
	pano_mat.set_shader_param("htint", th.get("phill", Color(1, 1, 1, 0)))
	if CEU_SIMPLES:
		env.background_color = hor
	else:
		sky.sky_top_color = th.sky
		sky.sky_horizon_color = hor
		sky.ground_horizon_color = hor
		sky.ground_bottom_color = ground
	env.fog_color = th.get("fog", hor)


# poe cada bloco do circuito na volta certa: sempre tem cenario na frente e atras do jogador
func _ring_place() -> void:
	var back: float = 120.0 if (state == PLAY or state == WIN) else ring_len * 0.5
	for ch in chunks:
		var k: float = floor((pd - back - ch[1]) / ring_len) + 1.0
		var z: float = -k * ring_len
		var cn: MeshInstance = ch[0]
		if cn.translation.z != z:
			cn.translation.z = z
		# cada coisa no seu momento: o bloco inteiro so aparece se estiver na frente (ou logo atras)
		var ahead: float = ch[1] + k * ring_len - pd
		var on: bool = ahead < cam.far + 20.0 and ahead > -BLOCO - CAM_BACK - 25.0
		if cn.visible != on:
			cn.visible = on
		var fi: MeshInstance = ch[2]
		if fi:
			var fon: bool = ahead < min(CENARIO_PERTO, DETALHE_PERTO * det_k) * pc_k and ahead > -BLOCO - CAM_BACK - 10.0
			if fi.visible != fon:
				fi.visible = fon
		if ch.size() > 4 and ch[4] != null:      # perto: pecas caprichadas; longe: as simplificadas
			var near: bool = ahead < CENARIO_PERTO * pc_k
			var co: MeshInstance = ch[3]
			var fa: MeshInstance = ch[4]
			if co and co.visible != near:
				co.visible = near
			if fa.visible == near:
				fa.visible = not near


func _by_d(a: Dictionary, b: Dictionary) -> bool:
	return a.d < b.d


# abre um mundo: se o cenario ja esta montado entra na hora; senao mostra a tela de carregamento
func _open(i: int, start_d: float, then: String) -> void:
	if building:
		return
	if world_theme != i:
		if worlds.has(i):      # ja montado na abertura: troca na hora
			_world_use(i)
		else:
			if state != SPLASH:
				state = LOAD
				_show_loading(i)
			yield(_build_world(i), "completed")
			load_box.visible = false
	_reset_run(i, start_d)
	if then != "":
		call(then)
	if splash_wait:
		splash_wait = false
		_splash_out()


func _show_loading(i: int) -> void:
	load_box.visible = true
	load_pic.texture = tex_thumbs[i] if i < tex_thumbs.size() else null
	load_name.text = str(THEMES[i].name).to_upper()
	load_bar.value = 0.0


# muralha de mata fechada nas duas margens: duas fileiras de copas facetadas.
# Custa quase nada (menos de 2 mil vertices por bloco) e fecha o cenario como uma floresta.
func _hedge_h(d: float, side: float, rank: int) -> float:
	var v: float = sin(fposmod(d, ring_len) * 12.9898 + side * 78.233 + rank * 37.7) * 43758.5453
	return v - floor(v)


func _hedge(c0: float, c1: float, spec: Array) -> void:
	var lo: Color = spec[0]
	var hi: Color = spec[1]
	var hmin: float = spec[2]
	var hmax: float = spec[3]
	var off: float = spec[4] if spec.size() > 4 else 6.5
	var step := 2.5
	for side in [-1.0, 1.0]:
		for rank in 2:
			var l0: float = side * (ROAD_EDGE + off + rank * 6.5)
			var l1: float = l0 + side * 1.6
			var l2: float = l0 + side * 7.5
			var ks: float = 1.0 + rank * 0.55
			var d := c0
			var n := int(round(c0 / step))
			while d < c1 - 0.01:
				var h0: float = (hmin + (hmax - hmin) * _hedge_h(d, side, rank)) * ks
				var h1: float = (hmin + (hmax - hmin) * _hedge_h(d + step, side, rank)) * ks
				var tint: float = 0.07 * ((n + rank) % 3) - rank * 0.1
				var cb: Color = lo.darkened(0.25 + rank * 0.1)
				var ct: Color = hi.lightened(tint) if tint > 0.0 else hi.darkened(-tint)
				var a0 := _pos(d, l0, 0.0)
				var a1 := _pos(d + step, l0, 0.0)
				var t0 := _pos(d, l1, h0)
				var t1 := _pos(d + step, l1, h1)
				var b0 := _pos(d, l2, h0 * 0.5)
				var b1 := _pos(d + step, l2, h1 * 0.5)
				var nf := Vector3(-side * 0.75, 0.65, 0.0)
				_tri_s(a0, a1, t0, nf, nf, nf, cb, cb, ct)
				_tri_s(a1, t1, t0, nf, nf, nf, cb, ct, ct)
				_tri_s(t0, t1, b0, Vector3.UP, Vector3.UP, Vector3.UP, ct, ct, lo)
				_tri_s(t1, b1, b0, Vector3.UP, Vector3.UP, Vector3.UP, ct, lo, lo)
				d += step
				n += 1


# quanto mais longe da pista, mais simples a peca (o detalhe fica onde a crianca olha)
func _item_lod(it: Dictionary) -> int:
	var al: float = abs(it.lat) - ROAD_EDGE
	if it.name == THEMES[theme_i].get("mass", "") or it.name == "hill" or it.name == "puff" or al > 62.0:
		return 2
	return 0 if al < 9.0 else 1


func _road(c0: float, c1: float) -> void:
	var th: Dictionary = THEMES[theme_i]
	var kerb: Array = th.get("kerb", [Color(0.9, 0.15, 0.15), Color.white])
	var asf: Array = th.get("asf", [Color(0.27, 0.27, 0.33), Color(0.277, 0.277, 0.337)])
	var dash := [th.get("dash", Color(0.92, 0.92, 0.95)), asf[1]]
	_strip(-ROAD_EDGE, -ROAD_EDGE + 0.8, 0.0, kerb, c0, c1, 5.0)
	_strip(-ROAD_EDGE + 0.8, -2.3, 0.0, asf, c0, c1, 5.0)
	_strip(-2.3, -2.1, 0.0, dash, c0, c1, 5.0)
	_strip(-2.1, 2.1, 0.0, asf, c0, c1, 5.0)
	_strip(2.1, 2.3, 0.0, dash, c0, c1, 5.0)
	_strip(2.3, ROAD_EDGE - 0.8, 0.0, asf, c0, c1, 5.0)
	_strip(ROAD_EDGE - 0.8, ROAD_EDGE, 0.0, kerb, c0, c1, 5.0)


func p_flag() -> void:
	var c: Color = [Color("ff3b3b"), Color("ffd21f"), Color("29c46a"), Color("2e9bff"), Color("ff7ad9"), Color("ff8a00")][randi() % 6]
	_cyl(0.07, 0.09, 4.4, Vector3(0, 2.2, 0), Color.white, Vector3(), 6)
	_ball(0.16, Vector3(0, 4.5, 0), Color(1.0, 0.85, 0.2))
	_sway = 0.22
	_extrude([Vector2(0.0, 4.3), Vector2(0.0, 3.3), Vector2(1.5, 3.8)], 0.06, 0.01, c, Vector3(0.05, 0, 0))
	_sway = 0.0


# Bandeira pirata dos navios: pano preto com caveira e ossos cruzados. Um em cada tres navios
# leva a bandeira pirata da Lazer & Sport: o alvo no lugar da caveira e dois dardos cruzados no
# lugar dos ossos. O pano fica no plano XY (girado por rot_y), centrado em pos; quem chama
# escolhe o balanco (_sway).
var _jolly_n := 0


func _jolly(pos: Vector3, rot_y: float, w: float, h: float) -> void:
	var ls: bool = _jolly_n % 3 == 1
	_jolly_n += 1
	var s: float = h / 1.2
	_xf_push(pos, Vector3(0, rot_y, 0))
	_box(Vector3(w, h, 0.05 * s), Vector3(), Color(0.07, 0.07, 0.09))
	var bone := Color(0.97, 0.96, 0.9)
	if ls:
		var red := Color(0.92, 0.12, 0.16)
		var blue := Color(0.15, 0.55, 0.98)
		var c := Vector3(0, 0.06 * s, 0)
		for sx in [-1.0, 1.0]:      # dardos cruzados
			var ang: float = sx * 48.0
			var a: float = deg2rad(ang)
			var dv := Vector3(-sin(a), cos(a), 0)
			var pv := Vector3(cos(a), sin(a), 0)
			var o := Vector3(0, -0.08 * s, 0)
			_cyl(0.028 * s, 0.028 * s, 0.86 * s, o, Color(0.88, 0.88, 0.93), Vector3(0, 0, ang), 5)
			_cyl(0.0, 0.055 * s, 0.17 * s, o + dv * 0.5 * s, Color(0.72, 0.74, 0.8), Vector3(0, 0, ang), 5)      # ponta
			for f in [-1.0, 1.0]:      # aletas azuis
				_box(Vector3(0.05 * s, 0.22 * s, 0.075 * s), o - dv * 0.4 * s + pv * f * 0.05 * s, blue, Vector3(0, 0, ang + f * 26.0))
		_cyl(0.3 * s, 0.3 * s, 0.08 * s, c, red, Vector3(90, 0, 0), 16)      # alvo
		_cyl(0.22 * s, 0.22 * s, 0.1 * s, c, Color.white, Vector3(90, 0, 0), 14)
		_cyl(0.14 * s, 0.14 * s, 0.12 * s, c, red, Vector3(90, 0, 0), 12)
		_cyl(0.06 * s, 0.06 * s, 0.14 * s, c, Color.white, Vector3(90, 0, 0), 8)
	else:
		for sx in [-1.0, 1.0]:      # ossos cruzados atras da caveira
			_box(Vector3(0.78 * s, 0.075 * s, 0.09 * s), Vector3(0, -0.26 * s, 0), bone, Vector3(0, 0, sx * 28))
			for e in [-1.0, 1.0]:
				_ball(0.065 * s, Vector3(e * 0.34 * s, (-0.26 + e * sx * 0.18) * s, 0), bone, 5, 3)
		_ell(Vector3(0.25, 0.23, 0.07) * s, Vector3(0, 0.08 * s, 0), bone, 9, 6)
		_box(Vector3(0.2, 0.1, 0.08) * s, Vector3(0, -0.12 * s, 0), bone)
		for sx in [-1.0, 1.0]:
			_ball(0.065 * s, Vector3(sx * 0.09 * s, 0.08 * s, 0), Color(0.07, 0.07, 0.09), 5, 3)
	_xf_pop()


func p_balloons() -> void:
	_box(Vector3(0.6, 0.5, 0.6), Vector3(0, 0.25, 0), Color(0.95, 0.3, 0.4))
	_box(Vector3(0.64, 0.12, 0.64), Vector3(0, 0.3, 0), Color(1.0, 0.9, 0.3))
	var cols := [Color("ff3b3b"), Color("ffd21f"), Color("2e9bff"), Color("29c46a"), Color("ff7ad9")]
	for k in 3:
		var ox: float = (k - 1) * 0.55
		var h: float = 3.4 + (k % 2) * 0.7
		_sway = 0.1
		_box(Vector3(0.04, h - 0.9, 0.04), Vector3(ox * 0.5, 0.5 + (h - 0.9) * 0.5, 0), Color.white, Vector3(0, 0, -ox * 12.0))
		_sway = 0.2
		var c: Color = cols[randi() % cols.size()]
		_ball(0.55, Vector3(ox, h, 0), c, 10, 6)
		_cyl(0.0, 0.14, 0.2, Vector3(ox, h - 0.62, 0), c.darkened(0.2), Vector3(), 5)
	_sway = 0.0


# arco inflavel arco-iris por cima da pista
func p_rainbow() -> void:
	var w := ROAD_EDGE + 1.6
	var n := 16
	for k in n:
		var a: float = (k + 0.5) * PI / n
		var c := Color.from_hsv(float(k) / n, 0.8, 1.0)
		_cyl(0.75, 0.75, w * PI / n * 1.12, Vector3(cos(a) * w, sin(a) * w * 0.8 + 0.6, 0), c, Vector3(0, 0, a / DEG), 8)
	for sx in [-1.0, 1.0]:
		_cyl(1.0, 1.2, 1.2, Vector3(sx * w, 0.6, 0), Color(1.0, 0.85, 0.2), Vector3(), 8)
		_sway = 0.2
		_ball(0.6, Vector3(sx * (w + 1.4), 5.0, 0), Color("ff3b3b"), 10, 6)
		_ball(0.6, Vector3(sx * (w + 2.2), 4.2, 0.3), Color("2e9bff"), 10, 6)
		_sway = 0.0


func p_pylon() -> void:
	var stone := Color(0.93, 0.78, 0.5)
	var w := ROAD_EDGE + 2.2
	for sx in [-1.0, 1.0]:
		_cyl(1.6, 2.4, 10.0, Vector3(sx * w, 5.0, 0), stone, Vector3(0, 45, 0), 4)
		_cyl(2.0, 1.6, 0.8, Vector3(sx * w, 10.4, 0), Color(1.0, 0.82, 0.2), Vector3(0, 45, 0), 4)
		for k in 3:
			_box(Vector3(2.9 - k * 0.25, 0.35, 0.3), Vector3(sx * w, 2.5 + k * 2.4, 1.55 - k * 0.2), [Color("2e9bff"), Color("ff5a3b"), Color("29c46a")][k])
	_box(Vector3(w * 2.0, 1.6, 2.0), Vector3(0, 8.2, 0), stone.darkened(0.06))
	_box(Vector3(w * 2.0 + 0.6, 0.4, 2.4), Vector3(0, 9.2, 0), Color(1.0, 0.82, 0.2))
	_cyl(1.3, 1.3, 0.3, Vector3(0, 8.2, 1.1), Color(1.0, 0.75, 0.1), Vector3(90, 0, 0), 14)
	_cyl(0.8, 0.8, 0.34, Vector3(0, 8.2, 1.1), Color(1.0, 0.45, 0.15), Vector3(90, 0, 0), 14)


func p_cgate() -> void:
	var stone := Color(0.74, 0.74, 0.8)
	var w := ROAD_EDGE + 2.0
	for sx in [-1.0, 1.0]:
		_cyl(1.7, 1.9, 9.0, Vector3(sx * w, 4.5, 0), stone, Vector3(), 10)
		_cyl(2.1, 1.7, 0.7, Vector3(sx * w, 9.3, 0), stone.lightened(0.1), Vector3(), 10)
		_cyl(0.0, 2.2, 3.6, Vector3(sx * w, 11.4, 0), Color(0.85, 0.2, 0.25), Vector3(), 10)
		_cyl(0.05, 0.05, 1.6, Vector3(sx * w, 13.9, 0), Color.white, Vector3(), 4)
		_sway = 0.2
		_extrude([Vector2(0.0, 14.6), Vector2(0.0, 13.8), Vector2(1.3, 14.2)], 0.06, 0.01, Color(1.0, 0.85, 0.1), Vector3(sx * w, 0, 0))
		_sway = 0.0
	_box(Vector3(w * 2.0, 2.2, 1.6), Vector3(0, 8.3, 0), stone)
	for k in 7:
		_box(Vector3(1.1, 0.9, 1.6), Vector3((k - 3) * 2.3, 9.8, 0), stone.lightened(0.08))
	for k in 4:
		_sway = 0.1
		_extrude([Vector2(-0.8, 7.2), Vector2(0.8, 7.2), Vector2(0.8, 5.4), Vector2(0.0, 4.6), Vector2(-0.8, 5.4)], 0.08, 0.02,
				Color("ff3b3b") if k % 2 == 0 else Color("2e9bff"), Vector3((k - 1.5) * 3.4, 0, 0.9), Vector3(0, 90, 0))
	_sway = 0.0


func p_hill() -> void:
	var r := 35.0 + randf() * 25.0
	var h := 16.0 + randf() * 22.0
	_cyl(r * 0.3, r, h, Vector3(0, h * 0.5 - 1.0, 0), hill_col, Vector3(), 7)
	_cyl(0.0, r * 0.3, h * 0.22, Vector3(0, h * 1.11 - 1.0, 0), hill_col.lightened(0.12), Vector3(), 7)


func p_puff() -> void:      # nuvenzinha do ceu: sempre redonda (com poucos lados vira "cubo de gelo")
	_lod = 0
	var y := 34.0 + randf() * 14.0
	var wc := Color(1.0, 0.99, 1.0, 0.6)      # alfa < 1: brilha (branquinha, sem a sombra que deixava com cara de pedra)
	_ball(5.0, Vector3(0, y, 0), wc, 12, 7)
	_ball(3.6, Vector3(4.5, y - 0.8, 1.0), wc, 10, 6)
	_ball(3.2, Vector3(-4.2, y - 1.0, -0.6), Color(0.95, 0.97, 1.0, 0.6), 10, 6)


# ---------------------------------------------------- objetos de cenario
# ---------------------------------------------------- bichos vivos no ceu e no mar
# Cada tema tem os seus bichos (FAUNA, no topo de cada jogo). Sao poucos, 1 draw
# call cada, e so andam perto do jogador. As asas batem na GPU (shader): a CPU so
# move o bicho inteiro. UV.x = quanto a parte mexe, UV.y = jeito de mexer.
var fauna := []
var fauna_mat: ShaderMaterial
var _fa_meshes := {}
var fa_splash: CPUParticles
var fa_foam: MeshInstance
var fa_foam_t := 9.0
var fa_foam_sc := 1.0

# especie: tipo, escala, altura min/max, raio do giro min/max, giro (rad/s),
# avanco (m/s), distancia lateral min/max, sobe-e-desce
const FA_SPEC := {
	"gull": ["glide", 1.8, 7.0, 13.0, 7.0, 12.0, 0.55, 6.0, 10.0, 30.0, 1.0],
	"falcon": ["glide", 2.3, 9.0, 16.0, 9.0, 14.0, 0.42, 4.0, 8.0, 26.0, 1.2],
	"horus": ["escort", 6.5, 17.0, 17.0, 7.0, 7.0, 0.35, 0.0, 0.0, 0.0, 1.5],
	"eagle": ["glide", 2.6, 12.0, 20.0, 12.0, 18.0, 0.32, 3.0, 12.0, 34.0, 1.0],
	"pigeon": ["glide", 1.5, 5.0, 9.0, 5.0, 8.0, 0.8, 5.0, 8.0, 22.0, 0.6],
	"raven": ["glide", 2.0, 8.0, 15.0, 7.0, 11.0, 0.5, 4.0, 9.0, 28.0, 1.0],
	"crane": ["glide", 2.4, 10.0, 16.0, 10.0, 16.0, 0.35, 7.0, 10.0, 30.0, 0.8],
	"macaw": ["glide", 1.8, 7.0, 12.0, 6.0, 10.0, 0.65, 6.0, 8.0, 22.0, 1.0],
	"toucan": ["glide", 1.7, 6.0, 10.0, 5.0, 9.0, 0.7, 5.0, 8.0, 20.0, 1.0],
	"owl": ["glide", 2.0, 8.0, 14.0, 7.0, 11.0, 0.5, 4.0, 10.0, 26.0, 1.0],
	"dragon": ["glide", 4.2, 14.0, 22.0, 16.0, 24.0, 0.3, 5.0, 16.0, 40.0, 2.0],
	"ptero": ["glide", 3.0, 10.0, 18.0, 12.0, 18.0, 0.38, 5.0, 12.0, 34.0, 1.5],
	"cdragon": ["glide", 1.0, 9.0, 13.0, 18.0, 24.0, 0.3, 6.0, 14.0, 34.0, 1.5],
	"butterfly": ["glide", 2.4, 4.0, 9.0, 4.0, 7.0, 0.7, 4.0, 8.0, 20.0, 1.8],
	"lumo": ["glide", 2.4, 3.0, 8.0, 4.0, 7.0, 0.7, 4.0, 7.0, 18.0, 1.8],
	"drone": ["glide", 2.2, 7.0, 13.0, 6.0, 10.0, 0.6, 9.0, 8.0, 22.0, 1.4],
	"ufo": ["glide", 2.6, 14.0, 22.0, 12.0, 18.0, 0.45, 8.0, 14.0, 36.0, 2.0],
	"lanterns": ["rise", 1.0, -2.0, 6.0, 0.0, 0.0, 0.0, 1.3, 8.0, 30.0, 0.0],
	"whale": ["breach", 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 95.0, 16.0, 30.0, 0.0],
	"orca": ["breach", 0.55, 0.0, 0.0, 0.0, 0.0, 1.0, 62.0, 0.0, 4.0, 0.0],
	"pengjump": ["breach", 0.22, 0.0, 0.0, 0.0, 0.0, 2.0, 30.0, 2.5, 5.5, 0.0],
	"albatross": ["glide", 2.4, 8.0, 15.0, 9.0, 14.0, 0.4, 5.0, 8.0, 26.0, 1.0],
	"skyjelly": ["glide", 2.0, 6.0, 14.0, 5.0, 9.0, 0.22, 2.0, 8.0, 24.0, 2.5],
	"fish": ["glide", 1.6, 2.5, 7.0, 6.0, 10.0, 0.5, 5.0, 8.0, 22.0, 1.0],
	"turtle": ["glide", 2.2, 4.0, 10.0, 8.0, 12.0, 0.3, 3.0, 9.0, 26.0, 1.2],
	"mray": ["glide", 3.0, 6.0, 12.0, 10.0, 16.0, 0.28, 3.0, 10.0, 30.0, 1.5],
	"bubbles": ["rise", 1.0, -2.0, 4.0, 0.0, 0.0, 0.0, 2.5, 6.0, 24.0, 0.0],
	"kukulcan": ["glide", 1.0, 10.0, 16.0, 18.0, 26.0, 0.28, 6.0, 16.0, 36.0, 2.0],
	"quetzal": ["glide", 1.9, 8.0, 14.0, 7.0, 11.0, 0.55, 5.0, 8.0, 24.0, 1.0],
	"skywhale": ["glide", 1.0, 6.0, 18.0, 22.0, 30.0, 0.12, 4.0, 30.0, 52.0, 2.0],
	"goldbird": ["glide", 2.0, 8.0, 16.0, 8.0, 12.0, 0.45, 5.0, 10.0, 26.0, 1.2],
}

# contorno das asas (x para fora, z para tras), na escala de um passaro de 1 m
const FA_WINGS := {
	"long": [Vector2(0.12, -0.12), Vector2(0.5, -0.2), Vector2(0.92, -0.15), Vector2(1.25, 0.0), Vector2(0.92, 0.06), Vector2(0.55, 0.11), Vector2(0.12, 0.17)],
	"broad": [Vector2(0.12, -0.16), Vector2(0.5, -0.22), Vector2(0.85, -0.18), Vector2(1.06, -0.08), Vector2(1.14, 0.0), Vector2(1.0, 0.05),
			Vector2(1.06, 0.11), Vector2(0.9, 0.12), Vector2(0.93, 0.19), Vector2(0.78, 0.18), Vector2(0.78, 0.25), Vector2(0.6, 0.24), Vector2(0.32, 0.27), Vector2(0.12, 0.21)],
	"round": [Vector2(0.12, -0.14), Vector2(0.45, -0.2), Vector2(0.75, -0.13), Vector2(0.86, 0.02), Vector2(0.72, 0.16), Vector2(0.42, 0.21), Vector2(0.12, 0.18)],
	"bat": [Vector2(0.2, -0.25), Vector2(0.75, -0.5), Vector2(1.5, -0.62), Vector2(2.0, -0.45), Vector2(1.62, -0.12), Vector2(1.78, 0.12),
			Vector2(1.25, 0.08), Vector2(1.15, 0.36), Vector2(0.68, 0.22), Vector2(0.2, 0.3)],
}


func _fauna_mat_make(gcode: String) -> void:
	var deform := """void vertex() {
	if (UV.x > 0.001) {
		float ph = WORLD_MATRIX[3].x * 0.37 + WORLD_MATRIX[3].z * 0.23;
		if (UV.y < 1.5) {      // asa batendo: angulo cresce do ombro para a ponta; bate um pouco e plana
			float fl = sin(TIME * (3.0 + UV.y * 16.0) + ph) * (0.3 + 0.7 * smoothstep(-0.4, 0.4, sin(TIME * 0.45 + ph)));
			VERTEX.y += fl * UV.x * abs(VERTEX.x) * 0.75;
			VERTEX.x *= 1.0 - UV.x * fl * fl * 0.14;
		} else if (UV.y < 2.5) {      // corpo de serpente ondulando (dragao chines)
			VERTEX.y += sin(TIME * 2.6 + VERTEX.z * 0.42 + ph) * UV.x;
			VERTEX.x += cos(TIME * 1.8 + VERTEX.z * 0.28 + ph) * UV.x * 0.7;
		} else if (UV.y < 3.5) {      // cauda da baleia
			VERTEX.y += sin(TIME * 3.2 + ph) * UV.x * max(VERTEX.z - 3.0, 0.0) * 0.16;
		} else {      // tentaculos pendurados
			float hang = max(-VERTEX.y, 0.0);
			VERTEX.x += sin(TIME * 2.0 + VERTEX.y * 1.6 + ph) * UV.x * hang * 0.22;
			VERTEX.z += cos(TIME * 1.7 + VERTEX.y * 1.3 + ph) * UV.x * hang * 0.18;
		}
	}
"""
	var fs := Shader.new()
	fs.code = gcode.replace("varying float skin;", "varying float skin;\nvarying vec3 glow;") \
			.replace("void vertex() {\n", deform) \
			.replace("skin = 0.0;", "skin = 0.0;\n\tglow = COLOR.rgb * clamp((0.45 - COLOR.a) * 3.0, 0.0, 1.0);") \
			.replace("* skin;", "* skin + glow;")
	fauna_mat = ShaderMaterial.new()
	fauna_mat.shader = fs
	fauna_mat.set_shader_param("reflexo", gmat.get_shader_param("reflexo"))


func _fa_mesh(nm: String) -> Mesh:
	if not _fa_meshes.has(nm):
		_begin()
		_hq = 1
		call("fa_" + nm)
		_sway = 0.0
		_wat = 0.0
		_fa_meshes[nm] = _done()
	return _fa_meshes[nm]


# cor ao longo da asa: da raiz (f = 0) ate a ponta (f = 1)
func _wing_col(cols: Array, f: float) -> Color:
	if cols.size() == 1:
		return cols[0]
	var k: float = f * (cols.size() - 1)
	var i: int = int(min(floor(k), cols.size() - 2))
	var a: Color = cols[i]
	var b: Color = cols[i + 1]
	return a.linear_interpolate(b, smoothstep(0.0, 1.0, k - i))


# asa, cauda ou nadadeira: contorno em x/z, abaulada por cima (perfil de asa),
# mais grossa na raiz e fina na ponta, levantada em V
func _wing(pts: Array, thick: float, cols: Array, sx := 1.0, dih := 0.1, y0 := 0.0) -> void:
	var t := _local(Vector3(), Vector3())
	var n: int = pts.size()
	var xmax := 0.001
	var c := Vector2()
	for p in pts:
		var q: Vector2 = p
		xmax = max(xmax, abs(q.x))
		c += q
	c /= float(n)
	var up: Vector3 = t.basis.xform(Vector3.UP).normalized()
	var outs := []      # normal para fora em cada ponto do contorno
	for i in n:
		var a: Vector2 = pts[(i + n - 1) % n]
		var b: Vector2 = pts[(i + 1) % n]
		var e: Vector2 = b - a
		var o2 := Vector2(e.y, -e.x).normalized()
		if o2.dot(pts[i] - c) < 0.0:
			o2 = -o2
		outs.append(t.basis.xform(Vector3(o2.x * sx, 0.0, o2.y)).normalized())
	var top_o := []
	var bot_o := []
	var top_i := []
	var col_o := []
	var col_i := []
	for i in n:
		var q: Vector2 = pts[i]
		var qi: Vector2 = c + (q - c) * 0.55
		var f: float = clamp(abs(q.x) / xmax, 0.0, 1.0)
		var fi: float = clamp(abs(qi.x) / xmax, 0.0, 1.0)
		var h: float = thick * (1.0 - 0.7 * f) * 0.3
		var hi: float = thick * (1.0 - 0.6 * fi) * 0.75
		top_o.append(t.xform(Vector3(q.x * sx, y0 + abs(q.x) * dih + h, q.y)))
		bot_o.append(t.xform(Vector3(q.x * sx, y0 + abs(q.x) * dih - h, q.y)))
		top_i.append(t.xform(Vector3(qi.x * sx, y0 + abs(qi.x) * dih + hi, qi.y)))
		col_o.append(_wing_col(cols, f))
		col_i.append(_wing_col(cols, fi))
	var fc: float = clamp(abs(c.x) / xmax, 0.0, 1.0)
	var tc: Vector3 = t.xform(Vector3(c.x * sx, y0 + abs(c.x) * dih + thick * (1.0 - 0.6 * fc) * 0.85, c.y))
	var bc: Vector3 = t.xform(Vector3(c.x * sx, y0 + abs(c.x) * dih - thick * 0.15, c.y))
	var cc: Color = _wing_col(cols, fc)
	for i in n:
		var j: int = (i + 1) % n
		var ni: Vector3 = (up + outs[i] * 0.25).normalized()
		var nj: Vector3 = (up + outs[j] * 0.25).normalized()
		var mi: Vector3 = (up + outs[i] * 0.8).normalized()
		var mj: Vector3 = (up + outs[j] * 0.8).normalized()
		_tri_s(tc, top_i[i], top_i[j], up, ni, nj, cc, col_i[i], col_i[j])
		_tri_s(top_i[i], top_o[i], top_o[j], ni, mi, mj, col_i[i], col_o[i], col_o[j])
		_tri_s(top_i[i], top_o[j], top_i[j], ni, mj, nj, col_i[i], col_o[j], col_i[j])
		_tri_s(bc, bot_o[i], bot_o[j], -up, (outs[i] - up).normalized(), (outs[j] - up).normalized(), cc.darkened(0.1), col_o[i].darkened(0.1), col_o[j].darkened(0.1))
		_tri_s(top_o[i], top_o[j], bot_o[j], outs[i], outs[j], outs[j], col_o[i], col_o[j], col_o[j])
		_tri_s(top_o[i], bot_o[j], bot_o[i], outs[i], outs[j], outs[i], col_o[i], col_o[j], col_o[i])


# passaro de desenho animado: corpo, cabeca com olhos grandes, bico, cauda e asas
func _fa_bird(o: Dictionary) -> Vector3:
	var body: Color = o.body
	var belly: Color = o.get("belly", body)
	var head: Color = o.get("head", body)
	var beak: Color = o.get("beak", Color(1.0, 0.75, 0.15))
	var span: float = o.get("span", 1.0)
	var bw: float = o.get("bw", 1.0)
	var neck: float = o.get("neck", 0.0)
	_ell(Vector3(0.17 * bw, 0.16 * bw, 0.44), Vector3(), body, 12, 8)
	_ell(Vector3(0.15 * bw, 0.12 * bw, 0.36), Vector3(0, -0.05, -0.04), belly, 10, 6)
	var hp := Vector3(0, 0.08, -0.46 - neck)
	if neck > 0.0:
		_tube([Vector3(0, 0.03, -0.32), Vector3(0, 0.07, -0.32 - neck * 0.55), hp], [0.075, 0.055, 0.05], o.get("neckc", head), 8)
	var hr: float = o.get("hr", 0.13)
	_ball(hr, hp, head, 12, 8)
	var bl: float = o.get("beakl", 0.15)
	_cyl(0.0, o.get("beakr", 0.045), bl, hp + Vector3(0, -0.015, -hr - bl * 0.38), beak, Vector3(-90, 0, 0), 8)
	for sx in [-1.0, 1.0]:
		var ep: Vector3 = hp + Vector3(sx * hr * 0.6, hr * 0.3, -hr * 0.6)
		_ball(hr * 0.36, ep, Color.white, 8, 6)
		_ball(hr * 0.22, ep + Vector3(sx * hr * 0.06, 0.0, -hr * 0.2), Color(0.04, 0.04, 0.07), 8, 5)
		_ball(hr * 0.07, ep + Vector3(sx * hr * 0.04, hr * 0.12, -hr * 0.36), Color.white, 4, 3)
	var tl: float = o.get("tail", 0.3)
	var tc: Array = o.get("tailc", [body])
	for sx in [-1.0, 1.0]:
		_wing([Vector2(0.0, 0.28), Vector2(0.09, 0.3), Vector2(0.17, 0.3 + tl), Vector2(0.06, 0.3 + tl * 0.94), Vector2(0.0, 0.3 + tl * 0.86)], 0.04, tc, sx, 0.0, 0.02)
	_sway = 1.0
	_wat = o.get("flap", 0.5)
	var pts := []
	for p in FA_WINGS[o.get("wing", "long")]:
		var q: Vector2 = p
		pts.append(q * span)
	for sx in [-1.0, 1.0]:
		_wing(pts, o.get("wthick", 0.09), o.wcols, sx, 0.1, 0.06)
	_sway = 0.0
	_wat = 0.0
	return hp


func fa_gull() -> void:
	var hp := _fa_bird({"body": Color(0.97, 0.97, 1.0), "beak": Color(1.0, 0.82, 0.2), "flap": 0.55, "wing": "long", "span": 1.1,
			"wcols": [Color(0.72, 0.76, 0.84), Color(0.72, 0.76, 0.84), Color(0.66, 0.7, 0.78), Color(0.1, 0.1, 0.14)]})
	_ball(0.02, hp + Vector3(0, -0.04, -0.25), Color(0.95, 0.2, 0.15), 4, 3)


func fa_falcon() -> void:
	var hp := _fa_bird({"body": Color(0.42, 0.3, 0.2), "belly": Color(0.98, 0.9, 0.72), "head": Color(0.3, 0.24, 0.2), "beak": Color(1.0, 0.8, 0.2),
			"flap": 0.35, "wing": "broad", "span": 1.0, "tail": 0.34, "tailc": [Color(0.42, 0.3, 0.2), Color(0.25, 0.17, 0.1)],
			"wcols": [Color(0.5, 0.36, 0.22), Color(0.44, 0.3, 0.18), Color(0.25, 0.16, 0.1)]})
	# a "lagrima" escura embaixo do olho: o desenho que virou o Olho de Horus
	for sx in [-1.0, 1.0]:
		_ell(Vector3(0.025, 0.07, 0.02), hp + Vector3(sx * 0.1, -0.04, -0.07), Color(0.12, 0.08, 0.06), 6, 4, Vector3(0, 0, sx * 12))


func fa_horus() -> void:
	var gold := Color(1.0, 0.78, 0.22)
	var glow := Color(1.0, 0.86, 0.35, 0.18)
	var hp := _fa_bird({"body": Color(0.95, 0.66, 0.18), "belly": Color(1.0, 0.92, 0.6), "head": Color(0.2, 0.38, 0.72), "beak": gold,
			"flap": 0.12, "wing": "broad", "span": 1.15, "tail": 0.38, "tailc": [gold, glow],
			"wcols": [gold, Color(0.25, 0.45, 0.85), gold, Color(1.0, 0.86, 0.4), glow]})
	for sx in [-1.0, 1.0]:      # o Olho de Horus pintado no rosto
		_ell(Vector3(0.022, 0.08, 0.02), hp + Vector3(sx * 0.1, -0.05, -0.07), Color(0.05, 0.05, 0.1), 6, 4, Vector3(0, 0, sx * 12))
		_tube([hp + Vector3(sx * 0.07, 0.07, -0.1), hp + Vector3(sx * 0.13, 0.05, -0.02), hp + Vector3(sx * 0.15, 0.03, 0.06)], 0.012, Color(0.05, 0.05, 0.1), 5)
	# o disco do sol sobre a cabeca, com a serpente dourada na frente
	var sp: Vector3 = hp + Vector3(0, 0.3, 0.06)
	_cyl(0.2, 0.2, 0.05, sp, Color(1.0, 0.36, 0.12, 0.12), Vector3(90, 0, 0), 16)
	_torus(0.2, 0.025, sp, gold, gold)
	_tube([sp + Vector3(0, -0.2, -0.04), sp + Vector3(0, -0.08, -0.07), sp + Vector3(0, 0.02, -0.06)], [0.022, 0.018, 0.026], gold, 6)


func fa_eagle() -> void:
	_fa_bird({"body": Color(0.32, 0.2, 0.12), "belly": Color(0.38, 0.24, 0.14), "head": Color(0.98, 0.98, 0.96), "beak": Color(1.0, 0.78, 0.1),
			"flap": 0.28, "wing": "broad", "span": 1.2, "tail": 0.3, "tailc": [Color.white], "beakl": 0.18, "beakr": 0.055,
			"wcols": [Color(0.38, 0.24, 0.14), Color(0.3, 0.19, 0.11), Color(0.18, 0.11, 0.07)]})


func fa_pigeon() -> void:
	var hp := _fa_bird({"body": Color(0.6, 0.63, 0.72), "belly": Color(0.7, 0.72, 0.8), "head": Color(0.5, 0.53, 0.64), "beak": Color(0.35, 0.3, 0.3),
			"flap": 0.75, "wing": "round", "span": 1.0, "bw": 1.1, "beakl": 0.1, "beakr": 0.03, "tailc": [Color(0.5, 0.53, 0.62), Color(0.2, 0.2, 0.26)],
			"wcols": [Color(0.66, 0.68, 0.76), Color(0.42, 0.44, 0.52), Color(0.3, 0.3, 0.38)]})
	_torus(0.12, 0.035, hp + Vector3(0, -0.08, 0.06), Color(0.3, 0.7, 0.55), Color(0.62, 0.35, 0.72))


func fa_raven() -> void:
	_fa_bird({"body": Color(0.1, 0.11, 0.18), "head": Color(0.12, 0.13, 0.22), "beak": Color(0.16, 0.16, 0.2), "flap": 0.45, "wing": "broad",
			"span": 1.0, "beakl": 0.17, "beakr": 0.05, "tail": 0.32, "tailc": [Color(0.1, 0.11, 0.18)],
			"wcols": [Color(0.12, 0.13, 0.24), Color(0.08, 0.09, 0.16)]})


func fa_crane() -> void:
	var hp := _fa_bird({"body": Color(0.97, 0.97, 1.0), "head": Color(0.97, 0.97, 1.0), "neckc": Color(0.1, 0.1, 0.12), "beak": Color(0.95, 0.85, 0.4),
			"neck": 0.38, "hr": 0.1, "beakl": 0.22, "beakr": 0.035, "flap": 0.25, "wing": "broad", "span": 1.3, "tail": 0.2,
			"tailc": [Color(0.1, 0.1, 0.12)], "wcols": [Color.white, Color.white, Color(0.97, 0.97, 1.0), Color(0.08, 0.08, 0.1)]})
	_ell(Vector3(0.06, 0.03, 0.06), hp + Vector3(0, 0.09, 0.0), Color(0.95, 0.12, 0.15), 8, 4)      # a coroa vermelha do grou
	for sx in [-1.0, 1.0]:      # pernas compridas esticadas para tras
		_tube([Vector3(sx * 0.06, -0.08, 0.2), Vector3(sx * 0.07, -0.12, 0.55), Vector3(sx * 0.07, -0.13, 0.85)], 0.02, Color(0.15, 0.15, 0.18), 5)


func fa_macaw() -> void:
	var hp := _fa_bird({"body": Color(0.92, 0.1, 0.12), "head": Color(0.95, 0.12, 0.12), "beak": Color(0.95, 0.92, 0.85), "beakl": 0.12, "beakr": 0.06,
			"flap": 0.6, "wing": "round", "span": 1.15, "tail": 0.7, "tailc": [Color(0.95, 0.12, 0.12), Color(0.15, 0.4, 0.95)],
			"wcols": [Color(0.95, 0.14, 0.12), Color(1.0, 0.85, 0.1), Color(0.1, 0.5, 1.0), Color(0.12, 0.3, 0.9)]})
	for sx in [-1.0, 1.0]:
		_ell(Vector3(0.03, 0.06, 0.05), hp + Vector3(sx * 0.1, -0.02, -0.06), Color.white, 6, 4)


func fa_toucan() -> void:
	var hp := _fa_bird({"body": Color(0.08, 0.08, 0.1), "belly": Color(0.08, 0.08, 0.1), "head": Color(0.08, 0.08, 0.1), "beak": Color(1.0, 0.55, 0.05),
			"beakl": 0.34, "beakr": 0.08, "flap": 0.65, "wing": "round", "span": 0.95, "tailc": [Color(0.08, 0.08, 0.1)],
			"wcols": [Color(0.1, 0.1, 0.13), Color(0.06, 0.06, 0.08)]})
	_ell(Vector3(0.1, 0.09, 0.06), hp + Vector3(0, -0.07, -0.02), Color(1.0, 0.96, 0.75), 8, 5)
	_ell(Vector3(0.05, 0.04, 0.12), hp + Vector3(0, 0.03, -0.3), Color(1.0, 0.85, 0.1), 6, 4)


func fa_owl() -> void:
	var hp := _fa_bird({"body": Color(0.98, 0.98, 1.0), "head": Color(0.98, 0.98, 1.0), "beak": Color(0.3, 0.3, 0.32), "beakl": 0.06, "beakr": 0.03,
			"hr": 0.17, "bw": 1.25, "flap": 0.35, "wing": "round", "span": 1.25, "tail": 0.2,
			"wcols": [Color(0.98, 0.98, 1.0), Color(0.9, 0.9, 0.94), Color(0.75, 0.75, 0.8)]})
	for k in 6:      # pintinhas pretas da coruja da neve
		_ball(0.025, Vector3((k % 3 - 1) * 0.08, 0.15, -0.1 + (k / 3) * 0.16), Color(0.15, 0.15, 0.18), 4, 3)
	for sx in [-1.0, 1.0]:
		_ball(0.05, hp + Vector3(sx * 0.1, 0.05, -0.12), Color(1.0, 0.8, 0.1), 6, 4)


# dragaozinho amigo dos castelos
func fa_dragon() -> void:
	var g := Color(0.2, 0.72, 0.35)
	var belly := Color(1.0, 0.85, 0.4)
	_ell(Vector3(0.34, 0.32, 0.8), Vector3(), g, 12, 8)
	_ell(Vector3(0.28, 0.24, 0.7), Vector3(0, -0.1, -0.05), belly, 10, 6)
	_tube([Vector3(0, 0.1, -0.6), Vector3(0, 0.3, -0.95), Vector3(0, 0.36, -1.15)], [0.18, 0.15, 0.14], g, 10)
	var hp := Vector3(0, 0.42, -1.3)
	_ell(Vector3(0.26, 0.24, 0.3), hp, g, 12, 8)
	_ell(Vector3(0.18, 0.13, 0.2), hp + Vector3(0, -0.07, -0.26), g.lightened(0.15), 10, 6)
	for sx in [-1.0, 1.0]:
		_ball(0.035, hp + Vector3(sx * 0.07, -0.02, -0.45), Color(0.1, 0.25, 0.12), 4, 3)
		var ep: Vector3 = hp + Vector3(sx * 0.15, 0.1, -0.15)
		_ball(0.1, ep, Color.white, 8, 6)
		_ball(0.06, ep + Vector3(sx * 0.02, 0.0, -0.06), Color(0.05, 0.05, 0.08), 8, 5)
		_ball(0.02, ep + Vector3(sx * 0.01, 0.04, -0.1), Color.white, 4, 3)
		_cyl(0.0, 0.05, 0.22, hp + Vector3(sx * 0.12, 0.27, 0.08), Color(1.0, 0.95, 0.75), Vector3(-35, 0, sx * -15), 6)
	for k in 6:      # espinhos nas costas
		_cyl(0.0, 0.07, 0.16, Vector3(0, 0.33 - k * 0.02, -0.5 + k * 0.28), Color(1.0, 0.55, 0.15), Vector3(25, 0, 0), 5)
	_tube([Vector3(0, 0.0, 0.7), Vector3(0, 0.1, 1.2), Vector3(0, 0.0, 1.7), Vector3(0, 0.15, 2.2)], [0.2, 0.13, 0.08, 0.05], g, 8)
	_extrude([Vector2(2.15, 0.15), Vector2(2.35, 0.32), Vector2(2.6, 0.15), Vector2(2.35, -0.02)], 0.05, 0.0, Color(1.0, 0.55, 0.15))
	_sway = 1.0
	_wat = 0.2
	for sx in [-1.0, 1.0]:
		_wing(FA_WINGS.bat, 0.06, [Color(0.85, 0.25, 0.35), Color(0.95, 0.4, 0.45), Color(1.0, 0.6, 0.5)], sx, 0.12, 0.2)
	_sway = 0.0
	_wat = 0.0


func fa_ptero() -> void:
	var c := Color(0.92, 0.55, 0.25)
	_ell(Vector3(0.22, 0.2, 0.5), Vector3(), c, 12, 8)
	_ell(Vector3(0.18, 0.15, 0.4), Vector3(0, -0.06, -0.04), Color(1.0, 0.86, 0.6), 10, 6)
	var hp := Vector3(0, 0.12, -0.62)
	_ell(Vector3(0.16, 0.16, 0.22), hp, c, 12, 8)
	_cyl(0.0, 0.08, 0.6, hp + Vector3(0, -0.04, -0.4), Color(1.0, 0.8, 0.35), Vector3(-90, 0, 0), 8)
	_extrude([Vector2(0.05, 0.05), Vector2(0.5, 0.3), Vector2(0.55, 0.22), Vector2(0.2, -0.02)], 0.06, 0.0, Color(0.95, 0.3, 0.2), hp)
	for sx in [-1.0, 1.0]:
		var ep: Vector3 = hp + Vector3(sx * 0.11, 0.06, -0.08)
		_ball(0.06, ep, Color.white, 8, 6)
		_ball(0.035, ep + Vector3(sx * 0.015, 0.0, -0.04), Color(0.05, 0.05, 0.08), 6, 4)
	_tube([Vector3(0, 0, 0.45), Vector3(0, 0.02, 0.8)], [0.06, 0.02], c, 6)
	_sway = 1.0
	_wat = 0.2
	for sx in [-1.0, 1.0]:
		_wing(FA_WINGS.bat, 0.05, [Color(0.9, 0.5, 0.25), Color(0.98, 0.72, 0.42)], sx, 0.08, 0.05)
	_sway = 0.0
	_wat = 0.0


# dragao chines: corpo longo que ondula no ar (o shader faz a onda)
func fa_cdragon() -> void:
	_fa_serpent(Color(0.92, 0.12, 0.12), Color(1.0, 0.8, 0.2), Color(1.0, 0.8, 0.2), Color(0.15, 0.8, 0.6), false)


func _fa_butterfly(c1: Color, c2: Color, c3: Color) -> void:
	_ell(Vector3(0.04, 0.04, 0.3), Vector3(), Color(0.15, 0.1, 0.2), 8, 5)
	_ball(0.06, Vector3(0, 0.02, -0.32), Color(0.15, 0.1, 0.2), 8, 5)
	for sx in [-1.0, 1.0]:
		_tube([Vector3(sx * 0.02, 0.06, -0.36), Vector3(sx * 0.08, 0.2, -0.5), Vector3(sx * 0.14, 0.26, -0.56)], 0.008, Color(0.15, 0.1, 0.2), 4)
		_ball(0.025, Vector3(sx * 0.14, 0.26, -0.56), c3, 4, 3)
	_sway = 1.0
	_wat = 1.0
	for sx in [-1.0, 1.0]:
		_wing([Vector2(0.03, -0.05), Vector2(0.28, -0.4), Vector2(0.62, -0.36), Vector2(0.6, -0.06), Vector2(0.03, 0.02)], 0.03, [c1, c2, c3], sx, 0.05, 0.02)
		_wing([Vector2(0.03, 0.02), Vector2(0.46, 0.08), Vector2(0.42, 0.38), Vector2(0.16, 0.36), Vector2(0.03, 0.12)], 0.03, [c2, c1, c3], sx, 0.05, 0.0)
		_ball(0.07, Vector3(sx * 0.4, 0.06, -0.22), Color.white, 6, 3)
	_sway = 0.0
	_wat = 0.0


func fa_butterfly() -> void:
	_fa_butterfly(Color(1.0, 0.45, 0.75), Color(0.55, 0.75, 1.0), Color(1.0, 0.9, 0.3))


func fa_lumo() -> void:
	_fa_butterfly(Color(0.3, 1.0, 0.85, 0.3), Color(0.5, 0.7, 1.0, 0.2), Color(1.0, 1.0, 0.6, 0.1))


func fa_drone() -> void:
	_ell(Vector3(0.4, 0.15, 0.5), Vector3(), Color(0.15, 0.15, 0.22), 12, 6)
	_ell(Vector3(0.25, 0.1, 0.3), Vector3(0, 0.1, -0.05), Color(0.0, 0.9, 1.0, 0.15), 10, 5)
	_ball(0.07, Vector3(0, -0.02, -0.48), Color(1.0, 0.2, 0.6, 0.1), 6, 4)
	for k in 4:
		var a: float = PI * 0.25 + k * PI * 0.5
		var tip := Vector3(cos(a) * 0.75, 0.05, sin(a) * 0.75)
		_tube([Vector3(cos(a) * 0.25, 0.0, sin(a) * 0.25), tip], 0.04, Color(0.25, 0.25, 0.32), 6)
		_xf_push(tip + Vector3(0, 0.05, 0), Vector3(90, 0, 0))
		_torus(0.3, 0.03, Vector3(), Color(0.7, 0.2, 1.0, 0.12), Color(0.0, 0.9, 1.0, 0.12))
		_cyl(0.28, 0.28, 0.01, Vector3(), Color(0.6, 0.85, 1.0, 0.35), Vector3(90, 0, 0), 12)
		_xf_pop()


func fa_ufo() -> void:
	_ell(Vector3(1.5, 0.28, 1.5), Vector3(), Color(0.78, 0.8, 0.88), 20, 8)
	_ell(Vector3(1.1, 0.12, 1.1), Vector3(0, -0.2, 0), Color(0.4, 0.42, 0.52), 16, 4)
	_ball(0.6, Vector3(0, 0.3, 0), Color(0.45, 0.9, 1.0, 0.35), 14, 8)
	_ball(0.26, Vector3(0, 0.32, 0), Color(0.4, 0.95, 0.4), 10, 6)      # o ET la dentro
	for sx in [-1.0, 1.0]:
		_ell(Vector3(0.08, 0.11, 0.05), Vector3(sx * 0.1, 0.36, -0.22), Color(0.05, 0.05, 0.08), 6, 4, Vector3(0, 0, sx * -20))
		_tube([Vector3(sx * 0.12, 0.52, 0), Vector3(sx * 0.2, 0.75, 0.0)], 0.02, Color(0.4, 0.95, 0.4), 4)
		_ball(0.05, Vector3(sx * 0.2, 0.77, 0.0), Color(1.0, 0.9, 0.2, 0.1), 4, 3)
	var cols := [Color(1.0, 0.3, 0.3, 0.1), Color(1.0, 0.9, 0.2, 0.1), Color(0.3, 1.0, 0.5, 0.1), Color(0.3, 0.7, 1.0, 0.1)]
	for k in 12:
		var a: float = k * TAU / 12.0
		_ball(0.1, Vector3(cos(a) * 1.35, 0.0, sin(a) * 1.35), cols[k % 4], 6, 4)


func fa_lanterns() -> void:
	for k in 7:
		var p := Vector3(sin(k * 12.9) * 4.0, fmod(k * 2.7, 7.0), cos(k * 7.3) * 4.0)
		var s: float = 0.85 + fmod(k * 0.37, 0.4)
		_cyl(0.32 * s, 0.25 * s, 0.6 * s, p, Color(1.0, 0.5, 0.2, 0.2), Vector3(), 10)
		_cyl(0.33 * s, 0.33 * s, 0.05, p + Vector3(0, 0.3 * s, 0), Color(0.7, 0.15, 0.1), Vector3(), 10)
		_cyl(0.18 * s, 0.18 * s, 0.05, p + Vector3(0, -0.3 * s, 0), Color(0.7, 0.15, 0.1), Vector3(), 8)
		_ball(0.1 * s, p + Vector3(0, -0.24 * s, 0), Color(1.0, 0.95, 0.5, 0.05), 6, 4)


func fa_whale() -> void:
	_fa_whale(Color(0.2, 0.36, 0.62), Color(0.92, 0.96, 1.0))


# ---- mais bichos: Planeta Cristal, Fundo do Mar, ceus misticos e Polo Norte
func fa_skyjelly() -> void:
	var c := Color(1.0, 0.5, 0.95, 0.3)
	_ell(Vector3(1.0, 0.72, 1.0), Vector3(), c, 14, 8)
	_ell(Vector3(0.8, 0.3, 0.8), Vector3(0, -0.35, 0), Color(0.6, 0.85, 1.0, 0.2), 12, 4)
	for k in 10:      # babadinho na borda
		var a: float = k * TAU / 10.0
		_ball(0.18, Vector3(cos(a) * 0.92, -0.25, sin(a) * 0.92), Color(0.75, 0.6, 1.0, 0.25), 6, 4)
	for sx in [-1.0, 1.0]:
		_ball(0.14, Vector3(sx * 0.3, 0.15, -0.88), Color.white, 8, 5)
		_ball(0.08, Vector3(sx * 0.3, 0.15, -1.0), Color(0.05, 0.05, 0.1), 6, 4)
	_tube([Vector3(-0.18, -0.08, -0.93), Vector3(0, -0.16, -0.97), Vector3(0.18, -0.08, -0.93)], 0.025, Color(0.5, 0.1, 0.3), 4)
	_sway = 1.0
	_wat = 4.0
	for k in 8:      # tentaculos que ondulam (shader)
		var a: float = k * TAU / 8.0 + 0.3
		var r: float = 0.55 if k % 2 == 0 else 0.35
		_tube([Vector3(cos(a) * r, -0.3, sin(a) * r), Vector3(cos(a) * r * 1.1, -1.3, sin(a) * r * 1.1), Vector3(cos(a) * r, -2.4 - (k % 3) * 0.4, sin(a) * r)],
				[0.07, 0.05, 0.02], Color(0.6, 0.9, 1.0, 0.25) if k % 2 == 0 else Color(1.0, 0.6, 0.95, 0.25), 5)
	_sway = 0.0
	_wat = 0.0


func _fa_fish1(p: Vector3, s: float, body: Color, fin: Color, stripes: bool) -> void:
	_xf_push(p, Vector3())
	_ell(Vector3(0.12, 0.17, 0.32) * s, Vector3(), body, 10, 6)
	if stripes:
		for z in [-0.12, 0.08]:
			_ell(Vector3(0.125, 0.165, 0.04) * s, Vector3(0, 0, z * s), Color.white, 10, 4)
	_xf_push(Vector3(0, 0, 0.3 * s), Vector3(0, 0, 90))
	_wing([Vector2(0.0, 0.0), Vector2(0.18, 0.14), Vector2(0.2, 0.24), Vector2(0.0, 0.12), Vector2(-0.2, 0.24), Vector2(-0.18, 0.14)].duplicate(), 0.03 * s, [fin], 1.0, 0.0, 0.0)
	_xf_pop()
	for sx in [-1.0, 1.0]:
		_ball(0.05 * s, Vector3(sx * 0.09 * s, 0.04 * s, -0.2 * s), Color.white, 6, 4)
		_ball(0.03 * s, Vector3(sx * 0.11 * s, 0.04 * s, -0.22 * s), Color(0.05, 0.05, 0.08), 5, 3)
	_xf_pop()


func fa_fish() -> void:
	_sway = 0.06
	_wat = 2.0
	var kinds := [[Color(1.0, 0.5, 0.1), Color(1.0, 0.4, 0.05), true], [Color(0.15, 0.45, 1.0), Color(1.0, 0.85, 0.1), false], [Color(1.0, 0.85, 0.15), Color(1.0, 0.7, 0.1), false]]
	for k in 7:
		var kd: Array = kinds[k % 3]
		_fa_fish1(Vector3(sin(k * 2.4) * 1.1, cos(k * 1.7) * 0.5, -0.9 + k * 0.32), 1.6, kd[0], kd[1], kd[2])
	_sway = 0.0
	_wat = 0.0


func fa_turtle() -> void:
	var shell := Color(0.35, 0.55, 0.3)
	_ell(Vector3(0.55, 0.24, 0.7), Vector3(), shell, 14, 6)
	_ell(Vector3(0.5, 0.12, 0.62), Vector3(0, -0.1, 0), Color(0.95, 0.85, 0.55), 12, 4)
	for k in 7:      # placas do casco
		var p := Vector3((k % 3 - 1) * 0.28, 0.16, -0.3 + (k / 3) * 0.3)
		_ell(Vector3(0.15, 0.06, 0.13), p + Vector3(0, 0.06 - abs(p.x) * 0.3, 0), shell.lightened(0.2), 6, 3)
	var hp := Vector3(0, 0.05, -0.85)
	_ell(Vector3(0.22, 0.18, 0.25), hp, Color(0.55, 0.75, 0.45), 10, 6)
	for sx in [-1.0, 1.0]:
		_ball(0.07, hp + Vector3(sx * 0.13, 0.07, -0.1), Color.white, 6, 4)
		_ball(0.04, hp + Vector3(sx * 0.15, 0.07, -0.14), Color(0.05, 0.05, 0.08), 5, 3)
	_tube([hp + Vector3(-0.08, -0.06, -0.22), hp + Vector3(0, -0.09, -0.24), hp + Vector3(0.08, -0.06, -0.22)], 0.015, Color(0.2, 0.3, 0.15), 4)
	_sway = 1.0
	_wat = 0.15
	for sx in [-1.0, 1.0]:
		_wing([Vector2(0.35, -0.4), Vector2(0.8, -0.5), Vector2(1.25, -0.28), Vector2(1.2, -0.12), Vector2(0.7, -0.18), Vector2(0.35, -0.12)], 0.08, [Color(0.55, 0.75, 0.45)], sx, 0.0, 0.0)
		_wing([Vector2(0.3, 0.45), Vector2(0.55, 0.55), Vector2(0.55, 0.72), Vector2(0.3, 0.68)], 0.06, [Color(0.55, 0.75, 0.45)], sx, 0.0, 0.0)
	_sway = 0.0
	_wat = 0.0


func fa_mray() -> void:
	var top := Color(0.15, 0.2, 0.38)
	_ell(Vector3(0.42, 0.18, 0.75), Vector3(), top, 12, 6)
	_ell(Vector3(0.38, 0.1, 0.65), Vector3(0, -0.08, 0), Color(0.95, 0.96, 1.0), 10, 4)
	for sx in [-1.0, 1.0]:
		_ell(Vector3(0.06, 0.06, 0.25), Vector3(sx * 0.3, 0.0, -0.8), top, 6, 4, Vector3(0, sx * -15, 0))
		_ball(0.07, Vector3(sx * 0.36, 0.08, -0.5), Color.white, 6, 4)
		_ball(0.04, Vector3(sx * 0.4, 0.08, -0.53), Color(0.05, 0.05, 0.08), 5, 3)
	_tube([Vector3(0, 0, 0.7), Vector3(0, 0.05, 1.4), Vector3(0, 0.0, 2.1)], [0.05, 0.03, 0.01], top, 5)
	_sway = 1.0
	_wat = 0.1
	for sx in [-1.0, 1.0]:
		_wing([Vector2(0.2, -0.75), Vector2(0.7, -0.45), Vector2(1.9, 0.12), Vector2(1.6, 0.22), Vector2(0.8, 0.38), Vector2(0.2, 0.62)], 0.22, [top, top.lightened(0.15), Color(0.3, 0.4, 0.7)], sx, 0.04, 0.0)
	_sway = 0.0
	_wat = 0.0


func fa_bubbles() -> void:
	for k in 14:
		var p := Vector3(sin(k * 3.7) * 1.6, k * 0.55, cos(k * 2.3) * 1.6)
		var r: float = 0.15 + fmod(k * 0.37, 0.35)
		_ball(r, p, Color(0.75, 0.95, 1.0, 0.4), 8, 5)
		_ball(r * 0.25, p + Vector3(-r * 0.4, r * 0.45, -r * 0.6), Color.white, 4, 3)


# serpente longa que ondula (o shader faz a onda): dragao ou serpente emplumada
func _fa_serpent(body: Color, belly: Color, band: Color, mane: Color, feathers: bool) -> void:
	_sway = 0.7
	_wat = 2.0
	var pts := []
	var rr := []
	for k in 9:
		pts.append(Vector3(0, sin(k * 0.9) * 0.3, -6.0 + k * 1.75))
		rr.append(lerp(0.66, 0.2, pow(k / 8.0, 1.3)))
	var bands := []
	for k in 9:
		bands.append([0.06 + k * 0.1, 0.09 + k * 0.1])
	_tube(pts, rr, body, 12, bands, band)
	var fcols := [Color(0.1, 0.75, 0.7), Color(1.0, 0.25, 0.2), Color(1.0, 0.85, 0.2)]
	for k in 8:
		var p: Vector3 = pts[k]
		var r: float = rr[k]
		_ell(Vector3(r * 0.78, r * 0.42, 0.8), p + Vector3(0, -r * 0.6, 0.0), belly, 8, 4)
		_cyl(0.0, r * 0.45, r * 1.1, p + Vector3(0, r * 1.05, 0.3), mane, Vector3(35, 0, 0), 5)
		if feathers:      # penas coloridas dos lados (serpente emplumada)
			for sx in [-1.0, 1.0]:
				_ell(Vector3(r * 0.9, 0.06, r * 0.35), p + Vector3(sx * r * 1.3, r * 0.2, 0.2), fcols[k % 3], 6, 3, Vector3(0, sx * 25, sx * -20))
		elif k == 1 or k == 5:
			for sx in [-1.0, 1.0]:
				_tube([p + Vector3(sx * r * 0.8, -r * 0.4, 0), p + Vector3(sx * r * 1.4, -r * 1.2, -0.2), p + Vector3(sx * r * 1.5, -r * 1.6, -0.5)], 0.09, body, 6)
				_ball(0.15, p + Vector3(sx * r * 1.5, -r * 1.65, -0.55), band, 6, 4)
	var hp := Vector3(0, 0.35, -6.9)
	_ell(Vector3(0.95, 0.8, 1.05), hp, body, 14, 8)
	_ell(Vector3(0.68, 0.42, 0.85), hp + Vector3(0, -0.22, -0.9), body.lightened(0.15), 12, 6)
	_ell(Vector3(0.6, 0.16, 0.7), hp + Vector3(0, -0.58, -0.75), band, 10, 4)
	_ell(Vector3(0.22, 0.14, 0.16), hp + Vector3(0, -0.05, -1.68), body.darkened(0.6), 8, 5)
	for sx in [-1.0, 1.0]:
		var ep: Vector3 = hp + Vector3(sx * 0.55, 0.38, -0.6)
		_ell(Vector3(0.26, 0.24, 0.16), ep + Vector3(0, 0.08, 0.05), band, 8, 5)
		_ball(0.26, ep, Color.white, 12, 8)
		_ball(0.16, ep + Vector3(sx * 0.04, 0.0, -0.16), Color(0.05, 0.05, 0.08), 10, 6)
		_ball(0.05, ep + Vector3(sx * 0.03, 0.09, -0.27), Color.white, 4, 3)
		if feathers:      # cocar de penas
			for k in 4:
				_ell(Vector3(0.14, 0.9, 0.06), hp + Vector3(sx * (0.3 + k * 0.22), 0.9 - k * 0.12, 0.5), fcols[k % 3], 6, 4, Vector3(-40, 0, sx * (-15 - k * 22)))
		else:
			_tube([hp + Vector3(sx * 0.4, 0.65, 0.1), hp + Vector3(sx * 0.75, 1.3, 0.55), hp + Vector3(sx * 0.7, 1.75, 1.2)], [0.1, 0.07, 0.04], band, 6)
			_tube([hp + Vector3(sx * 0.45, -0.25, -1.45), hp + Vector3(sx * 1.2, -0.3, -1.7), hp + Vector3(sx * 2.0, -0.7, -1.5), hp + Vector3(sx * 2.5, -1.2, -1.0)], [0.05, 0.04, 0.03, 0.015], band, 5)
			for k in 3:
				_cyl(0.0, 0.3, 1.1, hp + Vector3(sx * (0.45 + k * 0.2), 0.2 - k * 0.3, 0.7), mane, Vector3(60, 0, sx * (-40 - k * 25)), 6)
	_cyl(0.0, 0.32, 1.2, hp + Vector3(0, 0.85, 0.6), mane, Vector3(55, 0, 0), 6)
	_tube([Vector3(0, 0.1, 7.6), Vector3(0, 0.6, 8.4), Vector3(0, 0.2, 9.2)], [0.32, 0.45, 0.05], mane, 8)
	_sway = 0.0
	_wat = 0.0


func fa_kukulcan() -> void:
	_fa_serpent(Color(0.1, 0.62, 0.38), Color(1.0, 0.85, 0.35), Color(1.0, 0.78, 0.15), Color(0.1, 0.75, 0.7), true)


func fa_quetzal() -> void:
	var hp := _fa_bird({"body": Color(0.1, 0.7, 0.4), "belly": Color(0.95, 0.15, 0.15), "head": Color(0.12, 0.72, 0.42), "beak": Color(1.0, 0.85, 0.2),
			"beakl": 0.1, "flap": 0.5, "wing": "round", "span": 1.1, "tail": 1.4, "tailc": [Color(0.1, 0.7, 0.4), Color(0.1, 0.55, 0.65)],
			"wcols": [Color(0.12, 0.72, 0.42), Color(0.1, 0.6, 0.45), Color(0.1, 0.35, 0.3)]})
	_ell(Vector3(0.04, 0.12, 0.1), hp + Vector3(0, 0.13, 0.02), Color(0.15, 0.8, 0.45), 6, 4, Vector3(-20, 0, 0))


func _fa_whale(b: Color, w: Color) -> void:
	_ell(Vector3(2.3, 2.0, 6.0), Vector3(), b, 16, 10)
	_ell(Vector3(2.0, 1.3, 5.3), Vector3(0, -0.8, -0.4), w, 14, 8)
	for k in 5:
		_tube([Vector3(-1.4 + k * 0.7, -1.75, -4.0), Vector3(-1.5 + k * 0.75, -1.9, -1.0), Vector3(-1.2 + k * 0.6, -1.6, 2.0)], 0.06, w.darkened(0.12), 5)
	for k in 7:
		_ball(0.18, Vector3((k % 3 - 1) * 0.5, 1.7 - (k / 3) * 0.15, -4.6 + (k / 3) * 0.7), b.darkened(0.2), 6, 4)
	for sx in [-1.0, 1.0]:
		var ep := Vector3(sx * 1.95, 0.15, -3.7)
		_ball(0.34, ep, Color.white, 10, 6)
		_ball(0.2, ep + Vector3(sx * 0.12, 0.02, -0.12), Color(0.04, 0.04, 0.08), 8, 5)
		_ball(0.07, ep + Vector3(sx * 0.2, 0.12, -0.2), Color.white, 4, 3)
		_tube([Vector3(sx * 1.5, -0.55, -5.2), Vector3(sx * 2.0, -0.4, -3.6), Vector3(sx * 2.1, -0.2, -2.2)], 0.07, b.darkened(0.35), 5)
		_xf_push(Vector3(sx * 1.9, -0.7, -1.6), Vector3(0, sx * -25, sx * -25))
		_wing([Vector2(0.0, -0.5), Vector2(1.6, -0.55), Vector2(3.3, -0.25), Vector2(3.5, 0.05), Vector2(1.8, 0.35), Vector2(0.0, 0.6)], 0.3, [b, w], sx, 0.0, 0.0)
		_xf_pop()
	_sway = 1.0
	_wat = 3.0
	_ell(Vector3(1.0, 0.85, 2.6), Vector3(0, 0.2, 5.6), b, 12, 6)
	for sx in [-1.0, 1.0]:
		_wing([Vector2(0.0, 7.4), Vector2(1.6, 8.0), Vector2(3.4, 8.7), Vector2(2.8, 9.3), Vector2(1.3, 8.9), Vector2(0.0, 8.5)], 0.35, [b, b.darkened(0.15)], sx, 0.0, 0.35)
	_sway = 0.0
	_wat = 0.0


func fa_skywhale() -> void:
	_fa_whale(Color(0.55, 0.58, 0.95), Color(1.0, 0.95, 1.0))
	for k in 9:      # pintinhas que brilham, como estrelas
		_ball(0.16, Vector3(sin(k * 2.1) * 1.6, 1.2 + cos(k * 1.3) * 0.5, -3.0 + k * 0.8), Color(1.0, 0.95, 0.6, 0.15), 5, 3)


func fa_goldbird() -> void:
	_fa_bird({"body": Color(1.0, 0.84, 0.36), "beak": Color(1.0, 0.5, 0.2), "flap": 0.4, "wing": "broad", "span": 1.15, "tail": 0.45,
			"tailc": [Color(1.0, 0.78, 0.25), Color(1.0, 0.85, 0.35, 0.2)], "wcols": [Color(1.0, 0.9, 0.5), Color(1.0, 0.8, 0.3), Color(1.0, 0.85, 0.35, 0.2)]})


func fa_orca() -> void:
	var b := Color(0.08, 0.08, 0.12)
	var w := Color(0.96, 0.97, 1.0)
	_ell(Vector3(1.25, 1.15, 3.3), Vector3(), b, 16, 10)
	_ell(Vector3(1.0, 0.7, 2.6), Vector3(0, -0.5, -0.6), w, 12, 6)
	for sx in [-1.0, 1.0]:
		_ell(Vector3(0.12, 0.28, 0.5), Vector3(sx * 0.95, 0.35, -1.9), w, 8, 5, Vector3(0, sx * -12, 0))      # mancha branca do olho
		_ball(0.12, Vector3(sx * 1.0, 0.15, -2.3), Color(0.05, 0.05, 0.08), 6, 4)
		_ball(0.04, Vector3(sx * 1.08, 0.2, -2.38), Color.white, 4, 3)
		_xf_push(Vector3(sx * 1.0, -0.5, -1.2), Vector3(0, sx * -20, sx * -30))
		_wing([Vector2(0.0, -0.3), Vector2(0.9, -0.2), Vector2(1.2, 0.15), Vector2(0.6, 0.35), Vector2(0.0, 0.3)], 0.15, [b], sx, 0.0, 0.0)
		_xf_pop()
	_extrude([Vector2(-0.6, 0.9), Vector2(0.3, 2.9), Vector2(0.6, 2.8), Vector2(0.7, 0.9)], 0.18, 0.06, b)      # barbatana alta
	_tube([Vector3(-0.5, -0.3, -3.0), Vector3(0, -0.4, -3.15), Vector3(0.5, -0.3, -3.0)], 0.03, Color(0.3, 0.1, 0.12), 4)
	_sway = 1.0
	_wat = 3.0
	_ell(Vector3(0.55, 0.5, 1.6), Vector3(0, 0.1, 3.0), b, 12, 6)
	for sx in [-1.0, 1.0]:
		_wing([Vector2(0.0, 4.1), Vector2(0.9, 4.5), Vector2(1.8, 5.0), Vector2(1.5, 5.3), Vector2(0.7, 5.0), Vector2(0.0, 4.8)], 0.2, [b], sx, 0.0, 0.2)
	_sway = 0.0
	_wat = 0.0


func fa_pengjump() -> void:      # pinguim pulando para fora da agua, como golfinho
	var bk := Color(0.08, 0.09, 0.13)
	_ell(Vector3(0.36, 0.36, 0.72), Vector3(), bk, 12, 8)
	_ell(Vector3(0.3, 0.26, 0.64), Vector3(0, -0.14, -0.04), Color.white, 10, 6)
	_ball(0.27, Vector3(0, 0.04, -0.72), bk, 10, 6)
	for sx in [-1.0, 1.0]:
		_ell(Vector3(0.05, 0.12, 0.09), Vector3(sx * 0.22, 0.06, -0.66), Color(1.0, 0.72, 0.15), 6, 4)
		_ball(0.05, Vector3(sx * 0.12, 0.12, -0.92), Color.white, 5, 3)
		_ball(0.03, Vector3(sx * 0.12, 0.12, -0.96), Color(0.05, 0.05, 0.08), 4, 3)
		_ell(Vector3(0.38, 0.04, 0.12), Vector3(sx * 0.42, -0.02, -0.15), bk, 6, 3, Vector3(0, sx * -25, sx * -10))
		_ell(Vector3(0.08, 0.04, 0.14), Vector3(sx * 0.1, -0.06, 0.74), Color(0.2, 0.2, 0.22), 5, 3)
	_cyl(0.0, 0.06, 0.3, Vector3(0, 0.02, -1.08), Color(0.15, 0.15, 0.18), Vector3(-90, 0, 0), 5)
	_box(Vector3(0.03, 0.03, 0.16), Vector3(0, 0.0, -1.06), Color(1.0, 0.55, 0.3))


func fa_albatross() -> void:
	_fa_bird({"body": Color(0.98, 0.98, 1.0), "beak": Color(1.0, 0.78, 0.6), "flap": 0.3, "wing": "long", "span": 1.5, "tail": 0.25,
			"tailc": [Color(0.3, 0.3, 0.34)], "wcols": [Color(0.96, 0.96, 0.98), Color(0.3, 0.3, 0.34), Color(0.18, 0.18, 0.22)]})


func _fa_foam_mesh() -> Mesh:
	_begin()
	_hq = 1
	for k in 14:
		var a: float = k * TAU / 14.0
		_ball(rand_range(0.5, 0.8), Vector3(cos(a) * 3.0, rand_range(0.0, 0.3), sin(a) * 3.0), Color(0.92, 0.98, 1.0, 0.4), 6, 4)
	_cyl(3.0, 3.2, 0.1, Vector3(), Color(0.8, 0.95, 1.0), Vector3(), 16)
	return _done()


func _fauna_build(i: int) -> void:
	fauna.clear()
	fa_splash = null
	fa_foam = null
	if not BICHOS or i >= FAUNA.size() or fauna_mat == null:
		return
	var k := 0
	for nm in FAUNA[i]:
		var sp: Array = FA_SPEC[nm]
		var n := MeshInstance.new()
		n.mesh = _fa_mesh(nm)
		n.material_override = fauna_mat
		world.add_child(n)
		var c := {"n": n, "k": sp[0], "sp": sp, "a": randf() * TAU, "w": sp[6] * (1.0 if randf() < 0.5 else -1.0),
				"t": -2.0 - k * 2.0, "cyc": 4.0, "py": -1.0, "p0": Vector3.ZERO, "dir": Vector3.FORWARD, "peak": false}
		_fa_anchor(c, pd + 50.0 + k * 40.0)
		if sp[0] == "rise":
			c.h = rand_range(-2.0, 14.0)
		elif sp[0] == "escort":
			c.ad = pd + 95.0
		elif sp[0] == "breach" and fa_splash == null:
			fa_splash = _particles(36, 1.5, 1.4, Color(0.9, 0.97, 1.0))
			fa_splash.one_shot = true
			fa_splash.explosiveness = 0.9
			fa_splash.direction = Vector3.UP
			fa_splash.spread = 30.0
			fa_splash.initial_velocity = 12.0
			fa_splash.initial_velocity_random = 0.5
			fa_splash.gravity = Vector3(0, -20, 0)
			fa_splash.emission_shape = CPUParticles.EMISSION_SHAPE_SPHERE
			fa_splash.emission_sphere_radius = 2.5
			world.add_child(fa_splash)
			fa_foam = MeshInstance.new()
			fa_foam.mesh = _fa_foam_mesh()
			fa_foam.material_override = gmat
			fa_foam.visible = false
			world.add_child(fa_foam)
		if sp[0] == "escort":      # rastro de faiscas douradas
			var tr := _particles(14, 1.8, 1.1, Color(1.0, 0.85, 0.3), star_mat)
			tr.emitting = true
			tr.local_coords = false
			tr.gravity = Vector3(0, -1.5, 0)
			tr.emission_shape = CPUParticles.EMISSION_SHAPE_SPHERE
			tr.emission_sphere_radius = 0.6
			n.add_child(tr)
		fauna.append(c)
		k += 1


func _fa_anchor(c: Dictionary, d: float) -> void:
	var sp: Array = c.sp
	c["ad"] = d
	c["al"] = rand_range(sp[8], sp[9]) * (1.0 if randf() < 0.5 else -1.0)
	c["h"] = rand_range(sp[2], sp[3]) + FAUNA_Y
	c["r"] = rand_range(sp[4], sp[5])


func _fa_splash_at(p: Vector3, sc := 1.0) -> void:
	if fa_splash == null:
		return
	fa_splash.translation = Vector3(p.x, 0.3, p.z)
	fa_splash.emission_sphere_radius = 2.5 * sc
	fa_splash.initial_velocity = 12.0 * sqrt(sc)
	fa_splash.restart()
	fa_foam_sc = sc
	fa_foam.translation = Vector3(p.x, 0.05, p.z)
	fa_foam_t = 0.0


func _fauna_tick(dt: float) -> void:
	if fauna.empty() or building:
		return
	var fwd: Vector3 = Vector3(-sin(_yaw(pd)), 0.0, -cos(_yaw(pd)))
	var v_pl: float = speed if state == PLAY else 0.0
	for c in fauna:
		var n: MeshInstance = c.n
		var sp: Array = c.sp
		var sc: float = sp[1]
		match c.k:
			"glide", "escort":
				var r: float = c.r
				var w: float = c.w
				var vel: Vector3
				var ctr: Vector3
				if c.k == "escort":      # o espirito de Horus vai sempre a frente, la no alto
					c.ad = lerp(c.ad, pd + 95.0, min(1.0, dt * 0.9))
					ctr = _pos(c.ad, sin(t_all * 0.13) * 12.0, c.h + sin(t_all * 0.4) * 2.0)
					vel = fwd * v_pl
				else:
					c.ad += sp[7] * dt
					if c.ad < pd - 35.0 or c.ad > pd + 450.0:
						_fa_anchor(c, pd + rand_range(110.0, 200.0) + v_pl * 2.0)
					ctr = _pos(c.ad, c.al, c.h)
					vel = fwd * sp[7]
				c.a += w * dt
				var a: float = c.a
				var p: Vector3 = ctr + Vector3(cos(a) * r, sin(a * 0.7 + c.al) * sp[10], sin(a) * r)
				vel += Vector3(-sin(a), 0.0, cos(a)) * r * w
				var acc: Vector3 = (ctr - p) * w * w * 2.0
				acc.y = 0.0
				var up: Vector3 = (Vector3.UP * 9.8 + acc).normalized()
				if vel.length() > 0.05:
					n.transform = Transform(Transform().looking_at(vel, up).basis.scaled(Vector3.ONE * sc), p)
				else:
					n.translation = p
			"rise":
				c.h += sp[7] * dt
				if c.ad < pd - 30.0 or c.h > 55.0:
					_fa_anchor(c, pd + rand_range(70.0, 170.0) + v_pl * 2.0)
					c.h = rand_range(-3.0, 3.0)
				n.translation = _pos(c.ad, c.al + sin(t_all * 0.5 + c.a) * 1.5, c.h)
				n.rotation.y = t_all * 0.1 + c.a
			"breach":      # a baleia (ou a orca) pula da agua na frente do jogador
				c.t += dt
				var T: float = 3.0 * (0.55 + 0.45 * sc)
				if c.t > c.cyc:
					c.t = 0.0
					c.cyc = rand_range(7.0, 11.0) * (0.45 + 0.55 * sc)
					c.peak = false
					var d0: float = pd + (sp[7] + randf() * 18.0 if state == PLAY else rand_range(30.0, 50.0))
					var side := 1.0 if randf() < 0.5 else -1.0
					var l0: float = side * rand_range(sp[8], sp[9])
					c.d0 = d0
					if has_method("_fa_ok") and not call("_fa_ok", d0, l0):      # ali e chao (aeroporto): espera o mar
						c.t = c.cyc - 0.8      # tenta de novo daqui a pouco, longe da terra
						c.p0 = Vector3(0, -500.0, 0)
					else:
						c.p0 = _pos(d0, l0, 0.0)
					var yw: float = _yaw(d0) + side * PI * 0.5 + rand_range(-0.5, 0.5)
					if sp[6] > 1.5:      # pinguins: pulam na mesma direcao do barco, apostando corrida
						yw = _yaw(d0) + rand_range(-0.15, 0.15)
					elif sp[6] > 0.5:      # no rio: pula ao longo do canal, vindo na direcao do barco
						yw = _yaw(d0) + PI + rand_range(-0.6, 0.6)
					c.dir = Vector3(-sin(yw), 0.0, -cos(yw))
					c.py = -1.0
				var u: float = c.t / T
				# pulo que ficou de outra partida (o jogo recomecou ou trocou de lugar): some e sorteia outro
				if c.p0.y > -100.0 and c.has("d0") and (c.d0 < pd - 60.0 or c.d0 > pd + 260.0):
					c.p0 = Vector3(0, -500.0, 0)
					c.t = max(c.t, c.cyc - 0.8)
				n.visible = u <= 1.0 and c.p0.y > -100.0
				if n.visible:
					var dirv: Vector3 = c.dir
					var run: float = 16.0 * sc
					var p: Vector3 = c.p0 + dirv * (u - 0.5) * run
					p.y = -7.0 * sc + 15.0 * sc * 4.0 * u * (1.0 - u)
					var dy: float = 60.0 * sc * (1.0 - 2.0 * u)
					var b: Basis = Transform().looking_at(dirv * run + Vector3(0, dy, 0), Vector3.UP).basis
					b = Basis(-b.z.normalized(), u * 1.6) * b
					n.transform = Transform(b, p)
					if (c.py < 0.0) != (p.y < 0.0):
						_fa_splash_at(p, sc)
					c.py = p.y
					if u > 0.5 and not c.peak:
						c.peak = true
						if state == PLAY and count_t <= 0.0 and cheer_t <= 0.0:
							_cheer(1.3, 3)      # tchauzinho para o bicho que pulou
	if fa_foam:
		fa_foam_t += dt
		fa_foam.visible = fa_foam_t < 1.6
		if fa_foam.visible:
			var s: float = (0.4 + fa_foam_t * 1.4) * fa_foam_sc
			fa_foam.scale = Vector3(s, 1.0, s)
			fa_foam.translation.y = 0.05 - max(0.0, fa_foam_t - 0.9) * 0.5


# ------------------------------------------------------- vida no cenario
func _person(x: float, z: float, shirt: Color, sc := 1.0) -> void:
	var skin: Color = [Color(1.0, 0.82, 0.64), Color(0.85, 0.62, 0.45), Color(0.55, 0.38, 0.26)][randi() % 3]
	var hair: Color = [Color(0.2, 0.14, 0.1), Color(0.95, 0.8, 0.3), Color(0.5, 0.25, 0.1)][randi() % 3]
	_sway = 0.0
	var keep_lod := _lod
	_lod = int(max(_lod, 1))
	_cyl(0.17 * sc, 0.2 * sc, 0.55 * sc, Vector3(x, 0.28 * sc, z), Color(0.2, 0.25, 0.5), Vector3(), 6)
	_sway = 0.05
	_cyl(0.2 * sc, 0.23 * sc, 0.6 * sc, Vector3(x, 0.85 * sc, z), shirt, Vector3(), 8)
	_ball(0.25 * sc, Vector3(x, 1.4 * sc, z), skin, 8, 5)
	_cyl(0.17 * sc, 0.26 * sc, 0.14 * sc, Vector3(x, 1.6 * sc, z + 0.03), hair, Vector3(), 8)
	_sway = 0.11
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.11, 0.55, 0.11) * sc, Vector3(x + sx * 0.33 * sc, 1.4 * sc, z), shirt, Vector3(0, 0, sx * -24))
		_ball(0.08 * sc, Vector3(x + sx * 0.44 * sc, 1.68 * sc, z), skin, 5, 3)
	_sway = 0.0
	_lod = keep_lod


func p_crowd() -> void:
	_shadow(2.6)
	_box(Vector3(5.2, 0.14, 0.12), Vector3(0, 0.75, -0.75), Color.white)
	_box(Vector3(5.2, 0.14, 0.12), Vector3(0, 0.4, -0.75), Color(0.9, 0.2, 0.2))
	for k in 3:
		_box(Vector3(0.14, 0.85, 0.14), Vector3(-2.5 + k * 2.5, 0.42, -0.75), Color.white)
	var shirts := [Color(1.0, 0.3, 0.3), Color(0.2, 0.6, 1.0), Color(1.0, 0.85, 0.2), Color(0.3, 0.8, 0.4), Color(1.0, 0.5, 0.8), Color(0.6, 0.4, 1.0)]
	for k in 3:
		_person(-1.7 + k * 1.5, rand_range(-0.1, 0.4), shirts[randi() % 6], rand_range(0.8, 1.1))
	_cyl(0.03, 0.03, 2.4, Vector3(2.5, 1.2, 0.1), Color(0.8, 0.8, 0.85), Vector3(), 4)
	_sway = 0.12
	_box(Vector3(0.9, 0.55, 0.04), Vector3(2.98, 2.1, 0.1), shirts[randi() % 6])
	_sway = 0.0


func p_ship() -> void:
	var wood := Color(0.55, 0.34, 0.16)
	_extrude([Vector2(-4.2, 1.5), Vector2(-3.0, 0.15), Vector2(3.0, 0.15), Vector2(4.2, 1.5), Vector2(3.4, 0.95), Vector2(-3.4, 0.95)], 1.7, 0.5, wood)
	_box(Vector3(1.3, 0.08, 5.6), Vector3(0, 0.9, 0), wood.lightened(0.2))
	_cyl(0.08, 0.1, 4.6, Vector3(0, 3.1, 0), wood.darkened(0.2), Vector3(), 6)
	_sway = 0.05
	for k in 5:
		_box(Vector3(0.72, 2.6, 0.06), Vector3(-1.44 + k * 0.72, 3.6, -0.15), Color(0.9, 0.2, 0.2) if k % 2 == 0 else Color(0.96, 0.94, 0.86))
	_sway = 0.0
	_box(Vector3(3.8, 0.1, 0.1), Vector3(0, 4.95, -0.1), wood.darkened(0.2))
	for k in 5:      # escudos na borda
		for sx in [-1.0, 1.0]:
			_cyl(0.32, 0.32, 0.08, Vector3(sx * 0.86, 1.05, -2.0 + k * 1.0), [Color(0.9, 0.2, 0.2), Color(1.0, 0.85, 0.2), Color(0.2, 0.5, 0.9)][k % 3], Vector3(0, 0, 90), 8)
	_person(0.0, 1.6, Color(0.3, 0.6, 0.9), 0.9)
	_cyl(2.2, 2.2, 0.03, Vector3(0, 0.04, 4.4), Color(0.75, 0.9, 1.0), Vector3(), 8)      # espuma atras


func p_fuji() -> void:
	_cyl(9.0, 70.0, 52.0, Vector3(0, 26, 0), Color(0.45, 0.55, 0.75), Vector3(), 14)
	_cyl(2.0, 17.0, 12.0, Vector3(0, 47, 0), Color(0.97, 0.98, 1.0), Vector3(), 14)


# ---- praia
func p_kiosk() -> void:
	_shadow(3.4)
	var wood := Color(0.6, 0.4, 0.2)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_cyl(0.12, 0.12, 2.6, Vector3(sx * 1.6, 1.3, sz * 1.2), wood, Vector3(), 6)
	_box(Vector3(3.6, 1.0, 0.5), Vector3(0, 0.5, -1.3), Color(0.2, 0.75, 0.8))
	_box(Vector3(3.8, 0.1, 0.8), Vector3(0, 1.05, -1.3), wood.lightened(0.25))
	_cyl(0.3, 3.2, 1.5, Vector3(0, 3.3, 0), Color(0.85, 0.7, 0.35), Vector3(), 10)
	_box(Vector3(1.8, 0.5, 0.08), Vector3(0, 2.3, -1.36), Color(1.0, 0.85, 0.2))
	for k in 3:
		_ball(0.18, Vector3(-0.9 + k * 0.9, 1.28, -1.3), [Color(1.0, 0.5, 0.1), Color(0.3, 0.8, 0.3), Color(1.0, 0.3, 0.4)][k], 8, 5)
		_cyl(0.22, 0.22, 0.6, Vector3(-1.1 + k * 1.1, 0.3, -2.3), wood, Vector3(), 8)
	_person(0.3, -0.3, Color(1.0, 0.4, 0.6))


func p_surf() -> void:
	_shadow(1.6)
	var cs := [Color(1.0, 0.35, 0.3), Color(0.2, 0.7, 1.0), Color(1.0, 0.85, 0.2)]
	for k in 3:
		_ell(Vector3(0.36, 1.35, 0.07), Vector3(-0.9 + k * 0.9, 1.25, 0), cs[k], 10, 6, Vector3(-8, 0, -6 + k * 6))
		_ell(Vector3(0.09, 1.2, 0.075), Vector3(-0.9 + k * 0.9, 1.25, 0), Color.white, 6, 6, Vector3(-8, 0, -6 + k * 6))
	_box(Vector3(2.8, 0.1, 0.1), Vector3(0, 0.9, 0.25), Color(0.6, 0.4, 0.2))


func p_lifeguard() -> void:
	_shadow(2.4)
	var wood := Color(0.92, 0.9, 0.85)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_cyl(0.1, 0.1, 2.6, Vector3(sx * 1.1, 1.3, sz * 1.1), wood, Vector3(0, 0, sx * -6), 6)
	_box(Vector3(3.0, 0.16, 3.0), Vector3(0, 2.6, 0), wood)
	_box(Vector3(2.0, 1.5, 1.8), Vector3(0, 3.4, 0.3), Color(1.0, 0.3, 0.25))
	_box(Vector3(1.0, 0.7, 0.06), Vector3(0, 3.5, -0.62), Color(0.5, 0.85, 1.0))
	_extrude([Vector2(-1.2, 4.15), Vector2(0.3, 4.9), Vector2(1.5, 4.15)], 2.5, 0.0, Color.white)
	_box(Vector3(0.1, 2.9, 0.1), Vector3(0, 1.3, -1.9), wood, Vector3(-25, 0, 0))
	_cyl(0.03, 0.03, 1.6, Vector3(1.3, 5.0, 0), Color(0.8, 0.8, 0.85), Vector3(), 4)
	_sway = 0.1
	_box(Vector3(0.8, 0.5, 0.04), Vector3(1.72, 5.5, 0), Color(1.0, 0.2, 0.2))
	_sway = 0.0
	_person(-0.7, -0.9, Color(1.0, 0.2, 0.2), 0.95)
	for k in 2:
		_torus_flat(0.42, Vector3(1.05, 3.2 + k * 0.0, -0.64 - k * 0.0), Color(1.0, 0.45, 0.1))


func p_chairs() -> void:
	_shadow(2.2)
	for k in 2:
		var x: float = -1.0 + k * 2.0
		var col: Color = [Color(0.2, 0.7, 1.0), Color(1.0, 0.5, 0.2)][k]
		_box(Vector3(0.8, 0.08, 1.6), Vector3(x, 0.4, 0.2), col)
		_box(Vector3(0.8, 0.08, 1.0), Vector3(x, 0.8, 1.2), col, Vector3(55, 0, 0))
		for sz in [-0.4, 0.8]:
			_box(Vector3(0.7, 0.36, 0.06), Vector3(x, 0.2, sz), Color.white)
	_cyl(0.04, 0.04, 2.6, Vector3(0, 1.3, 0.9), Color.white, Vector3(), 5)
	_cyl(0.05, 1.7, 0.6, Vector3(0, 2.6, 0.9), Color(1.0, 0.85, 0.2), Vector3(), 10)
	_box(Vector3(0.5, 0.4, 0.4), Vector3(0, 0.2, -0.6), Color(0.9, 0.2, 0.2))
	_person(1.0, 0.1, Color(0.3, 0.8, 0.5), 0.8)


func p_dolphin() -> void:
	var g := Color(0.35, 0.55, 0.75)
	_cyl(1.6, 1.6, 0.04, Vector3(0, 0.06, 0), Color(0.85, 0.95, 1.0), Vector3(), 10)
	_ell(Vector3(0.42, 0.45, 1.35), Vector3(0, 1.3, 0), g, 10, 7, Vector3(-35, 0, 0))
	_ell(Vector3(0.3, 0.26, 0.8), Vector3(0, 1.1, 0.05), Color(0.92, 0.95, 1.0), 8, 6, Vector3(-35, 0, 0))
	_ell(Vector3(0.14, 0.12, 0.45), Vector3(0, 2.15, -1.2), g, 8, 5, Vector3(-35, 0, 0))
	_extrude([Vector2(-0.1, 1.6), Vector2(0.3, 2.2), Vector2(0.5, 2.1), Vector2(0.45, 1.5)], 0.08, 0.02, g.darkened(0.15))
	_box(Vector3(0.9, 0.06, 0.4), Vector3(0, 0.45, 1.15), g.darkened(0.15), Vector3(-35, 0, 0))
	for sx in [-1.0, 1.0]:
		_ball(0.05, Vector3(sx * 0.3, 1.75, -0.85), Color(0.1, 0.1, 0.15), 6, 4)
		_ball(0.12, Vector3(sx * 0.9, 0.3, 0.5), Color.white, 6, 4)


# ---- egito
func p_tent() -> void:
	_shadow(3.2)
	for k in 6:
		var a: float = k * TAU / 6.0
		_xf_push(Vector3(), Vector3(0, a / DEG, 0))
		_extrude([Vector2(0.0, 2.9), Vector2(2.5, 0.0), Vector2(2.2, 0.0)], 2.6, 0.0, Color(0.95, 0.9, 0.78) if k % 2 == 0 else Color(0.8, 0.25, 0.2))
		_xf_pop()
	_cyl(0.05, 0.05, 1.0, Vector3(0, 3.3, 0), Color(0.5, 0.35, 0.2), Vector3(), 4)
	_sway = 0.1
	_box(Vector3(0.7, 0.4, 0.04), Vector3(0.38, 3.6, 0), Color(1.0, 0.8, 0.2))
	_sway = 0.0
	_box(Vector3(2.4, 0.05, 1.8), Vector3(0, 0.04, -3.0), Color(0.75, 0.2, 0.25))
	_box(Vector3(2.0, 0.06, 1.4), Vector3(0, 0.05, -3.0), Color(0.95, 0.8, 0.4))
	for k in 3:
		_ell(Vector3(0.3, 0.42, 0.3), Vector3(1.9 + k * 0.5, 0.42, -1.8 - k * 0.3), Color(0.8, 0.5, 0.3), 8, 6)
	_person(-0.6, -2.9, Color(0.95, 0.95, 0.9), 0.95)


func p_camel() -> void:
	_anim(2, 0.02)
	_shadow(2.0)
	var c := Color(0.82, 0.62, 0.36)
	_ell(Vector3(0.65, 0.7, 1.4), Vector3(0, 1.9, 0), c, 10, 7)
	_ell(Vector3(0.45, 0.55, 0.5), Vector3(0, 2.6, 0.1), c.lightened(0.08), 8, 6)
	_cyl(0.2, 0.3, 1.5, Vector3(0, 2.6, -1.5), c, Vector3(-38, 0, 0), 8)
	_ell(Vector3(0.26, 0.26, 0.48), Vector3(0, 3.25, -2.15), c, 8, 6)
	for sx in [-1.0, 1.0]:
		_ball(0.05, Vector3(sx * 0.2, 3.35, -2.35), Color(0.1, 0.1, 0.1), 6, 4)
		for sz in [-0.9, 0.9]:
			_cyl(0.14, 0.11, 1.5, Vector3(sx * 0.4, 0.75, sz), c.darkened(0.1), Vector3(), 6)
	_box(Vector3(1.4, 0.08, 1.2), Vector3(0, 2.62, 0.1), Color(0.8, 0.2, 0.25))
	_box(Vector3(1.44, 0.1, 0.3), Vector3(0, 2.63, 0.1), Color(1.0, 0.85, 0.2))


func p_sphinx() -> void:
	_shadow(5.0)
	var c := Color(0.9, 0.75, 0.45)
	_box(Vector3(4.0, 0.6, 9.0), Vector3(0, 0.3, 0), c.darkened(0.12))
	_extrude([Vector2(-1.5, 0.6), Vector2(-1.6, 2.4), Vector2(-0.6, 2.9), Vector2(3.0, 2.6), Vector2(4.0, 1.6), Vector2(4.1, 0.6)], 2.6, 0.5, c)
	for sx in [-1.0, 1.0]:
		_extrude([Vector2(-4.2, 0.6), Vector2(-4.2, 1.2), Vector2(-3.8, 1.4), Vector2(-1.2, 1.4), Vector2(-1.2, 0.6)], 0.8, 0.2, c, Vector3(sx * 0.95, 0, 0))
	_ball(1.0, Vector3(0, 4.0, -1.5), c, 12, 8)
	_extrude([Vector2(-2.2, 2.6), Vector2(-2.3, 4.6), Vector2(-1.4, 5.2), Vector2(-0.6, 4.9), Vector2(-0.3, 2.6)], 2.7, 0.3, Color(0.2, 0.45, 0.8))
	for k in 4:
		_box(Vector3(2.74, 0.14, 0.9), Vector3(0, 3.0 + k * 0.5, -1.05), Color(1.0, 0.82, 0.2))
	_box(Vector3(0.3, 0.9, 0.3), Vector3(0, 2.9, -2.45), Color(0.2, 0.45, 0.8))
	for sx in [-1.0, 1.0]:
		_ell(Vector3(0.16, 0.1, 0.06), Vector3(sx * 0.38, 4.15, -2.42), Color(0.15, 0.1, 0.1), 6, 4)


func p_pharaoh() -> void:
	_shadow(3.0)
	var c := Color(0.86, 0.7, 0.42)
	_box(Vector3(3.2, 0.7, 3.6), Vector3(0, 0.35, 0), c.darkened(0.15))
	_box(Vector3(2.4, 3.6, 1.0), Vector3(0, 2.5, 1.1), c.darkened(0.08))
	_box(Vector3(2.0, 1.0, 2.2), Vector3(0, 1.2, 0.0), c)
	_box(Vector3(1.9, 1.6, 0.9), Vector3(0, 1.5, -1.2), c)
	_extrude([Vector2(-0.4, 1.7), Vector2(-0.5, 3.9), Vector2(0.5, 3.9), Vector2(0.6, 1.7)], 1.9, 0.3, c)
	_ball(0.72, Vector3(0, 4.6, 0.05), c, 10, 7)
	_extrude([Vector2(-0.55, 3.8), Vector2(-0.7, 5.2), Vector2(0.0, 5.6), Vector2(0.7, 5.1), Vector2(0.6, 3.8)], 1.8, 0.25, Color(0.2, 0.45, 0.8))
	for k in 3:
		_box(Vector3(1.84, 0.12, 1.3), Vector3(0, 4.1 + k * 0.45, 0.05), Color(1.0, 0.82, 0.2))
	_cyl(0.3, 0.42, 0.9, Vector3(0, 5.9, 0.1), Color(1.0, 0.82, 0.2), Vector3(), 8)


# ---- roma
func p_temple() -> void:
	_shadow(6.0)
	var m := Color(0.93, 0.92, 0.88)
	_box(Vector3(8.4, 0.4, 6.4), Vector3(0, 0.2, 0), m.darkened(0.12))
	_box(Vector3(7.6, 0.4, 5.6), Vector3(0, 0.6, 0), m)
	for k in 5:
		for sz in [-2.3, 2.3]:
			_cyl(0.3, 0.36, 3.6, Vector3(-3.2 + k * 1.6, 2.6, sz), m, Vector3(), 10)
			_box(Vector3(0.9, 0.2, 0.9), Vector3(-3.2 + k * 1.6, 4.5, sz), m)
	_box(Vector3(5.6, 3.4, 3.0), Vector3(0, 2.5, 0.3), m.darkened(0.06))
	_box(Vector3(1.2, 2.4, 0.1), Vector3(0, 2.0, -1.24), Color(0.45, 0.28, 0.15))
	_box(Vector3(7.8, 0.5, 5.6), Vector3(0, 4.85, 0), m)
	_xf_push(Vector3(), Vector3(0, 90, 0))
	_extrude([Vector2(-3.0, 5.1), Vector2(0.0, 6.6), Vector2(3.0, 5.1)], 7.8, 0.0, Color(0.8, 0.35, 0.25))
	_xf_pop()
	_extrude([Vector2(-3.4, 5.1), Vector2(0.0, 6.3), Vector2(3.4, 5.1)], 0.2, 0.0, m, Vector3(), Vector3(0, 90, 0))


func p_statue() -> void:
	_shadow(1.6)
	var m := Color(0.95, 0.94, 0.9)
	_box(Vector3(1.6, 0.3, 1.6), Vector3(0, 0.15, 0), m.darkened(0.15))
	_box(Vector3(1.1, 1.6, 1.1), Vector3(0, 1.1, 0), m)
	_box(Vector3(1.4, 0.2, 1.4), Vector3(0, 2.0, 0), m.darkened(0.08))
	_cyl(0.3, 0.5, 1.9, Vector3(0, 3.05, 0), m, Vector3(), 10)
	_ball(0.34, Vector3(0, 4.35, 0), m, 10, 6)
	_box(Vector3(0.2, 1.1, 0.2), Vector3(0.55, 4.2, -0.1), m, Vector3(0, 0, -35))
	_box(Vector3(0.2, 0.9, 0.2), Vector3(-0.45, 3.4, -0.2), m, Vector3(30, 0, 10))
	_cyl(0.36, 0.36, 0.1, Vector3(0, 4.55, 0), Color(0.35, 0.65, 0.3), Vector3(10, 0, 0), 10)
	_box(Vector3(1.0, 0.5, 0.06), Vector3(0, 1.1, -0.57), Color(0.8, 0.2, 0.2))


func p_aqueduct() -> void:
	_shadow(6.0)
	var m := Color(0.85, 0.8, 0.7)
	for k in 4:
		_box(Vector3(1.2, 5.0, 1.6), Vector3(-6.0 + k * 4.0, 2.5, 0), m)
		_box(Vector3(1.5, 0.3, 1.9), Vector3(-6.0 + k * 4.0, 4.0, 0), m.darkened(0.1))
	for k in 3:
		for j in 5:      # arcos de pedra
			var a: float = PI * (j + 0.5) / 5.0
			_box(Vector3(0.9, 0.5, 1.6), Vector3(-4.0 + k * 4.0 + cos(a) * 1.5, 4.1 + sin(a) * 1.3, 0), m.lightened(0.06), Vector3(0, 0, a / DEG + 90.0))
	_box(Vector3(13.6, 0.9, 1.8), Vector3(0, 5.9, 0), m)
	_wat = 1.0
	_box(Vector3(13.2, 0.1, 0.9), Vector3(0, 6.38, 0), Color(0.3, 0.65, 0.95))
	_wat = 0.0


func p_fountain() -> void:
	_shadow(3.2)
	var m := Color(0.92, 0.9, 0.86)
	_cyl(2.6, 2.8, 0.7, Vector3(0, 0.35, 0), m, Vector3(), 14)
	_wat = 1.0
	_cyl(2.3, 2.3, 0.1, Vector3(0, 0.68, 0), Color(0.3, 0.68, 0.98), Vector3(), 14)
	_wat = 0.0
	_cyl(0.3, 0.45, 2.0, Vector3(0, 1.6, 0), m, Vector3(), 10)
	_cyl(1.3, 0.4, 0.4, Vector3(0, 2.7, 0), m, Vector3(), 12)
	_wat = 1.0
	_cyl(1.15, 1.15, 0.08, Vector3(0, 2.9, 0), Color(0.3, 0.68, 0.98), Vector3(), 12)
	_wat = 0.0
	_cyl(0.12, 0.2, 0.9, Vector3(0, 3.3, 0), m, Vector3(), 8)
	_sway = 0.04
	_ball(0.35, Vector3(0, 3.95, 0), Color(0.75, 0.92, 1.0), 8, 5)
	for k in 6:
		var a: float = k * TAU / 6.0
		_ball(0.14, Vector3(cos(a) * 0.8, 3.4, sin(a) * 0.8), Color(0.75, 0.92, 1.0), 6, 4)
	_sway = 0.0
	_person(3.4, 0.3, Color(0.95, 0.95, 0.95))
	_person(-3.3, -0.6, Color(0.8, 0.25, 0.25), 0.9)


# ---- castelo: vila medieval
func p_hut() -> void:
	_shadow(4.0)
	var wall := Color(0.9, 0.84, 0.7)
	var wood := Color(0.42, 0.28, 0.15)
	var straw := Color(0.82, 0.68, 0.32)
	_box(Vector3(4.6, 2.4, 3.6), Vector3(0, 1.2, 0), wall)
	for sx in [-2.3, 0.0, 2.3]:
		_box(Vector3(0.2, 2.5, 0.12), Vector3(sx, 1.25, -1.81), wood)
	_box(Vector3(4.7, 0.2, 0.12), Vector3(0, 2.35, -1.81), wood)
	_box(Vector3(2.4, 0.16, 0.12), Vector3(-1.15, 1.2, -1.82), wood, Vector3(0, 0, 42))
	_box(Vector3(1.0, 1.8, 0.1), Vector3(1.15, 0.9, -1.84), wood.darkened(0.2))
	_box(Vector3(0.7, 0.6, 0.08), Vector3(-1.15, 1.5, -1.9), Color(0.5, 0.8, 1.0))
	_xf_push(Vector3(), Vector3(0, 90, 0))
	_extrude([Vector2(-2.6, 2.2), Vector2(-2.3, 2.7), Vector2(0.0, 4.6), Vector2(2.3, 2.7), Vector2(2.6, 2.2)], 5.4, 0.25, straw)
	_xf_pop()
	_box(Vector3(0.6, 1.4, 0.6), Vector3(1.3, 4.1, 0.6), Color(0.6, 0.58, 0.55))
	_sway = 0.12
	_ball(0.4, Vector3(1.3, 5.2, 0.6), Color(0.9, 0.9, 0.92), 8, 5)
	_ball(0.55, Vector3(1.5, 6.0, 0.7), Color(0.9, 0.9, 0.92), 8, 5)
	_sway = 0.0
	for k in 5:      # cerquinha
		_box(Vector3(0.12, 0.8, 0.12), Vector3(-3.4 + k * 0.0, 0.4, -3.0 + k * 1.2), wood)
	_box(Vector3(0.08, 0.1, 5.0), Vector3(-3.4, 0.6, -0.6), wood)
	_cyl(0.5, 0.5, 0.9, Vector3(2.9, 0.45, -1.4), wood.lightened(0.15), Vector3(), 10)
	_person(-1.6, -2.8, Color(0.55, 0.4, 0.25), 0.95)


func p_windmill() -> void:
	_shadow(3.5)
	var st := Color(0.78, 0.76, 0.72)
	_cyl(1.5, 2.3, 6.0, Vector3(0, 3.0, 0), st, Vector3(), 12)
	_cyl(0.0, 1.9, 1.8, Vector3(0, 6.9, 0), Color(0.7, 0.3, 0.2), Vector3(), 12)
	_box(Vector3(0.9, 1.6, 0.1), Vector3(0, 0.8, -2.25), Color(0.42, 0.28, 0.15))
	_box(Vector3(0.6, 0.6, 0.1), Vector3(0, 3.6, -1.9), Color(0.5, 0.8, 1.0))
	_cyl(0.16, 0.16, 1.0, Vector3(0, 5.6, -1.9), Color(0.42, 0.28, 0.15), Vector3(90, 0, 0), 6)
	_sway = 0.06
	for k in 4:
		_xf_push(Vector3(0, 5.6, -2.4), Vector3(0, 0, k * 90.0 + 20.0))
		_box(Vector3(0.14, 3.8, 0.1), Vector3(0, 1.9, 0), Color(0.42, 0.28, 0.15))
		_box(Vector3(1.0, 2.8, 0.05), Vector3(0.5, 2.3, 0), Color(0.96, 0.93, 0.85))
		_xf_pop()
	_sway = 0.0


func p_wtower() -> void:
	_shadow(4.0)
	var wood := Color(0.5, 0.33, 0.17)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_cyl(0.16, 0.2, 6.0, Vector3(sx * 1.2, 3.0, sz * 1.2), wood, Vector3(0, 0, sx * -4), 6)
		_box(Vector3(0.1, 3.6, 0.1), Vector3(0, 2.4, sx * 1.25), wood.darkened(0.15), Vector3(0, 0, sx * 38))
	_box(Vector3(3.4, 0.2, 3.4), Vector3(0, 5.2, 0), wood.lightened(0.1))
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.12, 0.9, 3.4), Vector3(sx * 1.64, 5.75, 0), wood)
		_box(Vector3(3.4, 0.9, 0.12), Vector3(0, 5.75, sx * 1.64), wood)
	_cyl(0.0, 2.8, 1.6, Vector3(0, 7.7, 0), Color(0.82, 0.68, 0.32), Vector3(0, 45, 0), 4)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_cyl(0.07, 0.07, 1.4, Vector3(sx * 1.5, 6.3, sz * 1.5), wood, Vector3(), 4)
	_person(0.2, -0.4, Color(0.6, 0.62, 0.68), 0.9)
	_sway = 0.12
	_box(Vector3(0.9, 1.4, 0.05), Vector3(0, 4.3, -1.72), Color(0.8, 0.15, 0.15))
	_box(Vector3(0.5, 0.5, 0.06), Vector3(0, 4.5, -1.74), Color(1.0, 0.85, 0.2))
	_sway = 0.0
	for k in 9:      # palicada de troncos pontudos
		var x: float = 2.4 + k * 0.62
		_cyl(0.26, 0.28, 2.4, Vector3(x, 1.2, -0.4), wood if k % 2 == 0 else wood.lightened(0.08), Vector3(), 6)
		_cyl(0.0, 0.26, 0.5, Vector3(x, 2.65, -0.4), wood.lightened(0.15), Vector3(), 6)
	_box(Vector3(5.4, 0.14, 0.1), Vector3(4.9, 1.7, -0.7), wood.darkened(0.2))


func p_tentm() -> void:
	_shadow(3.2)
	var a_col: Color = [Color(0.85, 0.2, 0.2), Color(0.2, 0.4, 0.85), Color(0.2, 0.65, 0.35)][randi() % 3]
	for k in 8:
		var a: float = k * TAU / 8.0
		_box(Vector3(1.75, 2.0, 0.08), Vector3(cos(a) * 2.1, 1.0, sin(a) * 2.1), a_col if k % 2 == 0 else Color(0.97, 0.95, 0.88), Vector3(0, 90.0 - a / DEG, 0))
	_cyl(0.0, 2.6, 1.9, Vector3(0, 2.95, 0), a_col, Vector3(), 8)
	_cyl(2.62, 2.62, 0.25, Vector3(0, 2.05, 0), Color(1.0, 0.85, 0.2), Vector3(), 8)
	_cyl(0.04, 0.04, 1.2, Vector3(0, 4.4, 0), Color(0.5, 0.35, 0.2), Vector3(), 4)
	_sway = 0.12
	_extrude([Vector2(0.0, 4.5), Vector2(0.0, 5.0), Vector2(1.2, 4.75)], 0.04, 0.0, Color(1.0, 0.85, 0.2), Vector3(), Vector3(0, 90, 0))
	_sway = 0.0
	_box(Vector3(2.2, 0.1, 0.1), Vector3(3.6, 1.3, -0.4), Color(0.5, 0.33, 0.17))
	for k in 3:      # escudos e lancas
		_cyl(0.42, 0.42, 0.1, Vector3(2.9 + k * 0.7, 0.9, -0.5), [Color(0.85, 0.2, 0.2), Color(1.0, 0.85, 0.2), Color(0.2, 0.4, 0.85)][k], Vector3(80, 0, 0), 10)
		_cyl(0.12, 0.12, 0.14, Vector3(2.9 + k * 0.7, 0.9, -0.56), Color(0.8, 0.8, 0.85), Vector3(80, 0, 0), 8)
		_cyl(0.03, 0.03, 2.6, Vector3(2.6 + k * 0.7, 1.3, -0.3), Color(0.5, 0.33, 0.17), Vector3(8, 0, 0), 4)
	for sx in [2.5, 4.7]:
		_cyl(0.06, 0.06, 1.3, Vector3(sx, 0.65, -0.4), Color(0.5, 0.33, 0.17), Vector3(), 5)


func p_hay() -> void:
	_shadow(3.0)
	var straw := Color(0.9, 0.75, 0.3)
	var wood := Color(0.5, 0.33, 0.17)
	_ell(Vector3(1.3, 1.5, 1.3), Vector3(-1.6, 1.1, 0.6), straw, 10, 6)
	_ell(Vector3(1.0, 1.1, 1.0), Vector3(-0.2, 0.8, 1.8), straw.darkened(0.08), 10, 6)
	_box(Vector3(1.6, 0.14, 2.6), Vector3(2.0, 0.95, 0), wood)
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.1, 0.5, 2.6), Vector3(2.0 + sx * 0.8, 1.25, 0), wood.lightened(0.1))
		_cyl(0.62, 0.62, 0.12, Vector3(2.0 + sx * 0.92, 0.62, 0.2), wood.darkened(0.2), Vector3(0, 0, 90), 10)
		_cyl(0.12, 0.12, 0.16, Vector3(2.0 + sx * 0.92, 0.62, 0.2), Color(0.8, 0.8, 0.85), Vector3(0, 0, 90), 6)
		_box(Vector3(0.08, 0.08, 1.6), Vector3(2.0 + sx * 0.5, 0.85, -2.0), wood, Vector3(12, 0, 0))
	_ell(Vector3(0.7, 0.45, 1.1), Vector3(2.0, 1.4, 0), straw, 8, 5)
	_cyl(0.03, 0.03, 2.0, Vector3(-0.3, 1.0, -0.4), wood, Vector3(0, 0, 18), 4)


func p_sheep() -> void:
	for k in 3:
		var x: float = -1.6 + k * 1.6
		var z: float = (k % 2) * 1.2
		_anim(0, 0.0)
		_cyl(0.9, 0.9, 0.02, Vector3(x, 0.03, z), shadow_col, Vector3(), 8)
		_anim(4, 0.05)      # cada ovelha no seu ritmo
		_ell(Vector3(0.5, 0.45, 0.72), Vector3(x, 0.85, z), Color(0.97, 0.96, 0.92), 8, 6)
		_ball(0.24, Vector3(x, 1.05, z - 0.75), Color(0.2, 0.18, 0.18), 8, 5)
		for sx in [-1.0, 1.0]:
			_ell(Vector3(0.1, 0.05, 0.06), Vector3(x + sx * 0.26, 1.12, z - 0.72), Color(0.2, 0.18, 0.18), 6, 4)
			for sz in [-0.4, 0.4]:
				_cyl(0.06, 0.06, 0.5, Vector3(x + sx * 0.26, 0.25, z + sz), Color(0.2, 0.18, 0.18), Vector3(), 5)


func p_knight() -> void:
	_anim(2, 0.025)
	_shadow(1.4)
	var steel := Color(0.72, 0.75, 0.82)
	_cyl(0.2, 0.24, 0.9, Vector3(0, 0.45, 0), steel.darkened(0.2), Vector3(), 8)
	_cyl(0.28, 0.3, 0.9, Vector3(0, 1.3, 0), steel, Vector3(), 10)
	_box(Vector3(0.62, 0.7, 0.05), Vector3(0, 1.25, -0.3), Color(0.8, 0.15, 0.15))
	_ball(0.3, Vector3(0, 2.05, 0), steel, 10, 6)
	_box(Vector3(0.36, 0.07, 0.1), Vector3(0, 2.08, -0.27), Color(0.1, 0.1, 0.12))
	_sway = 0.08
	_cyl(0.0, 0.1, 0.6, Vector3(0, 2.6, 0.05), Color(0.8, 0.15, 0.15), Vector3(-20, 0, 0), 5)
	_sway = 0.0
	_cyl(0.5, 0.5, 0.1, Vector3(-0.42, 1.3, -0.3), Color(0.2, 0.4, 0.85), Vector3(80, 0, 12), 10)
	_cyl(0.16, 0.16, 0.14, Vector3(-0.42, 1.3, -0.36), Color(1.0, 0.85, 0.2), Vector3(80, 0, 12), 8)
	_cyl(0.035, 0.035, 3.4, Vector3(0.48, 1.7, -0.1), Color(0.5, 0.33, 0.17), Vector3(), 4)
	_cyl(0.0, 0.08, 0.4, Vector3(0.48, 3.6, -0.1), steel, Vector3(), 4)
	_sway = 0.12
	_extrude([Vector2(0.0, 2.9), Vector2(0.0, 3.3), Vector2(0.8, 3.1)], 0.04, 0.0, Color(1.0, 0.85, 0.2), Vector3(0.48, 0, -0.1), Vector3(0, 90, 0))
	_sway = 0.0


# ---- japao
func p_teahouse() -> void:
	_shadow(4.4)
	var wood := Color(0.38, 0.22, 0.14)
	_box(Vector3(6.0, 0.5, 4.6), Vector3(0, 0.45, 0), wood.lightened(0.2))
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_cyl(0.16, 0.16, 0.4, Vector3(sx * 2.6, 0.2, sz * 1.9), Color(0.6, 0.6, 0.6), Vector3(), 6)
	_box(Vector3(5.0, 2.4, 3.6), Vector3(0, 1.9, 0.2), Color(0.97, 0.95, 0.88))
	for k in 5:
		_box(Vector3(0.12, 2.4, 0.1), Vector3(-2.5 + k * 1.25, 1.9, -1.62), wood)
	_box(Vector3(5.1, 0.12, 0.1), Vector3(0, 1.9, -1.62), wood)
	_box(Vector3(1.1, 2.0, 0.08), Vector3(0.62, 1.7, -1.66), Color(0.75, 0.6, 0.4))
	var roof := Color(0.2, 0.32, 0.38)
	_xf_push(Vector3(), Vector3(0, 90, 0))
	_extrude([Vector2(-3.3, 3.2), Vector2(-3.4, 3.45), Vector2(-1.0, 4.4), Vector2(0.0, 4.9), Vector2(1.0, 4.4), Vector2(3.4, 3.45), Vector2(3.3, 3.2)], 6.8, 0.2, roof)
	_xf_pop()
	_box(Vector3(7.0, 0.14, 0.3), Vector3(0, 4.95, 0), roof.darkened(0.2))
	for sx in [-1.0, 1.0]:
		_sway = 0.05
		_ell(Vector3(0.28, 0.4, 0.28), Vector3(sx * 2.9, 2.7, -2.0), Color(1.0, 0.35, 0.3, 0.3), 8, 6)
		_sway = 0.0
		_box(Vector3(0.04, 0.5, 0.04), Vector3(sx * 2.9, 3.25, -2.0), wood)
	_person(-1.4, -1.9, Color(0.85, 0.3, 0.5), 0.9)


func p_bamboo() -> void:
	_shadow(2.0)
	for k in 8:
		var a: float = k * 2.4
		var x: float = cos(a) * (0.4 + (k % 3) * 0.5)
		var z: float = sin(a) * (0.4 + (k % 3) * 0.5)
		var h: float = 5.0 + (k % 4) * 0.9
		_sway = 0.0
		_cyl(0.1, 0.12, h * 0.5, Vector3(x, h * 0.25, z), Color(0.45, 0.72, 0.3), Vector3(), 6)
		_sway = 0.08
		_cyl(0.08, 0.1, h * 0.5, Vector3(x, h * 0.75, z), Color(0.5, 0.78, 0.32), Vector3(), 6)
		_sway = 0.16
		_ell(Vector3(0.7, 0.3, 0.7), Vector3(x, h, z), Color(0.35, 0.68, 0.28), 6, 4)
		_ell(Vector3(0.5, 0.25, 0.5), Vector3(x + 0.3, h * 0.72, z), Color(0.4, 0.74, 0.3), 6, 4)
	_sway = 0.0


func p_bridge() -> void:
	_wat = 1.0
	_cyl(4.6, 4.6, 0.06, Vector3(0, 0.05, 0), Color(0.25, 0.6, 0.85), Vector3(), 14)
	_wat = 0.0
	var red := Color(0.85, 0.15, 0.12)
	for k in 5:
		var a: float = (k - 2) * 0.32
		_box(Vector3(1.6, 0.16, 1.35), Vector3(0, 1.2 * cos(a) + 0.1, sin(a) * 4.2), Color(0.55, 0.36, 0.2), Vector3(-a / DEG * 0.9, 0, 0))
		for sx in [-1.0, 1.0]:
			_cyl(0.07, 0.07, 0.9, Vector3(sx * 0.8, 1.2 * cos(a) + 0.6, sin(a) * 4.2), red, Vector3(), 5)
			_box(Vector3(0.1, 0.1, 1.4), Vector3(sx * 0.8, 1.2 * cos(a) + 1.05, sin(a) * 4.2), red, Vector3(-a / DEG * 0.9, 0, 0))
	for k in 3:      # carpas
		_ell(Vector3(0.14, 0.06, 0.36), Vector3(-2.4 + k * 1.3, 0.12, 1.0 - k * 1.2), Color(1.0, 0.5, 0.15) if k != 1 else Color.white, 6, 4, Vector3(0, k * 50.0, 0))
	for k in 4:
		_cyl(0.4, 0.4, 0.03, Vector3(2.2 + (k % 2) * 0.9, 0.1, -2.0 + k * 1.1), Color(0.3, 0.7, 0.35), Vector3(), 7)
	_ball(0.14, Vector3(2.2, 0.2, -2.0), Color(1.0, 0.6, 0.8), 6, 4)


func p_zen() -> void:
	_box(Vector3(6.0, 0.08, 4.4), Vector3(0, 0.05, 0), Color(0.93, 0.9, 0.8))
	for k in 5:
		_box(Vector3(5.6, 0.03, 0.1), Vector3(0, 0.1, -1.6 + k * 0.8), Color(0.82, 0.78, 0.68))
	_ell(Vector3(0.8, 0.9, 0.7), Vector3(-1.5, 0.6, 0.3), Color(0.5, 0.5, 0.52), 8, 5)
	_ell(Vector3(0.5, 0.45, 0.5), Vector3(-0.4, 0.35, -0.5), Color(0.58, 0.58, 0.6), 8, 5)
	_ell(Vector3(0.6, 1.2, 0.5), Vector3(1.6, 0.8, 0.6), Color(0.45, 0.45, 0.48), 8, 5)
	_cyl(0.12, 0.16, 1.6, Vector3(2.4, 0.8, -1.4), Color(0.4, 0.26, 0.16), Vector3(0, 0, -12), 6)
	_sway = 0.08
	_ball(0.9, Vector3(2.6, 2.1, -1.4), Color(0.9, 0.3, 0.2), 8, 5)
	_ball(0.6, Vector3(1.9, 1.8, -1.1), Color(0.95, 0.45, 0.2), 8, 5)
	_sway = 0.0
	_cyl(0.3, 0.36, 0.5, Vector3(-2.4, 0.3, -1.5), Color(0.6, 0.6, 0.6), Vector3(), 6)
	_cyl(0.0, 0.5, 0.35, Vector3(-2.4, 1.15, -1.5), Color(0.5, 0.5, 0.5), Vector3(), 6)
	_box(Vector3(0.4, 0.4, 0.4), Vector3(-2.4, 0.78, -1.5), Color(1.0, 0.9, 0.5))


# empilha transformacoes (para girar um grupo de pecas)
func _xf_push(pos: Vector3, rot: Vector3) -> void:
	_xf_stack.append(_xf)
	_xf = _local(pos, rot)


func _xf_pop() -> void:
	_xf = _xf_stack.pop_back()


# boia / aro simples deitado na parede
func _torus_flat(r: float, pos: Vector3, col: Color) -> void:
	for k in 10:
		var a: float = k * TAU / 10.0
		_ball(r * 0.3, pos + Vector3(cos(a) * r, sin(a) * r, 0), col if k % 2 == 0 else Color.white, 6, 4)


# ---------------------------------------------------- macicos de fundo
func p_mjungle() -> void:
	var g := Color(0.1, 0.48, 0.2)
	_sway = 0.05
	_blob(5.6, Vector3(0, 3.4, 0), g)
	_blob(4.3, Vector3(4.8, 2.7, 1.5), g.lightened(0.12))
	_blob(3.9, Vector3(-4.4, 2.5, -1.2), g.darkened(0.1))
	_sway = 0.0
	_cyl(0.26, 0.4, 9.5, Vector3(1.5, 4.7, -2.4), Color(0.5, 0.36, 0.2), Vector3(0, 0, -5), 5)
	_sway = 0.2
	for k in 5:
		var a: float = k * TAU / 5.0
		_box(Vector3(3.4, 0.1, 1.0), Vector3(2.0 + cos(a) * 1.5, 9.3, -2.4 - sin(a) * 1.5), Color(0.2, 0.66, 0.26), Vector3(0, a / DEG, -24))
	_sway = 0.0


func p_mforest() -> void:
	for k in 3:
		var x: float = (k - 1) * 4.6 + rand_range(-1.0, 1.0)
		var z: float = rand_range(-2.5, 2.5)
		var h: float = 8.0 + randf() * 5.0
		var g: Color = Color(0.08, 0.38, 0.22).lightened(randf() * 0.14)
		_cyl(0.3, 0.42, h * 0.3, Vector3(x, h * 0.15, z), Color(0.4, 0.26, 0.14), Vector3(), 5)
		_sway = 0.04
		_cyl(0.0, 2.9, h * 0.5, Vector3(x, h * 0.45, z), g, Vector3(), 6)
		_cyl(0.0, 2.2, h * 0.42, Vector3(x, h * 0.7, z), g.lightened(0.08), Vector3(), 6)
		_cyl(0.0, 1.4, h * 0.3, Vector3(x, h * 0.9, z), g.lightened(0.16), Vector3(), 6)
		_sway = 0.0


func p_mgrove() -> void:
	for k in 3:
		var x: float = (k - 1) * 5.0 + rand_range(-1.0, 1.0)
		var z: float = rand_range(-2.5, 2.5)
		var g: Color = Color(0.2, 0.55, 0.18).lightened(randf() * 0.15)
		_cyl(0.3, 0.45, 4.0, Vector3(x, 2.0, z), Color(0.45, 0.3, 0.16), Vector3(), 5)
		_sway = 0.05
		_blob(3.2, Vector3(x, 5.6, z), g, 0.85)
		_blob(2.2, Vector3(x + 1.6, 6.6, z + 0.6), g.lightened(0.1), 0.85)
		_sway = 0.0


func p_mdunes() -> void:
	var s := Color(0.9, 0.72, 0.42)
	_ell(Vector3(11.0, 3.2, 7.0), Vector3(0, -0.4, 0), s, 8, 4)
	_ell(Vector3(7.0, 2.2, 5.0), Vector3(7.5, -0.3, 3.0), s.lightened(0.08), 8, 4)
	if randf() < 0.4:
		_xf_push(Vector3(-3.0, 2.2, 0), Vector3())
		p_palm()
		_xf_pop()


func p_msakura() -> void:
	for k in 3:
		var x: float = (k - 1) * 4.8 + rand_range(-1.0, 1.0)
		var z: float = rand_range(-2.5, 2.5)
		var g: Color = [Color(1.0, 0.68, 0.82), Color(1.0, 0.8, 0.9), Color(0.96, 0.56, 0.74)][k]
		_cyl(0.28, 0.42, 3.6, Vector3(x, 1.8, z), Color(0.36, 0.22, 0.18), Vector3(0, 0, rand_range(-8.0, 8.0)), 5)
		_sway = 0.06
		_blob(3.0, Vector3(x, 5.0, z), g, 0.8)
		_blob(2.0, Vector3(x - 1.7, 5.8, z + 0.5), g.lightened(0.1), 0.8)
		_sway = 0.0


func p_finish() -> void:
	for sx in [-1.0, 1.0]:
		_cyl(0.4, 0.4, 7.0, Vector3(sx * (ROAD_EDGE + 0.5), 3.5, 0), Color(0.9, 0.2, 0.2))
	for k in 16:
		for r in 2:
			_box(Vector3(1.05, 0.8, 0.3), Vector3(-7.9 + k * 1.05, 6.0 + r * 0.8, 0), Color.white if (k + r) % 2 == 0 else Color(0.1, 0.1, 0.1))


func p_palm() -> void:
	_shadow(1.9, Vector3(1.0, 0, 0))
	var trunk := Color(0.6, 0.42, 0.24)
	var far: bool = _lod >= 1
	# tronco curvo em gomos (4 de perto, 2 de longe)
	var x := 0.0
	var segs := 2 if far else 4
	var sh: float = 5.2 / segs
	for k in segs:
		var lean: float = (4.0 + k * 5.0) if not far else (6.0 + k * 10.0)
		_cyl(0.3 - k * 0.04 * (4.0 / segs), 0.36 - k * 0.04 * (4.0 / segs), sh + 0.1, Vector3(x, sh * 0.5 + k * sh, 0), trunk if k % 2 == 0 else trunk.darkened(0.12), Vector3(0, 0, -lean), 5 if far else 7)
		x += sin(lean * DEG) * sh
	var top := Vector3(x, 5.25, 0)
	var nl := 5 if far else 7
	for i in nl:
		var a: float = i * TAU / nl
		var dir: Vector3 = Vector3(cos(a), 0, -sin(a))
		var g: Color = Color(0.18, 0.68, 0.28) if i % 2 == 0 else Color(0.25, 0.76, 0.3)
		_sway = 0.14
		if far:
			_box(Vector3(3.0, 0.1, 0.8), top + dir * 1.4 + Vector3(0, -0.15, 0), g, Vector3(0, a / DEG, -24))
		else:
			_box(Vector3(1.7, 0.1, 0.75), top + dir * 0.8 + Vector3(0, 0.1, 0), g, Vector3(0, a / DEG, -12))
			_box(Vector3(1.5, 0.09, 0.55), top + dir * 2.15 + Vector3(0, -0.4, 0), g.darkened(0.08), Vector3(0, a / DEG, -38))
	_sway = 0.0
	if not far:
		_ball(0.28, top + Vector3(0.3, -0.3, 0.2), Color(0.45, 0.28, 0.12))
		_ball(0.26, top + Vector3(-0.25, -0.35, -0.2), Color(0.4, 0.25, 0.1))


func p_umbrella() -> void:
	_shadow(2.1)
	var c: Color = [Color(0.95, 0.25, 0.3), Color(1.0, 0.75, 0.1), Color(0.2, 0.6, 0.95)][randi() % 3]
	_cyl(0.06, 0.06, 2.6, Vector3(0, 1.3, 0), Color.white, Vector3(), 4)
	_sway = 0.05
	_cyl(0.0, 2.0, 0.8, Vector3(0, 2.8, 0), c, Vector3(), 10)
	_sway = 0.0
	_box(Vector3(1.0, 0.08, 2.2), Vector3(1.4, 0.05, 0), c.lightened(0.4))


func p_ball() -> void:
	_ball(0.6, Vector3(0, 0.6, 0), Color(1.0, 0.4, 0.5))
	_cyl(1.2, 1.5, 0.9, Vector3(2.5, 0.45, 1.0), Color(0.9, 0.78, 0.5), Vector3(), 8)
	_cyl(0.0, 0.5, 0.8, Vector3(2.5, 1.3, 1.0), Color(0.9, 0.78, 0.5), Vector3(), 8)


func p_lighthouse() -> void:
	_shadow(4.0)
	for i in 5:
		_cyl(2.6 - i * 0.3, 2.9 - i * 0.3, 4.0, Vector3(0, 2.0 + i * 4.0, 0), Color.white if i % 2 == 0 else Color(0.9, 0.2, 0.2), Vector3(), 8)
	_cyl(1.6, 1.6, 2.0, Vector3(0, 21.0, 0), Color(1.0, 0.95, 0.5), Vector3(), 8)
	_cyl(0.0, 2.2, 2.0, Vector3(0, 23.0, 0), Color(0.9, 0.2, 0.2), Vector3(), 8)


func p_boat() -> void:
	_box(Vector3(2.4, 1.2, 7.0), Vector3(0, 0.5, 0), Color(0.95, 0.95, 0.95))
	_cyl(0.1, 0.1, 8.0, Vector3(0, 5.0, 0), Color(0.5, 0.35, 0.2), Vector3(), 4)
	_sway = 0.12
	_box(Vector3(0.08, 5.5, 3.5), Vector3(0, 5.2, 1.9), [Color(1.0, 0.4, 0.3), Color(1.0, 0.85, 0.2), Color.white][randi() % 3], Vector3(8, 0, 0))


func p_pyramid() -> void:
	var s := 22.0 + randf() * 14.0
	_cyl(0.0, s, s * 1.15, Vector3(0, s * 0.57, 0), Color(0.9, 0.72, 0.38), Vector3(), 4)
	_cyl(0.0, s * 0.45, s * 0.52, Vector3(s * 1.1, s * 0.26, s * 0.6), Color(0.86, 0.68, 0.36), Vector3(), 4)


func p_obelisk() -> void:
	_shadow(1.1)
	_cyl(0.45, 0.75, 7.0, Vector3(0, 3.5, 0), Color(0.85, 0.7, 0.45), Vector3(), 4)
	_cyl(0.0, 0.45, 0.9, Vector3(0, 7.45, 0), Color(1.0, 0.85, 0.3), Vector3(), 4)


func p_rock() -> void:
	_shadow(1.6)
	_ball(1.2, Vector3(0, 0.5, 0), Color(0.6, 0.58, 0.55))
	_ball(0.7, Vector3(1.3, 0.3, 0.4), Color(0.52, 0.5, 0.48))


func p_cactus() -> void:
	_shadow(0.9)
	var c := Color(0.25, 0.6, 0.3)
	_cyl(0.3, 0.4, 3.4, Vector3(0, 1.7, 0), c)
	_cyl(0.25, 0.25, 1.2, Vector3(0.75, 1.8, 0), c, Vector3(0, 0, 90), 5)
	_cyl(0.2, 0.25, 1.2, Vector3(1.2, 2.4, 0), c, Vector3(), 5)


func p_cypress() -> void:
	_shadow(1.3)
	_cyl(0.2, 0.2, 1.0, Vector3(0, 0.5, 0), Color(0.45, 0.3, 0.18), Vector3(), 4)
	_cyl(0.0, 1.1, 7.0, Vector3(0, 4.3, 0), Color(0.12, 0.42, 0.2))


func p_column() -> void:
	_shadow(1.0)
	var c := Color(0.95, 0.93, 0.88)
	_box(Vector3(1.5, 0.4, 1.5), Vector3(0, 0.2, 0), c)
	var h := 3.0 + randf() * 3.5
	_cyl(0.5, 0.55, h, Vector3(0, 0.4 + h * 0.5, 0), c, Vector3(), 8)
	if h > 5.0:
		_box(Vector3(1.5, 0.4, 1.5), Vector3(0, 0.6 + h, 0), c)


func p_coliseum() -> void:
	_shadow(24.0)
	var c := Color(0.9, 0.84, 0.72)
	for tier in 3:
		var y: float = tier * 6.0
		for i in 16:
			var a: float = i * TAU / 16.0
			if tier == 2 and i > 10:
				continue
			_cyl(0.9, 0.9, 5.0, Vector3(cos(a) * 20.0, y + 2.5, sin(a) * 20.0), c, Vector3(), 5)
		_cyl(21.0, 21.0, 1.0, Vector3(0, y + 5.5, 0), c.darkened(0.08), Vector3(), 16)
	_cyl(18.0, 18.0, 17.0, Vector3(0, 8.5, 0), Color(0.45, 0.4, 0.35), Vector3(), 16)


func p_arch() -> void:
	var c := Color(0.93, 0.9, 0.82)
	var w := ROAD_EDGE + 1.2
	for sx in [-1.0, 1.0]:
		_box(Vector3(2.0, 8.0, 2.4), Vector3(sx * w, 4.0, 0), c)
		_cyl(0.35, 0.35, 6.0, Vector3(sx * (w - 0.6), 3.0, 1.4), c.lightened(0.3))
	_box(Vector3(w * 2.0 + 3.0, 2.6, 2.6), Vector3(0, 9.3, 0), c)
	_box(Vector3(w * 2.0 + 4.0, 0.5, 3.0), Vector3(0, 10.8, 0), c.darkened(0.12))


func p_pine() -> void:
	_shadow(2.0)
	_cyl(0.28, 0.36, 1.6, Vector3(0, 0.8, 0), Color(0.45, 0.3, 0.18), Vector3(), 6)
	for i in 4:
		_sway = 0.03 + i * 0.03
		_cyl(0.0, 2.1 - i * 0.45, 2.2, Vector3(0, 2.2 + i * 1.25, 0), Color(0.1, 0.42 + i * 0.05, 0.2 + i * 0.02), Vector3(), 9)


func p_bush() -> void:
	_shadow(1.3)
	var g := Color(0.2, 0.6, 0.25)
	_ball(0.95, Vector3(0, 0.6, 0), g)
	_ball(0.7, Vector3(0.9, 0.45, 0.2), g.lightened(0.12))
	_ball(0.6, Vector3(-0.8, 0.4, -0.2), g.darkened(0.1))
	var f: Color = [Color(1.0, 0.4, 0.5), Color(1.0, 0.9, 0.3), Color.white, Color(0.75, 0.5, 1.0)][randi() % 4]
	for k in 5:
		var a: float = k * 1.3
		_cyl(0.16, 0.16, 0.08, Vector3(cos(a) * 0.6, 1.25 - (k % 2) * 0.25, sin(a) * 0.6), f, Vector3(40 * cos(a), 0, 40 * sin(a)), 6)


func p_castle() -> void:
	_shadow(15.0)
	var stone := Color(0.72, 0.72, 0.76)
	for i in 4:
		var x := 9.0 if i % 2 == 0 else -9.0
		var z := 9.0 if i < 2 else -9.0
		_cyl(2.6, 2.6, 14.0, Vector3(x, 7.0, z), stone, Vector3(), 8)
		_cyl(0.0, 3.3, 5.0, Vector3(x, 16.5, z), Color(0.85, 0.2, 0.25), Vector3(), 8)
		_sway = 0.2
		_box(Vector3(1.4, 0.8, 0.05), Vector3(x + 0.7, 19.8, z), Color(1.0, 0.85, 0.1))
		_sway = 0.0
	for k in 6:   # ameias em cima das muralhas
		for s in [-1.0, 1.0]:
			_box(Vector3(1.5, 1.2, 1.5), Vector3(-6.25 + k * 2.5, 9.6, s * 9.0), stone.lightened(0.08))
			_box(Vector3(1.5, 1.2, 1.5), Vector3(s * 9.0, 9.6, -6.25 + k * 2.5), stone.lightened(0.08))
	for k in 4:
		_box(Vector3(0.9, 1.6, 0.2), Vector3(-2.2 + k * 1.45, 13.0, 4.05), Color(0.25, 0.3, 0.45))
	_box(Vector3(18.0, 9.0, 1.5), Vector3(0, 4.5, 9.0), stone)
	_box(Vector3(18.0, 9.0, 1.5), Vector3(0, 4.5, -9.0), stone)
	_box(Vector3(1.5, 9.0, 18.0), Vector3(9.0, 4.5, 0), stone)
	_box(Vector3(1.5, 9.0, 18.0), Vector3(-9.0, 4.5, 0), stone)
	_box(Vector3(8.0, 18.0, 8.0), Vector3(0, 9.0, 0), stone.lightened(0.1))
	_cyl(0.0, 6.5, 6.0, Vector3(0, 21.0, 0), Color(0.3, 0.4, 0.8), Vector3(0, 45, 0), 4)
	_box(Vector3(3.0, 4.5, 0.3), Vector3(0, 2.25, 9.8), Color(0.4, 0.25, 0.12))


func p_cherry() -> void:
	_shadow(2.3)
	_cyl(0.25, 0.4, 2.6, Vector3(0, 1.3, 0), Color(0.35, 0.22, 0.18), Vector3(), 5)
	var pink := Color(1.0, 0.7, 0.82)
	_sway = 0.1
	_ball(1.7, Vector3(0, 3.7, 0), pink)
	_ball(1.2, Vector3(1.3, 3.2, 0.4), pink.lightened(0.2))
	_ball(1.1, Vector3(-1.1, 3.3, -0.6), pink.darkened(0.08))


func p_lantern() -> void:
	_shadow(0.8)
	var c := Color(0.6, 0.6, 0.62)
	_cyl(0.2, 0.3, 1.6, Vector3(0, 0.8, 0), c)
	_box(Vector3(0.8, 0.7, 0.8), Vector3(0, 1.95, 0), Color(1.0, 0.85, 0.45, 0.25))
	_cyl(0.0, 0.9, 0.6, Vector3(0, 2.6, 0), c, Vector3(0, 45, 0), 4)


func p_pagoda() -> void:
	_shadow(8.0)
	for i in 5:
		var s: float = 10.0 - i * 1.6
		_box(Vector3(s, 3.2, s), Vector3(0, 1.6 + i * 4.4, 0), Color(0.95, 0.92, 0.85))
		_cyl(s * 0.5, s * 0.98, 1.2, Vector3(0, 3.8 + i * 4.4, 0), Color(0.75, 0.15, 0.15), Vector3(0, 45, 0), 4)
	_cyl(0.05, 0.3, 4.0, Vector3(0, 24.0, 0), Color(1.0, 0.85, 0.2), Vector3(), 4)


func p_torii() -> void:
	var red := Color(0.9, 0.18, 0.15)
	var w := ROAD_EDGE + 1.0
	for sx in [-1.0, 1.0]:
		_cyl(0.45, 0.5, 8.5, Vector3(sx * w, 4.25, 0), red, Vector3(), 8)
		_box(Vector3(1.4, 0.6, 1.4), Vector3(sx * w, 0.3, 0), Color(0.15, 0.15, 0.15))
	_box(Vector3(w * 2.0 + 1.0, 0.6, 0.6), Vector3(0, 7.0, 0), red)
	_box(Vector3(w * 2.0 + 4.5, 0.8, 1.0), Vector3(0, 8.8, 0), red)
	_box(Vector3(w * 2.0 + 5.5, 0.35, 1.3), Vector3(0, 9.35, 0), Color(0.15, 0.15, 0.15))


func p_house() -> void:
	_shadow(4.8)
	var c: Color = [Color(1.0, 0.85, 0.6), Color(0.7, 0.85, 1.0), Color(1.0, 0.75, 0.8), Color(0.8, 0.95, 0.75)][randi() % 4]
	var roof: Color = [Color(0.85, 0.3, 0.25), Color(0.3, 0.45, 0.75), Color(0.55, 0.35, 0.25)][randi() % 3]
	_box(Vector3(6.0, 4.0, 6.0), Vector3(0, 2.0, 0), c)
	_box(Vector3(6.4, 0.3, 6.4), Vector3(0, 0.15, 0), c.darkened(0.25))
	# telhado de duas aguas (perfil triangular esticado)
	_extrude([Vector2(-3.6, 4.0), Vector2(0.0, 6.6), Vector2(3.6, 4.0), Vector2(3.6, 3.8), Vector2(-3.6, 3.8)], 6.8, 0.15, roof, Vector3(), Vector3(0, 90, 0))
	_box(Vector3(0.9, 1.8, 0.9), Vector3(1.6, 5.8, 1.2), Color(0.75, 0.4, 0.3))
	_box(Vector3(1.5, 2.6, 0.2), Vector3(0, 1.3, -3.0), Color.white)
	_box(Vector3(1.2, 2.3, 0.25), Vector3(0, 1.15, -3.02), Color(0.5, 0.3, 0.15))
	_ball(0.1, Vector3(0.4, 1.2, -3.2), Color(1.0, 0.85, 0.2))
	for sx in [-1.9, 1.9]:
		_box(Vector3(1.5, 1.5, 0.2), Vector3(sx, 2.5, -3.0), Color.white)
		_box(Vector3(1.15, 1.15, 0.25), Vector3(sx, 2.5, -3.02), Color(0.55, 0.82, 1.0))
		_box(Vector3(1.6, 0.25, 0.5), Vector3(sx, 1.65, -3.15), Color(0.9, 0.35, 0.4))
	_box(Vector3(2.0, 0.25, 1.2), Vector3(0, 0.12, -3.5), Color(0.7, 0.7, 0.72))


# ------------------------------------------------------------------ UI
func _find_font() -> void:
	for fp in ["res://fonte.ttf", "res://fonte.otf"]:
		if ResourceLoader.exists(fp):
			_font_data = load(fp)
			return
	var f := File.new()
	for p in ["/system/fonts/Roboto-Bold.ttf", "/system/fonts/Roboto-Regular.ttf", "/system/fonts/DroidSans-Bold.ttf",
			"/system/fonts/DroidSans.ttf", "/system/fonts/NotoSans-Regular.ttf",
			"/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "C:/Windows/Fonts/arialbd.ttf",
			"/System/Library/Fonts/Supplemental/Arial Bold.ttf"]:
		if f.file_exists(p):
			_font_data = DynamicFontData.new()
			_font_data.font_path = p
			return


func _font(size: int) -> Font:
	if _font_data == null:
		return null
	if not _fonts.has(size):
		var f := DynamicFont.new()
		f.font_data = _font_data
		f.size = size
		f.outline_size = int(max(2, size / 12))
		f.outline_color = UI_OUTLINE
		f.use_filter = true
		_fonts[size] = f
	return _fonts[size]


func _label(p: Node, txt: String, fs: int, col := Color.white) -> Label:
	var l := Label.new()
	l.text = txt
	if _font(fs):
		l.add_font_override("font", _font(fs))
	l.add_color_override("font_color", col)
	l.align = Label.ALIGN_CENTER
	p.add_child(l)
	return l


func _button(p: Node, txt: String, fs: int, col: Color, method: String, binds := []) -> Button:
	var b := Button.new()
	b.text = txt
	if _font(fs):
		b.add_font_override("font", _font(fs))
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = col
		if st == "pressed":
			sb.bg_color = col.darkened(0.2)
		elif st == "disabled":
			sb.bg_color = Color(0.45, 0.45, 0.5)
		sb.set_corner_radius_all(UI_RADIUS)
		for m in 4:
			sb.set_default_margin(m, 12)
		sb.border_width_bottom = 6
		sb.border_color = sb.bg_color.darkened(0.35)
		sb.shadow_size = 6
		sb.shadow_color = Color(0, 0, 0, 0.3)
		sb.anti_aliasing_size = 2
		if st == "focus":   # destaque bem visivel para controle remoto
			sb.draw_center = false
			sb.set_border_width_all(7)
			sb.border_color = Color.white
			sb.set_expand_margin_all(5)
		b.add_stylebox_override(st, sb)
	for fc in ["font_color", "font_color_hover", "font_color_pressed", "font_color_focus"]:
		b.add_color_override(fc, Color.white)      # texto branco e nitido em todos os botoes
	b.add_color_override("font_color_disabled", Color(0.85, 0.85, 0.9))
	b.connect("pressed", self, method, binds)
	p.add_child(b)
	var gloss := _panel(b, Color(1, 1, 1, 0.16), int(max(2, UI_RADIUS - 4)))   # brilho no topo do botao
	gloss.anchor_right = 1.0
	gloss.anchor_bottom = 0.45
	gloss.margin_left = 6
	gloss.margin_top = 5
	gloss.margin_right = -6
	return b


# encolhe a fonte ate o texto caber dentro do botao/cartao (nada de texto vazando)
func _fit_font(n: Control, txt: String, fs: int, room: float) -> void:
	if _font(fs) == null:
		return
	var s := fs
	while s > 12 and _font(s).get_string_size(txt).x + _font(s).outline_size * 2.0 > room:
		s -= 1
	n.add_font_override("font", _font(s))


func _panel(p: Node, col: Color, radius: int) -> Panel:
	var pn := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	pn.add_stylebox_override("panel", sb)
	pn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(pn)
	return pn


func _hud_card(p: Node, sk: float) -> HudCard:
	var hc := HudCard.new()
	hc.style = UI_LAYOUT
	hc.col = UI_DARK
	hc.acc = [Color(0.95, 0.12, 0.1), UI_ACCENT, Color(1.0, 0.85, 0.3), Color(1.0, 0.8, 0.25)][UI_LAYOUT]
	hc.seed_k = sk
	hc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(hc)
	return hc


func _ui_fx(p: Control) -> void:
	var fx := UiFx.new()
	fx.style = UI_LAYOUT
	fx.acc = UI_ACCENT
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full(p, fx)


# cards do placar vivos: brilham quando o numero muda, o tempo pisca no final
func _hud_fx(dt: float) -> void:
	var shown: int = int(max(0, run_coins - coin_air))
	if shown != hud_last_c:
		if hud_last_c >= 0:
			hud_p1.flash = 1.0
		hud_last_c = shown
	if info_lbl.text != hud_last_i:
		if hud_last_i != "":
			hud_p2.flash = 1.0
		hud_last_i = info_lbl.text
	var low: bool = state == PLAY and time_left <= 10.0 and time_left > 0.0
	hud_p3.warn = (0.5 + 0.5 * sin(t_all * 9.0)) * 0.6 if low else 0.0
	for hc in [hud_p1, hud_p2, hud_p3]:
		hc.t = t_all
		hc.flash = max(0.0, hc.flash - dt * 2.5)
		hc.update()
	coin_lbl.rect_pivot_offset = coin_lbl.rect_size * 0.5
	coin_lbl.rect_scale = Vector2.ONE * (1.0 + 0.16 * hud_p1.flash)
	if hud_ci.rect_scale.x > 1.0:
		hud_ci.rect_scale = Vector2.ONE * max(1.0, hud_ci.rect_scale.x - dt * 2.2)
	info_lbl.rect_pivot_offset = info_lbl.rect_size * 0.5
	info_lbl.rect_scale = Vector2.ONE * (1.0 + 0.05 * hud_p2.flash)
	time_lbl.rect_pivot_offset = time_lbl.rect_size * 0.5
	time_lbl.rect_scale = Vector2.ONE * (1.0 + (0.08 * max(0.0, sin(t_all * 9.0)) if low else 0.0))
	bar_deco.frac = bar.value
	bar_deco.update()


func _full(p: Node, c: Control) -> Control:
	p.add_child(c)
	c.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	return c


func _row(p: Node) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGN_CENTER
	hb.add_constant_override("separation", 14)
	p.add_child(hb)
	return hb


func _make_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var navy: Color = UI_DARK
	var gold := Color(1.0, 0.85, 0.15)
	# imagens opcionais: se o arquivo nao existir, o jogo desenha tudo por codigo
	logo_tex = _tex_mip("res://logo.png")
	tex_title = _tex_mip("res://titulo.png")
	tex_cover = _opt_tex("res://capa.png")
	for i in THEMES.size():
		tex_thumbs.append(_tex_mip("res://cena_%d.png" % i))

	# clarao colorido dos portais (por baixo do placar; escondido quando nao usa)
	fx_flash = ColorRect.new()
	fx_flash.color = Color(1, 1, 1, 0)
	fx_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_flash.visible = false
	_full(ui, fx_flash)
	# ---------- HUD do jogo ----------
	hud = _full(ui, Control.new())
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_logo = Logo.new()
	hud_logo.tex = logo_tex
	hud_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_logo.rect_size = Vector2(118, 82) if logo_tex else Vector2(64, 64)
	hud_logo.visible = false
	hud.add_child(hud_logo)
	hud_p1 = _hud_card(hud, 0.0)
	hud_p2 = _hud_card(hud, 0.45)
	exit_btn = _button(hud, "X", 30, Color(0.9, 0.3, 0.3), "_go_menu")
	exit_btn.focus_mode = Control.FOCUS_NONE
	exit_btn.rect_position = Vector2(16, 16)
	exit_btn.rect_size = Vector2(64, 64)
	exit_btn.visible = false      # na maquina nao existe mouse: nada de X na tela
	var ci := CoinIcon.new()
	ci.rect_position = Vector2(104, 24)
	ci.rect_size = Vector2(48, 48)
	hud.add_child(ci)
	ci.kind = COIN_KIND
	hud_ci = ci
	_coin_fly_make()
	_cred_fx_make()
	coin_lbl = _label(hud, "0", 44, [gold, Color(0.45, 1.0, 1.0), gold, Color(1.0, 0.86, 0.3)][COIN_KIND])
	coin_lbl.rect_position = Vector2(162, 20)
	info_lbl = _label(hud, "", [40, 32, 36, 30][UI_LAYOUT])
	hud_p3 = _hud_card(hud, 0.9)
	hud_clk = ClockIcon.new()
	hud_clk.rect_size = Vector2(48, 48)
	hud_clk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hud_clk)
	time_lbl = _label(hud, "0:00", [42, 36, 40, 36][UI_LAYOUT])
	time_w = time_lbl.get_minimum_size().x
	msg_lbl = _label(hud, "", 76, Color(1.0, 0.95, 0.3))
	say_bg = Panel.new()
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = Color(UI_DARK.r, UI_DARK.g, UI_DARK.b, 0.78)
	ssb.border_color = UI_ACCENT
	ssb.set_border_width_all(4)
	ssb.set_corner_radius_all(30)
	ssb.shadow_color = Color(0, 0, 0, 0.3)
	ssb.shadow_size = 6
	say_bg.add_stylebox_override("panel", ssb)
	say_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	say_bg.visible = false
	hud.add_child(say_bg)
	say_lbl = _label(say_bg, "", 40, Color(1.0, 0.95, 0.4))
	hint2_lbl = _label(hud, ACTION_HINT, 28, Color(1.0, 1.0, 1.0, 0.9))
	hint2_lbl.visible = MOSTRAR_DICA_BOTAO
	bar = ProgressBar.new()
	bar.percent_visible = false
	bar.max_value = 1.0
	bar.step = 0.001
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill := StyleBoxFlat.new()
	fill.bg_color = [Color(0.3, 0.85, 0.35), UI_ACCENT, Color(1.0, 0.8, 0.2), Color(1.0, 0.6, 0.3)][UI_LAYOUT]
	fill.set_corner_radius_all(12)
	bar.add_stylebox_override("fg", fill)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(navy.r, navy.g, navy.b, 0.5) if UI_LAYOUT != 2 else Color(1, 1, 1, 0.75)
	back.set_corner_radius_all(12)
	bar.add_stylebox_override("bg", back)
	hud.add_child(bar)
	for k in 7:      # risquinhos que mostram onde termina cada volta
		var tk := ColorRect.new()
		tk.color = Color(1, 1, 1, 0.85)
		tk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_child(tk)
		lap_ticks.append(tk)
	bar_deco = BarDeco.new()
	bar_deco.style = UI_LAYOUT
	bar_deco.acc = fill.bg_color.darkened(0.15)
	bar_deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(bar_deco)

	# ---------- menu: cada jogo tem a sua tela (UI_LAYOUT) ----------
	# 0 = faixa de corrida embaixo | 1 = painel lateral neon | 2 = bolhas nas nuvens | 3 = cartoes-postais na onda
	menu = _full(ui, Control.new())
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_fx(menu)
	var L: int = UI_LAYOUT
	theme_box = null
	var card := Vector2(204, CARD_H)
	var name_col := Color.white
	if L == 1:
		var side := ColorRect.new()
		side.color = Color(navy.r, navy.g, navy.b, 0.84)
		menu.add_child(side)
		side.set_anchors_and_margins_preset(Control.PRESET_LEFT_WIDE)
		side.margin_right = 400
		for e in [[400, 408, Color(UI_ACCENT.r, UI_ACCENT.g, UI_ACCENT.b, 0.35)], [401, 405, UI_ACCENT], [402, 404, Color.white]]:
			var edge := ColorRect.new()
			edge.color = e[2]
			menu.add_child(edge)
			edge.set_anchors_and_margins_preset(Control.PRESET_LEFT_WIDE)
			edge.margin_left = e[0]
			edge.margin_right = e[1]
		var sv2 := VBoxContainer.new()
		sv2.add_constant_override("separation", 6)
		menu.add_child(sv2)
		sv2.set_anchors_and_margins_preset(Control.PRESET_LEFT_WIDE)
		sv2.margin_left = 16
		sv2.margin_right = 384
		sv2.margin_top = 126
		sv2.margin_bottom = -6
		title_node = _title_node(sv2, 92, 60)
		theme_box = sv2
		card = Vector2(368, 82)
		sub_lbl = _label(menu, SUBTITLE, 22)
		var bv := VBoxContainer.new()
		bv.add_constant_override("separation", 8)
		menu.add_child(bv)
		bv.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_WIDE)
		bv.margin_left = 420
		bv.margin_right = -12
		bv.margin_top = -204
		bv.margin_bottom = -10
		bv.alignment = BoxContainer.ALIGN_END
		hint_lbl = _label(bv, "", 34, Color(1.0, 0.95, 0.4))
		pick_row = _row(bv)
		kid_row = _row(bv)
		veh_box = _row(bv)
	else:
		if L == 0:
			var top := ColorRect.new()
			top.color = Color(navy.r, navy.g, navy.b, 0.55)
			menu.add_child(top)
			top.set_anchors_and_margins_preset(Control.PRESET_TOP_WIDE)
			top.margin_bottom = 150
		var tv := VBoxContainer.new()
		tv.add_constant_override("separation", 0)
		menu.add_child(tv)
		tv.set_anchors_and_margins_preset(Control.PRESET_TOP_WIDE)
		tv.margin_top = 6 if L == 0 else 14
		title_node = _title_node(tv, 104 if L == 0 else 128, 76)
		sub_lbl = _label(tv, SUBTITLE, 26)
		var st1 := Stripe.new()
		st1.kind = UI_STRIPE
		st1.col = UI_ACCENT if L != 3 else Color(0.1, 0.72, 0.85)
		st1.flip = true
		st1.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu.add_child(st1)
		st1.set_anchors_and_margins_preset(Control.PRESET_TOP_WIDE)
		st1.margin_top = 150 if L == 0 else 0
		st1.margin_bottom = st1.margin_top + (12 if L != 3 else 16)
		var band_h: int = [334, 0, 232, 262][L]
		var bot := ColorRect.new()
		menu_bot = bot
		bot.color = [Color(navy.r, navy.g, navy.b, 0.7), Color(), Color(1, 1, 1, 0.3), Color(navy.r, navy.g, navy.b, 0.78)][L]
		menu.add_child(bot)
		bot.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_WIDE)
		bot.margin_top = -band_h
		var st2 := Stripe.new()
		st2.kind = UI_STRIPE
		st2.col = UI_ACCENT if L != 3 else Color(navy.r, navy.g, navy.b, 1.0)
		st2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu.add_child(st2)
		st2.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_WIDE)
		st2.margin_top = -band_h - (12 if L != 3 else 16)
		st2.margin_bottom = -band_h
		if L == 0:
			var cc := CenterContainer.new()
			menu.add_child(cc)
			cc.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_WIDE)
			cc.margin_top = -334
			var vb := VBoxContainer.new()
			vb.add_constant_override("separation", 8 if MODELS.size() > 1 else 10)
			cc.add_child(vb)
			hint_lbl = _label(vb, "", 34, Color(1.0, 0.95, 0.4))
			pick_row = _row(vb)
			kid_row = _row(vb)
			theme_box = _row(vb)
			veh_box = _row(vb)
		else:
			# cartoes soltos (posicionados em _layout): bolhas em arco ou postais inclinados
			if MODELS.size() > 1:
				var vb2 := VBoxContainer.new()
				vb2.add_constant_override("separation", 6)
				vb2.alignment = BoxContainer.ALIGN_CENTER
				menu.add_child(vb2)
				hint_box = vb2
				hint_lbl = _label(vb2, "", 32, Color(1.0, 0.95, 0.4))
				pick_row = _row(vb2)
				pick_row.alignment = BoxContainer.ALIGN_CENTER
				kid_row = _row(vb2)
			else:
				var hb2 := _row(menu)
				hb2.add_constant_override("separation", 12)
				hint_box = hb2
				hint_lbl = _label(hb2, "", 32, Color(1.0, 0.95, 0.4))
				pick_row = hb2
				kid_row = _row(hb2)
			theme_box = Control.new()
			theme_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_full(menu, theme_box)
			card = Vector2(166, 166) if L == 2 else Vector2(204, CARD_H)
			if L == 3:
				name_col = UI_DARK
	var lg := Logo.new()
	lg.tex = logo_tex
	if logo_tex:
		lg.rect_position = Vector2(18, 14) if L != 1 else Vector2(120, 8)
		lg.rect_size = Vector2(174, 120) if L != 1 else Vector2(160, 110)
	else:
		lg.rect_position = Vector2(22, 18)
		lg.rect_size = Vector2(64, 64)
		var br := _label(menu, MARCA, 20)
		br.rect_position = Vector2(14, 86)
	menu.add_child(lg)
	menu_logo = lg
	_vista_make()
	# botoes de cor / de carro
	var np: int = MODELS.size() if MODELS.size() > 1 else COLORS.size()
	var row_w: float = [TELA.x - 48.0, TELA.x - 448.0, TELA.x - 48.0, TELA.x - 48.0][L]
	var bw: float = min(178.0 if L == 0 else 168.0, (row_w - 14.0 * (np - 1)) / np)
	for i in np:
		var pb: Button
		if MODELS.size() > 1:
			pb = _veh_card(i, veh_box if L < 2 else theme_box, name_col)
		else:
			pb = _button(pick_row, "", 22, COLORS[i], "_pick_press", [i])
			pb.rect_min_size = [Vector2(120, 52), Vector2(110, 56), Vector2(62, 62), Vector2(60, 60)][L]
			if L >= 2:      # botoes redondos (baloes / boias)
				_round_button(pb, 31)
				if L == 3:
					var hole := _panel(pb, Color(1, 1, 1, 0.9), 12)
					hole.rect_position = Vector2(19, 17)
					hole.rect_size = Vector2(22, 22)
		pb.connect("focus_entered", self, "_pick", [i])
		pick_btns.append(pb)
	if MODELS.size() > 1:
		pick_row.visible = false
		if veh_box:
			veh_box.add_constant_override("separation", 14 if L == 0 else 12)
	# quem vai pilotar: menino ou menina (retrato + nome)
	for g in 2:
		var kbt := _button(kid_row, ["MENINO", "MENINA"][g], 30, [Color(0.18, 0.5, 1.0), Color(1.0, 0.34, 0.66)][g], "_kid_press", [g])
		kbt.rect_min_size = [Vector2(262, 96), Vector2(240, 94), Vector2(248, 94), Vector2(248, 94)][L]
		var ptx := _opt_tex("res://piloto_%s.png" % ["menino", "menina"][g])
		if ptx:
			kbt.icon = ptx
		_fit_font(kbt, kbt.text, 30, kbt.rect_min_size.x - 34.0 - (ptx.get_width() + 6.0 if ptx else 0.0))
		kbt.connect("focus_entered", self, "_kid_focus", [g])
		kid_btns.append(kbt)
	kid_row.add_constant_override("separation", 40)
	kid_row.visible = false
	cred_lbl = _label(menu, "", 30, gold)
	# cartoes dos cenarios
	for i in THEMES.size():
		var th: Dictionary = THEMES[i]
		var holder: Control = theme_box
		if L == 0:
			holder = VBoxContainer.new()
			theme_box.add_child(holder)
		var b := _button(holder, "", 30, th.btn if L != 3 else Color(0.98, 0.98, 0.95), "_try_start", [i])
		b.connect("focus_entered", self, "_theme_focus", [i])
		b.rect_min_size = card
		b.rect_size = card
		var img_r := Rect2(8, 8, card.x - 16, card.y - 52)
		var name_r := Rect2(0, card.y - 44, card.x, 38)
		var name_fs := 28
		if L == 1:
			img_r = Rect2(7, 7, 118, 62)
			name_r = Rect2(132, 4, 230, 34)
			name_fs = 26
		elif L == 2:
			_round_button(b, 83)
			img_r = Rect2(27, 20, 112, 72)
			name_r = Rect2(0, 96, card.x, 30)
			name_fs = 22
		elif L == 3:
			_round_button(b, 8)
			img_r = Rect2(10, 10, card.x - 20, card.y - 56)
			name_fs = 26
		var ic := ThemeIcon.new()
		ic.kind = i
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if tex_thumbs[i]:      # miniatura de verdade do cenario
			var th_img := TextureRect.new()
			th_img.texture = tex_thumbs[i]
			th_img.expand = true
			th_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			th_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
			th_img.rect_position = img_r.position
			th_img.rect_size = img_r.size
			b.add_child(th_img)
			ic.has_img = true
			ic.rect_position = img_r.position
			ic.rect_size = img_r.size
		else:
			ic.rect_position = img_r.position + Vector2((img_r.size.x - img_r.size.y * 1.25) * 0.5, 0)
			ic.rect_size = Vector2(img_r.size.y * 1.25, img_r.size.y)
		b.add_child(ic)
		var nl := _label(b, th.name, name_fs, name_col)
		nl.clip_text = true
		_fit_font(nl, th.name, name_fs, name_r.size.x - 14.0)
		if L == 3:      # texto escuro sobre o postal branco: sem contorno pesado
			nl.add_color_override("font_outline_modulate", Color(1, 1, 1, 0.0))
		nl.rect_position = name_r.position
		nl.rect_size = name_r.size
		var s := Stars.new()
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if L == 0:
			s.rect_min_size = Vector2(120, 32)
			holder.add_child(s)
		elif L == 1:
			s.rect_position = Vector2(196, 42)
			s.rect_size = Vector2(100, 28)
			b.add_child(s)
		elif L == 2:
			s.rect_position = Vector2(43, 128)
			s.rect_size = Vector2(80, 22)
			b.add_child(s)
		else:
			s.rect_size = Vector2(110, 30)
			theme_box.add_child(s)
		theme_btns.append(b)
		theme_icons.append(ic)
		theme_names.append(nl)
		theme_stars.append(s)
	# a navegacao e feita pelo volante/setas em _menu_nav (funciona em fila, lista ou arco)
	for b in pick_btns + theme_btns + kid_btns:
		var me: NodePath = b.get_path()
		b.focus_neighbour_left = me
		b.focus_neighbour_right = me
		b.focus_neighbour_top = me
		b.focus_neighbour_bottom = me
		b.focus_next = me
		b.focus_previous = me
	# ---------- tela de resultado ----------
	result = _full(ui, Control.new())
	var dim: ColorRect = _full(result, ColorRect.new())
	dim.color = Color(navy.r, navy.g, navy.b, 0.45)
	_ui_fx(result)
	var rc: CenterContainer = _full(result, CenterContainer.new())
	var rcard := PanelContainer.new()
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(navy.r, navy.g, navy.b, 0.85) if L != 2 else Color(1, 1, 1, 0.93)
	csb.set_corner_radius_all([36, 6, 70, 26][L])
	csb.set_border_width_all([6, 4, 0, 8][L])
	csb.border_color = UI_ACCENT if L != 3 else Color.white
	if L == 1:      # neon: brilho em volta
		csb.shadow_color = Color(UI_ACCENT.r, UI_ACCENT.g, UI_ACCENT.b, 0.45)
		csb.shadow_size = 18
	elif L == 2:
		csb.shadow_color = Color(0.1, 0.3, 0.7, 0.3)
		csb.shadow_size = 12
	for m in 4:
		csb.set_default_margin(m, 34 if L != 2 else 44)
	rcard.add_stylebox_override("panel", csb)
	rc.add_child(rcard)
	# onde o cartao fica: no meio, de lado, no alto ou embaixo
	if L == 2:
		rc.anchor_bottom = 0.82
	elif L == 3:
		rc.anchor_top = 0.3
		dim.color = Color(navy.r, navy.g, navy.b, 0.25)
	var rv := VBoxContainer.new()
	rv.add_constant_override("separation", 14)
	rcard.add_child(rv)
	res_title = _label(rv, "", 56 if L != 1 else 34, Color(1.0, 0.9, 0.3) if L != 2 else Color(1.0, 0.62, 0.1))
	var stars_host: Control = rv
	if L == 3:      # estrelas e moedas lado a lado
		stars_host = _row(rv)
	res_stars = Stars.new()
	if L == 2:
		res_stars.off = Color(0.55, 0.68, 0.85, 0.45)
	res_stars.rect_min_size = Vector2(420, 120) if L != 3 else Vector2(330, 96)
	stars_host.add_child(res_stars)
	res_coins = _label(stars_host, "", 44, gold if L != 2 else Color(0.95, 0.6, 0.05))
	var rb := _row(rv)
	menu_btn = _button(rb, "Continuar" if modo_ficha else "Menu", 36, Color(0.35, 0.55, 0.95), "_go_menu")
	menu_btn.rect_min_size = Vector2(260, 96)
	again_btn = _button(rb, "De novo", 36, Color(1.0, 0.6, 0.15), "_again")
	again_btn.rect_min_size = Vector2(220, 96)
	next_btn = _button(rb, "Próxima", 36, Color(0.3, 0.8, 0.35), "_next")
	next_btn.rect_min_size = Vector2(220, 96)
	back_lbl = _label(rv, "", 26, Color(1, 1, 1, 0.8))      # contagem para voltar ao inicio

	step_bar = StepBar.new()
	step_bar.acc = UI_ACCENT
	step_bar.dark = UI_DARK
	step_bar.f_num = _font(30)
	step_bar.f_txt = _font(21)
	step_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(step_bar)
	nav_arrows = NavArrows.new()
	nav_arrows.col = UI_ACCENT
	nav_arrows.dark = UI_OUTLINE
	nav_arrows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full(menu, nav_arrows)
	splash = _full(ui, Control.new())
	var sbg: ColorRect = _full(splash, ColorRect.new())
	sbg.color = UI_DARK
	if tex_cover:
		var cov := TextureRect.new()
		cov.texture = tex_cover
		cov.expand = true
		cov.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_full(splash, cov)
		var veil: ColorRect = _full(splash, ColorRect.new())
		veil.color = Color(UI_DARK.r, UI_DARK.g, UI_DARK.b, 0.6)
	if L >= 2:      # faixa decorativa do jogo em cima e embaixo
		for fl in [true, false]:
			var sst := Stripe.new()
			sst.kind = UI_STRIPE
			sst.col = Color(0.1, 0.72, 0.85) if L == 3 else Color.white
			sst.flip = fl
			splash.add_child(sst)
			sst.set_anchors_and_margins_preset(Control.PRESET_TOP_WIDE if fl else Control.PRESET_BOTTOM_WIDE)
			sst.margin_top = 0 if fl else -22
			sst.margin_bottom = 22 if fl else 0
	var sc: CenterContainer = _full(splash, CenterContainer.new())
	var sv: BoxContainer = VBoxContainer.new()
	if L == 1:      # logo de um lado, titulo do outro
		sv = HBoxContainer.new()
		sv.alignment = BoxContainer.ALIGN_CENTER
	sv.add_constant_override("separation", 8 if L != 1 else 40)
	sc.add_child(sv)
	var big := Logo.new()
	big.tex = logo_tex
	big.rect_min_size = [Vector2(450, 310), Vector2(380, 262), Vector2(350, 240), Vector2(400, 276)][L] if logo_tex else Vector2(230, 230)
	big.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	big.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var tbox: BoxContainer = sv
	if L == 1:
		sv.add_child(big)
		tbox = VBoxContainer.new()
		tbox.alignment = BoxContainer.ALIGN_CENTER
		sv.add_child(tbox)
	elif L != 2:
		sv.add_child(big)
	if logo_tex == null:
		_label(tbox, MARCA, 64)
	if L != 2:
		_label(tbox, "apresenta", 28, Color(0.75, 0.88, 1.0))
	if tex_title:
		var st := TextureRect.new()
		st.texture = tex_title
		st.expand = true
		st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		st.rect_min_size = [Vector2(900, 150), Vector2(700, 170), Vector2(980, 230), Vector2(960, 200)][L]
		tbox.add_child(st)
	else:
		_label(tbox, TITLE, 60, gold)
	if L == 2:      # no aviao o titulo vem em cima e a marca assina embaixo
		_label(sv, "um jogo", 26, Color(0.9, 0.96, 1.0))
		sv.add_child(big)
	# barra da abertura: so aparece se a preparacao passar do tempo da abertura (TV box)
	boot_bar = ProgressBar.new()
	boot_bar.percent_visible = false
	boot_bar.max_value = 1.0
	boot_bar.step = 0.001
	var bf := StyleBoxFlat.new()
	bf.bg_color = UI_ACCENT
	bf.set_corner_radius_all(8)
	boot_bar.add_stylebox_override("fg", bf)
	var bb := StyleBoxFlat.new()
	bb.bg_color = Color(1, 1, 1, 0.18)
	bb.set_corner_radius_all(8)
	boot_bar.add_stylebox_override("bg", bb)
	boot_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	splash.add_child(boot_bar)
	boot_lbl = _label(splash, "PREPARANDO OS CENÁRIOS", 24, Color(1, 1, 1, 0.85))
	boot_bar.visible = false
	boot_lbl.visible = false
	splash.visible = false


# titulo do jogo: a imagem titulo.png ou, se ela nao existir, o nome escrito
# tela de carregamento: foto do mundo, nome, barra e a dica de como jogar
func _make_load_ui() -> void:
	load_box = _full(ui, Control.new())
	var bg := ColorRect.new()
	bg.color = UI_DARK
	_full(load_box, bg)
	_ui_fx(load_box)
	load_pic = TextureRect.new()
	load_pic.expand = true
	load_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	load_box.add_child(load_pic)
	load_name = _label(load_box, "", 64, UI_ACCENT)
	load_txt = _label(load_box, "PREPARANDO...", 30)
	load_bar = ProgressBar.new()
	load_bar.percent_visible = false
	load_bar.max_value = 1.0
	load_bar.step = 0.001
	var lf := StyleBoxFlat.new()
	lf.bg_color = UI_ACCENT
	lf.set_corner_radius_all(11)
	load_bar.add_stylebox_override("fg", lf)
	var lb := StyleBoxFlat.new()
	lb.bg_color = Color(1, 1, 1, 0.18)
	lb.set_corner_radius_all(11)
	load_bar.add_stylebox_override("bg", lb)
	load_box.add_child(load_bar)
	load_tip = _label(load_box, "", 30, Color(1, 1, 1, 0.92))
	load_tip.visible = false
	load_box.visible = false


func _title_node(p: Node, h: int, fs: int) -> Control:
	if tex_title:
		var ti := TextureRect.new()
		ti.texture = tex_title
		ti.expand = true
		ti.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ti.rect_min_size = Vector2(0, h)
		ti.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(ti)
		return ti
	return _label(p, TITLE, fs, Color(1.0, 0.85, 0.15))


# troca os cantos de um botao (bolhas, boias, postais)
func _round_button(b: Button, r: int) -> void:
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb: StyleBoxFlat = b.get_stylebox(st)
		sb.set_corner_radius_all(r)
	var gl: Panel = b.get_child(0)
	var gsb: StyleBoxFlat = gl.get_stylebox("panel")
	gsb.set_corner_radius_all(int(max(2, r - 4)))
	gl.visible = r < 40


# cartao do veiculo na escolha: foto de estudio do proprio veiculo (com o piloto
# escolhido) e o nome embaixo. Todos lado a lado: volante para a esquerda/direita
# passa de um para o outro, o botao confirma.
func _veh_card(i: int, holder: Control, name_col: Color) -> Button:
	var L: int = UI_LAYOUT
	var n: int = MODELS.size()
	var col: Color = MODELS[i].col
	var card: Vector2 = [Vector2(min(204.0, (TELA.x - 48.0 - 14.0 * (n - 1)) / n), 150), Vector2(156, 132), Vector2(166, 166), Vector2(204, CARD_H)][L]
	var b := _button(holder, "", 26, col.darkened(0.12) if L != 3 else Color(0.98, 0.98, 0.95), "_pick_press", [i])
	b.rect_min_size = card
	b.rect_size = card
	var img_r := Rect2(7, 7, card.x - 14, card.y - 50)
	var name_r := Rect2(0, card.y - 44, card.x, 36)
	var name_fs := 26
	var back: Color = col.lightened(0.55)
	if L == 1:
		img_r = Rect2(6, 6, card.x - 12, card.y - 44)
		name_r = Rect2(0, card.y - 39, card.x, 32)
		name_fs = 24
		back = col.lightened(0.45)
	elif L == 2:
		_round_button(b, 83)
		img_r = Rect2(13, 22, 140, 88)
		name_r = Rect2(0, 108, card.x, 32)
		name_fs = 22
		back = Color(1, 1, 1, 0.0)
	elif L == 3:
		_round_button(b, 8)
		img_r = Rect2(10, 10, card.x - 20, card.y - 56)
		back = Color(0.55, 0.85, 0.98)
	if back.a > 0.0:      # fundo clarinho da "foto"
		var bk := _panel(b, back, 4 if L == 3 else 10)
		bk.rect_position = img_r.position
		bk.rect_size = img_r.size
	var im := TextureRect.new()
	im.expand = true
	im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	im.mouse_filter = Control.MOUSE_FILTER_IGNORE
	im.rect_position = img_r.position
	im.rect_size = img_r.size
	b.add_child(im)
	veh_imgs.append(im)
	veh_base.append(img_r.position)
	var nl := _label(b, MODELS[i].name, name_fs, name_col)
	nl.clip_text = true
	nl.valign = Label.VALIGN_CENTER
	_fit_font(nl, MODELS[i].name, name_fs, name_r.size.x - 16.0)
	if L == 3:
		nl.add_color_override("font_outline_modulate", Color(1, 1, 1, 0.0))
	nl.rect_position = name_r.position
	nl.rect_size = name_r.size
	return b


# fotos dos veiculos com o piloto escolhido (so as do menino ou da menina ficam na memoria)
func _veh_thumbs() -> void:
	if veh_kid == kid_g or veh_imgs.empty():
		return
	veh_kid = kid_g
	for i in veh_imgs.size():
		var tx := _tex_mip("res://veiculo_%d_%d.png" % [kid_g, i])
		if tx == null:
			tx = _tex_mip("res://veiculo_0_%d.png" % i)
		veh_imgs[i].texture = tx


# escolhe no menu virando o volante (ou setas / D-pad): vale para fila, lista e arco
func _menu_nav(dt: float) -> void:
	var k := _read_steer() if not touching else 0.0
	k += Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	var dir := _nav_step(dt, k)
	if dir == 0:
		return
	if sel_step == 0:
		return
	var list: Array = kid_btns if sel_step == 3 else (pick_btns if sel_step == 1 else theme_btns)
	var cur: int = list.find(menu.get_focus_owner())
	if cur >= 0:
		list[int(clamp(cur + dir, 0, list.size() - 1))].grab_focus()


func _show_splash() -> void:
	state = SPLASH
	menu.visible = false
	hud.visible = false      # nada de placar/resultado por baixo da abertura
	result.visible = false
	att.visible = false
	load_box.visible = false
	splash.visible = true
	splash.raise()      # a abertura fica por cima de todas as telas
	splash.modulate.a = 1.0
	splash_tw = create_tween()
	splash_tw.tween_interval(2.6)
	splash_tw.tween_callback(self, "_splash_out")


# a abertura so some quando tudo estiver pronto (enquanto isso mostra a barra)
func _splash_out() -> void:
	if state != SPLASH:
		splash.visible = false
		return
	if building or booting or player == null:
		splash_wait = true
		return
	if splash_tw and splash_tw.is_valid():
		splash_tw.kill()
	_after_splash()      # a vitrine (ou o menu) ja comeca por baixo: a abertura some revelando ela
	splash_tw = create_tween()
	splash_tw.tween_property(splash, "modulate:a", 0.0, 0.5)
	splash_tw.tween_callback(splash, "hide")


# Monta tudo uma vez so, na abertura: os cenarios (cada um fica guardado), todos os veiculos com
# os dois pilotos, os sons de ambiente, e mostra cada material e efeito uma vez para a GPU
# compilar os shaders agora. Depois disso nada mais e montado durante o jogo.
func _boot() -> void:
	var start_i := theme_i
	for k in THEMES.size():      # sons de ambiente (trocar de cenario no menu nao carrega nada)
		amb_cache[k] = _ogg("res://ambiente_%d.ogg" % k)
	if not PRECARREGAR:
		_open(start_i, 40.0, "")
		return
	booting = true
	var order := []
	for k in THEMES.size():
		if k != start_i:
			order.append(k)
	order.append(start_i)      # o do menu por ultimo: ja fica montado e em uso
	boot_total = order.size() + 2
	for k in order.size():
		boot_n = k
		yield(_build_world(order[k]), "completed")
	boot_n = order.size()
	for k in order:      # monta uma partida de cada cenario: as pecas da pista (portais, correntes...) ficam prontas
		_world_use(k)
		_reset_run(k, 40.0)
		yield(get_tree(), "idle_frame")
	_open(start_i, 40.0, "")
	yield(_prebuild(), "completed")
	boot_n = order.size() + 1
	yield(_warm(), "completed")
	boot_n = boot_total
	booting = false
	if splash_wait:
		splash_wait = false
		_splash_out()


# todos os veiculos com menino e menina: as malhas ficam guardadas (trocar no menu e instantaneo)
func _prebuild() -> void:
	var keep_m := model_i
	var keep_g := kid_g
	for g in 2:
		kid_g = g
		for m in MODELS.size():
			model_i = m
			_respawn_player()
			load_k = float(g * MODELS.size() + m + 1) / (2.0 * MODELS.size())
			yield(get_tree(), "idle_frame")
	model_i = keep_m
	kid_g = keep_g
	_respawn_player()
	yield(get_tree(), "idle_frame")


const GLYPHS := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyzÁÂÃÀÉÊÍÓÔÕÚÜÇáâãàéêíóôõúüç0123456789+-!?.,:;%/()°ºª'\" •x×"


# "aquece" a GPU: cada material e cada efeito aparece uma vez na frente da camera, escondido
# pela abertura. A Mali compila o shader agora e o primeiro estouro/moeda/arco nao engasga.
func _warm() -> void:
	for fk in ["fin_podium", "fin_trophy", "fin_balloon", "fin_rainbow", "fin_pjump", "fin_dolphin"]:
		if has_method("m_" + fk):
			_mesh_of(fk)
	var mats := {}
	_warm_scan(self, mats)
	var extra := [gmat, ghost_mat, umat, vmat, smat, glow_mat, star_mat, blob_mat, boom_ring_mat, fauna_mat]
	if has_method("_warm_extra"):
		extra += call("_warm_extra")
	var cube := CubeMesh.new()
	cube.size = Vector3(0.4, 0.4, 0.4)
	for m in extra:
		if m and not mats.has(m):
			mats[m] = cube
	var o: Vector3 = cam.global_transform.origin
	var b: Basis = cam.global_transform.basis
	var root := Spatial.new()
	add_child(root)
	var k := 0
	for m in mats:
		var mi := MeshInstance.new()
		mi.mesh = mats[m]
		mi.material_override = m
		root.add_child(mi)
		var at: Vector3 = o - b.z * 7.0 + b.x * ((k % 9) - 4) * 0.7 + b.y * ((k / 9) % 5 - 2) * 0.7
		mi.global_transform = Transform(Basis().scaled(Vector3.ONE * 0.02), at)
		k += 1
	var parts := []
	_warm_parts(self, parts)
	var saved := []
	for q in parts:
		var cp: CPUParticles = q
		saved.append([cp, cp.global_transform, cp.emitting, cp.visible])
		cp.visible = true
		cp.global_transform = Transform(cp.global_transform.basis, o - b.z * 8.0)
		cp.restart()
	for f in 3:
		yield(get_tree(), "idle_frame")
	for sv in saved:
		var cp2: CPUParticles = sv[0]
		if is_instance_valid(cp2):
			cp2.global_transform = sv[1]
			cp2.restart()      # apaga as particulas do aquecimento (senao ficavam congeladas e viravam manchas na pista)
			cp2.emitting = sv[2]
			cp2.visible = sv[3]
	root.queue_free()
	for fs in _fonts:      # letras de todos os tamanhos ja desenhadas
		(_fonts[fs] as Font).get_string_size(GLYPHS)


func _warm_scan(n: Node, mats: Dictionary) -> void:
	if n is MeshInstance and n.mesh != null:
		var mi: MeshInstance = n
		if mi.material_override:
			if not mats.has(mi.material_override):
				mats[mi.material_override] = mi.mesh
		else:
			for si in mi.mesh.get_surface_count():
				var sm: Material = mi.get_surface_material(si)
				if sm == null:
					sm = mi.mesh.surface_get_material(si)
				if sm and not mats.has(sm):
					mats[sm] = mi.mesh
	for c in n.get_children():
		_warm_scan(c, mats)


func _warm_parts(n: Node, out: Array) -> void:
	if n is CPUParticles:
		out.append(n)
	for c in n.get_children():
		_warm_parts(c, out)


# guarda o cenario montado (fora da cena) e poe outro ja pronto no lugar
func _world_park() -> void:
	if world == null or world_theme < 0:
		return
	var w := {"w": world, "chunks": chunks.duplicate(), "items": items.duplicate(), "fauna": fauna.duplicate(), "fs": fa_splash, "ff": fa_foam}
	if has_method("_world_save"):
		w["x"] = call("_world_save")
	worlds[world_theme] = w
	if world.get_parent() == self:
		remove_child(world)


func _world_use(i: int) -> void:
	_world_park()
	var w: Dictionary = worlds[i]
	world = w.w
	add_child(world)
	chunks = w.chunks.duplicate()
	items = w.items.duplicate()
	fauna = w.fauna.duplicate()
	fa_splash = w.fs
	fa_foam = w.ff
	if w.has("x"):
		call("_world_load", w.x)
	theme_i = i
	_ring_setup(i)
	_theme_env(i)
	world_theme = i


func _end_splash() -> void:
	if state != SPLASH:
		return
	if building or booting or player == null:      # ainda preparando: a abertura espera
		splash_wait = true
		return
	if splash_tw and splash_tw.is_valid():
		splash_tw.kill()
	_after_splash()
	splash.visible = false


# a tela que vem depois da abertura (vitrine ou escolha), montada enquanto a abertura ainda cobre tudo
func _after_splash() -> void:
	if vitrine_on:
		_demo_start()
		return
	state = MENU
	menu.visible = true
	hud.visible = false
	result.visible = false
	_goto_step(3 if (not modo_ficha or credits >= fichas_partida) else 0)


func _layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	var L: int = UI_LAYOUT
	title_node.rect_pivot_offset = title_node.rect_size * 0.5
	title_node.rect_scale = Vector2.ONE * (1.0 + 0.035 * sin(t_all * 3.0))
	title_node.rect_rotation = sin(t_all * 1.5) * 1.2
	cred_lbl.rect_size = cred_lbl.get_minimum_size()
	cred_lbl.rect_position = Vector2(vs.x - cred_lbl.rect_size.x - 24.0, 14.0)
	coin_lbl.rect_size = coin_lbl.get_minimum_size()
	info_lbl.rect_size = info_lbl.get_minimum_size()
	hint2_lbl.rect_size = hint2_lbl.get_minimum_size()
	msg_lbl.rect_size = msg_lbl.get_minimum_size()
	time_lbl.rect_size = time_lbl.get_minimum_size()
	var pl: float = [38.0, 22.0, 26.0, 20.0][L]     # folga antes do conteudo (faixas, chanfro, borda da nuvem, pregos)
	var pr: float = [32.0, 22.0, 26.0, 22.0][L]     # folga depois (inclinacao do card)
	var cw: float = pl + 58.0 + coin_lbl.rect_size.x + pr
	var iw: float = pl + info_lbl.rect_size.x + pr
	var p1 := Vector2(16, 14)
	var p2 := Vector2(vs.x - iw - 16.0, 14)
	var tw: float = pl + 58.0 + max(time_w, time_lbl.rect_size.x) + pr
	var p3 := Vector2()
	var hint_y: float = vs.y - 52.0
	var msg_y: float = vs.y * 0.2
	bar.rect_rotation = 0.0
	match L:
		0:      # corrida: placar em cima, barra no meio
			p3 = Vector2(p2.x - tw - 12.0, 14)
			bar.rect_position = Vector2(p1.x + cw + 18.0, 34.0)
			bar.rect_size = Vector2(max(60.0, p3.x - 18.0 - bar.rect_position.x), 28.0)
		1:      # neon: barra fina no topo da tela, placar embaixo
			p1 = Vector2(16, vs.y - 84.0)
			p2 = Vector2(vs.x - iw - 16.0, vs.y - 84.0)
			bar.rect_position = Vector2(0, 6)
			bar.rect_size = Vector2(vs.x, 12.0)
			p3 = Vector2((vs.x - tw) * 0.5, 24)
			hint_y = 100.0
		2:      # nuvens: tudo junto no alto, no meio da tela
			p1 = Vector2((vs.x - cw - tw - iw - 24.0) * 0.5, 14)
			p3 = Vector2(p1.x + cw + 12.0, 14)
			p2 = Vector2(p3.x + tw + 12.0, 14)
			bar.rect_position = Vector2(vs.x * 0.5 - 190.0, 92.0)
			bar.rect_size = Vector2(380.0, 18.0)
			msg_y = vs.y * 0.24
		3:      # rio: plaquinhas no alto (moedas | tempo | portais e saltos) e o percurso em pe na direita
			p3 = Vector2((vs.x - tw) * 0.5, 14)
			if p3.x + tw > p2.x - 12.0:      # tela estreita: o tempo encosta nas moedas
				p3.x = p1.x + cw + 12.0
			msg_y = max(msg_y, 120.0)      # recado abaixo das plaquinhas (nao cobre o placar)
			bar.rect_rotation = -90.0
			bar.rect_position = Vector2(vs.x - 44.0, vs.y * 0.76)
			bar.rect_size = Vector2(vs.y * 0.52, 24.0)
	for k in lap_ticks.size():
		var tk: ColorRect = lap_ticks[k]
		tk.visible = k < laps - 1
		tk.rect_size = Vector2(4.0, bar.rect_size.y)
		tk.rect_position = Vector2(bar.rect_size.x * (k + 1) / laps - 2.0, 0.0)
	bar_deco.rect_size = bar.rect_size
	if load_box.visible:
		load_pic.rect_size = Vector2(564, 288)
		load_pic.rect_position = Vector2((vs.x - 564.0) * 0.5, vs.y * 0.5 - 250.0)
		load_name.rect_size = load_name.get_minimum_size()
		load_name.rect_position = Vector2((vs.x - load_name.rect_size.x) * 0.5, vs.y * 0.5 + 50.0)
		load_txt.rect_size = load_txt.get_minimum_size()
		load_txt.rect_position = Vector2((vs.x - 220.0) * 0.5, vs.y * 0.5 + 132.0)
		load_bar.rect_size = Vector2(520, 22)
		load_bar.rect_position = Vector2((vs.x - 520.0) * 0.5, vs.y * 0.5 + 180.0)
	hud_p1.rect_position = p1
	hud_p1.rect_size = Vector2(cw, 68)
	hud_ci.rect_position = p1 + Vector2(pl, 10)
	coin_lbl.rect_position = p1 + Vector2(pl + 58.0, 34.0 - coin_lbl.rect_size.y * 0.5)
	hud_p3.rect_position = p3
	hud_p3.rect_size = Vector2(tw, 68)
	hud_clk.rect_position = p3 + Vector2(pl, 10)
	time_lbl.rect_position = p3 + Vector2(pl + 58.0, 34.0 - time_lbl.rect_size.y * 0.5)
	hud_p2.visible = info_lbl.text != ""      # card de informacao so quando o jogo tem o que dizer
	info_lbl.visible = hud_p2.visible
	hud_p2.rect_position = p2
	hud_p2.rect_size = Vector2(iw, 68)
	info_lbl.rect_position = p2 + Vector2(pl, 34.0 - info_lbl.rect_size.y * 0.5)
	if exit_btn.visible and L != 0:
		exit_btn.rect_position = Vector2(vs.x - 80.0, vs.y * 0.5 - 32.0) if L != 3 else Vector2(16, 242 if hud_p2.visible else 166)
	hint2_lbl.rect_position = Vector2((vs.x - hint2_lbl.rect_size.x) * 0.5, hint_y)
	msg_lbl.rect_position = Vector2((vs.x - msg_lbl.rect_size.x) * 0.5, msg_y + msg_dy)
	if say_bg.visible:
		var ssz: Vector2 = say_lbl.rect_size + Vector2(64, 18)
		say_bg.rect_size = ssz
		say_bg.rect_position = Vector2((vs.x - ssz.x) * 0.5 + say_dx, msg_y + 10.0)
		say_lbl.rect_position = (ssz - say_lbl.rect_size) * 0.5
	msg_lbl.rect_pivot_offset = msg_lbl.rect_size * 0.5      # recado comprido encolhe para caber na tela
	msg_lbl.rect_scale = Vector2.ONE * min(1.0, (vs.x - 64.0) / max(1.0, msg_lbl.rect_size.x)) * msg_zoom
	if not menu.visible:
		return
	# menu
	if L == 1:
		sub_lbl.rect_size = Vector2(vs.x - 440.0, 30)
		sub_lbl.rect_position = Vector2(424, 58)
	elif L >= 2:
		var hs: Vector2 = hint_box.get_combined_minimum_size()
		hint_box.rect_size = hs
		var hy: float = 268.0 if L == 2 else 314.0
		var hby: float = vs.y - hy
		if vista_tag and vista_tag.visible:      # placa do cenario: fica acima dos cartoes, nunca por cima
			hby = min(hby, vs.y - (214.0 if L == 2 else 232.0) - 22.0 - hs.y)
		hint_box.rect_position = Vector2((vs.x - hs.x) * 0.5, hby)
		for i in theme_btns.size():
			var b: Button = theme_btns[i]
			var u: float = (i - 2) / 2.0
			var foc: bool = b.has_focus()
			b.rect_pivot_offset = b.rect_size * 0.5
			if L == 2:      # bolhas em arco, flutuando
				b.rect_position = Vector2(vs.x * 0.5 + (i - 2) * 196.0 - 83.0, vs.y - 214.0 + 30.0 * u * u + sin(t_all * 2.0 + i * 1.3) * 5.0)
				b.rect_scale = Vector2.ONE * (1.1 if foc else 1.0)
			else:           # cartoes-postais tortinhos, o escolhido endireita e cresce
				b.rect_position = Vector2(vs.x * 0.5 + (i - 2) * 224.0 - 102.0, vs.y - 232.0 + [8.0, -4.0, 6.0, -6.0, 4.0][i])
				b.rect_rotation = 0.0 if foc else [-4.0, 3.0, -2.0, 4.0, -3.0][i]
				b.rect_scale = Vector2.ONE * (1.1 if foc else 1.0)
				theme_stars[i].rect_position = b.rect_position + Vector2(47, b.rect_size.y + 10.0)
	# cartoes dos veiculos: o escolhido cresce e o veiculo da pulinhos na foto
	if sel_step == 1 and MODELS.size() > 1:
		var n: int = pick_btns.size()
		for i in n:
			var b: Button = pick_btns[i]
			var foc: bool = b.has_focus()
			var x: float = i - (n - 1) * 0.5
			b.rect_pivot_offset = b.rect_size * 0.5
			if L == 2:      # bolhas em arco, como as dos cenarios
				b.rect_position = Vector2(vs.x * 0.5 + x * 196.0 - 83.0, vs.y - 214.0 + 7.5 * x * x + sin(t_all * 2.0 + i * 1.3) * 5.0)
			elif L == 3:    # postais tortinhos
				b.rect_position = Vector2(vs.x * 0.5 + x * 224.0 - 102.0, vs.y - 232.0 + [8.0, -4.0, 6.0, -6.0, 4.0, -2.0][i % 6])
				b.rect_rotation = 0.0 if foc else [-4.0, 3.0, -2.0, 4.0, -3.0, 2.0][i % 6]
			var sc: float = lerp(b.rect_scale.x, (1.1 if L >= 2 else 1.07) if foc else 1.0, 0.25)
			b.rect_scale = Vector2.ONE * sc
			veh_imgs[i].rect_position = veh_base[i] + Vector2(0, (abs(sin(t_all * 4.0)) * -5.0) if foc else 0.0)


# recado grande no meio da tela: so os importantes aparecem (big = true). Os outros lances ficam so
# no som, no efeito e no "+pontos" pequeno em cima do veiculo, para a tela nao virar um letreiro so.
func _say(txt: String, big := false) -> void:
	if not big:
		return
	# so jogadas especiais: uma faixa pequena entra deslizando, fica um instante e sai pelo outro lado
	if say_tw and say_tw.is_valid():
		say_tw.kill()
	say_lbl.text = txt
	say_lbl.rect_size = say_lbl.get_minimum_size()
	say_bg.visible = true
	say_bg.modulate = Color(1, 1, 1, 1)
	say_dx = -1400.0
	say_tw = create_tween()
	say_tw.tween_property(self, "say_dx", 0.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	say_tw.tween_interval(0.95)
	say_tw.tween_property(self, "say_dx", 1400.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	say_tw.tween_callback(say_bg, "hide")


# contagem de largada com a cara de cada jogo:
#  corrida = semaforo (vermelho, amarelo, amarelo, LARGADA! verde) batendo na tela;
#  moto neon = numeros piscando em ciano e rosa, ACELERA!;  aviao = numeros subindo como balao, DECOLAR!;
#  barco = numeros dourados balancando como onda, ZARPAR!
func _count_say(n: int) -> void:
	if msg_tw and msg_tw.is_valid():
		msg_tw.kill()
	var L: int = UI_LAYOUT
	msg_lbl.text = str(n) if n > 0 else ["LARGADA!", "ACELERA!", "DECOLAR!", "ZARPAR!"][L]
	var cols := [[Color(0.3, 1.0, 0.35), Color(1.0, 0.82, 0.1), Color(1.0, 0.82, 0.1), Color(1.0, 0.25, 0.2)],
			[Color(1.0, 0.45, 0.95), Color(0.3, 1.0, 1.0), Color(1.0, 0.35, 0.9), Color(0.3, 1.0, 1.0)],
			[Color(1.0, 0.85, 0.25), Color(0.85, 0.95, 1.0), Color(0.85, 0.95, 1.0), Color(0.85, 0.95, 1.0)],
			[Color(0.35, 1.0, 0.95), Color(1.0, 0.85, 0.35), Color(1.0, 0.85, 0.35), Color(1.0, 0.85, 0.35)]]
	msg_lbl.add_color_override("font_color", cols[L][clamp(n, 0, 3)])
	msg_lbl.modulate = Color(1, 1, 1, 1)
	msg_lbl.rect_rotation = 0.0
	msg_zoom = 1.0
	msg_dy = 0.0
	var go: bool = n <= 0
	var tw := create_tween()
	msg_tw = tw
	match L:
		0:      # bate na tela e treme de leve
			msg_zoom = 1.6
			tw.tween_property(self, "msg_zoom", 1.0, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(self, "msg_zoom", 1.08 if go else 1.0, 0.5 if go else 0.45)
			tw.tween_property(msg_lbl, "modulate:a", 0.0, 0.25)
			_play_snd("turbo" if go else "click", 1.0 if go else 0.8)
		1:      # acende piscando como neon e cresce
			msg_zoom = 0.5
			msg_lbl.modulate.a = 0.2
			tw.tween_property(self, "msg_zoom", 1.15, 0.12)
			tw.parallel().tween_property(msg_lbl, "modulate:a", 1.0, 0.04)
			tw.tween_property(msg_lbl, "modulate:a", 0.35, 0.05)
			tw.tween_property(msg_lbl, "modulate:a", 1.0, 0.05)
			tw.tween_property(self, "msg_zoom", 1.0, 0.12)
			tw.tween_property(msg_lbl, "modulate:a", 0.0, 0.35).set_delay(0.3 if go else 0.18)
			_play_snd("turbo" if go else "pass", 1.3 if go else 1.45)
		2:      # sobe flutuando
			msg_dy = 70.0
			msg_zoom = 0.6
			tw.tween_property(self, "msg_dy", 0.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(self, "msg_zoom", 1.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_interval(0.3 if go else 0.25)
			tw.tween_property(self, "msg_dy", -60.0, 0.4)
			tw.parallel().tween_property(msg_lbl, "modulate:a", 0.0, 0.4)
			_play_snd("whoosh" if go else "click", 0.85 if go else 1.2)
		3:      # balanca como onda
			msg_zoom = 0.4
			msg_lbl.rect_rotation = -12.0
			tw.tween_property(self, "msg_zoom", 1.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(msg_lbl, "rect_rotation", 7.0, 0.22)
			tw.tween_property(msg_lbl, "rect_rotation", -4.0, 0.2).set_trans(Tween.TRANS_SINE)
			tw.tween_property(msg_lbl, "rect_rotation", 0.0, 0.18).set_trans(Tween.TRANS_SINE)
			tw.tween_property(msg_lbl, "modulate:a", 0.0, 0.3).set_delay(0.15 if go else 0.0)
			_play_snd("splash" if go else "click", 1.0 if go else 0.7)


func _refresh_menu() -> void:
	for i in THEMES.size():
		theme_stars[i].n = stars_by_theme[i]
		theme_stars[i].update()
	cred_lbl.text = "CRÉDITOS: %d" % credits
	cred_lbl.visible = modo_ficha
	var cur: int = model_i if MODELS.size() > 1 else color_i
	for i in pick_btns.size():
		pick_btns[i].modulate = Color.white if i == cur else Color(0.6, 0.6, 0.68)
	for g in kid_btns.size():
		kid_btns[g].modulate = Color.white if g == kid_g else Color(0.72, 0.72, 0.8)


# etapa do menu: 0 = pede credito, 1 = escolhe o veiculo, 2 = escolhe o cenario
func _goto_step(st: int) -> void:
	sel_step = st
	sel_t = TEMPO_ESCOLHA
	var fo := menu.get_focus_owner()
	if fo:
		fo.release_focus()
	var cards: bool = MODELS.size() > 1      # cartoes com a foto de cada veiculo
	if cards and st == 1:
		_veh_thumbs()
	for b in pick_btns:
		b.focus_mode = Control.FOCUS_ALL if st == 1 else Control.FOCUS_NONE
		b.visible = (st == 1) if cards else st < 2      # na escolha do cenario a vitrine ocupa a tela
	for b in theme_btns:
		b.focus_mode = Control.FOCUS_ALL if st == 2 else Control.FOCUS_NONE
	for b in kid_btns:
		b.focus_mode = Control.FOCUS_ALL if st == 3 else Control.FOCUS_NONE
	kid_row.visible = st == 3
	for b in theme_btns + theme_stars:      # na escolha do piloto so aparecem menino e menina
		b.visible = st != 3 and not (cards and st == 1 and UI_LAYOUT != 1)      # e na do veiculo, so os veiculos
		b.modulate.a = 0.4 if (cards and st == 1) else 1.0
	_refresh_menu()
	if state != MENU or (splash != null and splash.visible):
		return
	if st == 3:
		kid_btns[kid_g].grab_focus()
	elif st == 1:
		pick_btns[model_i if MODELS.size() > 1 else color_i].grab_focus()
	elif st == 2:
		theme_btns[theme_focus].grab_focus()


func _menu_flow(dt: float) -> void:
	var txt := "INSIRA O CRÉDITO"
	if sel_step == 3:
		txt = "QUEM VAI PILOTAR?"
	elif sel_step == 1:
		txt = PICK_TXT if MODELS.size() > 1 else "ESCOLHA A COR"
	elif sel_step == 2:
		txt = "ESCOLHA O CENÁRIO"
	hint_lbl.modulate.a = 1.0
	if sel_step == 0:
		hint_lbl.modulate.a = 0.35 + 0.65 * abs(sin(t_all * 3.0))
	elif modo_ficha:
		sel_t -= dt
		txt += "   %d" % int(ceil(max(0.0, sel_t)))
		if sel_t <= 0.0:      # o tempo acabou: confirma sozinho
			if sel_step == 3:
				_play_snd("good")
				_goto_step(1)
			elif sel_step == 1:
				_play_snd("good")
				_goto_step(2)
			else:
				_try_start(theme_focus)
			return
	hint_lbl.text = txt
	if sel_step > 0 and menu.get_focus_owner() == null:
		_goto_step(sel_step)
	_menu_nav(dt)
	_menu_guides()


# barra de passos no alto e setas em volta da opcao em foco
func _menu_guides() -> void:
	var vs := get_viewport().get_visible_rect().size
	var on: bool = sel_step > 0
	step_bar.visible = sel_step > 0
	step_bar.step = [0, 1, 2, 0][sel_step]
	step_bar.t = t_all
	var sbw: float = 396.0 if UI_LAYOUT == 1 else 330.0      # letra neon e mais larga
	step_bar.rect_size = Vector2(sbw, 82)
	step_bar.rect_position = Vector2(vs.x - sbw - 16.0, 8.0 if UI_LAYOUT != 1 else 100.0)
	step_bar.update()
	if modo_ficha:      # creditos logo abaixo da barra de passos
		cred_lbl.rect_position = Vector2(vs.x - cred_lbl.rect_size.x - 24.0, step_bar.rect_position.y + 88.0)
	var fo = menu.get_focus_owner()
	var list: Array = kid_btns if sel_step == 3 else (pick_btns if sel_step == 1 else theme_btns)
	nav_arrows.on = on and fo != null and fo is Control and (fo as Control).is_visible_in_tree() and list.has(fo)
	if nav_arrows.on:
		var gr: Rect2 = (fo as Control).get_global_rect()
		nav_arrows.r = Rect2(gr.position - nav_arrows.get_global_rect().position, gr.size)
		nav_arrows.vert = list.size() > 1 and abs(list[1].rect_global_position.x - list[0].rect_global_position.x) < 4.0
	nav_arrows.t = t_all
	nav_arrows.update()


# o foco passou para outro veiculo/cor: ja mostra na tela
func _pick(i: int) -> void:
	if MODELS.size() > 1:
		if i == model_i:
			return
		model_i = i
	else:
		if i == color_i:
			return
		color_i = i
	sel_t = TEMPO_ESCOLHA
	_play_snd("click")
	_respawn_player()
	_refresh_menu()
	eng_rev = 1.0      # cada veiculo novo da uma acelerada


# menino ou menina: troca o piloto na hora e ele da um tchauzinho
func _kid_focus(g: int) -> void:
	if g == kid_g:
		return
	kid_g = g
	sel_t = TEMPO_ESCOLHA
	_play_snd("click")
	_respawn_player()
	cheer_t = 1.3
	cheer_k = 0.6


func _kid_press(g: int) -> void:
	if sel_step == 0:
		_play_snd("no")
		return
	_kid_focus(g)
	_play_snd("good")
	cheer_t = 1.0
	_goto_step(1)


func _pick_press(i: int) -> void:
	if sel_step == 0:
		_play_snd("no")
		return
	_pick(i)
	_play_snd("good")
	_goto_step(2)


func _theme_focus(i: int) -> void:
	if i != theme_focus:
		theme_focus = i
		sel_t = TEMPO_ESCOLHA
		_play_snd("click")


func _try_start(i: int) -> void:
	if modo_ficha:
		if credits < fichas_partida:
			_play_snd("no")
			return
		credits -= fichas_partida
	theme_focus = i
	op_games += 1
	_save()
	_start(i)


func _add_credit() -> void:
	credits += 1
	op_coins += 1
	_play_snd("credito")
	if cred_fx:
		_cred_alvo()
		cred_fx.ficha(credits)
	_save()
	idle_t = 0.0
	if demo_on and credits >= fichas_partida:
		_demo_exit()
		return
	if state == MENU and sel_step == 0 and credits >= fichas_partida:
		_goto_step(3)
	if state == WIN and result.visible and credits >= fichas_partida:      # ficha no placar: ja pode jogar
		res_need_t = 0.0
		next_btn.grab_focus()
	_refresh_menu()


# a festinha da ficha: uma camada propria por cima de tudo (escondida quando parada)
func _cred_fx_make() -> void:
	var lay := CanvasLayer.new()
	lay.layer = 6
	add_child(lay)
	cred_fx = CreditFx.new()
	cred_fx.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	lay.add_child(cred_fx)
	var c1 := CoinIcon.new()
	c1.kind = COIN_KIND
	c1.rect_size = Vector2(112, 112)
	c1.rect_pivot_offset = Vector2(56, 56)
	var c2 := CoinIcon.new()
	c2.kind = COIN_KIND
	c2.rect_size = Vector2(52, 52)
	cred_fx.setup(COIN_KIND, _font(46), c1, c2)
	cred_fx.connect("chegou", self, "_cred_chegou")


# para onde a moeda da ficha vai: na vitrine, o "CREDITOS" de baixo; no menu, o do menu;
# no jogo e no placar, um contador proprio no alto (lugar livre do placar de cada jogo)
func _cred_alvo() -> void:
	var vs := get_viewport().get_visible_rect().size
	var alvo: Control = null
	if att != null and att_sub != null and att_sub.is_visible_in_tree() and att_sub.text != "":
		alvo = att_sub
	elif menu.visible and cred_lbl.is_visible_in_tree():
		alvo = cred_lbl
	elif result.visible and state == WIN:      # placar: cai no botao que a ficha libera
		alvo = next_btn if next_btn.is_visible_in_tree() else (again_btn if again_btn.is_visible_in_tree() else null)
	cred_alvo_lbl = alvo
	if alvo:
		var r := alvo.get_global_rect()
		cred_fx.pill = false
		cred_fx.dst = r.position + r.size * 0.5
		cred_fx.meia = r.size.x * 0.5 * 1.38 + 4.0      # o texto cresce no pulo da chegada
	else:
		cred_fx.pill = true
		cred_fx.dst = Vector2(vs.x * 0.5, CRED_Y)
		cred_fx.meia = cred_fx._pill_w() * 0.5


func _cred_chegou() -> void:
	cred_pop = 1.0
	if att != null and att.visible:
		att_flash = 1.0      # o convite da vitrine pisca junto


func _cred_tick(dt: float) -> void:
	if cred_fx and cred_fx.visible:
		_cred_alvo()
	if cred_pop > 0.0:
		cred_pop = max(0.0, cred_pop - dt * 3.0)
		var k := Vector2.ONE * (1.0 + 0.35 * sin(cred_pop * PI))
		for l in [cred_lbl, att_sub, next_btn, again_btn]:
			if l != null:
				l.rect_pivot_offset = l.rect_size * 0.5
				l.rect_scale = k if l == cred_alvo_lbl else Vector2.ONE


# ---------------------------------------------------------------- fluxo
# placas de video antigas das TV box (Mali-400/450, Mali-300/200): perfil leve
func _gpu_antiga(g: String) -> bool:
	var s := g.to_lower()
	for k in ["mali-4", "mali-3", "mali-2", "mali 4", "mali 3"]:
		if s.find(k) >= 0:
			return true
	return false


func _gov_tick(raw: float) -> void:
	if raw > 0.25 or Engine.time_scale != 1.0:      # quadro de carregamento (ou teste acelerado): nao conta
		return
	gov_wait -= raw
	gov_t += raw
	gov_n += 1
	if gov_t < 3.0:
		return
	var fps: float = gov_n / gov_t
	gov_fps = fps
	gov_t = 0.0
	gov_n = 0
	if gov_wait > 0.0:
		return
	var alvo: float = min(hz_tela, 60.0)
	if state == PLAY and count_t <= 0.0:
		gov_good_t = gov_good_t + 3.0 if fps >= alvo * 0.97 else 0.0
	if gov_up_t >= 0.0:
		gov_up_t += 3.0
		if gov_up_t > 45.0:      # a subida aguentou: fica guardada
			gov_up_t = -1.0
			_save()
	if fps >= alvo * 0.88:
		gov_bad = 0
		# fora da corrida (troca imperceptivel): se a partida inteira foi lisa, devolve nitidez ao 3D
		if state != PLAY and not gov_up_fail and gov_up_t < 0.0 and gov_good_t >= 60.0 and esc3d < 0.999:
			gov_good_t = 0.0
			gov_up_t = 0.0
			if esc3d < 0.85:
				_set_esc3d(0.86)
				gov_lvl = min(gov_lvl, 4)
			else:
				_set_esc3d(1.0)
				gov_lvl = min(gov_lvl, 2)
		return
	gov_good_t = 0.0
	gov_bad += 1
	if gov_bad < 2:      # um aperto passageiro (muita coisa ao mesmo tempo) nao rebaixa nada
		return
	gov_bad = 0
	gov_wait = 5.0
	if gov_up_t >= 0.0:      # acabou de subir e ja engasgou: volta e nao tenta mais nesta sessao
		gov_up_t = -1.0
		gov_up_fail = true
	# a maquina esta sofrendo de verdade: corta primeiro o que ninguem repara.
	# A resolucao nunca baixa (placares e veiculos sempre nitidos em 1080p).
	while gov_lvl < 9:
		gov_lvl += 1
		match gov_lvl:
			1:      # PC / Aquario: volta para o alcance da Mali-450
				if pc_k > 1.0:
					pc_k = 1.0
					_set_quality(quality)
					return
			2:      # enfeites pequenos aparecem um pouco mais perto
				det_k = 0.75
				return
			3:      # so o 3D um pouco menor (desligado com ESCALA_3D_MIN = 1.0: nunca pixela)
				if ESCALA_3D_MIN < 0.99 and esc3d > 0.87:
					_set_esc3d(0.86)
					_save()
					return
			4, 6:   # neblina um pouco mais perto (o cenario longe some antes)
				if quality > 0:
					_set_quality(quality - 1)
					return
			5:
				if esc3d > ESCALA_3D_MIN + 0.01:
					_set_esc3d(ESCALA_3D_MIN)
					_save()
					return
			7:
				det_k = 0.55
				return
			8:      # so no fim: anti-serrilhado desligado
				if get_viewport().msaa != Viewport.MSAA_DISABLED:
					_set_msaa(Viewport.MSAA_DISABLED)
					return


# escala do 3D: 1.0 = resolucao cheia. Abaixo disso o 3D vai para um Viewport menor que e esticado
# com filtro por tras da interface (placar, textos, logo e menus continuam na resolucao real da TV).
func _set_esc3d(k: float) -> void:
	esc3d = clamp(k, ESCALA_3D_MIN, 1.0)
	if esc3d >= 0.999:
		if vp3d != null:      # de volta a resolucao cheia: desmonta o viewport menor e desenha direto na tela
			var lay: Node = view3d.get_parent()
			view3d.texture = null
			cam_sync.queue_free()
			vp3d.queue_free()
			lay.queue_free()
			vp3d = null
			cam3d = null
			view3d = null
			cam_sync = null
			if sun_mat:
				sun_mat.set_shader_param("vflip", 0.0)
			get_viewport().disable_3d = esc3d_off
			cam.current = true
		return
	if vp3d == null:
		var lay := CanvasLayer.new()
		lay.layer = -20
		add_child(lay)
		view3d = TextureRect.new()
		view3d.expand = true
		view3d.stretch_mode = TextureRect.STRETCH_SCALE
		view3d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		view3d.set_anchors_and_margins_preset(Control.PRESET_WIDE)
		lay.add_child(view3d)
		vp3d = Viewport.new()
		vp3d.world = get_world()
		vp3d.usage = Viewport.USAGE_3D
		vp3d.render_target_v_flip = true
		vp3d.render_target_update_mode = Viewport.UPDATE_ALWAYS
		vp3d.shadow_atlas_size = 0
		vp3d.msaa = get_viewport().msaa
		vp3d.size = (get_viewport().size * esc3d).floor()
		add_child(vp3d)
		cam3d = Camera.new()
		vp3d.add_child(cam3d)
		cam3d.current = true
		cam_sync = CamSync.new()
		cam_sync.process_priority = 4096
		cam_sync.src = cam
		cam_sync.dst = cam3d
		cam_sync.vp = vp3d
		add_child(cam_sync)
		var vt: ViewportTexture = vp3d.get_texture()
		vt.flags = Texture.FLAG_FILTER
		view3d.texture = vt
		get_viewport().disable_3d = true
		if sun_mat:
			sun_mat.set_shader_param("vflip", 1.0)      # o astro continua de pe neste caminho
		_set_3d_off(esc3d_off)
	cam_sync.k = esc3d
	vp3d.size = (get_viewport().size * esc3d).floor()


# liga/desliga o desenho do 3D (a foto do cenario no menu cobre a tela inteira)
func _set_3d_off(off: bool) -> void:
	esc3d_off = off
	if vp3d != null:
		var m: int = Viewport.UPDATE_DISABLED if off else Viewport.UPDATE_ALWAYS
		if vp3d.render_target_update_mode != m:
			vp3d.render_target_update_mode = m
		view3d.visible = not off
	elif get_viewport().disable_3d != off:
		get_viewport().disable_3d = off


func _set_msaa(m: int) -> void:
	get_viewport().msaa = m
	if vp3d != null:
		vp3d.msaa = m


func _set_quality(q: int) -> void:
	quality = int(clamp(q, 0, 2))
	var far: float = [140.0, 190.0, VER_LONGE][quality] * pc_k
	env.fog_depth_begin = far * 0.3
	env.fog_depth_end = far
	cam.far = far + 10.0
	if has_method("_fog_tune"):
		call("_fog_tune", far)


func _hide_obj(o: Dictionary) -> void:
	o.show = false
	if o.t == "coin":
		o.n.scale = Vector3.ONE


func _wheel_geo(r: float, w: float, c: Color, pos := Vector3()) -> void:
	var dark := Color(0.09, 0.09, 0.11)
	var metal := Color(0.82, 0.83, 0.88)
	var ax := Vector3(0, 0, 90)
	if _lod >= 1:      # roda de longe: so pneu e calota
		_cyl(r, r, w, pos, dark, ax, 8)
		_cyl(r * 0.6, r * 0.6, w + 0.04, pos, c, ax, 6)
		return
	var tread: bool = _hq == 2
	var keep_hq: int = _hq
	_hq = int(min(_hq, 1))      # o pneu fica redondo com 20 lados (antes 28): menos da metade dos vertices
	# pneu com ombros arredondados e sulcos
	_cyl(r, r, w * 0.6, pos, dark, ax, 20)
	_cyl(r, r * 0.87, w * 0.2, pos + Vector3(w * 0.4, 0, 0), dark, ax, 20)
	_cyl(r * 0.87, r, w * 0.2, pos - Vector3(w * 0.4, 0, 0), dark, ax, 20)
	if tread:
		for k in 14:
			var a: float = k * TAU / 14.0
			_box(Vector3(w * 0.66, 0.04, r * 0.15), pos + Vector3(0, cos(a), sin(a)) * (r - 0.008), Color(0.16, 0.16, 0.19), Vector3(a / DEG, 0, 0))
	for sx in [-1.0, 1.0]:
		var o := Vector3(sx * w * 0.5, 0, 0)
		var out_r := 0.5 if sx > 0.0 else 0.72     # raio menor sempre do lado de fora
		var in_r := 0.72 if sx > 0.0 else 0.5
		_cyl(r * 0.8, r * 0.8, 0.03, pos + o, Color(0.2, 0.2, 0.24), ax, 20)                      # lateral do pneu
		_cyl(r * 0.74, r * 0.74, 0.05, pos + o, WHEEL_RING, ax, 20)                                # aro
		_cyl(r * in_r, r * out_r, 0.07, pos + o + Vector3(sx * 0.045, 0, 0), c, ax, 16)             # calota abaulada
		for k in 5:      # raios em relevo
			var a2: float = k * TAU / 5.0
			_box(Vector3(0.05, r * 0.46, r * 0.13), pos + o + Vector3(sx * 0.07, cos(a2) * r * 0.4, sin(a2) * r * 0.4), metal, Vector3(a2 / DEG, 0, 0))
			if tread:
				_cyl(r * 0.05, r * 0.05, 0.05, pos + o + Vector3(sx * 0.09, cos(a2 + 0.63) * r * 0.3, sin(a2 + 0.63) * r * 0.3), dark, ax, 5)   # parafusos
		_cyl(r * 0.2, r * 0.2, 0.06, pos + o + Vector3(sx * 0.09, 0, 0), metal, ax, 10)
		_ball(r * 0.11, pos + o + Vector3(sx * 0.12, 0, 0), c, 8, 5)
	_hq = keep_hq


# baked = true: rodas fundidas no mesmo mesh (rivais); false: so a carroceria
func _vehicle_mesh(c: Color, baked := true, mi := -1, lo := false, mid := false) -> Mesh:
	_bm = mi if mi >= 0 else model_i
	var key := "veh%d" % _bm + c.to_html() + str(baked) + ("lo" if lo else "") + ("mid" if mid else "")
	if not _meshes.has(key):
		_begin()
		_hq = 1 if baked else 2
		if lo:      # versao de longe: sem curvas extras e com poucos lados
			_hq = 0
			_lod = 1
		elif mid:   # meia distancia: sem as curvas extras (metade dos vertices), rodas simples
			_hq = 0
		_build_vehicle(c)
		if baked:
			_kid_static(c)
		if baked:
			if mid:
				_lod = 1
			for wd in _wheel_defs():
				_wheel_geo(wd[1], wd[2], c, wd[0])
		_meshes[key] = _done()
	return _meshes[key]


# ---------------------------------------------------- bonequinho piloto
# quadril na origem, olhando para -Z. Capacete aberto com borda acolchoada,
# oculos de corrida e franjinha. No jogador o rosto e pintado numa textura
# (rosto_0/rosto_1.png): olhos de desenho animado nitidos em qualquer tela.
const KF_C := Vector3(0, 0.3, -0.03)       # rosto: elipsoide com queixinho
const KF_R := Vector3(0.33, 0.32, 0.31)
const KH_C := Vector3(0, 0.37, 0.09)       # casco do capacete
const KH_R := Vector3(0.385, 0.37, 0.36)
# borda do capacete em volta do rosto (onde o casco encontra o rosto)
const KID_RIM := [Vector3(0.3, 0.17, -0.025), Vector3(0.316, 0.224, -0.057), Vector3(0.316, 0.336, -0.113), Vector3(0.264, 0.432, -0.165),
		Vector3(0.184, 0.499, -0.2), Vector3(0.093, 0.537, -0.219), Vector3(0.0, 0.549, -0.225), Vector3(-0.093, 0.537, -0.219),
		Vector3(-0.184, 0.499, -0.2), Vector3(-0.264, 0.432, -0.165), Vector3(-0.316, 0.336, -0.113), Vector3(-0.316, 0.224, -0.057), Vector3(-0.3, 0.17, -0.025)]
const K_CHROME := Color(0.86, 0.88, 0.94)
var face_mi: MeshInstance
var face_mats := []      # menino normal/feliz, menina normal/feliz
var kid_g := 0           # 0 = menino, 1 = menina
var kid_btns := []
var kid_row: HBoxContainer
var kid_zoom := 0.0
var face_sh: Shader


func _kid_body(c: Color) -> void:
	var girl: bool = int(c.r * 13.0 + c.g * 7.0 + c.b * 3.0) % 2 == 1
	_kid_torso(c, girl)
	_xf_push(Vector3(0, 0.52, 0), Vector3())
	_kid_head(c, false, false, girl)
	_xf_pop()


# ponto do rosto na direcao d (unitaria): bochechas cheias e queixo mais fino
func _kf_pt(d: Vector3) -> Vector3:
	var s: float = clamp(-d.y, 0.0, 1.0)
	var p := Vector3(d.x * KF_R.x * (1.0 - 0.17 * s * s), d.y * KF_R.y, d.z * KF_R.z)
	if d.z < 0.0:
		p.z += 0.025 * s * s * d.z
	return KF_C + p


func _kf_nrm(d: Vector3) -> Vector3:
	var s: float = clamp(-d.y, 0.0, 1.0)
	return Vector3(d.x / (KF_R.x * (1.0 - 0.17 * s * s)), d.y / KF_R.y, d.z / KF_R.z).normalized()


# direcao do rosto que aparece em (x, y) olhando de frente (ZERO = fora do rosto)
func _kf_dir(x: float, y: float) -> Vector3:
	var dy: float = (y - KF_C.y) / KF_R.y
	var s: float = clamp(-dy, 0.0, 1.0)
	var dx: float = x / (KF_R.x * (1.0 - 0.17 * s * s))
	var q: float = 1.0 - dx * dx - dy * dy
	if q <= 0.0005:
		return Vector3.ZERO
	return Vector3(dx, dy, -sqrt(q))


func _kf_front(x: float, y: float) -> float:
	var d: Vector3 = _kf_dir(x, y)
	return KF_C.z if d == Vector3.ZERO else _kf_pt(d).z


# ponto no casco do capacete no angulo a (0 = frente), na faixa dos oculos
func _kh_surf(a: float, k: float) -> Vector3:
	var y: float = 0.545 + 0.08 * cos(a)
	var dy: float = (y - KH_C.y) / KH_R.y
	var den: float = pow(sin(a) / KH_R.x, 2.0) + pow(cos(a) / KH_R.z, 2.0)
	var r: float = sqrt(max(0.0, 1.0 - dy * dy) / den)
	return KH_C + Vector3(sin(a) * r, y - KH_C.y, -cos(a) * r) * k


func _kh_nrm(p: Vector3) -> Vector3:
	var q: Vector3 = p - KH_C
	return Vector3(q.x / (KH_R.x * KH_R.x), q.y / (KH_R.y * KH_R.y), q.z / (KH_R.z * KH_R.z)).normalized()


# empilha uma transformacao com o eixo Z local apontando para z_dir
func _xf_push_b(pos: Vector3, z_dir: Vector3) -> void:
	var z: Vector3 = z_dir.normalized()
	var up: Vector3 = Vector3.UP if abs(z.y) < 0.95 else Vector3(0, 0, -1)
	var x: Vector3 = up.cross(z).normalized()
	var y: Vector3 = z.cross(x)
	_xf_stack.append(_xf)
	_xf = _xf * Transform(Basis(x, y, z), pos)


# elipsoide com o numero exato de lados (sem o ajuste automatico de qualidade)
func _ell_n(rad: Vector3, pos: Vector3, col: Color, seg: int, rings: int, rot := Vector3()) -> void:
	var kq: int = _hq
	var kl: int = _lod
	_hq = 0
	_lod = 0
	_ell(rad, pos, col, seg, rings, rot)
	_hq = kq
	_lod = kl


# rosto liso (pele acetinada: alfa 0.5 diminui o brilho de plastico no shader)
func _kid_face(skin: Color, seg: int, rings: int) -> void:
	var sk := Color(skin.r, skin.g, skin.b, 0.5)
	var lo := Color(skin.r * 0.9, skin.g * 0.86, skin.b * 0.84, 0.5)
	var P := []
	var Nn := []
	var Cc := []
	for j in rings + 1:
		var v: float = -PI * 0.5 + j * PI / rings
		var cj: Color = lo.linear_interpolate(sk, clamp(sin(v) * 0.8 + 0.75, 0.0, 1.0))
		for i in seg + 1:
			var a: float = i * TAU / seg
			var d: Vector3 = Vector3(sin(a) * cos(v), sin(v), -cos(a) * cos(v))
			P.append(_xf.xform(_kf_pt(d)))
			Nn.append(_xf.basis.xform(_kf_nrm(d)).normalized())
			Cc.append(cj)
	var w: int = seg + 1
	for j in rings:
		for i in seg:
			var i00: int = j * w + i
			var i10: int = i00 + 1
			var i01: int = i00 + w
			var i11: int = i01 + 1
			if j > 0:
				_tri_s(P[i00], P[i10], P[i11], Nn[i00], Nn[i10], Nn[i11], Cc[i00], Cc[i10], Cc[i11])
			if j < rings - 1:
				_tri_s(P[i00], P[i11], P[i01], Nn[i00], Nn[i11], Nn[i01], Cc[i00], Cc[i11], Cc[i01])


# "mascara" transparente colada no rosto, com a pintura (olhos, boca, bochechas)
func _face_patch() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 30
	var P := []
	var Nn := []
	var U := []
	var ok := []
	for j in n + 1:
		for i in n + 1:
			var x: float = -0.28 + 0.56 * i / n
			var y: float = 0.56 - 0.56 * j / n
			var d: Vector3 = _kf_dir(x, y)
			ok.append(d != Vector3.ZERO)
			if d == Vector3.ZERO:
				d = Vector3(0, 0, -1)
			var nn: Vector3 = _kf_nrm(d)
			P.append(_kf_pt(d) + nn * 0.008)
			Nn.append(nn)
			U.append(Vector2(1.0 - float(i) / n, float(j) / n))
	for j in n:
		for i in n:
			var a: int = j * (n + 1) + i
			var quad := [a, a + 1, a + n + 2, a + n + 1]
			for tri in [[0, 1, 2], [0, 2, 3]]:
				var v0: int = quad[tri[0]]
				var v1: int = quad[tri[1]]
				var v2: int = quad[tri[2]]
				if not (ok[v0] and ok[v1] and ok[v2]):
					continue
				var pa: Vector3 = P[v0]
				var pb: Vector3 = P[v1]
				var pc: Vector3 = P[v2]
				var nsum: Vector3 = Nn[v0] + Nn[v1] + Nn[v2]
				if (pb - pa).cross(pc - pa).dot(nsum) > 0.0:
					var tv: int = v1
					v1 = v2
					v2 = tv
				for v in [v0, v1, v2]:
					st.add_normal(Nn[v])
					st.add_uv(U[v])
					st.add_vertex(P[v])
	st.index()
	return st.commit()


func _kid_face_ready() -> bool:
	if face_mats.empty():
		var got := []
		for g in (["pirata_menino", "menina"] if KID_PIRATA else ["menino", "menina"]):
			for k in 2:
				var tx: Texture = _tex_mip("res://rosto_%s_%d.png" % [g, k])
				if tx == null:
					return false
				got.append(_face_mat(tx))
		face_mats = got
	return face_mats.size() == 4


func _face_mat(tex: Texture) -> ShaderMaterial:
	if face_sh == null:
		face_sh = Shader.new()
		face_sh.code = """shader_type spatial;
render_mode vertex_lighting, specular_disabled, blend_mix, cull_back;
uniform sampler2D rosto : hint_albedo;
uniform float alpha = 1.0;
void fragment() {
	vec4 t = texture(rosto, UV);
	ALBEDO = t.rgb;
	EMISSION = t.rgb * 0.14;
	ALPHA = t.a * alpha;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
"""
	var m := ShaderMaterial.new()
	m.shader = face_sh
	m.set_shader_param("rosto", tex)
	m.render_priority = -20      # primeiro da fila das transparencias: nada transparente na frente apaga os olhos
	return m


var tex_mips := {}
func _tex_mip(path: String) -> Texture:
	if tex_mips.has(path):
		return tex_mips[path]
	var tm: Texture = _tex_mip_new(path)
	tex_mips[path] = tm
	return tm


func _tex_mip_new(path: String) -> Texture:
	if not ResourceLoader.exists(path):
		return null
	var src = load(path)
	if not (src is Texture):
		return null
	var img: Image = src.get_data()
	if img == null or img.is_compressed():
		return src
	img.generate_mipmaps()
	var tex := ImageTexture.new()
	tex.create_from_image(img, Texture.FLAG_MIPMAPS | Texture.FLAG_FILTER)
	return tex


# macacao de corrida esculpido (quadril na origem, frente em -Z)
func _kid_torso(c: Color, girl := false) -> void:
	if KID_PIRATA:
		_kid_pirate_torso(c, girl)
		return
	var suit := Color(0.98, 0.98, 1.0)
	var fine: bool = _hq >= 2
	# tronco: secoes de baixo para cima (rot -90 em X: o eixo do loft vira vertical, "cima" da secao = frente)
	_loft([[-0.02, 0.0, 0.2, 0.16, 0.16, 2.2, 2.2], [0.12, 0.0, 0.25, 0.19, 0.19, 2.4, 2.4], [0.3, 0.0, 0.27, 0.19, 0.18, 2.6, 2.6],
			[0.44, 0.0, 0.25, 0.16, 0.16, 2.4, 2.4], [0.53, 0.0, 0.12, 0.09, 0.09, 2, 2]], suit, Vector3(), Vector3(-90, 0, 0), 16, [], [0.05, c], false)
	# ombreiras e faixas laterais da cor do time
	for sx in [-1.0, 1.0]:
		_ell(Vector3(0.11, 0.08, 0.12), Vector3(sx * 0.24, 0.43, 0), c, 10, 5)
		_tube([Vector3(sx * 0.255, 0.05, 0), Vector3(sx * 0.275, 0.22, 0), Vector3(sx * 0.265, 0.38, 0)], 0.025, c, 6, [], c, false)
	# emblema redondo no peito e gola
	_cyl(0.06, 0.06, 0.02, Vector3(-0.11, 0.33, -0.185), Color(1.0, 0.82, 0.2), Vector3(-80, 0, 0), 12)
	_cyl(0.035, 0.035, 0.025, Vector3(-0.11, 0.33, -0.19), Color(0.95, 0.15, 0.2), Vector3(-80, 0, 0), 10)
	_xf_push(Vector3(0, 0.5, 0), Vector3(90, 0, 0))
	_torus(0.13, 0.04, Vector3(), c, c)
	if fine:
		_torus(0.12, 0.016, Vector3(0, 0, -0.04), suit, suit)
	_xf_pop()
	if fine:
		# ziper com puxador
		_tube([Vector3(0, 0.07, -0.197), Vector3(0, 0.26, -0.2), Vector3(0, 0.46, -0.16)], 0.009, K_CHROME, 5, [], K_CHROME, false)
		_box(Vector3(0.026, 0.052, 0.012), Vector3(0.0, 0.41, -0.19), K_CHROME, Vector3(-18, 0, 0))
		# cinto com fivela
		var belt := []
		for k in 13:
			var a: float = k * TAU / 12.0
			var ca: float = cos(a)
			var sa: float = sin(a)
			belt.append(Vector3(sign(ca) * pow(abs(ca), 2.0 / 2.4) * 0.262, 0.1, sign(sa) * pow(abs(sa), 2.0 / 2.4) * 0.205))
		_tube(belt, 0.03, Color(0.16, 0.17, 0.22), 6, [], c, false)
		_box(Vector3(0.11, 0.075, 0.03), Vector3(0, 0.1, -0.228), K_CHROME)
		_box(Vector3(0.07, 0.042, 0.034), Vector3(0, 0.1, -0.229), c)
		# faixas nas costas e costuras dos ombros
		for sx in [-1.0, 1.0]:
			_tube([Vector3(sx * 0.07, 0.04, 0.19), Vector3(sx * 0.075, 0.25, 0.197), Vector3(sx * 0.068, 0.45, 0.16)], 0.018, c, 5, [], c, false)
			_tube([Vector3(sx * 0.15, 0.49, -0.1), Vector3(sx * 0.25, 0.505, 0.0), Vector3(sx * 0.15, 0.49, 0.1)], 0.012, suit.darkened(0.12), 4, [], c, false)
	# cachecol esvoacando para tras
	_tube([Vector3(0.08, 0.5, 0.1), Vector3(0.16, 0.46, 0.3), Vector3(0.2, 0.4, 0.5)], [0.05, 0.045, 0.03], Color(1.0, 0.3, 0.3), 6)


# cabeca chibi com capacete (origem no pescoco). happy = sorrisao de comemoracao.
# painted = rosto vem da textura (so o piloto do jogador)
func _kid_head(c: Color, happy: bool, painted := false, girl := false) -> void:
	var skin := Color(1.0, 0.89, 0.8)
	var dark := Color(0.1, 0.08, 0.1)
	var pick: int = int(c.r * 13.0 + c.g * 7.0 + c.b * 3.0) % 4
	var hair: Color = [Color(0.35, 0.2, 0.1), Color(0.12, 0.1, 0.1), Color(0.95, 0.75, 0.3), Color(0.7, 0.32, 0.15)][pick]
	var iris: Color = [Color(0.35, 0.2, 0.08), Color(0.2, 0.5, 0.95), Color(0.25, 0.6, 0.3), Color(0.35, 0.2, 0.08)][pick]
	var fine: bool = _hq >= 2
	var trim: Color = Color(0.97, 0.97, 1.0) if c.s > 0.25 else c.darkened(0.5)
	var strap := Color(0.2, 0.2, 0.27)
	# rosto e casco do capacete (o capacete fica para tras e deixa o rosto aparecer)
	_kid_face(skin, 30 if fine else 14, 18 if fine else 9)
	if KID_PIRATA:
		_kid_pirate_head(c, hair, fine, girl)
	elif fine:
		_ell_n(KH_R, KH_C, c, 32, 18)
		_ell_n(Vector3(0.075, KH_R.y + 0.006, KH_R.z + 0.006), KH_C, trim, 8, 18)
	else:
		_ell(KH_R, KH_C, c, 16, 10)
		_ell(Vector3(0.07, 0.375, 0.365), KH_C, Color.white, 8, 10)
	if fine and not KID_PIRATA:
		# borda acolchoada em volta do rosto
		_tube(KID_RIM, 0.03, trim, 8, [], trim, false)
		# oculos de corrida em cima do capacete: elastico, aro cromado e lente
		var band := []
		for k in 15:
			band.append(_kh_surf(deg2rad(32.0 + k * 296.0 / 14.0), 1.03))
		_tube(band, 0.024, strap, 6, [], strap, false)
		var lens := []
		for sx in [-1.0, 1.0]:
			var p: Vector3 = _kh_surf(sx * 0.3, 1.0)
			var nn: Vector3 = _kh_nrm(p)
			lens.append(p + nn * 0.03)
			_xf_push_b(p + nn * 0.012, nn)
			_cyl(0.078, 0.084, 0.05, Vector3(0, 0, 0.0), strap, Vector3(90, 0, 0), 16)
			_torus(0.068, 0.02, Vector3(0, 0, 0.028), K_CHROME, K_CHROME)
			_ell_n(Vector3(0.062, 0.062, 0.03), Vector3(0, 0, 0.026), Color(0.25, 0.7, 1.0), 16, 7)
			_ell_n(Vector3(0.02, 0.013, 0.008), Vector3(-0.022, 0.024, 0.05), Color.white, 8, 4)
			_xf_pop()
		_tube([lens[0], (lens[0] + lens[1]) * 0.5 + Vector3(0, 0.012, -0.01), lens[1]], 0.016, strap, 6, [], strap, false)
	if fine:
		# franjinha em mechas pontudas saindo de baixo da borda
		for k in 7:
			var x: float = (k - 3) * 0.068
			var ax: float = abs(x)
			var ry: float = 0.549 - 1.5 * x * x
			var rz: float = -0.225 + 0.9 * x * x
			var ty: float = 0.452 - ax * 0.13 + (0.018 if k % 2 == 1 else 0.0)
			var tx: float = x * 1.08 + 0.022
			var mx: float = x * 1.04 + 0.011
			var my: float = (ry + ty) * 0.5
			_tube([Vector3(x, ry - 0.005, rz + 0.05), Vector3(x, ry - 0.008, _kf_front(x, ry - 0.008) - 0.024),
					Vector3(mx, my, _kf_front(mx, my) - 0.022), Vector3(tx, ty, _kf_front(tx, ty) - 0.008)],
					[0.05, 0.048, 0.034, 0.005], hair, 7, [], hair, false)
		for sx in [-1.0, 1.0]:
			var lk: float = 0.09 if girl else 0.0      # menina: mechas do lado mais compridas
			_tube([Vector3(sx * 0.26, 0.48, -0.12), Vector3(sx * 0.29, 0.41, -0.172), Vector3(sx * 0.305, 0.33, -0.176), Vector3(sx * (0.29 - lk * 0.3), 0.255 - lk, -0.171 + lk * 0.35)],
					[0.04, 0.038, 0.028 + lk * 0.1, 0.005], hair, 7, [], hair, false)
	if fine and not KID_PIRATA:
		# protetores das orelhas: aro, almofada e parafuso cromado
		for sx in [-1.0, 1.0]:
			_xf_push(Vector3(sx * 0.37, 0.3, 0.06), Vector3(0, 90, 0))
			_cyl(0.095, 0.095, 0.05, Vector3(), c.darkened(0.2), Vector3(90, 0, 0), 20)
			_torus(0.085, 0.026, Vector3(), trim, trim)
			_ball(0.032, Vector3(0, 0, sx * 0.03), K_CHROME, 8, 5)
			_xf_pop()
			_tube([Vector3(sx * 0.34, 0.23, 0.04), Vector3(sx * 0.24, 0.07, -0.07), Vector3(sx * 0.08, 0.02, -0.13)], 0.018, c.darkened(0.3), 6, [], c, false)
		_box(Vector3(0.05, 0.034, 0.02), Vector3(0.12, 0.05, -0.115), K_CHROME, Vector3(0, -35, 20))
		# estrelinha dourada do lado
		_xf_push_b(_kh_surf(1.2, 1.0) + Vector3(0, -0.05, 0), _kh_nrm(_kh_surf(1.2, 1.0)))
		_cyl(0.075, 0.075, 0.03, Vector3(), Color(1.0, 0.85, 0.2), Vector3(90, 0, 0), 5)
		_xf_pop()
	elif not fine:
		if not KID_PIRATA:
			_cyl(0.07, 0.07, 0.03, Vector3(0.24, 0.6, -0.05), Color(1.0, 0.85, 0.2), Vector3(-30, 0, 40), 5)      # estrelinha
		# franjinha saindo do capacete
		for k in 5:
			var xx: float = (k - 2) * 0.085
			_ell(Vector3(0.07, 0.06, 0.05), Vector3(xx, 0.54 - abs(xx) * 0.35, -0.255 + abs(xx) * 0.2), hair, 8, 5, Vector3(10, 0, -xx * 120.0))
		for sx in [-1.0, 1.0] if not KID_PIRATA else []:
			_cyl(0.1, 0.1, 0.06, Vector3(sx * 0.365, 0.3, 0.06), Color.white, Vector3(0, 0, 90), 14)
			_cyl(0.06, 0.06, 0.07, Vector3(sx * 0.37, 0.3, 0.06), c, Vector3(0, 0, 90), 12)
			_tube([Vector3(sx * 0.33, 0.24, 0.04), Vector3(sx * 0.2, 0.06, -0.08), Vector3(0, 0.02, -0.12)], 0.016, dark, 4, [], dark, false)
	if girl:
		_kid_girl_hair(c, hair, fine, not KID_PIRATA)
	if painted:
		# a pintura do rosto vem da textura; aqui so o narizinho em relevo
		_ell(Vector3(0.022, 0.017, 0.012), Vector3(0, 0.25, -0.334), Color(1.0, 0.86, 0.76, 0.5), 10, 6)
		return
	if happy:
		# olhinhos fechados de alegria e boca aberta com lingua
		for sx in [-1.0, 1.0]:
			_tube([Vector3(sx * 0.17, 0.3, -0.28), Vector3(sx * 0.115, 0.345, -0.305), Vector3(sx * 0.06, 0.3, -0.31)], 0.016, dark, 5)
		_ell(Vector3(0.11, 0.075, 0.04), Vector3(0, 0.155, -0.295), Color(0.5, 0.08, 0.12), 12, 6)
		_ell(Vector3(0.075, 0.035, 0.03), Vector3(0, 0.125, -0.31), Color(1.0, 0.45, 0.5), 10, 4)
		_ell(Vector3(0.08, 0.022, 0.02), Vector3(0, 0.205, -0.315), Color.white, 10, 4)
	else:
		# olhos grandes: branco, iris colorida, pupila e dois brilhos
		for sx in [-1.0, 1.0]:
			_ell(Vector3(0.068, 0.088, 0.03), Vector3(sx * 0.115, 0.31, -0.3), Color.white, 12, 7)
			_ell(Vector3(0.05, 0.065, 0.025), Vector3(sx * 0.112, 0.302, -0.316), iris, 10, 6)
			_ell(Vector3(0.03, 0.04, 0.02), Vector3(sx * 0.11, 0.3, -0.33), dark, 8, 5)
			_ball(0.017, Vector3(sx * 0.098, 0.325, -0.343), Color.white, 6, 4)
			# sobrancelha
			_tube([Vector3(sx * 0.165, 0.41, -0.27), Vector3(sx * 0.115, 0.425, -0.29), Vector3(sx * 0.065, 0.415, -0.295)], 0.012, hair.darkened(0.3), 4)
		# sorriso
		_tube([Vector3(-0.07, 0.185, -0.296), Vector3(-0.035, 0.162, -0.31), Vector3(0.035, 0.162, -0.31), Vector3(0.07, 0.185, -0.296)], 0.014, Color(0.65, 0.15, 0.2), 5)
	# narizinho e bochechas rosadas
	_ell(Vector3(0.03, 0.025, 0.025), Vector3(0, 0.245, -0.33), skin.darkened(0.08), 8, 5)
	for sx in [-1.0, 1.0]:
		_ell(Vector3(0.06, 0.035, 0.02), Vector3(sx * 0.2, 0.225, -0.25), Color(1.0, 0.58, 0.6), 8, 4, Vector3(0, sx * 30, 0))


# menina: maria-chiquinha com xuxinhas e um laco preso no elastico dos oculos
func _kid_girl_hair(c: Color, hair: Color, fine: bool, bow := true) -> void:
	var pinkish: bool = c.r > 0.75 and c.g < 0.6 and c.b > 0.35
	var tie: Color = Color(1.0, 0.85, 0.25) if pinkish else Color(1.0, 0.36, 0.66)
	var sg: int = 9 if fine else 6
	for sx in [-1.0, 1.0]:
		var root := Vector3(sx * 0.37, 0.27, 0.18)
		_tube([Vector3(sx * 0.3, 0.3, 0.14), root, Vector3(sx * 0.52, 0.17, 0.2), Vector3(sx * 0.58, 0.0, 0.18), Vector3(sx * 0.53, -0.13, 0.12)],
				[0.05, 0.068, 0.095, 0.078, 0.012], hair, sg, [], hair, false)
		if fine:
			_xf_push_b(root + Vector3(sx * 0.02, -0.01, 0.01), Vector3(sx * 0.7, -0.35, 0.6))
			_torus(0.06, 0.024, Vector3(), tie, tie)
			_xf_pop()
			_ball(0.042, root + Vector3(0, 0.07, 0.02), tie, 8, 5)
		else:
			_ball(0.06, root, tie, 6, 4)
	if not bow:
		return
	# laco grande no alto do capacete, puxado para a frente: de longe ja se ve que e a menina
	var a := -0.6
	var e := 0.92
	var p := KH_C + Vector3(sin(a) * cos(e) * KH_R.x, sin(e) * KH_R.y, -cos(a) * cos(e) * KH_R.z)
	var nn: Vector3 = _kh_nrm(p)
	_xf_push_b(p + nn * 0.02, nn)
	for sx in [-1.0, 1.0]:
		_ell(Vector3(0.13, 0.085, 0.042), Vector3(sx * 0.11, 0, 0.016), tie, 10 if fine else 6, 5 if fine else 3, Vector3(0, 0, sx * 18))
		if fine:
			_tube([Vector3(sx * 0.018, -0.015, 0.0), Vector3(sx * 0.06, -0.1, -0.006), Vector3(sx * 0.09, -0.17, -0.014)], [0.032, 0.028, 0.022], tie, 5, [], tie, false)
	_ball(0.052, Vector3(0, 0, 0.044), tie.darkened(0.15), 8, 5)
	_xf_pop()


# ---------------------------------------------------- piratinhas (jogo do barco)
# menino: chapeu de tres pontas com caveirinha e tapa-olho; menina: bandana de bolinhas e argolas
const P_SKIN := Color(1.0, 0.86, 0.76, 0.5)
const P_GOLD := Color(1.0, 0.8, 0.22)


# anel (listra, faixa, cinto) em volta do tronco na altura y
func _torso_ring(y: float, grow: float, r: float, col: Color, pts := 13) -> void:
	# secoes do tronco: [altura, meia largura, meia profundidade, curva]
	var T := [[-0.02, 0.2, 0.16, 2.2], [0.12, 0.25, 0.19, 2.4], [0.3, 0.27, 0.185, 2.6], [0.44, 0.25, 0.16, 2.4], [0.53, 0.12, 0.09, 2.0]]
	var hw := 0.2
	var dp := 0.16
	var ex := 2.2
	for i in T.size() - 1:
		var a: Array = T[i]
		var b: Array = T[i + 1]
		if y >= a[0] and y <= b[0]:
			var f: float = (y - a[0]) / (b[0] - a[0])
			hw = lerp(a[1], b[1], f)
			dp = lerp(a[2], b[2], f)
			ex = lerp(a[3], b[3], f)
	var ring := []
	for k in pts + 2:
		var t: float = (k % pts) * TAU / pts
		var ca: float = cos(t)
		var sa: float = sin(t)
		ring.append(Vector3(sign(ca) * pow(abs(ca), 2.0 / ex) * (hw + grow), y, sign(sa) * pow(abs(sa), 2.0 / ex) * (dp + grow)))
	_tube(ring, r, col, 6, [], col, false)


func _kid_pirate_torso(c: Color, girl: bool) -> void:
	var fine: bool = _hq >= 2
	var shirt := Color(0.99, 0.98, 0.94)
	var stripe: Color = Color(0.92, 0.16, 0.26) if girl else Color(0.12, 0.22, 0.6)
	var sash: Color = Color(0.2, 0.45, 0.95) if girl else Color(0.9, 0.12, 0.18)
	_loft([[-0.02, 0.0, 0.2, 0.16, 0.16, 2.2, 2.2], [0.12, 0.0, 0.25, 0.19, 0.19, 2.4, 2.4], [0.3, 0.0, 0.27, 0.19, 0.18, 2.6, 2.6],
			[0.44, 0.0, 0.25, 0.16, 0.16, 2.4, 2.4], [0.53, 0.0, 0.12, 0.09, 0.09, 2, 2]], shirt, Vector3(), Vector3(-90, 0, 0), 16, [], [], false)
	# camiseta listrada de marinheiro
	for y in ([0.2, 0.28, 0.36, 0.44] if fine else [0.24, 0.4]):
		_torso_ring(y, 0.004, 0.026, stripe)
	# pescoco e gola
	_cyl(0.1, 0.11, 0.12, Vector3(0, 0.52, 0), P_SKIN, Vector3(), 16)
	_xf_push(Vector3(0, 0.5, 0), Vector3(90, 0, 0))
	_torus(0.125, 0.03, Vector3(), shirt, shirt)
	_xf_pop()
	# faixa na cintura com no do lado, e cinto com fivela dourada
	_torso_ring(0.1, 0.01, 0.045, sash)
	_ball(0.06, Vector3(0.2, 0.1, -0.14), sash.darkened(0.1), 10, 6)
	for k in 2:
		var o: float = k * 0.05
		_tube([Vector3(0.2 + o, 0.08, -0.15), Vector3(0.23 + o * 1.2, -0.02, -0.16), Vector3(0.22 + o * 1.5, -0.12, -0.15)], [0.035, 0.03, 0.022], sash, 6, [], sash, false)
	_torso_ring(0.17, 0.006, 0.022, Color(0.18, 0.12, 0.1))
	_box(Vector3(0.1, 0.075, 0.03), Vector3(0, 0.17, -0.205), P_GOLD)
	_box(Vector3(0.06, 0.04, 0.034), Vector3(0, 0.17, -0.206), Color(0.18, 0.12, 0.1))
	if fine and not girl:      # colete aberto do capitao
		for sx in [-1.0, 1.0]:
			_tube([Vector3(sx * 0.12, 0.48, -0.13), Vector3(sx * 0.15, 0.34, -0.19), Vector3(sx * 0.14, 0.2, -0.2)], [0.022, 0.026, 0.024], Color(0.35, 0.18, 0.1), 6, [], c, false)
			_ball(0.02, Vector3(sx * 0.155, 0.3, -0.2), P_GOLD, 8, 5)


# cabeca de pirata (origem no pescoco)
func _kid_pirate_head(c: Color, hair: Color, fine: bool, girl: bool) -> void:
	var sg: int = 32 if fine else 14
	# cabelo cobrindo a cabeca e orelhinhas
	if fine:
		_ell_n(Vector3(0.36, 0.35, 0.345), Vector3(0, 0.36, 0.07), hair, 36, 22)
	else:
		_ell(Vector3(0.36, 0.35, 0.345), Vector3(0, 0.36, 0.07), hair, 14, 9)
	for sx in [-1.0, 1.0]:
		_ell(Vector3(0.05, 0.075, 0.045), Vector3(sx * 0.345, 0.27, 0.0), P_SKIN, 10, 6, Vector3(0, sx * 15, 0))
	if girl:
		# bandana vermelha de bolinhas brancas, com no atras
		var band := Color(0.92, 0.12, 0.2)
		var bc := Vector3(0, 0.45, 0.07)
		var br := Vector3(0.38, 0.31, 0.365)
		if fine:
			_ell_n(br, bc, band, 36, 20)
		else:
			_ell(br, bc, band, 14, 8)
		if fine:
			for k in 14:
				var a: float = k * 2.4 + 0.3
				var el: float = 0.25 + (k % 4) * 0.22
				var d := Vector3(sin(a) * cos(el), sin(el), -cos(a) * cos(el))
				var p: Vector3 = bc + Vector3(d.x * br.x, d.y * br.y, d.z * br.z)
				if p.y < 0.5 and p.z < 0.0:
					continue
				var nn := Vector3(d.x / br.x, d.y / br.y, d.z / br.z).normalized()
				_xf_push_b(p, nn)
				_ell_n(Vector3(0.034, 0.034, 0.012), Vector3(), Color(1, 1, 1), 12, 5)
				_xf_pop()
		_ball(0.07, Vector3(0, 0.36, 0.43), band.darkened(0.1), 10, 6)
		for sx in [-1.0, 1.0]:
			_tube([Vector3(sx * 0.03, 0.34, 0.45), Vector3(sx * 0.1, 0.24, 0.5), Vector3(sx * 0.13, 0.12, 0.46)], [0.05, 0.045, 0.02], band, 7, [], band, false)
		# argolas douradas
		for sx in [-1.0, 1.0]:
			_xf_push(Vector3(sx * 0.37, 0.165, -0.01), Vector3(0, 70, 0))
			_torus(0.045, 0.01, Vector3(), P_GOLD, P_GOLD)
			_xf_pop()
	else:
		# chapeu de tres pontas: copa, aba e tres abas levantadas com debrum dourado
		var hat := Color(0.13, 0.11, 0.14)
		var hc := Vector3(0, 0.6, 0.06)
		if fine:
			_ell_n(Vector3(0.31, 0.22, 0.3), hc, hat, 32, 16)
		else:
			_ell(Vector3(0.31, 0.22, 0.3), hc, hat, 12, 7)
		for k in 3:
			var a: float = deg2rad(60.0 + k * 120.0)
			var ctr := hc + Vector3(sin(a) * 0.33, 0.0, -cos(a) * 0.33)
			_xf_push(ctr, Vector3(28, rad2deg(PI - a), 0))
			if fine:
				_ell_n(Vector3(0.36, 0.15, 0.035), Vector3(), hat, 28, 10)
				var edge := []
				for j in 9:
					var t: float = -0.94 + j * 0.235
					edge.append(Vector3(t * 0.36, sqrt(max(0.0, 1.0 - t * t)) * 0.15, 0.0))
				_tube(edge, 0.016, P_GOLD, 6, [], P_GOLD, false)
			else:
				_ell(Vector3(0.36, 0.15, 0.035), Vector3(), hat, 10, 5)
			_xf_pop()
		if not fine:
			_ball(0.05, hc + Vector3(0, 0.02, -0.3), Color.white, 6, 4)      # caveirinha de longe
		# elastico do tapa-olho (o tapa-olho e pintado no rosto)
		_tube([Vector3(-0.285, 0.34, -0.19), Vector3(-0.368, 0.37, 0.02), Vector3(-0.33, 0.42, 0.22), Vector3(-0.21, 0.47, 0.345)], 0.012, Color(0.08, 0.07, 0.08), 5, [], c, false)
		if not fine:
			_ell(Vector3(0.07, 0.08, 0.02), Vector3(-0.115, 0.31, -0.315), Color(0.08, 0.07, 0.08), 8, 5)


# braco com luva: ombro na origem, apontando para -Z
func _kid_arm(c: Color, girl := false) -> void:
	var suit := Color(0.98, 0.98, 1.0)
	var glove: Color = P_SKIN if KID_PIRATA else c.darkened(0.25)
	_ball(0.09, Vector3(), suit, 10, 6)
	_tube([Vector3(0, 0, 0), Vector3(0, -0.01, -ARM_LEN * 0.5), Vector3(0, 0, -ARM_LEN + 0.02)], [0.085, 0.078, 0.072], suit, 10, [], suit, false)
	if KID_PIRATA:
		var stripe: Color = Color(0.92, 0.16, 0.26) if girl else Color(0.12, 0.22, 0.6)
		for k in (3 if _hq >= 2 else 1):
			_torus(0.084, 0.014, Vector3(0, 0, -0.08 - k * 0.1), stripe, stripe)
		_torus(0.08, 0.035, Vector3(0, 0, -ARM_LEN + 0.03), suit, suit)
	if _hq < 2:
		if not KID_PIRATA:
			_cyl(0.085, 0.085, 0.07, Vector3(0, 0, -ARM_LEN + 0.02), c, Vector3(90, 0, 0), 12)
		_ell(Vector3(0.095, 0.08, 0.11), Vector3(0, 0, -ARM_LEN - 0.07), glove, 10, 6)
		_ell(Vector3(0.035, 0.035, 0.06), Vector3(0.07, 0.03, -ARM_LEN - 0.04), glove, 6, 4, Vector3(0, 25, 0))
		return
	var z0: float = -ARM_LEN
	if not KID_PIRATA:
		# faixa na manga
		_tube([Vector3(0, 0.083, -0.02), Vector3(0, 0.075, -ARM_LEN * 0.5), Vector3(0, 0.07, -ARM_LEN + 0.03)], 0.014, c, 4, [], c, false)
		# luva de piloto: punho largo com tira, mao, quatro dedos dobrados e polegar
		_cyl(0.084, 0.1, 0.1, Vector3(0, 0, z0 + 0.01), glove, Vector3(90, 0, 0), 16)
		_box(Vector3(0.12, 0.03, 0.05), Vector3(0, 0.09, z0 + 0.01), Color(0.2, 0.2, 0.26), Vector3(-6, 0, 0))
	_ell(Vector3(0.085, 0.062, 0.08), Vector3(0, 0.0, z0 - 0.08), glove, 12, 8)
	if not KID_PIRATA:
		_ell(Vector3(0.06, 0.02, 0.05), Vector3(0, 0.058, z0 - 0.085), Color(0.97, 0.97, 1.0), 10, 4)      # protetor dos dedos
	for f in 4:
		var x: float = -0.054 + f * 0.036
		var ln: float = 1.0 - abs(f - 1.5) * 0.08
		_tube([Vector3(x, 0.03, z0 - 0.12), Vector3(x, 0.01, z0 - 0.12 - 0.05 * ln), Vector3(x, -0.04, z0 - 0.125 - 0.045 * ln), Vector3(x, -0.06, z0 - 0.1)],
				0.019, glove, 6, [], glove, false)
		_ell_n(Vector3(0.019, 0.019, 0.019), Vector3(x, -0.06, z0 - 0.1), glove, 8, 5)
	_tube([Vector3(0.06, 0.0, z0 - 0.05), Vector3(0.082, 0.03, z0 - 0.1), Vector3(0.06, 0.045, z0 - 0.135)], [0.024, 0.022, 0.019], glove, 6, [], glove, false)
	_ell_n(Vector3(0.019, 0.019, 0.019), Vector3(0.06, 0.045, z0 - 0.135), glove, 8, 5)


# piloto parado, fundido na malha (rivais)
func _kid_static(c: Color) -> void:
	var st: Array = _seat()
	if st.empty():
		return
	var keep := _xf
	var base: Transform = keep * Transform(Basis(Vector3(st[1], 0, 0)), st[0])
	_xf = base
	if _lod >= 1:      # de longe: bonequinho resumido (corpo, cabeca, capacete/chapeu e bracos)
		_kid_far(c)
		_xf = keep
		return
	_kid_body(c)
	for sx in [-1.0, 1.0]:
		_xf = base * Transform(Basis(Vector3(_arm_rest(), 0, 0)), Vector3(sx * 0.3, 0.42, 0))
		_kid_arm(c, int(c.r * 13.0 + c.g * 7.0 + c.b * 3.0) % 2 == 1)
	_xf = keep


func _kid_far(c: Color) -> void:
	var shirt: Color = Color(0.99, 0.98, 0.94) if KID_PIRATA else Color(0.98, 0.98, 1.0)
	_ell(Vector3(0.26, 0.28, 0.19), Vector3(0, 0.27, 0), shirt, 8, 4)
	_ell(Vector3(0.33, 0.32, 0.31), Vector3(0, 0.82, -0.03), Color(1.0, 0.89, 0.8, 0.5), 8, 4)
	if KID_PIRATA:
		_ell(Vector3(0.36, 0.35, 0.345), Vector3(0, 0.88, 0.07), Color(0.3, 0.18, 0.1), 8, 4)
		_ell(Vector3(0.46, 0.12, 0.42), Vector3(0, 1.14, 0.06), Color(0.13, 0.11, 0.14), 8, 3)
	else:
		_ell(KH_R, KH_C + Vector3(0, 0.52, 0), c, 8, 4)
	for sx in [-1.0, 1.0]:
		_tube([Vector3(sx * 0.3, 0.42, 0), Vector3(sx * 0.3, 0.42 + sin(_arm_rest()) * ARM_LEN, -cos(_arm_rest()) * ARM_LEN)], 0.08, shirt, 6, [], c, false)


# braco apontando para a direcao d (no espaco do piloto): rotacao do ombro (o braco nasce para -Z)
func _arm_euler(d: Vector3, sx: float) -> Vector3:
	var n: Vector3 = d.normalized()
	return Vector3(asin(clamp(n.y, -1.0, 1.0)), atan2(-n.x, -n.z), sx * -0.3)


# angulo dos bracos do piloto (cada modelo pode ter o seu: 3o item de _seat)
func _arm_rest() -> float:
	var st: Array = _seat()
	return st[2] if st.size() > 2 else ARM_REST


# piloto do jogador: corpo e bracos separados, para comemorar
func _make_rider(c: Color) -> void:
	rider = null
	head = null
	arms.clear()
	var st: Array = _seat()
	if st.empty():
		return
	rider = Spatial.new()
	rider.translation = st[0]
	rider.rotation.x = st[1]
	model.add_child(rider)
	var painted: bool = _kid_face_ready()
	var kb := "kidb" + c.to_html() + str(painted) + str(kid_g)
	if not _meshes.has("kidhFalse" + c.to_html() + str(kid_g)):
		_meshes.erase(kb)      # cabeca deste genero ainda nao existe: monta tudo
	if not _meshes.has(kb):
		_begin()
		_hq = 2
		_kid_torso(c, kid_g == 1)
		_meshes[kb] = _done()
		_begin()
		_hq = 2
		_kid_arm(c, kid_g == 1)
		_meshes["kida" + c.to_html() + str(kid_g)] = _done()
		if painted:      # rosto pintado: a mesma cabeca serve para as duas caras (so troca a textura)
			_begin()
			_hq = 2
			_kid_head(c, false, true, kid_g == 1)
			var hm: Mesh = _done()
			_meshes["kidhFalse" + c.to_html() + str(kid_g)] = hm
			_meshes["kidhTrue" + c.to_html() + str(kid_g)] = hm
		else:
			for hp in [false, true]:
				_begin()
				_hq = 1
				_kid_head(c, hp, false, kid_g == 1)
				_meshes["kidh" + str(hp) + c.to_html() + str(kid_g)] = _done()
	var kl := "kidL" + c.to_html() + str(painted) + str(kid_g)      # versao leve (corrida: piloto de costas, pequeno na tela)
	if not _meshes.has(kl + "b") or not _meshes.has(kl + "h1"):
		_begin()
		_hq = 1
		_kid_torso(c, kid_g == 1)
		_meshes[kl + "b"] = _done()
		_begin()
		_hq = 1
		_kid_arm(c, kid_g == 1)
		_meshes[kl + "a"] = _done()
		_begin()
		_hq = 1
		_kid_head(c, false, painted, kid_g == 1)
		_meshes[kl + "h0"] = _done()
		if painted:      # rosto pintado: a mesma cabeca serve para as duas caras
			_meshes[kl + "h1"] = _meshes[kl + "h0"]
		else:
			_begin()
			_hq = 1
			_kid_head(c, true, false, kid_g == 1)
			_meshes[kl + "h1"] = _done()
	rider_ms = [[_meshes[kb], _meshes["kida" + c.to_html() + str(kid_g)], _meshes["kidhFalse" + c.to_html() + str(kid_g)], _meshes["kidhTrue" + c.to_html() + str(kid_g)]],
			[_meshes[kl + "b"], _meshes[kl + "a"], _meshes[kl + "h0"], _meshes[kl + "h1"]]]
	rider_lo = false
	var body := MeshInstance.new()
	body.mesh = _meshes[kb]
	body.material_override = gmat
	rider.add_child(body)
	rider_body = body
	head = MeshInstance.new()
	head.mesh = _meshes["kidhFalse" + c.to_html() + str(kid_g)]
	head.material_override = gmat
	head.translation = Vector3(0, 0.52, 0)
	rider.add_child(head)
	head_meshes = [_meshes["kidhFalse" + c.to_html() + str(kid_g)], _meshes["kidhTrue" + c.to_html() + str(kid_g)]]
	face_mi = null
	if painted:
		if not _meshes.has("kidface"):
			_meshes["kidface"] = _face_patch()
		face_mi = MeshInstance.new()
		face_mi.mesh = _meshes["kidface"]
		face_mi.material_override = face_mats[kid_g * 2]
		head.add_child(face_mi)
		# logo da Lazer & Sport atras do capacete e no peito
		var dt := _tex_mip("res://dardo.png")
		if dt and not KID_PIRATA:
			_decal(head, dt, Vector3(0, 0.33, 0.456), Vector3(0, -0.105, 0.994), 0.2)
			_decal(body, dt, Vector3(0.11, 0.33, -0.196), Vector3(0.15, 0.05, -1.0), 0.12)
		var cv := _tex_mip("res://caveira.png")
		if cv and KID_PIRATA and kid_g == 0:
			_decal(head, cv, Vector3(0, 0.705, -0.222), Vector3(0, 0.57, -0.82), 0.15)
	for sx in [-1.0, 1.0]:
		var an := MeshInstance.new()
		an.mesh = _meshes["kida" + c.to_html() + str(kid_g)]
		an.material_override = gmat
		an.translation = Vector3(sx * 0.3, 0.42, 0)
		an.rotation.x = _arm_rest()
		rider.add_child(an)
		arms.append(an)


# comemoracoes do piloto: cada jogada boa tem o seu jeito de festejar
# 0 olha para tras sorrindo (so nas jogadas grandes) | 1 soco no ar | 2 os dois bracos em V
# 3 tchauzinho de lado | 4 dancinha com a cabeca | 5 susto da batida (olha para tras, sem sorriso)
var cheer_kind := 0
var cheer_last := -1


func _cheer(t := 1.1, kind := -1) -> void:
	if kind < 0:      # sorteia uma comemoracao diferente da ultima
		var opts := [1, 3, 4]
		if CHEER_ARMS >= 2:
			opts.append(2)
		kind = opts[randi() % opts.size()]
		if kind == cheer_last:
			kind = opts[(opts.find(kind) + 1) % opts.size()]
	if cheer_t > 0.0 and cheer_kind == 5 and kind != 5:      # nao corta o susto no meio
		return
	if kind != 5 and cheer_t <= 0.0 and t >= 1.0 and state == PLAY:
		_play_snd("cheer")
	if kind != cheer_kind:
		cheer_t = 0.0
	cheer_kind = kind
	cheer_last = kind
	cheer_t = max(cheer_t, t)


func _rider_lod(lo: bool) -> void:
	if rider == null or rider_ms.size() < 2 or rider_lo == lo or not is_instance_valid(rider_body):
		return
	rider_lo = lo
	var ms: Array = rider_ms[1 if lo else 0]
	rider_body.mesh = ms[0]
	for an in arms:
		an.mesh = ms[1]
	head_meshes = [ms[2], ms[3]]


func _rider_anim(dt: float) -> void:
	if rider == null:
		return
	cheer_t = max(0.0, cheer_t - dt)
	var want := 1.0 if (cheer_t > 0.0 or state == WIN) else 0.0
	var kind: int = cheer_kind if state == PLAY else 0
	cheer_k = lerp(cheer_k, want, min(1.0, dt * (15.0 if kind == 5 else 10.0)))
	var happy: bool = cheer_k > 0.25 and kind != 5
	var st: Array = _seat()
	var driving: bool = state == PLAY or state == WIN
	var sv: float = steer if state == PLAY else 0.0
	var ar: float = st[2] if st.size() > 2 else ARM_REST
	var grip: Vector3 = call("_grips") if has_method("_grips") else Vector3()
	for i in arms.size():
		var sx := -1.0 if i == 0 else 1.0
		var an: MeshInstance = arms[i]
		# maos no comando: no volante uma sobe e a outra desce; no guidao/manche as duas viram juntas
		var hold := Vector3(ar, 0.0, 0.0)
		var reach := 1.0
		if grip != Vector3():      # guidao de moto: o braco aponta para a manopla e estica o necessario
			var lp: Vector3 = rider.transform.xform_inv(Vector3(sx * grip.x, grip.y, grip.z)) - an.translation
			var ln: float = max(0.01, lp.length())
			var dn: Vector3 = lp / ln
			hold = Vector3(asin(clamp(dn.y, -1.0, 1.0)) + sx * sv * 0.04, atan2(-dn.x, -dn.z), 0.0)
			reach = clamp(ln / (ARM_LEN + 0.07), 0.8, 1.3)
		elif UI_LAYOUT == 0 or UI_LAYOUT == 3:
			hold = Vector3(ar - sx * sv * 0.32, -sv * 0.12, 0.0)
		else:
			hold = Vector3(ar + sx * sv * 0.1, -sv * 0.3, 0.0)
		var up: float = cheer_k if (i < CHEER_ARMS or state == WIN) else 0.0
		# pose de festa dada pela DIRECAO do braco (x = para fora, y = para cima, -z = para a frente):
		# sempre aberto e um pouco a frente do corpo, entao a mao nunca atravessa o capacete
		var cdir := Vector3(sx * 0.5, 0.84 + sin(t_all * 17.0 + i * 1.4) * 0.08, -0.32)
		match kind:
			1:      # soco no ar: o braco de fora sobe e desce, na frente do ombro
				up = cheer_k if i == 1 else 0.0
				cdir = Vector3(sx * 0.42, 0.85 + sin(t_all * 13.0) * 0.12, -0.36)
			2:      # os dois bracos em V
				up = cheer_k
				cdir = Vector3(sx * 0.62, 0.78 + sin(t_all * 9.0 + i * PI) * 0.05, -0.3)
			3:      # tchauzinho de lado
				up = cheer_k if i == 1 else 0.0
				cdir = Vector3(sx * (0.6 + 0.2 * sin(t_all * 11.0)), 0.78, -0.28)
			4:      # dancinha: as maos ficam no comando
				up = 0.0
			5:      # susto: as maos soltam do comando para a frente
				up = cheer_k * 0.6
				cdir = Vector3(sx * 0.55, 0.4, -0.75)
		if state == WIN and fin_hold != null:      # podio: uma mao ergue o troféu, a outra acena
			up = cheer_k
			if i == 1:
				cdir = Vector3(0.42, 0.9 + sin(t_all * 3.0) * 0.05, -0.18)
			else:
				cdir = Vector3(-(0.6 + 0.16 * sin(t_all * 9.0)), 0.78, -0.3)
		var cheer := _arm_euler(cdir, sx)
		an.rotation = hold.linear_interpolate(cheer, up)
		an.scale = Vector3(1.0, 1.0, lerp(reach, 1.0, up))
		if i == 1 and fin_hold != null and is_instance_valid(fin_hold):
			# o troféu fica preso no punho (a base na mao, o copo acima e para fora da cabeca)
			var hand: Vector3 = an.transform.xform(Vector3(0.0, 0.0, -(ARM_LEN + 0.05)))
			fin_hold.translation = hand + Vector3(0.03, -0.16, 0.0)
			fin_hold.visible = cheer_k > 0.5
	# o corpo sente a pista: quica com a suspensao, deita na curva, vai para tras na arrancada
	var bob: float = clamp(-m_susp_v * 0.02, -0.05, 0.05) if driving else sin(t_all * 2.4) * 0.008
	var hop: float = abs(sin(t_all * 13.0)) * 0.07 * cheer_k
	if kind == 4:
		hop = abs(sin(t_all * 10.0)) * 0.05 * cheer_k
	elif kind == 5:
		hop = 0.0
	rider.translation.y = st[0].y + hop + bob
	var hm: Mesh = head_meshes[1 if happy else 0]
	if head.mesh != hm:
		head.mesh = hm
	if face_mi:
		var fm: Material = face_mats[kid_g * 2 + (1 if happy else 0)]
		if face_mi.material_override != fm:
			face_mi.material_override = fm
	var lean_z: float = -sv * 0.14 - (m_roll * 0.6 if UI_LAYOUT == 0 else 0.0)
	var wig := 0.0
	if kind == 4:
		wig = sin(t_all * 10.0) * 0.13 * cheer_k
	elif kind == 5:
		wig = sin(t_all * 26.0) * 0.08 * cheer_k
	rider.rotation.z = lerp(rider.rotation.z, lean_z * (1.0 - cheer_k) + wig, min(1.0, dt * 7.0))
	if state == WIN:      # na vitoria o corpo todo vira para a camera
		head.rotation = Vector3(0, sin(t_all * 6.0) * 0.25, sin(t_all * 9.0) * 0.12)
	else:
		# olha para o lado da curva e mantem a cabeca em pe; comemorando, cada festa tem o seu gesto
		var look := Vector3(clamp(m_acc * 0.004, -0.08, 0.1), -sv * 0.4, -(m_roll + rider.rotation.z) * 0.55)
		var back := Vector3(0.1, -1.35, sin(t_all * 11.0) * 0.08)      # pescoco ate ~80 graus; o tronco gira o resto
		match kind:
			1:
				back = Vector3(0.08 + sin(t_all * 13.0) * 0.1, -0.35, 0.06)
			2:
				back = Vector3(-0.3, sin(t_all * 4.0) * 0.3, sin(t_all * 8.0) * 0.1)
			3:
				back = Vector3(0.04, -1.2, 0.18)
			4:
				back = Vector3(sin(t_all * 10.0) * 0.07, sin(t_all * 5.0) * 0.45, sin(t_all * 10.0) * 0.28)
			5:
				back = Vector3(0.16, -1.2 + sin(t_all * 18.0) * 0.18, sin(t_all * 23.0) * 0.12)
		if state == MENU or state == SPLASH:
			back = Vector3(-0.12, sin(t_all * 4.0) * 0.15, sin(t_all * 9.0) * 0.14)
		head.rotation = head.rotation.linear_interpolate(look.linear_interpolate(back, cheer_k), min(1.0, dt * 14.0))
		if state == MENU and kid_zoom > 0.0 and cam != null:      # zoom do piloto: o rosto olha para a camera (nunca so o capacete)
			var ez: float = kid_zoom * kid_zoom * (3.0 - 2.0 * kid_zoom)
			var par: Spatial = head.get_parent()
			var tc: Vector3 = par.global_transform.basis.xform_inv(cam.global_transform.origin - head.global_transform.origin)
			if tc.length() > 0.01:
				tc = tc.normalized()
				var olhar := Vector3(clamp(asin(clamp(tc.y, -1.0, 1.0)) * 0.85, -0.25, 0.6), clamp(atan2(-tc.x, -tc.z) * 0.6, -0.6, 0.6), head.rotation.z * 0.5)
				head.rotation = head.rotation.linear_interpolate(olhar, ez)
	var turn := ((fin_turn if fin_on else PI) if state == WIN else 0.0)
	if state == PLAY and (kind == 0 or kind == 5):      # olhando para tras: o tronco gira junto com a cabeca
		turn = -(0.55 if kind == 0 else 0.35) * cheer_k
	rider.rotation.y = lerp(rider.rotation.y, turn, min(1.0, dt * 4.0))
	# arrancada: so um pouquinho para tras; comemorando, o corpo vem para a frente
	var lean_x: float = st[1] + rider_lean + ((clamp(m_acc * 0.006, -0.1, 0.06) - 0.12 * cheer_k) if state == PLAY else 0.0)
	rider.rotation.x = lerp(rider.rotation.x, 0.0 if state == WIN else lean_x, min(1.0, dt * 5.0))


func _veh_color() -> Color:
	var md: Dictionary = MODELS[model_i]
	return md.col if md.has("col") else COLORS[color_i]


func _respawn_player() -> void:
	kid_fade_on = false
	if player:
		player.queue_free()
	player = Spatial.new()
	add_child(player)
	model = MeshInstance.new()
	model.mesh = _vehicle_mesh(_veh_color(), false)
	model.material_override = gmat
	player.add_child(model)
	wheels.clear()
	_bm = model_i
	for wd in _wheel_defs():
		var key: String = "wh%.2f/%.2f" % [wd[1], wd[2]] + _veh_color().to_html()
		if not _meshes.has(key):
			_begin()
			_hq = 2
			_wheel_geo(wd[1], wd[2], _veh_color())
			_meshes[key] = _done()
		var wn := MeshInstance.new()
		wn.mesh = _meshes[key]
		wn.material_override = gmat
		wn.translation = wd[0]
		model.add_child(wn)
		wheels.append([wn, wd[1], wd[0]])
	blob = MeshInstance.new()
	var qm := QuadMesh.new()
	qm.size = BLOB_SIZE
	blob.mesh = qm
	blob.material_override = blob_mat
	blob.rotation_degrees.x = -90.0
	player.add_child(blob)
	trail = _particles(16, 0.45, 0.85, TRAIL_COLOR)
	trail.local_coords = false
	trail.direction = Vector3(0, 0.4, 1)
	trail.spread = 25.0
	trail.initial_velocity = 3.0
	trail.gravity = Vector3(0, 1.5, 0)
	trail.hue_variation = 0.05
	trail.hue_variation_random = 1.0
	trail.translation = TRAIL_POS
	player.add_child(trail)
	_make_rider(_veh_color())
	_vehicle_extras()


func _reset_run(i: int, start_d: float) -> void:
	_finale_end()
	theme_i = i
	_ring_setup(i)
	time_left = tempo_fase
	pace = 1.0
	hurt_t = 0.0
	ghost_on = false
	# moedas e obstaculos da partida inteira (todas as voltas), em ordem de distancia
	if objs_root:
		if booting:
			objs_root.free()      # ainda na abertura: pode apagar tudo de uma vez
		else:
			objs_root.visible = false      # some na hora e e apagado aos poucos (_trash_tick)
			obj_trash.append(objs_root)
	objs_root = Spatial.new()
	add_child(objs_root)
	objs.clear()
	_gen_level()
	objs.sort_custom(self, "_by_d")
	obj_lo = 0
	obj_mk = 0
	lap_now = 0
	_respawn_player()
	pd = start_d
	lat = 0.0
	py = 0.0
	speed = 0.0
	run_coins = 0
	shake = 0.0
	squash = 0.0
	steer = 0.0
	touching = false
	confetti.emitting = false
	head_a = 0.0
	lat_v = 0.0
	lat_a = 0.0
	push_v = 0.0
	m_roll = 0.0
	m_roll_v = 0.0
	m_pitch = 0.0
	m_pitch_v = 0.0
	m_susp = 0.0
	m_susp_v = 0.0
	m_acc = 0.0
	m_lift = 0.0
	speed_last = 0.0
	win_speed = 7.0
	_start_vars()
	cam_lat = 0.0
	cam_y = py
	cam_look = 0.0
	cam_roll = 0.0
	cam.translation = _pos(pd - CAM_BACK, 0.0, py + CAM_UP)
	_objs_make(pd + 260.0)
	if player:
		_parts_clear(player)      # rastro/fumaca de outra partida nao reaparece no lugar antigo


# zera as particulas (as que estavam escondidas voltariam congeladas no lugar antigo)
func _parts_clear(n: Node) -> void:
	for c in n.get_children():
		if c is CPUParticles:
			var e: bool = c.emitting
			c.restart()
			c.emitting = e
		_parts_clear(c)


func _go_menu() -> void:
	_demo_off()
	_open(theme_i, 40.0, "_menu_ready")


func _menu_ready() -> void:
	_finale_end()
	state = MENU
	menu.visible = true
	hud.visible = false
	result.visible = false
	_refresh_menu()
	_goto_step(3 if (not modo_ficha or credits >= fichas_partida) else 0)


func _start(i: int) -> void:
	if building:
		return
	_demo_off()
	_play_snd("click")
	menu.visible = false
	result.visible = false
	var fo := menu.get_focus_owner()
	if fo:
		fo.release_focus()
	_open(i, 0.0, "_start2")


func _start2() -> void:
	state = PLAY
	cam.h_offset = 0.0
	cam.v_offset = 0.0
	menu.visible = false
	result.visible = false
	hud.visible = true
	count_t = 3.0
	time_lbl.text = "%d:%02d" % [int(tempo_fase) / 60, int(tempo_fase) % 60]
	time_lbl.add_color_override("font_color", Color.white)
	hud_clk.col = Color.white
	hud_clk.frac = 1.0
	hud_clk.update()
	hud_last_c = -1
	hud_last_i = ""
	_coin_fly_clear()
	count_n = 4
	fps_t = 0.0
	fps_n = 0


# ---------------------------------------------------------------- vitrine (modo parado)
func _demo_start() -> void:
	if building:
		return
	demo_on = true
	demo_fading = false
	demo_n += 1
	idle_t = 0.0
	menu.visible = false
	result.visible = false
	hud.visible = false
	att.visible = true
	var fo := menu.get_focus_owner()
	if fo:
		fo.release_focus()
	# cada cena mostra outro veiculo e outro piloto; a cada duas cenas, outro cenario
	model_i = (model_i + 1 + randi() % int(max(1, MODELS.size() - 1))) % MODELS.size() if MODELS.size() > 1 else 0
	kid_g = (kid_g + 1) % 2 if demo_n > 1 else randi() % 2
	var th: int = theme_i
	if demo_n > 1 and demo_n % 2 == 1:
		th = (theme_i + 1) % THEMES.size()
	theme_focus = th
	_open(th, 0.0, "_demo_go")


func _demo_go() -> void:
	if not demo_on:
		return
	_start2()
	hud.visible = false
	count_t = 0.0
	demo_t = 0.0
	demo_act = 3.0
	demo_k = 0.0
	time_left = tempo_fase
	att_scn.text = str(THEMES[theme_i].name).to_upper()
	att_desc.text = THEME_DESC[theme_i] if theme_i < THEME_DESC.size() else ""
	att_scn_bg.modulate.a = 0.0
	if demo_tw and demo_tw.is_valid():
		demo_tw.kill()
	demo_tw = create_tween()
	demo_tw.tween_property(att_fade, "color:a", 0.0, 0.6)
	demo_tw.parallel().tween_property(att_scn_bg, "modulate:a", 1.0, 0.6)
	demo_tw.tween_interval(6.0)
	demo_tw.tween_property(att_scn_bg, "modulate:a", 0.0, 0.8)


func _demo_tick(dt: float) -> void:
	demo_t += dt
	time_left = max(time_left, 40.0)      # na vitrine a partida nunca acaba
	# piloto automatico: vai atras do que e bom e foge do que atrapalha
	var goal: float = lat
	var bads := []
	var found := false
	var i: int = obj_lo
	while i < objs.size():
		var o: Dictionary = objs[i]
		i += 1
		if o.d > pd + 34.0:
			break
		if not o.on or o.d < pd + 1.5:
			continue
		if o.t in DEMO_BAD:
			if o.d < pd + 22.0:
				bads.append(o)
		elif not found:
			goal = o.lat
			found = true
	for b in bads:
		if abs(b.lat - goal) < 2.8:
			goal = b.lat + (3.4 if goal >= b.lat else -3.4)
	goal = clamp(goal, -ROAD_HALF * 0.82, ROAD_HALF * 0.82)
	var want: float = clamp((goal - lat) * 0.34, -1.0, 1.0)
	demo_k = lerp(demo_k, want, min(1.0, dt * 6.0))
	demo_act -= dt
	if demo_act <= 0.0:      # aperta o botao de vez em quando (turbo, tiro, pulo...)
		demo_act = rand_range(2.2, 4.5)
		_action()
	if demo_t > VITRINE_CENA and not demo_fading and not building:
		demo_fading = true
		if demo_tw and demo_tw.is_valid():
			demo_tw.kill()
		demo_tw = create_tween()
		demo_tw.tween_property(att_fade, "color:a", 1.0, 0.45)
		demo_tw.tween_callback(self, "_demo_start")


# alguem apertou o botao (ou pos ficha) na vitrine
func _demo_exit() -> void:
	if building:
		att_flash = 1.0
		return
	if modo_ficha and credits < fichas_partida:
		att_flash = 1.0      # sem credito: o convite "insira a ficha" pula na tela
		_play_snd("no")
		return
	_play_snd("good")
	_go_menu()


func _demo_off() -> void:
	if demo_tw and demo_tw.is_valid():
		demo_tw.kill()
	demo_on = false
	demo_fading = false
	demo_k = 0.0
	idle_t = 0.0
	if att:
		att.visible = false
		att_fade.color.a = 0.0


func _make_attract() -> void:
	att = _full(ui, Control.new())
	att.mouse_filter = Control.MOUSE_FILTER_IGNORE
	att.visible = false
	att_top = ColorRect.new()
	att_top.color = Color(UI_DARK.r, UI_DARK.g, UI_DARK.b, 0.42)
	att_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	att.add_child(att_top)
	att_bot = ColorRect.new()
	att_bot.color = Color(UI_DARK.r, UI_DARK.g, UI_DARK.b, 0.5)
	att_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	att.add_child(att_bot)
	_ui_fx(att)
	att_title = _title_node(att, 150, 92)
	var lg := Logo.new()
	lg.tex = logo_tex
	lg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	att.add_child(lg)
	att_logo = lg
	att_tag = _label(att, "DEMONSTRAÇÃO", 24, Color(1, 1, 1, 0.9))
	# placa do cenario que aparece em cada cena
	att_scn_bg = Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UI_DARK.r, UI_DARK.g, UI_DARK.b, 0.82)
	sb.border_color = UI_ACCENT
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(int(min(UI_RADIUS, 30)))
	att_scn_bg.add_stylebox_override("panel", sb)
	att_scn_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	att.add_child(att_scn_bg)
	att_scn = _label(att_scn_bg, "", 40, UI_ACCENT)
	att_desc = _label(att_scn_bg, "", 26, Color.white)
	# convite grande piscando
	att_cta_bg = Panel.new()
	var cb := StyleBoxFlat.new()
	cb.bg_color = UI_ACCENT
	cb.border_color = Color.white
	cb.set_border_width_all(6)
	cb.set_corner_radius_all(48)
	cb.shadow_color = Color(0, 0, 0, 0.35)
	cb.shadow_size = 10
	att_cta_bg.add_stylebox_override("panel", cb)
	att_cta_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	att.add_child(att_cta_bg)
	att_cta = _label(att_cta_bg, "", 46, Color.white)
	att_sub = _label(att, "", 30, Color(1, 1, 1, 0.95))
	att_fade = ColorRect.new()
	att_fade.color = Color(0, 0, 0, 0)
	att_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full(att, att_fade)


func _att_tick(dt: float) -> void:
	if att == null or not att.visible:
		return
	var vs := get_viewport().get_visible_rect().size
	att_flash = max(0.0, att_flash - dt * 1.6)
	att_top.rect_position = Vector2()
	att_top.rect_size = Vector2(vs.x, 176)
	att_bot.rect_position = Vector2(0, vs.y - 196)
	att_bot.rect_size = Vector2(vs.x, 196)
	# titulo do jogo balancando e logo da Lazer & Sport no canto
	att_title.rect_size = Vector2(min(vs.x * 0.62, 820.0), 150)
	att_title.rect_position = Vector2((vs.x - att_title.rect_size.x) * 0.5, 12)
	att_title.rect_pivot_offset = att_title.rect_size * 0.5
	att_title.rect_scale = Vector2.ONE * (1.0 + 0.04 * sin(t_all * 2.6))
	att_title.rect_rotation = sin(t_all * 1.3) * 1.5
	att_logo.rect_position = Vector2(18, 12)
	att_logo.rect_size = Vector2(170, 118) if logo_tex else Vector2(80, 80)
	att_tag.rect_size = att_tag.get_minimum_size()
	att_tag.rect_position = Vector2(vs.x - att_tag.rect_size.x - 22.0, 18)
	att_tag.modulate.a = 0.45 + 0.45 * abs(sin(t_all * 2.0))
	# convite: livre = aperte o botao; ficha = insira a ficha (com credito: aperte o botao)
	var need_coin: bool = modo_ficha and credits < fichas_partida
	att_cta.text = "INSIRA A FICHA!" if need_coin else "APERTE O BOTÃO E JOGUE!"
	att_sub.text = "CRÉDITOS: %d" % credits if modo_ficha else ""
	att_sub.visible = modo_ficha
	att_cta.rect_size = att_cta.get_minimum_size()
	var cs: Vector2 = att_cta.rect_size + Vector2(80, 26)
	att_cta_bg.rect_size = cs
	att_cta_bg.rect_position = Vector2((vs.x - cs.x) * 0.5, vs.y - 168.0)
	att_cta.rect_position = (cs - att_cta.rect_size) * 0.5
	att_cta_bg.rect_pivot_offset = cs * 0.5
	var beat: float = abs(sin(t_all * 3.2))
	att_cta_bg.rect_scale = Vector2.ONE * (1.0 + 0.06 * beat + 0.22 * att_flash)
	att_cta_bg.modulate = Color(1, 1, 1, 0.75 + 0.25 * beat).linear_interpolate(Color(1.0, 0.5, 0.5, 1.0), att_flash)
	att_sub.rect_size = att_sub.get_minimum_size()
	att_sub.rect_position = Vector2((vs.x - att_sub.rect_size.x) * 0.5, vs.y - 62.0)
	# placa do cenario (canto de cima, abaixo do titulo)
	att_scn.rect_size = att_scn.get_minimum_size()
	att_desc.rect_size = att_desc.get_minimum_size()
	var pw: float = max(att_scn.rect_size.x, att_desc.rect_size.x) + 56.0
	att_scn_bg.rect_size = Vector2(pw, 112)
	att_scn_bg.rect_position = Vector2((vs.x - pw) * 0.5, 186)
	att_scn.rect_position = Vector2((pw - att_scn.rect_size.x) * 0.5, 10)
	att_desc.rect_position = Vector2((pw - att_desc.rect_size.x) * 0.5, 62)


func _kid_fade(on: bool) -> void:
	if on == kid_fade_on or model == null:
		return
	kid_fade_on = on
	ghost_mat.set_shader_param("alpha", 0.3)
	model.material_override = ghost_mat if on else gmat
	for ch in model.get_children():
		if ch == rider:
			continue
		if ch is MeshInstance and (ch.material_override == gmat or ch.material_override == ghost_mat):
			ch.material_override = ghost_mat if on else gmat


func _again() -> void:
	_res_play(theme_i)


func _next() -> void:
	_res_play((theme_i + 1) % THEMES.size())


# jogar de novo / proxima direto do placar: no modo ficha precisa de ficha
func _res_play(i: int) -> void:
	if modo_ficha:
		if credits < fichas_partida:
			_play_snd("no")
			res_need_t = 1.8
			idle_t = 0.0
			return
		credits -= fichas_partida
	op_games += 1
	_save()
	_start(i)


# relogio da fase. Nao existe vida nem derrota: a fase acaba na chegada ou quando o
# tempo termina. O ritmo recebe um ajuste leve para a chegada casar com o relogio.
func _clock(dt: float) -> void:
	var before := int(ceil(time_left))
	time_left = max(0.0, time_left - dt)
	var need: float = (level_len - pd) / max(time_left, 0.4)
	var want: float = clamp(need / (BASE_SPEED + theme_i * 1.3), 0.88, 1.6)
	pace = lerp(pace, want, min(1.0, dt * 0.9))
	pd += speed * (pace - 1.0) * dt
	var now := int(ceil(time_left))
	if now != before:
		time_lbl.text = "%d:%02d" % [now / 60, now % 60]
		var low: bool = now <= 10
		var tc := Color(1.0, 0.45, 0.3) if low else Color.white
		time_lbl.add_color_override("font_color", tc)
		hud_clk.col = tc
		if now <= 5 and now > 0:
			_play_snd("click", 1.4)
	var fr: float = clamp(time_left / tempo_fase, 0.0, 1.0)
	if abs(fr - hud_clk.frac) > 0.008:
		hud_clk.frac = fr
		hud_clk.update()


# "dano de mentirinha": nada se perde, so o visual de quem levou um susto
func _hurt(dur: float) -> void:
	hurt_t = max(hurt_t, dur)
	if state == PLAY:
		_cheer(0.9, 5)
		_on_hurt()


func _ghost(node: Node, on: bool) -> void:
	for fm in face_mats:
		fm.set_shader_param("alpha", 0.4 if on else 1.0)
	for ch in node.get_children():
		if ch is MeshInstance and (ch.material_override == gmat or ch.material_override == ghost_mat):
			ch.material_override = ghost_mat if on else gmat
		_ghost(ch, on)


func _finish() -> void:
	state = WIN
	win_t = 0.0
	var st := _finish_stars()
	stars_by_theme[theme_i] = int(max(stars_by_theme[theme_i], st))
	bank += run_coins
	_save()
	_play_snd("win")
	res_title.text = _finish_text()
	res_stars.n = st
	res_stars.update()
	res_coins.text = "+%d %s!" % [run_coins, COIN_NAME]


# -------------------------------------------------------------- controle
func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.scancode == KEY_F11 and not OS.has_feature("mobile"):
		OS.window_fullscreen = not OS.window_fullscreen
	if op_on:
		_op_input(e)
		get_tree().set_input_as_handled()
		return
	if VOLANTE_MOUSE and e is InputEventMouseMotion:
		mouse_steer = clamp(mouse_steer + e.relative.x * 0.006, -1.0, 1.0)
	# credito: tecla ou botao ligado ao moedeiro / noteiro. No modo LIVRE a ficha nao faz nada
	# (nem som, nem pula a abertura, nem conta como mexer no jogo)
	if (e is InputEventKey and e.scancode in TECLAS_FICHA) or (e is InputEventJoypadButton and e.button_index in JOY_FICHA):
		get_tree().set_input_as_handled()
		if modo_ficha and e.is_pressed() and not e.is_echo():
			idle_t = 0.0
			_add_credit()
		return
	if e.is_pressed():
		idle_t = 0.0


func _unhandled_input(e: InputEvent) -> void:
	if state == SPLASH:
		if e.is_pressed():
			_end_splash()
		return
	if demo_on:      # vitrine: o botao (ou um toque na tela) chama para jogar
		if e.is_pressed() and not e.is_echo():
			if e.is_action("ui_cancel"):
				_back()
			elif e.is_action("ui_accept") or (e is InputEventKey and e.scancode in TECLAS_BOTAO) \
					or (e is InputEventJoypadButton and e.button_index in JOY_BOTAO) or e is InputEventMouseButton or e is InputEventScreenTouch:
				_demo_exit()
		return
	if state == PLAY and count_t <= 0.0 and e.is_pressed() and not e.is_echo():      # o botao: turbo / tiro
		if e.is_action("ui_accept") or (e is InputEventKey and e.scancode in TECLAS_BOTAO) \
				or (e is InputEventJoypadButton and e.button_index in JOY_BOTAO) or (e is InputEventMouseButton and e.button_index == BUTTON_RIGHT):
			_action()
			return
	if e is InputEventMouseButton and e.button_index == BUTTON_LEFT:
		touching = e.pressed
		_steer_from(e.position.x)
	elif e is InputEventMouseMotion and touching:
		_steer_from(e.position.x)
	elif e.is_action_pressed("ui_cancel"):
		_back()


func _steer_from(x: float) -> void:
	var w := get_viewport().get_visible_rect().size.x
	touch_steer = clamp((x - w * 0.5) / (w * 0.22), -1.0, 1.0)


func _read_steer() -> float:
	if demo_on:
		return demo_k
	# controle remoto / teclado / D-pad
	var k := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	if Input.is_key_pressed(KEY_A):
		k -= 1.0
	if Input.is_key_pressed(KEY_D):
		k += 1.0
	# volante do Pico / volante USB / analogico do joystick
	var ax := _joy_steer()
	if abs(ax) > abs(k):
		k = ax
	if VOLANTE_MOUSE and abs(mouse_steer) > abs(k):
		k = mouse_steer
	if k == 0.0 and touching:
		k = touch_steer
	return clamp(k, -1.0, 1.0)


func _process(dt: float) -> void:
	if state == PLAY and count_t <= 0.0 and not building:
		_gov_tick(dt)
	dt = min(dt, 0.05)
	t_all += dt
	steer = lerp(steer, _play_steer(dt), min(1.0, dt * 12.0))
	_layout()
	_vista_tick(dt)
	if load_box.visible:
		load_bar.value = lerp(load_bar.value, load_k, min(1.0, dt * 8.0))
		load_txt.text = "PREPARANDO" + ".".repeat(1 + int(t_all * 3.0) % 3)
	_engine_tick(dt)
	_amb_tick(dt)
	_att_tick(dt)
	if not obj_trash.empty():
		_trash_tick()
	_hud_logo_tick()
	_op_hold_tick(dt)
	_cred_tick(dt)
	if op_on:
		_op_tick(dt)
	if player and fx_follow:      # efeitos da coleta andam junto com o veiculo
		fx_follow.translation = player.translation
	if boot_bar:
		var bshow: bool = booting and splash.visible and splash_wait
		boot_bar.visible = bshow
		boot_lbl.visible = bshow
		if bshow:
			var vs0 := get_viewport().get_visible_rect().size
			boot_bar.rect_size = Vector2(520, 16)
			boot_bar.rect_position = Vector2((vs0.x - 520.0) * 0.5, vs0.y - 64.0)
			boot_bar.value = lerp(boot_bar.value, clamp((boot_n + load_k) / float(boot_total), 0.0, 1.0), min(1.0, dt * 6.0))
			boot_lbl.text = "PREPARANDO OS CENÁRIOS" + ".".repeat(1 + int(t_all * 3.0) % 3)
			boot_lbl.rect_size = boot_lbl.get_minimum_size()
			boot_lbl.rect_position = Vector2((vs0.x - 360.0) * 0.5, vs0.y - 104.0)
			boot_lbl.rect_size.x = 360.0
	idle_t += dt
	if not demo_on and abs(Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")) + abs(_joy_steer()) > 0.35:
		idle_t = 0.0
	if vitrine_on and not demo_on and not building and player != null:
		if (state == WIN and result.visible and idle_t > VOLTA_VITRINE) or \
				(state == MENU and idle_t > VOLTA_VITRINE * (1.5 if (modo_ficha and sel_step == 0) else 3.0)):
			_demo_start()
	if state == LOAD or player == null:
		return
	_ring_place()
	_fauna_tick(dt)

	match state:
		MENU, SPLASH:
			steer = 0.0
			player.translation = _pos(pd, 0.0, py)
			var showroom := _showroom(dt)
			player.rotation.y = _yaw(pd) + menu_spin
			blob.translation.y = blob_y - py
			# camera: passeia em volta; na escolha do veiculo fica parada em 3/4 de frente e o veiculo gira
			menu_cam_a = lerp_angle(menu_cam_a, (_yaw(pd) + PI + 0.62) if showroom else t_all * 0.4, min(1.0, dt * (2.5 if showroom else 1.2)))
			var a := menu_cam_a
			var cdist: float = 8.0 + (2.2 if (showroom and UI_LAYOUT == 2) else 0.0)
			var cpos: Vector3 = player.translation + Vector3(sin(a) * cdist, 2.6, cos(a) * cdist)
			var clook: Vector3 = player.translation + Vector3(0, 0.1, 0)
			var want_z: float = 1.0 if (state == MENU and sel_step == 3 and rider != null) else 0.0
			kid_zoom = move_toward(kid_zoom, want_z, dt * 1.5)
			var e: float = kid_zoom * kid_zoom * (3.0 - 2.0 * kid_zoom)
			if e > 0.0 and rider != null:
				var hp: Vector3 = rider.global_transform.origin + Vector3(0, 0.55, 0)
				var fw: Vector3 = -player.global_transform.basis.z
				var zc: Vector3 = hp + fw.rotated(Vector3.UP, 0.45 * sin(t_all * 0.45)) * KID_CAM.x + Vector3(0, KID_CAM.y, 0)
				cpos = cpos.linear_interpolate(zc, e)
				clook = clook.linear_interpolate(hp + Vector3(0, KID_CAM.z, 0), e)
			cam.translation = cpos
			cam.look_at(clook, Vector3.UP)
			if KID_FADE:
				_kid_fade(e > 0.35)
			if objs_root:      # chegando perto do piloto: os rivais da largada saem da frente
				objs_root.visible = e < 0.3
			# cada tela de menu mostra o veiculo num lugar: no meio, ao lado do painel, mais alto...
			cam.h_offset = [0.0, -1.7, 0.0, 0.0][UI_LAYOUT] * (1.0 - e)
			cam.v_offset = [0.0, 0.3, -0.85, -0.7][UI_LAYOUT] * (1.0 - e)      # aviao mais alto: o pedestal nao encosta no "ESCOLHA"
			_menu_tick(dt)
			if state == MENU:
				_menu_flow(dt)
		PLAY:
			if count_t > 0.0:      # contagem 3, 2, 1...
				count_t -= dt
				var n := int(ceil(count_t))
				if n != count_n:
					count_n = n
					_count_say(n)
				_menu_tick(dt)
			else:
				trail.emitting = true
				if demo_on:
					_demo_tick(dt)
				_play(dt)
				_clock(dt)
				_collide()
			_place(dt)
			coin_lbl.text = str(int(max(0, run_coins - coin_air)))
			info_lbl.text = _hud_text()
			bar.value = pd / level_len
			_hud_fx(dt)
			# acabou o tempo: se a chegada esta logo ali, deixa cruzar a linha
			var lp := int(pd / ring_len)
			if lp != lap_now and lp < laps:      # cruzou a largada: nova volta
				lap_now = lp
				if lp == laps - 1:
					_say("ÚLTIMA VOLTA!", true)
				_play_snd("good", 0.9)
			if pd >= level_len or (time_left <= 0.0 and (pd < level_len - 30.0 or speed < 4.0)):
				end_gap = level_len - pd
				_finish()
		WIN:
			win_t += dt
			speed = move_toward(speed, win_speed, dt * 9.0)
			pd += speed * dt
			head_a = lerp(head_a, 0.0, min(1.0, dt * 5.0))
			lat_v = 0.0
			_body(dt, 0.0, clamp(m_acc * 0.006, -0.1, 0.08))
			_win_tick(dt)
			_place(dt)
			_finale(dt)
			if win_t > FIN_RES and not result.visible:      # primeiro a festa, depois o placar
				result.visible = true
				hud.visible = false
				idle_t = 0.0      # a contagem para voltar ao inicio comeca quando o placar aparece
				res_need_t = 0.0
				menu_btn.text = "Sair" if modo_ficha else "Menu"
				(next_btn if (not modo_ficha or credits >= fichas_partida) else menu_btn).grab_focus()
			if result.visible:
				_result_nav(dt)
				# quanto falta para voltar sozinho (vitrine, ou menu da ficha) / aviso de ficha
				var left: float = (VOLTA_VITRINE - idle_t) if (vitrine_on or modo_ficha) else 99.0
				res_need_t = max(0.0, res_need_t - dt)
				if res_need_t > 0.0:
					back_lbl.text = "Insira a ficha para jogar!"
					back_lbl.modulate.a = 0.55 + 0.45 * abs(sin(t_all * 8.0))
				else:
					back_lbl.text = ("Voltando ao início em %d" % int(ceil(max(0.0, left)))) if left < 11.0 else " "
					back_lbl.modulate.a = 1.0
			if modo_ficha and not vitrine_on and result.visible and idle_t > VOLTA_VITRINE:      # volta sozinho para o menu
				_go_menu()

	if state == PLAY:
		kid_zoom = 0.0
	_rider_lod(state == PLAY)
	_rider_anim(dt)
	if pops.size() > 0:
		_pops_tick(dt)
	# susto da batida: o veiculo fica meio transparente e piscando por um instante
	if hurt_t > 0.0 or ghost_on:
		hurt_t -= dt
		var gh: bool = hurt_t > 0.0 and state == PLAY
		if gh != ghost_on:
			ghost_on = gh
			_ghost(player, gh)
		if gh:
			ghost_mat.set_shader_param("alpha", 0.42 + 0.22 * sin(t_all * 24.0))
	# so mostra (e gira) o que esta perto: menos draw calls
	var show_far: float = [95.0, 115.0, 135.0][quality] * pc_k
	if obj_far_max > 0.0:
		show_far = min(show_far, obj_far_max * max(1.0, pc_k))
	var n_objs := objs.size()
	_objs_make(pd + show_far + 60.0)
	while obj_lo < n_objs and objs[obj_lo].d < pd - 14.0:      # o que ficou para tras sai da conta
		var po: Dictionary = objs[obj_lo]
		if po.on and po.t == "coin":
			coin_streak = 0
		if po.has("n"):
			var gone: MeshInstance = po.n
			if po.t == "coin":      # moeda que ficou para tras: o no e apagado (a cena fica leve)
				gone.free()
				po.erase("n")
				po.erase("h")
			elif gone.visible:
				gone.visible = false
		obj_lo += 1
	var oi := obj_lo
	while oi < n_objs:
		var o: Dictionary = objs[oi]
		oi += 1
		var dd: float = o.d - pd
		if dd > show_far:
			break
		var vis: bool = o.show and dd > -12.0
		var n: MeshInstance = o.n
		if n.visible != vis:
			n.visible = vis
		if vis and o.t == "coin":
			var cm: Mesh = coin_hi if dd < 34.0 * pc_k else coin_lo
			if n.mesh != cm:
				n.mesh = cm
			if COIN_KIND == 2:
				n.rotation.y = o.yaw + sin(t_all * 2.6 + o.d * 0.21) * 0.75
			else:
				n.rotation.y += dt * 4.0
			if o.on:
				n.translation.y = o.y + sin(t_all * 3.2 + o.d * 0.35) * 0.14
				o.h.scale = Vector3.ONE * (0.82 + 0.22 * sin(t_all * 7.0 + o.d * 0.9))


# ---------------------------------------------------- festa de chegada
# No lugar do confete: nas corridas um PODIO 3D com os tres primeiros pilotos
# (degraus de ouro, prata e bronze, trofeu girando, chafariz de faiscas e fogos);
# no aviao e na lancha cada jogo tem a sua festa (_finale_start / _finale_tick).
# Comeca com um clarão, a camera passeia devagar e o placar aparece depois.
const FIN_START := 1.3      # o veiculo freia e entao a festa comeca
const FIN_RES := 5.2        # quando aparece o placar
const POD_H := [1.7, 1.15, 0.7]      # altura dos degraus (1o no meio, 2o a esquerda, 3o a direita)
const POD_X := [0.0, -3.3, 3.3]
var fin_root: Spatial
var fin_on := false
var fin_t := 0.0
var fin_turn := PI          # para onde o piloto vira na festa
var fin_a0 := 0.0           # angulo da camera em volta da festa
var fin_cam := Vector3(0, 3.3, 13.5)
var fin_look := Vector3(0, 1.7, 0)
var fin_me := Transform()   # onde fica o jogador no podio (local do fin_root)
var fin_trophy: MeshInstance
var fin_trophy_y := 0.0
var fin_hold: MeshInstance = null      # troféu na mao do campeao (jogador em 1o)
var fin_fw := []
var fin_fw_t := 0.0
var fin_fw_n := 0
var fin_flash: ColorRect


func _finale(dt: float) -> void:
	if win_t < FIN_START:
		return
	if not fin_on:
		fin_on = true
		fin_t = 0.0
		fin_fw.clear()
		fin_fw_t = 0.3
		fin_trophy = null
		win_speed = 0.0
		fin_root = Spatial.new()
		add_child(fin_root)
		fin_root.translation = player.translation
		fin_root.rotation.y = _yaw(pd)
		hud.visible = false
		if fin_flash == null:
			fin_flash = ColorRect.new()
			fin_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_full(ui, fin_flash)
		fin_flash.color = Color(1, 1, 1, 1)
		fin_flash.visible = true
		var tw := fin_flash.create_tween()
		tw.tween_property(fin_flash, "color:a", 0.0, 0.5)
		tw.tween_callback(fin_flash, "hide")
		_play_snd("cheer")
		_finale_start()
	fin_t += dt
	_finale_tick(dt)


func _finale_end() -> void:
	fin_on = false
	fin_turn = PI
	if has_method("_finale_clear"):
		call("_finale_clear")
	if fin_root:
		fin_root.queue_free()
		fin_root = null
	fin_fw.clear()
	fin_trophy = null
	if fin_hold and is_instance_valid(fin_hold):
		fin_hold.queue_free()
	fin_hold = null


# camera da festa: chega um pouco de longe e passeia devagar em volta
func _finale_cam(dt: float) -> void:
	var a: float = fin_a0 + sin(fin_t * 0.32) * 0.38
	var e: float = _ease(fin_t / 1.3)
	var r: float = Vector2(fin_cam.x, fin_cam.z).length() * (1.0 + 0.3 * (1.0 - e))
	var c := Vector3(sin(a) * r, fin_cam.y * (1.0 + 0.2 * (1.0 - e)), cos(a) * r)
	cam.translation = fin_root.to_global(c)
	cam.look_at(fin_root.to_global(fin_look), Vector3.UP)
	cam.h_offset = 0.0
	cam.v_offset = 0.0
	cam.fov = lerp(cam.fov, 52.0, min(1.0, dt * 4.0))


# fogos de artificio: estouros coloridos no ceu, um de cada vez (3 emissores reaproveitados)
func _fireworks(dt: float, area: Vector3, base: Vector3) -> void:
	if fin_fw.empty():
		for k in 3:
			var f := _particles(42, 1.5, 0.5, Color(1, 0.8, 0.3))
			f.one_shot = true
			f.explosiveness = 0.95
			f.direction = Vector3.UP
			f.spread = 180.0
			f.initial_velocity = 7.5
			f.initial_velocity_random = 0.25
			f.damping = 2.5
			f.gravity = Vector3(0, -3.0, 0)
			f.local_coords = false
			f.hue_variation = 0.06
			f.hue_variation_random = 1.0
			fin_root.add_child(f)
			fin_fw.append(f)
	fin_fw_t -= dt
	if fin_fw_t > 0.0:
		return
	fin_fw_t = rand_range(0.45, 0.8)
	var f: CPUParticles = fin_fw[fin_fw_n % 3]
	fin_fw_n += 1
	f.color = Color.from_hsv(randf(), 0.7, 1.0)
	f.global_transform.origin = fin_root.to_global(base + Vector3(rand_range(-area.x, area.x), rand_range(-area.y, area.y), rand_range(-area.z, area.z)))
	f.restart()
	_play_snd(["fogos", "fogos1", "fogos2"][fin_fw_n % 3], rand_range(0.92, 1.12))


# podio 3D (local: degraus ao longo de x, a frente olha para +z)
func m_fin_podium() -> void:
	var body := Color(0.96, 0.96, 0.98)
	var tops := [Color("ffd21f"), Color(0.8, 0.82, 0.88), Color("d9874a")]
	_box(Vector3(10.8, 0.12, 7.6), Vector3(0, 0.06, 0.4), Color(0.78, 0.1, 0.14))      # tapete vermelho
	for k in 3:
		var x: float = POD_X[k]
		var h: float = POD_H[k]
		_box(Vector3(3.2, h, 6.0), Vector3(x, h * 0.5, 0), body)
		_box(Vector3(3.34, 0.16, 6.14), Vector3(x, h + 0.04, 0), tops[k])
		_box(Vector3(3.26, 0.12, 0.06), Vector3(x, h - 0.16, 3.02), tops[k])
		_box(Vector3(3.26, 0.12, 0.06), Vector3(x, 0.26, 3.02), UI_ACCENT)
	for sx in [-1.0, 1.0]:      # portico com faixa xadrez
		_cyl(0.18, 0.2, 6.6, Vector3(sx * 5.5, 3.3, -3.4), body, Vector3(), 10)
		_ball(0.34, Vector3(sx * 5.5, 6.75, -3.4), tops[0], 10, 6)
	for i in 16:
		for j in 2:
			_box(Vector3(0.69, 0.6, 0.12), Vector3(-5.18 + i * 0.69, 5.5 + j * 0.6, -3.4), Color.white if (i + j) % 2 == 0 else Color(0.08, 0.08, 0.1))
	_cyl(1.0, 1.0, 0.1, Vector3(0, 5.8, -3.32), Color.white, Vector3(90, 0, 0), 20)      # disco do logo


func m_fin_trophy() -> void:
	var g := Color("ffd21f")
	_cyl(0.46, 0.52, 0.22, Vector3(0, 0.11, 0), Color(0.32, 0.2, 0.12), Vector3(), 14)
	_cyl(0.3, 0.38, 0.1, Vector3(0, 0.27, 0), g, Vector3(), 14)
	_cyl(0.09, 0.13, 0.42, Vector3(0, 0.53, 0), g, Vector3(), 10)
	_ball(0.16, Vector3(0, 0.76, 0), g, 10, 6)
	_cyl(0.56, 0.2, 0.8, Vector3(0, 1.22, 0), g, Vector3(), 16)
	_cyl(0.6, 0.56, 0.08, Vector3(0, 1.64, 0), g.lightened(0.2), Vector3(), 16)
	for sx in [-1.0, 1.0]:
		_xf_push(Vector3(sx * 0.6, 1.25, 0), Vector3())
		_torus(0.22, 0.05, Vector3(), g, g)
		_xf_pop()
	_xf_push(Vector3(0, 1.3, 0.52), Vector3())
	_star3d(0.2, 0.09, 0.05, Color(1.0, 0.45, 0.2))
	_xf_pop()


# top = 3 entradas (1o, 2o, 3o): "me" = o jogador, ou a malha do rival (ja com o piloto)
func _podium_start(top: Array, me_rank: int, s: float) -> void:
	fin_root.translation = _pos(pd + 20.0, 0.0, 0.0)
	fin_root.rotation.y = _yaw(pd + 20.0)
	fin_a0 = 0.0
	fin_turn = 0.0
	fin_cam = Vector3(0, 3.4, 13.5) * s
	fin_look = Vector3(0, 1.9, 0) * s
	var pm := MeshInstance.new()
	pm.mesh = _mesh_of("fin_podium")
	pm.material_override = gmat
	pm.scale = Vector3.ONE * s
	fin_root.add_child(pm)
	var lg := _tex_mip("res://dardo.png")
	if lg:
		_decal(fin_root, lg, Vector3(0, 5.8, -3.25) * s, Vector3(0, 0, 1), 1.8 * s)
	for k in 3:
		if _font(120):
			var lb := Label3D.new()
			lb.text = str(k + 1)
			lb.font = _font(120)
			lb.pixel_size = 0.0048 * s
			lb.modulate = [Color("ffc400"), Color(0.62, 0.66, 0.76), Color("d0763a")][k]
			lb.translation = Vector3(POD_X[k], POD_H[k] * 0.5 + 0.02, 3.07) * s
			fin_root.add_child(lb)
		var p := Vector3(POD_X[k], POD_H[k] + 0.12, 0.4) * s
		if typeof(top[k]) == TYPE_STRING:
			fin_me = Transform(Basis(Vector3.UP, PI + [0.0, 0.22, -0.22][k]), p)
		elif top[k] is Mesh:
			var vi := MeshInstance.new()
			vi.mesh = top[k]
			vi.material_override = gmat
			vi.translation = p
			vi.rotation.y = PI + [0.0, 0.22, -0.22][k]
			fin_root.add_child(vi)
	if me_rank > 3:      # fora do podio: fica na frente, festejando do mesmo jeito
		fin_me = Transform(Basis(Vector3.UP, PI), Vector3(0, 0.14, 6.6) * s)
	if fin_hold and is_instance_valid(fin_hold):
		fin_hold.queue_free()
	fin_hold = null
	var roofed: bool = MODELS[model_i].get("roof", false)      # capota em cima do piloto: troféu flutua
	if me_rank == 1 and rider != null and arms.size() >= 2 and not roofed:
		# o campeao segura o troféu erguido (a posicao segue a mao a cada quadro em _rider_anim)
		fin_hold = MeshInstance.new()
		fin_hold.mesh = _mesh_of("fin_trophy")
		fin_hold.material_override = gmat
		fin_hold.scale = Vector3.ONE * (0.5 + max(0.0, ARM_LEN - 0.42) * 0.4)
		fin_hold.rotation = Vector3(0.0, PI, -0.15)      # estrela virada para a camera, inclinado para fora
		rider.add_child(fin_hold)
	else:
		# troféu flutuando acima da cabeca de quem ganhou (nunca encosta no piloto)
		var top_h := 3.1 if roofed else 2.6
		if top[0] is Mesh:
			top_h = (top[0] as Mesh).get_aabb().end.y
		fin_trophy = MeshInstance.new()
		fin_trophy.mesh = _mesh_of("fin_trophy")
		fin_trophy.material_override = gmat
		fin_trophy_y = (POD_H[0] + 0.12) * s + top_h + 0.5
		fin_trophy.translation = Vector3(0, fin_trophy_y, 0.4 * s)
		fin_trophy.scale = Vector3.ONE * 1.0 * s
		fin_root.add_child(fin_trophy)
	for sx in [-1.0, 1.0]:      # chafariz de faiscas douradas na frente do 1o lugar
		var sp := _particles(28, 0.9, 0.26 * s + 0.08, Color(1.0, 0.85, 0.35))
		sp.direction = Vector3(sx * 0.15, 1, 0.1)
		sp.spread = 10.0
		sp.initial_velocity = 6.0 * s + 1.0
		sp.initial_velocity_random = 0.3
		sp.gravity = Vector3(0, -9.0, 0)
		sp.local_coords = false
		sp.translation = Vector3(sx * 1.75, POD_H[0] + 0.1, 2.9) * s
		fin_root.add_child(sp)
		sp.emitting = true


func _podium_tick(dt: float) -> void:
	var me: Transform = fin_root.global_transform * fin_me
	player.global_transform = Transform(me.basis.orthonormalized(), me.origin)
	model.rotation = model.rotation.linear_interpolate(Vector3(), min(1.0, dt * 8.0))
	model.translation = model.translation.linear_interpolate(Vector3(), min(1.0, dt * 8.0))
	trail.emitting = false
	if fin_trophy:
		fin_trophy.rotation.y += dt * 1.6
		fin_trophy.translation.y = fin_trophy_y + sin(t_all * 2.2) * 0.12
	_fireworks(dt, Vector3(7.0, 1.5, 1.5) * fin_cam.z / 13.5, Vector3(0, 9.0, -5.0) * fin_cam.z / 13.5)
	_finale_cam(dt)


# o volante como setinhas: devolve -1/+1 uma vez por virada (e devagar se ficar segurando virado)
func _nav_step(dt: float, k: float) -> int:
	if abs(k) < 0.25:      # voltou para o meio
		nav_arm = true
		nav_hold = 0.0
		nav_dir = 0
		return 0
	if abs(k) < 0.45:
		return 0
	var d := 1 if k > 0.0 else -1
	if nav_arm or d != nav_dir:
		nav_arm = false
		nav_dir = d
		nav_hold = 0.0
		return d
	nav_hold += dt
	if nav_hold > 1.1:      # segurando virado: anda uma por vez, sem pular as do meio
		nav_hold = 0.45
		return d
	return 0


# placar no jogo livre: volante escolhe Menu / De novo / Proxima, o botao confirma
func _result_nav(dt: float) -> void:
	var dir := _nav_step(dt, _read_steer() if not touching else 0.0)
	if dir == 0:
		return
	var list := []
	for b in next_btn.get_parent().get_children():
		if b is Button and b.visible:
			list.append(b)
	var cur: int = list.find(result.get_focus_owner())
	if cur >= 0:
		var nx: int = int(clamp(cur + dir, 0, list.size() - 1))
		if nx != cur:
			list[nx].grab_focus()
			_play_snd("click")


# suaviza o comeco e o fim de uma manobra (giro, mortal, looping)
func _ease(x: float) -> float:
	x = clamp(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


# direcao com inercia: o volante vira o veiculo e ele anda para onde aponta.
# k = velocidade lateral maxima; half = limite da pista; rate = rapidez da resposta
func _drive(k: float, half: float, dt: float, rate := 9.0) -> void:
	lat_half = half
	var vref: float = max(speed, BASE_SPEED * 0.75)
	var want: float = steer * asin(clamp(k / vref, 0.0, 0.95))
	if (lat >= half and want > 0.0) or (lat <= -half and want < 0.0):
		want = 0.0      # encostou na beirada: endireita
	head_a = lerp(head_a, want, min(1.0, dt * rate))
	var v: float = sin(head_a) * vref
	lat_a = lerp(lat_a, (v - lat_v) / max(dt, 0.001), min(1.0, dt * 10.0))
	lat_v = v
	push_v = lerp(push_v, 0.0, min(1.0, dt * 5.0))
	lat = clamp(lat + (lat_v + push_v) * dt, -half, half)


# balanco da carroceria: molas que buscam o alvo e passam um pouquinho do ponto (fica natural)
func _body(dt: float, roll_to: float, pitch_to: float, stiff := 90.0, damp := 11.0) -> void:
	m_roll_v += ((roll_to - m_roll) * stiff - m_roll_v * damp) * dt
	m_roll += m_roll_v * dt
	m_pitch_v += ((pitch_to - m_pitch) * stiff - m_pitch_v * damp) * dt
	m_pitch += m_pitch_v * dt


func _place(dt: float) -> void:
	player.translation = _pos(pd, lat, py)
	player.rotation.y = _yaw(pd)
	blob.translation.y = blob_y - py
	var bs: float = clamp(1.0 - py * 0.06, 0.4, 1.0)      # a sombra encolhe quando o veiculo sobe
	blob.scale = Vector3(bs, bs, 1.0)
	if blob_hook:
		call("_blob_tune")
	shake = move_toward(shake, 0.0, dt * 2.5)
	m_acc = lerp(m_acc, clamp((speed - speed_last) / max(dt, 0.001), -40.0, 40.0), min(1.0, dt * 6.0))
	speed_last = speed
	m_susp_v += (-m_susp * 150.0 - m_susp_v * 13.0) * dt
	m_susp = clamp(m_susp + m_susp_v * dt, -0.3, 0.25)
	if state != PLAY:
		m_lift = lerp(m_lift, 0.0, min(1.0, dt * 6.0))
	# rodas: giram, as da frente estercam e todas ficam no chao enquanto a carroceria balanca
	var grounded: bool = py <= 0.0
	var four: bool = wheels.size() > 2
	for w in wheels:
		var wn: MeshInstance = w[0]
		var wp: Vector3 = w[2]
		wn.rotation.x -= speed * dt / w[1]
		if wp.z < 0.0:
			wn.rotation.y = -head_a * (1.5 if four else 0.6)
		if four:
			var wy: float = wp.y - 0.1
			if grounded:
				wy = wp.y - m_susp - wp.x * tan(clamp(m_roll, -0.3, 0.3)) + wp.z * tan(clamp(m_pitch, -0.3, 0.3))
			wn.translation.y = lerp(wn.translation.y, wy, min(1.0, dt * 20.0))
	squash = move_toward(squash, 0.0, dt * 4.0)
	model.scale = Vector3(1.0 + squash * 0.12, 1.0 - squash * 0.18, 1.0 + squash * 0.12)
	if ROAD:
		var bounce: float = abs(sin(t_all * 16.0)) * 0.03 * clamp(speed / BASE_SPEED, 0.0, 1.0) if grounded else 0.0
		model.translation.y = m_lift + m_susp + bounce
	# camera com atraso: acompanha de lado mais devagar, olha para onde o veiculo vai e sente o pulo
	cam_lat = lerp(cam_lat, lat * 0.72, min(1.0, dt * 6.0))
	cam_y = lerp(cam_y, py, min(1.0, dt * 4.5))
	var want := _pos(pd - CAM_BACK + cam_drop * 1.2, cam_lat + cam_side, cam_y + CAM_UP - cam_drop)
	cam.translation = cam.translation.linear_interpolate(want, min(1.0, dt * 8.0))
	cam.translation += Vector3(randf() - 0.5, randf() - 0.5, 0.0) * shake
	cam_look = lerp(cam_look, lat * 0.8 + lat_v * 0.2, min(1.0, dt * 5.0))
	cam.look_at(_pos(pd + 14.0, cam_look, lerp(cam_y, py, 0.5) + 0.4), Vector3.UP)
	cam_roll = lerp(cam_roll, -steer * 0.045 - clamp(lat_a * 0.0008, -0.03, 0.03), min(1.0, dt * 5.0))
	cam.rotate_object_local(Vector3(0, 0, 1), cam_roll)   # a camera inclina junto na curva
	cam.fov = lerp(cam.fov, clamp(62.0 + (speed - BASE_SPEED) * 0.9, 55.0, 80.0), min(1.0, dt * 3.0))


# esbarrao entre o jogador e um rival (corridas): quem vem mais rapido empurra o outro, os dois saem
# de lado e se separam (nao ficam grudados). r precisa de d, lat, s (velocidade), off e pv (desvio lateral).
func _esbarra(r: Dictionary, len_m: float, wid: float, snd: String, pitch: float) -> float:
	var dd: float = r.d - pd
	var dl: float = r.lat - lat
	if abs(dd) >= len_m or abs(dl) >= wid or py > 1.2:
		r["ts"] = 0.0      # soltaram
		return 0.0
	var first: bool = r.get("ts", 0.0) == 0.0
	if first:      # o lado de cada um e escolhido no comeco do contato e fica (nada de vai e volta)
		var sd0: float = -1.0 if dl > 0.0 else 1.0      # o jogador vai para o lado contrario do rival
		if abs(dl) < 0.05:
			sd0 = 1.0 if lat < 0.0 else -1.0
		r["ts"] = sd0
	var side: float = r.ts
	# separa de lado sem atravessar a beirada: quem esta encostado nela fica, o outro abre espaco
	var rlim: float = ROAD_HALF - 1.0
	var room_p: float = max(0.0, lat_half - side * lat)
	var room_r: float = max(0.0, rlim + side * r.lat)
	var need: float = wid - side * (lat - r.lat)
	if need > 0.0:
		need = min(need, 0.45)
		var mp: float = min(need * 0.55, room_p)
		var mr: float = min(need - mp, room_r)
		mp = min(need - mr, room_p)
		lat += side * mp
		r.off -= side * mr
		r.lat -= side * mr
	# o tranco: no comeco do contato (e de novo so se continuarem grudados por um tempo)
	if not first and t_all - r.get("tk", -9.0) < 0.6:
		return 0.0
	r["tk"] = t_all
	var dv: float = speed - r.s      # > 0: o jogador vem mais rapido
	var hit: float = min(abs(dv), 18.0)
	if abs(dd) > len_m * 0.4:      # um atras do outro: a velocidade passa para quem esta na frente
		if dd > 0.0 and dv > 0.0:
			r.s += dv * 0.7
			speed = max(BASE_SPEED * 0.35, speed - dv * 0.6)
		elif dd < 0.0 and dv < 0.0:
			speed += -dv * 0.6
			r.s = max(4.0, r.s + dv * 0.5)
	else:
		hit = max(hit, 5.0)      # lado a lado: e um esbarrao de lado
	push_v = side * (5.0 + hit * 0.5) if room_p > 0.3 else 0.0      # na beirada nao quica contra o muro
	r.pv = -side * (4.0 + hit * 0.45) if room_r > 0.3 else 0.0
	m_roll_v += side * (0.7 + hit * 0.05)
	squash = max(squash, 0.35 + hit * 0.03)
	shake = max(shake, 0.18 + hit * 0.02)
	if bump_t <= 0.0:
		bump_t = 0.3
		var n: Spatial = r.n
		bump_fx.translation = (player.translation + n.translation) * 0.5 + Vector3(0, 0.8, 0)
		bump_fx.restart()
		_play_snd(snd, pitch * rand_range(0.92, 1.08))
	return hit      # quem chama decide o susto da batida forte


# rivais esbarram entre si: o mesmo cuidado com a beirada; o de tras perde velocidade
var rv_pair := {}


func _rivals_touch(len_m: float, wid: float, pv_k: float, pitch: float) -> void:
	var rl: Array = get("rivals")      # so os jogos de corrida tem rivais
	var nr := rl.size()
	var lim: float = ROAD_HALF - 1.0
	for a in nr:
		var ra: Dictionary = rl[a]
		for b in range(a + 1, nr):
			var rb: Dictionary = rl[b]
			var key: int = a * 64 + b
			var dd: float = rb.d - ra.d
			var dl: float = rb.lat - ra.lat
			if abs(dd) >= len_m or abs(dl) >= wid or ra.jy > 0.6 or rb.jy > 0.6:
				if rv_pair.has(key):
					rv_pair.erase(key)
				continue
			var first: bool = not rv_pair.has(key)
			if first:      # rb vai para o lado "side", ra para o outro (fica assim ate soltarem)
				var sd0: float = sign(dl) if abs(dl) > 0.05 else (-1.0 if ra.lat > 0.0 else 1.0)
				rv_pair[key] = [sd0, -9.0]
			var pr: Array = rv_pair[key]
			var side: float = pr[0]
			var room_b: float = max(0.0, lim - side * rb.lat)
			var room_a: float = max(0.0, lim + side * ra.lat)
			var need: float = wid - side * dl
			if need > 0.0:
				need = min(need, 0.4)
				var mb: float = min(need * 0.5, room_b)
				var ma: float = min(need - mb, room_a)
				mb = min(need - ma, room_b)
				rb.off += side * mb
				rb.lat += side * mb
				ra.off -= side * ma
				ra.lat -= side * ma
			if not first and t_all - pr[1] < 0.7:
				continue
			pr[1] = t_all
			ra.pv = -side * pv_k if room_a > 0.3 else 0.0
			rb.pv = side * pv_k if room_b > 0.3 else 0.0
			var back: Dictionary = ra if dd > 0.0 else rb
			var front: Dictionary = rb if dd > 0.0 else ra
			var dv: float = back.s - front.s
			if abs(dd) > len_m * 0.4 and dv > 0.0:
				front.s += dv * 0.5
				back.s -= dv * 0.6
				if dv > 7.0 and front.spin <= 0.0 and randf() < 0.5:
					call("_rival_spin", front, 0.9, side)
			if ra.bk <= 0.0 and abs(ra.d - pd) < 40.0:
				ra.bk = 0.7
				rb.bk = 0.7
				bump_fx.translation = (ra.n.translation + rb.n.translation) * 0.5 + Vector3(0, 0.8, 0)
				bump_fx.restart()
				_play_snd("lataria", pitch * rand_range(0.95, 1.08))


# o empurrao guardado no rival nunca passa da beirada (senao ele fica preso no canto)
func _rv_lat(r: Dictionary, raw: float) -> float:
	var lim: float = ROAD_HALF - 1.0
	if raw > lim and r.off > 0.0:
		r.off -= min(raw - lim, r.off)
	elif raw < -lim and r.off < 0.0:
		r.off += min(-lim - raw, -r.off)
	return clamp(raw, -lim, lim)


func _burst_at(p: Vector3) -> void:
	burst.translation = p
	burst.restart()
	if burst2:
		burst2.translation = p
		burst2.restart()


func _collide() -> void:
	var oi := obj_lo
	var n_objs := objs.size()
	while oi < n_objs:
		var o: Dictionary = objs[oi]
		oi += 1
		var dd: float = o.d - pd
		if dd > 6.0:
			break
		if not o.on or dd < -6.0:
			continue
		var r: float = o.r
		if abs(dd) < r + 1.2 and abs(o.lat - lat) < r + 0.9 and abs(o.y - py) < r + 1.3:
			if o.t == "coin":
				o.on = false
				var n: MeshInstance = o.n
				var tw := n.create_tween()
				tw.tween_property(n, "scale", Vector3(1.6, 1.6, 1.6), 0.07)
				tw.tween_property(n, "scale", Vector3(0.05, 0.05, 0.05), 0.13)
				tw.tween_callback(self, "_hide_obj", [o])
				run_coins += 1
				_coin_fx(n.translation)
				_play_snd("coin", 1.0 + (run_coins % 8) * 0.05)
				_coin_streak_up()
			else:
				_hit(o)
