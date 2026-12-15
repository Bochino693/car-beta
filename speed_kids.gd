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
const COIN_KIND := 0       # o que se coleta neste jogo: 0 moeda, 1 cristal, 2 estrela, 3 perola
const COIN_NAME := "moedas"
const CARD_H := 124
const ACTION_HINT := "BOTÃO = TURBO"
const ARM_REST := -0.45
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
	{"name": "Flecha", "col": Color("e53935")}, {"name": "Bólido", "col": Color("1e88e5")}, {"name": "Foguete", "col": Color("fdd835")},
	{"name": "Tubarão", "col": Color("00a3b4")}, {"name": "Monstrão", "col": Color("8e24aa")}, {"name": "Calhambeque", "col": Color("ff7043")}]
const C_DARK := Color(0.1, 0.1, 0.13)
const C_METAL := Color(0.82, 0.83, 0.88)
const C_GLASS := Color(0.35, 0.7, 0.95)
const C_GOLD := Color(1.0, 0.8, 0.2)


func _build_vehicle(c: Color) -> void:
	match _bm:
		0:
			_car_flecha(c)
		2:
			_car_foguete(c)
		3:
			_car_tubarao(c)
		4:
			_car_monstrao(c)
		5:
			_car_calhambeque(c)
		_:
			_car_bolido(c)


func _wheel_defs() -> Array:
	var f := [1.02, 0.44, -1.4, 0.44, 0.4]     # x, y, z, raio, largura (dianteiras)
	var r := [1.02, 0.54, 1.35, 0.54, 0.5]     # traseiras
	match _bm:
		0:
			f = [0.95, 0.44, -1.45, 0.44, 0.36]
			r = [0.95, 0.48, 1.55, 0.48, 0.4]
		2:
			f = [0.92, 0.34, -1.0, 0.34, 0.28]
			r = [1.05, 0.42, 1.25, 0.42, 0.36]
		3:
			f = [0.95, 0.42, -1.35, 0.42, 0.36]
			r = [0.95, 0.46, 1.3, 0.46, 0.4]
		4:
			f = [1.3, 0.88, -1.5, 0.88, 0.72]
			r = [1.3, 0.88, 1.5, 0.88, 0.72]
		5:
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
			return [Vector3(0, 0.92, 0.28), 0.0]
		2:
			return [Vector3(0, 1.38, -0.2), 0.0]
		3:
			return [Vector3(0, 0.95, 0.0), 0.0]
		4:
			return [Vector3(0, 2.4, 0.03), 0.0]
		5:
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


# FLECHA: esportivo classico de corrida, branco com detalhes na cor do piloto
func _car_flecha(c: Color) -> void:
	var w := Color(0.97, 0.97, 0.98)
	var cd := c.darkened(0.2)
	# casco baixo e comprido
	_extrude([Vector2(-2.62, 0.45), Vector2(-2.55, 0.64), Vector2(-1.9, 0.82), Vector2(-0.6, 0.92), Vector2(0.3, 0.97), Vector2(1.6, 0.97),
			Vector2(2.3, 0.86), Vector2(2.38, 0.5), Vector2(2.1, 0.32), Vector2(-2.3, 0.32)], 1.5, 0.26, w)
	# faixa central em relevo, do bico ate a traseira
	_extrude([Vector2(-2.64, 0.5), Vector2(-2.58, 0.66), Vector2(-1.9, 0.845), Vector2(-0.6, 0.945), Vector2(-0.5, 0.945), Vector2(-0.5, 0.85), Vector2(-1.9, 0.75), Vector2(-2.5, 0.5)], 0.46, 0.05, c)
	_extrude([Vector2(1.0, 0.9), Vector2(1.0, 0.995), Vector2(1.6, 0.995), Vector2(2.32, 0.885), Vector2(2.4, 0.55), Vector2(2.3, 0.55), Vector2(1.6, 0.9)], 0.46, 0.05, c)
	for sx in [-1.0, 1.0]:
		# para-lamas arredondados
		_extrude([Vector2(-2.12, 0.36), Vector2(-2.18, 0.7), Vector2(-1.8, 1.0), Vector2(-1.3, 1.06), Vector2(-0.8, 0.86), Vector2(-0.72, 0.36)],
				0.6, 0.2, w, Vector3(sx * 0.95, 0, 0))
		_extrude([Vector2(0.78, 0.36), Vector2(0.72, 0.9), Vector2(1.2, 1.14), Vector2(1.8, 1.14), Vector2(2.34, 0.96), Vector2(2.42, 0.36)],
				0.64, 0.2, w, Vector3(sx * 0.95, 0, 0))
		_extrude([Vector2(-1.85, 0.99), Vector2(-1.3, 1.075), Vector2(-0.95, 0.94), Vector2(-1.3, 1.0)], 0.2, 0.04, c, Vector3(sx * 0.95, 0, 0))     # friso do para-lama
		_extrude([Vector2(1.1, 1.1), Vector2(1.8, 1.155), Vector2(2.3, 0.99), Vector2(1.8, 1.09)], 0.22, 0.04, c, Vector3(sx * 0.95, 0, 0))
		# farol com aro cromado
		_cyl(0.21, 0.21, 0.1, Vector3(sx * 0.95, 0.78, -2.05), C_METAL, Vector3(80, 0, 0), 14)
		_ball(0.17, Vector3(sx * 0.95, 0.78, -2.1), Color(1.0, 0.97, 0.7), 10, 6)
		# flecha lateral, numero e saida de ar
		_extrude([Vector2(-0.55, 0.5), Vector2(-0.55, 0.62), Vector2(0.75, 0.74), Vector2(0.75, 0.56)], 0.03, 0.0, c, Vector3(sx * 0.755, 0, 0))
		_cyl(0.3, 0.3, 0.04, Vector3(sx * 0.752, 0.66, 0.05), c, Vector3(0, 0, 90), 16)
		_cyl(0.21, 0.21, 0.06, Vector3(sx * 0.752, 0.66, 0.05), w, Vector3(0, 0, 90), 16)
		_cyl(0.07, 0.07, 0.08, Vector3(sx * 0.752, 0.66, 0.05), cd, Vector3(0, 0, 90), 8)
		_box(Vector3(0.04, 0.2, 0.42), Vector3(sx * 0.748, 0.62, -0.55), C_DARK)
		for k in 3:
			_box(Vector3(0.05, 0.03, 0.4), Vector3(sx * 0.752, 0.56 + k * 0.06, -0.55), C_METAL)
		# escapamento lateral cromado
		_cyl(0.075, 0.075, 1.9, Vector3(sx * 0.82, 0.4, 0.55), C_METAL, Vector3(90, 0, 0), 10)
		_cyl(0.1, 0.075, 0.22, Vector3(sx * 0.82, 0.4, 1.55), C_METAL, Vector3(90, 0, 0), 10)
		_cyl(0.07, 0.07, 0.03, Vector3(sx * 0.82, 0.4, 1.66), C_DARK, Vector3(90, 0, 0), 8)
		# lanterna, barbatanas e retrovisor
		_ball(0.1, Vector3(sx * 0.95, 0.88, 2.36), Color(1.0, 0.15, 0.15), 8, 5)
		_extrude([Vector2(1.45, 0.98), Vector2(2.2, 1.42), Vector2(2.42, 1.4), Vector2(2.36, 0.9)], 0.08, 0.02, c, Vector3(sx * 0.58, 0, 0))
		_cyl(0.02, 0.02, 0.2, Vector3(sx * 0.66, 1.02, -0.45), C_METAL, Vector3(0, 0, sx * -30), 5)
		_ell(Vector3(0.1, 0.07, 0.05), Vector3(sx * 0.72, 1.12, -0.45), c, 8, 5)
		for k in 4:      # respiros do capo em relevo
			_box(Vector3(0.22, 0.025, 0.06), Vector3(sx * 0.46, 0.885 + k * 0.012, -1.35 + k * 0.15), C_DARK, Vector3(5.5, 0, 0))
	# grade oval com moldura cromada e para-choque
	_ell(Vector3(0.42, 0.2, 0.06), Vector3(0, 0.56, -2.57), C_METAL, 14, 5)
	_ell(Vector3(0.35, 0.14, 0.06), Vector3(0, 0.56, -2.6), C_DARK, 14, 5)
	for k in 5:
		_box(Vector3(0.025, 0.24, 0.03), Vector3(-0.24 + k * 0.12, 0.56, -2.64), C_METAL)
	_cyl(0.05, 0.05, 1.7, Vector3(0, 0.4, -2.66), C_METAL, Vector3(0, 0, 90), 8)
	_cyl(0.05, 0.05, 1.5, Vector3(0, 0.42, 2.42), C_METAL, Vector3(0, 0, 90), 8)
	# cabine aberta: para-brisa baixo, banco, volante, piloto e carenagem atras da cabeca
	_box(Vector3(0.95, 0.05, 1.05), Vector3(0, 0.975, 0.2), C_DARK)
	_extrude([Vector2(-0.6, 0.93), Vector2(-0.34, 1.34), Vector2(-0.27, 1.32), Vector2(-0.44, 0.93)], 1.2, 0.22, C_GLASS)
	_box(Vector3(1.22, 0.035, 0.06), Vector3(0, 1.335, -0.3), C_METAL)
	_extrude([Vector2(0.45, 0.95), Vector2(0.52, 1.42), Vector2(0.78, 1.42), Vector2(0.86, 0.95)], 0.72, 0.12, Color(0.55, 0.12, 0.1))
	_cyl(0.2, 0.2, 0.05, Vector3(0, 1.2, -0.2), C_DARK, Vector3(65, 0, 0), 10)
	_extrude([Vector2(0.72, 0.95), Vector2(0.8, 1.46), Vector2(1.05, 1.5), Vector2(1.95, 0.97)], 0.56, 0.2, w)
	_extrude([Vector2(0.85, 1.4), Vector2(1.05, 1.515), Vector2(1.9, 1.0), Vector2(1.6, 1.08)], 0.16, 0.04, c)
	_cyl(0.16, 0.16, 0.05, Vector3(0.3, 0.985, 1.3), C_METAL, Vector3(), 12)                              # tampa do tanque


