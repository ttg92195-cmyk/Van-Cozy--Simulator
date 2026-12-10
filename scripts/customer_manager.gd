# ==============================================================
# Restaurant Simulator 3D — Core Loop (gameplay_loop package Step 2.1 + 2.4)
# ဖောက်သည် စီမံခန့်ခွဲမှု — spawn (လွတ်သော စားပွဲရှိမှသာ) + စားရန်နေရာ ခွဲဝေ +
# အသားစိမ်း ပြန်ဖြည့် (v49 — Phase 5 Upgrade အကျိုးဆက်များ အပြည့်အစုံ ချန်ထားသည်)
#
# Core Loop ပြောင်းလဲမှု —
#   - ဖောက်သည် ကောင်တာမှာ မှာယူစရာ မလိုတော့ပါ — spawn ပြီးလျှင် လွတ်သော
#     စားပွဲဆီ တိုက်ရိုက် လမ်းလျှောက်ပြီး ထိုင်ကာ Order Bubble ပြသည် (customer.gd)
#   - ခုံ အားလုံး occupied / story နှင့် မဖွင့်ရသေးလျှင် spawn မလုပ် (timer ပြန်စစ်သည်)
#   - ဖောက်သည် ထွက်သွားပြီး ခုံပြန်လွတ်လျှင် — နောက် ဖောက်သည် ၂ စက္ကန့်အတွင်း ဝင်လာသည်
#
# NavRegion — game စတင်ရာတွင် physics raycast grid (0.25m cells) ဖြင့်
# procedural navmesh တည်ဆောက်သည် → နံရံ/စားပွဲ/ကုလားထိုင်များ ရှောင်ပြီး
# လမ်းကြောင်းများ ယုံကြည်စိတ်ချရစွာ ရသည်
# ==============================================================
extends Node3D

const CUSTOMER_SCENE := preload("res://scenes/customer.tscn")
const MEAT_SCENE := preload("res://scenes/item_meat.tscn")

# Phase 6 Part 3 — navmesh grid နယ်နိမိတ် — ဆိုင်အတွင်း + တံခါးပလက်ဖောင်း +
# ဆိုင်ရှေ့ ပလက်ဖောင်းတလျှောက် (x ±13m, z မီးဖိုချောင်မှ ကားလမ်းစအထိ)
const NAV_MIN_X := -13.0
const NAV_MAX_X := 13.0
const NAV_MIN_Z := -3.0
const NAV_MAX_Z := 6.0

# v50.2 — ရှေ့နံရံ slab plane (interior z 3.0..3.1 + outer 3.1..3.2) နှင့် တံခါးဝ gap
# (main.tscn WallFront* boxes — တံခါး header အောက် x 1.9..3.1) — raycast က solid
# အတွင်းမှ စတင်လို့ နံရံ bottom-face (y≈0) ထိမိတာမို့ နံရံ cells ကို plane နဲ့ အတိအကျ ပိတ်သည်
# (မှန် GlassWin များလည်း ဒီ plane ထဲပါ — တံခါး gap အပြင် ဖြတ်မဝင်နိုင်)
const FRONT_WALL_Z0 := 2.98
const FRONT_WALL_Z1 := 3.22
const DOOR_GAP_X0 := 1.95   # cell-center စစ်သည် — agent radius (0.15) margin ပါ
const DOOR_GAP_X1 := 3.05

# ---- နေရာအမှတ်များ ----
const ORDER_SPOT := Vector3(-3.7, 0, 0.2)      # ကောင်တာရှေ့ အော်ဒါမှာရန် (v35 — POSCounter အနောက်နံရံဘေး)
const EXIT_SPOT := Vector3(2.5, 0, 5.2)        # ဆိုင်အပြင် ထွက်ရန်
# Phase 6 Part 3 — မြို့ပြ spawn နေရာများ — တံခါးရှေ့ + ပလက်ဖောင်း အစွန်း ၂ ဘက်
# (ဖောက်သည်များ လမ်းပေါ်ကနေ ပလက်ဖောင်းတလျှောက် လမ်းလျှောက်လာပြီး ဆိုင်ထဲ ဝင်သည်)
const SPAWN_SPOT := Vector3(2.5, 0, 5.0)       # တံခါးအပြင် (ပင်မ)
var spawn_spots: Array[Vector3] = [
	Vector3(2.5, 0, 5.0),    # တံခါးရှေ့
	Vector3(-9.0, 0, 4.2),   # ပလက်ဖောင်း အနောက်အစွန်း (StreetLampWest အနီး)
	Vector3(9.0, 0, 4.2),    # ပလက်ဖောင်း အရှေ့အစွန်း
]
const MEAT_SPOT := Vector3(1.2, 1.01, -6.6)  # KitchenTop (Open Kitchen) — အသားစိမ်း ပြန်ဖြည့်ရန်

