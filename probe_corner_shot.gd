# v53.3 — SE cozy corner shots — top-down + angled 3/4 (facing check)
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
	# 1 — overhead quadrant view (reference map နဲ့ နှိုင်း)
	cam.look_at_from_position(Vector3(0, 95, 88), Vector3(0, 0, 0),
		Vector3.UP)
	await _shot(cam, "t54e_lawn_overhead.png")
	# 2 — SW garden picket fence + pond/gazebo
	cam.look_at_from_position(Vector3(-16, 11, 46), Vector3(-35, 1, 27),
		Vector3.UP)
	await _shot(cam, "t54d_fence.png")
	get_tree().quit(0)
