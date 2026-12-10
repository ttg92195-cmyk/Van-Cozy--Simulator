# ==============================================================
# Van Mode bootstrap — Phase 1 (Restaurant hidden → မြို့ထဲ Van မောင်း)
# main.tscn မှာ static hide ဖြင့် ဖျောက်ထားသည် (visible=false + process_mode
# = PROCESS_MODE_DISABLED) — ဤ script က ထပ်ဆောင်း လုပ်သည် —
#   ၁. hidden subtree ထဲ CSG/StaticBody collision များ ပိတ် (invisible wall
#      ဖြစ်နေမှု ရှောင် — Van လမ်းပေါ် ချောချော မောင်းရန်)
#   ၂. Mouse ပြန်လွှတ် (player _ready က capture ထားသည်) + touch→mouse
#      emulation ON (VanUI buttons — mobile မှာ အလုပ်လုပ်ရန်)
#   ၃. v50.12 Enter/Exit Van — WALK / DRIVE mode နှစ်မျိုး —
#      WALK  — Player မြေပြင်ပေါ် Van ဘေးမှာ နေရာချ + joystick (mobile) +
#              ကားအနီး (3.5m) ရောက်မှ VanUI "+ Play" ခလုတ် ပေါ်
#      DRIVE — "+ Play" (သို့) E နှိပ် → Player ဖျောက် + FollowCam ON +
#              Van unfreeze + မောင်းခလုတ်များ ပေါ်
#      EXIT  — Exit (သို့) E နှိပ် → Van ခနရပ် (freeze) + Player ကားဘေးမှာ
#              မြေပြင်ပေါ် ပြန်နေရာချ + joystick ပြန်ပေါ်
#   ၄. R key — Van ပြန်ညှိ / Phase 2 restore_restaurant() hook
# ဖျက်ထားခြင်း မရှိ — Phase 2 Food Truck Park Mode အတွက် ပြန်ဖွင့်နိုင်
# ==============================================================
extends Node3D

const HIDDEN := ["Shop", "City", "Ground", "StoveStation", "CustomerManager",
	"StoryManager", "SupplyManager", "ShopUI", "UI"]
# မှတ်ချက် (v50.12) — Player / Player/Crosshair / Player/TouchUI ကို static
# hide စာရင်းမှ ဖယ်ရှားပြီ — Walk mode မှာ Player မြို့ထဲ လမ်းလျှောက်ရမည်။
# (enter_van/exit_van မှာ _set_player_active() ဖြင့် ဖျောက်/ပြ လုပ်သည်)

const NEAR_DIST := 3.5   # Player ↔ Van အကွာအဝေး — "+ Play" ခလုတ် ပေါ်မည့် အကွာ (m)

var mode := "walk"            # "walk" | "drive" | "truck" (v50.15 Food Truck)
var _saved_coll: Array = []   # [CSGShape3D, was_on] / [CollisionObject3D, layer, mask]
var _player: CharacterBody3D = null
var _player_coll := Vector2i.ONE   # layer, mask — enter_van မှာ ပိတ်ပြီး exit မှာ ပြန်

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Input.emulate_mouse_from_touch = true
	_disable_hidden_collisions()
	_player = get_node_or_null("Player") as CharacterBody3D
	if _player != null:
		_player_coll = Vector2i(_player.collision_layer, _player.collision_mask)
	_enter_walk_mode(true)
	print("[VAN-MODE] active — mode=%s restaurant hidden=%d collisions_off=%d" % [
		mode, HIDDEN.size(), _saved_coll.size()])

