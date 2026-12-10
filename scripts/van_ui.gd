# ==============================================================
# Van UI — Phase 1 Mobile touch controls + driving HUD
# Touch buttons — Control._gui_input မှာ ScreenTouch + Mouse နှစ်မျိုးလုပ်
# (emulate_mouse_from_touch=false project setting နဲ့လည်း အလုပ်လုပ်)
# ဘယ်ဘက် — ◀ ▶ (steering) / ညာဘက် — ▲ ▼ (throttle) + PARK ခလုတ်
# Arrow ပုံများ — Polygon2D (font မမှီ) / anchors ဖြင့် ဘယ်ညာ ကပ်
# v50.12 — Enter/Exit Van စနစ် —
#   Walk mode — မောင်းခလုတ်များ ဖျောက် + Player ကားအနီး (3.5m) ရောက်မှ
#               "+ Play" ခလုတ် ပေါ် (van_mode.player_near_van())
#   Drive mode — "+ Play" အစား "ထွက်မယ်" ခလုတ် ပြ (နှိပ် → ကားဆင်း)
# ==============================================================
extends CanvasLayer

const UIFont = preload("res://scripts/ui_font.gd")

const ARROW_COL := Color(1, 1, 1, 0.92)
const BTN := 120.0

var _main: Node = null            # Main root (van_mode.gd) — enter/exit ခေါ်ရန်
var _van: Node = null
var _world: Node = null           # v51.0 — van_world.gd — zone_name_for
var _mode := "walk"               # "walk" | "drive"
var _speed_label: Label
var _status_label: Label
var _zone_label: Label            # v51.0 — Phase 5.0 ဇုန်အမည် HUD
var _toast: Label
var _toast_t := 0.0
var _hint: Label
var _btn_park: Button
var _btn_enter: Button
var _btn_exit: Button
var _btn_open: Button          # v50.15 — "ဆိုင်ဖွင့်မယ်" (drive + parked + spot)
var _btn_close: Button         # v50.15 — "ဆိုင်သိမ်းမယ်" (truck mode)
var _truck_money: Label        # v50.15 — ငွေ + spot multiplier (truck mode)
var _eco = null                # economy.gd — money_changed (truck label update)
var _drive_ctls: Array[Control] = []   # ◀▶▲▼ + PARK — drive mode မှာသာ ပြ
var _drive_hud: Array[Control] = []    # speed + status — drive mode မှာသာ ပြ

func _ready() -> void:
	_build_hud()
	_build_buttons()
	set_mode("walk")              # boot — Walk mode (Player မြေပြင်ပေါ်)
	# v50.15 — economy — truck mode ငွေ label update
	_eco = get_tree().get_first_node_in_group("economy")
	if _eco != null and _eco.has_signal("money_changed"):
		_eco.money_changed.connect(_on_money_changed)
	call_deferred("_bind_van")

func _bind_van() -> void:
	_van = get_tree().get_first_node_in_group("van_rig")
	_main = get_parent()
	_world = get_tree().get_first_node_in_group("van_world")
	if _van == null:
		return
	_van.spot_changed.connect(_on_spot)
	_van.parked_changed.connect(_on_parked)
	_update_park_btn(false)

# anchor (ax, ay) ပေါ် မူတည် offsets — l/t = anchor မှ ဘယ်ညာ/အပေါ်အောက်
func _ctl(l: float, t: float, w: float, h: float, ax: float, ay: float) -> Control:
	var c := Control.new()
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = l
	c.offset_top = t
	c.offset_right = l + w
	c.offset_bottom = t + h
	add_child(c)
	return c

# ================= HUD =================
func _lbl(parent: Control, sz: int, col: Color, align: int) -> Label:
	var lb := Label.new()
	lb.add_theme_font_size_override("font_size", sz)
	lb.add_theme_color_override("font_color", col)
	lb.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	lb.add_theme_constant_override("outline_size", maxi(4, sz / 5))
	lb.horizontal_alignment = align
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIFont.apply(lb)
	parent.add_child(lb)
	return lb