# v50.2 — တံခါးဝ waypoints — ဖောက်သည် ဝင်/ထွက်လမ်းက တံခါးအလယ် (x 2.5) ကြားမှ ဖြစ်စေရန်
# (main.tscn တံခါး gap x 1.9..3.1 — nav funnel ရဲ့ grid ထောင့်ဖြတ်မှု ရှောင်ရန်
#  အတွင်း/အပြင် အမှတ်နှစ်ခုကြား လမ်းက တံခါးအတိုင်း ဖြောင့်ဖြောင့် ဖြစ်သည်)
const DOOR_WP_OUT := Vector3(2.5, 0, 3.6)   # တံခါးရှေ့ (ဆိုင်အပြင် — ပလက်ဖောင်း)
const DOOR_WP_IN := Vector3(2.5, 0, 2.7)    # တံခါးနောက် (ဆိုင်အတွင်း)
# Phase 6 — စားရန်နေရာများ — ခုံနီးပါး (straight-line ခုံဆီ ရောက်အောင် စီစဉ်ထားသည်)
# Story — spot တိုင်းမှာ စားပွဲ ဝယ်ပြီးမှသာ ဖွင့်သည် (pick_eat_spot → _spot_enabled)
# spot0 = Table1 (table_kit) / spot1 = Table2 (Table+1 ၁ ကြိမ်) / spot2 = Table3 (၂ ကြိမ်)
# spot3 = Table5 bistro (၃ ကြိမ်) / spot4 = Table6 bistro (၄ ကြိမ်) — v50.4
var eat_spots: Array[Vector3] = [Vector3(-1.5, 0, 0.7), Vector3(0.2, 0, 0.7), Vector3(-0.3, 0, 2.85),
		Vector3(-1.42, 0, 0.5), Vector3(-1.42, 0, 1.7)]
# spot → ထိုင်မည့် ခုံ (Chair1/3/5 အထိုင်နေရာများ / bistro ChairN1/N3)
var spot_chairs := {
	Vector3(-1.5, 0, 0.7): Vector3(-1.5, 0, 0.05),
	Vector3(0.2, 0, 0.7): Vector3(0.2, 0, 0.05),
	Vector3(-0.3, 0, 2.85): Vector3(-0.3, 0, 2.45),
	Vector3(-1.42, 0, 0.5): Vector3(-2.07, 0, 0.5),
	Vector3(-1.42, 0, 1.7): Vector3(-2.07, 0, 1.7),
}
# spot → မျက်နှာမူမည့် စားပွဲ (ထိုင်ပြီး စားပွဲဆီ မျက်နှာမူရန်)
var spot_tables := {
	Vector3(-1.5, 0, 0.7): Vector3(-1.5, 0, -0.6),
	Vector3(0.2, 0, 0.7): Vector3(0.2, 0, -0.6),
	Vector3(-0.3, 0, 2.85): Vector3(-0.3, 0, 1.6),
	Vector3(-1.42, 0, 0.5): Vector3(-2.7, 0, 0.5),
	Vector3(-1.42, 0, 1.7): Vector3(-2.7, 0, 1.7),
}

# ---- ချိန်ညှိနိုင်သော တန်ဖိုးများ ----
@export var auto_spawn := true
@export var first_spawn_delay := 3.0   # game စတင်ပြီး ပထမ ဖောက်သည် လာမည့်ချိန်
@export var spawn_interval := 8.0      # ဖောက်သည်အသစ်များ ကြားချိန်
@export var max_customers := 3         # v50.3 — အများဆုံး ဖောက်သည် (upgrade များ တိုးနိုင်)
# v50.3 — hard cap — ဆိုင်ထဲ တစ်ပြိုင်နက် ဖောက်သည် အများဆုံး ၃ ယောက်
# (extra_table / marketing upgrade များ max_customers ကို ထပ်တိုးစေကာမူ
#  ၃ ယောက်အထိသာ ဝင်လာစေရန် — spawn_customer မှာ mini() clamp ဖြင့် စစ်သည်)
const MAX_CONCURRENT := 3
@export var meat_max := 2              # အသားစိမ်း အများဆုံး (KitchenTop ပေါ်)
@export var meat_respawn_time := 6.0   # အသားစိမ်း စစ်ဆေးကာလ

var _reserved := {}   # စားရန်နေရာ ချန်ထားမှု (spot → customer)
var _spawn_timer: Timer
var _meat_timer: Timer
var meat_enabled := false   # Story — အသားဗန်း ဝယ်ပြီးမှ အသား ပြန်ဖြည့်စနစ် ဖွင့်သည်


