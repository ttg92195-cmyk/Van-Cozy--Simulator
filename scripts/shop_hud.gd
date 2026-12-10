# ==============================================================
# Restaurant Simulator 3D — Phase 10 (Supply Shop UI)
# Shop Icon (cart) နှိပ် → လေးထောင့် panel ပွင့် — အထဲမှာ Back icon
# Tab ၆ ခု — icon + text / active tab highlight (လိမ္မော်ရောင်)
#   food / drinks / pack / equip / furn — ကုန်ပစ္စည်း cards (+/- qty → cart)
#   upg — Story kit/upgrade ခလုတ်များ (phase visibility အတိအကျ — Phase 5 logic)
# Cart / Checkout — ရွေးစုံ → Order ခလုတ် တစ်ချက်နှိပ် ဝယ် (ငွေနှုတ် + ပေးပိုး spawn)
# Font — Noto Sans Myanmar (ui_font.gd) — စာသားများ မြန်မာ
# ==============================================================
extends CanvasLayer

const UIFont = preload("res://scripts/ui_font.gd")

# ---- Tab များ (icon + text) ----
const TABS := [
	{"id": "food", "label": "အစားအသောက်", "icon": "res://assets/ui/tab_food.png"},
	{"id": "drinks", "label": "အအေး", "icon": "res://assets/ui/tab_drink.png"},
	{"id": "pack", "label": "ထုပ်ပိုး", "icon": "res://assets/ui/tab_pack.png"},
	{"id": "equip", "label": "ကိရိယာ", "icon": "res://assets/ui/tab_equip.png"},
	{"id": "furn", "label": "ပရိဘောဂ", "icon": "res://assets/ui/tab_furn.png"},
	{"id": "upg", "label": "အဆင့်မြှင့်", "icon": "res://assets/ui/tab_upg.png"},
]

