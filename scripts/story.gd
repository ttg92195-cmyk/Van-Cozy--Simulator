# ==============================================================
# Restaurant Simulator 3D — Story Mode (အဆင့် ၁-၃)
# ဇတ်လမ်းစနစ် — ဆိုင်ခန်း ဝယ်ယူခြင်း → ပစ္စည်း ဝယ်ယူခြင်း → ဆိုင်ဖွင့်ခြင်း
#
# အဆင့် ၁ (BUY_SHOP)   — လမ်းမပေါ်မှ စတင်။ FOR SALE ဆိုင်းဘုတ် (5,000 ks) ကို
#                        လျှောက်သွားပြီး ဝယ်လျှင် တံခါး ဖွင့်ပြီး ဆိုင်ပိုင်ရှင် ဖြစ်သည်
# အဆင့် ၂ (SETUP)     — ဆိုင်ထဲ ဗလာ။ SHOP ခလုတ်နှိပ်ပြီး မီးဖို+ဒယ်အိုး (1,500) /
#                        စားပွဲ+ကုလားထိုင် (1,000) / အသားစိမ်းဗန်း (500) ဝယ်သည်
# အဆင့် ၃ (OPEN_READY) — တံခါးဘေး CLOSED ဆိုင်းဘုတ်ကို နှိပ်ပြီး ဆိုင်ဖွင့်သည်
# အဆင့် ၄ (RUNNING)   — ဖောက်သည်များ ဝင်လာသည် — Upgrade/အလှဆင်များ ဝယ်နိုင်
#
# ပစ္စည်းများကို scene ထဲ ကြိုထားပြီး ဖျောက်/ပိတ်ထားသည် (visible=false +
# use_collision=false) — ဝယ်မှသာ ပြန်ဖွင့်သည် → navmesh ပြန်တည်ဆောက်သည်
# ==============================================================
extends Node

const UIFont = preload("res://scripts/ui_font.gd")

signal phase_changed(phase: int, objective: String)

const SHOP_PRICE := 5000
const KIT_PRICES := {"stove_kit": 1500, "table_kit": 1000, "meat_kit": 500}

# ဇတ်လမ်း အဆင့် ရည်မှန်းချက် စာသားများ (မြန်မာ)
const OBJ_TEXTS := {
	1: "FOR SALE ဆိုင်းဘုတ်ကို လျှောက်သွားပြီး ဆိုင်ခန်း ဝယ်ယူပါ (5,000 ks)",
	2: "SHOP ခလုတ်နှိပ်ပြီး ပစ္စည်းများ ဝယ်ပါ — အသားများ ရေခဲသေတ္တာထဲ အလိုအလျောက် သိမ်းပါမည်",
	3: "တံခါးဘေး CLOSED ဆိုင်းဘုတ်ကို နှိပ်ပြီး ဆိုင်ဖွင့်ပါ!",
	4: "ဖောက်သည်များကို ကျွေးပြီး ဝင်ငွေ စုဆောင်းပါ — SHOP ထဲမှာ Upgrade/အလှဆင်များ ဝယ်နိုင်ပါတယ်",
}