func _build_hud() -> void:
	# v51.0 — zone label top-center (mode အားလုံး ပြ) — speed ကို အပေါ်ညာ
	# ရွှေ့ (status ဘယ် y46 / money ညာ y84 နဲ့ မထပ်ရ)
	var zc := _ctl(-190, 10, 380, 34, 0.5, 0.0)
	_zone_label = _lbl(zc, 20, Color(0.75, 0.95, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_zone_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sc := _ctl(-186, 10, 176, 40, 1.0, 0.0)
	_speed_label = _lbl(sc, 30, Color(1, 0.95, 0.7), HORIZONTAL_ALIGNMENT_RIGHT)
	_speed_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_drive_hud.append(sc)
	# v50.17 — status ကို အပေါ်ဘယ် ရွှေ့ (top-center = Order Bubble နေရာ
	# အဖြစ် ချန်ထား — bubble စာသားနဲ့ မထပ်)
	var st := _ctl(14, 46, 560, 30, 0.0, 0.0)
	_status_label = _lbl(st, 17, Color(1, 1, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
	_status_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	var tc := _ctl(-340, -180, 680, 36, 0.5, 0.5)
	_toast = _lbl(tc, 20, Color(0.75, 1, 0.75), HORIZONTAL_ALIGNMENT_CENTER)
	_toast.set_anchors_preset(Control.PRESET_FULL_RECT)
	var hint := _ctl(12, -34, 700, 26, 0.0, 1.0)
	_hint = _lbl(hint, 15, Color(1, 1, 1, 0.75), HORIZONTAL_ALIGNMENT_LEFT)
	_hint.set_anchors_preset(Control.PRESET_FULL_RECT)

# ================= touch buttons =================
# ခလုတ် အရောင် ပုံစံတူ — bg color ပြောင်းပြီး ပြန်သုံး (PARK/Play/Exit)
func _styled_btn(text: String, bg: Color) -> Button:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(12)
	var sb2 := sb.duplicate()
	sb2.bg_color = Color(bg.r * 0.6, bg.g * 0.6, bg.b * 0.6, bg.a)
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", sb)
	b.add_theme_stylebox_override("pressed", sb2)
	b.add_theme_stylebox_override("disabled", sb2)
	b.add_theme_color_override("font_color", Color(1, 1, 1))
	b.add_theme_color_override("font_disabled_color", Color(0.7, 0.7, 0.7, 0.6))
	b.focus_mode = Control.FOCUS_NONE
	UIFont.apply(b)
	return b

func _build_buttons() -> void:
	# ဘယ်ဘက် cluster — steering ◀ ▶
	_drive_ctls.append(_make_arrow(PI, 16, -150))          # ◀
	_drive_ctls.append(_make_arrow(0.0, 146, -150))        # ▶
	# ညာဘက် cluster — throttle ▲ ▼
	_drive_ctls.append(_make_arrow(-PI * 0.5, -282, -150)) # ▲
	_drive_ctls.append(_make_arrow(PI * 0.5, -146, -150))  # ▼
	# PARK — ▲▼ အပေါ် (ညာဘက် anchor)
	_btn_park = _styled_btn("PARK", Color(0.14, 0.5, 0.2, 0.92))
	_btn_park.anchor_left = 1.0
	_btn_park.anchor_right = 1.0
	_btn_park.anchor_top = 1.0
	_btn_park.anchor_bottom = 1.0
	_btn_park.offset_left = -282
	_btn_park.offset_top = -226
	_btn_park.offset_right = -146
	_btn_park.offset_bottom = -164
	_btn_park.gui_input.connect(_on_park_input)
	add_child(_btn_park)
	_drive_ctls.append(_btn_park)
	# "+ Play" — ကားအနီး ရောက်မှ ပေါ်မည် (Walk mode) — အောက် ဗဟို
	_btn_enter = _styled_btn("+ Play — ကားတက်မယ်", Color(0.16, 0.45, 0.85, 0.94))
	_btn_enter.anchor_left = 0.5
	_btn_enter.anchor_right = 0.5
	_btn_enter.anchor_top = 1.0
	_btn_enter.anchor_bottom = 1.0
	_btn_enter.offset_left = -150
	_btn_enter.offset_top = -150
	_btn_enter.offset_right = 150
	_btn_enter.offset_bottom = -88
	_btn_enter.gui_input.connect(_on_enter_input)
	add_child(_btn_enter)
	# "ထွက်မယ်" — ကားဆင်း (Drive mode) — အောက် ဗဟို (Play နေရာတူ — တပြိုင်နက် မပေါ်)
	_btn_exit = _styled_btn("ထွက်မယ် — ကားဆင်း", Color(0.85, 0.4, 0.12, 0.94))
	_btn_exit.anchor_left = 0.5
	_btn_exit.anchor_right = 0.5
	_btn_exit.anchor_top = 1.0
	_btn_exit.anchor_bottom = 1.0
	_btn_exit.offset_left = -150
	_btn_exit.offset_top = -150
	_btn_exit.offset_right = 150
	_btn_exit.offset_bottom = -88
	_btn_exit.gui_input.connect(_on_exit_input)
	add_child(_btn_exit)
	# v50.15 — "ဆိုင်ဖွင့်မယ် (Open Truck)" — Drive မှာ parked + spot ရောက်မှ ပေါ်
	_btn_open = _styled_btn("ဆိုင်ဖွင့်မယ် — Open Truck", Color(0.85, 0.45, 0.05, 0.95))
	_btn_open.anchor_left = 0.5
	_btn_open.anchor_right = 0.5
	_btn_open.anchor_top = 1.0
	_btn_open.anchor_bottom = 1.0
	_btn_open.offset_left = -160
	_btn_open.offset_top = -226
	_btn_open.offset_right = 160
	_btn_open.offset_bottom = -164
	_btn_open.gui_input.connect(_on_open_input)
	add_child(_btn_open)
	_btn_open.visible = false
	# v50.15 — "ဆိုင်သိမ်းမယ် (Close Truck)" — Truck mode မှာသာ ပေါ်
	_btn_close = _styled_btn("ဆိုင်သိမ်းမယ် — Drive", Color(0.55, 0.16, 0.14, 0.95))
	_btn_close.anchor_left = 0.5
	_btn_close.anchor_right = 0.5
	_btn_close.anchor_top = 1.0
	_btn_close.anchor_bottom = 1.0
	_btn_close.offset_left = -150
	_btn_close.offset_top = -150
	_btn_close.offset_right = 150
	_btn_close.offset_bottom = -88
	_btn_close.gui_input.connect(_on_close_input)
	add_child(_btn_close)
	_btn_close.visible = false
	# v50.17 — Truck money — အပေါ်ညာ (player money အောက်ဘက် y84 — status
	# band (y46-76) နဲ့လည်း မထပ်; top-center = Order Bubble zone အလွတ်)
	var tm := _ctl(-470, 84, 458, 30, 1.0, 0.0)
	_truck_money = _lbl(tm, 18, Color(0.65, 1, 0.75), HORIZONTAL_ALIGNMENT_RIGHT)
	_truck_money.set_anchors_preset(Control.PRESET_FULL_RECT)
	_truck_money.visible = false

# arrow button — rot: 0=▶, π=◀, -π/2=▲, π/2=▼
func _make_arrow(rot: float, l: float, t: float) -> Control:
	var c := _ctl(l, t, BTN, BTN, 1.0 if l < 0 else 0.0, 1.0)
	c.gui_input.connect(_on_btn_input.bind(c))
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.12, 0.16, 0.35)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(bg)
	var pg := Polygon2D.new()
	var r := 34.0
	pg.polygon = PackedVector2Array([
		Vector2(r, 0), Vector2(-r * 0.72, r * 0.82), Vector2(-r * 0.28, 0),
		Vector2(-r * 0.72, -r * 0.82)])
	pg.color = ARROW_COL
	pg.rotation = rot
	pg.position = Vector2(BTN * 0.5, BTN * 0.5)
	c.add_child(pg)
	c.set_meta("arrow_rot", rot)
	return c

# ================= mode switch (van_mode က ခေါ်သည်) =================
func set_mode(m: String) -> void:
	_mode = m
	var drive := m == "drive"
	var truck := m == "truck"
	for c in _drive_ctls:
		c.visible = drive
	for c in _drive_hud:
		c.visible = drive
	_btn_exit.visible = drive
	_btn_enter.visible = false    # _process မှာ near စစ်ပြီး ပြမည်
	_btn_open.visible = false     # drive _process မှာ parked+spot စစ်ပြီး ပြမည်
	_btn_close.visible = truck
	_truck_money.visible = truck
	if drive:
		_hint.text = "◀▶▲▼ = မောင်းနှင်  |  PARK = ရပ်နား  |  ထွက်မယ် (E) = ကားဆင်း  |  R = ပြန်ညှိ"
		_status_label.text = "Van Mode — မြို့အတွင်း မောင်းနှင်ပါ"
		_status_label.add_theme_color_override("font_color", Color(1, 1, 0.85))
	elif truck:
		# v50.15 — Food Truck mode
		_hint.text = "Cook = ဒယ်အိုးချိန်ပြီး E  |  Serve = ဖောက်သည်ချိန်ပြီး E  |  ဆိုင်သိမ်း = ခလုတ်"
		_status_label.text = "Food Truck Mode — မှာယူ/ချက်/Serve လုပ်ပါ"
		_status_label.add_theme_color_override("font_color", Color(1, 0.85, 0.5))
		_update_truck_money()
	else:
		_hint.text = "Joystick = လမ်းလျှောက်  |  ကားအနီးသွားပြီး + Play (E) = ကားတက်"
		_status_label.text = "Walk Mode — မြို့ပတ် လမ်းလျှောက်ပါ"
		_status_label.add_theme_color_override("font_color", Color(0.7, 0.9, 1, 0.9))

# toast — အခြေအနေ စာသား ခဏ ပြ (van_mode enter/exit က ခေါ်သည်)
func toast(msg: String, t := 3.0) -> void:
	_toast.text = msg
	_toast_t = t

# ================= button input =================
func _on_btn_input(ev: InputEvent, btn: Control) -> void:
	var pressed := false
	var released := false
	if ev is InputEventScreenTouch:
		pressed = ev.pressed
		released = not ev.pressed
	elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		pressed = ev.pressed
		released = not ev.pressed
	if pressed:
		btn.modulate.a = 0.55
		_apply_btn_state(btn, true)
	elif released:
		btn.modulate.a = 1.0
		_apply_btn_state(btn, false)

func _apply_btn_state(btn: Control, on: bool) -> void:
	if _van == null:
		return
	var rot: float = btn.get_meta("arrow_rot", 0.0)
	if is_equal_approx(rot, 0.0):        # ▶ steer right
		_van.touch_steer = -1.0 if on else 0.0
	elif is_equal_approx(rot, PI):       # ◀ steer left
		_van.touch_steer = 1.0 if on else 0.0
	elif rot < 0.0:                      # ▲ forward
		_van.touch_throttle = 1.0 if on else 0.0
	else:                                # ▼ reverse
		_van.touch_throttle = -1.0 if on else 0.0

func _on_park_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed:
		_toggle_park()
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_toggle_park()

func _on_enter_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed:
		_enter_van()
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_enter_van()

func _on_exit_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed:
		_exit_van()
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_exit_van()

# v50.15 — Open Truck / Close Truck ခလုတ်
func _on_open_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed:
		_open_truck()
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_open_truck()

func _on_close_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed:
		_close_truck()
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_close_truck()

func _open_truck() -> void:
	if _main != null and _main.has_method("open_truck"):
		_main.open_truck()

func _close_truck() -> void:
	if _main != null and _main.has_method("close_truck"):
		_main.close_truck()

func _toggle_park() -> void:
	if _van == null:
		return
	if _van.parked:
		_van.set_parked(false)
	else:
		_van.set_parked(true)

func _enter_van() -> void:
	if _main != null and _main.has_method("enter_van"):
		_main.enter_van()

func _exit_van() -> void:
	if _main != null and _main.has_method("exit_van"):
		_main.exit_van()

# ================= van signals =================
func _on_spot(spot: Node3D) -> void:
	if spot != null and not _van.parked:
		var title: String = str(spot.get_meta("title", "Parking"))
		_status_label.text = "%s — ရပ်တော့ပြီး PARK နှိပ်ပါ" % title
		_status_label.add_theme_color_override("font_color", Color(0.5, 1, 0.6))
	else:
		_status_label.text = "Van Mode — မြို့အတွင်း မောင်းနှင်ပါ"
		_status_label.add_theme_color_override("font_color", Color(1, 1, 0.85))
	_update_park_btn(spot != null)

func _on_parked(parked: bool) -> void:
	if parked:
		var title: String = ""
		if _van.near_spot() != null:
			title = str(_van.near_spot().get_meta("title", ""))
		_toast.text = "Food Truck ရပ်နားပြီး ✅ %s (Phase 2 — ဖောက်သည်များ ဝင်လာမည်)" % title
		_toast_t = 4.0
		_status_label.text = "PARKED — GO နှိပ်ပြီး ဆက်မောင်းနှင်ပါ"
	else:
		_toast.text = "ဆက်မောင်းနှင်ပါ!"
		_toast_t = 2.0
	_update_park_btn(not parked)

func _update_park_btn(enabled: bool) -> void:
	if _van != null and _van.parked:
		_btn_park.text = "GO"
		_btn_park.disabled = false
	else:
		_btn_park.text = "PARK"
		_btn_park.disabled = not enabled

# ================= per frame =================
func _process(delta: float) -> void:
	# v51.0 — zone label — van နေရာအတိုင်း ဇုန်အမည် (van_world မှ မေး)
	if _van != null and _world != null and _world.has_method("zone_name_for"):
		var vb: Node3D = _van.get_node_or_null("Van")
		if vb != null:
			var zn: String = _world.zone_name_for(vb.global_position)
			if _zone_label.text != zn:
				_zone_label.text = zn
	if _van != null and _mode == "drive":
		_speed_label.text = "%d km/h" % int(_van.get_speed_kmh())
	if _mode == "drive" and _van != null:
		# v50.15 — parked + spot ပေါ်ရောက် → "ဆိုင်ဖွင့်မယ်" ခလုတ် ပေါ်
		_btn_open.visible = _van.parked and _van.near_spot() != null
	if _mode == "walk" and _main != null and _main.has_method("player_near_van"):
		# Walk mode — ကားအနီး ရောက်မှ "+ Play" ခလုတ် ပြ
		_btn_enter.visible = _main.player_near_van()
	if _toast_t > 0.0:
		_toast_t -= delta
		if _toast_t <= 0.0:
			_toast.text = ""

# ================= v50.15 — truck money label =================
func _on_money_changed(_amount: int) -> void:
	# economy money_changed — truck mode မှာ label ပြန်ရေး
	if _mode == "truck":
		_update_truck_money()

func _update_truck_money() -> void:
	if _truck_money == null:
		return
	var m := int(_eco.money) if _eco != null else 0
	var title := ""
	var mult := 1.0
	if _main != null and _main.has_method("truck_spot_info"):
		var info: Dictionary = _main.truck_spot_info()
		title = str(info.get("title", ""))
		mult = float(info.get("mult", 1.0))
	var spot_txt := ("  %s ×%.1f  —  " % [title, mult]) if title != "" else ""
	# v50.17 — "ငွေ" — player money line ("Money: … ks") နဲ့ မတူစေ; ညာဘက်
	# block အောက်မှာ spot/multiplier ပြ (top-center = bubble zone အလွတ်)
	_truck_money.text = "%sငွေ %s Ks" % [spot_txt, _fmt_money(m)]

func _fmt_money(v: int) -> String:
	# 1,000-comma format (shop_hud.gd _fmt နည်းတူ)
	var s := str(v)
	var out := ""
	var cnt := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		cnt += 1
		if cnt % 3 == 0 and i > 0:
			out = "," + out
	return out
