# ==============================================================
# Restaurant Simulator 3D — Core Loop (gameplay_loop package Step 2.1 + 2.2 + 2.4)
# ဖောက်သည် NPC — v49 NavigationAgent3D (navmesh) လမ်းလျှောက်မှု အခြေခံ
#
# Core Loop State Machine (ဇတ်လမ်းစီးဆင်းပုံ):
#   ENTERING (ဆိုင်ထဲ ဝင်လာ — လွတ်သော စားပွဲဆီ တိုက်ရိုက် လမ်းလျှောက်)
#   → ရောက်လျှင် ထိုင် (sit tween — v49 ပုံစံ) → ORDERING (ခေါင်းပေါ် Order Bubble —
#     စားစရာ Icon + အမည် + စျေးနှုန်း — Billboard ON)
#   → ဆိုင်ရှင်က မော်ဒယ်လ် dish လက်ဆောင်လျှင် (dish_id တူမှ) EATING (စား — eat_time)
#   → ငွေရှင်း (economy.gd — dish စျေး) → LEAVING (ထွက်) → ဖျက်သိမ်း (ခုံ ပြန်လွတ်)
#   - Patience timer မရှိ — စားစရာ ရောက်မချင်း စောင့်နေသည် (Core Loop requirement)
#   - မှားတဲ့ dish ပို့လျှင် — bubble "Wrong dish!" + shake ပြပြီး မလက်ခံပါ
#
# မှတ်ချက်များ:
#   - player.gd က receive_item() duck-typing ဖြင့် ခေါ်သည် (stove.gd နည်းတူ interface)
#   - collision_layer = 2 — Player RayCast3D (mask 3) မှ မြင်ရသည်
#     (player နှင့် ထိတွေ့မှု physics မရှိ — ဖောက်သည် ဖြတ်သွားလျှင် မတားဆီး)
#   - collision_mask = 0 — physics collision မစစ် (navmesh လမ်းကြောင်းက စီမံသည်)
#   - group "customer" — stove.gd က စောင့်နေသော order ရှာရန်
# ==============================================================
extends CharacterBody3D

# Core Loop — menu + မြန်မာ bubble font
const MenuData = preload("res://scripts/menu_data.gd")
# Phase 4 — Grab3D CC0 Cozy Villagers (box visual အစား 3D character)
const Villagers = preload("res://scripts/villagers.gd")

# ---- ခြေအနေများ (State Machine) ----
enum CustomerState { ENTERING, SITTING, ORDERING, EATING, LEAVING }

# ---- ချိန်ညှိနိုင်သော တန်ဖိုးများ ----
@export var move_speed := 2.2   # လမ်းလျှောက်မြန်ရန် (m/s)
@export var order_delay_min := 0.5   # ထိုင်ပြီး ဘယ်လောက်စော မှာယူမလဲ (package Tip — 0.5–1.0s)
@export var order_delay_max := 1.0
@export var eat_time := 6.0     # စားချိန် (စက္ကန့်)
@export var meal_price := 100   # Core Loop — dish စျေးနှုန်း (_place_order မှာ ပြောင်းသည်)

var state: int = CustomerState.ENTERING
var manager = null       # customer_manager.gd (နေရာ ခွဲဝေရန်)
var home_spot := Vector3.ZERO  # spawn နေရာ (ထွက်ချိန် ပြန်လမ်းလျှောက်ရန်)
var requested_dish := {}   # Core Loop — မှာယူထားသော dish (menu_data.gd Dictionary)
var _carried = null      # ကိုင်ဆောင်ထားသော dish
var _grace := 0          # nav path တွက်ချက်မှု စောင့်ခြင်း (frame ၂ ခု)
var _eat_spot := Vector3.ZERO   # စားရန်နေရာ (ခုံနီးပါး — navmesh walkable)
var _chair_pos := Vector3.ZERO  # ထိုင်မည့် ခုံနေရာ
var _table_pos := Vector3.ZERO  # မျက်နှာမူမည့် စားပွဲ
var _nav_queue: Array[Vector3] = []   # v50.2 — တံခါး waypoint အဆင့်များ (ဝင်/ထွက် လမ်း)

