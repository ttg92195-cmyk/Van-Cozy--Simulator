# v53.3 — cozy GLB bounds probe — merged AABB + tris per model
extends Node3D

const MODELS := ["bush", "fern", "tulip", "sunflower", "tree-stump", "fallen-log", "hay-bale"]

func _ready() -> void:
	get_tree().create_timer(60.0).timeout.connect(func(): get_tree().quit(2))
	for m in MODELS:
		var ps := load("res://assets/models/cozy/%s.glb" % m) as PackedScene
		if ps == null:
			print("PROBE %s LOAD FAIL" % m)
			continue
		var inst: Node3D = ps.instantiate()
		add_child(inst)
		var aabb := AABB()
		var first := true
		var tris := 0
		for mi in inst.find_children("*", "MeshInstance3D", true, false):
			var xf := Transform3D.IDENTITY
			var n: Node = mi
			while n != null and n is Node3D and n != inst:
				xf = (n as Node3D).transform * xf
				n = n.get_parent()
			var mesh: Mesh = (mi as MeshInstance3D).mesh
			if mesh == null:
				continue
			var wa: AABB = xf * mesh.get_aabb()
			aabb = wa if first else aabb.merge(wa)
			first = false
			for s in mesh.get_surface_count():
				var va: PackedVector3Array = mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
				if va != null:
					tris += va.size() / 3
		print("PROBE %s size=%s pos=%s tris=%d" % [m, aabb.size, aabb.position, tris])
		inst.queue_free()
	await get_tree().process_frame
	get_tree().quit(0)
