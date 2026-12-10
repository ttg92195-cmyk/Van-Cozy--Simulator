# ==============================================================
# Restaurant Simulator 3D — Phase 2 (Pick & Drop)
# ကောက်ယူနိုင်သော ပစ္စည်း Script (RigidBody3D)
#
# အလုပ်လုပ်ပုံ:
#   - Player ရဲ့ RayCast3D ချိန်လျှင် set_highlight() → emission အရောင် လင်းသည်
#   - E နှိပ်လျှင် player.gd မှ pick_up(hold_point) ခေါ်သည်
#     → collision ပိတ် + freeze + HoldPoint အောက်သို့ reparent (camera နောက်လိုက်)
#   - ထပ်နှိပ်လျှင် drop(toss_velocity) ခေါ်သည်
#     → Scene ထဲ ပြန်ထည့် + physics ပြန်ဖွင့် + ရှေ့သို့ ပစ်ခြင်း
# ==============================================================
class_name Pickable
extends RigidBody3D

# ပစ္စည်းအမည် (UI hint အတွက်) — Inspector မှာ ပြောင်းနိုင်သည်
@export var item_name: String = "Item"

# Highlight အရောင် (emission လင်းမှု)
const HIGHLIGHT_EMISSION := Color(0.35, 0.65, 1.0)
const HIGHLIGHT_ENERGY := 0.7

var held := false                 # လက်ထဲ ကိုင်ထားခြင်း ရှိ/မရှိ
var base_mat: StandardMaterial3D  # မူလ material (highlight ပြန်ဖျက်ရန် သိမ်းထား)
var glow_mat: StandardMaterial3D  # highlight material (တစ်ကြိမ်သာ ဖန်တီးပြီး ပြန်သုံးရန်)
var _highlighted := false         # လက်ရှိ highlight အခြေအနေ (ပြောင်းလဲမှုမရှိလျှင် ထပ်လုပ်ခြင်း ရှောင်ရန်)
static var _shader_warmed := false  # shader warmup ကို ပစ္စည်းအားလုံးထဲ တစ်ကြိမ်သာ လုပ်ရန်

@onready var mesh: GeometryInstance3D = _find_mesh()


func _find_mesh() -> GeometryInstance3D:
	# Phase 10 — "Mesh" child (CSG/Box scene) ရှိရင် အရင် သုံး / မရှိရင် (GLB Model instance)
	# GLB အတွင်း ပထမဆုံး MeshInstance3D ကို ရှာသည် (highlight အဓိက target)
	if has_node("Mesh"):
		return get_node("Mesh") as GeometryInstance3D
	var list := find_children("*", "MeshInstance3D", true, false)
	return (list[0] as GeometryInstance3D) if list.size() > 0 else null


func _all_meshes() -> Array:
	# Highlight/restore လုပ်ရမည့် GeometryInstance3D အားလုံး —
	# "Mesh" child ရှိလျှင် တစ်ခုတည်း (အရင်အတိုင်း) / GLB ဖြစ်လျှင် အတွင်း MeshInstance3D အားလုံး
	if has_node("Mesh"):
		return [get_node("Mesh")]
	return find_children("*", "GeometryInstance3D", true, false)


func _ready() -> void:
	# မူလ material ကို ယူခြင်း (မရှိလျှင် အဖြူအသစ် ဖန်တီး)
	# Phase 6 — Mesh သည် CSGBox3D (.material property ရှိ) သို့မဟုတ်
	# MeshInstance3D (mesh ၏ material ကို သုံးရသည်) ဖြစ်နိုင်သည် — duck-typing ဖြင့် စစ်သည်
	if mesh != null:
		if "material" in mesh and mesh.material is StandardMaterial3D:
			base_mat = mesh.material
		elif "mesh" in mesh and mesh.mesh != null and "material" in mesh.mesh 				and mesh.mesh.material is StandardMaterial3D:
			base_mat = mesh.mesh.material
	if base_mat == null:
		base_mat = StandardMaterial3D.new()
	_warmup_highlight_shader()


func _warmup_highlight_shader() -> void:
	# Highlight shader (emission variant) ကို scene load အချိန်မှာ ကြိုတင် compile လုပ်ခြင်း —
	# ပစ္စည်းကို ပထမဆုံးအကြိမ် ချိန်လျှင် ဖြစ်တဲ့ frame hitch (Unity ရဲ့ shader warmup လိုမျိုး) ဖယ်ရန်
	if _shader_warmed:
		return
	_shader_warmed = true
	var dummy := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.02, 0.02, 0.02)
	dummy.mesh = box
	var m := StandardMaterial3D.new()
	m.emission_enabled = true
	m.emission = HIGHLIGHT_EMISSION
	m.emission_energy_multiplier = HIGHLIGHT_ENERGY
	dummy.material_override = m
	dummy.position = Vector3(0, -5, 0)   # ကြမ်းပြင်အောက် — မြင်ကွင်းထဲ မမြင်ရ
	add_child(dummy)
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(dummy):
		dummy.queue_free()


func set_highlight(on: bool) -> void:
	# ကိုင်ထားပြီးသား ပစ္စည်းကို highlight မလုပ်
	# (အခြေအနေ မပြောင်းလျှင် ရပ်တည်ခြင်း — တစ် frame တိုင်း duplicate/material လဲခြင်းကို ရှောင်ရန်။
	#  အရင်ဗားရှင်းမှာ ချိန်ထားစဉ် တစ် frame တိုင်း အသစ်ဖန်တီးခဲ့လို့ phone ပေါ် ထစ်တာ ဖြစ်ခဲ့သည်)
	if held or _highlighted == on:
		return
	_highlighted = on
	if on:
		# highlight material ကို ပထမအကြိမ်တည်း duplicate လုပ်ပြီး နောက်ပိုင်း ပြန်သုံးခြင်း
		# (duplicate လုပ်တာမှာ တခြား ပစ္စည်းများနဲ့ မျှဝေထားသော material ကို မထိခိုက်စေရန်)
		if glow_mat == null:
			glow_mat = base_mat.duplicate()
			glow_mat.emission_enabled = true
			glow_mat.emission = HIGHLIGHT_EMISSION
			glow_mat.emission_energy_multiplier = HIGHLIGHT_ENERGY
		for m in _all_meshes():
			m.material_override = glow_mat
	else:
		for m in _all_meshes():
			m.material_override = null


func pick_up(hold_point: Node3D) -> void:
	held = true
	for m in _all_meshes():
		m.material_override = null
	# Physics ရပ်တန့် + collision ပိတ် (RayCast မှလည်း မမြင်ရန်)
	freeze = true
	collision_layer = 0
	collision_mask = 0
	# Player ရဲ့ HoldPoint အောက်သို့ ရွှေ့ခြင်း → camera နောက်လိုက် သွားမည်
	reparent(hold_point)
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO


func drop(toss_velocity: Vector3) -> void:
	held = false
	# Scene အဓိက root အောက်သို့ ပြန်ထည့်ခြင်း (နေရာ မပြောင်းလဲစေရန်)
	reparent(get_tree().current_scene)
	# Physics ပြန်ဖွင့်ခြင်း + collision ပြန်လည် သတ်မှတ်ခြင်း
	freeze = false
	collision_layer = 1
	collision_mask = 1
	linear_velocity = toss_velocity
	angular_velocity = Vector3.ZERO