# v50.15 — Food Truck queue mode — Van ဘေး Queue Point များဆီ တန်းစီဝင်
# (မြို့လမ်းမှာ navmesh မရှိသဖြင့် straight-line လမ်းလျှောက် — open ground)
var queue_mode := false
var queue_service = null              # truck_service.gd (manager အနေနဲ့လည်း သုံး)
var queue_exit := Vector3.ZERO        # ထွက်ရန် နေရာ (spawn နေရာ ပြန်)
var _queue_target := Vector3.ZERO     # လက်ရှိ လမ်းလျှောက်ရမည့် အမှတ်
var _queue_face := Vector3.ZERO       # ရောက်ပြီး မျက်နှာမူမည့် အမှတ် (serve window)

# ထိုင်လျှင် ခန္ဓာကိုယ် visual အောက်ချမှု (ခုံအထိုင် အမြင့်နှင့် ကိုက်အောင်)
const SIT_SINK := 0.40
const SIT_SINK_VILLAGER := 0.52   # villager (standing figure) — ခုံထဲ နက်နက် နစ်

# Phase 4 — villager visual အခြေအနေ
var _villager_h := 0.0     # ရွေးချယ်ခဲ့သော villager အမြင့် (0 = box visual)
var _walk_phase := 0.0     # လမ်းလျှောက် bob အဆင့်

@onready var nav: NavigationAgent3D = $NavAgent
@onready var bubble = $OrderBubble
@onready var _wait_timer: Timer = $WaitTimer
@onready var _visual: Node3D = $Visual


func _ready() -> void:
	_wait_timer.timeout.connect(_on_wait_timeout)
	add_to_group("customer")   # Core Loop — stove.gd က waiting order ရှာရန်
	# Phase 4 — Grab3D Cozy Villager visual — box limbs ဖျောက်ပြီး GLB villager
	# (feet y=0 — မြေပြင်နစ်/မြောက်မှု မရှိ · PackedScene တူ → mesh sharing)
	# Phase 6 — shirt အရောင် ကျပန်း (villager မရှိရင် fallback box visual)
	var vk := Villagers.random_scene()
	if vk != null:
		_villager_h = Villagers.scene_height(vk)
		var vil: Node3D = vk.instantiate()
		vil.name = "Villager"
		_visual.add_child(vil)
		for limb in ["Body", "ArmL", "ArmR", "LegL", "LegR"]:
			var ln := _visual.get_node_or_null(limb)
			if ln != null:
				ln.visible = false
		# bubble — villager ခေါင်းပေါ် (kid 1.18m / firefighter 1.85m အလိုက်)
		$OrderBubble.position.y = _villager_h + 0.38
	else:
		var shirt := StandardMaterial3D.new()
		shirt.albedo_color = Color.from_hsv(randf(), 0.55, 0.72)
		shirt.roughness = 0.8
		$Visual/Body.material_override = shirt
		$Visual/ArmL.material_override = shirt
		$Visual/ArmR.material_override = shirt


## Phase 4 — static villager mesh လမ်းလျှောက်ပုံ — ခြေစစ်ဆင် bob + ကိုယ်ထည်
## တုန်ခုန်မှု အနည်းငယ် (procedural — animation rig မပါသဖြင့်)
func _walk_bob(delta: float, moving: bool) -> void:
	if moving:
		_walk_phase += delta * 9.0
		_visual.position.y = absf(sin(_walk_phase)) * 0.055
		_visual.rotation.z = sin(_walk_phase) * 0.035
	else:
		_visual.position.y = lerpf(_visual.position.y, 0.0, 10.0 * delta)
		_visual.rotation.z = lerpf(_visual.rotation.z, 0.0, 10.0 * delta)


func _sit_sink() -> float:
	return SIT_SINK_VILLAGER if _villager_h > 0.0 else SIT_SINK


func begin_seat(eat_spot: Vector3) -> void:
	# Core Loop — customer_manager က spawn ပြီး ခေါ်သည် — လွတ်သော စားပွဲဆီ တန်း လမ်းလျှောက်
	# v50.2 — ဝင်လမ်းကို တံခါးဝ အလယ် (အပြင် → အတွင်း waypoint) မှတဆင့် ညွှန်သည် —
	# ဆိုင်နံရံ ဖြတ်မဝင်ဘဲ တံခါးဘက်ကနေ သဘာဝကျကျ ဝင်လာစေရန်
	# (navmesh သည် ခုံနီးပါး spot အထိသာ လမ်းပြသည်; ခုံပေါ်သို့ sit tween ဖြင့် ရွှေ့သည်)
	_eat_spot = eat_spot
	_chair_pos = manager.spot_chair(_eat_spot)
	_table_pos = manager.spot_table(_eat_spot)
	_walk_via([manager.DOOR_WP_OUT, manager.DOOR_WP_IN, _eat_spot])


