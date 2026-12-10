# ==============================================================
# Restaurant Simulator 3D — Phase 2 (Pick & Drop + Mobile Controls)
# FPS ကစားသူ ထိန်းချုပ်မှု Script (CharacterBody3D)
#
# PC ခလုတ်များ:
#   WASD / မြှားတံ  = လမ်းလှည့်ခြင်း (move_forward/back/left/right)
#   Mouse           = မြင်ကွင်းလှည့်ခြင်း
#   Shift           = ပြေးခြင်း (Sprint)
#   Space           = ခုန်ခြင်း (jump)
#   E               = ပစ္စည်း ကောက်ယူခြင်း / ချခြင်း (interact)
#   Esc             = Mouse ကို လွတ်လပ်စေခြင်း
#
# Mobile ထိန်းချုပ်မှုများ (touchscreen ပါသော စက်မှာ အလိုအလျောက် ပေါ်လာမည်):
#   ဘယ်ဘက် Joystick  = လမ်းလှည့်ခြင်း (virtual_joystick.gd → output vector)
#   ညာဘက် Swipe/Drag = မြင်ကွင်းလှည့်ခြင်း (ScreenTouch/ScreenDrag)
#   Grab ခလုတ်       = ကောက်ယူ/ချ (TouchScreenButton action = "interact")
#   Jump ခလုတ်       = ခုန် (TouchScreenButton action = "jump")
#   Crosshair က ပစ္စည်းကို ချိန်လျှင် Grab ခလုတ် အရောင်တောက်လာမည်
#   Phase 6 Part 2 — PC hint (WASD...) ကို ဖျောက် + hint စာသားများ
#   "Tap GRAB ..." ပုံစံ (ပစ္စည်းချိန်လျှင် "Tap GRAB" ဟုသာ ပြမည်)
#
# Pick & Drop အလုပ်လုပ်ပုံ:
#   Camera3D ၏ RayCast3D က Crosshair အလယ်မှ ရှေ့သို့ (2.6m) တန်းထိုးသည်
#   → Pickable ပစ္စည်းထိလျှင် highlight + hint + Grab တောက်သည်
#   → E (သို့) Grab နှိပ်လျှင် HoldPoint အောက်သို့ reparent
#   → ထပ်နှိပ်လျှင် Scene ထဲ ပြန်ထည့်ပြီး ရှေ့သို့ အနည်းငယ် ပစ်ချသည်
#
# Phase 3 (Cooking) — ချက်ပြုတ်:
#   E ကို ဒယ်အိုး (StoveStation/PotBody) ကို ချိန်ထားစဉ် နှိပ်လျှင် လက်ထဲပစ္စည်း ဒယ်အိုးထဲ ထည့်သည်
#   → အသားစိမ်း (Raw Meat) က cook_time ကြာလျှင် အသားကျက် (Cooked Meat) မော်ဒယ်လ် ပြောင်းသည်
#   → ဒယ်အိုးပေါ် ဆက်ထားလျှင် burn_time ကြာမှ မီးပွား (Burnt Meat) ဖြစ်သည်
#   → ဒယ်အိုးထဲရှိ ပစ္စည်းကို ချိန်ပြီး E နှိပ်လျှင် ပြန်ကောက်နိုင်သည် (ချက်နေစဉ် ကောက်လျှင် ရပ်သည်)
# ==============================================================
extends CharacterBody3D

# ---- ချိန်ညှိနိုင်သော တန်ဖိုးများ (ဒီတန်ဖိုးတွေကို ပြောင်းကြည့်ပါ) ----
const WALK_SPEED := 4.0          # ပုံမှန် လမ်းလှမ်းမြန်နှုန်း (m/s)
const SPRINT_MULT := 1.6         # Shift နှိပ်ထားစဉ် အမြန်နှုန်း မြှင့်ကိန်း
const JUMP_VELOCITY := 4.5       # ခုန်အား (m/s)
const MOUSE_SENSITIVITY := 0.0025 # Mouse လှည့်အား (ငယ်လေ ဖြည်းလေ)
const TOUCH_LOOK_SENSITIVITY := 0.004 # Touch swipe လှည့်အား (ညာဘက် drag)
const GRAVITY := 9.8             # ဆွဲငင်အား (Godot default = 9.8)
const TOSS_VELOCITY := Vector3(0, 1.2, -2.2) # ချလိုက်စဉ် ရှေ့သို့ ပစ်အား (local: အပေါ်+ရှေ့)
const CROSS_IDLE := Color(1, 1, 1, 0.8)      # Crosshair ပုံမှန်အရောင်
const CROSS_HOVER := Color(0.4, 0.85, 1.0, 0.95) # Pickable ချိန်ထားစဉ် အရောင်

