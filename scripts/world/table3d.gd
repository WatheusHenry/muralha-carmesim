class_name Table3D
extends Node3D
## Mundo 3D: mesa, câmera, luz, pilha da muralha e posições das peças.

const HAND_Z := 1.25
const HAND_Y := 0.42
const HAND_TILT := -0.42
const PLAY_Z := -0.35
const PLAY_Y := 0.62
const SPACING := 0.60
const DECK_POS := Vector3(2.85, 0.0, -1.05)
const DECK_SLAB := 0.16
const OFFSCREEN := Vector3(5.5, 1.2, -0.5)

var camera: Camera3D
var _deck_root: Node3D
var _deck_back_mat: StandardMaterial3D


func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("0b1c1e")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b9c6d6")
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	camera = Camera3D.new()
	camera.fov = 34.0
	camera.position = Vector3(0.0, 5.45, 6.67)
	camera.rotation_degrees = Vector3(-38.0, 0, 0)
	camera.h_offset = -0.95
	camera.v_offset = 0.25
	add_child(camera)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-58.0, 28.0, 0.0)
	sun.light_energy = 1.05
	sun.shadow_enabled = true
	sun.shadow_bias = 0.03
	add_child(sun)

	var felt := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(28, 28)
	felt.mesh = plane
	var fm := ShaderMaterial.new()
	fm.shader = load("res://shaders/felt.gdshader")
	felt.material_override = fm
	add_child(felt)

	_deck_root = Node3D.new()
	_deck_root.position = DECK_POS
	add_child(_deck_root)
	_deck_back_mat = Tile3D.toon(Pal.CRIMSON)


## Posição da i-ésima peça (de n) na mão.
func hand_slot(i: int, n: int) -> Vector3:
	return Vector3((i - (n - 1) / 2.0) * SPACING, HAND_Y, HAND_Z)


func hand_rot() -> Vector3:
	return Vector3(HAND_TILT, 0, 0)


func play_slot(i: int, n: int) -> Vector3:
	return Vector3((i - (n - 1) / 2.0) * (SPACING + 0.08), PLAY_Y, PLAY_Z)


func screen_pos(p: Vector3) -> Vector2:
	return camera.unproject_position(p)


## Pilha de peças deitadas (até 6 camadas), com altura proporcional ao que resta.
func set_deck_count(n: int) -> void:
	for c in _deck_root.get_children():
		c.queue_free()
	var layers := clampi(int(ceil(n / 18.0)), 0, 6)
	var box := BoxMesh.new()
	box.size = Vector3(Tile3D.W, DECK_SLAB, Tile3D.H)
	for i in layers:
		var mi := MeshInstance3D.new()
		mi.mesh = box
		mi.material_override = _deck_back_mat if i % 2 == 0 else Tile3D.toon(Pal.CRIMSON.darkened(0.2))
		mi.position = Vector3(0, DECK_SLAB * (i + 0.5), 0)
		mi.rotation.y = sin(i * 1.7) * 0.1
		_deck_root.add_child(mi)


func deck_top() -> Vector3:
	return DECK_POS + Vector3(0, 0.3 + _deck_root.get_child_count() * DECK_SLAB, 0)


## Cria uma peça saindo da muralha (virada para baixo).
func spawn_tile(t: MTile) -> Tile3D:
	var v := Tile3D.new().setup(t)
	add_child(v)
	v.position = deck_top()
	v.rotation = Vector3(-PI / 2.0, 0, PI)
	return v
