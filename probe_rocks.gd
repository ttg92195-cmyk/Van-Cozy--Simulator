extends Node3D
func _ready() -> void:
	for f in ["rock-small.glb", "rock-large.glb", "hedge.glb", "tree-small.glb"]:
		var ps := load("res://assets/models/kenney_fantasy/" + f) as PackedScene
		if ps == null:
			ps = load("res://assets/models/kenney_suburban/" + f) as PackedScene
		if ps == null:
			print("FAIL ", f)
			continue
		var inst: Node3D = ps.instantiate()
		var mis := inst.find_children("*", "MeshInstance3D", true, false)
		if mis.size() > 0:
			var m: Mesh = (mis[0] as MeshInstance3D).mesh
			print("ROCK %s size=%.2fx%.2fx%.2f tris=%d" % [f, m.get_aabb().size.x,
				m.get_aabb().size.y, m.get_aabb().size.z, m.get_faces().size() / 3])
		inst.free()
	get_tree().quit(0)
