# ==============================================================
# Restaurant Sim — Phase 3 ဒုတိယအပိုင်း (v50.17) — Day-Night Cycle
# time_of_day (0..24 နာရီ) — ဖြည်းဖြည်း တိုးသည် → Sun (DirectionalLight3D
# ၁ ခုတည်း — နေ+လ နှစ်မျိုးလုပ် — shadow light အပို မထည့် = mobile ပေါ့) +
# anime_sky.gdshader uniforms (ကောင်းကင်/တိမ်/နေ glow) ချော smoothly ပြောင်း
#
# အဆင့် ၄ ခု — မနက်ခင်း 5–10.5 / နေ့ခင်း 10.5–16.5 /
#               နေဝင်ဆည်းဆာ 16.5–20 / ညဘက် 20–5
#
# စမ်းသပ် — set_time(h) / paused / hours_per_sec + Android debug strip
# (⏸ −1h +1h speed) — show_debug_ui=false လုပ်လျှင် ပိတ်
#
# ညဘက် — မှောင်မည်းလွန်းစေမည် မဟုတ် (sky 0.10 ခန့် ပြာ + ambient 0.22) —
# ကြည့်ရလွယ် mood; လ = shader sun disc (LIGHT0_DIRECTION ကို လထောင့်
# ပြောင်းသုံး) အပြာရောင် disc အဖြစ် ပေါ်သည်
# ==============================================================
extends Node

signal phase_changed(new_phase: String)

const UIFont = preload("res://scripts/ui_font.gd")

@export var time_of_day := 10.0        # boot — မနက် ၁၀ နာရီ (Phase 1/2 အလင်းနဲ့ နီး)
@export var hours_per_sec := 0.05      # ၁ ရက် = ~၈ မိနစ် (×5 = ၁ ရက် ~၁.၆ မိနစ်)
@export var paused := false
@export var show_debug_ui := true      # release build မှာ အလိုအလျောက် ပိတ်

const PHASE_MORNING := "မနက်ခင်း"
const PHASE_DAY := "နေ့ခင်း"
const PHASE_SUNSET := "နေဝင်ဆည်းဆာ"
const PHASE_NIGHT := "ညဘက်"

const SPEEDS: Array[float] = [0.05, 0.25, 1.0, 3.0]
const SPEED_NAMES: Array[String] = ["×1", "×5", "×20", "×60"]