# ဖျောက်ထားမည့် ပစ္စည်း node paths (Main မှ စတင် path) — kit id → paths
const HIDDEN_NODES := {
		"stove_kit": [
				"Shop/Stove_Model",
				"Shop/KitchenCounter",
				"Shop/KitchenTop",
				"Shop/CounterGLB1",
				"Shop/CounterGLB2",
				"Shop/CounterGLB3",
				"Shop/CounterColl",
				"Shop/WallShelf",
				"Shop/Bottle1",
				"Shop/Bottle2",
				"Shop/Bottle3",
				"Shop/CoffeeMachine",
				"Shop/ServePlate",
				"Shop/CoffeeCup1",
				"Shop/CoffeeCup2",
				"Shop/SinkHD",
				"Shop/SinkColl",
				"Shop/ToasterHD",
				"StoveStation/PotBody",
				"StoveStation/PotRim",
				"StoveStation/PotHandleL",
				"StoveStation/PotHandleR"
		],
		"table_kit": [
				"Shop/Table1_Top",
				"Shop/Table1_Pole",
				"Shop/Table1_Base",
				"Shop/Table1_Cloth",
				"Shop/Chair1_Seat",
				"Shop/Chair1_Back",
				"Shop/Chair1_Leg",
				"Shop/Chair1_Cushion",
				"Shop/Chair2_Seat",
				"Shop/Chair2_Back",
				"Shop/Chair2_Leg",
				"Shop/Chair2_Cushion",
				"Shop/Chair1_Model",
				"Shop/Chair2_Model",
				"Shop/Table1_Model",
				"Shop/ItemPlate1",
				"Shop/ItemCup1",
				"Shop/ItemBowl1",
				# v50.4 — စားပွဲအစုံ ဝယ်မှ ထိုင်ခုံများပါ တစ်ပြိုင်နက် ချမည် —
				# CommTable (ကွမ်တောင်းစာပွဲ) + စတူးလ် ၄ + ဘားစတူးလ် ၃
				"Shop/CommTop",
				"Shop/CommLegW",
				"Shop/CommLegE",
				"Shop/CommIslandHD",
				"Shop/DishRackHD",
				"Shop/Stool1_Seat",
				"Shop/Stool1_Leg",
				"Shop/StoolHD1",
				"Shop/StoolHD2",
				"Shop/StoolHD3",
				"Shop/StoolHD4",
				"Shop/StoolBHD1",
				"Shop/StoolBHD2",
				"Shop/StoolBHD3",
				"Shop/Stool2_Seat",
				"Shop/Stool2_Leg",
				"Shop/Stool3_Seat",
				"Shop/Stool3_Leg",
				"Shop/Stool4_Seat",
				"Shop/Stool4_Leg",
				"Shop/StoolB1_Seat",
				"Shop/StoolB1_Leg",
				"Shop/StoolB2_Seat",
				"Shop/StoolB2_Leg",
				"Shop/StoolB3_Seat",
				"Shop/StoolB3_Leg"
		],
		"meat_kit": [
				"Shop/ItemMeat"
		]
}
# Phase 4 အလှဆင် — deco id → paths
const DECO_NODES := {
		"deco_menu": [
				"Shop/POSCounter/MenuBoard"
		],
		"deco_lamps": [
				"Shop/Lamps"
		],
		"deco_flower": [
				"Shop/FlowerPot/Pot",
				"Shop/FlowerPot/Soil",
				"Shop/FlowerPot/Stem",
				"Shop/FlowerPot/Flower",
				"Shop/FlowerPot/Flower2",
				"Shop/FlowerPot/LeafBall"
,
			"Shop/FlowerPot/FlowerPotHD"
		]
}
# Table +1 upgrade — ဖျောက်ထားသော စားပွဲစုံများ (Table2 → Table3 → Table5/6 bistro
# — ပြီးမှ Table4 runtime) — v50.4: bistro စားပွဲ ၂ လုံး (Table5/6 + ChairN1-4) ကိုလည်း
# Table +1 upgrade နဲ့သာ ချမည် (အရင်က FOR SALE အချိန်ကတည်းက အတုအဖြစ် ပေါ်နေတာ)
const TABLE_SETS := [
		[
				"Shop/Table2_Top",
				"Shop/Table2_Pole",
				"Shop/Table2_Base",
				"Shop/Table2_Cloth",
				"Shop/Chair3_Seat",
				"Shop/Chair3_Back",
				"Shop/Chair3_Leg",
				"Shop/Chair3_Cushion",
				"Shop/Chair4_Seat",
				"Shop/Chair4_Back",
				"Shop/Chair4_Leg",
				"Shop/Chair4_Cushion",
				"Shop/Chair3_Model",
				"Shop/Chair4_Model",
				"Shop/Table2_Model",
				"Shop/ItemPlate2",
				"Shop/ItemCup2"
		],
		[
				"Shop/Table3_Top",
				"Shop/Table3_Pole",
				"Shop/Table3_Base",
				"Shop/Table3_Cloth",
				"Shop/Chair5_Seat",
				"Shop/Chair5_Back",
				"Shop/Chair5_Leg",
				"Shop/Chair5_Cushion",
				"Shop/Chair6_Seat",
				"Shop/Chair6_Back",
				"Shop/Chair6_Leg",
				"Shop/Chair6_Cushion",
				"Shop/Chair5_Model",
				"Shop/Chair6_Model",
				"Shop/Table3_Model",
				"Shop/ItemPlate3",
				"Shop/ItemCup3",
				"Shop/ItemBowl2"
		],
		# v50.4 — Table +1 stage 3/4 — bistro စားပွဲ (Table5/6 + bistro chair ၂ ခုစီ) —
		# CSG greyboxes များက coll_only (collision အတွက်သာ — GLB model က visual)
		[
				"Shop/Table5_Top",
				"Shop/Table5_Pole",
				"Shop/Table5_Base",
				"Shop/ChairN1_Seat",
				"Shop/ChairN1_Back",
				"Shop/ChairN1_Leg",
				"Shop/ChairN1_Cushion",
				"Shop/ChairN2_Seat",
				"Shop/ChairN2_Back",
				"Shop/ChairN2_Leg",
				"Shop/ChairN2_Cushion",
				"Shop/Table5_Model",
				"Shop/ChairN1_Model",
				"Shop/ChairN2_Model"
		],
		[
				"Shop/Table6_Top",
				"Shop/Table6_Pole",
				"Shop/Table6_Base",
				"Shop/ChairN3_Seat",
				"Shop/ChairN3_Back",
				"Shop/ChairN3_Leg",
				"Shop/ChairN3_Cushion",
				"Shop/ChairN4_Seat",
				"Shop/ChairN4_Back",
				"Shop/ChairN4_Leg",
				"Shop/ChairN4_Cushion",
				"Shop/Table6_Model",
				"Shop/ChairN3_Model",
				"Shop/ChairN4_Model"
		]
]

