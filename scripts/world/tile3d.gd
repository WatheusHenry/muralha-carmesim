class_name Tile3D
extends Node3D
## Peça de mahjong em 3D: corpo creme + costas coloridas + face em pixel art + contorno.
## Move-se suavemente até `target_pos` / `target_rot` (sem tweens, só interpolação).

signal clicked(t: Tile3D)
signal hover_changed(t: Tile3D, on: bool)

const W := 0.52
const H := 0.70
const D := 0.34

static var _box_front: BoxMesh
static var _box_back: BoxMesh
static var _box_outline: BoxMesh
static var _quad: QuadMesh
static var _mat_front: StandardMaterial3D

var tile: MTile
var target_pos := Vector3.ZERO
var target_rot := Vector3.ZERO
var interactive := true
var selected := false
var lift := 0.22
var hinted := false
var hover := false
var dimmed := false:
	set(v):
		dimmed = v
		if _face_mat:
			_face_mat.albedo_color = Color(0.45, 0.45, 0.5) if v else Color.WHITE
			_face_mat.emission_energy_multiplier = 0.0 if v else 0.35
var speed := 14.0

var _phase := randf() * TAU
var _pop := 0.0
var _face_mat: StandardMaterial3D
var _back_mat: StandardMaterial3D
var _outline_mat: StandardMaterial3D
var _body: Node3D


static func _init_shared() -> void:
	if _box_front != null:
		return
	_box_front = BoxMesh.new()
	_box_front.size = Vector3(W, H, D * 0.62)
	_box_back = BoxMesh.new()
	_box_back.size = Vector3(W, H, D * 0.38)
	_box_outline = BoxMesh.new()
	_box_outline.size = Vector3(W + 0.06, H + 0.06, D + 0.06)
	_quad = QuadMesh.new()
	_quad.size = Vector2(W * 0.86, H * 0.88)
	_mat_front = toon(Pal.CREAM)
	_mat_front.emission_enabled = true
	_mat_front.emission = Pal.CREAM
	_mat_front.emission_energy_multiplier = 0.25


static func toon(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_TOON
	m.roughness = 0.6
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return m


func setup(t: MTile) -> Tile3D:
	_init_shared()
	tile = t
	_body = Node3D.new()
	add_child(_body)

	_outline_mat = StandardMaterial3D.new()
	_outline_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_outline_mat.cull_mode = BaseMaterial3D.CULL_FRONT
	_outline_mat.albedo_color = Pal.INK
	_mesh(_box_outline, _outline_mat, Vector3.ZERO)

	_mesh(_box_front, _mat_front, Vector3(0, 0, D * 0.19))
	_back_mat = toon(TileFace.enh_color(t.enh))
	_mesh(_box_back, _back_mat, Vector3(0, 0, -D * 0.31))

	_face_mat = toon(Color.WHITE)
	_face_mat.albedo_texture = Faces.texture(t.suit, t.rank)
	_face_mat.emission_enabled = true
	_face_mat.emission_texture = _face_mat.albedo_texture
	_face_mat.emission = Color.WHITE
	_face_mat.emission_energy_multiplier = 0.35
	_mesh(_quad, _face_mat, Vector3(0, 0, D / 2.0 + 0.003))

	var area := Area3D.new()
	var shape := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(W + 0.04, H + 0.04, D)
	shape.shape = bs
	area.add_child(shape)
	area.input_event.connect(_on_input)
	area.mouse_entered.connect(_on_enter)
	area.mouse_exited.connect(_on_exit)
	_body.add_child(area)
	return self


func _mesh(m: Mesh, mat: Material, pos: Vector3) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	_body.add_child(mi)


func refresh_enh() -> void:
	_back_mat.albedo_color = TileFace.enh_color(tile.enh)


func pop() -> void:
	_pop = 1.0


func snap() -> void:
	position = target_pos
	rotation = target_rot


func _on_input(_cam: Node, event: InputEvent, _p: Vector3, _n: Vector3, _i: int) -> void:
	var mb := event as InputEventMouseButton
	if interactive and mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(self)


func _on_enter() -> void:
	hover = true
	if interactive:
		Sfx.play("hover", randf_range(0.9, 1.1))
	if tile:
		Tip.show_tip(tile.display_name(), tile.describe())
	hover_changed.emit(self, true)


func _on_exit() -> void:
	hover = false
	Tip.hide_tip()
	hover_changed.emit(self, false)


func _exit_tree() -> void:
	if hover:
		Tip.hide_tip()


func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var off := Vector3(0, sin(t * 1.7 + _phase) * 0.015, 0)
	var rot_off := Vector3(0, 0, sin(t * 1.3 + _phase) * 0.02)
	if selected:
		off += Vector3(0, lift, 0.04)
	elif hover and interactive:
		off += Vector3(0, 0.06, 0)
		rot_off += Vector3(0, sin(t * 7.0) * 0.06, sin(t * 6.0) * 0.05)
	if hinted:
		_outline_mat.albedo_color = Pal.GOLD.lerp(Pal.INK, 0.5 + 0.5 * sin(t * 6.0))
	elif selected:
		_outline_mat.albedo_color = Pal.GOLD
	else:
		_outline_mat.albedo_color = Pal.INK
	var k := 1.0 - exp(-speed * delta)
	position = position.lerp(target_pos, k)
	rotation = rotation.lerp(target_rot, k)
	_body.position = _body.position.lerp(off, k)
	_body.rotation = _body.rotation.lerp(rot_off, k)
	_pop = move_toward(_pop, 0.0, delta * 4.0)
	_body.scale = Vector3.ONE * (1.0 + _pop * 0.3)
