extends Node3D
class_name CoffeeMachine
# ကော်ဖီစက် — ခွက်အလွတ် လက်ခံ → ၃ စက္ကန့် ဖျော်ခြင်း (ကော်ဖီကျသံ) → Coffee Cup Ready
#   - Player က ခွက်ကိုင်ထားပြီး E (station receive_item) → ခွက် ခလုတ်အောက် ချ + အလိုအလျောက် ဖျော်
#   - ဖျော်ပြီး ခွက်ထဲ ကော်ဖီအညိုရောင် အရည် ပြည့် (CoffeeFill visible)
#   - v50.9 Core Loop — ဖောက်သည် order ထဲမှာ ကော်ဖီ ပါလျှင် လက်ဗလာ + E (interact_empty)
#     → ခွက်အလွတ် အလိုအလျောက် ထုတ် + ဖျော် (မီးဖို က coffee order မချက်ရ — stove.gd guard)
const MenuData = preload("res://scripts/menu_data.gd")
const CUP_SCENE := preload("res://scenes/item_cup.tscn")
@onready var tray: Marker3D = $Tray
@onready var pour: AudioStreamPlayer3D = $PourSound

const BREW_TIME := 3.0

var _cup = null
var _brewing := false


func receive_item(item) -> bool:
	# ခွက်အလွတ် (cup_item) သာ လက်ခံ
	if _cup != null or _brewing:
		return false
	if not item.has_method("brew_done") or bool(item.get("has_coffee")):
		return false
	if item.get_parent() != get_tree().current_scene:
		item.drop(Vector3.ZERO)
	item.freeze = true
	item.global_position = tray.global_position
	item.global_rotation = Vector3.ZERO
	item.linear_velocity = Vector3.ZERO
	_cup = item
	_start_brew()
	return true


func menu_hint() -> String:
	# v50.9 — player.gd လက်ဗလာ hint — ကော်ဖီ order စောင့်နေလျှင် "Brew Coffee"
	if _brewing or _cup != null:
		return ""
	var cust = _find_coffee_order()
	if cust == null:
		return ""
	return "Brew Coffee"


func interact_empty() -> bool:
	# v50.9 Core Loop — လက်ဗလာ + E — ကော်ဖီ order အတွက် ခွက်အလွတ် ထုတ်ပြီး ဖျော်စတင်
	if _brewing or _cup != null:
		return false
	if _find_coffee_order() == null:
		return false
	var cup = CUP_SCENE.instantiate()
	var root := get_tree().current_scene
	if root == null:
		root = self
	root.add_child(cup)
	cup.global_position = tray.global_position
	cup.global_rotation = Vector3.ZERO
	cup.freeze = true
	_cup = cup
	_start_brew()
	return true


func _find_coffee_order():
	# group "customer" ထဲ — ကော်ဖီ မှာနေသော ဖောက်သည် (stove.gd ပုံစံ တူ)
	for c in get_tree().get_nodes_in_group("customer"):
		if is_instance_valid(c) and c.has_method("wants_order") and c.wants_order() \
				and str(c.requested_dish.get("id", "")) == "coffee":
			return c
	return null


func station_hint() -> String:
	if _brewing:
		return "Brewing..."
	if _cup != null and is_instance_valid(_cup) and bool(_cup.get("has_coffee")):
		return "Take Coffee"
	return "Put Cup"


func _start_brew() -> void:
	_brewing = true
	pour.play()
	get_tree().create_timer(BREW_TIME).timeout.connect(_finish_brew)


func _finish_brew() -> void:
	_brewing = false
	pour.stop()
	if _cup != null and is_instance_valid(_cup):
		_cup.brew_done()


func _physics_process(_delta: float) -> void:
	# ခွက် ကောက်ယူသွားလျှင် (parent ပြောင်း) — နေရာ လွတ်
	if _cup != null and (not is_instance_valid(_cup) or _cup.get_parent() != get_tree().current_scene):
		_cup = null