func _ready() -> void:
	_spawn_timer = Timer.new()
	_spawn_timer.timeout.connect(_try_spawn)
	add_child(_spawn_timer)
	_meat_timer = Timer.new()
	_meat_timer.timeout.connect(_try_spawn_meat)
	add_child(_meat_timer)
	# Phase 5 — Economy upgrade signals — ခလုတ်နှိပ်လျှင် အကျိုးဆက် ကျင့်သုံးရန်
	var eco: Node = get_node_or_null("../Economy")
	if eco != null and eco.has_signal("upgrade_bought"):
		eco.upgrade_bought.connect(_on_upgrade_bought)
	# navmesh bake ကို frame နောက်တစ်ချက် ညှို့၍ လုပ်သည် (scene အပြည့်အစည်း ပြင်ဆင်ရန်)
	_startup.call_deferred()


func _startup() -> void:
	# scene အပြည့်အစည်း ပြင်ဆင်ရန် နှစ် frame စောင့်ပြီး navmesh တည်ဆောက်ခြင်း
	# (Story — spawn timer များကို ဒီမှာ မစတင်ရအုံး — story.set_shop_open() က ဖွင့်သည်)
	await get_tree().physics_frame
	await get_tree().physics_frame
	# v50.2 FIX — navmesh build ကို idle (process) context ထဲ ရွှေ့သည် —
	# physics-frame callback ထဲမှာ region mesh အစားထိုး + map_force_update ခေါ်လျှင်
	# map sync တစ်ခါ ပျက်သွားပြီး dirty မဖြစ်တော့လို့ map အလွတ် ကျန်နေသည်
	# (ဖောက်သည် nav path မရ → straight-line fallback → နံရံဖြတ်ဝင် bug ရင်းမြစ်)
	await get_tree().process_frame
	_build_navmesh()


func set_shop_open(open: bool) -> void:
	# Story — ဆိုင်ဖွင့်/ပိတ် — ဖောက်သည် spawn စနစ် ဖွင့်/ပိတ်
	auto_spawn = open
	if open:
		_spawn_timer.start(2.0)   # ဆိုင်ဖွင့်ပြီး ၂ စက္ကန့်တွင် ပထမ ဖောက်သည် ဝင်သည်
		_meat_timer.start(meat_respawn_time)
	else:
		_spawn_timer.stop()
		_meat_timer.stop()


