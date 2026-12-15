extends Spatial
# =====================================================================
#  TURBO TURMINHA 3D  -  Godot 3.6 / GLES2 (TV Box Mali-450)
#  Como usar: crie uma cena com um no Spatial vazio, anexe este script
#  e defina a cena como principal. Todo o resto e criado por codigo.
#  Controle: SO O VOLANTE -> esquerda/direita no controle remoto,
#  D-pad, volante/joystick USB, teclado (setas ou A/D) ou dedo/mouse.
#  O carro acelera sozinho.
#  Objetivo: largar em 8o, ultrapassar os rivais e chegar em 1o,
#  pegando moedas e turbos e desviando de cones e pocas.
# =====================================================================

const TITLE := "TURBO TURMINHA"
const SUBTITLE := "Gire o volante, pegue as moedas e ultrapasse todo mundo!"
const SAVE_PATH := "user://turbo_turminha.cfg"
const ROAD := true
const ROAD_HALF := 7.0
const ROAD_EDGE := 7.8
const EDGE := 7.0
const SCENERY_OFF := 3.0
const LEVEL_LEN := 1300.0
const BASE_SPEED := 26.0
const CURVE := 1.0
const CAM_BACK := 9.0
const CAM_UP := 4.2
const MUSIC_PITCH := 1.0
const TRAIL_COLOR := Color(1.0, 0.6, 0.15)
const TRAIL_POS := Vector3(0, 0.55, 2.3)
const LANES := [-4.4, 0.0, 4.4]
const RIVAL_COLORS := [Color("00bcd4"), Color("ff9800"), Color("9ccc65"), Color("f06292"), Color("ffffff"), Color("7e57c2"), Color("ffee58")]

var rivals := []
var turbo_t := 0.0
var safe_t := 0.0
var spin := 0.0
var rank := 8
var last_rank := 8


# bolido de corrida estilo cartoon, com piloto de capacete
func _build_vehicle(c: Color) -> void:
	var dark := Color(0.1, 0.1, 0.13)
	var metal := Color(0.82, 0.83, 0.88)
	var glass := Color(0.35, 0.7, 0.95)
	var c2 := c.lightened(0.35)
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
	# piloto
	_extrude([Vector2(0.1, 1.1), Vector2(0.05, 1.6), Vector2(0.3, 1.72), Vector2(0.6, 1.6), Vector2(0.6, 1.1)], 0.62, 0.16, Color.white)
	_ball(0.36, Vector3(0, 1.98, 0.3), Color(1.0, 0.85, 0.15), 12, 7)
	_box(Vector3(0.52, 0.17, 0.14), Vector3(0, 2.0, -0.02), dark)
	_box(Vector3(0.08, 0.3, 0.6), Vector3(0, 2.2, 0.3), c)
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.13, 0.13, 0.55), Vector3(sx * 0.3, 1.5, -0.05), Color.white, Vector3(20, 0, 0))
	_cyl(0.2, 0.2, 0.05, Vector3(0, 1.42, -0.3), dark, Vector3(65, 0, 0), 10)
	# motor, escapamentos e aerofolio
	_extrude([Vector2(1.1, 1.14), Vector2(1.2, 1.42), Vector2(1.8, 1.36), Vector2(1.95, 1.08)], 0.7, 0.12, metal)
	for sx in [-1.0, 1.0]:
		_cyl(0.11, 0.13, 0.7, Vector3(sx * 0.5, 0.62, 2.25), metal, Vector3(90, 0, 0), 8)
		_cyl(0.08, 0.08, 0.72, Vector3(sx * 0.5, 0.62, 2.26), Color(1.0, 0.5, 0.1), Vector3(90, 0, 0), 6)
		_extrude([Vector2(1.75, 1.1), Vector2(1.9, 1.9), Vector2(2.4, 1.95), Vector2(2.35, 1.1)], 0.08, 0.02, c2, Vector3(sx * 1.05, 0, 0))
		_box(Vector3(0.38, 0.16, 0.06), Vector3(sx * 0.55, 0.9, 2.08), Color(1.0, 0.15, 0.15))
	_extrude([Vector2(1.8, 1.8), Vector2(1.85, 1.92), Vector2(2.45, 1.98), Vector2(2.45, 1.84)], 2.2, 0.08, c2)
	_box(Vector3(2.2, 0.04, 0.2), Vector3(0, 1.97, 2.2), Color.white)


func _wheel_defs() -> Array:
	var out := []
	for sx in [-1.0, 1.0]:
		out.append([Vector3(sx * 1.02, 0.44, -1.4), 0.44, 0.4])
		out.append([Vector3(sx * 1.02, 0.54, 1.35), 0.54, 0.5])   # traseiras maiores
	return out


func _vehicle_extras() -> void:
	pass


func _center(c0: float, c1: float, _ground: Color) -> void:
	_road(c0, c1)