# v50.15 — truck_service.gd က spawn ပြီး ခေါ်သည် — Queue Point ဆီ straight-line
# လမ်းလျှောက် (manager = service — pay/release ပြန်သုံး; bubble/cook/serve flow တူ)
func begin_queue(qpoint: Vector3, face_point: Vector3, exit_point: Vector3, service) -> void:
	queue_mode = true
	queue_service = service
	manager = service
	queue_exit = exit_point
	_queue_face = face_point
	state = CustomerState.ENTERING
	_queue_target = qpoint


func _walk_to(target: Vector3) -> void:
	nav.target_position = target
	_grace = 2
	# (target set ပြီး ပထမ frame များမှာ nav map sync မပြီးသေးလို့
	#  is_navigation_finished မှားပြနေနိုင်သည် — ၂ frame စောင့်ပြီးမှ စစ်သည်)


## v50.2 — waypoint အဆင့်လိုက် လမ်းလျှောက် — တစ်ဆင့်ရောက်တိုင်း နောက်တစ်ဆင့်
## (_physics_process ရဲ့ nav finished → _on_nav_point_reached မှ ဆက်သည်)
func _walk_via(points: Array) -> void:
	_nav_queue.clear()
	for p in points:
		_nav_queue.append(p)
	if not _nav_queue.is_empty():
		_walk_to(_nav_queue.pop_front())


## v50.2 — လမ်းအဆင့် ရောက်ခြင်း — queue ထဲ နေသေးလျှင် နောက် waypoint; ပြီးလျှင် _on_arrived
func _on_nav_point_reached() -> void:
	if not _nav_queue.is_empty():
		_walk_to(_nav_queue.pop_front())
		return
	_on_arrived()


# v50.15 — Truck queue straight-line လမ်းလျှောက် — ရောက်လျှင် _on_arrived
func _queue_step(delta: float) -> void:
	var dir := _queue_target - global_position
	dir.y = 0.0
	if dir.length() < 0.18:
		velocity = Vector3.ZERO
		_on_nav_point_reached()
		return
	dir = dir.normalized()
	velocity = dir * move_speed
	global_position += dir * move_speed * delta
	rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), 8.0 * delta)


func _physics_process(delta: float) -> void:
	# စောင့်နေခြင်း states — လမ်းလျှောက်မှု မလုပ်
	if state == CustomerState.SITTING or state == CustomerState.ORDERING or state == CustomerState.EATING:
		return
	# v50.15 — Truck queue — navmesh မလို straight-line လမ်းလျှောက်
	if queue_mode:
		_queue_step(delta)
		_walk_bob(delta, velocity.length() > 0.05)   # Phase 4 — bob
		return
	if _grace > 0:
		_grace -= 1
		return
	if nav.is_navigation_finished():
		_on_nav_point_reached()
		return
	# နောက်ထပ် path point ဆီ လမ်းလျှောက်ခြင်း
	var next: Vector3 = nav.get_next_path_position()
	var dir: Vector3 = next - global_position
	dir.y = 0.0
	if dir.length_squared() > 0.0001:
		dir = dir.normalized()
		velocity = dir * move_speed
		move_and_slide()
		# သွားရာ direction ဘက် လှည့်ခြင်း
		rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), 8.0 * delta)
		_walk_bob(delta, velocity.length() > 0.05)   # Phase 4 — bob


func _on_arrived() -> void:
	# လမ်းကြောင်း အပြီး — state အလိုက် ရှေ့သို့ ကူးပြောင်းခြင်း
	match state:
		CustomerState.ENTERING:
			if queue_mode:
				_stand_order()   # v50.15 — Truck queue — ရပ်တည် မှာယူ
			else:
				_sit_down()
		CustomerState.LEAVING:
			# ဆိုင်အပြင် ရောက်ပြီ — ဖျက်သိမ်း (manager က ဖောက်သည်အသစ် ခေါ်မည်)
			queue_free()
		_:
			pass