const TEX_GRAB := preload("res://assets/ui/btn_grab.png")
const TEX_GRAB_ON := preload("res://assets/ui/btn_grab_active.png")
# Story — မြန်မာ hint font + StoryManager (FOR SALE / CLOSED-OPEN ဆိုင်းဘုတ်)
const UIFont = preload("res://scripts/ui_font.gd")

# Touch UI ကို PC မှာ စမ်းကြည့်ချင်လျှင် Inspector မှာ true လုပ်ပါ
@export var force_touch_ui := false

@onready var camera: Camera3D = $Camera3D
@onready var ray: RayCast3D = $Camera3D/RayCast3D
@onready var hold_point: Marker3D = $Camera3D/HoldPoint
@onready var cross_v: ColorRect = $Crosshair/CrossV
@onready var cross_h: ColorRect = $Crosshair/CrossH
@onready var hint_label: Label = $Crosshair/InteractHint
@onready var touch_ui: CanvasLayer = $TouchUI
# မှတ်ချက် — joystick ကို type မထည့်ဘဲ ချန်ထားခြင်းမှာ editor ရဲ့ global class cache ထဲမှာ
# class_name မှတ်တမ်း နောက်ကျလျှင် (ဥပမာ — project folder အဟောင်းပေါ် ပြန် unzip လုပ်ခြင်း) player.gd
# တစ်ခုလုံး parse မရဖြစ်သွားတာ (frozen player) ကို ကာကွယ်ရန်။ Node ပေါ်က script က output ထုတ်ပေးသည်။
@onready var joystick = $TouchUI/Joystick
@onready var grab_btn: TouchScreenButton = $TouchUI/GrabSlot/GrabButton
@onready var jump_btn: TouchScreenButton = $TouchUI/JumpSlot/JumpButton

var held_item: Pickable = null    # လက်ထဲ ကိုင်ထားသော ပစ္စည်း
var _last_target: Pickable = null # Highlight လုပ်ထားသော ပစ္စည်း (ပြန်ဖျက်ရန် မှတ်ထား)
var _grab_glow := false           # Grab ခလုတ် တောက်နေသလား (texture မပြောင်းရန် မှတ်ထား)
var _look_touch_index := -1       # မြင်ကွင်းလှည့်နေသော touch ရဲ့ finger index
var _look_yaw := 0.0              # Phase 6 Part 3 — စုံစွဲထားသော yaw delta
# (input event တွေမှာ rotate_y တိုက်ရိုက်မလုပ်တာ — physics interpolation
#  နှင့် ပဋိပက္ခ ဖြစ်လို့ _physics_process မှာ တစ်ခါတည်း apply လုပ်သည်)
var _story = null                 # story.gd (group "story") — ဆိုင်းဘုတ် interact


