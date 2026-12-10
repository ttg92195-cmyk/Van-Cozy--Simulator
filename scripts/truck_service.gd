# ==============================================================
# Restaurant/Van Simulator — Phase 2: Food Truck Park Mode (v50.15)
# Van က Parking Spot ပေါ် ရပ်ပြီး "ဆိုင်ဖွင့်မယ် (Open Truck)" နှိပ်လျှင်
# van_mode.gd.open_truck() မှ ဖန်တီးသည် —
#
#   ၁. Van ညာဘက် — Truck Kitchen (stove.gd ပြန်သုံး — order ချက် +
#      progress bar + dish spawn — restaurant StoveStation နည်းတူ)
#   ၂. Van ဘယ်ဘက် — Serving Hatch (ကောင်တာ + အမိုး awning + OPEN ဆိုင်းဘုတ်)
#   ၃. Hatch ရှေ့ — Queue Point ၃ နေရာ (customer.gd queue_mode —
#      straight-line လမ်းလျှောက် တန်းစီ + Order Bubble)
#   ၄. Order → Cook → Serve → economy.gd ဝင်ငွေ (spot multiplier ပါ)
#
# Duck-typing interface (customer.gd က manager အနေနဲ့ ခေါ်သည်) —
#   customer_paid(amount) / release_spot(customer) / exit_target(customer)
#
# Node structure (3D model များ နောက်ထည့်လွယ်ရန် ရှင်းလင်းစွာ ခွဲထား) —
#   TruckService > Kitchen > KitchenCounter + TruckStove (stove.gd)
#               > Hatch    > Counter + Awning + PoleL/R + OpenSign
#               > Queue    > Q0 / Q1 / Q2 (Marker3D)
# ==============================================================
extends Node3D

const STOVE_SCRIPT := preload("res://scripts/stove.gd")
const CUSTOMER_SCENE := preload("res://scenes/customer.tscn")
const UIFont = preload("res://scripts/ui_font.gd")

# Truck menu — ကော်ဖီ မပါ (truck မှာ CoffeeMachine မပါ — stove ချက်များသာ)
const TRUCK_MENU := ["fried_rice", "grilled_chicken", "orange_juice"]
const BASE_SPAWN_INTERVAL := 6.0   # multiplier ÷ အတိုင်း စောင့်ချိန် (1.5x → 4s)
const SPAWN_MIN := 9.0             # ဖောက်သည် spawn — van ဘယ်ဘက် အဝေး (m)
const SPAWN_MAX := 13.0

@export var max_customers := 3     # Queue slot ၃ နေရာ (MAX_CONCURRENT အတိုင်း)

var mult := 1.0                    # spot multiplier (SpotCenter meta "mult")
var _main: Node = null             # Main root (van_mode.gd)
var _van: Node3D = null            # camper_van.gd rig
var _body: VehicleBody3D = null
var _eco: Node = null              # economy.gd (group "economy")
var _spot: Node3D = null           # SpotCenter marker (van_parking_spot group)
var _spawn_timer: Timer
var _slots: Array = [null, null, null]   # queue slot → customer (null = လွတ်)
var _queue_pts: Array[Vector3] = []      # Q0/Q1/Q2 world positions


func _ready() -> void:
	add_to_group("truck_service")   # stove.gd — _stove_bought bypass (truck mode)
	_eco = get_tree().get_first_node_in_group("economy")


# setup — van_mode.open_truck() မှ add_child ပြီးမှ ခေါ်သည်
func setup(main: Node, van_rig: Node3D, spot: Node3D) -> void:
	_main = main
	_van = van_rig
	_spot = spot
	if _van != null:
		_body = _van.get_node_or_null("Van") as VehicleBody3D
	if _body == null:
		push_error("[TRUCK] Van body missing — service abort")
		return
	mult = float(spot.get_meta("mult", 1.0)) if spot != null else 1.0
	_build_truck_kitchen()
	_spawn_timer = Timer.new()
	_spawn_timer.timeout.connect(_try_spawn)
	add_child(_spawn_timer)
	# spot multiplier မြင့်လျှင် ဖောက်သည် လာနှုန်း မြန် (1.0→6s / 1.2→5s / 1.5→4s)
	_spawn_timer.start(maxf(2.0, BASE_SPAWN_INTERVAL / mult))


func spot_title() -> String:
	if _spot != null:
		return str(_spot.get_meta("title", "Parking"))
	return "Parking"


func menu_ids() -> Array:
	# customer.gd _place_order — truck menu (CoffeeMachine မပါ — stove ချက်များသာ)
	return TRUCK_MENU