# ---- ကုန်ပစ္စည်းများ — scene = ပေးပိုး GLB ("" → placeholder) — model အသစ် လာလျှင် path ထည့်ရုံ ----
const ITEMS := [
	{"id": "meat", "icon": "res://assets/ui/icon_meat.png", "tab": "food", "name": "အသားပြား", "price": 500, "color": Color(0.58, 0.33, 0.2), "scene": "res://scenes/item_meat.tscn"},
	{"id": "bread", "icon": "res://assets/ui/icon_bread.png", "tab": "food", "name": "ပေါင်မုန့်", "price": 300, "color": Color(0.87, 0.68, 0.4), "scene": ""},
	{"id": "lettuce", "icon": "res://assets/ui/icon_lettuce.png", "tab": "food", "name": "ဆလတ်ရွက်", "price": 150, "color": Color(0.45, 0.75, 0.3), "scene": ""},
	{"id": "cheese", "tab": "food", "name": "ချိစ်", "price": 250, "color": Color(0.95, 0.8, 0.3), "scene": ""},
	{"id": "fries", "icon": "res://assets/ui/icon_fries.png", "tab": "food", "name": "အာလူးချောင်း", "price": 200, "color": Color(0.92, 0.75, 0.35), "scene": ""},
	{"id": "burger", "icon": "res://assets/ui/icon_burger.png", "tab": "food", "name": "ဘာဂါ", "price": 800, "color": Color(0.85, 0.55, 0.25), "scene": "res://scenes/item_burger.tscn"},
	{"id": "cake", "icon": "res://assets/ui/icon_cake.png", "tab": "food", "name": "ကိတ်မုန့်", "price": 1200, "color": Color(0.95, 0.6, 0.75), "scene": "res://scenes/item_cake.tscn"},
	{"id": "hotdog", "icon": "res://assets/ui/icon_hotdog.png", "tab": "food", "name": "ဟော့ဒေါက်", "price": 700, "color": Color(0.8, 0.45, 0.2), "scene": "res://scenes/item_hotdog.tscn"},
	{"id": "pizza", "icon": "res://assets/ui/icon_pizza.png", "tab": "food", "name": "ပီဇာ", "price": 1500, "color": Color(0.9, 0.45, 0.3), "scene": "res://scenes/item_pizza.tscn"},
	{"id": "turkey", "icon": "res://assets/ui/icon_turkey.png", "tab": "food", "name": "အင်ဒီးငှက်ကင်", "price": 2000, "color": Color(0.75, 0.4, 0.2), "scene": "res://scenes/item_turkey.tscn", "raw": true},
	{"id": "ham", "icon": "res://assets/ui/icon_ham.png", "tab": "food", "name": "ဝက်ပေါင်သား", "price": 1800, "color": Color(0.85, 0.45, 0.4), "scene": "res://scenes/item_ham.tscn", "raw": true},
	{"id": "cola", "tab": "drinks", "name": "ကိုလာ", "price": 400, "color": Color(0.45, 0.15, 0.12), "scene": "res://scenes/item_cup.tscn"},
	{"id": "water", "tab": "drinks", "name": "ရေသန့်", "price": 200, "color": Color(0.35, 0.6, 0.9), "scene": "res://scenes/item_cup.tscn"},
	{"id": "coffee", "tab": "drinks", "name": "ကော်ဖီ", "price": 600, "color": Color(0.3, 0.2, 0.15), "scene": "res://scenes/item_cup.tscn"},
	{"id": "ice", "tab": "drinks", "name": "ရေခဲ", "price": 100, "color": Color(0.6, 0.85, 0.95), "scene": "res://scenes/item_cup.tscn"},
	{"id": "burgerbox", "tab": "pack", "name": "ဘာဂါစက္ကူဘူး", "price": 100, "color": Color(0.78, 0.55, 0.28), "scene": ""},
	{"id": "cup", "tab": "pack", "name": "အအေးခွက်", "price": 100, "color": Color(0.92, 0.92, 0.92), "scene": ""},
	{"id": "bag", "tab": "pack", "name": "ပိုက်", "price": 50, "color": Color(0.55, 0.55, 0.58), "scene": ""},
	{"id": "tissue", "tab": "pack", "name": "တစ်ရှူး", "price": 150, "color": Color(0.85, 0.85, 0.8), "scene": ""},
	{"id": "grill", "tab": "equip", "name": "အသားကင်စက်", "price": 3000, "color": Color(0.45, 0.25, 0.22), "scene": ""},
	{"id": "fryer", "tab": "equip", "name": "ဆီပူကြော်စက်", "price": 2500, "color": Color(0.62, 0.65, 0.7), "scene": ""},
	{"id": "fridge", "tab": "equip", "name": "ရေခဲသေတ္တာ", "price": 4000, "color": Color(0.88, 0.9, 0.92), "scene": ""},
	{"id": "cashcounter", "tab": "equip", "name": "ငွေရှင်းကောင်တာ", "price": 5000, "color": Color(0.5, 0.36, 0.24), "scene": ""},
	{"id": "table", "tab": "furn", "name": "စားပွဲ", "price": 2000, "color": Color(0.6, 0.4, 0.22), "scene": ""},
	{"id": "chair", "tab": "furn", "name": "ထိုင်ခုံ", "price": 800, "color": Color(0.65, 0.45, 0.25), "scene": ""},
	{"id": "lamp", "tab": "furn", "name": "မီးဆိုင်း", "price": 1200, "color": Color(0.95, 0.8, 0.45), "scene": ""},
	{"id": "sign", "tab": "furn", "name": "ဆိုင်းဘုတ်", "price": 1500, "color": Color(0.8, 0.25, 0.2), "scene": ""},
]