func _build_navmesh() -> void:
	# Navmesh — procedural (physics raycast grid ဖြင့် ကိုယ်တိုင် တည်ဆောက်ခြင်း)
	#
	# ဘာကြောင့် bake မသုံးသနည်း — Godot 4.5 ရဲ့ Recast runtime bake သည်
	# အဆောက်အအုံ ထပ်နေသော ဤ greybox scene တွင် walkable islands များ ပြတ်တောက်
	# နေသည် (physics အရ လမ်းကြောင်း ကျယ်ကျယ် ရှိနေလည်း polygon seam များကြောင့်
	# path မရသည်)။ အစား — 0.25m grid တစ်လုံးချင်းစီကို raycast ဖြင့် စစ်ပြီး
	# လမ်းသွားနိုင်တဲ့ cell များကို quad polygon များ ဖန်တီးသည် → 100% ယုံကြည်စိတ်ချရ။
	# (Phase 5 — စားပွဲအသစ် ထည့်လျှင် ဤ function ကို ပြန်ခေါ်ကာ rebuild လုပ်သည်)
	var nm := NavigationMesh.new()
	var verts := PackedVector3Array()
	var quads: Array = []   # [[i0, i1, i2, i3], ...]
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	# Phase 6 Part 3 — grid နယ်နိမိတ် ဆိုင်ရှေ့ ပလက်ဖောင်း (x ±13m) အထိ ချဲ့သည်
	# (ကားလမ်း z 5.6 မှစ — ဖောက်သည် ပလက်ဖောင်းပေါ်တွင်သာ သွားသည်)
	var z := NAV_MIN_Z
	while z < NAV_MAX_Z:
		# cell တစ်လုံးချင်း quad — အနီးစပ် cells များ edge (vertex အတိအကျတူ)
		# မျှဝေလို့ nav server က အလိုအလျောက် ချိတ်ဆက်သည်
		# (row-merge လုပ်လျှင် row များကြား edge မတူ → islands ဖြစ်သည်)
		var x := NAV_MIN_X
		while x < NAV_MAX_X:
			var cx := x + 0.125
			var cz := z + 0.125
			if _cell_walkable(space, cx, cz) and not _wall_plane_block(cx, cz):
				quads.append([x, x + 0.25, z, z + 0.25])
			x += 0.25
		z += 0.25
	# အစီအစဉ် အရေးကြီး — vertices အားလုံး အရင် သတ်မှတ်ပြီးမှ polygon indices များ ထည့်သည်
	# v50.2 FIX — vertex အစဉ်ကို (x0,z0)→(x0,z1)→(x1,z1)→(x1,z0) ပြောင်းသည် —
	# အရင် အစဉ် ((x0,z0)→(x1,z0)→(x1,z1)→(x0,z1)) မှာ face normal က -Y (အောက်မျက်နှာ)
	# ဖြစ်နေလို့ nav server က polygon အားလုံး ဖျက်ဆီးပစ်သည် → map အလွတ် →
	# ဖောက်သည် straight-line fallback ဖြင့် နံရံဖြတ်ဝင်ခြင်း ( Phase 6 bug )
	for q in quads:
		verts.append(Vector3(q[0], 0, q[2]))   # (x0, z0)
		verts.append(Vector3(q[0], 0, q[3]))   # (x0, z1)
		verts.append(Vector3(q[1], 0, q[3]))   # (x1, z1)
		verts.append(Vector3(q[1], 0, q[2]))   # (x1, z0)
	nm.vertices = verts
	for i in range(quads.size()):
		var base := i * 4
		nm.add_polygon(PackedInt32Array([base, base + 1, base + 2, base + 3]))
	# region ကို ပြန်သတ်မှတ်ရင်း server sync လုပ်ခြင်း
	$NavRegion.navigation_mesh = nm
	# v50.2 FIX — edge connection margin (default 1.0m) ကို 0.05 သို့ လျှော့သည် —
	# margin ကြီးလျှင် ပိတ်ထားသော cell ကျော် synthetic edge bridge များ ချိတ်သည်
	# (တံခါးဘေး နံရံထောင့်ကို ဖြတ်သန်းသော path segment ဖြစ်သည် — walk sampling မှာ
	# နံရံ slab အတွင်း မှတ်များ ရှိနေရန် အကြောင်းရင်း)။ grid quads များသည် vertex
	# အတိအကျ မျှဝေလို့ margin 0 ဖြစ်စေကောင်း — 0.05 က လုံခြုံစွာ ချိတ်ဆက်သည်။
	NavigationServer3D.map_set_edge_connection_margin(get_world_3d().navigation_map, 0.05)
	# path query များ ချက်ချင်း အလုပ်လုပ်ရန် — map ကို ယခုဖြစ်စေ sync လုပ်ခြင်း
	# (force update မလုပ်ရင် နောက်ရှိ frames အထိ path မရနိုင်)
	NavigationServer3D.map_force_update(get_world_3d().navigation_map)


## v50.2 — နံရံ/မှန် plane cells ပိတ်ခြင်း — ရှေ့နံရံ slab (z 2.98..3.22) ထဲက cells များသည်
## တံခါးဝ gap (x 1.95..3.05) မှလွဲပြီး အားလုံး ပိတ်; ဘယ်/ညာ နံရံ slabs (|x| 5.98..6.22,
## z ≤ 3.2) လည်း ပိတ် — ဖောက်သည် ဝင်/ထွက်လမ်းက တံခါးဝ ထဲကသာ ဖြစ်စေရန်
func _wall_plane_block(cx: float, cz: float) -> bool:
	if cz > FRONT_WALL_Z0 and cz < FRONT_WALL_Z1:
		return cx < DOOR_GAP_X0 or cx > DOOR_GAP_X1
	if cz < 3.22 and absf(cx) > 5.98 and absf(cx) < 6.22:
		return true
	return false


