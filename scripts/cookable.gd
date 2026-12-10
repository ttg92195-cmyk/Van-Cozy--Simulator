# ==============================================================
# Restaurant Simulator 3D — Phase 3 (Cooking Mechanics)
# ချက်ပြုတ်နိုင်သော ပစ္စည်း Script — အသားစိမ်း → အသားကျက် → မီးပွား (State Machine)
#
# State Machine (အခြေအနေစက်):
#   RAW (အသားစိမ်း) → ဒယ်အိုးပေါ် တင်လိုက်လျှင် COOKING (Timer စတင်)
#   → cook_time ကြာလျှင် COOKED (အသားကျက် 3D မော်ဒယ်လ် အဖြစ် ပြောင်းလဲ)
#   → ဒယ်အိုးပေါ် ဆက်ထားလျှင် burn_time ကြာမှ BURNT (မီးပွား)
#
# အခြား အချက်များ:
#   - ကောက်ယူလိုက်လျှင် (သို့) ဒယ်အိုးမှ ဖယ်လိုက်လျှင် ချက်ခြင်း ရပ်တန့်ပြီး
#     ကျန်အချိန် (remaining_time) သိမ်းထားသည် → ပြန်တင်လျှင် ကျန်အချိန်မှ ဆက်ချက်သည်
#   - stove.gd က has_method() duck-typing ဖြင့် ခေါ်သည် (class type မထည့်ရန်)
#   - extends Pickable — ကောက်ယူ/ချ/highlight စွမ်းရည်များ အားလုံး ရသည်
# ==============================================================
extends Pickable
class_name Cookable

# ---- ခြေအနေများ (State Machine) ----
enum CookState { RAW, COOKING, COOKED, BURNT }

# ---- Phase 5 — Fast Stove upgrade (static var — class-wide setting) ----
# economy upgrade ဝယ်ပြီး customer_manager.apply_fast_stove() က 0.5 သတ်မှတ်သည်
# → အသားအားလုံး (ရှိသည်များ + အသစ်များ) ချက်ပြုတ်ချိန် တစ်ဝက် ဖြစ်သည်
static var speed_multiplier := 1.0

# ---- ချိန်ညှိနိုင်သော တန်ဖိုးများ (Inspector မှာ ပြောင်းကြည့်ပါ) ----
@export var cook_time := 6.0   # အသားစိမ်း → အသားကျက် ဖြစ်ရန် အချိန် (စက္ကန့်)
@export var burn_time := 8.0   # ကျက်ပြီးနောက် မီးပေါ် ဆက်ထားလျှင် ပွားရန် အချိန်

# ---- မော်ဒယ်လ် (state အလိုက် အရွယ်/အရောင် ပြောင်းလဲမည်) ----
const SIZE_RAW := Vector3(0.14, 0.06, 0.10)
const SIZE_COOKED := Vector3(0.15, 0.08, 0.11)
const COLOR_RAW := Color(0.88, 0.30, 0.30)     # အသားစိမ်း (ပန်းရောင်)
const COLOR_COOKED := Color(0.50, 0.28, 0.14)  # အသားကျက် (အညို)
const COLOR_BURNT := Color(0.13, 0.11, 0.10)   # မီးပွား (အမည်း)

const NAME_RAW := "Raw Meat"
const NAME_COOKED := "Cooked Meat"
const NAME_BURNT := "Burnt Meat"

var cook_state: int = CookState.RAW
var remaining_time := 0.0   # လက်ရှိ အဆင့်ရဲ့ ကျန်အချိန် (ဒယ်အိုးမှ ဖယ်လျှင် သိမ်းထား)
var _eff_cook := 0.0        # လက်တွေ့ ချက်ချိန် (RAW start မှာ speed_multiplier ကြိုတွက်)

var _timer: Timer
var _mat_cooked: StandardMaterial3D
var _mat_burnt: StandardMaterial3D


func _ready() -> void:
	# အရေးကြီး — base script (pickable.gd) ရဲ့ _ready ကို ရှေးဆုံး ခေါ်ခြင်း
	# (base_mat setup + highlight shader warmup အလုပ်လုပ်ရန်)
	super._ready()
	add_to_group("cookable")  # customer_manager က အသားစိမ်း အရေအတွက် စစ်ရန် သုံးသည်
	item_name = NAME_RAW
	# Cooking Timer — state machine ရဲ့ နှလုံးသား (one_shot နှစ်ဆင့်: ချက် → ကျက် → ပွား)
	_timer = Timer.new()
	_timer.one_shot = true
	add_child(_timer)
	_timer.timeout.connect(_on_cook_timer)
	# ကျက်/ပွား materials ကို ကြိုတင် ဖန်တီးထားခြင်း (state ပြောင်းချိန်မှသာ သုံး)
	_mat_cooked = StandardMaterial3D.new()
	_mat_cooked.albedo_color = COLOR_COOKED
	_mat_burnt = StandardMaterial3D.new()
	_mat_burnt.albedo_color = COLOR_BURNT