# ---- Story kit/upgrade (အဆင့်မြှင့် tab) ----
const UPGS := [
	{"id": "stove_kit", "kind": "kit", "name": "Stove + Pot", "price": 1500},
	{"id": "table_kit", "kind": "kit", "name": "Table set", "price": 1000},
	{"id": "meat_kit", "kind": "kit", "name": "Meat basket", "price": 500},
	{"id": "extra_table", "kind": "upg", "name": "Table +1", "price": 300},
	{"id": "fast_stove", "kind": "upg", "name": "Fast Stove", "price": 400},
	{"id": "marketing", "kind": "upg", "name": "Marketing", "price": 250},
	{"id": "deco_menu", "kind": "deco", "name": "Menu Board", "price": 250},
	{"id": "deco_lamps", "kind": "deco", "name": "Hanging Lamps", "price": 200},
	{"id": "deco_flower", "kind": "deco", "name": "Flower Pot", "price": 150},
]

@onready var money_label: Label = $MoneyLabel
@onready var objective_label: Label = $ObjectiveLabel
@onready var supply_root: Control = $SupplyRoot

var eco = null
var story = null
var supply = null

var shop_icon: Button
var dim_rect: ColorRect
var panel: PanelContainer
var panel_money: Label
var toast_label: Label
var toast_timer: Timer
var grid: GridContainer
var cart_label: Label
var order_button: Button

var tab_buttons := {}     # tab_id → Button
var tab_cards := {}       # tab_id → Array[Control]
var upg_buttons := {}     # upg id → Buy Button (check_scene မှ သုံးသည်)
var plus_buttons := {}    # item id → "+" Button
var minus_buttons := {}   # item id → "−" Button
var qty_labels := {}      # item id → qty Label
var cart := {}            # item id → qty
var cart_total := 0
var active_tab := "food"


func _ready() -> void:
	eco = get_tree().get_first_node_in_group("economy")
	story = get_tree().get_first_node_in_group("story")
	supply = get_tree().get_first_node_in_group("supply")
	UIFont.apply(money_label)
	UIFont.apply(objective_label)
	_build_icon()
	_build_panel()
	if eco == null:
		return
	eco.money_changed.connect(_on_money_changed)
	eco.upgrade_bought.connect(_on_upgrade_bought)
	if story != null:
		story.phase_changed.connect(_on_phase_changed)
		_apply_phase_ui(story.phase)
	else:
		shop_icon.visible = true
		_apply_phase_ui(4)
	_on_money_changed(int(eco.money))


# ================= Panel တည်ဆောက် =================
func _build_icon() -> void:
	# Shop Icon — ဘယ်အပေါ် (cart ပုံ) — အဆင့် ၂ (ဆိုင်ဝယ်ပြီး) မှ ပေါ်သည်
	shop_icon = Button.new()
	shop_icon.name = "ShopIconBtn"
	shop_icon.position = Vector2(12, 8)
	shop_icon.size = Vector2(56, 56)
	shop_icon.icon = load("res://assets/ui/shop_cart.png")
	shop_icon.expand_icon = true
	shop_icon.focus_mode = Control.FOCUS_NONE
	shop_icon.tooltip_text = "ဆိုင် — ပစ္စည်း ဝယ်ယူမှု"
	shop_icon.add_theme_stylebox_override("normal", _sb(Color(0.12, 0.13, 0.17, 0.92), 10))
	shop_icon.add_theme_stylebox_override("hover", _sb(Color(0.18, 0.2, 0.26, 0.95), 10))
	shop_icon.add_theme_stylebox_override("pressed", _sb(Color(0.95, 0.62, 0.2, 0.95), 10))
	shop_icon.pressed.connect(_toggle_panel)
	shop_icon.visible = false
	add_child(shop_icon)