func _ready() -> void:
	# Game စတင်သည်နှင့် Mouse ကို မြင်ကွင်းထဲ သော့ခတ် (FPS ပုံစံ — PC)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# v50.7 — ထစ်တာ လျှော့ချ — CharacterBody slide tuning (Godot အဆင့်မြင့် settings)
	# စိုက်ထိုး/စောင်းငယ်များ ပေါ်ခပ်ကပ်ကပ် လမ်းလှမ်းလျှင် ကပ်ဆွဲချ — default 0.1 → 0.4
	floor_snap_length = 0.4
	# နံရာ/စောင်း နားရင်း ဖြတ်လျှင် လျှောချောအောင် — default 0.262 → 0.02
	wall_min_slide_angle = 0.02
	# v50.13 — camera local rotation ကို process-time (mouse/touch look) မှာ
	# လှည့်သဖြင့် camera node ကိုယ်ပိုင် physics interpolation ပိတ် — parent
	# Player body ကတော့ interpolation နဲ့ ချောဆော် (documented pattern)
	$Camera3D.physics_interpolation_mode = Node3D.PHYSICS_INTERPOLATION_MODE_OFF
	_apply_touch_ui_visibility()
	# Story — hint စာသား မြန်မာ font (load မရလျှင် default font အတိုင်း)
	UIFont.apply(hint_label)
	_story = get_tree().get_first_node_in_group("story")
	_override_kit_metal()


# White-sheet fix — wallWindow/wallDoorway kit model ၏ "metalDark" (grey-green 0.59,0.66,0.66)
# surface များကို နံရံ tan material နဲ့ အစားထိုး — flat panels (tan) နဲ့ တစ်ရောင်တည်းဖြစ်အောင်
# ("အဖြူ/မီးခိုး စာရွက်ပုံစံ အစိတ်အပိုင်း" အမြင် ပျောက်စေရန်)
func _override_kit_metal() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var src: Node = scene.get_node_or_null("Shop/InnerSkinBack")
	if src == null or not ("material" in src) or src.material == null:
		return
	var wall_mat: Material = src.material
	for path in ["Shop/WP_FrontWin1", "Shop/WP_FrontWin2", "Shop/WP_FrontDoor"]:
		var inst: Node = scene.get_node_or_null(path)
		if inst != null:
			_override_metal(inst, wall_mat)


func _override_metal(n: Node, wall_mat: Material) -> void:
	if n is MeshInstance3D and n.mesh != null:
		var mi := n as MeshInstance3D
		for si in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(si)
			if m != null and m.resource_name in ["metalDark", "_defaultMat"]:
				mi.set_surface_override_material(si, wall_mat)
	for c in n.get_children():
		_override_metal(c, wall_mat)


func _apply_touch_ui_visibility() -> void:
	# Touchscreen ပါသော စက် (ဖုန်း/တက်ဘလက်) မှာသာ Touch UI ပြခြင်း
	touch_ui.visible = force_touch_ui or DisplayServer.is_touchscreen_available()
	# Phase 6 Part 2 — ဖုန်းမှာ PC hint (WASD / Mouse / Shift...) မလို — ဖျောက်ထားသည်
	# (Joystick + Grab/Jump ခလုတ်တွေ ရှိပြီးသားဖြစ်လို့ screen အပေါ်ပိုင်း သန့်ရှင်းစေရန်)
	var pc_hint: Label = get_parent().get_node_or_null("UI/Hint") as Label
	if pc_hint != null:
		pc_hint.visible = not touch_ui.visible


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# အလျားလိုက် ရွေ့လှုပ်မှု → ခန္ဓာကိုယ် yaw — accumulator ထဲ စုံစွဲသည်
		# (Phase 6 Part 3 — _physics_process မှာ apply — interpolation နှင့် လိုက်ဖက်)
		_look_yaw += -event.relative.x * MOUSE_SENSITIVITY
		# ဒေါင်လိုက် ရွေ့လှုပ်မှု → Camera ကို X ဝင်ရိုးတလျောက် လှည့်ပေးခြင်း
		# (Camera က physics body မဟုတ် — process-time မှာ တိုက်ရိုက်လှည့်က smooth)
		camera.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)
		# ကြားအလွန်အကျွံ မလှည့်နိုင်ရန် (-89° .. +89°) ကန့်သတ်ခြင်း
		camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-89.0), deg_to_rad(89.0))
	elif event is InputEventScreenTouch:
		# ညာဘက် အလွတ်နေရာ touch → မြင်ကွင်းလှည့်ရန် စတင် (ခလုတ်ပေါ်မှ မဟုတ်လျှင်)
		if event.pressed:
			if _look_touch_index == -1 and not _pos_over_button(event.position):
				_look_touch_index = event.index
		elif event.index == _look_touch_index:
			_look_touch_index = -1
	elif event is InputEventScreenDrag and event.index == _look_touch_index:
		# ညာဘက် Swipe/Drag → camera ဘေးဘီဝဲယာ + အပေါ်အောက် လှည့်ခြင်း
		# (yaw ကို accumulator ထဲ — _physics_process မှာ apply)
		_look_yaw += -event.relative.x * TOUCH_LOOK_SENSITIVITY
		camera.rotate_x(-event.relative.y * TOUCH_LOOK_SENSITIVITY)
		camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-89.0), deg_to_rad(89.0))
	elif event.is_action_pressed("ui_cancel"):
		# Esc → Mouse လွတ်လပ် (နောက် Phase များရဲ့ Menu/Pause အတွက် နေရာချထားခြင်း)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		# Screen ပေါ် ပြန် click လျှင် Mouse ကို ပြန်သော့ခတ်
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _pos_over_button(pos: Vector2) -> bool:
	# Grab/Jump ခလုတ်များပေါ်မှ စတင်သော touch ကို စစ်ခြင်း
	# (ခလုတ်နှိပ်စဉ် လက်မ သေးသေးရွေ့ရင် မြင်ကွင်း မလှည့်စေရန်)
	for btn in [grab_btn, jump_btn]:
		if btn.texture_normal != null:
			var r := Rect2(btn.global_position, btn.texture_normal.get_size() * btn.scale)
			if r.has_point(pos):
				return true
	return false


