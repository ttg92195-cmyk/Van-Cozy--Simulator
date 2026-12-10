# v52 — Town 1 Compact (140×140) — probe shots (xvfb)
# aerial / roundabout / west entry / east gate → Town 2
extends Node3D

const OUT := "/home/z/my-project/build_v50/shots/"

func _shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT + nm)
	print("saved ", nm)

func _ready() -> void:
	get_tree().create_timer(180.0).timeout.connect(func(): get_tree().quit(2))
	var main: Node3D = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	for i in 45:
		await get_tree().physics_frame
	var dn: Node = main.get_node_or_null("DayNight")
	if dn != null:
		dn.call("set_time", 13.0)
		dn.set("paused", true)
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.5
	cam.fov = 55

	# ၁ — aerial — wall ±70 + RA + loop + gates
	cam.position = Vector3(0, 210, 40)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	await get_tree().create_timer(0.4).timeout
	await _shot("t52_01_aerial.png")

	# ၂ — roundabout — S connector မှ မြင်
	cam.position = Vector3(0, 6.5, 58)
	cam.look_at(Vector3(0, 2.0, 0))
	await get_tree().create_timer(0.4).timeout
	await _shot("t52_02_roundabout.png")

	# ၃ — west entry — gate အဝ မှ အတွင်း
	cam.position = Vector3(-98, 6.5, 20)
	cam.look_at(Vector3(0, 2.0, 12))
	await get_tree().create_timer(0.4).timeout
	await _shot("t52_03_west_entry.png")

	# ၄ — east gate → Town 2 stub
	cam.position = Vector3(104, 7.5, -20)
	cam.look_at(Vector3(30, 2.0, -20))
	await get_tree().create_timer(0.4).timeout
	await _shot("t52_04_east_gate.png")

	# ၅ — fountain close — RA island
	cam.position = Vector3(9, 4.5, 9)
	cam.look_at(Vector3(0, 2.5, 0))
	await get_tree().create_timer(0.4).timeout
	await _shot("t53_05_fountain.png")

	# ၆ — plaza — W pad
	cam.position = Vector3(-8, 9, 0)
	cam.look_at(Vector3(-33, 2, 0))
	await get_tree().create_timer(0.4).timeout
	await _shot("t53_06_plaza.png")

	# ၇ — market + park — SE/SW
	cam.position = Vector3(8, 26, 8)
	cam.look_at(Vector3(20, 0, 32))
	await get_tree().create_timer(0.4).timeout
	await _shot("t53_07_market.png")
	cam.position = Vector3(-10, 22, 10)
	cam.look_at(Vector3(-28, 0, 29))
	await get_tree().create_timer(0.4).timeout
	await _shot("t53_08_park.png")

	print("T52 SHOTS DONE")
	get_tree().quit(0)
