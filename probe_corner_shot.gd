# v55 — terrain + sky shader verify shots — aerial · hills · west gate ·
# night (set_time 22.5 — ကြယ် + လ disc စစ်) —
extends Node3D

const OUT := "/home/z/my-project/build_v50/shots/"

func _shot(cam: Camera3D, fname: String) -> void:
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT + fname)
	print("saved ", fname)

func _ready() -> void:
	get_tree().create_timer(150.0).timeout.connect(func(): get_tree().quit(2))
	var ps: PackedScene = load("res://scenes/main.tscn") as PackedScene
	if ps == null:
		print("MAIN LOAD FAIL")
		get_tree().quit(1)
		return
	var vc: Node3D = ps.instantiate()
	add_child(vc)
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.5
	cam.fov = 45
	# 1 — aerial — town + outer painted terrain + ကောင်းကင် horizon —
	cam.look_at_from_position(Vector3(-70, 190, 240), Vector3(60, 0, 60),
		Vector3.UP)
	await _shot(cam, "t55_aerial.png")
	# 2 — SE hills — top-down (150,215) raised forest zone + HillSeg GLBs —
	var hm := vc.find_child("HillMesh", true, false)
	if hm != null and hm is MeshInstance3D:
		var mo: Material = (hm as MeshInstance3D).material_override
		print("HillMesh mat: ", mo)
		if mo is ShaderMaterial:
			print("  shader: ", (mo as ShaderMaterial).shader.resource_path)
			print("  paint_map: ", (mo as ShaderMaterial).get_shader_parameter(
				"paint_map"))
	cam.look_at_from_position(Vector3(60, 42, 60), Vector3(150, 4, 150),
		Vector3.UP)
	await _shot(cam, "t55_hills.png")
	# 3 — west gate — sand patches + dirt path + town grass —
	cam.look_at_from_position(Vector3(-92, 7, 38), Vector3(-45, 0, 20),
		Vector3.UP)
	await _shot(cam, "t55_westgate.png")
	# 4 — night — DayNight.set_time(22.5) — ကြယ် + လ —
	var dn: Node = vc.get_node_or_null("DayNight")
	if dn != null and dn.has_method("set_time"):
		dn.call("set_time", 22.5)
	await get_tree().create_timer(0.4).timeout
	cam.look_at_from_position(Vector3(0, 5, 70), Vector3(0, 40, 200),
		Vector3.UP)
	await _shot(cam, "t55_night.png")
	get_tree().quit(0)
