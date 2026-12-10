extends Pickable
class_name CoffeeCup
# ကော်ဖီခွက် — အလွတ် / ကော်ဖီဖြည့်ပြီး (CoffeeFill mesh ပြ)
@export var name_empty := "ခွက်အလွတ်"
@export var name_coffee := "ကော်ဖီ"

var has_coffee := false

@onready var coffee_fill: GeometryInstance3D = $CoffeeFill


func _ready() -> void:
	super._ready()
	item_name = name_empty
	if coffee_fill != null:
		coffee_fill.visible = false


func brew_done() -> void:
	# ဖျော်ပြီး — ကော်ဖီအရည် ပြ (Coffee Cup Ready)
	has_coffee = true
	item_name = name_coffee
	if coffee_fill != null:
		coffee_fill.visible = true
