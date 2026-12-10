# ==============================================================
# Restaurant Simulator 3D — Core Loop (gameplay_loop package Step 2.3)
# DishItem — ချက်ပြီး စားစရာ (Pickable — ကောက်ယူ/ပို့နိုင်)
#
# stove.gd က ချက်ပြီးတာနဲ့ MenuData.setup_dish() ဖြင့် ဖန်တီးသည်
# (scenes/dish_item.tscn — plate.glb / cup.glb + အစားအရောင် blob)
# customer.gd က dish_id တူမှ လက်ခံသည် (duck-typing — item.get("dish_id"))
# group "dish" — stove က ထပ်ချက်မနေရန် စစ်ရန်
# ==============================================================
extends Pickable
class_name DishItem

@export var dish_id: String = ""    # menu_data.gd DISHES id (fried_rice စသည်)
@export var dish_price: int = 0     # serve ပြီး ရမည့် ဝင်ငွေ (economy.gd)


func _ready() -> void:
	super._ready()
	add_to_group("dish")
