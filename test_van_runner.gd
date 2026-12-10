# Van Phase 1 — headless test runner
# main.tscn အပြည့်အစုံ instance — restaurant hidden / walk mode boot /
# "+ Play" proximity / enter van / drive / steering / park / exit van /
# walk-mode drive lockout — စစ်ဆေးချက်များ PASS/FAIL ပြသည်
# v51.4 — Town 1 clean slate (no bldg/props/skyline/veg) + perimeter
# wall ×6 seg + gates (T2/T3 ray open · wall solid) — checks ပြန်ညှိ
# v52 — compact 140×140 town (±70 wall · RA 30m · loop ±45 · cw ×8)
# + mountains OFF + spots v52 — checks ပြန်ညှိ
extends Node3D

var _fails := 0

func _check(nm: String, ok: bool, extra: String = "") -> void:
	if ok:
		print("PASS  ", nm, "  ", extra)
	else:
		_fails += 1
		print("FAIL  ", nm, "  ", extra)

# v51.0 — Phase 5.0 height sampling — မြေပြင်/လမ်း/တံတား y တန်ဖိုး (raycast down)
func _ray_y(x: float, z: float) -> float:
	var sp := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 8.0, z), Vector3(x, -4.0, z))
	var hit := sp.intersect_ray(q)
	return float(hit.position.y) if hit.has("position") else -99.0

