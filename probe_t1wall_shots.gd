# v51.4 — Town 1 clean slate + perimeter wall — probe shots (xvfb)
# aerial (wall အပြည့်) / north gate → Town 2 / east gate → Town 3 / plaza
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

	# ၁ — aerial — wall ၄ ဘက် + gates + clean town
	cam.position = Vector3(0, 450, 40)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	await get_tree().create_timer(0.4).timeout
	await _shot("t1wall_01_aerial.png")

	# ၂ — north gate → Town 2 (Mountain Road)
	cam.position = Vector3(0, 7.5, -190)
	cam.look_at(Vector3(0, 2.0, -320))
	await get_tree().create_timer(0.4).timeout
	await _shot("t1wall_02_north_gate.png")

	# ၃ — east gate → Town 3 (Busy Central City)
	cam.position = Vector3(190, 7.5, 0)
	cam.look_at(Vector3(320, 2.0, 0))
	await get_tree().create_timer(0.4).timeout
	await _shot("t1wall_03_east_gate.png")

	# ၄ — plaza ရှင်းလင်း + east wall
	cam.position = Vector3(172, 20, 18)
	cam.look_at(Vector3(110, 0, -50))
	await get_tree().create_timer(0.4).timeout
	await _shot("t1wall_04_plaza_clean.png")

	print("T1WALL SHOTS DONE")
	get_tree().quit(0)