func _build_panel() -> void:
	# Dim (နောက်ခံ မှုင်း) + Center + Panel + VBox(header/tabs/scroll/grid/cartbar/toast)
	dim_rect = ColorRect.new()
	dim_rect.name = "Dim"
	dim_rect.color = Color(0, 0, 0, 0.45)
	dim_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim_rect.gui_input.connect(_on_dim_input)
	supply_root.add_child(dim_rect)

	var center := CenterContainer.new()
	center.name = "Center"
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	supply_root.add_child(center)

	panel = PanelContainer.new()
	panel.name = "ShopBox"
	panel.add_theme_stylebox_override("panel", _sb_panel())
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)

	# Header — Back icon + ခေါင်းစဉ် + ငွေ
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	vb.add_child(head)
	var back := Button.new()
	back.name = "BackBtn"
	back.text = "ပြန်"
	back.icon = load("res://assets/ui/back_arrow.png")
	back.expand_icon = true
	back.custom_minimum_size = Vector2(92, 40)
	back.focus_mode = Control.FOCUS_NONE
	back.add_theme_stylebox_override("normal", _sb(Color(0.2, 0.22, 0.28), 9))
	back.add_theme_stylebox_override("hover", _sb(Color(0.28, 0.3, 0.38), 9))
	back.add_theme_stylebox_override("pressed", _sb(Color(0.95, 0.62, 0.2), 9))
	back.pressed.connect(close_panel)
	head.add_child(back)
	var title := Label.new()
	title.text = "ဆိုင် — ပစ္စည်း ဝယ်ယူမှု"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.85))
	head.add_child(title)
	panel_money = Label.new()
	panel_money.add_theme_font_size_override("font_size", 20)
	panel_money.add_theme_color_override("font_color", Color(1, 0.92, 0.6))
	head.add_child(panel_money)

	# Tab bar — icon + text / active highlight
	var tabs := HBoxContainer.new()
	tabs.name = "TabBar"
	tabs.add_theme_constant_override("separation", 6)
	vb.add_child(tabs)
	for t in TABS:
		var b := Button.new()
		b.text = t.label
		b.icon = load(t.icon)
		b.expand_icon = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 44)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 16)
		b.pressed.connect(_show_tab.bind(t.id))
		tabs.add_child(b)
		tab_buttons[t.id] = b

	# Items scroll + grid
	var scroll := ScrollContainer.new()
	scroll.name = "ItemScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 290)
	vb.add_child(scroll)
	grid = GridContainer.new()
	grid.name = "ItemGrid"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)

	# Cards — tab အလိုက် စုံ
	for t in TABS:
		tab_cards[t.id] = []
	if story != null and story.KIT_PRICES != null:
		pass  # kit စျေးနှုန်း story.KIT_PRICES မှ သုံးသည် (card ဘယ်မှာ ပြသည်)
	for it in ITEMS:
		var c := _build_item_card(it)
		grid.add_child(c)
		tab_cards[it.tab].append(c)
		c.visible = false
	for u in UPGS:
		var c := _build_upg_card(u)
		grid.add_child(c)
		tab_cards["upg"].append(c)
		c.visible = false

	# Cart bar
	var cartbar := HBoxContainer.new()
	cartbar.name = "CartBar"
	cartbar.add_theme_constant_override("separation", 8)
	vb.add_child(cartbar)
	cart_label = Label.new()
	cart_label.text = "ခြင်း: ၀ ပစ္စည်း — ၀ ks"
	cart_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cart_label.add_theme_font_size_override("font_size", 16)
	cartbar.add_child(cart_label)
	var clear := Button.new()
	clear.name = "ClearBtn"
	clear.text = "ရှင်း"
	clear.custom_minimum_size = Vector2(72, 42)
	clear.focus_mode = Control.FOCUS_NONE
	clear.add_theme_stylebox_override("normal", _sb(Color(0.2, 0.22, 0.28), 9))
	clear.add_theme_stylebox_override("hover", _sb(Color(0.28, 0.3, 0.38), 9))
	clear.add_theme_stylebox_override("pressed", _sb(Color(0.4, 0.14, 0.14), 9))
	clear.pressed.connect(_clear_cart)
	cartbar.add_child(clear)
	order_button = Button.new()
	order_button.name = "OrderBtn"
	order_button.text = "အော်ဒါတင် ✓"
	order_button.custom_minimum_size = Vector2(150, 42)
	order_button.focus_mode = Control.FOCUS_NONE
	order_button.add_theme_font_size_override("font_size", 17)
	order_button.add_theme_stylebox_override("normal", _sb(Color(0.9, 0.55, 0.15), 9))
	order_button.add_theme_stylebox_override("hover", _sb(Color(1.0, 0.65, 0.25), 9))
	order_button.add_theme_stylebox_override("pressed", _sb(Color(0.75, 0.45, 0.1), 9))
	order_button.pressed.connect(_order)
	cartbar.add_child(order_button)

	# Toast
	toast_label = Label.new()
	toast_label.name = "Toast"
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_size_override("font_size", 16)
	toast_label.visible = false
	vb.add_child(toast_label)
	toast_timer = Timer.new()
	toast_timer.wait_time = 2.4
	toast_timer.one_shot = true
	toast_timer.timeout.connect(func() -> void: toast_label.visible = false)
	vb.add_child(toast_timer)

	# Font အားလုံး — မြန်မာ (recursion)
	_apply_fonts(supply_root)