func _start_vars() -> void:
	turbo_t = 0.0
	safe_t = 0.0
	spin = 0.0
	rank = 8
	last_rank = 8
	rivals.clear()
	for k in 7:
		var v: float = BASE_SPEED * rand_range(0.7, 0.8)
		var n := MeshInstance.new()
		n.mesh = _vehicle_mesh(RIVAL_COLORS[k])
		n.material_override = vmat
		world.add_child(n)
		rivals.append({"n": n, "d": (k + 1) * 6.3 * (BASE_SPEED - v) + 20.0, "v": v, "ph": randf() * TAU, "lat": 0.0})
	_rivals(0.0)


func _gen_level() -> void:
	var d := 70.0
	while d < LEVEL_LEN - 60.0:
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
				_obj("puddle", d + 8.0, lane, 0.0, 1.2)
				for i in 5:
					_coin(d + i * 3.0, other)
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


func m_puddle() -> void:
	_cyl(1.7, 1.7, 0.05, Vector3(0, 0.03, 0), Color(0.3, 0.65, 1.0), Vector3(), 10)
	_cyl(0.9, 0.9, 0.06, Vector3(0.5, 0.04, 0.3), Color(0.6, 0.85, 1.0), Vector3(), 8)


func _hit(o: Dictionary) -> void:
	match o.t:
		"cone":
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
				_play_snd("bump")
				_say("Ops!")
		"turbo":
			o.on = false
			turbo_t = 2.2
			squash = 0.6
			_play_snd("turbo")
			_say("TURBO!")
		"puddle":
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
		if state == PLAY and safe_t <= 0.0 and abs(r.d - pd) < 3.6 and abs(r.lat - lat) < 1.9:
			speed *= 0.55
			squash = 1.0
			safe_t = 1.0
			shake = 0.5
			lat += 1.2 if lat > r.lat else -1.2
			_play_snd("bump")
			_say("Bateu!")


func _menu_tick(_dt: float) -> void:
	pass


func _play(dt: float) -> void:
	turbo_t -= dt
	safe_t -= dt
	var target := BASE_SPEED + theme_i * 1.5 + (12.0 if turbo_t > 0.0 else 0.0)
	speed = move_toward(speed, target, dt * (24.0 if turbo_t > 0.0 else 10.0))
	pd += speed * dt
	lat = clamp(lat + steer * 12.0 * dt, -ROAD_HALF + 1.1, ROAD_HALF - 1.1)
	spin = move_toward(spin, 0.0, dt * 9.0)
	model.rotation = Vector3(0.07 if turbo_t > 0.0 else 0.0, spin - steer * 0.32, steer * 0.07)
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
	return "%dº de 8" % rank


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

const MARCA := "LAZER E SPORT"   # nome que aparece na abertura e no menu
# Para usar o seu logotipo de verdade, coloque um arquivo logo.png na pasta do projeto.

const TELA := Vector2(1280, 720)
const NITIDEZ_TOTAL := true        # true = desenha na resolucao real da TV (sem pixelado); false = 720p esticado (mais leve)
const SUAVIZAR := false            # anti-serrilhado MSAA 4x: teste na TV box; se a imagem falhar, deixe false
const MUSICA := true
const CEU_SIMPLES := false         # true = ceu de cor unica (ainda mais leve)
const VER_LONGE := 250.0           # alcance da camera / fim da neblina
const BLOCO := 100.0
const DEG := PI / 180.0

const COLORS := [Color("e53935"), Color("1e88e5"), Color("fdd835"), Color("43a047"), Color("8e24aa"), Color("ff7043")]
const COLOR_PRICES := [0, 40, 80, 140, 220, 320]

const THEMES := [
	{"name": "Praia", "btn": Color("26a6d1"), "sky": Color(0.2, 0.55, 0.95), "hor": Color(0.75, 0.9, 1.0),
		"ground": Color(0.96, 0.86, 0.6), "water": true, "small": ["palm", "umbrella", "ball", "palm"], "big": ["lighthouse"], "gate": "rainbow"},
	{"name": "Egito", "btn": Color("e0a030"), "sky": Color(0.3, 0.6, 0.95), "hor": Color(1.0, 0.9, 0.7),
		"ground": Color(0.93, 0.77, 0.45), "water": false, "small": ["palm", "obelisk", "rock", "cactus"], "big": ["pyramid"], "gate": "pylon"},
	{"name": "Roma", "btn": Color("c0504d"), "sky": Color(0.3, 0.55, 0.9), "hor": Color(0.85, 0.92, 1.0),
		"ground": Color(0.5, 0.75, 0.35), "water": false, "small": ["cypress", "column", "cypress", "bush"], "big": ["coliseum"], "gate": "arch"},
	{"name": "Castelo", "btn": Color("6a7fb8"), "sky": Color(0.35, 0.55, 0.9), "hor": Color(0.8, 0.9, 0.95),
		"ground": Color(0.36, 0.66, 0.3), "water": false, "small": ["pine", "pine", "rock", "bush"], "big": ["castle"], "gate": "cgate"},
	{"name": "Japão", "btn": Color("e86a9a"), "sky": Color(0.45, 0.6, 0.95), "hor": Color(1.0, 0.87, 0.92),
		"ground": Color(0.55, 0.78, 0.45), "water": false, "small": ["cherry", "cherry", "lantern", "bush"], "big": ["pagoda"], "gate": "torii"},
]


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
		if tex:
			draw_texture_rect(tex, Rect2(Vector2(), rect_size), false)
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