# keyframes — t=နာရီ / elev, az = နေထောင့် (deg) / lc,le = light color+energy /
# stop,sbot = sky gradient / cb,cd = တိမ် bright+dark / ea = တိမ်အနား add /
# ha = horizon add / ga = sun glow alpha / sc,ss = နေ(လ) disc color+size /
# ac,ae = ambient color+energy
const KF: Array[Dictionary] = [
	{ # ၀ နာရီ — ညနက်
		"t": 0.0, "elev": -35.0, "az": -100.0,
		"lc": Color(0.30, 0.40, 0.62), "le": 0.22,
		"stop": Color(0.045, 0.07, 0.16), "sbot": Color(0.10, 0.15, 0.30),
		"cb": Color(0.55, 0.62, 0.78), "cd": Color(0.34, 0.40, 0.55),
		"ea": Color(0.10, 0.14, 0.26, 0.5), "ha": Color(0.10, 0.14, 0.28, 0.25),
		"ga": 0.0, "sc": Color(0.88, 0.92, 1.0), "ss": 0.0022,
		"ac": Color(0.45, 0.55, 0.80), "ae": 0.22,
	},
	{ # ၅ နာရီ — မွန်းတွံ (pre-dawn)
		"t": 5.0, "elev": -8.0, "az": 80.0,
		"lc": Color(0.45, 0.42, 0.55), "le": 0.18,
		"stop": Color(0.10, 0.12, 0.26), "sbot": Color(0.28, 0.26, 0.42),
		"cb": Color(0.72, 0.70, 0.82), "cd": Color(0.50, 0.50, 0.66),
		"ea": Color(0.35, 0.30, 0.45, 0.5), "ha": Color(0.40, 0.32, 0.42, 0.4),
		"ga": 0.06, "sc": Color(0.90, 0.90, 1.0), "ss": 0.0022,
		"ac": Color(0.60, 0.60, 0.85), "ae": 0.24,
	},
	{ # ၆.၅ — နေထွက်ချိန် (နေဝေရောင်)
		"t": 6.5, "elev": 3.0, "az": 90.0,
		"lc": Color(1.0, 0.62, 0.35), "le": 0.55,
		"stop": Color(0.30, 0.34, 0.55), "sbot": Color(0.85, 0.55, 0.45),
		"cb": Color(1.0, 0.85, 0.80), "cd": Color(0.80, 0.60, 0.62),
		"ea": Color(0.85, 0.55, 0.40, 0.6), "ha": Color(0.95, 0.55, 0.35, 0.5),
		"ga": 0.35, "sc": Color(1.0, 0.72, 0.45), "ss": 0.004,
		"ac": Color(1.0, 0.72, 0.55), "ae": 0.26,
	},
	{ # ၉ — မနက်ခင်း
		"t": 9.0, "elev": 30.0, "az": 55.0,
		"lc": Color(1.0, 0.90, 0.78), "le": 1.05,
		"stop": Color(0.14, 0.42, 0.70), "sbot": Color(0.38, 0.76, 0.94),
		"cb": Color(1.0, 1.0, 1.0), "cd": Color(0.82, 0.90, 1.0),
		"ea": Color(1.0, 1.0, 1.0, 0.5), "ha": Color(1.0, 0.95, 0.85, 0.35),
		"ga": 0.15, "sc": Color(1.0, 0.98, 0.92), "ss": 0.0015,
		"ac": Color(1.0, 0.9, 0.80), "ae": 0.28,
	},
	{ # ၁၃ — မွန်းတည့် (Phase 1/2 မူလ အလင်းနီးစပ်)
		"t": 13.0, "elev": 66.0, "az": -10.0,
		"lc": Color(1.0, 0.96, 0.90), "le": 1.15,
		"stop": Color(0.12, 0.40, 0.66), "sbot": Color(0.34, 0.75, 0.92),
		"cb": Color(1.0, 1.0, 1.0), "cd": Color(0.80, 0.90, 1.0),
		"ea": Color(1.0, 1.0, 1.0, 0.5), "ha": Color(1.0, 1.0, 1.0, 0.35),
		"ga": 0.15, "sc": Color(1.0, 1.0, 1.0), "ss": 0.001,
		"ac": Color(1.0, 0.9, 0.78), "ae": 0.28,
	},
	{ # ၁၇ — ဆည်းဆာ ရွှေအောင်း
		"t": 17.0, "elev": 16.0, "az": -55.0,
		"lc": Color(1.0, 0.72, 0.45), "le": 0.95,
		"stop": Color(0.22, 0.36, 0.60), "sbot": Color(0.80, 0.55, 0.42),
		"cb": Color(1.0, 0.88, 0.82), "cd": Color(0.82, 0.64, 0.62),
		"ea": Color(0.95, 0.70, 0.50, 0.6), "ha": Color(1.0, 0.60, 0.38, 0.5),
		"ga": 0.30, "sc": Color(1.0, 0.80, 0.55), "ss": 0.0025,
		"ac": Color(1.0, 0.78, 0.62), "ae": 0.26,
	},
	{ # ၁၈.၈ — နေဝင်
		"t": 18.8, "elev": 3.0, "az": -88.0,
		"lc": Color(1.0, 0.52, 0.30), "le": 0.55,
		"stop": Color(0.28, 0.30, 0.52), "sbot": Color(0.88, 0.50, 0.38),
		"cb": Color(1.0, 0.82, 0.78), "cd": Color(0.78, 0.55, 0.58),
		"ea": Color(0.85, 0.50, 0.38, 0.6), "ha": Color(0.95, 0.50, 0.32, 0.5),
		"ga": 0.38, "sc": Color(1.0, 0.66, 0.38), "ss": 0.004,
		"ac": Color(1.0, 0.68, 0.55), "ae": 0.25,
	},
	{ # ၂၁ — ညစ်ပြီ (၀ နာရီ key နဲ့ တူ)
		"t": 21.0, "elev": -15.0, "az": -100.0,
		"lc": Color(0.30, 0.40, 0.62), "le": 0.22,
		"stop": Color(0.045, 0.07, 0.16), "sbot": Color(0.10, 0.15, 0.30),
		"cb": Color(0.55, 0.62, 0.78), "cd": Color(0.34, 0.40, 0.55),
		"ea": Color(0.10, 0.14, 0.26, 0.5), "ha": Color(0.10, 0.14, 0.28, 0.25),
		"ga": 0.0, "sc": Color(0.88, 0.92, 1.0), "ss": 0.0022,
		"ac": Color(0.45, 0.55, 0.80), "ae": 0.22,
	},
]

