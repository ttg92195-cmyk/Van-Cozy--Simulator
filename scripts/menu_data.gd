# ==============================================================
# Restaurant Simulator 3D — Core Loop (gameplay_loop package Step 2.2)
# MenuData — စားစရာ Menu ၃ မျိုး (fried_rice / grilled_chicken / orange_juice)
#
# gameplay_loop.zip ထဲက menu_data.gd (autoload) ကို v49 ပုံစံနဲ့ တွဲဖက်ထားသည် —
#   - autoload မသုံးရန် (v49 က group/preload ပုံစံသာ သုံးသည်) — ui_font.gd နည်းတူ
#     static funcs + const ဖြင့် ရေးထားလို့ preload ခေါ်ပြီး တိုက်ရိုက် သုံးနိုင်သည်
#   - icon များ res://icons/*.png — မရှိရင်လည်း ဂိမ်း မပေါက်အောင် null check ထားသည်
#   - setup_dish() — ချက်ပြီး dish ရုပ်ပုံ (ပန်းကန်/ခွက် + အစားအရောင်) တည်ဆောက်ပေးသည်
#     (stove.gd က ချက်ပြီးတာနဲ့ ခေါ်သည် — item_plate/item_cup tscn ရဲ့ model
#      transform များနဲ့ အတိအကျ တူအောင် ထားသည်)
# ==============================================================
extends RefCounted

const PLATE_MODEL := preload("res://assets/models/plate.glb")
const CUP_MODEL := preload("res://assets/models/cup.glb")

const DISHES := [
	{
		"id": "fried_rice",
		"name": "Fried Rice",          # Bubble အင်္ဂလိပ်အမည် (package အတိုင်း)
		"name_mm": "ထမင်းကြော်",        # Bubble ပေါ်မှာ ပြမယ့် မြန်မာအမည် (v49 font နဲ့ မြင်ရမယ်)
		"icon": "res://icons/fried_rice.png",
		"price": 100,
		"cook_time": 3.0,
		"color": Color(0.95, 0.8, 0.3),   # ပန်းကန်ပေါ် အစားအရောင်
	},
	{
		"id": "grilled_chicken",
		"name": "Grilled Chicken",
		"name_mm": "ကြက်ကင်",
		"icon": "res://icons/grilled_chicken.png",
		"price": 150,
		"cook_time": 4.0,
		"color": Color(0.72, 0.42, 0.2),
	},
	{
		"id": "orange_juice",
		"name": "Orange Juice",
		"name_mm": "သံပုရာရည်",
		"icon": "res://icons/orange_juice.png",
		"price": 60,
		"cook_time": 1.5,
		"color": Color(1.0, 0.55, 0.1),
	},
	{
		# v50.9 — ကော်ဖီ (CoffeeMachine station မှ ဖျော်သည် — မီးဖို မသုံး)
		"id": "coffee",
		"name": "Coffee",
		"name_mm": "ကော်ဖီ",
		"icon": "res://icons/coffee.png",
		"price": 80,
		"cook_time": 3.0,
		"color": Color(0.36, 0.22, 0.13),
	},
]


static func get_random_dish() -> Dictionary:
	# ခေါင်းပေါ် Order Bubble အတွက် — ကျပန်း dish တစ်ခု (icon texture ပါ)
	var d: Dictionary = DISHES[randi() % DISHES.size()].duplicate()
	d["icon_texture"] = _load_icon(String(d.get("icon", "")))
	return d


static func get_dish_by_id(id: String) -> Dictionary:
	for raw in DISHES:
		if String(raw.get("id", "")) == id:
			var d: Dictionary = raw.duplicate()
			d["icon_texture"] = _load_icon(String(d.get("icon", "")))
			return d
	return {}


static func get_random_dish_from(ids: Array) -> Dictionary:
	# v50.15 — Truck mode — menu အစုံ ကန့်သတ် (CoffeeMachine မပါသော truck
	# အတွက် — stove ချက်များသာ မှာနိုင်) — စာရင်း မပါရင် အားလုံး ပြန်သည်
	if ids.is_empty():
		return get_random_dish()
	var d := get_dish_by_id(str(ids[randi() % ids.size()]))
	if d.is_empty():
		return get_random_dish()
	return d


static func _load_icon(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	return null


static func setup_dish(node: Node3D, dish: Dictionary) -> void:
	# ချက်ပြီး dish node (dish_item.tscn) ထဲ — အမည်/dish_id/price + ရုပ်ပုံ ထည့်ပေးသည်
	# orange_juice → ခွက် (cup.glb + အရောင်ဖျော်ရည်) / တခြား → ပန်းကန် (plate.glb + အစားလုံး)
	node.item_name = String(dish.get("name_mm", dish.get("name", "Dish")))
	node.set("dish_id", String(dish.get("id", "")))
	node.set("dish_price", int(dish.get("price", 0)))
	node.set_meta("dish_icon", dish.get("icon_texture"))
	var col: Color = dish.get("color", Color(0.8, 0.8, 0.8))
	if String(dish.get("id", "")) == "orange_juice":
		var cup: Node3D = CUP_MODEL.instantiate()
		cup.name = "Model"
		cup.scale = Vector3(0.4, 0.4, 0.4)
		cup.position = Vector3(0, -0.04, 0)   # item_cup.tscn Model transform နဲ့ တူရန်
		node.add_child(cup)
		var fill := MeshInstance3D.new()
		fill.name = "Fill"
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.028
		cyl.bottom_radius = 0.028
		cyl.height = 0.05
		fill.mesh = cyl
		fill.position = Vector3(0, 0.002, -0.012)   # item_cup.tscn CoffeeFill နေရာနဲ့ တူရန်
		fill.material_override = _flat_mat(col, 0.3)
		node.add_child(fill)
	else:
		var plate: Node3D = PLATE_MODEL.instantiate()
		plate.name = "Model"
		plate.scale = Vector3(0.3, 0.3, 0.3)
		plate.position = Vector3(0, -0.0135, 0)   # item_plate.tscn Model transform နဲ့ တူရန်
		node.add_child(plate)
		var food := MeshInstance3D.new()
		food.name = "Food"
		var sph := SphereMesh.new()
		sph.radius = 0.075
		sph.height = 0.09
		food.mesh = sph
		food.position = Vector3(0, 0.02, 0)
		food.material_override = _flat_mat(col, 0.85)
		node.add_child(food)


static func _flat_mat(c: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m