class CoinIcon extends Control:
	func _draw() -> void:
		var c := rect_size * 0.5
		var r: float = min(rect_size.x, rect_size.y) * 0.5
		for d in [[1.0, Color(0.85, 0.55, 0.05)], [0.84, Color(1.0, 0.8, 0.1)], [0.55, Color(1.0, 0.92, 0.45)]]:
			var pts := PoolVector2Array()
			for k in 40:
				var a: float = k * TAU / 40.0
				pts.append(c + Vector2(cos(a), sin(a)) * r * d[0])
			draw_colored_polygon(pts, d[1], PoolVector2Array(), null, null, true)


# Icone de cada cenario nos cartoes do menu (ou cadeado, se bloqueado)
class ThemeIcon extends Control:
	var kind := 0
	var locked := false
	func _tri(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
		draw_colored_polygon(PoolVector2Array([a, b, c]), col)
	func _draw() -> void:
		var w := rect_size.x
		var h := rect_size.y
		var white := Color(1, 1, 1, 0.95)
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


# Fileira de 3 estrelas
class Stars extends Control:
	var n := 0
	func _draw() -> void:
		var r := rect_size.y * 0.5
		for i in 3:
			var c: Vector2 = Vector2(rect_size.x * 0.5 + (i - 1) * r * 2.2, r)
			var pts := PoolVector2Array()
			for k in 10:
				var a: float = -PI / 2.0 + k * PI / 5.0
				pts.append(c + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
			draw_colored_polygon(pts, Color(1.0, 0.82, 0.1) if i < n else Color(1, 1, 1, 0.22), PoolVector2Array(), null, null, true)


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
var shadow_col := Color(0, 0, 0)
var _sway := 0.0     # quanto a peca balanca com o vento (shader)
var _wat := 0.0      # 1 = agua (brilho animado no shader)
var smat: ShaderMaterial
var sparkle: CPUParticles
var trail: CPUParticles
var title_lbl: Label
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
var hud_p2: Panel
var theme_stars := []
var color_btns := []


func _ready() -> void:
	randomize()
	get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_2D if NITIDEZ_TOTAL else SceneTree.STRETCH_MODE_VIEWPORT, SceneTree.STRETCH_ASPECT_EXPAND, TELA)
	if SUAVIZAR:
		get_viewport().msaa = Viewport.MSAA_4X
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
	if not owned[color_i]:
		color_i = 0


func _save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("s", "bank", bank)
	cf.set_value("s", "quality", quality)
	cf.set_value("s", "color", color_i)
	cf.set_value("s", "stars", stars_by_theme)
	cf.set_value("s", "owned", owned)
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


func _make_sounds() -> void:
	var defs := {
		"coin": [[988.0, 1319.0], 0.16, 0.35], "bump": [[170.0, 110.0], 0.28, 0.6],
		"turbo": [[440.0, 660.0, 880.0], 0.3, 0.4], "good": [[784.0, 988.0, 1175.0], 0.27, 0.4],
		"win": [[523.0, 659.0, 784.0, 1047.0, 1047.0], 0.9, 0.45], "click": [[660.0], 0.08, 0.35],
		"no": [[220.0, 196.0], 0.2, 0.4],
	}
	for k in defs:
		var p := AudioStreamPlayer.new()
		var d: Array = defs[k]
		p.stream = _tone(d[0], d[1], d[2])
		add_child(p)
		_snd[k] = p


# musiquinha alegre em loop, gerada por codigo (sem arquivo de audio)
func _make_music() -> void:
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
	var p := AudioStreamPlayer.new()
	p.stream = wav
	p.volume_db = -9.0
	add_child(p)
	p.play()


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
		sky.sun_angle_min = 2.5
		sky.sun_angle_max = 14.0
		sky.sun_energy = 1.0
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
	var sun := DirectionalLight.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.light_energy = 0.62
	sun.light_color = Color(1.0, 0.97, 0.9)
	add_child(sun)
	cam = Camera.new()
	cam.fov = 62.0
	cam.near = 1.0
	cam.far = VER_LONGE + 10.0
	add_child(cam)
	cam.current = true

	vmat = SpatialMaterial.new()
	vmat.vertex_color_use_as_albedo = true
	vmat.flags_vertex_lighting = true
	vmat.roughness = 1.0
	vmat.metallic_specular = 0.0
	# material do cenario: igual ao vmat, mas o vento e o brilho da agua sao
	# calculados na GPU, no shader de vertice (nenhum custo de CPU)
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode vertex_lighting, specular_disabled;
void vertex() {
	float w = UV.x;
	VERTEX.x += sin(TIME * 1.9 + VERTEX.z * 0.31 + VERTEX.y * 0.4) * w;
	VERTEX.z += cos(TIME * 1.4 + VERTEX.x * 0.23) * w * 0.5;
	if (UV.y > 0.5) {
		COLOR.rgb += vec3(0.08) * sin(TIME * 2.2 + VERTEX.z * 0.35 + VERTEX.x * 0.12);
	}
}
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
"""
	smat = ShaderMaterial.new()
	smat.shader = sh
	umat = SpatialMaterial.new()
	umat.vertex_color_use_as_albedo = true
	umat.flags_unshaded = true

	sparkle = _particles(14, 0.45, 0.22, Color(1.0, 0.9, 0.3))
	sparkle.one_shot = true
	sparkle.explosiveness = 1.0
	sparkle.spread = 180.0
	sparkle.initial_velocity = 7.0
	sparkle.gravity = Vector3(0, -14, 0)
	add_child(sparkle)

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


func _particles(amount: int, life: float, size: float, col: Color) -> CPUParticles:
	var p := CPUParticles.new()
	var m := SphereMesh.new()
	m.radius = size * 0.5
	m.height = size
	m.radial_segments = 8
	m.rings = 4
	m.material = umat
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


func _commit(parent: Node, mat: Material) -> MeshInstance:
	var mi := MeshInstance.new()
	mi.mesh = _st.commit()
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


func _cyl(rt: float, rb: float, h: float, pos: Vector3, col: Color, rot := Vector3(), seg := 6) -> void:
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
	var seg := 20
	var tube := 6
	for i in seg:
		for j in tube:
			var q := []
			var nsum := Vector3()
			for k in [[0, 0], [1, 0], [1, 1], [0, 1]]:
				var u: float = (i + k[0]) * TAU / seg
				var v: float = (j + k[1]) * TAU / tube
				var nn: Vector3 = Vector3(cos(v) * cos(u), cos(v) * sin(u), sin(v))
				nsum += nn
				q.append(t.xform(Vector3(cos(u) * R, sin(u) * R, 0) + nn * r))
			var n: Vector3 = t.basis.xform(nsum.normalized())
			var c: Color = col if i % 2 == 0 else col2
			_tri(q[0], q[1], q[2], n, c)
			_tri(q[0], q[2], q[3], n, c)


func _mesh_of(key: String) -> Mesh:
	if not _meshes.has(key):
		_begin()
		call("m_" + key)
		_meshes[key] = _st.commit()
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
	_obj("coin", d, l, y, 0.9, umat)


func m_coin() -> void:
	_cyl(0.62, 0.62, 0.1, Vector3(), Color(0.95, 0.68, 0.05), Vector3(90, 0, 0), 16)
	_cyl(0.52, 0.52, 0.16, Vector3(), Color(1.0, 0.82, 0.12), Vector3(90, 0, 0), 16)
	_cyl(0.3, 0.3, 0.2, Vector3(), Color(1.0, 0.94, 0.5), Vector3(90, 0, 0), 5)


func m_blob() -> void:
	_cyl(1.3, 1.3, 0.02, Vector3(), Color(0, 0, 0, 0.3), Vector3(), 10)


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
	hill_col = ground.darkened(0.12)
	if CEU_SIMPLES:
		env.background_color = hor
	else:
		sky.sky_top_color = th.sky
		sky.sky_horizon_color = hor
		sky.ground_horizon_color = hor
		sky.ground_bottom_color = ground
	env.fog_color = hor

	# enfeites pequenos dos dois lados
	var small: Array = th.small
	var big: Array = th.big
	var d := -40.0
	while d < LEVEL_LEN + 180.0:
		for side in [-1.0, 1.0]:
			var reach := 12.0 if (th.water and side < 0.0) else 24.0
			_item(small[randi() % small.size()], d + randf() * 8.0, side * (EDGE + SCENERY_OFF + randf() * reach), randf() * TAU)
		d += 14.0
	# monumentos grandes, colinas e nuvens ao fundo
	d = 70.0
	var side2 := 1.0
	while d < LEVEL_LEN + 200.0:
		if th.water and side2 < 0.0:
			_item("boat", d, -(EDGE + 45.0 + randf() * 40.0), randf() * TAU)
		else:
			_item(big[randi() % big.size()], d, side2 * (EDGE + 45.0 + randf() * 20.0), randf() * TAU)
		side2 = -side2
		d += 150.0
	d = 0.0
	while d < LEVEL_LEN + 250.0:
		_item("hill", d + randf() * 30.0, 105.0 + randf() * 50.0, randf() * TAU)
		if not th.water:
			_item("hill", d + randf() * 30.0, -105.0 - randf() * 50.0, randf() * TAU)
		_item("puff", d, rand_range(-110.0, 110.0), randf() * TAU)
		d += 65.0
	# bandeirolas e baloes na beira da pista (balancam com o vento)
	d = 12.0
	var n_dec := 0
	while d < LEVEL_LEN + 60.0:
		var sd := -1.0 if n_dec % 2 == 0 else 1.0
		_item("balloons" if n_dec % 4 == 3 else "flag", d, sd * (ROAD_EDGE + 1.7), _yaw(d))
		n_dec += 1
		d += 22.0
	# portais por cima da pista
	if th.gate != "":
		d = 180.0
		while d < LEVEL_LEN - 60.0:
			_item(th.gate, d, 0.0, _yaw(d))
			d += 260.0
	if ROAD:
		_item("finish", LEVEL_LEN, 0.0, _yaw(LEVEL_LEN))
	_gen_level()

	# funde tudo em blocos de 100 m (cada bloco = 1 draw call)
	var g1 := [ground, ground.darkened(0.045)]
	var g2 := [ground.darkened(0.045), ground]
	var w1 := [Color(0.1, 0.55, 0.85), Color(0.13, 0.6, 0.9)]
	var c0 := -100.0
	while c0 < LEVEL_LEN + 300.0:
		var c1 := c0 + BLOCO
		_begin()
		var shore := -EDGE - 22.0
		# faixas distantes: mais baixas e sobrepostas, para nao aparecer emenda
		_wat = 1.0 if th.water else 0.0
		_strip(-420.0, -150.0, -0.2, w1 if th.water else g1, c0, c1, 20.0)
		_wat = 0.0
		_strip(150.0, 420.0, -0.2, g1, c0, c1, 20.0)
		if th.water:
			_wat = 1.0
			_strip(-156.0, shore, 0.0, w1, c0, c1, 5.0)
			_wat = 0.0
			_strip(shore, shore + 2.0, 0.0, [Color(0.92, 0.98, 1.0), Color(0.7, 0.9, 0.97)], c0, c1, 5.0)
			_strip(shore + 2.0, -ROAD_EDGE, 0.0, g1, c0, c1, 5.0)
		else:
			_strip(-156.0, -60.0, 0.0, g2, c0, c1, 5.0)
			_strip(-60.0, -ROAD_EDGE, 0.0, g1, c0, c1, 5.0)
		_strip(ROAD_EDGE, 60.0, 0.0, g1, c0, c1, 5.0)
		_strip(60.0, 156.0, 0.0, g2, c0, c1, 5.0)
		_center(c0, c1, ground)
		for it in items:
			if it.d >= c0 and it.d < c1:
				_xf = Transform(Basis(Vector3(0, it.yaw, 0)), _pos(it.d, it.lat))
				_sway = 0.0
				call("p_" + it.name)
		_sway = 0.0
		_commit(world, smat)
		c0 = c1


func _road(c0: float, c1: float) -> void:
	var kerb := [Color(0.9, 0.15, 0.15), Color.white]
	var asf := [Color(0.27, 0.27, 0.33), Color(0.277, 0.277, 0.337)]
	var dash := [Color(0.92, 0.92, 0.95), asf[1]]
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
func p_finish() -> void:
	for sx in [-1.0, 1.0]:
		_cyl(0.4, 0.4, 7.0, Vector3(sx * (ROAD_EDGE + 0.5), 3.5, 0), Color(0.9, 0.2, 0.2))
	for k in 16:
		for r in 2:
			_box(Vector3(1.05, 0.8, 0.3), Vector3(-7.9 + k * 1.05, 6.0 + r * 0.8, 0), Color.white if (k + r) % 2 == 0 else Color(0.1, 0.1, 0.1))


func p_palm() -> void:
	_shadow(1.9, Vector3(1.0, 0, 0))
	var trunk := Color(0.6, 0.42, 0.24)
	# tronco curvo em 4 gomos
	var x := 0.0
	for k in 4:
		var lean: float = 4.0 + k * 5.0
		_cyl(0.3 - k * 0.04, 0.36 - k * 0.04, 1.4, Vector3(x, 0.65 + k * 1.3, 0), trunk if k % 2 == 0 else trunk.darkened(0.12), Vector3(0, 0, -lean), 7)
		x += sin(lean * DEG) * 1.35
	var top := Vector3(x, 5.25, 0)
	for i in 7:
		var a: float = i * TAU / 7.0
		var dir: Vector3 = Vector3(cos(a), 0, -sin(a))
		var g: Color = Color(0.18, 0.68, 0.28) if i % 2 == 0 else Color(0.25, 0.76, 0.3)
		_sway = 0.14
		_box(Vector3(1.7, 0.1, 0.75), top + dir * 0.8 + Vector3(0, 0.1, 0), g, Vector3(0, a / DEG, -12))
		_box(Vector3(1.5, 0.09, 0.55), top + dir * 2.15 + Vector3(0, -0.4, 0), g.darkened(0.08), Vector3(0, a / DEG, -38))
	_sway = 0.0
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
	_box(Vector3(0.8, 0.7, 0.8), Vector3(0, 1.95, 0), Color(1.0, 0.9, 0.5))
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
	if ResourceLoader.exists("res://fonte.ttf"):
		_font_data = load("res://fonte.ttf")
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
		f.outline_color = Color(0.08, 0.1, 0.3)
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
		sb.set_corner_radius_all(18)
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
	var gloss := _panel(b, Color(1, 1, 1, 0.16), 14)   # brilho no topo do botao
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
	var navy := Color(0.04, 0.08, 0.26)
	var gold := Color(1.0, 0.85, 0.15)
	if ResourceLoader.exists("res://logo.png"):
		logo_tex = load("res://logo.png")

	# ---------- HUD do jogo ----------
	hud = _full(ui, Control.new())
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_p1 = _panel(hud, Color(navy.r, navy.g, navy.b, 0.5), 34)
	hud_p2 = _panel(hud, Color(navy.r, navy.g, navy.b, 0.5), 34)
	var exit_btn := _button(hud, "X", 30, Color(0.9, 0.3, 0.3), "_go_menu")
	exit_btn.focus_mode = Control.FOCUS_NONE
	exit_btn.rect_position = Vector2(16, 16)
	exit_btn.rect_size = Vector2(64, 64)
	var ci := CoinIcon.new()
	ci.rect_position = Vector2(104, 24)
	ci.rect_size = Vector2(48, 48)
	hud.add_child(ci)
	coin_lbl = _label(hud, "0", 44, gold)
	coin_lbl.rect_position = Vector2(162, 20)
	info_lbl = _label(hud, "", 40)
	msg_lbl = _label(hud, "", 96, Color(1.0, 0.95, 0.3))
	bar = ProgressBar.new()
	bar.percent_visible = false
	bar.max_value = 1.0
	bar.step = 0.001
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.3, 0.85, 0.35)
	fill.set_corner_radius_all(12)
	bar.add_stylebox_override("fg", fill)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(navy.r, navy.g, navy.b, 0.5)
	back.set_corner_radius_all(12)
	bar.add_stylebox_override("bg", back)
	hud.add_child(bar)

	# ---------- menu: titulo em cima, veiculo no meio, cartoes embaixo ----------
	menu = _full(ui, Control.new())
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := ColorRect.new()
	top.color = Color(navy.r, navy.g, navy.b, 0.55)
	menu.add_child(top)
	top.set_anchors_and_margins_preset(Control.PRESET_TOP_WIDE)
	top.margin_bottom = 150
	var tv := VBoxContainer.new()
	tv.add_constant_override("separation", 0)
	menu.add_child(tv)
	tv.set_anchors_and_margins_preset(Control.PRESET_TOP_WIDE)
	tv.margin_top = 6
	title_lbl = _label(tv, TITLE, 76, gold)
	_label(tv, SUBTITLE, 26)
	var lg := Logo.new()
	lg.tex = logo_tex
	lg.rect_position = Vector2(22, 18)
	lg.rect_size = Vector2(64, 64)
	menu.add_child(lg)
	var br := _label(menu, MARCA, 20)
	br.rect_position = Vector2(14, 86)
	var bot := ColorRect.new()
	bot.color = Color(navy.r, navy.g, navy.b, 0.7)
	menu.add_child(bot)
	bot.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_WIDE)
	bot.margin_top = -318
	var cc := CenterContainer.new()
	menu.add_child(cc)
	cc.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_WIDE)
	cc.margin_top = -318
	var vb := VBoxContainer.new()
	vb.add_constant_override("separation", 10)
	cc.add_child(vb)
	var hb := _row(vb)
	for i in THEMES.size():
		var col := VBoxContainer.new()
		hb.add_child(col)
		var th: Dictionary = THEMES[i]
		var b := _button(col, "", 30, th.btn, "_start", [i])
		b.rect_min_size = Vector2(204, 132)
		var ic := ThemeIcon.new()
		ic.kind = i
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.rect_position = Vector2(52, 8)
		ic.rect_size = Vector2(100, 74)
		b.add_child(ic)
		var nl := _label(b, th.name, 28)
		nl.rect_position = Vector2(0, 84)
		nl.rect_size = Vector2(204, 40)
		var s := Stars.new()
		s.rect_min_size = Vector2(120, 32)
		col.add_child(s)
		theme_btns.append(b)
		theme_icons.append(ic)
		theme_names.append(nl)
		theme_stars.append(s)
	var cb := _row(vb)
	var ci2 := CoinIcon.new()
	ci2.rect_min_size = Vector2(44, 44)
	cb.add_child(ci2)
	bank_lbl = _label(cb, "0", 38, gold)
	var sp := Control.new()
	sp.rect_min_size = Vector2(30, 10)
	cb.add_child(sp)
	_label(cb, "Cor:", 28)
	for i in COLORS.size():
		var b2 := _button(cb, "", 26, COLORS[i], "_pick_color", [i])
		b2.rect_min_size = Vector2(100, 66)
		color_btns.append(b2)

	# ---------- tela de resultado ----------
	result = _full(ui, Control.new())
	var dim: ColorRect = _full(result, ColorRect.new())
	dim.color = Color(navy.r, navy.g, navy.b, 0.45)
	var rc: CenterContainer = _full(result, CenterContainer.new())
	var card := PanelContainer.new()
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(navy.r, navy.g, navy.b, 0.85)
	csb.set_corner_radius_all(36)
	csb.set_border_width_all(6)
	csb.border_color = gold
	for m in 4:
		csb.set_default_margin(m, 34)
	card.add_stylebox_override("panel", csb)
	rc.add_child(card)
	var rv := VBoxContainer.new()
	rv.add_constant_override("separation", 14)
	card.add_child(rv)
	res_title = _label(rv, "", 56, Color(1.0, 0.9, 0.3))
	res_stars = Stars.new()
	res_stars.rect_min_size = Vector2(420, 120)
	rv.add_child(res_stars)
	res_coins = _label(rv, "", 44, gold)
	var rb := _row(rv)
	_button(rb, "Menu", 36, Color(0.35, 0.55, 0.95), "_go_menu").rect_min_size = Vector2(220, 96)
	_button(rb, "De novo", 36, Color(1.0, 0.6, 0.15), "_again").rect_min_size = Vector2(220, 96)
	next_btn = _button(rb, "Próxima", 36, Color(0.3, 0.8, 0.35), "_next")
	next_btn.rect_min_size = Vector2(220, 96)

	# ---------- abertura com a marca ----------
	splash = _full(ui, Control.new())
	var sbg: ColorRect = _full(splash, ColorRect.new())
	sbg.color = Color(0.05, 0.1, 0.32)
	var sc: CenterContainer = _full(splash, CenterContainer.new())
	var sv := VBoxContainer.new()
	sv.add_constant_override("separation", 8)
	sc.add_child(sv)
	var big := Logo.new()
	big.tex = logo_tex
	big.rect_min_size = Vector2(260, 260)
	big.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sv.add_child(big)
	_label(sv, MARCA, 72)
	_label(sv, "apresenta", 28, Color(0.75, 0.88, 1.0))
	_label(sv, TITLE, 60, gold)
	splash.visible = false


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
	theme_btns[theme_i].grab_focus()


func _layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	title_lbl.rect_pivot_offset = title_lbl.rect_size * 0.5
	title_lbl.rect_scale = Vector2.ONE * (1.0 + 0.035 * sin(t_all * 3.0))
	title_lbl.rect_rotation = sin(t_all * 1.5) * 1.2
	coin_lbl.rect_size = coin_lbl.get_minimum_size()
	hud_p1.rect_position = Vector2(92, 14)
	hud_p1.rect_size = Vector2(coin_lbl.rect_size.x + 96.0, 68)
	info_lbl.rect_size = info_lbl.get_minimum_size()
	info_lbl.rect_position = Vector2(vs.x - info_lbl.rect_size.x - 40.0, 22.0)
	hud_p2.rect_position = info_lbl.rect_position - Vector2(24, 8)
	hud_p2.rect_size = Vector2(info_lbl.rect_size.x + 48.0, 68)
	bar.rect_position = Vector2(vs.x * 0.34, 34.0)
	bar.rect_size = Vector2(vs.x * 0.32, 28.0)
	msg_lbl.rect_size = msg_lbl.get_minimum_size()
	msg_lbl.rect_position = Vector2((vs.x - msg_lbl.rect_size.x) * 0.5, vs.y * 0.2)


func _say(txt: String) -> void:
	msg_lbl.text = txt
	msg_lbl.modulate.a = 1.0
	if msg_tw and msg_tw.is_valid():
		msg_tw.kill()
	msg_tw = create_tween()
	msg_tw.tween_interval(0.8)
	msg_tw.tween_property(msg_lbl, "modulate:a", 0.0, 0.4)


func _refresh_menu() -> void:
	bank_lbl.text = str(bank)
	for i in THEMES.size():
		var locked: bool = i > 0 and stars_by_theme[i - 1] == 0
		theme_btns[i].disabled = locked
		theme_btns[i].focus_mode = Control.FOCUS_NONE if locked else Control.FOCUS_ALL
		theme_icons[i].locked = locked
		theme_icons[i].update()
		theme_names[i].modulate.a = 0.55 if locked else 1.0
		theme_stars[i].n = stars_by_theme[i]
		theme_stars[i].update()
	for i in COLORS.size():
		color_btns[i].text = ("OK" if i == color_i else "") if owned[i] else str(COLOR_PRICES[i])


func _pick_color(i: int) -> void:
	if not owned[i]:
		if bank < COLOR_PRICES[i]:
			_play_snd("no")
			return
		bank -= COLOR_PRICES[i]
		owned[i] = true
		_play_snd("good")
	else:
		_play_snd("click")
	color_i = i
	_save()
	_respawn_player()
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
	var dark := Color(0.1, 0.1, 0.13)
	var metal := Color(0.82, 0.83, 0.88)
	_cyl(r, r, w, pos, dark, Vector3(0, 0, 90), 18)
	_cyl(r * 0.66, r * 0.66, w + 0.03, pos, metal, Vector3(0, 0, 90), 12)
	_box(Vector3(w + 0.06, r * 1.2, r * 0.16), pos, dark)
	_box(Vector3(w + 0.06, r * 0.16, r * 1.2), pos, dark)
	_cyl(r * 0.36, r * 0.36, w + 0.09, pos, c, Vector3(0, 0, 90), 5)
	_cyl(r * 0.12, r * 0.12, w + 0.12, pos, metal, Vector3(0, 0, 90), 6)


# baked = true: rodas fundidas no mesmo mesh (rivais); false: so a carroceria
func _vehicle_mesh(c: Color, baked := true) -> Mesh:
	var key := "veh" + c.to_html() + str(baked)
	if not _meshes.has(key):
		_begin()
		_build_vehicle(c)
		if baked:
			for wd in _wheel_defs():
				_wheel_geo(wd[1], wd[2], c, wd[0])
		_meshes[key] = _st.commit()
	return _meshes[key]


func _respawn_player() -> void:
	if player:
		player.queue_free()
	player = Spatial.new()
	add_child(player)
	model = MeshInstance.new()
	model.mesh = _vehicle_mesh(COLORS[color_i], false)
	model.material_override = vmat
	player.add_child(model)
	wheels.clear()
	for wd in _wheel_defs():
		var key: String = "wh%.2f/%.2f" % [wd[1], wd[2]] + COLORS[color_i].to_html()
		if not _meshes.has(key):
			_begin()
			_wheel_geo(wd[1], wd[2], COLORS[color_i])
			_meshes[key] = _st.commit()
		var wn := MeshInstance.new()
		wn.mesh = _meshes[key]
		wn.material_override = vmat
		wn.translation = wd[0]
		model.add_child(wn)
		wheels.append([wn, wd[1]])
	blob = MeshInstance.new()
	blob.mesh = _mesh_of("blob")
	var bm := SpatialMaterial.new()
	bm.flags_unshaded = true
	bm.flags_transparent = true
	bm.albedo_color = Color(0, 0, 0, 0.3)
	blob.material_override = bm
	player.add_child(blob)
	trail = _particles(18, 0.4, 0.26, TRAIL_COLOR)
	trail.local_coords = false
	trail.direction = Vector3(0, 0.4, 1)
	trail.spread = 25.0
	trail.initial_velocity = 3.0
	trail.gravity = Vector3(0, 1.5, 0)
	trail.hue_variation = 0.05
	trail.hue_variation_random = 1.0
	trail.translation = TRAIL_POS
	player.add_child(trail)
	_vehicle_extras()


func _reset_run(i: int, start_d: float) -> void:
	theme_i = i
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
	if state == MENU and (splash == null or not splash.visible):
		theme_btns[theme_i].grab_focus()


func _start(i: int) -> void:
	_play_snd("click")
	_reset_run(i, 0.0)
	state = PLAY
	menu.visible = false
	result.visible = false
	hud.visible = true
	var fo := menu.get_focus_owner()
	if fo:
		fo.release_focus()
	count_t = 3.0
	count_n = 4
	fps_t = 0.0
	fps_n = 0


func _again() -> void:
	_start(theme_i)


func _next() -> void:
	_start((theme_i + 1) % THEMES.size())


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
	res_coins.text = "+%d moedas!" % run_coins


# -------------------------------------------------------------- controle
func _unhandled_input(e: InputEvent) -> void:
	if state == SPLASH:
		if e.is_pressed():
			_end_splash()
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
			_menu_tick(dt)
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
			bar.value = pd / LEVEL_LEN
			if pd >= LEVEL_LEN:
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
				next_btn.grab_focus()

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
				_play_snd("coin", 1.0 + (run_coins % 8) * 0.05)
			else:
				_hit(o)