func _cell_walkable(space: PhysicsDirectSpaceState3D, cx: float, cz: float) -> bool:	# cell တစ်လုံး လမ်းသွားနိုင်မှု — အထက်မှ အောက်သို့ raycast ဖြင့် စစ်ခြင်း:
	# floor/door path top (y ≈ 0) ကို တွေ့လျှင် walkable / ပစ္စည်းတုံး (y ≥ 0.4)
	# ကို တွေ့လျှင် မလျှောက်နိုင်။ items/player (dynamic bodies) ကို ချန်လှပ်သည်။
	# မှတ်ချက် — CSG use_collision ray hit သည် CSGBox3D node ကို ပြန်သည်
	# (internal StaticBody မဟုတ်) — static world အဖြစ် y ဖြင့် စစ်သည်။
	var from := Vector3(cx, 1.6, cz)
	# အရေးကြီး — ray end ကို floor top (y=0) အောက် -0.1 အထိ ထားရမည်
	# (y 0.02 ထားလျှင် floor top နဲ့ 2cm ကွာလို့ မထိပါ)
	var to := Vector3(cx, -0.1, cz)
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.collision_mask = 1
	# v50.2 FIX — hit_from_inside — ray က နံရံ/မှန် (နံရံ y 0..3 / မှန် y 0.9..2.2)
	# အတွင်းမှ စတင်လျှင် ထို solid ကိုပဲ hit အဖြစ် သတ်မှတ်သည် (hit position = ray origin
	# y 1.6 ≥ 0.06 → cell ပိတ်)။ မထည့်ရင် နံရံ/မှန်ကို ကျော်ပြီး အောက် floor ထိမိလို့
	# နံရံ cells walkable ဖြစ်နေသည် → ဖောက်သည် နံရံ/မှန်ဖြတ်ဝင်ထွက် (bug)။
	# တံခါးဝ gap (x 1.9..3.1 — header y 2.2 အောက်) မှာ origin လေထဲဖြစ်လို့
	# floor hit → walkable ဆက်ရှိသည် ✓
	q.hit_from_inside = true
	for i in range(3):
		var hit := space.intersect_ray(q)
		if not hit.has("collider"):
			return false   # floor မရှိ (ဆိုင်အပြင်)
		var c = hit["collider"]
		if c is RigidBody3D or c is CharacterBody3D:
			q.exclude.append(c.get_rid())   # item/player — ဖြတ်သွားစေခြင်း
			continue
		return hit["position"].y < 0.06   # static world (CSG တုံးများ)
	return false


func stop_spawning() -> void:
	# (test/debug အတွက်) — အလိုအလျောက် spawn စနစ်များ ရပ်တန့်ခြင်း
	auto_spawn = false
	_spawn_timer.stop()
	_meat_timer.stop()


func _try_spawn() -> void:
	if auto_spawn:
		spawn_customer()


func spawn_customer():
	# ဖောက်သည်အသစ် ဖန်တီး — Core Loop — လွတ်သော စားပွဲ ရှိမှသာ ခေါ်သည်
	# (ခုံ အားလုံး occupied / story နှင့် မဖွင့်ရသေးလျှင် null — timer နောက်ထပ် ပြန်စစ်မည်)
	# Phase 6 Part 3 — spawn နေရာ ကျပန်း (တံခါးရှေ့ / ပလက်ဖောင်း အစွန်းနှစ်ဘက်)
	var count := 0
	for c in get_children():
		if c is CharacterBody3D:
			count += 1
	# v50.3 — ကန့်သတ် = mini(max_customers, MAX_CONCURRENT) — upgrade ဘယ်လောက်ပင်
	# တိုးစေ ဆိုင်ထဲ တစ်ပြိုင်နက် ၃ ယောက်အထိသာ ခွင့်ပြုသည်
	if count >= mini(max_customers, MAX_CONCURRENT):
		return null
	if not has_free_spot():
		return null
	var spot: Vector3 = spawn_spots[randi() % spawn_spots.size()]
	var cust = CUSTOMER_SCENE.instantiate()
	add_child(cust)
	cust.global_position = spot
	# spawn တန်းရောက် — interpolation အရင်နေရာမှ မဆွဲငင်ရန် reset
	cust.reset_physics_interpolation()
	cust.manager = self
	cust.home_spot = spot   # ထွက်ချိန် ကိုယ်လာရာ ပလက်ဖောင်းနေရာသို့ ပြန်လမ်းလျှောက်ရန်
	# Core Loop — လွတ်သော စားပွဲ ချန်ထားပြီး တန်း ထိုင်ရန် လမ်းလျှောက်စေသည်
	# (Story — ဝယ်ပြီး စားပွဲများသာ ရွေးသည် — pick_eat_spot → _spot_enabled)
	var eat_spot = pick_eat_spot(cust)
	if eat_spot == null:
		cust.queue_free()   # ကြားထဲ ခုံ ပြည့်သွားလျှင် — ဖျက်သိမ်း (နောက် timer မှာ ပြန်ခေါ်မည်)
		return null
	cust.begin_seat(eat_spot)
	return cust


func exit_target(customer) -> Vector3:
	# Phase 6 Part 3 — ထွက်ရန်နေရာ — ကိုယ့် spawn နေရာ (မသိရလျှင် တံခါးရှေ့)
	if customer == null or customer.home_spot == Vector3.ZERO:
		return EXIT_SPOT
	return customer.home_spot


func spot_chair(spot: Vector3) -> Vector3:
	# Phase 6 — စားရန်နေရာအတွက် ထိုင်မည့် ခုံ (မြေပုံ မရှိလျှင် spot ကိုပဲ ပြန်သည်)
	return spot_chairs.get(spot, spot)


