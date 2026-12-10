extends Pickable
class_name PlateStation
# ပန်းကန် — ကျက်ပြီး အသား (COOKED) တင်လို့ရသော station
#   - လက်ထဲ ကျက်အသား + E ပန်းကန်ပေါ် → အသား ပန်းကန်ထဲ ချ ("အသားကင်ပန်းကန်စုံ")
#   - ပန်းကန် ကောက်လျှင် အသားပါ အတူ သွားသည် (child)
#   - ဖောက်သည်က လက်ခံနိုင် (is_served — customer.gd duck-typing)
@export var name_plain := "ပန်းကန်"
@export var name_served := "အသားကင်ပန်းကန်စုံ"

var _food = null


func _ready() -> void:
	super._ready()
	item_name = name_plain


func is_served() -> bool:
	return _food != null and is_instance_valid(_food)


func station_hint() -> String:
	return "Serve" if _food == null else ""


func receive_item(item) -> bool:
	# ကျက်ပြီး (COOKED) အသားသာ လက်ခံ — ပန်းကန်မျက်နှာပြင်ပေါ် ချ
	if _food != null:
		return false
	var cs = item.get("cook_state")
	if cs == null or int(cs) != 2:
		return false
	if item.get_parent() != get_tree().current_scene:
		item.drop(Vector3.ZERO)
	item.freeze = true
	item.reparent(self)
	var h := 0.05
	var cs_node = item.get_node_or_null("CollisionShape3D")
	if cs_node != null and cs_node.shape is BoxShape3D:
		h = cs_node.shape.size.y * 0.5
	item.position = Vector3(0, 0.014 + h, 0)
	item.rotation = Vector3.ZERO
	item.linear_velocity = Vector3.ZERO
	item.angular_velocity = Vector3.ZERO
	_food = item
	item_name = name_served
	return true


func _physics_process(_delta: float) -> void:
	# အသား ပြန်ကောက်သွားလျှင် — ပန်းကန် ဗလာပြန်ဖြစ်
	if _food != null and (not is_instance_valid(_food) or _food.get_parent() != self):
		_food = null
		item_name = name_plain
