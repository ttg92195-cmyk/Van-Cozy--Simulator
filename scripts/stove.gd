# ==============================================================
# Restaurant Simulator 3D — Phase 3 (Cooking Mechanics) + Core Loop (gameplay_loop Step 2.3)
# ချက်ပြုတ် Station — မီးဖိုပေါ်ရှိ ဒယ်အိုး (အပူပေးသည် + ပစ္စည်း လက်ခံသည်)
#
# အလုပ်လုပ်ပုံ:
#   - receive_item() — player.gd က ဒယ်အိုးကို ချိန်ပြီး E နှိပ်လျှင် ခေါ်သည် (duck-typing)
#   - CookArea (Area3D) — ပစ်ချလိုက်သော RigidBody ဒယ်အိုးထဲ ကျရောက်လျှင် လည်း လက်ခံသည်
#   - ပစ္စည်းကို Slot နေရာတွင် freeze ချထားပြီး notify_on_heat() ဖြင့် ချက်စေသည်
#     (ချက်နိုင်သော ပစ္စည်းမဟုတ်လျှင် ဒယ်အိုးထဲ တည်ငြိမ်စွာ ချသာ — မချက်ပါ)
#   - _process() — ချက်နေစဉ်သာ progress bar မွမ်းမံသည် (တစ် frame တိုင်း လုပ်ခြင်း ရှောင်ရန်)
#
# Core Loop (gameplay_loop package Step 2.3) — Menu ချက်ပြုတ်:
#   - လက်ဗလာ + ဒယ်အိုးကို ချိန်ပြီး E — စောင့်နေသော order (ထိုင်ပြီး မှာယူထားသော
#     ဖောက်သည်) ကို အလိုအလျောက် ရွေး၍ dish ချက်သည် (progress bar — v49 bar ပြန်သုံး)
#   - ပြီးလျှင် dish (ပန်းကန်/ခွက် + အစားအရောင်) Slot ပေါ် ပေါ်လာ — Pickable မို့
#     player က ကောက်ယူပြီး ဖောက်သည်ဆီ Serve လုပ်ရသည်
#   - ဒယ်အိုးထဲ လက်ရှိ ပစ္စည်းရှိနေလျှင် (v49 အသားချက်ပုံစံ) menu ချက်မရသေး —
#     အရင်ပစ္စည်း ချက်ပြီးမှ နောက် order ချက်နိုင်သည် (v49 စနစ် မပျက်ရန်)
# ==============================================================
extends Node3D

const MenuData = preload("res://scripts/menu_data.gd")
const DISH_SCENE := preload("res://scenes/dish_item.tscn")

@onready var cook_area: Area3D = $CookArea
@onready var slot: Marker3D = $Slot
@onready var bar_fill: MeshInstance3D = $ProgressBG/ProgressFill

var _on_heat = null    # ဒယ်အိုးထဲ ရှိနေသော ပစ္စည်း (တစ်ခုပါလျှင် နေရာပြည့်)
var _bar_phase := -1   # နောက်ဆုံး bar phase (အရောင် ပြောင်းလဲမှုရှိမှသာ set ရန်)
var _bar_p := -1.0     # နောက်ဆုံး bar တိုးတက်မှု (တူလျှင် set မလုပ်ရန်)

# Core Loop — menu ချက်ပြုတ် state
var _menu_cooking := false
var _menu_progress := 0.0
var _menu_cook_time := 3.0
var _menu_dish := {}


func _ready() -> void:
	cook_area.body_entered.connect(_on_body_entered)


func receive_item(item) -> bool:
	# ဒယ်အိုး နေရာလွတ်မှ လက်ခံသည် (မလွတ်လျှင် false → player က ပုံမှန် ပစ်ချမည်)
	if _on_heat != null:
		return false
	_place_in_slot(item)
	return true


func station_hint() -> String:
	# player.gd hint အတွက် — နေရာလွတ်စဉ် "Put in Pot" / ပြည့်နေလျှင် အလွတ်
	# (Core Loop — ဒယ်အိုးထဲ ချက်နေစဉ် menu hint မနှောင့်နှေးရန် ပြည့်နေပုံစံ ပြသည်)
	return "Put in Pot" if _on_heat == null else ""