var phase := 1
var shop_owned := false
var shop_open := false
var essentials := {"stove_kit": false, "table_kit": false, "meat_kit": false}
var meat_pending := false   # အသားဗန်း ဝယ်ပြီး၊ မီးဖို မရှိသေးလျှင် true (မီးဖိုဝယ်မှ ပြန်ထုတ်)
var _tables_revealed := 0
var _eco = null
var _door_open := false   # တံခါး လက်ရှိ အခြေအနေ (manual open/close tracking)
var _door_tween: Tween    # တံခါး tween (race ကာကွယ် — အသစ် လှည့်မည်ဆိုလျှင် အရင် kill)

@onready var door_pivot: Node3D = get_node("../Shop/DoorPivot")
@onready var door: CSGBox3D = get_node("../Shop/DoorPivot/Door")
# GLB model ရဲ့ door leaf — hinge ပေါ် လှည့်မည့် node (frame မပါ — frame တည်ငြိမ်)
@onready var _door_pivot: Node3D = get_node("../Shop/DoorPivot")
# v50.7 — HD door (door_hd.glb) — frame တည်ငြိမ် (Shop အောက်)၊ leaf ကိုသာ လှည့်သည်
# (frame+leaf တစ်ခုတည်း scene — DoorPivot လည်တာ collision အတွက်သာ)
@onready var _door_leaf_hd: Node3D = get_node_or_null("../Shop/DoorModelHD/door/door_leaf")
var _door_block_until := 0   # Story Part 4 — ပိတ်လို့မရကြောင်း hint အချိန် (msec)
@onready var _fridge: Node3D = get_node_or_null("../Shop/Fridge")
@onready var door_sign_text: Label3D = get_node("../Shop/DoorSign/Text")
@onready var door_sign_board: CSGBox3D = get_node("../Shop/DoorSign/Board")
@onready var sign_board: CSGBox3D = get_node("../City/ShopSign/Board")
@onready var sign_post: CSGCylinder3D = get_node("../City/ShopSign/Post")


