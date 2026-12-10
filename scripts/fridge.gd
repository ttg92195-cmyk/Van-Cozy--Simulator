extends Node3D
class_name Fridge
# ရေခဲသေတ္တာ — တံခါး အပိတ်အဖွင့် + အထပ် slots
#   - E နှိပ် → တံခါး ဖွင့်/ပိတ် (tween + အသံ)
#   - အတွင်း slots ၄ ခု — Shop က ဝယ်သော အသားစိမ်များ အလိုအလျောက် သိမ်း
#   - လက်ထဲပစ္စည်း + E ရေခဲသေတ္တာပေါ် → သိမ်း (receive_item station API)
#   - အတွင်းပစ္စည်းကို E နှိပ်ပြီး တိုက်ရိုက် ကောက်ယူနိုင် (Pickable ray)
@onready var slots: Node3D = $Slots

var is_open := false
var _door_busy := false     # v41 — door tween မပြီးသေးရင် ဒုတိယ toggle လျစ်လျှူရှု
var _door_f: Node3D = null   # v50.6 — refrigerator_hd.glb — refrigerator_door_main (အောက်တံခါး)
var _door_z: Node3D = null   # refrigerator_door_freezer (အပေါ် freezer တံခါး)
var _open_rot := -1.9        # HD model hinge ညာဘက် (+x) — ဖွင့် +1.9; အရင် model hinge ဘယ်ဘက် — -1.9


func _ready() -> void:
	# v50.6 — HD refrigerator door names ကို အရင် စစ် (imported scene: refrigerator_hd/refrigerator/<doors>) —
	# မရှိလျှင် အရင် Polyfork model names (rollback အတွက် ထား)
	_door_f = find_child("refrigerator_door_main", true, false) as Node3D
	_door_z = find_child("refrigerator_door_freezer", true, false) as Node3D
	if _door_f != null:
		_open_rot = 1.9
	else:
		# v38 — Polyfork model door names (kebab-case) — အရင် camelCase fallback နဲ့ တွဲ
		_door_f = find_child("door-fridge", true, false) as Node3D
		_door_z = find_child("door-freezer", true, false) as Node3D
		if _door_f == null:
			_door_f = find_child("doorFridge", true, false) as Node3D
		if _door_z == null:
			_door_z = find_child("doorFreezer", true, false) as Node3D


func toggle_door() -> bool:
	# v41 — phone touch double-fire (tap bounce) ကြောင့် ဖွင့်ပြီး ချက်ချင်း ပိတ်သွားတာ ကာကွယ် —
	# tween 0.5s မပြီးမချင်း နောက်ထပ် toggle ကို လျစ်လျှူရှု (single E/tap = single toggle အတိအကျ)
	if _door_busy:
		return false
	is_open = not is_open
	var snd := get_node_or_null("Sound")
	if snd != null:
		snd.play()
	var lt := get_node_or_null("InsideLight")
	if lt != null:
		lt.visible = is_open
	# GLB တံခါး nodes အတိအကျ လှည့် (ဖွင့် _open_rot / ပိတ် 0 — မူလနေရာ အတိအကျ)
	# v42 — hinge (ဘယ်ဘက် edge) မှ အပြင်ဘက် လှည့် — တံခါး leaf က cabinet interior ထဲ
	# မဖြတ်ဝင်စေရ (v50.6 — HD model hinge ညာဘက် → +1.9 အပြင်ဘက် sweep)
	for d in [_door_f, _door_z]:
		if d != null:
			_door_busy = true
			var tw := create_tween()
			tw.tween_property(d, "rotation:y", _open_rot if is_open else 0.0, 0.5) 					.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.finished.connect(_door_free)
	return true


func _door_free() -> void:
	_door_busy = false


func owns_collider(n: Node) -> bool:
	# RayCast hit node က fridge ရဲ့ အစိတ်အပိုင်းလား (story.gd routing)
	while n != null:
		if n == self:
			return true
		n = n.get_parent()
	return false


func free_slot() -> Marker3D:
	for s in slots.get_children():
		if s is Marker3D and s.get_child_count() == 0:
			return s
	return null


func station_hint() -> String:
	return "Store" if free_slot() != null else ""


func receive_item(item) -> bool:
	# လက်ထဲပစ္စည်း ရေခဲသေတ္တာထဲ သိမ်းခြင်း
	return fill_raw(item)


func fill_raw(prop: Node3D) -> bool:
	# slot လွတ်ထဲ သိမ်း — Raw အသားလျှင် tint ပြန်အကျုံးကျင့်
	var slot := free_slot()
	if slot == null:
		return false
	if prop.get_parent() != null:
		prop.get_parent().remove_child(prop)
	slot.add_child(prop)
	prop.position = Vector3.ZERO
	prop.rotation = Vector3.ZERO
	prop.set("held", false)
	if prop is RigidBody3D:
		prop.freeze = true
		prop.linear_velocity = Vector3.ZERO
		prop.angular_velocity = Vector3.ZERO
	if prop.has_method("apply_raw"):
		prop.apply_raw()
	return true
