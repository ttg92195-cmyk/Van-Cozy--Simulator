# ==============================================================
# Restaurant Simulator 3D — Phase 2 (Mobile Controls)
# Virtual Joystick — မျက်နှာပြင် ဘယ်ဘက်အောက်ခြေ စက်ဝိုင်း (Control._draw ဖြင့် ဆွဲသည်)
#
# အလုပ်လုပ်ပုံ:
#   - ဘယ်ဘက် zone (screen ရဲ့ 45% အနက်ရှိုင်း အောက်ခြမ်း) ထဲ touch စတင်လျှင်
#     စက်ဝိုင်းဗဟိုမှ လက်မအနေအထားအတိုင်း knob ရွှေ့ပြီး output vector (-1..1) ထုတ်ပေးသည်
#   - player.gd က output ကို ဖတ်ပြီး လမ်းလှည့်စေသည် (လက်မ အနည်းဆွဲရင် ဖြည်းဖြည်းသွား)
#   - touch index ကို သီးသန့်မှတ်ထားလို့ ညာဘက် swipe (camera) နဲ့ တပြိုင်နက် လုပ်နိုင်သည်
# ==============================================================
# မှတ်ချက် — class_name မကြေညာတော့ခြင်းမှာ Godot 4.7 (PR #110933) မှစ၍ native
# VirtualJoystick class တရားဝင်ပါလာလို့ ထပ်တူနာမည် class_name ကြေညာလျှင်
# "Class hides a native class" error ဖြစ်ပြီး script တစ်ခုလုံးပျက်သည်။
# Node များက script ကို path ဖြင့် ခေါ်သောကြောင့် class_name မလိုအပ်ပါ။
extends Control

# ---- ချိန်ညှိနိုင်သော တန်ဖိုးများ (Inspector မှာ ပြောင်းနိုင်သည်) ----
@export var max_radius := 70.0   # knob ရွှေ့နိုင်သော အကွာအဝေး (output အပြည့်)
@export var base_radius := 80.0  # စက်ဝိုင်း (base) အချင်းဝက်
@export var knob_radius := 34.0  # လက်မလိုက်တဲ့ စက်ဝိုင်း (knob) အချင်းဝက်
@export var base_color := Color(1, 1, 1, 0.18)
@export var base_border := Color(1, 1, 1, 0.45)
@export var knob_color := Color(1, 1, 1, 0.55)
@export var active_color := Color(0.4, 0.85, 1.0, 0.65)

# Player ဖတ်ရမည့် output (-1..1) — x: ဘယ်(-)/ညာ(+)၊ y: အပေါ်(-)/အောက်(+)
var output := Vector2.ZERO

var _touch_index := -1   # ဒီ joystick က ပိုင်ဆိုင်ထားသော finger index
var _knob_offset := Vector2.ZERO
var _base_center := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layout()
	resized.connect(_layout)


func _layout() -> void:
	# စက်ဝိုင်းဗဟိုကို zone ရဲ့ (30%, 50%) မှာ တည်ရှိစေခြင်း
	# (screen အရွယ်အစားမျိုးစုံမှာလည်း zone ထဲ အချိုးအတိုင်း အောက်ခြေဘယ်နား ရောက်နေအောင်)
	_base_center = size * Vector2(0.3, 0.5)
	queue_redraw()


func _input(event: InputEvent) -> void:
	# UI ဖျောက်ထားလျှင် (PC) input မယူဘဲ ချန်ထားခြင်း
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			# touch စတင်ရာနေရာက ဒီ joystick zone ထဲလား စစ်ခြင်း
			if _touch_index == -1 and get_global_rect().has_point(event.position):
				_touch_index = event.index
				_update_knob(event.position)
				get_viewport().set_input_as_handled()
		elif event.index == _touch_index:
			_release()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		# ပိုင်ဆိုင်ထားသော finger ရွေ့လျှင် knob လိုက်ရွှေ့ခြင်း
		_update_knob(event.position)
		get_viewport().set_input_as_handled()


func _release() -> void:
	_touch_index = -1
	output = Vector2.ZERO
	_knob_offset = Vector2.ZERO
	queue_redraw()


func _update_knob(finger_pos: Vector2) -> void:
	# လက်မနေရာကို စက်ဝိုင်းဗဟိုနဲ့ ကွာဟမှု (offset) အဖြစ် ပြောင်းခြင်း
	var offset := finger_pos - (global_position + _base_center)
	if offset.length() > max_radius:
		# ကွင်းအပြင် ရောက်ရင် အကွာအဝေး ကန့်သတ်ခြင်း
		offset = offset.normalized() * max_radius
	_knob_offset = offset
	output = offset / max_radius
	queue_redraw()


func _draw() -> void:
	draw_circle(_base_center, base_radius, base_color)
	draw_arc(_base_center, base_radius, 0.0, TAU, 48, base_border, 3.0, true)
	var kcol := active_color if _touch_index != -1 else knob_color
	draw_circle(_base_center + _knob_offset, knob_radius, kcol)