func _ready() -> void:
	_eco = get_tree().get_first_node_in_group("economy")
	# 3D ဆိုင်းဘုတ် စာသားများ — မြန်မာ font
	UIFont.apply3d(door_sign_text)
	for line in ["Line1", "Line2", "Line3"]:
		UIFont.apply3d(get_node_or_null("../City/ShopSign/" + line))
	# Story Part 6 — နေရောင်ခြည် beam wedge fix — wall kit GLB panels များ
	# cast_shadow ပိတ်ထားလို့ နေရောင် နံရံဖောက်ဝင်တယ် (left wall ကနေ beam) →
	# WP_ panels အားလုံး (window အပါး) cast_shadow ON
	var _wp_count := 0
	for _wn in get_node("../Shop").get_children():
		if _wn.name.begins_with("WP_"):
			for _nm in _wn.find_children("*", "MeshInstance3D", true, false):
				var _mi := _nm as MeshInstance3D
				if _mi == null:
					continue
				_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				# single-sided mesh — light မြင်ရသော ဘက် cull မခံစေရန် two-sided
				if _mi.mesh != null:
					for _s in range(_mi.mesh.get_surface_count()):
						var _mat: Material = _mi.get_active_material(_s)
						if _mat is BaseMaterial3D:
							var _bm: BaseMaterial3D = _mat as BaseMaterial3D
							if _bm.cull_mode != BaseMaterial3D.CULL_DISABLED:
								var _m2: BaseMaterial3D = _bm.duplicate()
								_m2.cull_mode = BaseMaterial3D.CULL_DISABLED
								_mi.set_surface_override_material(_s, _m2)
				_wp_count += 1
	print("WP_CAST_MESHES=", _wp_count)
	# ဗလာ ဆိုင်ခန်း — ပစ္စည်းအားလုံး ဖျောက် + collision ပိတ်
	for paths in HIDDEN_NODES.values():
		for p in paths:
			_set_node(get_node_or_null("../" + p), false)
	for paths in DECO_NODES.values():
		for p in paths:
			_set_node(get_node_or_null("../" + p), false)
	# Table2/Table3 စားပွဲစုံ (Table +1 upgrade နှင့်အတူ ပြန်ပေါ်မည်)
	for paths in TABLE_SETS:
		for p in paths:
			_set_node(get_node_or_null("../" + p), false)
	_set_phase(1)


# ---- ပစ္စည်း ဖျောက်/ပြ — visible + collision (RigidBody = freeze + layer) ----
func _set_node(n: Node, on: bool) -> void:
	if n == null:
		return
	n.visible = on and not n.get_meta("coll_only", false)   # v47 — coll_only greybox = visual မပြန်ဖွင့် (GLB က visual)
	if n is CSGShape3D:
		n.use_collision = on
	elif n is RigidBody3D:
		if on:
			n.collision_layer = int(n.get_meta("story_layer", 1))
			n.freeze = false
		else:
			n.set_meta("story_layer", n.collision_layer)
			n.collision_layer = 0
			n.freeze = true
	elif n is Node3D:
		# group container (Lamps စသည်) — children အားလုံး
		for c in n.get_children():
			_set_node(c, on)


func _rebuild_navmesh() -> void:
	var mgr = get_node_or_null("../CustomerManager")
	if mgr != null:
		mgr._build_navmesh.call_deferred()


func _set_phase(p: int) -> void:
	phase = p
	phase_changed.emit(p, OBJ_TEXTS[p])


func essentials_complete() -> bool:
	return essentials["stove_kit"] and essentials["table_kit"] and essentials["meat_kit"]


# ================== အဆင့် ၁ — ဆိုင်ခန်း ဝယ်ယူခြင်း ==================
func buy_shop() -> bool:
	if shop_owned or phase != 1:
		return false
	if _eco == null or not _eco.spend(SHOP_PRICE):
		return false
	shop_owned = true
	var sign := get_node("../City/ShopSign")
	sign.visible = false   # ဆိုင်းဘုတ် ဖျောက်
	for c in sign.get_children():
		if c is CSGShape3D:
			c.use_collision = false   # မမြင်ရသော collision ဖယ် (Story Part 3 fix)
	_open_door(false)                             # ဝယ်ပြီး — တံခါး အပိတ် (player ကိုယ်တိုင် ဖွင့်ရမည်)
	_rebuild_navmesh()
	_set_phase(2)
	return true