# ================= walk / drive mode =================
# WALK — Player ကားဘေး မြေပြင်ပေါ် နေရာချ + Van ရပ်နား (freeze) + joystick ပြ
func _enter_walk_mode(first_boot := false) -> void:
	mode = "walk"
	var van := _van()
	var body: VehicleBody3D = null
	if van != null:
		body = van.get_node_or_null("Van") as VehicleBody3D
		van.occupied = false
		van.touch_throttle = 0.0
		van.touch_steer = 0.0
	if body != null:
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
		body.freeze = true      # Walk mode — Van ခနရပ်နေ (မလှောင်ရ)
		# v50.14 — frozen + interpolation ON တွဲရင် ဘီး transform ပျက်သဖြင့်
		# frozen အချိန် interpolation ပိတ် (ဘီးပျောက်တာ ကာကွယ်)
		if van.has_method("set_interp_enabled"):
			van.set_interp_enabled(false)
	# Player — Van ဘယ်ဘက် 2.6m မြေပြင်ပေါ် နေရာချ + ကားဘက် မျက်နှာမူ
	if _player != null and body != null:
		var bp: Vector3 = body.global_position
		var side: Vector3 = body.global_transform.basis.x
		_player.global_position = bp + side * 2.6 + Vector3(0, 0.5, 0)
		_player.velocity = Vector3.ZERO
		var face := Vector3(bp.x, _player.global_position.y, bp.z)
		if _player.global_position.distance_to(face) > 0.2:
			_player.look_at(face, Vector3.UP)
		# v50.13 — teleport ပြီး interpolation history ရှင်း (ရှေ့ဟောင်းနေရာမှ
		# ဆွဲရောက်လာသလို မြင်ရသော smear ကာကွယ်)
		_player.reset_physics_interpolation()
	_set_player_active(true)
	# camera — Player camera ON / Van follow cam OFF
	if _player != null:
		var pc := _player.get_node_or_null("Camera3D") as Camera3D
		if pc != null:
			pc.current = true
	if van != null:
		var fc := van.get_node_or_null("FollowCam") as Camera3D
		if fc != null:
			fc.current = false
	_ui_mode("walk")
	if not first_boot:
		_ui_toast("ကားဆင်းပြီးပါပြီ — လမ်းလျှောက်နိုင်ပါပြီ!")

# DRIVE — Player ဖျောက် + follow cam ON + Van unfreeze + မောင်းခလုတ်များ ပြ
func enter_van() -> void:
	if mode != "walk":
		return
	var van := _van()
	if van == null:
		return
	mode = "drive"
	_set_player_active(false)
	var body := van.get_node_or_null("Van") as VehicleBody3D
	if body != null:
		body.freeze = false     # suspension settle — ချောချော စတင်မောင်း
		# v50.13 — မောင်းချိန် interpolation ပြန်ဖွင့် (v50.14 — walk mode မှာ
		# freeze ကြောင့် ပိတ်ထားသည်)
		if van.has_method("set_interp_enabled"):
			van.set_interp_enabled(true)
	van.occupied = true
	if van.has_method("snap_cam"):
		van.snap_cam()
	var fc := van.get_node_or_null("FollowCam") as Camera3D
	if fc != null:
		fc.current = true
	var ui := get_node_or_null("VanUI")
	if ui != null and ui.has_method("toast"):
		ui.toast("ကားထဲ တက်ပြီးပါပြီ — မောင်းနှင်ပါ!")
	_ui_mode("drive")

# EXIT — Van ခနရပ် (freeze) + Player ကားဘေးမှာ ပြန်နေရာချ + joystick ပြန်ပေါ်
func exit_van() -> void:
	if mode != "drive":
		return
	_enter_walk_mode(false)

