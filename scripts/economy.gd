# ==============================================================
# Restaurant Simulator 3D — Phase 5 (Economy & Upgrades)
# ငွေရှင်းခြင်း စနစ် — ဝင်ငွေ (ဖောက်သည် စားပြီး) + Upgrade ဝယ်ယူမှု state
#
# Signals:
#   money_changed(amount) — ငွေ ပြောင်းလဲတိုင်း (shop_hud.gd label update)
#   upgrade_bought(id)    — Upgrade ဝယ်ပြီး (customer_manager က အကျိုးဆက် ကျင့်သုံး)
# duck-typing — group "economy" ဖြင့် ရှာသည် (class_name မသုံး)
# ==============================================================
extends Node

signal money_changed(amount: int)
signal upgrade_bought(id: String)

# Upgrade/အလှဆင် စျေးနှုန်းများ (ကျပ်) — Story Phase 4 မှာ ဝယ်သည်
const PRICES := {"extra_table": 300, "fast_stove": 400, "marketing": 250,
		"deco_menu": 250, "deco_lamps": 200, "deco_flower": 150}

@export var money := 10000   # Story — အလုပ်ထွက်ပြီး စုဆောင်းထားသော အရင်းအနှီး

var upgrades := {}   # ဝယ်ယူပြီး (id → true / extra_table → အရေအတွက်)


func _ready() -> void:
	add_to_group("economy")  # shop_hud.gd (သို့) အခြား scripts များ ရှာရန်


func add_money(amount: int) -> void:
	# ဝင်ငွေ ထည့်သည် (ဖောက်သည် စားပြီး — customer.gd → customer_manager.customer_paid)
	money += amount
	money_changed.emit(money)


func spend(amount: int) -> bool:
	# Story — ငွေ သုံးစွဲခြင်း (ဆိုင်ဝယ် / kit ဝယ်) — ငွေ မလုံလောက်လျှင် false
	if money < amount:
		return false
	money -= amount
	money_changed.emit(money)
	return true


func can_afford(id: String) -> bool:
	# ဝယ်လို့ရမှု — အရင် မဝယ်ရသေး + ငွေ လုံလောက်
	# extra_table — ထပ်ဝယ်နိုင် (Table2 → Table3 → Table4 runtime — ၃ ကြိမ်အထိ)
	if id == "extra_table":
		return money >= int(PRICES["extra_table"]) and int(upgrades.get("extra_table", 0)) < 3
	if upgrades.has(id):
		return false
	return money >= int(PRICES.get(id, 999999))


func buy_upgrade(id: String) -> bool:
	# Upgrade ဝယ်ယူခြင်း — ရရှိလျှင် true + upgrade_bought signal ပြန်သည်
	if not can_afford(id):
		return false
	money -= int(PRICES[id])
	if id == "extra_table":
		upgrades[id] = int(upgrades.get("extra_table", 0)) + 1
	else:
		upgrades[id] = true
	upgrade_bought.emit(id)
	money_changed.emit(money)
	return true