# v50.15 — Truck queue — ရပ်တည်ပြီး မှာယူ (sit tween/sit legs မလုပ်) —
# SITTING = "မှာယူစောင့်နေ" အဓိပ္ပာယ် (queue mode အတွင်း — sit မထိုင်ပါ)
func _stand_order() -> void:
	state = CustomerState.SITTING
	velocity = Vector3.ZERO
	_visual.position.y = 0.0    # bob ကျန်ရှိမှု သန့် — ရပ်တည် မှာယူ
	if _queue_face != Vector3.ZERO:
		rotation.y = atan2(_queue_face.x - global_position.x, _queue_face.z - global_position.z)
	_wait_timer.start(randf_range(order_delay_min, order_delay_max))


func _sit_down() -> void:
	# Core Loop — ခုံဆီ ရောက်ပြီ — ထိုင်ခြင်း (v49 sit tween ပုံစံ အတိအကျ)
	# (physics body ကို tween ဖြင့် ရွှေ့သည် — ခုံ collision နှင့် မတိုက်အောင် ခုံအပေါ်)
	# Phase 6 Part 3 — tween က process-time ဖြစ်လို့ interpolation ပိတ်မှ ချောသည်
	state = CustomerState.SITTING
	velocity = Vector3.ZERO
	_visual.position.y = 0.0    # bob ကျန်ရှိမှု သန့် (tween သန့်သန့် စတင်)
	physics_interpolation_mode = Node3D.PHYSICS_INTERPOLATION_MODE_OFF
	var tw := create_tween()
	tw.tween_callback(_sit_legs)
	tw.tween_property(self, "global_position", _chair_pos, 0.45)
	tw.parallel().tween_property(_visual, "position:y", -_sit_sink(), 0.45)
	tw.tween_callback(_face_table)
	# Core Loop — ထိုင်ပြီး ခဏအကြာ မှာယူမယ် (package Tip — 0.5–1.0s)
	tw.tween_interval(randf_range(order_delay_min, order_delay_max))
	tw.tween_callback(_place_order)


func _sit_legs() -> void:
	# ခြေထောက် ၂ ခုကို ရှေ့သို့ ဖြူး (စားပွဲအောက်သို့ — hip pivot မှ လှည့်သည်)
	$Visual/LegL.rotation.x = -PI / 2
	$Visual/LegR.rotation.x = -PI / 2


func _face_table() -> void:
	# ထိုင်ပြီး — မျက်နှာမူ စားပွဲ (walking yaw မှ ပြန်ညှိသည်)
	if _table_pos != Vector3.ZERO:
		rotation.y = atan2(_table_pos.x - global_position.x, _table_pos.z - global_position.z)
	# Phase 6 Part 3 — ထိုင်ပြီး — interpolation ပြန်ဖွင့် + reset (physics အတွက် အခြေခံ အသစ်)
	physics_interpolation_mode = Node3D.PHYSICS_INTERPOLATION_MODE_INHERIT
	reset_physics_interpolation()


func _place_order() -> void:
	# Core Loop (Step 2.2) — MenuData ထဲက ကျပန်း dish ရွေးပြီး ခေါင်းပေါ် Bubble ပြ
	# Patience timer မထည့်ရန် requirement — စားစရာ ရောက်မချင်း စောင့်နေသည်
	if state != CustomerState.SITTING:
		return
	# v50.15 — Truck queue — menu ကန့်သတ် (truck_service.menu_ids() —
	# CoffeeMachine မပါသဖြင့် stove ချက်များသာ မှာနိုင်)
	if queue_service != null and queue_service.has_method("menu_ids"):
		requested_dish = MenuData.get_random_dish_from(queue_service.menu_ids())
	else:
		requested_dish = MenuData.get_random_dish()
	meal_price = int(requested_dish.get("price", meal_price))
	bubble.show_order(requested_dish)
	state = CustomerState.ORDERING


func wants_order() -> bool:
	# stove.gd — ချက်ပြုတ်ရန် စောင့်နေသော order ရှိလား (duck-typing)
	return state == CustomerState.ORDERING and not requested_dish.is_empty()


func _on_wait_timeout() -> void:
	# Timer တစ်လုံးတည်း — queue မှာယူချိန် + EATING ပြီးချိန် (patience မရှိ)
	if state == CustomerState.EATING:
		_finish_eating()
	elif queue_mode and state == CustomerState.SITTING:
		_place_order()


