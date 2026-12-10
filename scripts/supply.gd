# ==============================================================
# Restaurant Simulator 3D — Phase 10 (Supply Delivery)
# Supply shop ကနေ ဝယ်ယူတာနဲ့ တန်း ပေးပိုး spawn — တံခါးဘေး Delivery pile
#
#   deliver(id, qty, item_name, color, scene_path)
#     — scene_path ရှိရင် GLB scene (Pickable — ကောက်ယူ/သုံးနိုင်)
#     — မရှိရင် placeholder ဘောက်စီ (BoxMesh + Label3D မြန်မာနာမည်)
#       (Model အသစ် ပို့လာလျှင် ITEMS.scene ထဲ path ထည့်ရုံ)
#
#   pile နေရာ — တံခါးဘယ်ဘက် ကြမ်းပြင် (x 0.0..2.0, z 2.35..2.7)
#   cap 12 — ပြည့်လျှင် အရင်ဆုံး ထားခဲ့တာ ဖျက် (ကောက်ထားတာ မဖျက် — လက်ထဲ/မိမိ parent ပြောင်းတာ ချန်)
# duck-typing — group "supply" ဖြင့် ရှာသည်
# ==============================================================
extends Node

const DELIVERY_BASE := Vector3(0.0, 0.0, 2.35)
const SPACING := Vector3(0.34, 0.0, 0.35)
const MAX_PROPS := 12

var _props: Array = []   # spawn လုပ်ထားသော prop များ (FIFO)


func _ready() -> void:
	add_to_group("supply")


func _holder() -> Node3D:
	# Delivery pile အတွက် holder — မရှိလျှင် တည်ဆောက်သည်
	var root := get_tree().current_scene
	if root == null:
		return null
	var holder := root.get_node_or_null("SupplyProps")
	if holder == null:
		holder = Node3D.new()
		holder.name = "SupplyProps"
		root.add_child(holder)
	return holder


func deliver(id: String, qty: int, item_name: String = "", color: Color = Color(0.7, 0.7, 0.7), scene_path: String = "", receiver = null) -> int:
	# qty ခု ပေးပိုး — တကယ် spawn ရေအရေအတွက် ပြန်သည်
	var holder := _holder()
	if holder == null:
		return 0
	var made := 0
	for i in range(qty):
		var idx: int = _props.size()
		# cap — အရင်ဆုံး prop ဖျက် (holder လက်ထဲ မရှိတော့တာ ချန်)
		while _props.size() >= MAX_PROPS:
			var old: Node = _props.pop_front()
			if is_instance_valid(old) and old.get_parent() == holder:
				old.queue_free()
			idx = _props.size()
		var prop := _make_prop(scene_path, item_name, color)
		if prop == null:
			continue
		# Story Part 2 — receiver (fridge) ပါလျှင် တိုက်ရိုက် သိမ်း (ပြည့်လျှင် pile ကျ)
		if receiver != null and receiver.has_method("fill_raw") and receiver.fill_raw(prop):
			made += 1
			continue
		holder.add_child(prop)
		var col := idx % 6
		var row := idx / 6
		prop.position = DELIVERY_BASE + Vector3(col * SPACING.x, 0, row * SPACING.z)
		_props.append(prop)
		made += 1
	return made


func _make_prop(scene_path: String, item_name: String, color: Color) -> Node3D:
	if scene_path != "" and ResourceLoader.exists(scene_path):
		var ps: PackedScene = load(scene_path)
		if ps != null:
			var node := ps.instantiate()
			if node is Node3D:
				(node as Node3D).position = Vector3(0, 0.3, 0)  # ကြမ်းပြင်ပေါ် ကျရန်
			return node
	# Placeholder — BoxMesh + Label3D
	var body := Node3D.new()
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.24, 0.24, 0.24)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.8
	box.material = mat
	mesh.mesh = box
	mesh.position = Vector3(0, 0.12, 0)
	body.add_child(mesh)
	var lbl := Label3D.new()
	lbl.text = item_name
	lbl.font_size = 40
	lbl.pixel_size = 0.005
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = false
	lbl.modulate = Color(1, 0.95, 0.75, 1)
	lbl.position = Vector3(0, 0.34, 0)
	var UIFont = preload("res://scripts/ui_font.gd")
	UIFont.apply3d(lbl)
	body.add_child(lbl)
	return body