# v54_C — REAL tri count (get_faces — _kit_get နိယာမ) — hill/dirt GLB
extends Node3D

const MODELS := ["hex-tile-grass", "picket-fence"]

func _ready() -> void:
	get_tree().create_timer(90.0).timeout.connect(func(): get_tree().quit(2))
	for m in MODELS:
		var ps := load("res://assets/models/cozy/%s.glb" % m) as PackedScene
		if ps == null:
			print("REAL %s LOAD FAIL" % m)
			continue
		var inst: Node3D = ps.instantiate()
		add_child(inst)
		var tris := 0
		var aabb := AABB()
		var first := true
		for mi in inst.find_children("*", "MeshInstance3D", true, false):
			var mesh: Mesh = (mi as MeshInstance3D).mesh
			if mesh == null:
				continue
			tris += int(mesh.get_faces().size() / 3)
			var ab: AABB = mesh.get_aabb()
			aabb = ab if first else aabb.merge(ab)
			first = false
		print("REAL %s tris=%d size=%s" % [m, tris, aabb.size])
		inst.free()
	get_tree().quit(0)