func spot_table(spot: Vector3) -> Vector3:
	# Phase 6 — စားရန်နေရာအတွက် စားပွဲ (မျက်နှာမူရန်)
	return spot_tables.get(spot, Vector3.ZERO)


func pick_eat_spot(customer):
	# စားရန်နေရာ ချန်ထားခြင်း — ဝယ်ပြီးသော စားပွဲ နေရာများသာ ပေးသည် (Story)
	# Core Loop — လွတ်သော နေရာ မရှိလျှင် null ပြန်သည် (spawn မလုပ်ရန်)
	for i in range(eat_spots.size()):
		var spot: Vector3 = eat_spots[i]
		if _reserved.has(spot) or not _spot_enabled(i):
			continue
		_reserved[spot] = customer
		return spot
	return null


func has_free_spot() -> bool:
	# Core Loop — spawn မလုပ်မီ လွတ်သော စားပွဲ ရှိလား စစ်ခြင်း
	for i in range(eat_spots.size()):
		if not _reserved.has(eat_spots[i]) and _spot_enabled(i):
			return true
	return false


func _spot_enabled(i: int) -> bool:
	# Story — spot နေရာ ဖွင့်မှု — 0=Table1 (table_kit) / 1=Table2 (Table+1 ၁ ကြိမ်) /
	# 2=Table3 (၂ ကြိမ်) / 3=Table5 bistro (၃ ကြိမ်) / 4=Table6 bistro (၄ ကြိမ်) —
	# runtime ထည့်သော spot များ (Table4+) — အားလုံး ဖွင့်
	match i:
		0:
			return _kit_bought("table_kit")
		1:
			return _extra_tables() >= 1
		2:
			return _extra_tables() >= 2
		3:
			return _extra_tables() >= 3
		4:
			return _extra_tables() >= 4
		_:
			return true


func _kit_bought(id: String) -> bool:
	var story = get_tree().get_first_node_in_group("story")
	if story == null:
		return true   # story မပါရင် (ဟောင်း) — အားလုံး ဖွင့်
	return bool(story.essentials.get(id, false))


func _extra_tables() -> int:
	var eco: Node = get_node_or_null("../Economy")
	if eco == null:
		return 0
	return int(eco.upgrades.get("extra_table", 0))


func release_spot(customer) -> void:
	# ဖောက်သည် ထွက်သွားလျှင် နေရာ ပြန်လွှတ်ခြင်း
	for spot in _reserved.keys():
		if _reserved[spot] == customer:
			_reserved.erase(spot)
	# Core Loop (Step 2.4) — ခုံ ပြန်လွတ်ပြီ — နောက် ဖောက်သည် ဆက်ဝင်လာအောင်
	# spawn စစ်ဆေးမှု ၂ စက္ကန့်အတွင်း အမြန် ခေါ်သည် (ဆိုင် ဖွင့်ထားမှသာ)
	if auto_spawn and _spawn_timer != null:
		_spawn_timer.start(2.0)


func _try_spawn_meat() -> void:
	# အသားစိမ်း အရေအတွက် စစ်ဆေးပြီး လိုအပ်လျှင် ပြန်ဖြည့်ခြင်း
	# Story — အသားဗန်း ဝယ်ပြီး + မီးဖို ရှိပြီးမှသာ ဖြည့်သည် (hidden ကောင်တာပေါ် မကျရန်)
	if not meat_enabled or not auto_spawn or get_tree() == null:
		return
	var kt: Node = get_parent().get_node_or_null("Shop/KitchenTop")
	if kt == null or not kt.visible:
		return
	var raw := 0
	for m in get_tree().get_nodes_in_group("cookable"):
		if is_instance_valid(m) and int(m.get("cook_state")) == 0:
			raw += 1
	if raw >= meat_max:
		return
	spawn_meat()


func spawn_meat():
	# အသားစိမ်းအသစ် ဖန်တီးခြင်း (KitchenTop ပေါ် — ကုန်သွယ်လိုင်း ပြန်ဖြည့်ခြင်းနှင့် တူသည်)
	var meat = MEAT_SCENE.instantiate()
	var shop: Node3D = get_parent().get_node_or_null("Shop")
	if shop == null:
		shop = self
	shop.add_child(meat)
	meat.global_position = MEAT_SPOT
	# Phase 6 Part 3 — spawn reset (interpolation smear ကာကွယ်)
	meat.reset_physics_interpolation()
	return meat


# ==============================================================
# Phase 5 — Economy & Upgrades (ငွေရှင်းခြင်း + ဆိုင်အဆင့်မြှင့်ခြင်း)
# ==============================================================