func _physics_process(delta: float) -> void:
	# Phase 6 Part 3 — စုံစွဲထားသော look yaw ကို physics tick မှာ apply
	# (interpolation က physics-time transform ကို frame တိုင်း ချောအောင် ဖြန့်ပြသည်)
	if _look_yaw != 0.0:
		rotate_y(_look_yaw)
		_look_yaw = 0.0

	# ကြမ်းပြင်ပေါ် မတည်ရှိလျှင် ဆွဲငင်အား သက်ရောက်စေခြင်း
	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	# Space (PC) / Jump ခလုတ် (Mobile) → ခုန်ခြင်း (ကြမ်းပြင်ပေါ်ရှိမှသာ)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Input direction ယူခြင်း (WASD / မြှားတံ — project.godot ရဲ့ input map အတိုင်း)
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	# Virtual Joystick output ပေါင်းခြင်း (Mobile — လက်မဆွဲထားသလောက် analog)
	# (type ကို Vector2 လို့ တိုက်ရိုက်သတ်မှတ်ခြင်း — joystick Variant ဖြစ်လျှင်တောင် parse အဆင်ပြေရန်)
	var joy: Vector2 = joystick.output
	if joy.length() > 0.01:
		input_dir += joy
		if input_dir.length() > 1.0:
			input_dir = input_dir.normalized()
	var strength := clampf(input_dir.length(), 0.0, 1.0)
	# Player ရဲ့ လှည့်ထားသော အရပ်ဘက်အတိုင်း direction ပြောင်းလဲခြင်း
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	# Shift နှိပ်ထားလျှင် ပြေးခြင်း
	var sprint := SPRINT_MULT if Input.is_action_pressed("sprint") else 1.0
	var speed := WALK_SPEED * sprint

	if strength > 0.01:
		# Joystick ဖြင့် အနည်းဆွဲရင် ဖြည်းဖြည်းလမ်းလှည့် (analog speed)
		velocity.x = direction.x * speed * strength
		velocity.z = direction.z * speed * strength
	else:
		# ခလုတ်လွှတ်လျှင် ချောချောရပ် (accelerate/decelerate ပုံစံ)
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)

	move_and_slide()

	# E ခလုတ် (PC) / Grab ခလုတ် (Mobile) → Story interact / Pick / Drop
	# (TouchScreenButton က action ကို ဖြစ်စေလို့ polling နဲ့ စစ်ခြင်းက နှစ်မျိုးလုံး အလုပ်လုပ်သည်)
	if Input.is_action_just_pressed("interact"):
		# Story ဆိုင်းဘုတ် (FOR SALE / CLOSED-OPEN) — လက်ဗလာမှသာ နှိပ်သည်
		var story_target := _story_target()
		if story_target != null and held_item == null:
			_story.interact(story_target)
		elif held_item != null:
			_drop_item()
		elif ray.get_collider() is Pickable:
			_pick_item(ray.get_collider())
		else:
			# Core Loop — လက်ဗလာ + station (ဒယ်အိုး) — menu order ချက်စတင်
			# (duck-typing — interact_empty() ပါသော station သာ တုံ့ပြန်သည်)
			var hit = ray.get_collider()
			if hit != null:
				var station = _find_station(hit)
				if station != null and station.has_method("interact_empty"):
					station.interact_empty()

	# RayCast3D ဖြင့် Crosshair ချိန်ခြင်း အခြေအနေ မွမ်းမံခြင်း
	_update_interaction()