func _apply_fonts(n: Node) -> void:
	if n is Control:
		UIFont.apply(n)
	for c in n.get_children():
		_apply_fonts(c)


func _build_item_card(item: Dictionary) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "Card_%s" % item.id
	card.add_theme_stylebox_override("panel", _sb(Color(0.17, 0.18, 0.23), 9))
	card.custom_minimum_size = Vector2(238, 62)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	card.add_child(h)
	if item.has("icon"):
		var tr := TextureRect.new()
		tr.texture = load(item.icon)
		tr.custom_minimum_size = Vector2(40, 40)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(tr)
	else:
		h.add_child(_swatch(item.color))
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	vb.add_theme_constant_override("separation", 0)
	var nm := Label.new()
	nm.text = item.name
	nm.add_theme_font_size_override("font_size", 15)
	vb.add_child(nm)
	var pr := Label.new()
	pr.text = "%s ks" % _fmt(int(item.price))
	pr.add_theme_font_size_override("font_size", 13)
	pr.add_theme_color_override("font_color", Color(1, 0.82, 0.45))
	vb.add_child(pr)
	h.add_child(vb)
	var minus := _mini_btn("−", Color(0.35, 0.2, 0.2))
	var plus := _mini_btn("+", Color(0.2, 0.35, 0.2))
	var qty := Label.new()
	qty.text = "0"
	qty.custom_minimum_size = Vector2(26, 0)
	qty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	qty.add_theme_font_size_override("font_size", 17)
	h.add_child(minus)
	h.add_child(qty)
	h.add_child(plus)
	minus.pressed.connect(_add.bind(item.id, -1))
	plus.pressed.connect(_add.bind(item.id, 1))
	minus_buttons[item.id] = minus
	plus_buttons[item.id] = plus
	qty_labels[item.id] = qty
	return card


func _build_upg_card(u: Dictionary) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "Upg_%s" % u.id
	card.add_theme_stylebox_override("panel", _sb(Color(0.17, 0.18, 0.23), 9))
	card.custom_minimum_size = Vector2(238, 62)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	card.add_child(h)
	h.add_child(_swatch(Color(0.28, 0.42, 0.62)))
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	vb.add_theme_constant_override("separation", 0)
	var nm := Label.new()
	nm.text = u.name
	nm.add_theme_font_size_override("font_size", 15)
	vb.add_child(nm)
	var pr := Label.new()
	pr.text = "%s ks" % _fmt(int(u.price))
	pr.add_theme_font_size_override("font_size", 13)
	pr.add_theme_color_override("font_color", Color(1, 0.82, 0.45))
	vb.add_child(pr)
	h.add_child(vb)
	var buy := Button.new()
	buy.text = "ဝယ် ✓"
	buy.custom_minimum_size = Vector2(84, 36)
	buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buy.focus_mode = Control.FOCUS_NONE
	buy.add_theme_stylebox_override("normal", _sb(Color(0.2, 0.45, 0.28), 9))
	buy.add_theme_stylebox_override("hover", _sb(Color(0.26, 0.56, 0.35), 9))
	buy.add_theme_stylebox_override("pressed", _sb(Color(0.15, 0.35, 0.2), 9))
	if u.kind == "kit":
		buy.pressed.connect(_on_kit_pressed.bind(u.id))
	else:
		buy.pressed.connect(func() -> void: eco.buy_upgrade(u.id))
	h.add_child(buy)
	upg_buttons[u.id] = buy
	return card


