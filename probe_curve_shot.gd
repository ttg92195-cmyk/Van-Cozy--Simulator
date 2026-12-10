# v53.1 — curve-90 raw shape test — top-down + grid markers (±5.9/±11.8)
extends Node3D

const OUT := "/home/z/my-project/build_v50/shots/"

func _shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT + nm)
	print("saved ", nm)

func _ready() -> void:
	get_tree().create_timer(120.0).timeout.connect(func(): get_tree().quit(2))
	# env + light
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-65, 35, 0)
	sun.light_energy = 1.1
	add_child(sun)
	# ground
	var g := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(100, 0.1, 100)
	g.mesh = gm
	g.position = Vector3(0, -0.05, 0)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.38, 0.52, 0.28)
	g.material_override = gmat
	add_child(g)
	# grid markers — ±5.9 / ±11.8 lines (white 0.2 wide)
	for v in [-11.8, -5.9, 5.9, 11.8]:
		for axis in 2:
			var l := MeshInstance3D.new()
			var lm := BoxMesh.new()
			lm.size = Vector3(0.2, 0.02, 40.0) if axis == 0 \
				else Vector3(40.0, 0.02, 0.2)
			l.mesh = lm
			l.position = Vector3(v, 0.06, 0) if axis == 0 \
				else Vector3(0, 0.06, v)
			var lmat := StandardMaterial3D.new()
			lmat.albedo_color = Color(1, 1, 1)
			l.material_override = lmat
			add_child(l)
	# curve model — base y0 (aabb −0.2 → inst y +0.2), yaw 0
	var ps: PackedScene = load(
		"res://assets/models/urban_kit/road-curve-90.glb") as PackedScene
	var c0: Node3D = ps.instantiate()
	c0.position = Vector3(0, 0.2, 0)
	add_child(c0)
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.3
	cam.fov = 50
	cam.position = Vector3(0, 52, 0.01)
	cam.look_at(Vector3.ZERO)
	await get_tree().create_timer(0.4).timeout
	await _shot("t531_curve_top.png")
	print("CURVE TOP DONE")
	get_tree().quit(0)