func _open_door(open: bool) -> void:
	# GLB တံခါး model ရဲ့ door leaf ကို hinge ပေါ် လှည့်ဖွင့်သည်
	# (frame မပါ — frame တည်ငြိမ်။ CSG Door က collision အတွက်သာ — visible=false
	#  ဖြစ်တယောက်လည်း use_collision toggle အလုပ်လုပ်သည်)
	_door_open = open
	var door_snd := get_node_or_null("../Shop/DoorSound")
	if door_snd != null:
		door_snd.play()
	door.use_collision = false
	if _door_tween != null and _door_tween.is_valid():
		_door_tween.kill()
	_door_tween = create_tween()
	# Story Part 3 — အဖွင့် = အတွင်းဘက် (+1.9 rad — ဆိုင်ထဲ ရောက်သွား) / အပိတ် = 0 (အတိအကျ နာနာ ပိတ်)
	var dur := 0.6 if open else 0.35
	_door_tween.tween_property(_door_pivot, "rotation:y", 1.9 if open else 0.0, dur) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if open else Tween.EASE_IN)
	if _door_leaf_hd != null:
		# v50.7 — HD visual leaf ကို collision pivot နဲ့ တစ်ပြိုင်တည်း လှည့် (hinge ကိုက်ညှိပြီးသား)
		_door_tween.parallel().tween_property(_door_leaf_hd, "rotation:y", 1.9 if open else 0.0, dur) \
				.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if open else Tween.EASE_IN)
	if not open:
		# callback အချိန်မှာ တံခါး ပိတ်နေဆဲလျှင်သာ — ကြားထဲ အလျင်ဖွင့်ထားလျှင် မလုပ် (race fix)
		_door_tween.tween_callback(_door_tween_closed)
	else:
		# Story Part 4 — ဖွင့်ပြီး leaf ကိုယ်ထူကိုယ်ထ (collision ON — ဖြတ်သွားမရ)
		_door_tween.tween_callback(_door_tween_opened)


func _door_tween_closed() -> void:
	# tween ပြီးမှ — ယခုတိုင် ပိတ်နေဆဲလျှင်သာ collision ဖွင့် (manual open race ကာကွယ်)
	if not _door_open:
		door.use_collision = true


func _door_tween_opened() -> void:
	# Story Part 4 — ဖွင့်ပြီးသား leaf — collision ON (player ဖြတ်သွားလို့ မရ)
	if _door_open:
		door.use_collision = true


# ================== အဆင့် ၂ — ပစ္စည်း ဝယ်ယူခြင်း ==================
func buy_item(id: String) -> bool:
	if not shop_owned or not essentials.has(id) or essentials[id]:
		return false
	if _eco == null or not _eco.spend(int(KIT_PRICES[id])):
		return false
	essentials[id] = true
	if id == "meat_kit":
		# အသားဗန်း — အသားကို မီးဖို (KitchenTop) ရှိပြီးမှ ပြန်ထုတ်သည်
		# (မီးဖို မရှိသေးလျှင် pending — မီးဖို ဝယ်မှ ပေါ်လာမည် — မြေပြင်ပေါ် မကျရန်)
		var mgr = get_node_or_null("../CustomerManager")
		if mgr != null:
			mgr.meat_enabled = true
		var kt: Node = get_node_or_null("../Shop/KitchenTop")
		if kt != null and kt.visible:
			_reveal_meat()
		else:
			meat_pending = true
	else:
		for p in HIDDEN_NODES[id]:
			_set_node(get_node_or_null("../" + p), true)
		if id == "stove_kit":
			# CookArea (Area3D) ဖွင့် — ဒယ်အိုးထဲ ပစ္စည်း ချလို့ရသည်
			var area: Area3D = get_node_or_null("../StoveStation/CookArea")
			if area != null:
				area.monitoring = true
			# အသားဗန်း အရင်ဝယ်ထားပြီး မီးဖို မရှိသေးလျှင် — ယခု ပြန်ထုတ်
			if meat_pending:
				meat_pending = false
				_reveal_meat()
	_rebuild_navmesh()
	if essentials_complete():
		_set_phase(3)
	return true


func _reveal_meat() -> void:
	var meat = get_node_or_null("../Shop/ItemMeat")
	if meat != null:
		_set_node(meat, true)
		meat.reset_physics_interpolation()