func receive_item(item) -> bool:
	# Core Loop — ထိုင်ပြီး order မှာနေစဉ်သာ + dish_id တူသော dish သာ လက်ခံသည်
	# (duck-typing — dish_item.gd မဟုတ်ရင် dish_id မရှိ → null → mismatch)
	if state != CustomerState.ORDERING:
		return false
	var req_id := str(requested_dish.get("id", ""))
	# v50.9 — ကော်ဖီ order — cup_item (has_coffee=true) လက်ခံ (dish_item မဟုတ်)
	if req_id == "coffee":
		if not bool(item.get("has_coffee")):
			bubble.show_wrong()
			return false
	elif req_id != "" and item.get("dish_id") != null \
			and str(item.get("dish_id")) == req_id:
		pass
	else:
		# မှားတဲ့ dish — bubble အနီပြ + shake ပြီး မလက်ခံ (player က ပုံမှန် ပစ်ချမည်)
		bubble.show_wrong()
		return false
	bubble.show_happy()
	item.drop(Vector3.ZERO)   # player လက်မှ ပြန်ထုတ် (reparent scene + held=false)
	item.freeze = true
	item.reparent(self)       # ဖောက်သည် ကိုင်ဆောင် — စားပြီး ပျောက်သည်
	item.position = Vector3(0.3, 1.0, 0.2)
	item.linear_velocity = Vector3.ZERO
	item.angular_velocity = Vector3.ZERO
	_carried = item
	state = CustomerState.EATING
	_wait_timer.start(eat_time)
	return true


func station_hint() -> String:
	# player.gd hint အတွက် — order စောင့်နေစဉ် "Serve" / မဟုတ်ရင် အလွတ်
	return "Serve" if state == CustomerState.ORDERING else ""


func _finish_eating() -> void:
	# စားပြီး — dish ပျောက်သွားသည် + ငွေရှင်း + ဆိုင်မှ ထွက်သည်
	if _carried != null and is_instance_valid(_carried):
		_carried.queue_free()
	_carried = null
	# Core Loop (Step 2.4) — ငွေရှင်းခြင်း — dish စျေး ဆိုင်ဝင်ငွေ (economy.gd)
	# v50.15 — Truck — queue_service.customer_paid (spot multiplier ပါ)
	if manager != null and manager.has_method("customer_paid"):
		manager.customer_paid(meal_price)
	# v50.15 — Truck queue — ရပ်တည်စား — stand tween မလို
	if queue_mode:
		_begin_leaving()
		return
	# ခုံမှ ရပ် — ခြေ ပြန်ညှိ + စားရန်နေရာသို့ ပြန်ပြီးမှ လမ်းလျှောက်
	# Phase 6 Part 3 — tween (process-time) အတွက် interpolation ပိတ်သည်
	physics_interpolation_mode = Node3D.PHYSICS_INTERPOLATION_MODE_OFF
	var tw := create_tween()
	tw.tween_property(_visual, "position:y", 0.0, 0.2)
	tw.parallel().tween_property(self, "global_position", _eat_spot, 0.25)
	tw.tween_callback(_stand_up)


func _stand_up() -> void:
	$Visual/LegL.rotation.x = 0.0
	$Visual/LegR.rotation.x = 0.0
	# Phase 6 Part 3 — လမ်းလျှောက်မည် — interpolation ပြန်ဖွင့် + reset
	physics_interpolation_mode = Node3D.PHYSICS_INTERPOLATION_MODE_INHERIT
	reset_physics_interpolation()
	_begin_leaving()


func _begin_leaving() -> void:
	state = CustomerState.LEAVING
	bubble.hide_bubble()
	# v50.15 — Truck queue — straight-line ထွက် (DOOR waypoints မလို)
	if queue_mode:
		if manager != null and manager.has_method("release_spot"):
			manager.release_spot(self)
		_queue_target = queue_exit
		return
	if manager != null:
		manager.release_spot(self)   # ခုံ ပြန်လွှတ် — နောက် ဖောက်သည် ဝင်လာနိုင်သည်
		# v50.2 — ထွက်လမ်း — တံခါးအတွင်း → အပြင် waypoint မှတဆင့် ကိုယ့် spawn နေရာ
		# (ဆိုင်နံရံ မဖြတ်ဘဲ တံခါးဘက်ကနေ သဘာဝကျကျ ထွက်သည်)
		_walk_via([manager.DOOR_WP_IN, manager.DOOR_WP_OUT, manager.exit_target(self)])
	else:
		_walk_to(Vector3(2.5, 0, 5.2))