func notify_on_heat() -> void:
	# stove.gd (ဒယ်အိုး) က ခေါ်သည် — ပစ္စည်းကို အပူပေါ် ချထားလိုက်သည်
	match cook_state:
		CookState.RAW:
			# Phase 5 — Fast Stove upgrade (speed_multiplier) ကို စတင်ချက်ချိန်မှာ အသုံးချ
			_eff_cook = cook_time * speed_multiplier
			remaining_time = _eff_cook
			cook_state = CookState.COOKING
			_timer.start(remaining_time)
		CookState.COOKING:
			# နှစ်ကြိမ်း ပြန်တင်လျှင် — ကျန်အချိန်မှ ဆက်ချက်ခြင်း (resume)
			_timer.start(remaining_time)
		CookState.COOKED:
			# ကျက်ပြီး ပြန်တင်လျှင် — မီးပွားနိုင်သော အချိန်မှ ဆက်ရေတွက်
			_timer.start(remaining_time)
		CookState.BURNT:
			pass  # ပွားပြီးသား — ထပ်ချက်လို့ မရတော့ပါ


func notify_off_heat() -> void:
	# ဒယ်အိုးမှ ဖယ်လိုက်လျှင် — Timer ရပ် + ကျန်အချိန် သိမ်းထားခြင်း
	if _timer != null and not _timer.is_stopped():
		remaining_time = _timer.time_left
	_timer.stop()


func get_cook_phase() -> int:
	# progress bar အရောင် (stove.gd ဖတ်သည်) — 0=ချက်နေ (အစိမ်း) / 1=ကျက်ပြီး မီးပေါ်ထား (အနီ)
	return 1 if cook_state >= CookState.COOKED else 0


func get_cook_progress() -> float:
	# လက်ရှိ အဆင့်ရဲ့ တိုးတက်မှု (0..1) — progress bar ဖြည့်တက်မှု
	var eff := _eff_cook if _eff_cook > 0.0 else cook_time
	match cook_state:
		CookState.COOKING:
			return clampf(1.0 - _live_remaining() / eff, 0.0, 1.0)
		CookState.COOKED:
			return clampf(1.0 - _live_remaining() / burn_time, 0.0, 1.0)
		CookState.BURNT:
			return 1.0
	return 0.0


func pick_up(hold_point: Node3D) -> void:
	# ချက်နေစဉ် ကောက်ယူလျှင် — ချက်ခြင်း ရပ်တန့် (ကျန်အချိန် သိမ်းထား)
	notify_off_heat()
	super.pick_up(hold_point)


func _live_remaining() -> float:
	# Timer ပြေးနေလျှင် time_left / ရပ်နေလျှင် သိမ်းထားသော ကျန်အချိန်
	if _timer != null and not _timer.is_stopped():
		return _timer.time_left
	return remaining_time


func _on_cook_timer() -> void:
	# Timer ပြီးလျှင် — လက်ရှိ state အလိုက် ရှေ့ state သို့ ကူးပြောင်းခြင်း
	match cook_state:
		CookState.COOKING:
			_become_cooked()
			remaining_time = burn_time
			_timer.start(burn_time)  # ဒယ်အိုးပေါ် ဆက်ရှိလျှင် မီးပွားနိုင်သည်
		CookState.COOKED:
			_become_burnt()


func _become_cooked() -> void:
	cook_state = CookState.COOKED
	item_name = NAME_COOKED
	_apply_model(SIZE_COOKED, _mat_cooked)
	var deco := get_node_or_null("Decor")
	if deco != null:
		deco.visible = false   # Phase 6 — ကျက်ပြီး အဆီမျဉ်း အလှဆင်များ ပျက်သည်


func _become_burnt() -> void:
	cook_state = CookState.BURNT
	item_name = NAME_BURNT
	_apply_model(SIZE_COOKED, _mat_burnt)
	var deco := get_node_or_null("Decor")
	if deco != null:
		deco.visible = false


func _apply_model(sz: Vector3, mat: StandardMaterial3D) -> void:
	# 3D မော်ဒယ်လ် ပြောင်းလဲခြင်း — mesh အရွယ် + အရောင် + collision shape
	# (state ပြောင်းချိန်မှသာ တစ်ခါလုပ် — တစ် frame တိုင်း မလုပ်ရန်)
	# Phase 6 — meat ၏ Mesh သည် CSGBox3D (size ပြောင်းနိုင်ရန်) —
	# pickable.gd မှ mesh ကို GeometryInstance3D အဖြစ် ကြေညာသည်
	var box := mesh as CSGBox3D
	if box != null:
		box.size = sz
		box.material = mat
	var cs := get_node_or_null("CollisionShape3D")
	if cs != null and cs.shape is BoxShape3D:
		cs.shape.size = sz