# ================== အဆင့် ၃ — ဆိုင်ဖွင့်ခြင်း ==================
func toggle_open() -> bool:
	if not shop_owned or not essentials_complete():
		return false
	shop_open = not shop_open
	var mgr = get_node_or_null("../CustomerManager")
	if shop_open:
		door_sign_text.text = "OPEN"
		door_sign_text.modulate = Color(0.12, 0.62, 0.18, 1)
		# Story Part 3 — တံခါး ဆိုင်ဖွင့်/ပိတ်နဲ့ မဆက်စပ်တော့ (player ကိုယ်တိုင် ဖွင့်/ပိတ်)
		if mgr != null:
			mgr.set_shop_open(true)   # ၂ စက္ကန့်အတွင်း ပထမ ဖောက်သည်
		if phase == 3:
			_set_phase(4)
	else:
		door_sign_text.text = "CLOSED"
		door_sign_text.modulate = Color(0.75, 0.12, 0.1, 1)
		if mgr != null:
			mgr.set_shop_open(false)
	return true


# ================== Phase 4 — စားပွဲအသစ် (Table +1) ==================
func reveal_next_table() -> bool:
	# ဖျောက်ထားသော စားပွဲစုံ (Table2 → Table3) ပြန်ဖွင့် — ပြီးရင် false (Table4 runtime သုံး)
	if _tables_revealed >= TABLE_SETS.size():
		return false
	for p in TABLE_SETS[_tables_revealed]:
		_set_node(get_node_or_null("../" + p), true)
	_tables_revealed += 1
	return true


# ================== Player interact (duck-typing စည်းမျဉ်း) ==================
func story_target(hit: Node) -> Node:
	# RayCast hit → story interact node (FOR SALE / DoorSign / တံခါး / ရေခဲသေတ္တာ)
	if hit == null:
		return null
	# Pickable ပစ္စည်း — story မဟုတ် (fridge အတွင်း အသား တိုက်ရိုက် ကောက်ခွင့်)
	if hit is RigidBody3D and hit.has_method("pick_up"):
		return null
	if hit == sign_board or hit == sign_post:
		return sign_board
	if hit == door_sign_board:
		return door_sign_board
	# တံခါး / ရေခဲသေတ္တာ — ancestor walk
	var n = hit
	while n != null:
		if n == door or n == _door_pivot:
			return door
		if n == _fridge:
			return _fridge
		n = n.get_parent()
	return null


func story_hint_text(target: Node) -> String:
	# hint စာသား — player.gd က _hint_verb ဖြင့် [E]/Tap GRAB ဆက်တည်းသည်
	if target == sign_board:
		return "ဆိုင်ခန်း ဝယ်ယူ (5,000 ks)"
	if target == door_sign_board:
		if not shop_owned or not essentials_complete():
			return "ဆိုင်ပစ္စည်းများ အရင် ဝယ်ယူပါ (SHOP)"
		return "ဆိုင် ပိတ်ရန်" if shop_open else "ဆိုင် ဖွင့်ရန်"
	if target == door:
		if not shop_owned:
			return ""
		if _door_open and Time.get_ticks_msec() < _door_block_until:
			return "နေရာလွတ်မှ တံခါး ပိတ်နိုင်ပါတယ်"
		return "တံခါး ပိတ်ရန်" if _door_open else "တံခါး ဖွင့်ရန်"
	if _fridge != null and target == _fridge:
		return "ရေခဲသေတ္တာ ပိတ်ရန်" if _fridge.is_open else "ရေခဲသေတ္တာ ဖွင့်ရန်"
	return ""


func interact(target: Node) -> bool:
	if target == sign_board:
		return buy_shop()
	if target == door_sign_board:
		return toggle_open()
	if target == door:
		return toggle_door_manual()
	if _fridge != null and target == _fridge:
		return _fridge.toggle_door()
	return false


func toggle_door_manual() -> bool:
	# Player ကိုယ်တိုင် တံခါး ဖွင့်/ပိတ် (ဆိုင် ဝယ်ပြီးမှ — ဇတ်လမ်း အဆင့် ၁ ပြီး)
	if not shop_owned:
		return false
	if _door_open:
		# Story Part 4 — player တံခါးပွင့်ထဲမှာ ရှိနေလျှင် ပိတ်မရ (leaf အတွင်း မနှပ်စေရ)
		var pl := get_node_or_null("../Player") as Node3D
		if pl != null:
			var pp := pl.global_position
			if pp.x > 1.62 and pp.x < 3.38 and pp.z > 2.55 and pp.z < 3.5:
				_door_block_until = Time.get_ticks_msec() + 1600
				return false
	_open_door(not _door_open)
	return true
