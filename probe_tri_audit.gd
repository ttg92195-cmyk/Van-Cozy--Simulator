# v54_B audit — Zones subtree meta tris top-15
extends Node3D

func _ready() -> void:
	get_tree().create_timer(90.0).timeout.connect(func(): get_tree().quit(2))
	var ps: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var vc: Node3D = ps.instantiate()
	add_child(vc)
	await get_tree().create_timer(1.0).timeout
	var zn: Node = vc.find_child("Zones", true, false)
	var rows: Array = []
	var total := 0
	if zn != null:
		var st: Array[Node] = [zn]
		while st.size() > 0:
			var nd: Node = st.pop_back()
			if nd.has_meta("tris"):
				var t: int = nd.get_meta("tris")
				total += t
				rows.append([t, nd.name])
			for c in nd.get_children():
				st.append(c)
	rows.sort()
	rows.reverse()
	print("ZONE_META_TOTAL=", total)
	for i in mini(15, rows.size()):
		print("TRI ", rows[i][0], " ", rows[i][1])
	get_tree().quit(0)
