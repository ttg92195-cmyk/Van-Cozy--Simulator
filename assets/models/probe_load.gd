extends SceneTree
func _init() -> void:
	print("BOOT")
	var t0 := Time.get_ticks_msec()
	var ps: PackedScene = load("res://scenes/main.tscn")
	print("LOADED tscn ", Time.get_ticks_msec() - t0, " ms")
	var n := ps.instantiate()
	root.add_child(n)
	print("ADDED ", Time.get_ticks_msec() - t0, " ms")
	quit(0)