func customer_paid(amount: int) -> void:
	# ဖောက်သည် စားပြီး ဝင်ငွေ — Economy node (../Economy) ထဲ ထည့်သည်
	var eco: Node = get_node_or_null("../Economy")
	if eco != null and eco.has_method("add_money"):
		eco.add_money(amount)


func _on_upgrade_bought(id: String) -> void:
	# Economy က upgrade ဝယ်ပြီးလို့ သိလာလျှင် — အကျိုးဆက် ကျင့်သုံးခြင်း
	match id:
		"extra_table":
			add_table()
		"fast_stove":
			apply_fast_stove()
		"marketing":
			apply_marketing()


func add_table() -> void:
	# Upgrade — စားပွဲ +1 — Story: ဖျောက်ထားသော စားပွဲစုံ (Table2 → Table3) ပြန်ဖွင့်သည်
	# အားလုံး ဖွင့်ပြီးပြီးလျှင် greybox တုံးများကို runtime မှာ ဖန်တီးသည် (Table4)
	var story = get_tree().get_first_node_in_group("story")
	if story != null and story.reveal_next_table():
		# စားပွဲစုံ ပြန်ဖွင့်ပြီး — ဖောက်သည် ကန့်သတ် +1 + navmesh ပြန်တည်ဆောက်
		max_customers += 1
		_build_navmesh.call_deferred()
		return
	#
	# Phase 6 Part 2 — နေရာ ပြင်ဆင်ချက် — Table4 ကို ညာနံရံဘေး (x 3.35) ရွှေ့သည်
	# (အရင်နေရာ (2.6, 1.6) က တံခါးဝင်ပေါက် x 1.9..3.1 တည့်တည့်ရှေ့မှာ ရှိနေလို့
	#  ဖောက်သည် ဝင်ထွက်ရ ပိတ်ဆို့သည် — နံရံဘေးမှာ စားပွဲထားပြီး တံခါးလမ်းကြောင်း
	#  z 2.4..3.0 ကို လုံးဝ ဖွင့်ပေးသည်)
	var shop: Node3D = get_parent().get_node_or_null("Shop")
	if shop == null:
		return
	var base := Vector3(3.35, 0, 0.9)   # ညာနံရံဘေး — တံခါးလမ်းကြောင်း အပြင်ဘက်
	_add_csg(shop, "Table4_Top", Vector3(0.9, 0.06, 0.9), base + Vector3(0, 0.73, 0))
	_add_csg(shop, "Table4_Pole", Vector3(0.1, 0.7, 0.1), base + Vector3(0, 0.35, 0))
	_add_csg(shop, "Table4_Base", Vector3(0.4, 0.04, 0.4), base + Vector3(0, 0.02, 0))
	_add_csg(shop, "Table4_Cloth", Vector3(0.94, 0.015, 0.94), base + Vector3(0, 0.7725, 0), Color(0.93, 0.91, 0.86))
	# v47 — Table4 greybox များ collision-only (GLB model က visual — Table1-3 tscn နည်းတူ)
	for _t4hn in ["Table4_Top", "Table4_Pole", "Table4_Base", "Table4_Cloth"]:
		shop.get_node(_t4hn).visible = false
	_add_table_model(shop, "Table4_Model", base)
	# ကုလားထိုင် ၂ ခု (အထိုင် + ကျောပိုး + အနက်ရင့် cushion)
	_add_csg(shop, "Chair7_Seat", Vector3(0.42, 0.05, 0.42), base + Vector3(0, 0.45, -0.65))
	_add_csg(shop, "Chair7_Back", Vector3(0.42, 0.45, 0.06), base + Vector3(0, 0.675, -0.835))
	_add_csg(shop, "Chair7_Cushion", Vector3(0.36, 0.04, 0.36), base + Vector3(0, 0.49, -0.65), Color(0.55, 0.16, 0.16))
	_add_csg(shop, "Chair8_Seat", Vector3(0.42, 0.05, 0.42), base + Vector3(0, 0.45, 0.65))
	_add_csg(shop, "Chair8_Back", Vector3(0.42, 0.45, 0.06), base + Vector3(0, 0.675, 0.835))
	_add_csg(shop, "Chair8_Cushion", Vector3(0.36, 0.04, 0.36), base + Vector3(0, 0.49, 0.65), Color(0.55, 0.16, 0.16))
	# GLB ခုံ model ၂ ခု — CSG များက collision အတွက်သာ (Chair1-6 tscn models နည်းတူ)
	# Chair7 — seat z -0.65 (backrest -z ဘက် → yaw PI) / Chair8 — seat z +0.65 (yaw 0)
	_add_chair_model(shop, "Chair7_Model", base + Vector3(0, 0, -0.65), PI)
	_add_chair_model(shop, "Chair8_Model", base + Vector3(0, 0, 0.65), 0.0)
	# စားရန်နေရာ အသစ် (ခုံ8 အနောက်ဘက် — လမ်းသွားနိုင်တဲ့ ကွက်လပ်) + ခုံ/စားပွဲ မြေပုံ
	# + ဖောက်သည် ကန့်သတ် +1
	var spot := Vector3(3.35, 0, 2.45)
	eat_spots.append(spot)
	spot_chairs[spot] = Vector3(3.35, 0, 1.55)
	spot_tables[spot] = base
	max_customers += 1
	# navmesh ပြန်တည်ဆောက် — Table4 ကို အတားအဆီးအဖြစ် သိစေရန် (deferred)
	_build_navmesh.call_deferred()


