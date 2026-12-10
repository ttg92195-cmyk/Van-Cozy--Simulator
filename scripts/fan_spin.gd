# ceiling-fan — ပုံစံ လည်ပတ်ခြင်း (v50.10 — FanHD node)
extends Node3D
# နံရံပန်ကန် အလည်ပတ် — blades GLB node တစ်ခုလုံး Y ဝင်ရိုး လည်သည်
# (pole အပေါ်ကျလည်တာ မျက်စိဖြင့် မမြင်ရ — symmetric)

@export var speed := 2.6   # rad/s — ပုံမှန် အလည်နှုန်း


func _process(delta: float) -> void:
	rotate_y(speed * delta)
