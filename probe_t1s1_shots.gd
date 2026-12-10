# Town 1 Stage 1 — probe shots (top-down / WestGate / roundabout / bridge)
extends Node3D

func _ready() -> void:
	var t1: Node3D = load("res://town1_stage1.tscn").instantiate()
	add_child(t1)
	await get_tree().process_frame
	await get_tree().process_frame
	_shots()
	print("T1S1 SHOTS DONE")

func _shots() -> void:
	var vp := get_viewport()
	# 1 — top-down (north up)
	var cam := Camera3D.new()
	add_child(cam)
	cam.position = Vector3(125, 250, 75)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	cam.fov = 55
	cam.near = 0.5
	cam.far = 3000
	cam.current = true
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("res://shots/t1s1_01_top.png")
	print("saved t1s1_01_top.png")
	# 2 — WestGate → roundabout
	cam.position = Vector3(-10, 5.5, 75)
	cam.look_at(Vector3(115, 1, 72))
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("res://shots/t1s1_02_westgate.png")
	print("saved t1s1_02_westgate.png")
	# 3 — roundabout + southern loop
	cam.position = Vector3(70, 11, 28)
	cam.look_at(Vector3(115, 0, 72))
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("res://shots/t1s1_03_roundabout.png")
	print("saved t1s1_03_roundabout.png")
	# 4 — Town 2 bridge + parking zone
	cam.position = Vector3(196, 12, 16)
	cam.look_at(Vector3(228, 0, 44))
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("res://shots/t1s1_04_bridge.png")
	print("saved t1s1_04_bridge.png")