# ================= truck kitchen + hatch + queue တည်ဆောက် =================
# (Kitchen/Hatch/Queue — TruckService ၏ တိုက်ရိုက် children — van-centered
#  local frame (+X = van ဘယ်ဘက် / +Z = van ရှေ့) — 3D model နောက်ထည့်လွယ်)
func _build_truck_kitchen() -> void:
	var origin: Vector3 = _body.global_position
	var yaw: float = _body.global_rotation.y

	# ---- Kitchen (van ညာဘက် — Player ချက်ရန်) ----
	var kitchen := Node3D.new()
	kitchen.name = "Kitchen"
	kitchen.position = origin
	kitchen.rotation.y = yaw
	add_child(kitchen)
	var kcounter := CSGBox3D.new()
	kcounter.name = "KitchenCounter"
	kcounter.size = Vector3(0.7, 1.0, 1.8)
	kcounter.position = Vector3(-1.55, 0.5, 0)   # local -X = van ညာဘက်
	kcounter.use_collision = true
	kcounter.material = _flat(Color(0.55, 0.56, 0.6))
	kitchen.add_child(kcounter)
	# TruckStove — restaurant stove.gd နည်းတူ (children များ ကြိုတည်ဆောက်ပြီးမှ
	# tree ထဲ စတင် — @onready များ မှန်ကန်စွာ ရသည်)
	var stove := Node3D.new()
	stove.name = "TruckStove"
	stove.set_script(STOVE_SCRIPT)
	var pot := CSGBox3D.new()
	pot.name = "PotBody"
	pot.size = Vector3(0.5, 0.2, 0.5)
	pot.position = Vector3(-1.55, 1.1, -0.45)
	pot.use_collision = true
	pot.material = _flat(Color(0.2, 0.2, 0.23))
	stove.add_child(pot)
	var rim := MeshInstance3D.new()
	rim.name = "PotRim"
	var rim_mesh := CylinderMesh.new()
	rim_mesh.top_radius = 0.26
	rim_mesh.bottom_radius = 0.26
	rim_mesh.height = 0.06
	rim.mesh = rim_mesh
	rim.position = Vector3(-1.55, 1.22, -0.45)
	rim.material_override = _flat(Color(0.32, 0.33, 0.36))
	stove.add_child(rim)
	var slot := Marker3D.new()
	slot.name = "Slot"
	slot.position = Vector3(-1.55, 1.24, 0.45)
	stove.add_child(slot)
	var cook_area := Area3D.new()
	cook_area.name = "CookArea"
	cook_area.position = Vector3(-1.55, 1.24, -0.45)
	var ashape := CollisionShape3D.new()
	ashape.name = "AreaShape"
	var abox := BoxShape3D.new()
	abox.size = Vector3(0.7, 0.3, 0.7)
	ashape.shape = abox
	cook_area.add_child(ashape)
	stove.add_child(cook_area)
	var pbg := MeshInstance3D.new()
	pbg.name = "ProgressBG"
	var bg_mesh := BoxMesh.new()
	bg_mesh.size = Vector3(0.55, 0.075, 0.04)
	pbg.mesh = bg_mesh
	pbg.position = Vector3(-1.9, 1.62, 0)
	pbg.rotation.y = -PI * 0.5     # panel မျက်နှာ — Player ရှိသော ညာဘက်ဆီ
	pbg.material_override = _flat(Color(0.12, 0.12, 0.15))
	stove.add_child(pbg)
	var pfill := MeshInstance3D.new()
	pfill.name = "ProgressFill"
	var fill_mesh := BoxMesh.new()
	fill_mesh.size = Vector3(0.51, 0.045, 0.02)
	pfill.mesh = fill_mesh
	pfill.position = Vector3(0, 0, 0.008)
	var fill_mat := StandardMaterial3D.new()
	fill_mat.albedo_color = Color(0.3, 0.85, 0.35)
	pfill.material_override = fill_mat
	pbg.add_child(pfill)
	kitchen.add_child(stove)

	# ---- Hatch — Serving counter + awning (van ဘယ်ဘက် — ဖောက်သည် ဘက်) ----
	var hatch := Node3D.new()
	hatch.name = "Hatch"
	hatch.position = origin
	hatch.rotation.y = yaw
	add_child(hatch)
	var counter := CSGBox3D.new()
	counter.name = "Counter"
	counter.size = Vector3(0.6, 1.05, 2.4)
	counter.position = Vector3(1.6, 0.525, 0)
	counter.use_collision = true
	counter.material = _flat(Color(0.72, 0.55, 0.38))
	hatch.add_child(counter)
	var awning := MeshInstance3D.new()
	awning.name = "Awning"
	var aw_mesh := BoxMesh.new()
	aw_mesh.size = Vector3(1.15, 0.06, 2.9)
	awning.mesh = aw_mesh
	awning.position = Vector3(2.0, 2.3, 0)
	awning.material_override = _flat(Color(0.85, 0.3, 0.12))
	hatch.add_child(awning)
	for pn in ["PoleL", "PoleR"]:
		var pole := MeshInstance3D.new()
		pole.name = pn
		var pm := CylinderMesh.new()
		pm.top_radius = 0.03
		pm.bottom_radius = 0.03
		pm.height = 1.25
		pole.mesh = pm
		pole.position = Vector3(2.35, 1.66, -1.3 if pn == "PoleL" else 1.3)
		pole.material_override = _flat(Color(0.35, 0.36, 0.4))
		hatch.add_child(pole)
	var sign := Label3D.new()
	sign.name = "OpenSign"
	sign.text = "FOOD TRUCK — ဆိုင်ဖွင့်ပြီး"
	sign.font_size = 64
	sign.pixel_size = 0.004
	sign.modulate = Color(1, 0.95, 0.75)
	sign.outline_size = 10
	sign.outline_modulate = Color(0, 0, 0, 0.9)
	sign.position = Vector3(2.6, 2.28, 0)
	sign.rotation.y = PI * 0.5      # မျက်နှာ — ဘယ်ဘက် (ဖောက်သည် ဘက်)
	UIFont.apply3d(sign)
	hatch.add_child(sign)

	# ---- Queue points (Hatch ရှေ့ — အတန်းလိုက်) ----
	var queue := Node3D.new()
	queue.name = "Queue"
	queue.position = origin
	queue.rotation.y = yaw
	add_child(queue)
	var local_pts := [Vector3(3.0, 0.05, 0.9), Vector3(3.0, 0.05, -0.3),
			Vector3(3.0, 0.05, -1.5)]
	for i in range(local_pts.size()):
		var q := Marker3D.new()
		q.name = "Q%d" % i
		q.position = local_pts[i]
		queue.add_child(q)
		_queue_pts.append(queue.global_transform * local_pts[i])