func _swatch(c: Color) -> Panel:
	var sw := Panel.new()
	sw.custom_minimum_size = Vector2(36, 36)
	sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sw.add_theme_stylebox_override("panel", _sb(c, 8))
	return sw


func _mini_btn(txt: String, c: Color) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(32, 32)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_stylebox_override("normal", _sb(c, 7))
	b.add_theme_stylebox_override("hover", _sb(c.lightened(0.2), 7))
	b.add_theme_stylebox_override("pressed", _sb(c.darkened(0.2), 7))
	return b


# ================= StyleBox helpers =================
func _sb(c: Color, r: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(r)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	return sb


func _sb_panel() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.11, 0.14, 0.97)
	sb.set_corner_radius_all(14)
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_color = Color(0.95, 0.62, 0.2, 0.6)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb


# ================= Tab / Cart / Order =================
func _show_tab(id: String) -> void:
	active_tab = id
	for t in TABS:
		var b: Button = tab_buttons[t.id]
		var act: bool = t.id == id
		var cb := Color(0.95, 0.62, 0.2) if act else Color(0.15, 0.16, 0.2)
		b.add_theme_stylebox_override("normal", _sb(cb, 9))
		b.add_theme_stylebox_override("hover", _sb(cb.lightened(0.15), 9))
		b.add_theme_stylebox_override("pressed", _sb(cb.darkened(0.15), 9))
		for c in tab_cards[t.id]:
			c.visible = act
	_refresh_cart()


func _toggle_panel() -> void:
	if supply_root.visible:
		close_panel()
	else:
		open_panel()


func open_panel() -> void:
	# Responsive — မျက်နှာပြင် ၈၆%/၉၀% ထက် မကျော်
	var vp := supply_root.get_viewport().get_visible_rect().size
	var w := minf(880.0, vp.x * 0.86)
	var h := minf(620.0, vp.y * 0.9)
	panel.custom_minimum_size = Vector2(w, h)
	grid.columns = 3 if w >= 760.0 else 2
	supply_root.visible = true
	_show_tab(active_tab)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close_panel() -> void:
	supply_root.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_dim_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		close_panel()


func _input(ev: InputEvent) -> void:
	if ev.is_action_pressed("ui_cancel") and supply_root.visible:
		close_panel()


func _add(id: String, delta: int) -> void:
	var q := int(cart.get(id, 0)) + delta
	q = clampi(q, 0, 99)
	if q == 0:
		cart.erase(id)
	else:
		cart[id] = q
	_refresh_cart()


func _clear_cart() -> void:
	cart.clear()
	_refresh_cart()


func _calc_total() -> int:
	var total := 0
	for it in ITEMS:
		total += int(cart.get(it.id, 0)) * int(it.price)
	return total


func _refresh_cart() -> void:
	var count := 0
	for id in cart:
		count += int(cart[id])
	cart_total = _calc_total()
	cart_label.text = "ခြင်း: %d ပစ္စည်း — %s ks" % [count, _fmt(cart_total)]
	for it in ITEMS:
		if qty_labels.has(it.id):
			qty_labels[it.id].text = str(int(cart.get(it.id, 0)))