# ---- Story interact (အဆင့် ၁-၃) ----

func _story_target() -> Node:
	# Crosshair ချိန်ထားသော node က story ဆိုင်းဘုတ်လား — story.gd မှ စစ်သည်
	if _story == null:
		return null
	return _story.story_target(ray.get_collider())


# ---- Pick & Drop အပိုင်း (Phase 2) ----

func _update_interaction() -> void:
	# RayCast3D ရဲ့ ထိထားသော object ကို စစ်ခြင်း
	var target = ray.get_collider()
	var hovering := target is Pickable
	# Core Loop — လက်ဗလာ + station menu hint ("Cook Order") — if/else chain ရဲ့ scope
	# အပြင်မှာ grab glow အတွက် သုံးရလို့ အရင် ကြေညာထားသည်
	var menu_verb := ""

	# Story ဆိုင်းဘုတ် ချိန်ထားလျှင် (လက်ဗလာ) — hint ပြ + Grab တောက်
	var story_target := _story_target()
	if story_target != null and held_item == null:
		_clear_highlight()
		_set_crosshair(CROSS_HOVER)
		var verb := "Buy" if story_target == _story.sign_board else "Use"
		_set_hint(_story.story_hint_text(story_target) + "  -  " + _hint_verb(verb))
		_set_grab_glow(true)
		return

	if held_item != null:
		# လက်ထဲ ပစ္စည်းကိုင်ထားလျှင် — station (ဒယ်အိုး/ဖောက်သည်) ကို ချိန်ထားလျှင်
		# station ရဲ့ station_hint() (duck-typing) ဖြင့် hint ပြခြင်း / မဟုတ်ရင် Drop
		_clear_highlight()
		_set_crosshair(CROSS_HOVER)
		var hit = ray.get_collider()
		var verb := ""
		if hit != null:
			var station = _find_station(hit)
			if station != null and station.has_method("station_hint"):
				verb = station.station_hint()
		if verb != "":
			_set_hint(held_item.item_name + "  -  " + _hint_verb(verb))
		else:
			_set_hint(held_item.item_name + "  -  " + _hint_verb("Drop"))
	elif hovering:
		# ပစ္စည်းအသစ်ကို ချိန်မှသာ (ပြောင်းလဲမှုရှိမှသာ) highlight + hint လုပ်ခြင်း —
		# တစ် frame တိုင်း ထပ်လုပ်ခြင်းက phone များတွင် ထစ်စေသည်
		if _last_target != target:
			if _last_target != null:
				_last_target.set_highlight(false)
			_last_target = target
			target.set_highlight(true)
			_set_crosshair(CROSS_HOVER)
			# ဖုန်းမှာ — "Tap GRAB" (ခလုတ်နာမည် တိုက်ရိုက်ပြ) / PC မှာ — "[E] Pick Up"
			if touch_ui.visible:
				_set_hint(target.item_name + "  -  Tap GRAB")
			else:
				_set_hint(target.item_name + "  -  [E] Pick Up")
	else:
		# Core Loop — လက်ဗလာ + station (ဒယ်အိုး) ချိန်ထားလျှင် — menu_hint ပြ
		# ("Cook Order" — စောင့်နေသော order ရှိမှသာ; duck-typing ဖြင့် စစ်သည်)
		var hit = ray.get_collider()
		if hit != null:
			var station = _find_station(hit)
			if station != null and station.has_method("menu_hint"):
				menu_verb = station.menu_hint()
		if menu_verb != "":
			_clear_highlight()
			_set_crosshair(CROSS_HOVER)
			_set_hint(_hint_verb(menu_verb))
		else:
			_clear_highlight()
			_set_crosshair(CROSS_IDLE)
			hint_label.visible = false

	# Mobile Grab ခလုတ် — ပစ္စည်းချိန်ထားလျှင် (သို့) ကိုင်ထားလျှင် အရောင်တောက်ခြင်း
	# (Core Loop — menu_hint ပြနေစဉ်လည်း တောက်စေရန်)
	_set_grab_glow(held_item != null or hovering or menu_verb != "")