# FOGUETE: carro-foguete maluco, com bico, propulsores e aletas
func _car_foguete(c: Color) -> void:
	var c2 := c.lightened(0.35)
	var white := Color(0.97, 0.97, 0.97)
	var fire := Color(1.0, 0.55, 0.1)
	var along := Vector3(90, 0, 0)
	_cyl(0.62, 0.62, 2.6, Vector3(0, 0.98, 0.25), c, along, 16)
	_cyl(0.62, 0.12, 1.4, Vector3(0, 0.98, -1.75), white, along, 16)                                     # bico
	_ball(0.16, Vector3(0, 0.98, -2.46), Color(1.0, 0.2, 0.2), 10, 6)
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
	rank = 8
	last_rank = 8
	boosts = 3
	boost_t = 0.0
	drift_t = 0.0
	drift_pay = 0.0
	drifts = 0
	vy = 0.0
	roll_p = -1.0
	rivals.clear()
	for k in 7:
		var v: float = BASE_SPEED * rand_range(0.7, 0.8)
		var n := MeshInstance.new()
		n.mesh = _vehicle_mesh(RIVAL_COLORS[k], true, (k + 1) % MODELS.size())
		n.material_override = gmat
		world.add_child(n)
		rivals.append({"n": n, "d": (k + 1) * 6.3 * (BASE_SPEED - v) + 20.0, "v": v, "ph": randf() * TAU, "lat": 0.0})
	_rivals(0.0)


func _gen_level() -> void:
	var d := 70.0
	while d < level_len - 60.0:
		var li := randi() % 3
		var lane: float = LANES[li]
		var other: float = LANES[(li + 1 + randi() % 2) % 3]
		match randi() % 6:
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


func m_puddle() -> void:
	_cyl(1.7, 1.7, 0.05, Vector3(0, 0.03, 0), Color(0.3, 0.65, 1.0), Vector3(), 10)
	_cyl(0.9, 0.9, 0.06, Vector3(0.5, 0.04, 0.3), Color(0.6, 0.85, 1.0), Vector3(), 8)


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
				_play_snd("bump")
				_say("Ops!")
		"turbo":
			o.on = false
			turbo_t = 2.2
			squash = 0.6
			_play_snd("turbo")
			_say("TURBO!")
		"jump":
			if py <= 0.05:
				vy = JUMP
				air_T = 2.0 * JUMP / GRAVITY
				roll_p = 0.0
				_play_snd("turbo", 1.3)
				_say("Uhuu!")
		"puddle":
			if py > 0.6:
				return
			o.on = false
			spin = TAU
			speed *= 0.75
			_play_snd("bump", 1.6)
			_say("Splash!")


func _rivals(dt: float) -> void:
	rank = 1
	for r in rivals:
		r.d += r.v * dt
		r.lat = sin(t_all * 0.6 + r.ph) * 4.2
		var n: MeshInstance = r.n
		n.translation = _pos(r.d, r.lat)
		n.rotation.y = _yaw(r.d)
		n.visible = abs(r.d - pd) < 140.0
		if r.d > pd:
			rank += 1
		if state == PLAY and safe_t <= 0.0 and py < 1.2 and abs(r.d - pd) < 3.6 and abs(r.lat - lat) < 1.9:
			speed *= 0.55
			squash = 1.0
			safe_t = 1.0
			_hurt(1.0)
			shake = 0.5
			lat += 1.2 if lat > r.lat else -1.2
			_play_snd("bump")
			_say("Bateu!")


func _menu_tick(_dt: float) -> void:
	pass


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
	lat = clamp(lat + steer * 12.0 * dt, -ROAD_HALF + 1.1, ROAD_HALF - 1.1)
	spin = move_toward(spin, 0.0, dt * 9.0)
	# pulo com pirueta
	var roll_z := 0.0
	if py > 0.0 or vy > 0.0:
		vy -= GRAVITY * dt
		py += vy * dt
		if roll_p >= 0.0:
			roll_p = min(1.0, roll_p + dt / air_T)
			roll_z = TAU * roll_p
		if py <= 0.0:
			py = 0.0
			vy = 0.0
			squash = 1.0
			shake = 0.2
			if roll_p >= 0.0:
				roll_p = -1.0
				run_coins += 3
				drifts += 1
				_burst_at(player.translation + Vector3(0, 1.0, 0))
				_play_snd("good", 1.2)
				_say("Pirueta! +3")
	# drift: volante bem virado em velocidade = derrapagem com fumaca, moedas e turbinho no final
	var sliding: bool = abs(steer) > 0.7 and speed > BASE_SPEED * 0.8 and py <= 0.0
	if sliding:
		if drift_t <= 0.0:
			_play_snd("stunt")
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
		drift_t = 0.0
		drift_pay = 0.0
	for p in smoke:
		p.emitting = sliding
	var slide: float = clamp(drift_t * 2.0, 0.0, 1.0)
	model.rotation = Vector3(0.07 if turbo_t > 0.0 else 0.0, spin - steer * (0.32 + 0.3 * slide), steer * (0.07 + 0.05 * slide) + roll_z)
	if py > 0.0:
		model.translation.y = sin(PI * clamp(roll_p, 0.0, 1.0)) * 0.6
	trail.color = Color(0.3, 0.8, 1.0) if turbo_t > 0.0 else TRAIL_COLOR
	_rivals(dt)
	if rank < last_rank:
		_play_snd("good")
		_say("%dº lugar!" % rank)
	last_rank = rank


func _win_tick(dt: float) -> void:
	var keep := rank
	_rivals(dt)
	rank = keep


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

enum { MENU, PLAY, WIN, SPLASH }

const MARCA := "LAZER & SPORT"   # nome que aparece na abertura e no menu
# Para usar o seu logotipo de verdade, coloque um arquivo logo.png na pasta do projeto.

# ---- maquina de ficha ----
const MODO_FICHA := true           # true = so joga com credito (maquina); false = jogo livre (uso em casa)
const TEMPO_ESCOLHA := 10.0        # segundos para escolher; depois o jogo confirma sozinho
const TECLAS_FICHA := [KEY_5, KEY_C, KEY_KP_5, KEY_F1]   # teclas que o moedeiro/noteiro aciona
const JOY_FICHA := [JOY_SELECT]    # botao de joystick que tambem conta credito
const CENARIO_CAPRICHADO := true   # true = cenario com formas arredondadas; false = mais leve
const TECLAS_BOTAO := [KEY_X, KEY_Z, KEY_CONTROL, KEY_SHIFT]   # alem de Enter/Espaco/OK do controle
const JOY_BOTAO := [0, 1, 2, 3, 5, 7]   # botoes do joystick/volante que valem como "o botao"
const TELA := Vector2(1280, 720)
const NITIDEZ_TOTAL := true        # true = desenha na resolucao real da TV (sem pixelado); false = 720p esticado (mais leve)
const SUAVIZAR_FXAA := false       # anti-serrilhado FXAA (bordas lisas); custa um pouco de desempenho: teste na TV box
const SUAVIZAR := false            # anti-serrilhado MSAA 4x: teste na TV box; se a imagem falhar, deixe false
const MOSTRAR_DICA_BOTAO := false   # true = escreve "BOTAO = ..." na tela durante o jogo
const TEMPO_FASE := 50.0          # segundos de cada fase (relogio da tela); a pista e montada para durar esse tempo
const MUSICA := true
const VOLUME_MUSICA := -7.0        # volume da trilha em dB (0 = maximo)
const CEU_SIMPLES := false         # true = ceu de cor unica (ainda mais leve)
const VER_LONGE := 250.0           # alcance da camera / fim da neblina
const BLOCO := 100.0
const DEG := PI / 180.0