# GLB ခုံ/စားပွဲ model — v47 polyfork bistro-chair-7c354d + bistro-table-877a6d (bake —
# self-centered real-size — runtime spawn အတွက်)
const CHAIR_MODEL := preload("res://assets/models/shop-chair.glb")
const TABLE_MODEL := preload("res://assets/models/shop-table.glb")


func _add_chair_model(shop: Node3D, chair_name: String, center: Vector3, yaw: float) -> void:
	# ခုံ GLB model ထည့် — wrap node (ခုံအလယ် + rotation) — v47 model က self-centered
	# သဖြင့် child offset (0,0,0) scale 1 — model faces +z (backrest -z) —
	# CSG back (+z) နှင့် ပြောင်းပြန်သဖြင့် yaw + PI
	var wrap := Node3D.new()
	wrap.name = chair_name
	shop.add_child(wrap)
	wrap.position = center
	wrap.rotation = Vector3(0, yaw + PI, 0)
	var model: Node3D = CHAIR_MODEL.instantiate()
	model.name = "Mesh"
	wrap.add_child(model)
	model.position = Vector3(0, 0, 0)
	model.scale = Vector3(1, 1, 1)


func _add_table_model(shop: Node3D, table_name: String, center: Vector3) -> void:
	# v47 — စားပွဲ GLB model ထည့် (Table4 runtime upgrade) — scale = tscn TableN_Model အတူ
	# (0.90 ကျယ် × top 0.78 — plate/cup အမြင့်နဲ့ ကိုက်)
	var model: Node3D = TABLE_MODEL.instantiate()
	model.name = table_name
	shop.add_child(model)
	model.position = center
	model.scale = Vector3(1.286, 1.04, 1.286)


func _add_csg(parent: Node3D, box_name: String, size: Vector3, pos: Vector3, tint: Color = Color(0.72, 0.55, 0.38)) -> void:
	# runtime greybox တုံး — CSGBox3D + use_collision (scene file မလိုပါ)
	var box := CSGBox3D.new()
	box.name = box_name
	box.size = size
	box.position = pos
	box.use_collision = true
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	box.material_override = mat
	parent.add_child(box)


func apply_fast_stove() -> void:
	# Upgrade — ချက်ပြုတ်မြန်ဆန် — cookable.gd ရဲ့ static speed_multiplier ×0.5
	# (static var ဖြစ်လို့ ရှိပြီးသား + အနာဂတ် အသားအားလုံး ချက်ချိန် တစ်ဝက်)
	var cookable_script = load("res://scripts/cookable.gd")
	cookable_script.speed_multiplier = 0.5
	for m in get_tree().get_nodes_in_group("cookable"):
		if is_instance_valid(m):
			m.cook_time = float(m.cook_time) * 0.5
	# ဒယ်အိုး အနီရောင် (မီးပူကြောင်း မြင်သာစေရန်) — material အသစ် ချထားသည်
	# (မျှဝေထားသော material ကို တိုက်ရိုက် မပြင်ရန် — shared resource mutation ရှောင်ရန်)
	var pot: CSGBox3D = get_parent().get_node_or_null("StoveStation/PotBody")
	if pot != null:
		var hot := StandardMaterial3D.new()
		hot.albedo_color = Color(0.55, 0.15, 0.1)
		pot.material = hot


func apply_marketing() -> void:
	# Upgrade — ပရိသတ် ဖိတ်ခေါ် — spawn မြန်ဆန် (8s → 4s) + ကန့်သတ် +1
	# + ချက်ချင်း ဖောက်သည် တစ်ယောက် ခေါ်သည်
	spawn_interval = 4.0
	max_customers += 1
	if _spawn_timer != null:
		_spawn_timer.wait_time = spawn_interval
		if auto_spawn:
			_spawn_timer.start(spawn_interval)
	spawn_customer()