func menu_hint() -> String:
	# Core Loop — player.gd လက်ဗလာ hint အတွက် (duck-typing ဖြင့် ခေါ်သည်)
	# "Cook Order" — ချက်နိုင်စဉ် / အခြားအခြေအနေ — အလွတ် (dish က Pickable hint ကိုယ်တိုင် ပြသည်)
	if not _stove_bought() or _menu_cooking or _on_heat != null:
		return ""
	var cust = _find_waiting_customer()
	if cust != null and not _dish_already_available(str(cust.requested_dish.get("id", ""))):
		return "Cook Order"
	return ""


func interact_empty() -> bool:
	# Core Loop (Step 2.3) — player.gd လက်ဗလာ + E — စောင့်နေသော order ချက်စတင်
	# (duck-typing — station အခြားအမျိုးအစားများ မထိခိုက်ရန် ခေါ်သည်)
	if _menu_cooking or _on_heat != null:
		return false
	if not _stove_bought():
		return false
	var cust = _find_waiting_customer()
	if cust == null:
		return false
	var id := str(cust.requested_dish.get("id", ""))
	if _dish_already_available(id):
		return false   # ချက်ပြီး dish ကြမ်းပြင်/ဒယ်အိုးပေါ် ရှိနေသေးလျှင် ထပ်မချက်ရန်
	_menu_dish = MenuData.get_dish_by_id(id)
	if _menu_dish.is_empty():
		return false
	_menu_cooking = true
	_menu_progress = 0.0
	_menu_cook_time = maxf(float(_menu_dish.get("cook_time", 3.0)), 0.1)
	return true


func _find_waiting_customer():
	# group "customer" ထဲ — ထိုင်ပြီး order စောင့်နေသော ဖောက်သည် (အစောဆုံး spawn = အရင် ယူ)
	for c in get_tree().get_nodes_in_group("customer"):
		if is_instance_valid(c) and c.has_method("wants_order") and c.wants_order():
			# v50.9 — ကော်ဖီ order က CoffeeMachine station မှ ဖျော်သည် — မီးဖို က ကျော်
			if str(c.requested_dish.get("id", "")) == "coffee":
				continue
			return c
	return null


func _dish_already_available(id: String) -> bool:
	# ချက်ပြီး dish ထပ်နစ်စေခြင်း ရှောင်ရန် — တူညီသော dish_id ကြမ်းပြင်ပေါ်/ဒယ်အိုးပေါ်
	# လွတ်နေလျှင် true (လက်ထဲ/ဖောက်သည်လက်ထဲ ရှိနေတာ မဖြစ် — အဲဒါ serve မလုပ်ရသေးလို့)
	for d in get_tree().get_nodes_in_group("dish"):
		if is_instance_valid(d) and not bool(d.get("held")) \
				and d.get_parent() == get_tree().current_scene \
				and str(d.get("dish_id")) == id:
			return true
	return false


func _stove_bought() -> bool:
	# v50.15 — Truck mode — Food Truck ဖွင့်ထားစဉ် stove အသုံးပြု်ခွင့်
	# (story အဆင့် မစစ် — truck service active ဖြစ်မှသာ ဤ branch ရောက်သည်)
	if get_tree().get_first_node_in_group("truck_service") != null:
		return true
	# Story — မီးဖို kit ဝယ်ပြီးမှ menu ချက်ရသည် (StoveStation ဖျောက်ထားစဉ် ပိတ်ရန်)
	var story = get_tree().get_first_node_in_group("story")
	if story == null:
		return true
	return bool(story.essentials.get("stove_kit", false))


func _on_body_entered(body) -> void:
	# ပစ်ချထားသော RigidBody ဒယ်အိုးအတွင်း ကျရောက်လာလျှင် လက်ခံခြင်း
	# (ဒယ်အိုးကိုယ်ရဲ့ StaticBody ကို `is RigidBody3D` ဖြင့် လျစ်လျူရှုသည်)
	if _on_heat == null and body is RigidBody3D:
		_place_in_slot(body)