const COLORS := [Color("e53935"), Color("1e88e5"), Color("fdd835"), Color("43a047"), Color("8e24aa"), Color("ff7043")]
const COLOR_PRICES := [0, 40, 80, 140, 220, 320]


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
		if tex:      # logotipo oficial sobre um cartao branco, sem deformar
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color.white
			sb.set_corner_radius_all(int(rect_size.y * 0.14))
			sb.shadow_size = 6
			sb.shadow_color = Color(0, 0, 0, 0.3)
			sb.anti_aliasing_size = 2
			draw_style_box(sb, Rect2(Vector2(), rect_size))
			var pad := rect_size.y * 0.07
			var box := rect_size - Vector2(pad, pad) * 2.0
			var ts := tex.get_size()
			var k: float = min(box.x / ts.x, box.y / ts.y)
			draw_texture_rect(tex, Rect2((rect_size - ts * k) * 0.5, ts * k), false)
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
			3:      # concha com perola
				_disc(c, r, Color(0.82, 0.36, 0.46))
				_disc(c, r * 0.84, Color(1.0, 0.6, 0.66))
				_disc(c + Vector2(0, r * 0.18), r * 0.5, Color(1.0, 0.98, 0.94))
				_disc(c + Vector2(-r * 0.14, r * 0.04), r * 0.14, Color.white)
			_:
				_disc(c, r, Color(0.85, 0.55, 0.05))
				_disc(c, r * 0.84, Color(1.0, 0.8, 0.1))
				_star(c, r * 0.6, Color(1.0, 0.95, 0.55))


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
var credits := 0
var sel_step := 0    # 0 = esperando credito, 1 = escolhendo o veiculo, 2 = escolhendo o cenario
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
var _hq_min := 0.08   # caixas menores que isto ficam simples (retas)
var _lod := 0        # distancia da peca ate a pista: 0 = perto (caprichada), 1 = meio, 2 = fundo (bem leve); -1 = objetos do jogo
var _hq := 0         # capricho da malha: 0 = cenario (leve), 1 = rivais e objetos, 2 = veiculo do jogador
var shadow_col := Color(0, 0, 0)
var _sway := 0.0     # quanto a peca balanca com o vento (shader)
var _wat := 0.0      # 1 = agua (brilho animado no shader)
var smat: ShaderMaterial    # cenario: vento + agua + textura de detalhe
var gmat: ShaderMaterial    # veiculos e moedas: brilho de pintura (reflexo + contorno de luz)
var blob_mat: SpatialMaterial
var glow_mat: SpatialMaterial
var star_mat: SpatialMaterial
var tex_title: Texture
var tex_cover: Texture
var tex_thumbs := []
var title_node: Control
var sparkle: CPUParticles
var trail: CPUParticles
var wheels := []     # rodas do jogador (giram de verdade)
var squash := 0.0    # efeito "amassa e estica" em batidas e pousos
var hill_col := Color(0, 0, 0)
var count_t := 0.0
var count_n := 0
var quality := 2      # 2 = longe, 1 = medio, 0 = perto (ajusta sozinho pelo FPS)
var fps_t := 0.0
var fps_n := 0

var world: Spatial
var player: Spatial
var model: MeshInstance
var blob: MeshInstance
var cam: Camera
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
var bank_lbl: Label
var res_title: Label
var res_coins: Label
var res_stars: Stars
var next_btn: Button
var bar: ProgressBar
var msg_tw: SceneTreeTween
var theme_btns := []
var theme_icons := []
var theme_names := []
var splash: Control
var splash_tw: SceneTreeTween
var logo_tex: Texture
var hud_p1: Panel
var hud_ci: Control
var exit_btn: Button
var sub_lbl: Label
var menu_logo: Control
var pick_row: Control
var hint_box: Control
var nav_t := 0.0
var nav_dir := 0
var hud_p2: Panel
var hud_p3: Panel
var hud_clk: ClockIcon
var time_lbl: Label
var time_w := 80.0
var level_len := 1300.0   # comprimento da fase, calculado a partir de TEMPO_FASE
var time_left := 0.0      # relogio da fase
var end_gap := 0.0        # quanto faltava para a chegada quando a fase acabou
var pace := 1.0           # ajuste fino do ritmo para a chegada casar com o relogio
var hurt_t := 0.0         # "susto" da batida: veiculo meio transparente
var ghost_on := false
var ghost_mat: ShaderMaterial
var theme_stars := []
var color_btns := []


func _ready() -> void:
	randomize()
	get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_2D if NITIDEZ_TOTAL else SceneTree.STRETCH_MODE_VIEWPORT, SceneTree.STRETCH_ASPECT_EXPAND, TELA)
	if SUAVIZAR:
		get_viewport().msaa = Viewport.MSAA_4X
	if SUAVIZAR_FXAA:
		get_viewport().fxaa = true
	get_tree().set_quit_on_go_back(false)
	_load()
	_find_font()
	_make_sounds()
	if MUSICA:
		_make_music()
	_make_env()
	_make_ui()
	_set_quality(quality)
	_go_menu()
	_show_splash()


func _notification(what: int) -> void:
	if what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()


func _back() -> void:
	if state == MENU or state == SPLASH:
		get_tree().quit()
	else:
		_go_menu()