func _clear_highlight() -> void:
	if _last_target != null:
		_last_target.set_highlight(false)
		_last_target = null


func _set_crosshair(c: Color) -> void:
	cross_v.color = c
	cross_h.color = c


func _set_hint(msg: String) -> void:
	# Hint စာသား ပြောင်းလဲမှုရှိမှသာ ရေးခြင်း (တစ် frame တိုင်း ရေးခြင်းကို ရှောင်ရန်)
	if hint_label.text != msg:
		hint_label.text = msg
	hint_label.visible = true


func _hint_verb(verb: String) -> String:
	# Phase 6 Part 2 — လုပ်ဆောင်ချက် hint — PC မှာ [E] key / ဖုန်းမှာ Grab ခလုတ်
	# (ဥပမာ — PC "Plate  -  [E] Drop" → ဖုန်း "Plate  -  Tap GRAB to Drop")
	if touch_ui.visible:
		return "Tap GRAB to " + verb
	return "[E] " + verb


func _set_grab_glow(on: bool) -> void:
	# တောက်မှု ပြောင်းလဲမှုရှိမှ texture ပြောင်းခြင်း (မလိုအပ်ရာ frame work လျှော့ရန်)
	if _grab_glow == on:
		return
	_grab_glow = on
	grab_btn.texture_normal = TEX_GRAB_ON if on else TEX_GRAB


func _find_station(n) -> Node:
	# Collider ရဲ့ မိဘဆက်ထဲမှ receive_item() ပါသော ချက်ပြုတ် station ရှာခြင်း
	# (duck-typing — class type မထည့်ဘဲ has_method ဖြင့် စစ်ခြင်းမှာ script ချိတ်ဆက်မှု ခံနိုင်ရန်)
	while n != null:
		if n.has_method("receive_item"):
			return n
		n = n.get_parent()
	return null


func _pick_item(item: Pickable) -> void:
	# Pickable.pick_up() က reparent + freeze + collision ပိတ်ခြင်း အားလုံး လုပ်ပေးသည်
	# (Cookable ဖြစ်လျှင် pick_up override မှ ချက်နေခြင်း ရပ်တန့်သည်)
	held_item = item
	item.pick_up(hold_point)


func _drop_item() -> void:
	# ဒယ်အိုး (station) ကို ချိန်ထားလျှင် — လက်ထဲပစ္စည်းကို ဒယ်အိုးထဲ ထည့်ခြင်း (Phase 3)
	# (station နေရာပြည့်နေလျှင် receive_item က false ပြန်လို့ ပုံမှန် ပစ်ခြင်း ဆက်သည်)
	var hit = ray.get_collider()
	if hit != null:
		var station = _find_station(hit)
		if station != null and station.receive_item(held_item):
			held_item = null
			return
	# Camera ရဲ့ အရပ်ဘက်အတိုင်း ရှေ့သို့ အနည်းငယ် အပေါ် ပစ်ခြင်း (toss)
	var item := held_item
	held_item = null
	var toss := camera.global_transform.basis * TOSS_VELOCITY
	item.drop(toss)
