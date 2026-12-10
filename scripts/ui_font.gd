# ==============================================================
# မြန်မာ UI font helper — Noto Sans Myanmar (OFL license)
# Godot default font ထဲ မြန်မာ glyph မပါသဖြင့် project assets/fonts မှာ ထည့်သည်
# Latin (5,000 ks စာသားများ) အတွက် DejaVu Sans ကို fallback ချိတ်သည်
# load() မအောင်မြင်လျှင် null ပြန်သည် — caller များက အင်္ဂလိပ်စာ အတိုင်း ဆက်သုံးသည်
# ==============================================================
extends RefCounted

const FONT_MYA := "res://assets/fonts/NotoSansMyanmar-Regular.ttf"
const FONT_LAT := "res://assets/fonts/DejaVuSans.ttf"

static var _font: Font = null
static var _tried := false


static func get_font() -> Font:
	if _tried:
		return _font
	_tried = true
	var mya = load(FONT_MYA)
	var lat = load(FONT_LAT)
	if mya != null and lat != null:
		mya.fallbacks = [lat]
		_font = mya
	return _font


static func apply(control: Control) -> void:
	var f := get_font()
	if f != null:
		control.add_theme_font_override("font", f)


static func apply3d(label3d: Label3D) -> void:
	if label3d == null:
		return
	var f := get_font()
	if f != null:
		label3d.font = f