# ================= Phase 2 — Food Truck Park Mode (v50.15) =================
# OPEN — Van parked + Parking Spot ပေါ်မှသာ — DRIVE → TRUCK_OPEN_MODE
# (Drive lock + Van ဘေး kitchen/hatch/queue ဖန်တီး + Player ကားဆင်း ချက်/serve)
func open_truck() -> void:
	if mode != "drive":
		return
	var van := _van()
	if van == null or not van.parked or van.near_spot() == null:
		return
	if get_node_or_null("TruckService") != null:
		return   # double-open ရှောင်
	var body := van.get_node_or_null("Van") as VehicleBody3D
	mode = "truck"
	van.occupied = false
	van.touch_throttle = 0.0
	van.touch_steer = 0.0
	if body != null:
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
	# animation hook — Van အမိုး/ပြတင်းပေါက် ဖွင့် (GLB animation နေရာ — အသင့်)
	if van.has_method("set_truck_open"):
		van.set_truck_open(true)
	# Truck service — kitchen (stove.gd) + hatch + queue (spot multiplier meta)
	var svc := Node3D.new()
	svc.name = "TruckService"
	svc.set_script(load("res://scripts/truck_service.gd"))
	add_child(svc)
	svc.setup(self, van, van.near_spot())
	# Player — kitchen ဘက် (van ညာဘက်) ဆင်း + မီးဖိုဆီ မျက်နှာမူ
	if _player != null and body != null:
		var bp: Vector3 = body.global_position
		var side: Vector3 = body.global_transform.basis.x
		_player.global_position = bp - side * 2.5 + Vector3(0, 0.5, 0)
		_player.velocity = Vector3.ZERO
		_player.reset_physics_interpolation()
		var pot_at: Vector3 = bp - side * 1.55
		if _player.global_position.distance_to(pot_at) > 0.3:
			_player.look_at(Vector3(pot_at.x, _player.global_position.y, pot_at.z),
				Vector3.UP)
	_set_player_active(true)
	if _player != null:
		var pc := _player.get_node_or_null("Camera3D") as Camera3D
		if pc != null:
			pc.current = true
	# ShopUI — truck mode မှာ ပြ (ဆိုင်ဝယ်/upgrade — icon နှိပ်ပြီး panel ဖွင့်)
	var shopui := get_node_or_null("ShopUI")
	if shopui != null:
		shopui.visible = true
		shopui.process_mode = Node.PROCESS_MODE_INHERIT
		var icon = shopui.get("shop_icon")
		if icon != null:
			icon.visible = true
		var obj = shopui.get("objective_label")
		if obj != null:
			obj.visible = false   # FOR SALE banner — truck mode မှာ ဖျောက်
	_ui_mode("truck")
	_ui_toast("Food Truck ဖွင့်ပြီး! — ဖောက်သည်များ တန်းစီဝင်လာမည်")

# CLOSE — TRUCK_OPEN_MODE → DRIVE — order/queue သန့်ရှင်းရပ် + ဆက်မောင်းရန်
func close_truck() -> void:
	if mode != "truck":
		return
	var van := _van()
	# ၁ — service သန့်ရှင်း (spawn ရပ် + ဖောက်သည်များ ဖျက်) + node ဖျက်
	# (kitchen/hatch/awning — service children ဖြစ်သဖြင့် အတူ ပျောက်သည်)
	var svc := get_node_or_null("TruckService")
	if svc != null:
		if svc.has_method("shutdown"):
			svc.shutdown()
		svc.queue_free()
	# ၂ — Player လက်ထဲ ပစ္စည်း (ချက်ပြီး dish) ရှိလျှင် ဖျက်
	if _player != null:
		var it = _player.get("held_item")
		if it != null and is_instance_valid(it):
			it.queue_free()
		_player.set("held_item", null)
	# ၃ — Shop UI ပြန်ဖျောက်
	var shopui := get_node_or_null("ShopUI")
	if shopui != null:
		shopui.visible = false
		shopui.process_mode = Node.PROCESS_MODE_DISABLED
	# ၄ — Van ဆက်မောင်းရန် ပြန်ဖွင့် — parked လွှတ် + interpolation ON + follow cam
	if van != null:
		if van.has_method("set_truck_open"):
			van.set_truck_open(false)
		van.set_parked(false)     # freeze လွှတ် (v50.14 interpolation ON အတူ)
		van.occupied = true
		if van.has_method("snap_cam"):
			van.snap_cam()
		var fc := van.get_node_or_null("FollowCam") as Camera3D
		if fc != null:
			fc.current = true
	mode = "drive"
	_set_player_active(false)
	_ui_mode("drive")
	_ui_toast("ဆိုင်သိမ်းပြီး — ဆက်မောင်းနှင်ပါ!")

# VanUI money label — spot title + multiplier (truck mode)
func truck_spot_info() -> Dictionary:
	var svc := get_node_or_null("TruckService")
	if svc == null:
		return {}
	return {"title": svc.spot_title(), "mult": float(svc.get("mult"))}

