# ==============================================================
# Restaurant Simulator 3D — Core Loop (gameplay_loop package Step 2.2)
# OrderBubble3D — ထိုင်ပြီး ဖောက်သည် ခေါင်းပေါ်မှာ စားစရာ Icon + အမည် + စျေးနှုန်း
# Billboard ON ဖြစ်နေလို့ camera ဘယ်ဘက်ကနေကြည့်ကြည့် ရှင်းရှင်းလင်းလင်း မြင်ရမယ်။
# (အရွယ်အစား — order_bubble.tscn ထဲမှာ လူခေါင်းအရွယ် card 0.512m ညှိပြီးသား)
#
# gameplay_loop.zip ထဲက order_bubble.gd ကို v49 နဲ့ တွဲဖက်ထားသည် —
#   - Label3D စာသားများ — Noto Sans Myanmar (ui_font.gd) — မြန်မာအမည် မြင်ရမည်
#   - show_order() — dish ထဲက name_mm (မြန်မာ) ကို ပြသည်
# ==============================================================
extends Node3D

const UIFont = preload("res://scripts/ui_font.gd")

@onready var icon_sprite: Sprite3D = $Icon
@onready var name_label: Label3D = $Name
@onready var price_label: Label3D = $Price
@onready var msg_label: Label3D = $Msg

var _base_y := 0.0
var _bob_time := 0.0
var _shake_tween: Tween


func _ready() -> void:
	_base_y = position.y
	# မြန်မာ font — v49 ပုံစံ (load မရလျှင် default font အတိုင်း ဆက်သုံး)
	UIFont.apply3d(name_label)
	UIFont.apply3d(price_label)
	UIFont.apply3d(msg_label)


func _process(delta: float) -> void:
	if visible:
		# ပေါလောပေါလော ကြွသလို ခဏလှုပ်ရှှုက် (bubble 0.512m အရွယ်နဲ့ ကိုက်အောင် ±0.025)
		_bob_time += delta
		position.y = _base_y + sin(_bob_time * 2.5) * 0.025


## မှာယူတဲ့အခါ — dish ထဲက icon/name/price ပြ
func show_order(dish: Dictionary) -> void:
	visible = true
	icon_sprite.visible = true
	name_label.visible = true
	price_label.visible = true
	msg_label.visible = false
	if dish.get("icon_texture") != null:
		icon_sprite.texture = dish.icon_texture
	# မြန်မာအမည် ပြသည် (name_mm — v49 Noto Sans Myanmar font)
	name_label.text = str(dish.get("name_mm", dish.get("name", "Food")))
	price_label.text = "%d Ks" % int(dish.get("price", 0))


## စားပြီး — thank you indicator
func show_happy() -> void:
	_show_msg("Thank you!", Color(0.2, 0.75, 0.25))


## မှားတဲ့ dish ပို့ရင် — အနီစာပြ + shake
func show_wrong() -> void:
	_show_msg("Wrong dish!", Color(0.85, 0.2, 0.2))
	_shake()
	var t := get_tree().create_timer(0.8)
	t.timeout.connect(func() -> void:
		if msg_label.text == "Wrong dish!":
			_show_order_again())


func hide_bubble() -> void:
	visible = false


func _show_msg(text: String, color: Color) -> void:
	visible = true
	icon_sprite.visible = false
	name_label.visible = false
	price_label.visible = false
	msg_label.text = text
	msg_label.modulate = color
	msg_label.visible = true


func _show_order_again() -> void:
	icon_sprite.visible = true
	name_label.visible = true
	price_label.visible = true
	msg_label.visible = false


func _shake() -> void:
	if _shake_tween != null:
		_shake_tween.kill()
	_shake_tween = create_tween()
	var x := position.x
	for i in 3:
		_shake_tween.tween_property(self, "position:x", x + 0.035, 0.05)
		_shake_tween.tween_property(self, "position:x", x - 0.035, 0.05)
	_shake_tween.tween_property(self, "position:x", x, 0.05)