var _sun: DirectionalLight3D
var _env: Environment
var _mat: ShaderMaterial
var _last_phase := ""
var _dbg: CanvasLayer
var _dbg_time: Label
var _dbg_speed_btn: Button
var _dbg_pause_btn: Button
var _speed_idx := 0

func _ready() -> void:
	var we := get_node_or_null("../WorldEnvironment")
	if we != null and we.environment != null:
		_env = we.environment
		if _env.sky != null and _env.sky.sky_material is ShaderMaterial:
			_mat = _env.sky.sky_material
			# v55 — painted sky — cloud_noise texture bind —
			if _mat.get_shader_parameter("cloud_noise") == null:
				_mat.set_shader_parameter("cloud_noise",
					load("res://assets/textures/sky/cloud_noise.png"))
	_sun = get_node_or_null("../Sun")
	show_debug_ui = show_debug_ui and OS.is_debug_build()
	if show_debug_ui:
		_build_debug()
	_apply(true)

func _process(delta: float) -> void:
	if not paused:
		time_of_day = wrapf(time_of_day + delta * hours_per_sec, 0.0, 24.0)
		_apply()
	# v55 — painted sky cloud drift (GLES3 sky TIME quirk → uniform) —
	if _mat != null:
		_mat.set_shader_parameter("cloud_time",
			float(Time.get_ticks_msec()) * 0.001)
	if _dbg_time != null:
		_update_dbg_label()

func set_time(h: float) -> void:
	time_of_day = wrapf(h, 0.0, 24.0)
	_apply(true)

func phase_name() -> String:
	var t := wrapf(time_of_day, 0.0, 24.0)
	if t >= 5.0 and t < 10.5:
		return PHASE_MORNING
	elif t < 16.5:
		return PHASE_DAY
	elif t < 20.0:
		return PHASE_SUNSET
	return PHASE_NIGHT

func time_text() -> String:
	var h := int(floor(wrapf(time_of_day, 0.0, 24.0)))
	var m := int(floor(fmod(wrapf(time_of_day, 0.0, 24.0), 1.0) * 60.0))
	return "%02d:%02d" % [h, m]

# ================= core — keyframe blend + apply =================
func _apply(force: bool = false) -> void:
	if _sun == null or _mat == null or _env == null:
		return
	var t := wrapf(time_of_day, 0.0, 24.0)
	# segment ရှာ (နောက်ဆုံး key → ပထမ key wrap)
	var i := 0
	for j in range(KF.size()):
		if KF[j].t <= t:
			i = j
	var k0: Dictionary = KF[i]
	var k1: Dictionary = KF[(i + 1) % KF.size()]
	var span: float = k1.t - k0.t
	if span <= 0.0:
		span += 24.0    # 21 → 0 wrap segment
	var f01: float = clampf((t - k0.t) / span, 0.0, 1.0)
	var e: float = f01 * f01 * (3.0 - 2.0 * f01)   # smoothstep ease

	# --- sky uniforms ---
	_mat.set_shader_parameter("back_color_top",
		(k0.stop as Color).lerp(k1.stop, e))
	_mat.set_shader_parameter("back_color_bottom",
		(k0.sbot as Color).lerp(k1.sbot, e))
	_mat.set_shader_parameter("cloud_color_bright",
		(k0.cb as Color).lerp(k1.cb, e))
	_mat.set_shader_parameter("cloud_color_dark",
		(k0.cd as Color).lerp(k1.cd, e))
	_mat.set_shader_parameter("cloud_color_edges_add",
		(k0.ea as Color).lerp(k1.ea, e))
	_mat.set_shader_parameter("hor_color_add",
		(k0.ha as Color).lerp(k1.ha, e))
	_mat.set_shader_parameter("sun_color",
		(k0.sc as Color).lerp(k1.sc, e))
	_mat.set_shader_parameter("sun_size", lerpf(k0.ss, k1.ss, e))
	var gcol_v: Variant = _mat.get_shader_parameter("sun_glow_color")
	var gcol: Color = gcol_v if gcol_v is Color else Color(1.0, 1.0, 1.0, 0.15)
	gcol.a = lerpf(k0.ga, k1.ga, e)
	_mat.set_shader_parameter("sun_glow_color", gcol)

	# --- sun/light — ညဘက် လ (elev 42°, နေဘက် ပြောင်းပြန်) ဖြစ်သည် ---
	var elev: float = lerpf(k0.elev, k1.elev, e)
	var az: float = lerpf(k0.az, k1.az, e)
	var nf: float = 1.0 - smoothstep(-8.0, 4.0, elev)   # 1 = ည
	var light_elev: float = lerpf(maxf(elev, 2.0), 42.0, nf)
	var light_az: float = az + 180.0 * nf
	_sun.rotation = Vector3(deg_to_rad(-light_elev), deg_to_rad(light_az), 0.0)
	_sun.light_energy = lerpf(k0.le, k1.le, e)
	_sun.light_color = (k0.lc as Color).lerp(k1.lc, e)

	# --- ambient (Environment) ---
	_env.ambient_light_color = (k0.ac as Color).lerp(k1.ac, e)
	_env.ambient_light_energy = lerpf(k0.ae, k1.ae, e)

	# --- phase signal ---
	var ph := phase_name()
	if ph != _last_phase or force:
		_last_phase = ph
		phase_changed.emit(ph)

