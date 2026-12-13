extends Node
## Autoload "Save": progresso permanente (tutorial, mãos descobertas, dicas vistas).

var path := "user://progresso.cfg"
var cfg := ConfigFile.new()


func _ready() -> void:
	cfg.load(path)


func use_path(p: String) -> void:
	path = p
	cfg = ConfigFile.new()
	cfg.load(path)


func flag(k: String) -> bool:
	return bool(cfg.get_value("flags", k, false))


func set_flag(k: String, v := true) -> void:
	cfg.set_value("flags", k, v)
	cfg.save(path)


func discovered(hand_id: String) -> bool:
	return bool(cfg.get_value("hands", hand_id, false))


## Retorna true se foi a primeira vez.
func discover(hand_id: String) -> bool:
	if discovered(hand_id):
		return false
	cfg.set_value("hands", hand_id, true)
	cfg.save(path)
	return true


func best(k: String) -> int:
	return int(cfg.get_value("best", k, 0))


func submit_best(k: String, v: int) -> void:
	if v > best(k):
		cfg.set_value("best", k, v)
		cfg.save(path)


func wipe() -> void:
	cfg = ConfigFile.new()
	cfg.save(path)
