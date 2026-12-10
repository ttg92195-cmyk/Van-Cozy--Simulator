# Phase 5.1 — Town 1 Cozy Plaza — မြင်ရသော စစ်ဆေးမှု (xvfb)
# plaza / park fence / street buildings (facing စစ်) / aerial / truck service
extends Node3D

const OUT := "/home/z/my-project/build_v50/shots/"

func _shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT + nm)
	print("saved ", nm)

func _ready() -> void:
	get_tree().create_timer(240.0).timeout.connect(func(): get_tree().quit(2))
	var main: Node3D = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	for i in 45:
		await get_tree().physics_frame
	var van: Node3D = get_tree().get_first_node_in_group("van_rig")
	var body: VehicleBody3D = van.get_node("Van")
	var dn: Node = main.get_node_or_null("DayNight")
	if dn != null:
		dn.call("set_time", 13.0)
		dn.set("paused", true)
	main.call("enter_van")
	var ovc := Camera3D.new()
	add_child(ovc)
	ovc.current = true   # probe camera သုံး (follow cam မဟုတ်)

	# ၁ — Plaza — fountain GLB + stall + lantern + planter
	teleport(body, van, Vector3(140, 0.5, -40), PI * 0.5)
	ovc.global_position = Vector3(148, 11, -8)
	ovc.look_at(Vector3(118, 1.2, -42), Vector3.UP)
	await wait()
	await _shot("town1_01_plaza.png")

	# ၂ — Park — fence ring + benches + trees
	teleport(body, van, Vector3(-60, 0.5, -40), PI * 0.5)
	ovc.global_position = Vector3(-40, 13, 6)
	ovc.look_at(Vector3(-42, 0.5, -46), Vector3.UP)
	await wait()
	await _shot("town1_02_park_fence.png")

	# ၃ — Street view — building GLB မျက်နှာ (door) လမ်းဘက် မူလာစစ်
	teleport(body, van, Vector3(0, 0.5, 60), PI)
	ovc.global_position = Vector3(2.5, 2.6, 52)
	ovc.look_at(Vector3(0, 5.5, -50), Vector3.UP)
	await wait()
	await _shot("town1_03_street.png")

	# ၄ — Aerial — Town 1 အပြည့် (GLB houses/shops)
	ovc.global_position = Vector3(175, 185, 175)
	ovc.look_at(Vector3(-10, 0, -40), Vector3.UP)
	await wait()
	await _shot("town1_04_aerial.png")

	# ၅ — Truck service — Spot_Plaza ပေါ် ရပ် → PARK/ဆိုင်ဖွင့် UI
	teleport(body, van, Vector3(140, 0.5, -40), PI * 0.5)
	for i in 30:
		await get_tree().physics_frame
	print("spot=", van.near_spot(), " can_park=", van.can_park())
	van.set_parked(true)
	await get_tree().create_timer(0.5).timeout
	ovc.global_position = Vector3(155, 9, -18)
	ovc.look_at(Vector3(138, 2, -40), Vector3.UP)
	await wait()
	await _shot("town1_05_truck_spot.png")

	print("TOWN1 SHOTS DONE")
	get_tree().quit(0)

func teleport(body: VehicleBody3D, van: Node3D, pos: Vector3, yaw: float) -> void:
	body.global_position = pos
	body.global_rotation = Vector3(0, yaw, 0)
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	if van.has_method("reset_interp"):
		van.reset_interp()

func wait() -> void:
	await get_tree().create_timer(0.45).timeout
	for i in 5:
		await get_tree().physics_frame