# ================= Android debug strip =================
func _build_debug() -> void:
	_dbg = CanvasLayer.new()
	_dbg.layer = 55
	add_child(_dbg)
	var bar := HBoxContainer.new()
	bar.anchor_left = 0.0
	bar.anchor_top = 1.0
	bar.anchor_right = 1.0
	bar.anchor_bottom = 1.0
	bar.offset_left = 14.0
	bar.offset_top = -80.0
	bar.offset_bottom = -48.0
	bar.offset_right = -14.0
	bar.add_theme_constant_override("separation", 8)
	_dbg.add_child(bar)
	_dbg_time = Label.new()
	_dbg_time.add_theme_font_size_override("font_size", 16)
	_dbg_time.add_theme_color_override("font_color", Color(1, 1, 0.85))
	_dbg_time.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_dbg_time.add_theme_constant_override("outline_size", 6)
	UIFont.apply(_dbg_time)
	_dbg_time.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_child(_dbg_time)
	_dbg_pause_btn = _dbg_btn("⏸ ရပ်")
	_dbg_pause_btn.pressed.connect(_on_pause)
	bar.add_child(_dbg_pause_btn)
	var bm := _dbg_btn("-1h")
	bm.pressed.connect(func(): set_time(time_of_day - 1.0))
	bar.add_child(bm)
	var bp := _dbg_btn("+1h")
	bp.pressed.connect(func(): set_time(time_of_day + 1.0))
	bar.add_child(bp)
	_dbg_speed_btn = _dbg_btn("×1")
	_dbg_speed_btn.pressed.connect(_on_speed)
	bar.add_child(_dbg_speed_btn)
	_update_dbg_label()

func _dbg_btn(txt: String) -> Button:
	var b := Button.new()
	b.text = txt
	b.add_theme_font_size_override("font_size", 14)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.12, 0.16, 0.72)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 4.0
	sb.content_margin_bottom = 4.0
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("pressed", sb)
	b.add_theme_stylebox_override("hover", sb)
	b.add_theme_color_override("font_color", Color(1, 1, 1))
	b.focus_mode = Control.FOCUS_NONE
	return b

func _on_pause() -> void:
	paused = not paused
	_dbg_pause_btn.text = "▶ ဆက်" if paused else "⏸ ရပ်"

func _on_speed() -> void:
	_speed_idx = (_speed_idx + 1) % SPEEDS.size()
	hours_per_sec = SPEEDS[_speed_idx]
	_dbg_speed_btn.text = SPEED_NAMES[_speed_idx]

func _update_dbg_label() -> void:
	var txt := "%s %s" % [time_text(), _last_phase]
	if _dbg_time != null and _dbg_time.text != txt:
		_dbg_time.text = txt