# Player ဖျောက်/ပြ — visible + process + collision + crosshair + touch UI
func _set_player_active(on: bool) -> void:
	if _player == null:
		return
	_player.visible = on
	_player.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	_player.collision_layer = _player_coll.x if on else 0
	_player.collision_mask = _player_coll.y if on else 0
	var cross := get_node_or_null("Player/Crosshair") as CanvasLayer
	if cross != null:
		cross.visible = on
	var tui := get_node_or_null("Player/TouchUI") as CanvasLayer
	if tui != null:
		# Joystick — ဖုန်း (touchscreen) မှာသာ ပြ (player.gd logic အတိုင်း)
		var force: bool = _player.get("force_touch_ui") == true
		tui.visible = on and (force or DisplayServer.is_touchscreen_available())

# proximity — Player က Van အနီး (NEAR_DIST အတွင်း) ရှိလား (VanUI + E key သုံး)
func player_near_van() -> bool:
	if mode != "walk" or _player == null:
		return false
	var van := _van()
	if van == null:
		return false
	var body := van.get_node_or_null("Van")
	if body == null:
		return false
	return _player.global_position.distance_to(body.global_position) < NEAR_DIST

# ================= hidden collisions =================
func _disable_hidden_collisions() -> void:
	for path in HIDDEN:
		var n := get_node_or_null(path)
		if n == null:
			continue
		# CanvasLayer (Player/Crosshair စသည်) — static tscn flag မပါသဖြင့်
		# runtime မှာ တိုက်ရိုက် ဖျောက် + disable (idempotent)
		if "visible" in n:
			n.visible = false
		n.process_mode = Node.PROCESS_MODE_DISABLED
		for c in n.find_children("*", "CSGShape3D", true, false):
			var csg := c as CSGShape3D
			if csg != null and csg.use_collision:
				csg.set_meta("van_coll_saved", true)
				_saved_coll.append([csg, true])
				csg.use_collision = false
		for c in n.find_children("*", "CollisionObject3D", true, false):
			var co := c as CollisionObject3D
			if co == null:
				continue
			co.set_meta("van_layers_saved", [co.collision_layer, co.collision_mask])
			_saved_coll.append([co, co.collision_layer, co.collision_mask])
			co.collision_layer = 0
			co.collision_mask = 0

# ================= Phase 2 hook =================
# Food Truck Park Mode — ဆိုင်ပြန်ဖွင့်ရန် (visible + process + collision ပြန်)
# မှတ်ချက် — v50.12 တွင် Player ကို ဤစာရင်းမှ ဖယ်ထားသဖြင့် Phase 2 ချိတ်ဆက်
# ချိန်မှာ _set_player_active(true) + mode ပြောင်းခြင်း ထပ်ထည့်ရမည်
func restore_restaurant() -> void:
	for path in HIDDEN:
		var n := get_node_or_null(path)
		if n == null:
			continue
		if "visible" in n:
			n.visible = true
		n.process_mode = Node.PROCESS_MODE_INHERIT
	for s in _saved_coll:
		if s[0] is CSGShape3D:
			(s[0] as CSGShape3D).use_collision = true
		elif s[0] is CollisionObject3D:
			(s[0] as CollisionObject3D).collision_layer = s[1]
			(s[0] as CollisionObject3D).collision_mask = s[2]
	_saved_coll.clear()
	Input.emulate_mouse_from_touch = false

func _van() -> Node:
	return get_tree().get_first_node_in_group("van_rig")

# ================= UI helpers =================
func _ui_mode(m: String) -> void:
	var ui := get_node_or_null("VanUI")
	if ui != null and ui.has_method("set_mode"):
		ui.set_mode(m)

func _ui_toast(msg: String) -> void:
	var ui := get_node_or_null("VanUI")
	if ui != null and ui.has_method("toast"):
		ui.toast(msg)

# ================= input =================
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_R:
			var v := _van()
			if v != null:
				v.reset_van()
		elif event.physical_keycode == KEY_E:
			# E — ကားတက်/ဆင်း (PC shortcut — mobile မှာ ခလုတ်ဖြင့်)
			if mode == "drive":
				exit_van()
			elif player_near_van():
				enter_van()
