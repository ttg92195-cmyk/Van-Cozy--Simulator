extends Cookable
class_name CookableGLB
# GLB အသား မော်ဒယ်လ် ချက်ပြုတ်စနစ်
#   RAW  = အသားစိမ် tint (ပန်းရောင်/အနီ — မူလ texture နဲ့ မြှောက်)
#   COOKED = tint ဖယ် — မူလ (ကင်ပြီးသား) အရောင်
#   BURNT  = အမည်း tint
@export var name_raw := "အသားစိမ်"
@export var name_cooked := "အသားကင်"
const RAW_TINT := Color(1.0, 0.5, 0.65)
const BURNT_TINT := Color(0.22, 0.18, 0.16)


func _ready() -> void:
	super._ready()
	item_name = name_raw
	apply_raw()


func _glb_meshes() -> Array:
	return find_children("*", "MeshInstance3D", true, false)


func apply_raw() -> void:
	cook_state = CookState.RAW
	remaining_time = 0.0
	_eff_cook = 0.0
	item_name = name_raw
	_apply_tint(RAW_TINT)


func _apply_tint(c: Color) -> void:
	# GLB surface materials — duplicate + albedo tint (မူလ texture ချန်ထား)
	for mi in _glb_meshes():
		if not (mi is MeshInstance3D) or mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			var src = mi.get_active_material(i)
			if src is StandardMaterial3D:
				var dup: StandardMaterial3D = src.duplicate()
				dup.albedo_color = c
				mi.set_surface_override_material(i, dup)


func _clear_tint() -> void:
	for mi in _glb_meshes():
		if not (mi is MeshInstance3D) or mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			mi.set_surface_override_material(i, null)


func _apply_model(sz: Vector3, mat: StandardMaterial3D) -> void:
	# Cookable state machine က ခေါ်သည် — GLB: mesh အရွယ် မထိ — tint သာ ပြောင်း
	if mat == _mat_cooked:
		item_name = name_cooked
		_clear_tint()
	elif mat == _mat_burnt:
		item_name = "မီးပွားအသား"
		_apply_tint(BURNT_TINT)
