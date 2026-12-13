extends Node
## Autoload "Faces": renderiza uma vez a face de cada peça (27) em SubViewports
## pequenos e reaproveita como textura nas peças 3D. Pixel art de verdade: 30x40 px.

var _tex := {}


func _ready() -> void:
	for s in 3:
		for r in range(1, 10):
			var sv := SubViewport.new()
			sv.size = Vector2i(TileFace.W, TileFace.H)
			sv.transparent_bg = false
			sv.disable_3d = true
			sv.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
			sv.render_target_update_mode = SubViewport.UPDATE_ONCE
			sv.add_child(TileFace.make(s, r))
			add_child(sv)
			_tex[s * 10 + r] = sv.get_texture()


func texture(suit: int, rank: int) -> Texture2D:
	return _tex[suit * 10 + rank]