# ================= spawn / queue =================
func _try_spawn() -> void:
	spawn_customer()


func spawn_customer():
	# ဖောက်သည်အသစ် — Queue slot လွတ်မှသာ (van ဘယ်ဘက် အဝေးမှ လမ်းလျှောက်လာသည်)
	var slot := _free_slot()
	if slot < 0:
		return null
	var cust = CUSTOMER_SCENE.instantiate()
	add_child(cust)
	var origin: Vector3 = _body.global_position
	var side: Vector3 = _body.global_transform.basis.x
	var fwd: Vector3 = _body.global_transform.basis.z
	var spawn_pos := origin + side * randf_range(SPAWN_MIN, SPAWN_MAX) \
		+ fwd * randf_range(-6.0, 6.0)
	spawn_pos.y = 0.05
	cust.global_position = spawn_pos
	cust.reset_physics_interpolation()   # spawn — interpolation smear ကာကွယ်
	# queue — slot နေရာ + hatch ဆီ မျက်နှာမူ + spawn နေရာမှ ထွက်ရန်
	var qpoint: Vector3 = _queue_pts[slot]
	var face := qpoint - side * 1.5
	cust.begin_queue(qpoint, face, spawn_pos, self)
	_slots[slot] = cust
	return cust


func _free_slot() -> int:
	for i in range(_slots.size()):
		if _slots[i] == null or not is_instance_valid(_slots[i]):
			_slots[i] = null
			return i
	return -1


func _queue_count() -> int:
	var n := 0
	for c in _slots:
		if c != null and is_instance_valid(c):
			n += 1
	return n


# ================= duck-typing (customer.gd manager interface) =================
func customer_paid(amount: int) -> void:
	# ဖောက်သည် စားပြီး ဝင်ငွေ — spot multiplier ပါ (economy.gd)
	var paid := int(round(float(amount) * mult))
	if _eco != null and _eco.has_method("add_money"):
		_eco.add_money(paid)
	if _main != null:
		var ui := _main.get_node_or_null("VanUI")
		if ui != null and ui.has_method("toast"):
			ui.toast("✓ ရောင်းပြီး +%d Ks (%s ×%.1f)" % [paid, spot_title(), mult], 2.5)


func release_spot(customer) -> void:
	# ဖောက်သည် ထွက်သွားလျှင် queue slot ပြန်လွှတ် — နောက်သူ ၂ စက္ကန့်အတွင်း
	for i in range(_slots.size()):
		if _slots[i] == customer:
			_slots[i] = null
	if _spawn_timer != null:
		_spawn_timer.start(2.0)


func exit_target(customer) -> Vector3:
	# customer.gd ထွက်ရန် (queue mode မှာ begin_queue exit ကို တိုက်ရိုက်သုံးသည်)
	if customer != null and customer.get("queue_exit") != null:
		var qe: Vector3 = customer.get("queue_exit")
		if qe != Vector3.ZERO:
			return qe
	return _body.global_position if _body != null else Vector3.ZERO


# ================= close truck =================
func shutdown() -> void:
	# သန့်ရှင်းရပ်နား — spawn ရပ် + ဖောက်သည်များ ဖျက် + slots လွတ်
	# (close_truck ပြီးလျှင် ဤ node ကိုယ်တိုင် queue_free — kitchen/hatch ပါ ပျောက်)
	if _spawn_timer != null:
		_spawn_timer.stop()
	for i in range(_slots.size()):
		var c = _slots[i]
		if c != null and is_instance_valid(c):
			c.queue_free()
	_slots = [null, null, null]


# ================= helpers =================
func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	return m