func _ready() -> void:
	get_tree().create_timer(240.0).timeout.connect(func(): get_tree().quit(2))
	var main: Node3D = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	# boot settle — city build + physics settle + import lazy loads
	# (v51.0 — bridge drive test ပါသဖြင့် timeout 400s)
	get_tree().create_timer(400.0).timeout.connect(func(): get_tree().quit(2))
	for i in 30:
		await get_tree().physics_frame

	# ၁ — restaurant hidden + walk mode boot
	var shop: Node3D = main.get_node_or_null("Shop")
	var city: Node3D = main.get_node_or_null("City")
	var player: CharacterBody3D = main.get_node_or_null("Player") as CharacterBody3D
	var shopui: CanvasLayer = main.get_node_or_null("ShopUI")
	_check("shop_hidden", shop != null and not shop.visible and shop.process_mode == Node.PROCESS_MODE_DISABLED)
	_check("city_hidden", city != null and not city.visible and city.process_mode == Node.PROCESS_MODE_DISABLED)
	_check("shopui_hidden", shopui != null and not shopui.visible)
	var vm: Node = main
	var coll_off: int = vm.get("_saved_coll").size() if vm.get("_saved_coll") != null else 0
	_check("hidden_collisions_off", coll_off > 50, "count=%d" % coll_off)
	_check("mouse_visible", Input.mouse_mode == Input.MOUSE_MODE_VISIBLE)

	# ၁.၅ — v50.16 — Phase 3 Anime Sky — WorldEnvironment → Sky → ShaderMaterial
	var we: Node = main.get_node_or_null("WorldEnvironment")
	var env = we.get("environment") if we != null else null
	var sky = env.get("sky") if env != null else null
	var sky_mat = sky.get("sky_material") if sky != null else null
	_check("sky_shader_mat", sky_mat != null and sky_mat is ShaderMaterial)
	_check("sky_shader_file", sky_mat != null and sky_mat.shader != null
		and str(sky_mat.shader.resource_path).ends_with("anime_sky.gdshader"),
		str(sky_mat.shader.resource_path) if sky_mat != null else "")
	var tex_hor = sky_mat.get_shader_parameter("cloud_hor_tex") if sky_mat != null else null
	var tex_top = sky_mat.get_shader_parameter("cloud_top_tex") if sky_mat != null else null
	_check("sky_noise_textures", tex_hor is NoiseTexture2D and tex_top is NoiseTexture2D
		and tex_hor.seamless and tex_top.seamless)
	_check("sky_radiance_64", sky != null and sky.radiance_size == Sky.RADIANCE_SIZE_64)
	var sun: DirectionalLight3D = main.get_node_or_null("Sun")
	_check("sun_tuned", sun != null and sun.light_energy > 1.0
		and sun.light_color.r >= 0.95 and sun.light_color.g >= 0.9)

	# ၁.၇ — v50.17 — Phase 3 ဒုတိယအပိုင်း — Day-Night Cycle
	var dn: Node = main.get_node_or_null("DayNight")
	_check("dn_node", dn != null and dn.has_method("set_time"))
	if dn != null and sky_mat != null and sun != null:
		var t0: float = dn.get("time_of_day")
		for i in 20:
			await get_tree().physics_frame
		var t1: float = dn.get("time_of_day")
		_check("dn_time_advances", t1 > t0 and t1 - t0 < 0.5,
			"%.3f→%.3f" % [t0, t1])
		dn.call("set_time", 13.0)
		_check("dn_noon_energy", absf(sun.light_energy - 1.15) < 0.05,
			"E=%.2f" % sun.light_energy)
		_check("dn_noon_phase", str(dn.call("phase_name")) == "နေ့ခင်း",
			str(dn.call("phase_name")))
		dn.call("set_time", 18.6)
		_check("dn_sunset_warm", sun.light_color.r > sun.light_color.b + 0.1,
			"%s" % sun.light_color)
		dn.call("set_time", 22.5)
		_check("dn_night_dim", sun.light_energy < 0.4,
			"E=%.2f" % sun.light_energy)
		var bt: Color = sky_mat.get_shader_parameter("back_color_top")
		var lum: float = bt.r * 0.3 + bt.g * 0.6 + bt.b * 0.1
		_check("dn_night_not_black", lum > 0.035 and lum < 0.25,
			"lum=%.3f" % lum)   # ည — မှောင်မည်းလွန်းမဟုတ်
		var ae_n: float = env.get("ambient_light_energy")
		_check("dn_night_ambient", ae_n >= 0.15, "ae=%.2f" % ae_n)
		dn.call("set_time", 13.0)   # နေ့ ပြန် (နောက် tests အတွက်)
		var bt2: Color = sky_mat.get_shader_parameter("back_color_top")
		_check("dn_day_restore", bt2.b > 0.5, "%s" % bt2)
		dn.set("paused", true)
		var tp0: float = dn.get("time_of_day")
		for i in 15:
			await get_tree().physics_frame
		_check("dn_pause_works",
			is_equal_approx(tp0, float(dn.get("time_of_day"))))
		dn.set("paused", false)

	# ၁.၈ — v50.17 — HUD — status အပေါ်ဘယ် / truck money အပေါ်ညာ
	# (top-center = Order Bubble zone အလွတ်) — van_ui.gd = main/VanUI
	var vui: Node = main.get_node_or_null("VanUI")
	var stl: Label = vui.get("_status_label") if vui != null else null
	var tml: Label = vui.get("_truck_money") if vui != null else null
	if stl != null and stl.get_parent() is Control:
		_check("hud_status_left", stl.get_parent().anchor_left < 0.5)
	if tml != null and tml.get_parent() is Control:
		var tmp_: Control = tml.get_parent()
		_check("hud_money_right", tmp_.anchor_left > 0.9
			and tmp_.offset_top >= 80.0)
		if stl != null and stl.get_parent() is Control:
			var r1 := Rect2(stl.get_parent().global_position,
				stl.get_parent().size)
			var r2 := Rect2(tmp_.global_position, tmp_.size)
			_check("hud_no_overlap", not r1.intersects(r2))

	# ၁.၉ — v50.18 — Phase 3 တတိယအပိုင်း — Grab3D Nature props
	var envp: Node3D = main.get_node_or_null("EnvProps")
	_check("env_node", envp != null and envp.get_script() != null)
	if envp != null:
		# v52 — white rock mountains ဖျောက်ပြီး (checklist ①)
		_check("env_mountains_removed", int(envp.get("mountain_count")) == 0,
			"n=%d" % int(envp.get("mountain_count")))
		_check("env_town_veg_clean", int(envp.get("multimesh_total")) == 0,
			"n=%d" % int(envp.get("multimesh_total")))
		_check("env_clearance", bool(envp.get("placement_clearance_ok")))
		var sxs := {}
		var yaws := {}
		var shadow_off := true
		var mm_nodes := 0
		var has_body := false
		for c in envp.get_children():
			if c is MeshInstance3D:
				sxs[snappedf((c as MeshInstance3D).scale.x, 0.1)] = true
				yaws[snappedf((c as MeshInstance3D).rotation.y, 0.1)] = true
				if (c as MeshInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					shadow_off = false
			elif c is MultiMeshInstance3D:
				mm_nodes += 1
				if (c as MultiMeshInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					shadow_off = false
			elif c is StaticBody3D:
				has_body = true
		_check("env_children_clean", envp.get_child_count() == 0,
			"n=%d" % envp.get_child_count())
		_check("env_mm_nodes_clean", mm_nodes == 0, "n=%d" % mm_nodes)
		_check("env_shadow_off", shadow_off)
		_check("env_no_collision", not has_body)
		# လမ်း/spot clearance — prop တိုင်း road (GRID ±9.5) + spot (r14) ကင်း
		var grid2: Array[float] = [-160.0, -80.0, 0.0, 80.0, 160.0]
		var spots2: Array[Vector2] = [Vector2(-76.5, -40.0), Vector2(76.5, 8.0),
			Vector2(140.0, -40.0)]
		var okc := true
		var worst := 999.0
		for p3 in envp.get("prop_positions"):
			var p2 := Vector2(p3.x, p3.z)
			var d_road := 999.0
			for g in grid2:
				d_road = minf(d_road, absf(p2.x - g))
				d_road = minf(d_road, absf(p2.y - g))
			worst = minf(worst, d_road)
			if d_road < 9.5:
				okc = false
			for s in spots2:
				if p2.distance_to(s) < 14.0:
					okc = false
		_check("env_road_clearance", okc, "worst=%.1f" % worst)
		# v51.0 — Phase 5.0 corridors — တောင် လမ်း/တံတား/ဇုန်အသစ်ပေါ် မကျရ
		_check("env_mountain_removed", int(envp.get("mountain_skipped")) == 0,
			"skip=%d" % int(envp.get("mountain_skipped")))

	# ၁.၁၀ — v50.19 — Phase 4 ပထမအပိုင်း — Grab3D Villagers
	var Vill := load("res://scripts/villagers.gd")
	var entries: Array = Vill.call("_entries")
	var vill_n := 0
	var ani_n := 0
	for e in entries:
		if str((e[0] as PackedScene).resource_path).contains("villager"):
			vill_n += 1
		else:
			ani_n += 1
	_check("npc_lib", vill_n >= 8 and ani_n >= 2,
		"v=%d a=%d" % [vill_n, ani_n])
	# customer visual — instantiate လုပ်ရင် villager visual + bubble ခေါင်းပေါ်
	var ccust: CharacterBody3D = (load("res://scenes/customer.tscn")
		as PackedScene).instantiate()
	main.add_child(ccust)
	var vil2: Node3D = ccust.get_node_or_null("Visual/Villager")
	var c_body_ok := true
	var bl := ccust.get_node_or_null("Visual/Body")
	if bl != null:
		c_body_ok = not bl.visible
	var v_h := 0.0
	if vil2 != null:
		var stack2: Array[Node] = [vil2]
		while stack2.size() > 0:
			var n2: Node = stack2.pop_back()
			if n2 is MeshInstance3D and (n2 as MeshInstance3D).mesh != null:
				v_h = (n2 as MeshInstance3D).mesh.get_aabb().size.y
				break
			for c3 in n2.get_children():
				stack2.append(c3)
	var bub: Node3D = ccust.get_node_or_null("OrderBubble")
	_check("npc_customer_visual", vil2 != null and c_body_ok and v_h > 1.0,
		"h=%.2f" % v_h)
	_check("npc_bubble_head", bub != null and bub.position.y > v_h + 0.2,
		"bubble=%.2f head=%.2f" % [bub.position.y if bub != null else 0.0, v_h])
	ccust.queue_free()
	# ambient — node + အရေအတွက် + clearance + shadow OFF + collision ၀
	var anpc: Node3D = main.get_node_or_null("AmbientNPCs")
	_check("npc_ambient_node", anpc != null and anpc.get_script() != null)
	if anpc != null:
		_check("npc_ambient_count", int(anpc.get("npc_count")) >= 10,
			"n=%d" % int(anpc.get("npc_count")))
		_check("npc_ambient_clearance", bool(anpc.get("clearance_ok")))
		var ashadow := true
		var a_stack: Array[Node] = [anpc]
		var a_body := false
		while a_stack.size() > 0:
			var n3: Node = a_stack.pop_back()
			if n3 is StaticBody3D:
				a_body = true
			if n3 is MeshInstance3D and (n3 as MeshInstance3D).cast_shadow != \
					GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				ashadow = false
			for c4 in n3.get_children():
				a_stack.append(c4)
		_check("npc_ambient_shadow_off", ashadow)
		_check("npc_ambient_no_collision", not a_body)
		# လမ်း/spot clearance — ပြန်တွက်စစ် (roads ±10 / spots r14)
		var grid3: Array[float] = [-45.0, 0.0, 45.0]   # v52 loop + connectors
		var spots3: Array[Vector2] = [Vector2(24.75, 32.5),
			Vector2(-27.5, 9.0), Vector2(0.0, -27.5)]
		var okn := true
		for p4 in anpc.get("npc_positions"):
			var p5 := Vector2(p4.x, p4.z)
			for g in grid3:
				if absf(p5.x - g) < 10.0 or absf(p5.y - g) < 10.0:
					okn = false
			for s in spots3:
				if p5.distance_to(s) < 14.0:
					okn = false
		_check("npc_road_clearance", okn)

	# v50.12 — boot = WALK mode — Player မြေပြင်ပေါ် Van ဘေးမှာ
	_check("mode_walk_boot", main.get("mode") == "walk", "mode=%s" % main.get("mode"))
	_check("player_visible_walk", player != null and player.visible
		and player.process_mode == Node.PROCESS_MODE_INHERIT)
	var tui: CanvasLayer = player.get_node("TouchUI") if player != null else null
	player.set("force_touch_ui", true)   # headless — touchscreen မပါသဖြင့် force
	main.call("_set_player_active", true)
	_check("touch_ui_visible_walk", tui != null and tui.visible)
	var van: Node3D = get_tree().get_first_node_in_group("van_rig")
	_check("van_exists", van != null)
	if van == null:
		return print("VAN RUNNER: van missing — abort")
	var body: VehicleBody3D = van.get_node_or_null("Van")
	_check("van_body", body != null)
	var p_van_dist: float = player.global_position.distance_to(body.global_position) if player != null else -1.0
	_check("player_beside_van", p_van_dist > 1.5 and p_van_dist < 4.0, "dist=%.1fm" % p_van_dist)
	_check("van_frozen_walk", body.freeze and not van.get("occupied"))
	var pc: Camera3D = player.get_node_or_null("Camera3D") as Camera3D
	var fc: Camera3D = van.get_node_or_null("FollowCam") as Camera3D
	_check("player_cam_current_walk", pc != null and pc.current and fc != null and not fc.current)

	# ၂ — VanUI mode — drive ခလုတ်များ ဖျောက် + "+ Play" (ကားအနီး — ပေါ်)
	var ui: CanvasLayer = main.get_node_or_null("VanUI")
	_check("ui_exists", ui != null)
	var btn_enter: Button = ui.get("_btn_enter")
	var btn_exit: Button = ui.get("_btn_exit")
	var btn_park: Button = ui.get("_btn_park")
	_check("drive_ctls_hidden_walk", btn_park != null and not btn_park.visible)
	_check("exit_hidden_walk", btn_exit != null and not btn_exit.visible)
	_check("enter_visible_near", btn_enter != null and btn_enter.visible)
	_check("mode_is_walk_ui", ui.get("_mode") == "walk")

	# ၃ — proximity — အဝေးမှာ ဖျောက် / အနီး ပြန်ပေါ်
	player.global_position = Vector3(-60.0, 0.6, -40.0)   # town အတွင်း အဝေး (v52)
	for i in 5:
		await get_tree().physics_frame
	_check("enter_hidden_far", not btn_enter.visible,
		"dist=%.1f" % player.global_position.distance_to(body.global_position))
	player.global_position = body.global_position + body.global_transform.basis.x * 3.0 \
		+ Vector3(0, 0.5, 0)
	for i in 5:
		await get_tree().physics_frame
	_check("enter_visible_back", btn_enter.visible,
		"dist=%.1f" % player.global_position.distance_to(body.global_position))

	# ၄ — enter van → DRIVE
	main.call("enter_van")
	for i in 10:
		await get_tree().physics_frame
	_check("mode_drive", main.get("mode") == "drive")
	_check("player_hidden_drive", not player.visible
		and player.process_mode == Node.PROCESS_MODE_DISABLED)
	_check("player_coll_off", player.collision_layer == 0 and player.collision_mask == 0)
	_check("touch_ui_hidden_drive", tui != null and not tui.visible)
	_check("van_cam_current_drive", fc != null and fc.current and not pc.current)
	_check("van_unfrozen_drive", not body.freeze and van.get("occupied"))
	_check("drive_ctls_shown_drive", btn_park.visible)
	_check("exit_shown_drive", btn_exit.visible)
	_check("enter_hidden_drive", not btn_enter.visible)

	# ၅ — drive forward (touch path — VanUI var အတိအကျ)
	var p0: Vector3 = body.global_position
	van.touch_throttle = 1.0
	for i in 240:
		await get_tree().physics_frame
	van.touch_throttle = 0.0
	var p1: Vector3 = body.global_position
	var moved: float = (p1 - p0).length()
	var spd: float = van.get_speed_kmh()
	_check("van_drives_forward", moved > 10.0, "moved=%.1fm spd=%.1fkm/h" % [moved, spd])
	# ရှေ့ဘီး steering angle စစ်
	var wheels: Array[VehicleWheel3D] = []
	for c in body.get_children():
		if c is VehicleWheel3D:
			wheels.append(c)
	_check("van_wheels_4", wheels.size() == 4, "count=%d" % wheels.size())
	van.touch_steer = 1.0
	for i in 30:
		await get_tree().physics_frame
	var steer_set: float = wheels[0].steering
	_check("van_steering_applies", absf(steer_set) > 0.2, "steer=%.2f" % steer_set)
	var yaw0: float = body.global_rotation.y
	for i in 180:
		await get_tree().physics_frame
	van.touch_steer = 0.0
	var dyaw: float = absf(body.global_rotation.y - yaw0)
	_check("van_turns", dyaw > 0.15, "dyaw=%.2f" % dyaw)
	for i in 150:
		await get_tree().physics_frame
	_check("van_stops", van.get_speed_kmh() < 2.0, "spd=%.1f" % van.get_speed_kmh())

	# ၆ — parking — Spot_Market (24.75, 32.5) တိုက်ရိုက် (v52)
	body.global_position = Vector3(24.75, 0.4, 32.5)
	body.global_rotation = Vector3(0, PI, 0)   # လမ်းအတိုင်း
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	for i in 40:
		await get_tree().physics_frame
	var spot: Node3D = van.near_spot()
	_check("park_detect", spot != null, "spot=%s" % (spot.name if spot != null else "-"))
	van.set_parked(true)
	for i in 10:
		await get_tree().physics_frame
	_check("park_freeze", van.parked and body.freeze)
	_check("park_button_text", btn_park.text == "GO", "text=%s" % btn_park.text)
	van.set_parked(false)
	for i in 10:
		await get_tree().physics_frame
	_check("unpark", not van.parked and not body.freeze)

	# ၇ — exit van → WALK (မြေပြင်ပေါ် ကားဘေး ပြန်နေရာချ + joystick ပြန်ပေါ်)
	main.call("exit_van")
	for i in 20:
		await get_tree().physics_frame
	_check("mode_walk_exit", main.get("mode") == "walk")
	_check("player_visible_exit", player.visible
		and player.process_mode == Node.PROCESS_MODE_INHERIT)
	_check("player_coll_restored", player.collision_layer == 1 and player.collision_mask == 1)
	var dist_exit: float = player.global_position.distance_to(body.global_position)
	_check("player_beside_van_exit", dist_exit > 1.5 and dist_exit < 4.5, "dist=%.1fm" % dist_exit)
	var on_floor := player.is_on_floor()
	_check("player_on_ground", on_floor or player.global_position.y < 2.0,
		"y=%.2f floor=%s" % [player.global_position.y, on_floor])
	_check("touch_ui_back_exit", tui != null and tui.visible)
	_check("player_cam_back_exit", pc.current and not fc.current)
	_check("van_frozen_exit", body.freeze and not van.get("occupied"))
	_check("van_stopped_exit", van.get_speed_kmh() < 0.5)
	_check("drive_ctls_hidden_exit", not btn_park.visible)
	_check("exit_hidden_exit", not btn_exit.visible)
	_check("enter_back_exit", btn_enter.visible, "dist=%.1fm" % dist_exit)

	# ၈ — walk mode drive lockout — ခလုတ်နှိပ်စေကာမူ Van မသွားရ
	var p2: Vector3 = body.global_position
	van.touch_throttle = 1.0
	for i in 90:
		await get_tree().physics_frame
	van.touch_throttle = 0.0
	var lockout_moved: float = (body.global_position - p2).length()
	_check("walk_drive_lockout", lockout_moved < 0.5, "moved=%.2fm" % lockout_moved)

	# ၉ — ပြန်တက် → မောင်းရ — ပြန်ဆင်း
	main.call("enter_van")
	for i in 10:
		await get_tree().physics_frame
	var p3: Vector3 = body.global_position
	van.touch_throttle = 1.0
	for i in 60:
		await get_tree().physics_frame
	van.touch_throttle = 0.0
	var re_moved: float = (body.global_position - p3).length()
	_check("reenter_drive_works", main.get("mode") == "drive" and re_moved > 2.0,
		"moved=%.1fm" % re_moved)
	main.call("exit_van")
	for i in 10:
		await get_tree().physics_frame
	_check("final_exit_walk", main.get("mode") == "walk" and body.freeze)

	# ================= v50.15 — Phase 2 Food Truck Park Mode =================
	# ၁၀ — open_truck guard — parked မဟုတ်ခင် ဖွင့်လျှင် ငြင်းရမည်
	main.call("enter_van")
	for i in 10:
		await get_tree().physics_frame
	main.call("open_truck")   # guard — parked မဟုတ်သဖြင့် mode drive ဆက်နေမည်
	for i in 10:
		await get_tree().physics_frame
	_check("truck_guard_not_parked", main.get("mode") == "drive", "mode=%s" % main.get("mode"))

	# ၁၁ — Spot_Market ပေါ် ရပ် → PARK → Open Truck (v52)
	body.global_position = Vector3(24.75, 0.4, 32.5)
	body.global_rotation = Vector3(0, PI, 0)
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	for i in 40:
		await get_tree().physics_frame
	van.set_parked(true)
	for i in 10:
		await get_tree().physics_frame
	main.call("open_truck")
	for i in 20:
		await get_tree().physics_frame
	_check("mode_truck", main.get("mode") == "truck", "mode=%s" % main.get("mode"))
	var svc: Node3D = main.get_node_or_null("TruckService")
	_check("truck_service_exists", svc != null)
	_check("truck_stove_ready", svc != null and svc.get_node_or_null("Kitchen/TruckStove") != null)
	_check("truck_hatch_ready", svc != null and svc.get_node_or_null("Hatch/Counter") != null)
	_check("truck_queue_ready", svc != null and svc.get_node_or_null("Queue/Q0") != null)
	_check("truck_open_hook", van.get("truck_open") == true)
	_check("truck_player_active", player != null and player.visible
		and player.collision_layer == 1 and player.collision_mask == 1)
	_check("van_still_parked", van.parked and body.freeze)
	_check("drive_ctls_hidden_truck", not btn_park.visible)
	var btn_open: Button = ui.get("_btn_open")
	var btn_close: Button = ui.get("_btn_close")
	_check("open_btn_hidden_truck", btn_open != null and not btn_open.visible)
	_check("close_btn_shown_truck", btn_close != null and btn_close.visible)
	var mult: float = float(spot.get_meta("mult", 1.0))
	_check("spot_mult_meta", absf(mult - 1.2) < 0.01, "mult=%.1f" % mult)
	_check("truck_mult_matches", svc.get("mult") != null and float(svc.get("mult")) == mult)
	var eco: Node = main.get_node_or_null("Economy")
	_check("economy_exists", eco != null)

	# ၁၂ — queue spawn + straight-line လမ်းလျှောက် + order
	var cust = svc.call("spawn_customer")
	_check("truck_customer_spawn", cust != null)
	if cust != null:
		_check("truck_customer_queue_mode", cust.get("queue_mode") == true)
		_check("truck_customer_manager_duck", cust.get("manager") == svc)
		svc.call("spawn_customer")   # slot 1 + 2 — တပြိုင်နက် ၃ ယောက်
		svc.call("spawn_customer")
		var grp_count: int = 0
		for c in get_tree().get_nodes_in_group("customer"):
			if is_instance_valid(c):
				grp_count += 1
		_check("truck_customers_3", grp_count == 3, "count=%d" % grp_count)
		var q0: Vector3 = svc.get_node("Queue/Q0").global_position
		var arrived := false
		for i in 480:
			await get_tree().physics_frame
			if is_instance_valid(cust) and cust.global_position.distance_to(q0) < 0.3:
				arrived = true
				break
		_check("truck_customer_arrives", arrived,
			"dist=%.2f" % (cust.global_position.distance_to(q0) if is_instance_valid(cust) else -1.0))
		var dish_ok := false
		for i in 120:
			await get_tree().physics_frame
			if is_instance_valid(cust) and int(cust.get("state")) == 2:
				dish_ok = true
				break
		_check("truck_customer_orders", dish_ok)
		var req: Dictionary = cust.get("requested_dish")
		_check("truck_order_not_coffee", str(req.get("id", "")) != "coffee",
			"dish=%s" % str(req.get("id", "")))

		# ၁၃ — cook flow — stove (truck kitchen) menu_hint → interact_empty → dish
		var stove: Node3D = svc.get_node("Kitchen/TruckStove")
		_check("truck_stove_menu_hint", stove.call("menu_hint") == "Cook Order",
			"hint=%s" % str(stove.call("menu_hint")))
		_check("truck_stove_start", stove.call("interact_empty") == true)
		var dish = null
		for i in 420:
			await get_tree().physics_frame
			for d in get_tree().get_nodes_in_group("dish"):
				dish = d
				break
			if dish != null:
				break
		_check("truck_dish_cooked", dish != null)
		var m0: int = int(eco.get("money"))
		if dish != null:
			_check("truck_serve_accept", cust.call("receive_item", dish) == true)
			_check("truck_customer_eating", int(cust.get("state")) == 3)
		# eat_time 6s → ငွေ (spot multiplier ပါ) → ထွက် (spawn အဝေးမှ ပြန်လမ်းလျှောက်
		# ~6s ပါသဖြင့် window ၁၅s)
		var paid := false
		var left := false
		for i in 900:
			await get_tree().physics_frame
			if not paid and int(eco.get("money")) != m0:
				paid = true   # စားပြီး ငွေ ရောက်ပြီ
			if not is_instance_valid(cust) or cust.is_queued_for_deletion():
				left = true
				break
		_check("truck_money_paid", paid)
		_check("truck_customer_paid_left", left)
		var m1: int = int(eco.get("money"))
		var expected: int = int(round(float(req.get("price", 0)) * mult))
		_check("truck_money_multiplier", m1 - m0 == expected,
			"+%d (expected %d = %d×%.1f)" % [m1 - m0, expected, int(req.get("price", 0)), mult])

	# ၁၄ — close truck → DRIVE ပြန် — ဖောက်သည်/service သန့်ရှင်း + မောင်းရ
	main.call("close_truck")
	for i in 25:
		await get_tree().physics_frame
	_check("mode_drive_after_close", main.get("mode") == "drive")
	_check("truck_service_freed", main.get_node_or_null("TruckService") == null)
	_check("truck_closed_hook", van.get("truck_open") == false)
	_check("truck_customers_cleared", get_tree().get_nodes_in_group("customer").is_empty(),
		"left=%d" % get_tree().get_nodes_in_group("customer").size())
	_check("van_drivable_after_close", not body.freeze and van.get("occupied"))
	_check("drive_ctls_back", btn_park.visible)
	var p4: Vector3 = body.global_position
	van.touch_throttle = 1.0
	for i in 60:
		await get_tree().physics_frame
	van.touch_throttle = 0.0
	_check("drive_after_close_moves", (body.global_position - p4).length() > 2.0,
		"moved=%.1fm" % (body.global_position - p4).length())

	# ================= v51.0 — Phase 5.0 မြို့သုံးမြို့ မြေပုံ skeleton =================
	# ၁၅ — world skeleton — zones / roads / bridges / water / walls / spots / signs
	var world: Node3D = main.get_node_or_null("VanWorld")
	_check("world_node", world != null and world.get_script() != null)
	_check("world_ground_ext", world != null and float(world.get("ground_ext")) >= 2400.0,
		"ext=%.0f" % (float(world.get("ground_ext")) if world != null else 0.0))
	_check("t2_roads", world != null and world.get_node_or_null("T2Roads") != null)
	_check("t3_roads", world != null and world.get_node("T3Roads").get_child_count() >= 9,
		"n=%d" % (world.get_node("T3Roads").get_child_count() if world != null else -1))
	_check("bridge_wood_deck", world != null
		and world.get_node_or_null("BridgeWood/Deck") != null)
	_check("bridge_river0", world != null
		and world.get_node_or_null("BridgeRiver0/Deck") != null
		and world.get_node_or_null("BridgeRiver0/RampW") != null
		and world.get_node_or_null("BridgeRiver0/RampE") != null)
	_check("bridge_river1", world != null
		and world.get_node_or_null("BridgeRiver1/Deck") != null
		and world.get_node_or_null("BridgeRiver1/RampW") != null)
	_check("water_zones", world != null
		and world.get_node_or_null("WaterZones/WaterLake") != null
		and world.get_node_or_null("WaterZones/WaterRiver") != null
		and world.get_node_or_null("WaterZones/WaterSea") != null
		and world.get_node_or_null("WaterZones/WaterStream") != null)
	_check("water_reset_areas", world != null and int(world.get("reset_area_count")) == 4,
		"n=%d" % (int(world.get("reset_area_count")) if world != null else -1))
	_check("boundary_walls_4", world != null and int(world.get("boundary_count")) == 4)
	var walls: Node3D = world.get_node_or_null("BoundaryWalls") if world != null else null
	var wall_layer_ok := false
	var wall_ray_ok := false
	if walls != null and walls.get_child_count() == 4:
		var w0 := walls.get_child(0) as StaticBody3D
		wall_layer_ok = w0 != null and (w0.collision_layer & 2) != 0
		var wq := PhysicsRayQueryParameters3D.create(Vector3(1300, 6, 0), Vector3(1400, 6, 0))
		var whit := get_world_3d().direct_space_state.intersect_ray(wq)
		wall_ray_ok = whit.has("position") and whit.position.x > 1350.0 \
			and whit.position.x < 1366.0
	_check("boundary_layer_dedicated", wall_layer_ok)
	_check("boundary_ray_blocks", wall_ray_ok)
	_check("world_signs", world != null and int(world.get("sign_count")) >= 3,
		"n=%d" % (int(world.get("sign_count")) if world != null else -1))
	_check("world_dashes_mm", world != null and world.get_node_or_null("WorldDashes") != null)
	# world mesh အားလုံး shadow OFF (mobile စည်းမျဉ်း ဆက်လက်လိုက်နာ)
	var wshadow := true
	if world != null:
		var wstack: Array[Node] = [world]
		while wstack.size() > 0:
			var wn: Node = wstack.pop_back()
			if wn is MeshInstance3D and (wn as MeshInstance3D).cast_shadow != \
					GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				wshadow = false
			if wn is MultiMeshInstance3D and (wn as MultiMeshInstance3D).cast_shadow != \
					GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				wshadow = false
			for wc in wn.get_children():
				wstack.append(wc)
	_check("world_shadow_off", wshadow)
	# parking spots — ၅ နေရာ + meta (×1.5 / ×2.0 / ×3.0)
	var spots_all := get_tree().get_nodes_in_group("van_parking_spot")
	_check("parking_spots_5", spots_all.size() == 5, "n=%d" % spots_all.size())
	var spot_ov: Node3D = null
	var spot_cc: Node3D = null
	for s6 in spots_all:
		if s6.get_parent() != null and s6.get_parent().name == "Spot_Overlook":
			spot_ov = s6
		elif s6.get_parent() != null and s6.get_parent().name == "Spot_CityCenter":
			spot_cc = s6
	_check("spot_overlook_meta", spot_ov != null
		and str(spot_ov.get_meta("title")) == "Forest Overlook"
		and absf(float(spot_ov.get_meta("mult", 1.0)) - 2.0) < 0.01)
	_check("spot_citycenter_meta", spot_cc != null
		and str(spot_cc.get_meta("title")) == "City Center Plaza"
		and absf(float(spot_cc.get_meta("mult", 1.0)) - 3.0) < 0.01)
	_check("van_respawn_api", van != null and van.has_method("respawn_at"))

	# ၁၆ — height sampling — လမ်း→တံတား→လမ်း y transition ချောမွေ့
	# မြစ်ကူးတံတား (z=0) — ramp 0→1.2 (32m) — step < 0.35 + gap မရှိ
	var max_step := 0.0
	var prev_y := _ray_y(352.0, 0.0)
	var deck_seen := false
	var n_gap := 0
	var xs2 := 352.0
	while xs2 <= 520.0:
		var yv := _ray_y(xs2, 0.0)
		if yv < -50.0:
			n_gap += 1
		else:
			max_step = maxf(max_step, absf(yv - prev_y))
			if xs2 > 412.0 and xs2 < 470.0 and absf(yv - 1.2) < 0.2:
				deck_seen = true
			prev_y = yv
		xs2 += 4.0
	_check("river_bridge_no_gap", n_gap == 0, "gaps=%d" % n_gap)
	_check("river_bridge_ramp_smooth", max_step < 0.35, "max_step=%.2f" % max_step)
	_check("river_bridge_deck_h", deck_seen)
	var end_w := _ray_y(348.0, 0.0)
	var end_e := _ray_y(524.0, 0.0)
	_check("river_bridge_ends_flat", absf(end_w) < 0.2 and absf(end_e) < 0.2,
		"w=%.2f e=%.2f" % [end_w, end_e])
	# သစ်သားတံတား (x=−60, z −470..−530) — ramp 0→0.9 (12m)
	var wmax := 0.0
	var wprev := _ray_y(-60.0, -470.0)
	var wdeck := false
	var zq := -470.0
	while zq >= -530.0:
		var wy := _ray_y(-60.0, zq)
		wmax = maxf(wmax, absf(wy - wprev))
		if zq > -506.0 and zq < -494.0 and absf(wy - 0.9) < 0.25:
			wdeck = true
		wprev = wy
		zq -= 2.0
	_check("wood_bridge_smooth", wmax < 0.3, "max_step=%.2f" % wmax)
	_check("wood_bridge_deck_h", wdeck)

	# ၁၇ — Water Reset — Lake center ထဲ ထည့် → လမ်း anchor ပေါ် ပြန်တင်
	main.call("enter_van")   # occupied သေချာ (drive mode ဖြစ်နေပြီးလျှင် no-op)
	for i in 10:
		await get_tree().physics_frame
	body.global_position = Vector3(-190, 0.6, -700)
	body.global_rotation = Vector3(0, 0, 0)
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	var respawned := false
	for i in 150:
		await get_tree().physics_frame
		if body.global_position.distance_to(Vector3(-60, 0.5, -606)) < 12.0:
			respawned = true
			break
	_check("water_reset_respawn", respawned, "pos=%s" % str(body.global_position))

	# ၁၈ — Zone HUD — van ကို Town 3 ဗဟို ရွှေ့ → zone label "Town 3" ပြ
	body.global_position = Vector3(700, 0.5, 40)
	body.global_rotation = Vector3(0, 0, 0)
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	for i in 30:
		await get_tree().physics_frame
	var zlbl: Label = vui.get("_zone_label") if vui != null else null
	_check("hud_zone_label", zlbl != null and zlbl.text.contains("Town 3"),
		"text=%s" % (zlbl.text if zlbl != null else "-"))

	# ၁၉ — တံတား ကားနဲ့ ဖြတ်မောင်း — Town1 → မြစ်ကူးတံတား → Town 3
	# (ramp/deck ပေါ် ချောမွေ့ — water reset မထိ — x > 505 ရောက်ရမည်)
	body.global_position = Vector3(320, 0.4, 0)
	body.global_rotation = Vector3(0, PI * 0.5, 0)   # +X (အရှေ့) မျက်နှာမူ
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	van.touch_throttle = 1.0
	var crossed := false
	var reset_happened := false
	var prev_x := body.global_position.x
	var min_deck_y := 9.9   # deck (x 408..472) ပေါ် body origin — ≈1.2 ရှိရမည်
	for i in 1400:
		await get_tree().physics_frame
		if body.global_position.x < prev_x - 10.0:
			reset_happened = true   # water respawn — နောက်ပြန် ခုန်သွား
		prev_x = body.global_position.x
		if body.global_position.x > 408.0 and body.global_position.x < 472.0:
			min_deck_y = minf(min_deck_y, body.global_position.y)
		if body.global_position.x > 505.0:
			crossed = true
			break
	van.touch_throttle = 0.0
	_check("bridge_drive_crossed", crossed, "x=%.1f" % body.global_position.x)
	_check("bridge_drive_no_water_reset", crossed and not reset_happened,
		"reset=%s" % str(reset_happened))
	_check("bridge_drive_stable_y", crossed and min_deck_y > 0.85
		and body.global_position.y < 2.5,
		"deck_y=%.2f y=%.2f" % [min_deck_y, body.global_position.y])

	# ================= v51.1 — Phase 5.1 Town 1 Cozy Plaza =================
	# ၂၀ — GLB building replacement + props + clearance (±10 / r15)
	var vc: Node3D = main.get_node_or_null("VanCity")
	_check("cozy_node", vc != null and vc.has_method("cozy_glb_count"))
	var blds2: Node3D = vc.get_node_or_null("Buildings") if vc != null else null
	var bldg_cnt := 0
	var bldg_box := 0
	var bldg_coll := 0
	var tri_total := 0
	var shadow_ok2 := true
	var bldg_rects: Array = []
	if blds2 != null:
		for blk2 in blds2.get_children():
			for bg2 in blk2.get_children():
				if bg2.name.begins_with("BldgGLB_"):
					bldg_cnt += 1
					tri_total += int(bg2.get_meta("tris", 0))
					if bg2.get_meta("has_coll", false):
						bldg_coll += 1
					var fp2: Vector2 = bg2.get_meta("footprint")
					var sw2 := absf(sin(bg2.rotation.y)) > 0.7
					var fx2: float = fp2.y if sw2 else fp2.x
					var fz2: float = fp2.x if sw2 else fp2.y
					var px2: Vector3 = bg2.global_position
					bldg_rects.append([px2.x - fx2 * 0.5, px2.x + fx2 * 0.5,
						px2.z - fz2 * 0.5, px2.z + fz2 * 0.5])
					var st2: Array[Node] = [bg2]
					while st2.size() > 0:
						var sn2: Node = st2.pop_back()
						if sn2 is MeshInstance3D and (sn2 as MeshInstance3D).cast_shadow != \
								GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
							shadow_ok2 = false
						for sc2 in sn2.get_children():
							st2.append(sc2)
				elif bg2.name.begins_with("Bldg_"):
					bldg_box += 1
	_check("clean_no_buildings", blds2 == null and bldg_cnt == 0
		and bldg_box == 0, "glb=%d box=%d" % [bldg_cnt, bldg_box])
	_check("clean_no_props_detail", vc.get_node_or_null("Props") == null
		and vc.get_node_or_null("GroundDetail") == null)
	_check("clean_no_skyline", vc.find_children("Skyline", "Node3D",
		true, false).size() == 0)
	var zn53: Node3D = vc.get_node_or_null("Zones") if vc != null else null
	var zone_tris := 0
	if zn53 != null:
		var st5: Array[Node] = [zn53]
		while st5.size() > 0:
			var nd5: Node = st5.pop_back()
			if nd5 is Node3D and nd5.has_meta("tris"):
				zone_tris += int(nd5.get_meta("tris"))
			for c5 in nd5.get_children():
				st5.append(c5)
	tri_total += zone_tris
	_check("tri_budget_v53", tri_total < 720000,
		"tris=%d" % tri_total)   # v53.3 — cozy SE corner grab3d light ~47k အပါ
	var plaza2: Node3D = vc.get_node_or_null("PlazaBlock") if vc != null else null
	var lantern_n := 0
	var planter_n := 0
	var stall_n := 0
	var fountain_ok := false
	var plaza_coll_bad := false
	if plaza2 != null:
		for pc3 in plaza2.get_children():
			if pc3.name.begins_with("Lantern_"):
				lantern_n += 1
			elif pc3.name.begins_with("Planter"):
				planter_n += 1
			elif pc3.name.begins_with("Stall_"):
				stall_n += 1
			elif pc3.name == "FountainGLB":
				fountain_ok = true
			if pc3.name.begins_with("Lantern_") or pc3.name.begins_with("Planter") \
					or pc3.name.begins_with("Stall_"):
				if pc3.find_children("*", "StaticBody3D", true, false).size() > 0:
					plaza_coll_bad = true
	_check("old_park_plaza_removed", plaza2 == null
		and vc.get_node_or_null("ParkBlock") == null)
	var park2: Node3D = vc.get_node_or_null("ParkBlock") if vc != null else null
	var fence_n := 0
	var fence_coll := 0
	var park_planter := 0
	if park2 != null:
		for pk2 in park2.get_children():
			if pk2.name.begins_with("Fence_"):
				fence_n += 1
				if pk2.find_children("*", "StaticBody3D", true, false).size() > 0:
					fence_coll += 1
			elif pk2.name.begins_with("PlanterP"):
				park_planter += 1
	# clearance — လမ်း corridor ±10 (GLB building collider rect အားလုံး)
	var city_grid := [ -160.0, -80.0, 0.0, 80.0, 160.0 ]   # van_city.gd GRID
	var road_clear2 := true
	for rr2 in bldg_rects:
		for g8 in city_grid:
			if rr2[0] < float(g8) + 10.0 and rr2[1] > float(g8) - 10.0:
				road_clear2 = false
			if rr2[2] < float(g8) + 10.0 and rr2[3] > float(g8) - 10.0:
				road_clear2 = false
	_check("cozy_clearance_roads", road_clear2, "n=%d" % bldg_rects.size())
	# clearance — parking spot r15 (rect → spot center အနီးဆုံး အကွာ)
	var spot_ok2 := true
	var spots_grp := get_tree().get_nodes_in_group("van_parking_spot")
	for rr3 in bldg_rects:
		for sp2 in spots_grp:
			var spc: Vector3 = (sp2 as Node3D).global_position
			var dx2: float = maxf(rr3[0] - spc.x, spc.x - rr3[1])
			dx2 = maxf(dx2, 0.0)
			var dz2: float = maxf(rr3[2] - spc.z, spc.z - rr3[3])
			dz2 = maxf(dz2, 0.0)
			if Vector2(dx2, dz2).length() < 15.0:
				spot_ok2 = false
	_check("cozy_clearance_spots", spot_ok2, "spots=%d" % spots_grp.size())

	# --- v51.2 polish — Plaza ကွက်လပ်ဖြည့် + GroundDetail decor ---
	var gdn: Node3D = vc.get_node_or_null("GroundDetail") if vc != null else null
	var gd_n: int = gdn.get_child_count() if gdn != null else 0
	var stall_real := 0
	var bench_n := 0
	var planterf := 0
	var polish_coll_bad := false
	if plaza2 != null:
		for pc4 in plaza2.get_children():
			if pc4.name.begins_with("Stall_Real"):
				stall_real += 1
			elif pc4.name.begins_with("Bench_"):
				bench_n += 1
			elif pc4.name.begins_with("PlanterF"):
				planterf += 1
			if pc4.name.begins_with("Stall_Real") or pc4.name.begins_with("Bench_") \
					or pc4.name.begins_with("PlanterF") \
					or pc4.name.begins_with("PlazaTree_"):
				if pc4.find_children("*", "StaticBody3D", true, false).size() > 0:
					polish_coll_bad = true
	_check("plaza_polish_clean", stall_real == 0 and bench_n == 0
		and planterf == 0)
	var gd_coll_bad := false
	if gdn != null:
		for gc in gdn.get_children():
			if gc.find_children("*", "StaticBody3D", true, false).size() > 0:
				gd_coll_bad = true
	_check("ground_detail_removed", gdn == null, "n=%d" % gd_n)
	var house_n53 := 0
	var shop_n53 := 0
	var stall_n53 := 0
	var light_n53 := 0
	if zn53 != null:
		var st6: Array[Node] = [zn53]
		while st6.size() > 0:
			var nd6: Node = st6.pop_back()
			if nd6.name.begins_with("House_"):
				house_n53 += 1
			elif nd6.name.begins_with("Shop_"):
				shop_n53 += 1
			elif nd6.name.begins_with("StallM_") or nd6.name.begins_with("CartM_"):
				stall_n53 += 1
			elif nd6.name.begins_with("LightS_") or nd6.name.begins_with("Lantern_"):
				light_n53 += 1
			for c6 in nd6.get_children():
				st6.append(c6)
	_check("zones_v53", zn53 != null and zn53.get_child_count() >= 6,
		"n=%d" % (zn53.get_child_count() if zn53 != null else -1))
	var fg53: Node3D = vc.get_node_or_null("Zones/FountainGLB") \
		if vc != null else null
	var fg_tris := int(fg53.get_meta("tris", 0)) if fg53 != null else -1
	var fg_p: Vector3 = fg53.position if fg53 != null else Vector3(99, 0, 99)
	_check("fountain_glb", fg_tris >= 15000 and absf(fg_p.x) < 0.1
		and absf(fg_p.z) < 0.1,
		"tris=%d p=(%.1f,%.1f)" % [fg_tris, fg_p.x, fg_p.z])
	_check("houses_8", house_n53 == 8, "n=%d" % house_n53)
	_check("shops_2", shop_n53 == 2, "n=%d" % shop_n53)
	var cz_n53 := 0
	if zn53 != null:
		var st7: Array[Node] = [zn53]
		while st7.size() > 0:
			var nd7: Node = st7.pop_back()
			if nd7.name.begins_with("Cz"):
				cz_n53 += 1
			for c7 in nd7.get_children():
				st7.append(c7)
	_check("cozy_market_10", cz_n53 == 10, "n=%d" % cz_n53)   # v53.3 grab3d cozy
	var hz_n53 := 0
	if zn53 != null:
		var st8: Array[Node] = [zn53]
		while st8.size() > 0:
			var nd8: Node = st8.pop_back()
			if nd8.name.begins_with("Hz"):
				hz_n53 += 1
			for c8 in nd8.get_children():
				st8.append(c8)
	_check("cozy_plots_14", hz_n53 == 14, "n=%d" % hz_n53)   # v53.4 plot fill
	var sc_n53 := 0
	if zn53 != null:
		var st9: Array[Node] = [zn53]
		while st9.size() > 0:
			var nd9: Node = st9.pop_back()
			if nd9.name.begins_with("Sc_"):
				sc_n53 += 1
			for c9 in nd9.get_children():
				st9.append(c9)
	_check("scatter_mm_6", sc_n53 >= 6, "n=%d" % sc_n53)   # v54_B.2
	var hill_ok := false
	var path_n := 0
	if zn53 != null:
		var hill_mesh: Node = zn53.find_child("HillMesh", true, false)
		hill_ok = hill_mesh != null and hill_mesh.has_meta("tris") \
			and int(hill_mesh.get_meta("tris")) >= 12000
		for nm2 in ["PathS", "PathW"]:
			if zn53.find_child(nm2, true, false) != null:
				path_n += 1
	_check("hills_mesh", hill_ok, "tris-ok=%s" % hill_ok)   # v54_C
	_check("dirt_paths_2", path_n == 2, "n=%d" % path_n)   # v54_C
	var hex_n := 0
	var pf_n := 0
	if zn53 != null:
		var st10: Array[Node] = [zn53]
		while st10.size() > 0:
			var nd10: Node = st10.pop_back()
			if nd10.name.begins_with("Hex_"):
				hex_n += 1
			elif nd10.name.begins_with("Pf_"):
				pf_n += 1
			for c10 in nd10.get_children():
				st10.append(c10)
	_check("hex_plaza_2", hex_n >= 2, "n=%d" % hex_n)   # v54_D
	_check("picket_fence_4", pf_n >= 4, "n=%d" % pf_n)   # v54_D
	var mo_n := 0
	var yp_n := 0
	var soil_n := 0
	if zn53 != null:
		var st11: Array[Node] = [zn53]
		while st11.size() > 0:
			var nd11: Node = st11.pop_back()
			if nd11.name.begins_with("Mo_"):
				mo_n += 1
			elif nd11.name.begins_with("Yp_"):
				yp_n += 1
			elif nd11.name.begins_with("Gd_"):
				soil_n += 1
			for c11 in nd11.get_children():
				st11.append(c11)
	_check("lawn_mottle_4", mo_n == 4, "n=%d" % mo_n)   # v54_E
	_check("yard_paths_8", yp_n == 8, "n=%d" % yp_n)   # v54_E
	_check("soil_beds_6", soil_n == 6, "n=%d" % soil_n)   # v54_E
	_check("street_lights_6", light_n53 == 6, "n=%d" % light_n53)
	var cozy_total: int = vc.call("cozy_glb_count") if vc != null else 0
	_check("cozy_glb_swapped", cozy_total >= 1,
		"n=%d" % cozy_total)   # v52.1 — RAModel

	# ================= v52 — perimeter wall ±70 + gates =================
	var t1w_nodes := get_tree().get_nodes_in_group("town_wall")
	var t1w_seg := 0
	var t1w_layer := true
	for t1wn in t1w_nodes:
		if t1wn is StaticBody3D:
			t1w_seg += 1
			if (t1wn as StaticBody3D).collision_layer & 2 == 0:
				t1w_layer = false
	_check("town_wall_bodies", t1w_seg == 6 and t1w_layer,
		"seg=%d" % t1w_seg)
	var t1w_r70 := true
	for t1wn3 in t1w_nodes:
		var t1wp: Vector3 = (t1wn3 as Node3D).global_position
		if absf(t1wp.x) > 71.6 or absf(t1wp.z) > 71.6:
			t1w_r70 = false
	_check("town_wall_radius70", t1w_r70)
	var t1w_root: Node3D = vc.get_node_or_null("TownWall") \
		if vc != null else null
	_check("town_wall_nodes", t1w_root != null
		and t1w_root.get_child_count() >= 16,
		"n=%d" % (t1w_root.get_child_count() if t1w_root != null else -1))
	var t1w_sp := get_world_3d().direct_space_state
	var t1w_qn := PhysicsRayQueryParameters3D.create(Vector3(-85, 1.5, 20),
		Vector3(-55, 1.5, 20), 1 | 2)
	_check("gate_west_open", t1w_sp.intersect_ray(t1w_qn).is_empty())
	var t1w_qe := PhysicsRayQueryParameters3D.create(Vector3(85, 1.5, -20),
		Vector3(55, 1.5, -20), 1 | 2)
	_check("gate_east_open", t1w_sp.intersect_ray(t1w_qe).is_empty())
	var t1w_qn2 := PhysicsRayQueryParameters3D.create(
		Vector3(-30, 1.5, -74), Vector3(-30, 1.5, -66), 1 | 2)
	var t1w_hn := t1w_sp.intersect_ray(t1w_qn2)
	_check("wall_solid_north", not t1w_hn.is_empty()
		and t1w_hn["collider"].is_in_group("town_wall"))
	var t1w_qe2 := PhysicsRayQueryParameters3D.create(
		Vector3(30, 1.5, 66), Vector3(30, 1.5, 74), 1 | 2)
	var t1w_he := t1w_sp.intersect_ray(t1w_qe2)
	_check("wall_solid_south", not t1w_he.is_empty()
		and t1w_he["collider"].is_in_group("town_wall"))
	_check("gate_labels", t1w_root != null
		and t1w_root.get_node_or_null("GateLabelW") != null
		and t1w_root.get_node_or_null("GateLabelE") != null)
	_check("t3_link_roads",
		world.get_node_or_null("T3Roads/EastRoadW") != null
		and world.get_node_or_null("T3Roads/NE_Gap") != null)

	# ================= v52 — compact town structure =================
	var g52: Node3D = vc.get_node_or_null("Ground") \
		if vc != null else null
	_check("town_ground_140", g52 != null
		and g52.get_node_or_null("InnerGrass") != null
		and g52.get_node_or_null("OuterGrass") != null
		and g52.get_node_or_null("TownFloor") != null)
	var r52: Node3D = vc.get_node_or_null("Roads2") \
		if vc != null else null
	var ra52: Node3D = r52.get_node_or_null("Roundabout") \
		if r52 != null else null
	_check("roundabout_30m", ra52 != null and ra52.get_child_count() == 3,
		"n=%d" % (ra52.get_child_count() if ra52 != null else -1))   # v53.1 flat
	var lp52: Node3D = r52.get_node_or_null("LoopRoad") \
		if r52 != null else null
	_check("outer_loop_8", lp52 != null and lp52.get_child_count() == 8,
		"n=%d" % (lp52.get_child_count() if lp52 != null else -1))   # v53.1 flat corners
	var arcs53 := 0
	if lp52 != null:
		for a53 in lp52.get_children():
			if a53.get_meta("arc", false):
				arcs53 += 1
	_check("corner_arcs_4", arcs53 == 4, "n=%d" % arcs53)   # v53.2 arc sectors
	var cc52: Node3D = r52.get_node_or_null("Connectors") \
		if r52 != null else null
	_check("connectors_4", cc52 != null and cc52.get_child_count() == 4)
	var ex52: Node3D = r52.get_node_or_null("ExitRoads") \
		if r52 != null else null
	_check("exit_roads_6", ex52 != null and ex52.get_child_count() == 6,
		"n=%d" % (ex52.get_child_count() if ex52 != null else -1))
	var cw52: Node3D = r52.get_node_or_null("Crosswalks") \
		if r52 != null else null
	_check("crosswalks_48", cw52 != null and cw52.get_child_count() == 48,
		"n=%d" % (cw52.get_child_count() if cw52 != null else -1))   # 8 cw × 6 — v53.1 flat RA ပြန်
	var sp_mk: Node3D = null
	for s52 in get_tree().get_nodes_in_group("van_parking_spot"):
		if s52.get_parent() != null and s52.get_parent().name == "Spot_Market":
			sp_mk = s52
	_check("spot_market_meta", sp_mk != null
		and absf(float(sp_mk.get_meta("mult", 1.0)) - 1.2) < 0.01)

	print("VAN RUNNER RESULT: ", "ALL PASS" if _fails == 0 else "%d FAIL" % _fails)
	get_tree().quit(0 if _fails == 0 else 1)