func _order() -> void:
	var total := _calc_total()
	if total == 0:
		_toast("ခြင်းထဲ ပစ္စည်း မရှိပါ", false)
		return
	if eco == null or not eco.spend(total):
		_toast("ငွေ မလုံလောက်ပါ — %s ks လိုအပ်" % _fmt(total), false)
		return
	if supply != null:
		for it in ITEMS:
			var q := int(cart.get(it.id, 0))
			if q > 0:
				# Story Part 2 — အသား (raw) များ ရေခဲသေတ္တာထဲ တိုက်ရိုက် သိမ်း
				var _receiver = null
				if it.get("raw", false):
					_receiver = get_tree().get_first_node_in_group("fridge")
				supply.deliver(it.id, q, it.name, it.color, String(it.get("scene", "")), _receiver)
	cart.clear()
	_refresh_cart()
	_toast("✓ အော်ဒါ အောင်မြင် — %s ks" % _fmt(total), true)


func _toast(msg: String, ok: bool) -> void:
	toast_label.text = msg
	var tc := Color(0.5, 1, 0.6) if ok else Color(1, 0.55, 0.45)
	toast_label.add_theme_color_override("font_color", tc)
	toast_label.visible = true
	toast_timer.start()


# ================= Story kit (Phase 5 logic — အဆင့်မြှင့် tab) =================
func _on_kit_pressed(id: String) -> void:
	if story != null:
		story.buy_item(id)
	var b: Button = upg_buttons[id]
	if bool(story.essentials.get(id, false)):
		b.disabled = true
		b.text = _bought_text(id)


func _bought_text(id: String) -> String:
	match id:
		"stove_kit": return "Stove Bought!"
		"table_kit": return "Table set Bought!"
		"meat_kit": return "Meat basket Bought!"
	return "Bought!"


func _on_phase_changed(phase: int, objective: String) -> void:
	objective_label.text = objective
	_apply_phase_ui(phase)


func _apply_phase_ui(phase: int) -> void:
	shop_icon.visible = phase >= 2
	# kit — အဆင့် ၂ မှာသာ / upgrade + အလှဆင် — အဆင့် ၄ (ဆိုင်ဖွင့်ပြီး) မှာ ပေါ်သည်
	for u in UPGS:
		var b: Button = upg_buttons[u.id]
		b.visible = (phase == 2) if u.kind == "kit" else (phase >= 4)
		if u.kind == "kit":
			var bought: bool = bool(story.essentials.get(u.id, false)) if story != null else false
			b.disabled = bought
			if bought:
				b.text = _bought_text(u.id)
	_refresh_buttons()


func _on_money_changed(amount: int) -> void:
	money_label.text = "Money: %s ks" % _fmt(amount)
	if panel_money != null:
		panel_money.text = "%s ks" % _fmt(amount)
	_refresh_buttons()


func _refresh_buttons() -> void:
	if eco == null:
		return
	for u in UPGS:
		var b: Button = upg_buttons[u.id]
		if u.kind == "kit":
			var bought: bool = bool(story.essentials.get(u.id, false)) if story != null else false
			var price: int = int(story.KIT_PRICES[u.id]) if story != null else 0
			if not bought:
				b.disabled = eco.money < price
		else:
			b.disabled = not eco.can_afford(u.id)


func _on_upgrade_bought(id: String) -> void:
	match id:
		"fast_stove":
			upg_buttons["fast_stove"].text = "Fast Stove On!"
		"marketing":
			upg_buttons["marketing"].text = "Marketing On!"
		"deco_menu":
			upg_buttons["deco_menu"].text = "Bought!"
		"deco_lamps":
			upg_buttons["deco_lamps"].text = "Bought!"
		"deco_flower":
			upg_buttons["deco_flower"].text = "Bought!"


func _fmt(v: int) -> String:
	# 1,000-comma format — "10,000"
	var s := str(v)
	var out := ""
	var cnt := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		cnt += 1
		if cnt % 3 == 0 and i > 0:
			out = "," + out
	return out