# ---------------------------------------------------------------- save
func _load() -> void:
	owned_m = []
	for i in MODELS.size():
		owned_m.append(i == 0)
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) != OK:
		return
	bank = int(cf.get_value("s", "bank", 0))
	quality = int(cf.get_value("s", "quality", 2))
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
	cf.set_value("s", "color", color_i)
	cf.set_value("s", "stars", stars_by_theme)
	cf.set_value("s", "owned", owned)
	cf.set_value("s", "model", model_i)
	cf.set_value("s", "credits", credits)
	cf.set_value("s", "owned_m", owned_m)
	cf.save(SAVE_PATH)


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
	}
	for k in defs:
		var p := AudioStreamPlayer.new()
		var d: Array = defs[k]
		var st := _wav("res://som_%s.wav" % d[3])
		p.stream = st if st else _tone(d[0], d[1], d[2])
		p.volume_db = -3.0
		add_child(p)
		_snd[k] = p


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
void vertex() {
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
	for k in [1, 2]:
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
void vertex() {
	VERTEX = (INV_CAMERA_MATRIX * vec4(VERTEX, 0.0)).xyz * 60.0;
	vec4 p = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	POSITION = vec4(p.xy, p.w * 0.9998, p.w);
	UV.x += TIME * 0.0016;
}
void fragment() {
	vec4 t = texture(tex, UV);
	ALBEDO = t.rgb * tint.rgb;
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
	wat = step(0.5, UV.y);
	VERTEX.x += sin(TIME * 1.9 + VERTEX.z * 0.31 + VERTEX.y * 0.4) * w;
	VERTEX.z += cos(TIME * 1.4 + VERTEX.x * 0.23) * w * 0.5;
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
void vertex() {
	vec3 n = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 v = normalize((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	vec3 r = reflect(v, n);
	float m = 2.0 * sqrt(r.x * r.x + r.y * r.y + (r.z + 1.0) * (r.z + 1.0)) + 0.0001;
	muv = vec2(r.x / m + 0.5, 0.5 - r.y / m);
	shine = 0.3 + 0.7 * smoothstep(0.12, 0.5, max(COLOR.r, max(COLOR.g, COLOR.b)));
}
void fragment() {
	ALBEDO = COLOR.rgb;
	EMISSION = texture(reflexo, muv).rgb * shine;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
"""
	gmat = ShaderMaterial.new()
	gmat.shader = gs
	# a mesma pintura, meio transparente e clareada: usada so no "susto" da batida
	var hs := Shader.new()
	hs.code = gs.code.replace("specular_disabled;", "specular_disabled, blend_mix, depth_draw_always;") \
			.replace("varying vec2 muv;", "uniform float alpha = 0.5;\nvarying vec2 muv;") \
			.replace("ALBEDO = COLOR.rgb;", "ALBEDO = mix(COLOR.rgb, vec3(1.0), 0.3);\n\tALPHA = alpha;")
	ghost_mat = ShaderMaterial.new()
	ghost_mat.shader = hs
	gmat.set_shader_param("reflexo", _file_tex("res://tex_reflexo.png", Texture.FLAG_FILTER, "matcap", 48))
	ghost_mat.set_shader_param("reflexo", gmat.get_shader_param("reflexo"))
	var sprite_flags := Texture.FLAG_MIPMAPS | Texture.FLAG_FILTER
	glow_mat = _sprite_mat(_make_tex(32, "glow", sprite_flags))
	star_mat = _sprite_mat(_make_tex(64, "star", sprite_flags))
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
				elif kind == "glow":  # bolinha de luz
					var g: float = clamp(1.0 - d, 0.0, 1.0)
					c = Color(1, 1, 1, g * g)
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
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_xf = Transform()
	_hq = 0
	_lod = 0
	_hq_min = 0.08


# fecha a malha juntando vertices repetidos (menos trabalho para a GPU)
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
	var uv := Vector2(_sway, _wat)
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
	c = Vector3(c.x + r * 0.35, 0.05, c.z + r * 0.25)
	for i in 8:
		var a0: float = i * TAU / 8.0
		var a1: float = (i + 1) * TAU / 8.0
		_tri(c, c + Vector3(cos(a0), 0, sin(a0) * 0.8) * r, c + Vector3(cos(a1), 0, sin(a1) * 0.8) * r, Vector3.UP, shadow_col)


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
	var seg := 40
	var tube := 10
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
	return (sin(d * 0.011) * 22.0 + sin(d * 0.027 + 1.3) * 7.0) * CURVE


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
	world.add_child(n)
	var o := {"n": n, "t": t, "d": d, "lat": l, "y": y, "r": r, "on": true, "show": true}
	objs.append(o)
	return o


func _coin(d: float, l: float, y := 1.0) -> void:
	_obj("coin", d, l, y, 0.9, gmat)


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


# o "dinheirinho" de cada jogo (COIN_KIND): moeda de corrida, cristal de energia, estrela ou perola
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
			_star3d(0.68, 0.32, 0.26, Color(1.0, 0.78, 0.1))
			_star3d(0.42, 0.2, 0.36, Color(1.0, 0.93, 0.45))
			for sx in [-1.0, 1.0]:      # olhinhos dos dois lados
				for sz in [-1.0, 1.0]:
					_ball(0.05, Vector3(sx * 0.1, 0.04, sz * 0.19), Color(0.25, 0.14, 0.05), 5, 3)
		3:      # concha aberta com perola
			var pk := Color(1.0, 0.56, 0.62)
			_ell(Vector3(0.62, 0.6, 0.12), Vector3(0, 0.06, 0.14), pk, 10, 5)
			for k in 5:
				var a2: float = (k - 2) * 0.42
				_box(Vector3(0.07, 0.62, 0.07), Vector3(sin(a2) * 0.3, 0.1 + cos(a2) * 0.2, 0.04), pk.lightened(0.3), Vector3(0, 0, -a2 / DEG))
			_ell(Vector3(0.6, 0.14, 0.36), Vector3(0, -0.48, -0.06), pk.darkened(0.12), 10, 4)
			_ball(0.27, Vector3(0, -0.2, -0.12), Color(1.0, 0.98, 0.94), 10, 6)
			_ball(0.07, Vector3(-0.08, -0.1, -0.33), Color.white, 5, 3)
		_:      # moeda de corrida com estrela em relevo
			_cyl(0.62, 0.62, 0.1, Vector3(), Color(0.95, 0.68, 0.05), Vector3(90, 0, 0), 16)
			_cyl(0.52, 0.52, 0.16, Vector3(), Color(1.0, 0.82, 0.12), Vector3(90, 0, 0), 16)
			_star3d(0.36, 0.16, 0.24, Color(1.0, 0.95, 0.55))


func _build_world(i: int) -> void:
	if world:
		world.queue_free()
	world = Spatial.new()
	add_child(world)
	objs.clear()
	items.clear()
	var th: Dictionary = THEMES[i]
	var hor: Color = th.hor
	var ground: Color = th.ground
	shadow_col = ground.darkened(0.3)
	hill_col = th.get("hill", ground.darkened(0.12))
	# clima do tema: dia, por do sol ou noite (luz mais fraca e neon aceso)
	var night: float = th.get("night", 0.0)
	env.ambient_light_color = Color(0.55, 0.57, 0.64).linear_interpolate(Color(0.3, 0.3, 0.55), night)
	sun_light.light_energy = lerp(0.62, 0.3, night)
	sun_light.light_color = th.get("light", Color(1.0, 0.97, 0.9))
	sun_mat.set_shader_param("tex", sun_texs[int(th.get("sun", 0))])
	pano_mat.set_shader_param("tex", pano_texs[int(th.get("pano", 0))])
	pano_mat.set_shader_param("tint", th.get("ptint", Color.white))
	if CEU_SIMPLES:
		env.background_color = hor
	else:
		sky.sky_top_color = th.sky
		sky.sky_horizon_color = hor
		sky.ground_horizon_color = hor
		sky.ground_bottom_color = ground
	env.fog_color = th.get("fog", hor)

	# enfeites pequenos dos dois lados
	var small: Array = th.small
	var big: Array = th.big
	var d := -40.0
	while d < level_len + 180.0:
		for side in [-1.0, 1.0]:
			var reach := 12.0 if (th.water and side < 0.0) else 24.0
			_item(small[randi() % small.size()], d + randf() * 8.0, side * (EDGE + SCENERY_OFF + randf() * reach), randf() * TAU)
		d += 14.0
	# monumentos grandes, colinas e nuvens ao fundo
	d = 70.0
	var side2 := 1.0
	while d < level_len + 200.0:
		if th.water and side2 < 0.0:
			_item("boat", d, -(EDGE + 45.0 + randf() * 40.0), randf() * TAU)
		else:
			_item(big[randi() % big.size()], d, side2 * (EDGE + 45.0 + randf() * 20.0), _yaw(d) + (-PI * 0.5 if side2 < 0.0 else PI * 0.5) + rand_range(-0.35, 0.35))
		side2 = -side2
		d += 150.0
	d = 0.0
	while d < level_len + 250.0:
		_item("hill", d + randf() * 30.0, 105.0 + randf() * 50.0, randf() * TAU)
		if not th.water:
			_item("hill", d + randf() * 30.0, -105.0 - randf() * 50.0, randf() * TAU)
		if not th.has("nopuff"):
			_item("puff", d, rand_range(-110.0, 110.0), randf() * TAU)
		d += 65.0
	# macicos de fundo (mata, predios, dunas...): baratos, enchem o cenario
	if th.has("mass"):
		d = -30.0
		while d < level_len + 220.0:
			for side in [-1.0, 1.0]:
				if not (th.water and side < 0.0):
					_item(th.mass, d + randf() * 9.0, side * (EDGE + SCENERY_OFF + th.get("massoff", 36.0) + randf() * 46.0), randf() * TAU)
			d += th.get("massstep", 12.0)
	# vida no cenario: pecas do tema viradas para a pista
	var mid: Array = th.mid
	var nm := 0
	d = 16.0
	while d < level_len + 150.0:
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
	d = 26.0 if not th.has("nocrowd") else level_len + 99.0
	while d < level_len + 40.0:
		var sd3 := -1.0 if randf() < 0.5 else 1.0
		_item("crowd", d, sd3 * (ROAD_EDGE + 3.6), _yaw(d) + (-PI * 0.5 if sd3 < 0.0 else PI * 0.5))
		d += 40.0 + randf() * 25.0
	if th.has("bank"):      # pecas na margem do rio (pier, barquinhos, vitorias-regias...)
		var bk: Array = th.bank
		var nb := 0
		d = 34.0
		while d < level_len + 60.0:
			var sb := -1.0 if nb % 2 == 0 else 1.0
			_item(bk[nb % bk.size()], d + randf() * 8.0, sb * (ROAD_EDGE + 0.5), _yaw(d) + (-PI * 0.5 if sb < 0.0 else PI * 0.5))
			nb += 1
			d += 21.0
	if not ROAD and th.get("ships", true):      # barcos navegando no rio
		d = 130.0
		while d < level_len - 120.0:
			_item("ship", d, rand_range(-1.5, 1.5), _yaw(d))
			d += 150.0 + randf() * 60.0
	if th.has("peak"):
		_item(th.peak, level_len * 0.35, 170.0, 0.0)
		_item(th.peak, level_len * 0.8, -180.0, 0.0)
	# bandeirolas e baloes na beira da pista (balancam com o vento)
	d = 12.0
	var n_dec := 0
	while d < level_len + 60.0:
		var sd := -1.0 if n_dec % 2 == 0 else 1.0
		_item("balloons" if n_dec % 4 == 3 else "flag", d, sd * (ROAD_EDGE + 1.7), _yaw(d))
		n_dec += 1
		d += 22.0
	# portais por cima da pista
	if th.gate != "":
		d = 180.0
		while d < level_len - 60.0:
			_item(th.gate, d, 0.0, _yaw(d))
			d += 260.0
	if ROAD:
		_item("finish", level_len, 0.0, _yaw(level_len))
	_gen_level()

	# funde tudo em blocos de 100 m (cada bloco = 1 draw call)
	var g1 := [ground, ground.darkened(0.045)]
	var g2 := [ground.darkened(0.045), ground]
	var w1: Array = th.get("wcol", [Color(0.1, 0.55, 0.85), Color(0.13, 0.6, 0.9)])
	var ocean: bool = th.get("ocean", false)
	var c0 := -100.0
	while c0 < level_len + 300.0:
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
		for it in items:
			if it.d >= c0 and it.d < c1:
				_xf = Transform(Basis(Vector3(0, it.yaw, 0)), _pos(it.d, it.lat))
				_sway = 0.0
				_lod = _item_lod(it)
				call("p_" + it.name)
		_sway = 0.0
		_commit(world, smat)
		c0 = c1


# muralha de mata fechada nas duas margens: duas fileiras de copas facetadas.
# Custa quase nada (menos de 2 mil vertices por bloco) e fecha o cenario como uma floresta.
func _hedge_h(d: float, side: float, rank: int) -> float:
	var v: float = sin(d * 12.9898 + side * 78.233 + rank * 37.7) * 43758.5453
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


func p_puff() -> void:
	var y := 34.0 + randf() * 14.0
	_ball(5.0, Vector3(0, y, 0), Color.white)
	_ball(3.6, Vector3(4.5, y - 0.8, 1.0), Color.white)
	_ball(3.2, Vector3(-4.2, y - 1.0, -0.6), Color(0.95, 0.97, 1.0))


# ---------------------------------------------------- objetos de cenario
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
		_cyl(0.9, 0.9, 0.02, Vector3(x, 0.03, z), shadow_col, Vector3(), 8)
		_ell(Vector3(0.5, 0.45, 0.72), Vector3(x, 0.85, z), Color(0.97, 0.96, 0.92), 8, 6)
		_ball(0.24, Vector3(x, 1.05, z - 0.75), Color(0.2, 0.18, 0.18), 8, 5)
		for sx in [-1.0, 1.0]:
			_ell(Vector3(0.1, 0.05, 0.06), Vector3(x + sx * 0.26, 1.12, z - 0.72), Color(0.2, 0.18, 0.18), 6, 4)
			for sz in [-0.4, 0.4]:
				_cyl(0.06, 0.06, 0.5, Vector3(x + sx * 0.26, 0.25, z + sz), Color(0.2, 0.18, 0.18), Vector3(), 5)


func p_knight() -> void:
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
	b.connect("pressed", self, method, binds)
	p.add_child(b)
	var gloss := _panel(b, Color(1, 1, 1, 0.16), int(max(2, UI_RADIUS - 4)))   # brilho no topo do botao
	gloss.anchor_right = 1.0
	gloss.anchor_bottom = 0.45
	gloss.margin_left = 6
	gloss.margin_top = 5
	gloss.margin_right = -6
	return b


func _panel(p: Node, col: Color, radius: int) -> Panel:
	var pn := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	pn.add_stylebox_override("panel", sb)
	pn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(pn)
	return pn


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
	logo_tex = _opt_tex("res://logo.png")
	tex_title = _opt_tex("res://titulo.png")
	tex_cover = _opt_tex("res://capa.png")
	for i in THEMES.size():
		tex_thumbs.append(_opt_tex("res://cena_%d.png" % i))

	# ---------- HUD do jogo ----------
	hud = _full(ui, Control.new())
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_p1 = _panel(hud, Color(navy.r, navy.g, navy.b, 0.5), 34)
	hud_p2 = _panel(hud, Color(navy.r, navy.g, navy.b, 0.5), 34)
	exit_btn = _button(hud, "X", 30, Color(0.9, 0.3, 0.3), "_go_menu")
	exit_btn.focus_mode = Control.FOCUS_NONE
	exit_btn.rect_position = Vector2(16, 16)
	exit_btn.rect_size = Vector2(64, 64)
	exit_btn.visible = not MODO_FICHA
	var ci := CoinIcon.new()
	ci.rect_position = Vector2(104, 24)
	ci.rect_size = Vector2(48, 48)
	hud.add_child(ci)
	ci.kind = COIN_KIND
	hud_ci = ci
	coin_lbl = _label(hud, "0", 44, [gold, Color(0.45, 1.0, 1.0), gold, Color(1.0, 0.92, 0.94)][COIN_KIND])
	coin_lbl.rect_position = Vector2(162, 20)
	info_lbl = _label(hud, "", [40, 32, 36, 30][UI_LAYOUT])
	hud_p3 = _panel(hud, Color(navy.r, navy.g, navy.b, 0.5), 34)
	hud_clk = ClockIcon.new()
	hud_clk.rect_size = Vector2(48, 48)
	hud_clk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hud_clk)
	time_lbl = _label(hud, "0:00", [42, 36, 40, 36][UI_LAYOUT])
	time_w = time_lbl.get_minimum_size().x
	msg_lbl = _label(hud, "", 96, Color(1.0, 0.95, 0.3))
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

	# ---------- menu: cada jogo tem a sua tela (UI_LAYOUT) ----------
	# 0 = faixa de corrida embaixo | 1 = painel lateral neon | 2 = bolhas nas nuvens | 3 = cartoes-postais na onda
	menu = _full(ui, Control.new())
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var L: int = UI_LAYOUT
	var theme_box: Control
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
		bv.margin_top = -138
		bv.margin_bottom = -16
		hint_lbl = _label(bv, "", 34, Color(1.0, 0.95, 0.4))
		pick_row = _row(bv)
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
			theme_box = _row(vb)
		else:
			# cartoes soltos (posicionados em _layout): bolhas em arco ou postais inclinados
			var hb2 := _row(menu)
			hb2.add_constant_override("separation", 12)
			hint_box = hb2
			hint_lbl = _label(hb2, "", 32, Color(1.0, 0.95, 0.4))
			pick_row = hb2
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
	# botoes de cor / de carro
	var np: int = MODELS.size() if MODELS.size() > 1 else COLORS.size()
	for i in np:
		var pb: Button
		if MODELS.size() > 1:
			pb = _button(pick_row, MODELS[i].name, 22, MODELS[i].col.darkened(0.12), "_pick_press", [i])
			pb.rect_min_size = Vector2(178, 52)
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
	for b in pick_btns + theme_btns:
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
	if L == 1:
		rc.anchor_left = 0.3
	elif L == 2:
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
	menu_btn = _button(rb, "Continuar" if MODO_FICHA else "Menu", 36, Color(0.35, 0.55, 0.95), "_go_menu")
	menu_btn.rect_min_size = Vector2(260, 96)
	var again_btn := _button(rb, "De novo", 36, Color(1.0, 0.6, 0.15), "_again")
	again_btn.rect_min_size = Vector2(220, 96)
	next_btn = _button(rb, "Próxima", 36, Color(0.3, 0.8, 0.35), "_next")
	next_btn.rect_min_size = Vector2(220, 96)
	again_btn.visible = not MODO_FICHA
	next_btn.visible = not MODO_FICHA

	# ---------- abertura com a marca ----------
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
	splash.visible = false


# titulo do jogo: a imagem titulo.png ou, se ela nao existir, o nome escrito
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


# escolhe no menu virando o volante (ou setas / D-pad): vale para fila, lista e arco
func _menu_nav(dt: float) -> void:
	nav_t -= dt
	var k := _read_steer() if not touching else 0.0
	k += Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	var dir := 0
	if abs(k) > 0.5:
		dir = 1 if k > 0.0 else -1
	if dir == 0:
		nav_dir = 0
		return
	if dir == nav_dir and nav_t > 0.0:
		return
	nav_t = 0.5 if dir != nav_dir else 0.28
	nav_dir = dir
	if sel_step == 0:
		return
	var list: Array = pick_btns if sel_step == 1 else theme_btns
	var cur: int = list.find(menu.get_focus_owner())
	if cur >= 0:
		list[int(clamp(cur + dir, 0, list.size() - 1))].grab_focus()


func _show_splash() -> void:
	state = SPLASH
	menu.visible = false
	splash.visible = true
	splash.modulate.a = 1.0
	splash_tw = create_tween()
	splash_tw.tween_interval(2.6)
	splash_tw.tween_property(splash, "modulate:a", 0.0, 0.5)
	splash_tw.tween_callback(self, "_end_splash")


func _end_splash() -> void:
	if state != SPLASH:
		return
	if splash_tw and splash_tw.is_valid():
		splash_tw.kill()
	splash.visible = false
	state = MENU
	menu.visible = true
	_goto_step(1 if (not MODO_FICHA or credits > 0) else 0)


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
	var cw: float = coin_lbl.rect_size.x + 96.0
	var iw: float = info_lbl.rect_size.x + 48.0
	var p1 := Vector2(92, 14)
	var p2 := Vector2(vs.x - iw - 16.0, 14)
	var tw: float = time_w + 84.0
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
			bar.rect_position = Vector2(0, 0)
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
		3:      # rio: plaquinhas empilhadas na esquerda e o percurso em pe na direita
			p1 = Vector2(16, 14)
			p2 = Vector2(16, 90)
			p3 = Vector2(16, 166)
			bar.rect_rotation = -90.0
			bar.rect_position = Vector2(vs.x - 44.0, vs.y * 0.76)
			bar.rect_size = Vector2(vs.y * 0.52, 24.0)
	hud_p1.rect_position = p1
	hud_p1.rect_size = Vector2(cw, 68)
	hud_ci.rect_position = p1 + Vector2(12, 10)
	coin_lbl.rect_position = p1 + Vector2(70, 34.0 - coin_lbl.rect_size.y * 0.5)
	hud_p3.rect_position = p3
	hud_p3.rect_size = Vector2(tw, 68)
	hud_clk.rect_position = p3 + Vector2(14, 10)
	time_lbl.rect_size = time_lbl.get_minimum_size()
	time_lbl.rect_position = p3 + Vector2(70, 34.0 - time_lbl.rect_size.y * 0.5)
	hud_p2.rect_position = p2
	hud_p2.rect_size = Vector2(iw, 68)
	info_lbl.rect_position = p2 + Vector2(24, 34.0 - info_lbl.rect_size.y * 0.5)
	if exit_btn.visible and L != 0:
		exit_btn.rect_position = Vector2(vs.x - 80.0, vs.y * 0.5 - 32.0) if L != 3 else Vector2(16, 242)
	hint2_lbl.rect_position = Vector2((vs.x - hint2_lbl.rect_size.x) * 0.5, hint_y)
	msg_lbl.rect_position = Vector2((vs.x - msg_lbl.rect_size.x) * 0.5, msg_y)
	if not menu.visible:
		return
	# menu
	if L == 1:
		sub_lbl.rect_size = Vector2(vs.x - 440.0, 30)
		sub_lbl.rect_position = Vector2(424, 58)
	elif L >= 2:
		var hs: Vector2 = hint_box.get_combined_minimum_size()
		hint_box.rect_size = hs
		hint_box.rect_position = Vector2((vs.x - hs.x) * 0.5, vs.y - (300.0 if L == 2 else 326.0))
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


func _say(txt: String) -> void:
	if state == PLAY and count_t <= 0.0 and not (txt in ["Ops!", "Bateu!", "Splash!", "Chuva!"]):
		_cheer()
	msg_lbl.text = txt
	msg_lbl.modulate.a = 1.0
	if msg_tw and msg_tw.is_valid():
		msg_tw.kill()
	msg_tw = create_tween()
	msg_tw.tween_interval(0.8)
	msg_tw.tween_property(msg_lbl, "modulate:a", 0.0, 0.4)


func _refresh_menu() -> void:
	for i in THEMES.size():
		theme_stars[i].n = stars_by_theme[i]
		theme_stars[i].update()
	cred_lbl.text = "CRÉDITOS: %d" % credits
	cred_lbl.visible = MODO_FICHA
	var cur: int = model_i if MODELS.size() > 1 else color_i
	for i in pick_btns.size():
		pick_btns[i].modulate = Color.white if i == cur else Color(0.6, 0.6, 0.68)


# etapa do menu: 0 = pede credito, 1 = escolhe o veiculo, 2 = escolhe o cenario
func _goto_step(st: int) -> void:
	sel_step = st
	sel_t = TEMPO_ESCOLHA
	var fo := menu.get_focus_owner()
	if fo:
		fo.release_focus()
	for b in pick_btns:
		b.focus_mode = Control.FOCUS_ALL if st == 1 else Control.FOCUS_NONE
	for b in theme_btns:
		b.focus_mode = Control.FOCUS_ALL if st == 2 else Control.FOCUS_NONE
	_refresh_menu()
	if state != MENU or (splash != null and splash.visible):
		return
	if st == 1:
		pick_btns[model_i if MODELS.size() > 1 else color_i].grab_focus()
	elif st == 2:
		theme_btns[theme_focus].grab_focus()


func _menu_flow(dt: float) -> void:
	var txt := "INSIRA O CRÉDITO"
	if sel_step == 1:
		txt = "ESCOLHA O SEU CARRO" if MODELS.size() > 1 else "ESCOLHA A COR"
	elif sel_step == 2:
		txt = "ESCOLHA O CENÁRIO"
	hint_lbl.modulate.a = 1.0
	if sel_step == 0:
		hint_lbl.modulate.a = 0.35 + 0.65 * abs(sin(t_all * 3.0))
	elif MODO_FICHA:
		sel_t -= dt
		txt += "   %d" % int(ceil(max(0.0, sel_t)))
		if sel_t <= 0.0:      # o tempo acabou: confirma sozinho
			if sel_step == 1:
				_play_snd("good")
				_goto_step(2)
			else:
				_try_start(theme_focus)
			return
	hint_lbl.text = txt
	if sel_step > 0 and menu.get_focus_owner() == null:
		_goto_step(sel_step)
	_menu_nav(dt)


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
	if MODO_FICHA:
		if credits <= 0:
			_play_snd("no")
			return
		credits -= 1
	theme_focus = i
	_save()
	_start(i)


func _add_credit() -> void:
	credits += 1
	_play_snd("good")
	_save()
	if state == MENU and sel_step == 0:
		_goto_step(1)
	_refresh_menu()


# ---------------------------------------------------------------- fluxo
func _set_quality(q: int) -> void:
	quality = int(clamp(q, 0, 2))
	var far: float = [140.0, 190.0, VER_LONGE][quality]
	env.fog_depth_begin = far * 0.3
	env.fog_depth_end = far
	cam.far = far + 10.0


func _hide_obj(o: Dictionary) -> void:
	o.show = false


func _wheel_geo(r: float, w: float, c: Color, pos := Vector3()) -> void:
	var dark := Color(0.09, 0.09, 0.11)
	var metal := Color(0.82, 0.83, 0.88)
	var ax := Vector3(0, 0, 90)
	# pneu com ombros arredondados e sulcos
	_cyl(r, r, w * 0.6, pos, dark, ax, 20)
	_cyl(r, r * 0.87, w * 0.2, pos + Vector3(w * 0.4, 0, 0), dark, ax, 20)
	_cyl(r * 0.87, r, w * 0.2, pos - Vector3(w * 0.4, 0, 0), dark, ax, 20)
	if _hq == 2:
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
			if _hq == 2:
				_ball(r * 0.05, pos + o + Vector3(sx * 0.09, cos(a2 + 0.63) * r * 0.3, sin(a2 + 0.63) * r * 0.3), dark, 6, 4)   # parafusos
		_cyl(r * 0.2, r * 0.2, 0.06, pos + o + Vector3(sx * 0.09, 0, 0), metal, ax, 10)
		_ball(r * 0.11, pos + o + Vector3(sx * 0.12, 0, 0), c, 8, 5)


# baked = true: rodas fundidas no mesmo mesh (rivais); false: so a carroceria
func _vehicle_mesh(c: Color, baked := true, mi := -1) -> Mesh:
	_bm = mi if mi >= 0 else model_i
	var key := "veh%d" % _bm + c.to_html() + str(baked)
	if not _meshes.has(key):
		_begin()
		_hq = 1 if baked else 2
		_build_vehicle(c)
		if baked:
			_kid_static(c)
		if baked:
			for wd in _wheel_defs():
				_wheel_geo(wd[1], wd[2], c, wd[0])
		_meshes[key] = _done()
	return _meshes[key]


# ---------------------------------------------------- bonequinho piloto
# quadril na origem, olhando para -Z. Capacete aberto, rosto, cachecol.
func _kid_body(c: Color) -> void:
	_kid_torso(c)
	_xf_push(Vector3(0, 0.52, 0), Vector3())
	_kid_head(c, false)
	_xf_pop()


func _kid_torso(c: Color) -> void:
	var suit := Color(0.97, 0.97, 0.98)
	_ell(Vector3(0.27, 0.34, 0.21), Vector3(0, 0.2, 0), suit, 12, 7)
	_ell(Vector3(0.07, 0.27, 0.04), Vector3(0, 0.22, -0.19), c, 6, 5)
	_cyl(0.17, 0.2, 0.11, Vector3(0, 0.5, 0), Color(1.0, 0.25, 0.25), Vector3(), 10)
	_box(Vector3(0.14, 0.07, 0.42), Vector3(0.12, 0.5, 0.3), Color(1.0, 0.25, 0.25), Vector3(-25, 12, 0))


# cabeca com capacete (origem no pescoco). happy = sorrisao aberto de comemoracao
func _kid_head(c: Color, happy: bool) -> void:
	var skin := Color(1.0, 0.82, 0.64)
	var dark := Color(0.12, 0.1, 0.12)
	_ball(0.33, Vector3(0, 0.3, 0), skin, 12, 8)
	_ell(Vector3(0.38, 0.36, 0.36), Vector3(0, 0.38, 0.1), c, 12, 8)
	_ell(Vector3(0.08, 0.368, 0.368), Vector3(0, 0.38, 0.1), Color.white, 8, 8)
	_ell(Vector3(0.3, 0.1, 0.1), Vector3(0, 0.52, -0.2), Color(0.35, 0.75, 1.0), 10, 5)
	if happy:
		_ell(Vector3(0.15, 0.1, 0.04), Vector3(0, 0.16, -0.282), Color(0.55, 0.08, 0.1), 10, 5)
		_ell(Vector3(0.11, 0.035, 0.03), Vector3(0, 0.205, -0.3), Color.white, 8, 4)
		_ell(Vector3(0.08, 0.04, 0.03), Vector3(0, 0.115, -0.295), Color(1.0, 0.45, 0.5), 8, 4)
	else:
		_ell(Vector3(0.1, 0.05, 0.03), Vector3(0, 0.18, -0.288), Color(0.7, 0.15, 0.15), 8, 4)
	for sx in [-1.0, 1.0]:
		if happy:      # olhos fechadinhos de alegria
			_ell(Vector3(0.065, 0.025, 0.03), Vector3(sx * 0.12, 0.34, -0.3), dark, 8, 4, Vector3(0, 0, sx * 12))
		else:
			_ell(Vector3(0.05, 0.075, 0.03), Vector3(sx * 0.12, 0.32, -0.3), dark, 8, 5)
			_ball(0.02, Vector3(sx * 0.105, 0.35, -0.326), Color.white, 6, 4)
		_ell(Vector3(0.06, 0.04, 0.02), Vector3(sx * 0.2, 0.22, -0.255), Color(1.0, 0.6, 0.6), 6, 4)
		_cyl(0.1, 0.1, 0.06, Vector3(sx * 0.37, 0.34, 0.08), Color.white, Vector3(0, 0, 90), 10)


# braco com luva: ombro na origem, apontando para -Z
func _kid_arm(c: Color) -> void:
	_cyl(0.085, 0.075, ARM_LEN, Vector3(0, 0, -ARM_LEN * 0.5), Color(0.97, 0.97, 0.98), Vector3(90, 0, 0), 8)
	_cyl(0.095, 0.095, 0.07, Vector3(0, 0, -ARM_LEN + 0.02), c, Vector3(90, 0, 0), 8)
	_ball(0.11, Vector3(0, 0, -ARM_LEN - 0.07), c.darkened(0.25), 8, 5)


# piloto parado, fundido na malha (rivais)
func _kid_static(c: Color) -> void:
	var st: Array = _seat()
	if st.empty():
		return
	var keep := _xf
	var base: Transform = keep * Transform(Basis(Vector3(st[1], 0, 0)), st[0])
	_xf = base
	_kid_body(c)
	for sx in [-1.0, 1.0]:
		_xf = base * Transform(Basis(Vector3(ARM_REST, 0, 0)), Vector3(sx * 0.3, 0.42, 0))
		_kid_arm(c)
	_xf = keep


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
	var kb := "kidb" + c.to_html()
	if not _meshes.has(kb):
		_begin()
		_hq = 2
		_kid_torso(c)
		_meshes[kb] = _done()
		_begin()
		_hq = 2
		_kid_arm(c)
		_meshes["kida" + c.to_html()] = _done()
		for hp in [false, true]:
			_begin()
			_hq = 2
			_kid_head(c, hp)
			_meshes["kidh" + str(hp) + c.to_html()] = _done()
	var body := MeshInstance.new()
	body.mesh = _meshes[kb]
	body.material_override = gmat
	rider.add_child(body)
	head = MeshInstance.new()
	head.mesh = _meshes["kidhFalse" + c.to_html()]
	head.material_override = gmat
	head.translation = Vector3(0, 0.52, 0)
	rider.add_child(head)
	head_meshes = [_meshes["kidhFalse" + c.to_html()], _meshes["kidhTrue" + c.to_html()]]
	for sx in [-1.0, 1.0]:
		var an := MeshInstance.new()
		an.mesh = _meshes["kida" + c.to_html()]
		an.material_override = gmat
		an.translation = Vector3(sx * 0.3, 0.42, 0)
		an.rotation.x = ARM_REST
		rider.add_child(an)
		arms.append(an)


func _cheer(t := 1.1) -> void:
	if cheer_t <= 0.0 and t >= 1.0 and state == PLAY:
		_play_snd("cheer")
	cheer_t = max(cheer_t, t)


# comemoracao: o piloto vira a cabeca para tras (para a camera) com um sorrisao,
# e levanta os bracos (CHEER_ARMS = quantos bracos sobem neste jogo)
func _rider_anim(dt: float) -> void:
	if rider == null:
		return
	cheer_t = max(0.0, cheer_t - dt)
	var want := 1.0 if (cheer_t > 0.0 or state == WIN) else 0.0
	cheer_k = lerp(cheer_k, want, min(1.0, dt * 10.0))
	var st: Array = _seat()
	for i in arms.size():
		var sx := -1.0 if i == 0 else 1.0
		var an: MeshInstance = arms[i]
		var up: float = cheer_k if (i < CHEER_ARMS or state == WIN) else 0.0
		an.rotation = Vector3(lerp(ARM_REST, 1.9 + sin(t_all * 17.0 + i * 1.4) * 0.35, up), 0.0, sx * -0.45 * up)
	rider.translation.y = st[0].y + abs(sin(t_all * 13.0)) * 0.07 * cheer_k
	var hm: Mesh = head_meshes[1 if cheer_k > 0.25 else 0]
	if head.mesh != hm:
		head.mesh = hm
	if state == WIN:      # na vitoria o corpo todo vira para a camera
		head.rotation = Vector3(0, sin(t_all * 6.0) * 0.25, sin(t_all * 9.0) * 0.12)
	else:
		head.rotation = Vector3(0.12 * cheer_k, -2.7 * cheer_k, sin(t_all * 11.0) * 0.1 * cheer_k)
	var turn := PI if state == WIN else 0.0
	rider.rotation.y = lerp(rider.rotation.y, turn, min(1.0, dt * 4.0))
	rider.rotation.x = lerp(rider.rotation.x, 0.0 if state == WIN else st[1], min(1.0, dt * 4.0))


func _veh_color() -> Color:
	var md: Dictionary = MODELS[model_i]
	return md.col if md.has("col") else COLORS[color_i]


func _respawn_player() -> void:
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
		wheels.append([wn, wd[1]])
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
	theme_i = i
	# a pista tem o tamanho certo para a fase durar TEMPO_FASE na velocidade deste mundo
	level_len = max(600.0, stepify(TEMPO_FASE * (BASE_SPEED + i * 1.3) * 1.03, 10.0))
	time_left = TEMPO_FASE
	pace = 1.0
	hurt_t = 0.0
	ghost_on = false
	_build_world(i)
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
	_start_vars()
	cam.translation = _pos(pd - CAM_BACK, 0.0, py + CAM_UP)


func _go_menu() -> void:
	state = MENU
	_reset_run(theme_i, 40.0)
	menu.visible = true
	hud.visible = false
	result.visible = false
	_refresh_menu()
	_goto_step(1 if (not MODO_FICHA or credits > 0) else 0)


func _start(i: int) -> void:
	_play_snd("click")
	_reset_run(i, 0.0)
	state = PLAY
	cam.h_offset = 0.0
	cam.v_offset = 0.0
	menu.visible = false
	result.visible = false
	hud.visible = true
	var fo := menu.get_focus_owner()
	if fo:
		fo.release_focus()
	count_t = 3.0
	time_lbl.text = "%d:%02d" % [int(TEMPO_FASE) / 60, int(TEMPO_FASE) % 60]
	time_lbl.add_color_override("font_color", Color.white)
	hud_clk.col = Color.white
	hud_clk.frac = 1.0
	hud_clk.update()
	count_n = 4
	fps_t = 0.0
	fps_n = 0


func _again() -> void:
	_start(theme_i)


func _next() -> void:
	_start((theme_i + 1) % THEMES.size())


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
	var fr: float = time_left / TEMPO_FASE
	if abs(fr - hud_clk.frac) > 0.008:
		hud_clk.frac = fr
		hud_clk.update()


# "dano de mentirinha": nada se perde, so o visual de quem levou um susto
func _hurt(dur: float) -> void:
	hurt_t = max(hurt_t, dur)


func _ghost(node: Node, on: bool) -> void:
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
	confetti.emitting = true
	res_title.text = _finish_text()
	res_stars.n = st
	res_stars.update()
	res_coins.text = "+%d %s!" % [run_coins, COIN_NAME]


# -------------------------------------------------------------- controle
func _input(e: InputEvent) -> void:
	# credito: tecla ou botao ligado ao moedeiro / noteiro
	if MODO_FICHA and e.is_pressed() and not e.is_echo():
		if (e is InputEventKey and e.scancode in TECLAS_FICHA) or (e is InputEventJoypadButton and e.button_index in JOY_FICHA):
			_add_credit()
			get_tree().set_input_as_handled()


func _unhandled_input(e: InputEvent) -> void:
	if state == SPLASH:
		if e.is_pressed():
			_end_splash()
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
	# controle remoto / teclado / D-pad
	var k := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	if Input.is_key_pressed(KEY_A):
		k -= 1.0
	if Input.is_key_pressed(KEY_D):
		k += 1.0
	# volante USB ou analogico do joystick
	for j in Input.get_connected_joypads():
		var ax: float = Input.get_joy_axis(j, JOY_AXIS_0)
		if abs(ax) > 0.12 and abs(ax) > abs(k):
			k = ax
	if k == 0.0 and touching:
		k = touch_steer
	return clamp(k, -1.0, 1.0)


func _process(dt: float) -> void:
	dt = min(dt, 0.05)
	t_all += dt
	steer = lerp(steer, _read_steer(), min(1.0, dt * 9.0))
	_layout()

	match state:
		MENU, SPLASH:
			steer = 0.0
			player.translation = _pos(pd, 0.0, py)
			player.rotation.y = _yaw(pd)
			blob.translation.y = 0.06 - py
			var a := t_all * 0.4
			cam.translation = player.translation + Vector3(sin(a) * 8.0, 2.6, cos(a) * 8.0)
			cam.look_at(player.translation + Vector3(0, 0.1, 0), Vector3.UP)
			# cada tela de menu mostra o veiculo num lugar: no meio, ao lado do painel, mais alto...
			cam.h_offset = [0.0, -1.7, 0.0, 0.0][UI_LAYOUT]
			cam.v_offset = [0.0, 0.0, -0.5, -0.7][UI_LAYOUT]
			_menu_tick(dt)
			if state == MENU:
				_menu_flow(dt)
		PLAY:
			if count_t > 0.0:      # contagem 3, 2, 1...
				count_t -= dt
				var n := int(ceil(count_t))
				if n != count_n:
					count_n = n
					_say(str(n) if n > 0 else "VAI!")
					_play_snd("click" if n > 0 else "turbo")
				_menu_tick(dt)
			else:
				trail.emitting = true
				_play(dt)
				_clock(dt)
				_collide()
				# qualidade adaptativa: se o FPS cair, enxerga menos longe
				fps_t += dt
				fps_n += 1
				if fps_t > 4.0:
					if fps_n / fps_t < 24.0 and quality > 0:
						_set_quality(quality - 1)
					fps_t = 0.0
					fps_n = 0
			_place(dt)
			coin_lbl.text = str(run_coins)
			info_lbl.text = _hud_text()
			bar.value = pd / level_len
			# acabou o tempo: se a chegada esta logo ali, deixa cruzar a linha
			if pd >= level_len or (time_left <= 0.0 and (pd < level_len - 30.0 or speed < 4.0)):
				end_gap = level_len - pd
				_finish()
		WIN:
			win_t += dt
			speed = move_toward(speed, 7.0, dt * 9.0)
			pd += speed * dt
			_win_tick(dt)
			_place(dt)
			if win_t > 1.8 and not result.visible:
				result.visible = true
				hud.visible = false
				(menu_btn if MODO_FICHA else next_btn).grab_focus()
			if MODO_FICHA and win_t > 10.0:      # volta sozinho para o menu
				_go_menu()

	_rider_anim(dt)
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
	var show_far: float = [95.0, 115.0, 135.0][quality]
	for o in objs:
		var dd: float = o.d - pd
		var vis: bool = o.show and dd > -12.0 and dd < show_far
		var n: MeshInstance = o.n
		if n.visible != vis:
			n.visible = vis
		if vis and o.t == "coin":
			n.rotation.y += dt * 4.0


func _place(dt: float) -> void:
	player.translation = _pos(pd, lat, py)
	player.rotation.y = _yaw(pd)
	blob.translation.y = 0.06 - py
	shake = move_toward(shake, 0.0, dt * 2.5)
	# vida no veiculo: rodas girando, quique na pista, amassa-e-estica
	for w in wheels:
		w[0].rotation.x -= speed * dt / w[1]
	squash = move_toward(squash, 0.0, dt * 4.0)
	model.scale = Vector3(1.0 + squash * 0.16, 1.0 - squash * 0.24, 1.0 + squash * 0.16)
	if ROAD:
		model.translation.y = abs(sin(t_all * 16.0)) * 0.035 * clamp(speed / BASE_SPEED, 0.0, 1.0) if py <= 0.0 else 0.0
	var want := _pos(pd - CAM_BACK, lat * 0.7, py + CAM_UP)
	cam.translation = cam.translation.linear_interpolate(want, min(1.0, dt * 8.0))
	cam.translation += Vector3(randf() - 0.5, randf() - 0.5, 0.0) * shake
	cam.look_at(_pos(pd + 14.0, lat * 0.8, py + 0.4), Vector3.UP)
	cam.rotate_object_local(Vector3(0, 0, 1), -steer * 0.05)   # a camera inclina junto na curva
	cam.fov = lerp(cam.fov, clamp(62.0 + (speed - BASE_SPEED) * 0.9, 55.0, 80.0), min(1.0, dt * 3.0))


func _burst_at(p: Vector3) -> void:
	burst.translation = p
	burst.restart()


func _collide() -> void:
	for o in objs:
		if not o.on:
			continue
		var dd: float = o.d - pd
		if dd > 6.0 or dd < -6.0:
			continue
		var r: float = o.r
		if abs(dd) < r + 1.2 and abs(o.lat - lat) < r + 0.9 and abs(o.y - py) < r + 1.3:
			if o.t == "coin":
				o.on = false
				var n: MeshInstance = o.n
				var tw := n.create_tween()
				tw.tween_property(n, "translation:y", n.translation.y + 2.2, 0.22)
				tw.parallel().tween_property(n, "scale", Vector3(0.2, 0.2, 0.2), 0.22)
				tw.tween_callback(self, "_hide_obj", [o])
				sparkle.translation = n.translation
				sparkle.restart()
				run_coins += 1
				if run_coins % 10 == 0:
					_cheer(0.8)
				_play_snd("coin", 1.0 + (run_coins % 8) * 0.05)
			else:
				_hit(o)