func _physics_process(_delta: float) -> void:
	# ဒယ်အိုးထဲ ပစ္စည်း ပြန်ကောက်သွားမှုကို parent ပြောင်းလဲမှုဖြင့် စစ်ဆေးခြင်း
	# (ကောက်ယူလျှင် pickable.pick_up → HoldPoint အောက် reparent → parent ≠ current_scene)
	# (Area3D overlap အပေါ် မမှီခိုရန် — frozen RigidBody ကို area က ယုံကြည်စိတ်ချစွာ မဖော်ပြနိုင်လို့)
	if _on_heat != null and _on_heat.get_parent() != get_tree().current_scene:
		var it = _on_heat
		_on_heat = null
		if it.has_method("notify_off_heat"):
			it.notify_off_heat()


func _place_in_slot(item) -> void:
	_on_heat = item
	# လက်ထဲမှ ချလျှင် scene root သို့ ပြန်ထည့်ခြင်း (pickable.drop ရဲ့ reparent logic ပြန်သုံး)
	if item.get_parent() != get_tree().current_scene:
		item.drop(Vector3.ZERO)
	# ဒယ်အိုးအပေါ် တည်ငြိမ်စွာ ချထားခြင်း (freeze — တောက်ကျ မစေရ)
	item.freeze = true
	item.global_position = slot.global_position
	item.global_rotation = Vector3.ZERO
	item.linear_velocity = Vector3.ZERO
	item.angular_velocity = Vector3.ZERO
	# ချက်နိုင်သော ပစ္စည်းလျှင် အပူပေးခြင်း (has_method duck-typing — class မထည့်ရန်)
	if item.has_method("notify_on_heat"):
		item.notify_on_heat()


func _process(delta: float) -> void:
	# ချက်နေစဉ်သာ progress bar မွမ်းမံခြင်း (လုပ်စရာမရှိစဉ် frame work သုည)
	var phase := -1
	var p := 0.0
	if _menu_cooking:
		# Core Loop — menu dish ချက်နေခြင်း — v49 progress bar ပြန်သုံး (အစိမ်း)
		_menu_progress += delta / _menu_cook_time
		phase = 0
		p = clampf(_menu_progress, 0.0, 1.0)
		if _menu_progress >= 1.0:
			_menu_cooking = false
			_spawn_dish()
	elif _on_heat != null and _on_heat.has_method("get_cook_progress"):
		phase = int(_on_heat.get_cook_phase())
		p = float(_on_heat.get_cook_progress())
	# scale — တန်ဖိုးပြောင်းလဲမှုရှိမှသာ set ခြင်း
	if absf(p - _bar_p) > 0.002:
		_bar_p = p
		var sp := maxf(p, 0.001)
		bar_fill.scale = Vector3(sp, 1.0, 1.0)
		# ဘယ်ဘက်မှ ညာသို့ ဖြည့်တက်အောင် ရွှေ့ခြင်း (fill width 0.51 → half 0.255)
		bar_fill.position.x = -0.255 * (1.0 - sp)
	# phase/အရောင် — ပြောင်းလဲမှုရှိမှသာ set ခြင်း
	if phase != _bar_phase:
		_bar_phase = phase
		var m: StandardMaterial3D = bar_fill.material_override
		if m != null:
			m.albedo_color = Color(0.9, 0.25, 0.2) if phase == 1 else Color(0.3, 0.85, 0.35)


func _spawn_dish() -> void:
	# Core Loop — ချက်ပြီး dish (ပန်းကန်/ခွက် + အစားအရောင်) — Slot ပေါ် ပေါ်လာသည်
	# (Pickable — player က ကောက်ယူပြီး ဖောက်သည်ဆီ Serve လုပ်ရမည်)
	var dish = DISH_SCENE.instantiate()
	MenuData.setup_dish(dish, _menu_dish)
	var root := get_tree().current_scene
	if root == null:
		root = self
	root.add_child(dish)
	dish.global_position = slot.global_position + Vector3(0, 0.04, 0)
	dish.reset_physics_interpolation()

