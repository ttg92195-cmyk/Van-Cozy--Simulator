# Phase 5.1 audit — Kenney kit GLBs (kenney_* ဖိုဒါအားလုံး) AABB + triangle dump
extends Node3D

const BASE := "res://assets/models/"

func _ready() -> void:
	var root := DirAccess.open(BASE)
	if root == null:
		get_tree().quit(1)
		return
	root.list_dir_begin()
	var sub := root.get_next()
	while sub != "":
		if sub.begins_with("kenney_") and root.current_is_dir():
			_scan_dir(BASE + sub + "/")
		sub = root.get_next()
	get_tree().quit(0)

func _scan_dir(dir: String) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		print("DIR MISS ", dir)
		return
	d.list_dir_begin()
	var f := d.get_next()
	while f != "":
		if f.ends_with(".glb"):
			var ps := load(dir + f) as PackedScene
			if ps == null:
				print("LOAD FAIL ", f)
			else:
				var inst: Node3D = ps.instantiate()
				var mis := inst.find_children("*", "MeshInstance3D", true, false)
				if mis.size() > 0:
					var m: Mesh = (mis[0] as MeshInstance3D).mesh
					var aabb := m.get_aabb()
					print("MESH %s%s size=%.2fx%.2fx%.2f tris=%d" % [dir.get_file(),
						f, aabb.size.x, aabb.size.y, aabb.size.z,
						m.get_faces().size() / 3])
				else:
					print("NO_MESH ", f)
				inst.free()
		f = d.get_next()
	d.list_dir_end()
