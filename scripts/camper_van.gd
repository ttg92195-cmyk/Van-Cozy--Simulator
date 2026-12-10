# ==============================================================
# Camper Van — Phase 1 Van Simulator driving controller
# VehicleBody3D (Jolt) + grab3d camper-van.glb — GLB ထဲမှာ ပါလာတဲ့
# ဘီး node ၄ ခု (wheel_fl/fr/rl/rr) ကို VehicleWheel3D အောက် ရွှေ့ချိတ်ပြီး
# ရှေ့ဘီး ၂ ဘီး steering + ဘီး ၄ ဘီးစလုံး spin/suspension အလိုအလျောက် ရသည်
# Keyboard (WASD/Arrow — move_* actions) + Mobile touch (VanUI က var set)
# Parking Spot ၃ နေရာ — အနီးရောက် + အရှိန်ရပ် → PARK နှိပ်နိုင်
# ==============================================================
extends Node3D

signal spot_changed(spot: Node3D)      # null = spot မဟုတ်
signal parked_changed(parked: bool)
signal truck_open_changed(open: bool)  # v50.15 — Food Truck ဖွင့်/ပိတ် hook

const VAN_GLB := "res://assets/models/camper-van.glb"
const MASS := 900.0
const ENGINE := 1150.0          # per-wheel force (traction ၄ ဘီး) — probe မှာ ချိန်
const BRAKE := 160.0
const COAST_BRAKE := 6.0
const TOP_SPEED := 15.0         # m/s (~54 km/h)
const STEER_MAX := 0.55
const STEER_MIN := 0.20
const STEER_SPEED := 7.0        # steering smoothing
# v50.13 — follow camera smooth (physics_interpolation + interpolated target)
const FOLLOW_DIST := 8.8        # camera နောက်ကပ် အကွာ (m)
const FOLLOW_H := 4.4           # camera အမြင့် (m)
const FOLLOW_SPEED := 8.0       # follow smoothing — ကပ်ကပ်လိုက် (rubber-band လျှော့)

var touch_throttle := 0.0       # VanUI touch buttons — -1..1
var touch_steer := 0.0
var parked := false
var occupied := false           # v50.12 — Player ကားထဲမှာရှိမှသာ မောင်းနှင့်
                                # (Walk mode မှာ WASD/ခလုတ် နှိပ်စေကာမူ Van မသွား)

var _van: VehicleBody3D
var _wheels: Array[VehicleWheel3D] = []
var _cam: Camera3D
var _steer := 0.0
var _spot: Node3D = null
var _spawn_xform: Transform3D
var truck_open := false        # v50.15 — Food Truck ဖွင့်ထားစဉ် (hook state)

func _ready() -> void:
	add_to_group("van_rig")
	_spawn_xform = global_transform
	_build_van()
	_build_camera()

# ================= build =================
func _build_van() -> void:
	_van = VehicleBody3D.new()
	_van.name = "Van"
	_van.mass = MASS
	_van.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	_van.center_of_mass = Vector3(0, 0.55, 0)   # အောက်နိမ့် — လှိုင်းမပြောင်းစေ
	_van.linear_damp = 0.3
	_van.angular_damp = 1.5
	add_child(_van)
	# body collider
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.05, 1.9, 4.95)
	cs.shape = box
	cs.position = Vector3(0, 1.25, 0)
	_van.add_child(cs)
	# GLB model (model front = +Z — wheel_fl z +1.588)
	var glb: Node3D = (load(VAN_GLB) as PackedScene).instantiate()
	glb.name = "VanModel"
	_van.add_child(glb)
	# wheels — rest_length 0.12 → wheel node y = 0.34 (center) + 0.12
	var defs := [
		["camper-van_wheel_fl", Vector3(0.81, 0.46, 1.588), true],
		["camper-van_wheel_fr", Vector3(-0.81, 0.46, 1.588), true],
		["camper-van_wheel_rl", Vector3(0.81, 0.46, -1.512), false],
		["camper-van_wheel_rr", Vector3(-0.81, 0.46, -1.512), false],
	]
	for d in defs:
		var w := VehicleWheel3D.new()
		w.name = "VW_" + d[0].substr(d[0].length() - 2)
		w.position = d[1]
		w.wheel_radius = 0.34
		w.wheel_rest_length = 0.12
		w.suspension_travel = 0.18
		w.suspension_stiffness = 42.0
		w.suspension_max_force = 14000.0
		w.damping_compression = 3.5
		w.damping_relaxation = 4.5
		w.wheel_friction_slip = 3.5
		w.wheel_roll_influence = 0.08
		w.use_as_traction = true
		w.use_as_steering = d[2]
		# v50.14 — ဘီး node interpolation ပိတ် (Godot 4.5 ပြဿနာ —
		# physics_interpolation ON + VehicleBody freeze တွဲရင် VehicleWheel3D
		# transform များ ပျက်ပြီး ဘီးများ မြေအောက် (0,0,0) ရောက် ပျောက်သည်
		# — probe_wheel_check နှင့် အတည်ပြု) — ဘီး OFF ထားလျှင် ဘီးများကို
		# body ၏ interpolated နေရာနှင့် ပူးတွဲ ပြသည် (မောင်းချိန် ချောမွေ့)
		w.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		_van.add_child(w)
		_wheels.append(w)
		# GLB ဘီး mesh ကို VehicleWheel3D အောက် ရွှေ့ — steer/spin/suspension auto
		var wn: Node3D = glb.find_child(d[0], true, false)
		if wn != null:
			wn.reparent(w)
			wn.transform = Transform3D.IDENTITY
		else:
			push_warning("[VAN] wheel mesh not found: " + d[0])

func _build_camera() -> void:
	_cam = Camera3D.new()
	_cam.name = "FollowCam"
	_cam.fov = 62.0
	# v50.13 — camera ကို _process (render frame) မှာ ရွှေ့သဖြင့် camera node
	# ကိုယ်ပိုင် physics interpolation ပိတ် (documented pattern — process-time
	# movement node မှာ interpolation OFF မလုပ်ရင် တစ် tick နောက်ကျ ပြသည်)
	_cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_cam)
	# နောက်က (local -Z = van ရှေ့ +Z ပြန်ဘက်) + အထက်
	var vp := global_transform
	_cam.global_transform = vp.translated_local(Vector3(0, 4.6, -9.2))
	_cam.look_at(vp.origin + Vector3(0, 1.6, 0), Vector3.UP)
	_cam.current = true

# ================= drive =================
func _physics_process(delta: float) -> void:
	if parked or not occupied or _van == null:
		return
	var fwd := _van.global_transform.basis.z          # van ရှေ့ = local +Z
	var v_fwd := _van.linear_velocity.dot(fwd)
	var th := clampf(Input.get_axis("move_back", "move_forward") + touch_throttle, -1.0, 1.0)
	var st := clampf(Input.get_axis("move_right", "move_left") + touch_steer, -1.0, 1.0)
	# steering — အရှိန်မြင့်လျှင် ကွေ့စရန် ထောင့် လျှော့
	var max_st := lerpf(STEER_MAX, STEER_MIN, clampf(absf(v_fwd) / TOP_SPEED, 0.0, 1.0))
	_steer = lerpf(_steer, st * max_st, 1.0 - exp(-STEER_SPEED * delta))
	_wheels[0].steering = _steer
	_wheels[1].steering = _steer
	# throttle / brake — ရှေ့သွားနေစဉ် နောက်ပြန် input = brake
	var speed := _van.linear_velocity.length()
	var engine := 0.0
	var brake := 0.0
	if th > 0.05:
		if v_fwd < -0.5:
			brake = BRAKE * th
		else:
			engine = ENGINE * th
	elif th < -0.05:
		if v_fwd > 0.5:
			brake = BRAKE * (-th)
		else:
			engine = ENGINE * th
	else:
		brake = COAST_BRAKE
	if speed > TOP_SPEED and engine > 0.0:
		# v50.13 — top speed အနီး engine force တဖြည်း လျှော့ (အရင်က ခုတ်/ဖွင့်
		# ခုတ်/ဖွင့် လုပ်သဖြင့် top speed ရောက်လျှင် ထစ်တာ/တွန်းတာ ဖြစ်သည်)
		engine *= clampf(1.0 - (speed - TOP_SPEED) / 2.5, 0.0, 1.0)
	for w in _wheels:
		w.engine_force = engine
		w.brake = brake
	_check_spot()

func _process(delta: float) -> void:
	if _van == null or not occupied:
		return
	# third-person follow — v50.13 smooth fix
	# interpolation ဖြင့် ပြသော transform (global_transform_interpolated) ကိုသာ
	# လိုက်ရမည် — raw physics position နောက် လိုက်ပြောင်းရင် camera ↔ ကား
	# update အနှုန်း မတူသဖြင့် ကားက ထစ်နေသလို/အနောက် ကျန်နေသလို မြင်ရသည်
	# (project setting — physics/common/physics_interpolation = true)
	var van_xf: Transform3D = _van.get_global_transform_interpolated()
	var van_pos := van_xf.origin
	var basis_z := van_xf.basis.z
	var desired := van_pos - basis_z * FOLLOW_DIST + Vector3(0, FOLLOW_H, 0)
	var k := 1.0 - exp(-FOLLOW_SPEED * delta)
	_cam.global_position = _cam.global_position.lerp(desired, k)
	var look := van_pos + Vector3(0, 1.6, 0) + basis_z * 2.2
	if _cam.global_position.distance_to(look) > 0.5:
		_cam.look_at(look, Vector3.UP)

# ================= parking =================
func _check_spot() -> void:
	var best: Node3D = null
	var bd := 4.5
	for s in get_tree().get_nodes_in_group("van_parking_spot"):
		var d := _van.global_position.distance_to(s.global_position)
		if d < bd:
			bd = d
			best = s
	if best != _spot:
		_spot = best
		spot_changed.emit(_spot)

func near_spot() -> Node3D:
	return _spot

func can_park() -> bool:
	return _spot != null and not parked and _van.linear_velocity.length() < 1.2

# v50.14 — frozen (Walk mode / PARK) အချိန် body interpolation ပိတ် —
# Godot 4.5 မှာ physics_interpolation ON + VehicleBody freeze တွဲရင်
# VehicleWheel3D transform များ ပျက်ပြီး ဘီးများ မြေအောက် (0,0,0) ရောက်
# ပျောက်သည် (probe_wheel_check ဖြင့် အတည်ပြု — ဘီး node OFF ရုံနဲ့ မရ)
# — မောင်းချိန် (unfrozen) မှာသာ INHERITED ပြန်ဖွင့် (v50.13 ချောမွေ့မှု ပြန်ရ)
func set_interp_enabled(on: bool) -> void:
	if _van == null:
		return
	_van.physics_interpolation_mode = (
		Node.PHYSICS_INTERPOLATION_MODE_INHERIT if on
		else Node.PHYSICS_INTERPOLATION_MODE_OFF)
	reset_interp()

func set_parked(p: bool) -> void:
	if p == parked or _van == null:
		return
	if p and not can_park():
		return
	parked = p
	_van.freeze = p
	if p:
		_van.linear_velocity = Vector3.ZERO
		_van.angular_velocity = Vector3.ZERO
	set_interp_enabled(not p)   # v50.14 — frozen=interp OFF / unfrozen=ON
	parked_changed.emit(parked)

func get_speed_kmh() -> float:
	if _van == null:
		return 0.0
	return _van.linear_velocity.length() * 3.6

# v50.12 — ကားတက်သည့်အချိန် camera ကို Van နောက် ချက်ချင်း ခေါက်ဆွဲ
# (exit ပြီး အဝေးမှာ ရပ်ထားလျှင် လိုက်ဆွဲပြောင်းချုပ် မဖြစ်ရန်)
func snap_cam() -> void:
	if _van == null or _cam == null:
		return
	_cam.global_position = _van.global_position \
		- _van.global_transform.basis.z * 8.8 + Vector3(0, 4.4, 0)
	_cam.look_at(_van.global_position + Vector3(0, 1.6, 0), Vector3.UP)

# v50.13 — teleport ပြီးရင် interpolation history ရှင်း (R reset စသည်တို့မှာ
# ရှေ့ဟောင်းနေရာကနေ ဆွဲရောက်လာသလို smear မဖြစ်ရန် — project setting
# Auto-on-teleport နဲ့ နှစ်ခုလုံး ကာကွယ်)
func reset_interp() -> void:
	if _van == null:
		return
	_van.reset_physics_interpolation()
	for w in _wheels:
		w.reset_physics_interpolation()
	if _cam != null:
		_cam.reset_physics_interpolation()

func reset_van() -> void:
	if _van == null:
		return
	parked = false
	_van.freeze = false
	_van.global_transform = _spawn_xform
	_van.linear_velocity = Vector3.ZERO
	_van.angular_velocity = Vector3.ZERO
	_steer = 0.0
	set_interp_enabled(true)   # v50.14 — unfrozen ပြန်ဖွင့် (R reset နောက် မောင်းရန်)
	parked_changed.emit(false)

# v51.0 — Phase 5.0 Water Reset — van_world.gd ရေပြင် Area မှ ခေါ်သည် —
# ရေထဲ ကျသွားသော van ကို အနီးဆုံး လမ်း anchor ပေါ် ပြန်တင်သည်
# (keep_frozen — walk mode မှာ freeze ပြန်ထား — van အလိုအလျောက် မလိုက်ရ)
func respawn_at(pos: Vector3, yaw: float = 0.0, keep_frozen: bool = false) -> void:
	if _van == null:
		return
	parked = false
	_van.freeze = false
	_van.global_transform = Transform3D(Basis(Vector3.UP, yaw),
		pos + Vector3(0, 0.5, 0))
	_van.linear_velocity = Vector3.ZERO
	_van.angular_velocity = Vector3.ZERO
	_steer = 0.0
	set_interp_enabled(true)
	parked_changed.emit(false)
	reset_interp()
	if keep_frozen:
		_van.freeze = true

# v50.15 — Food Truck ဖွင့်/ပိတ် hook — van_mode.open_truck/close_truck မှ ခေါ်သည်
# (Van model ၏ အမိုး/ပြတင်းပေါက် ဖွင့်/ပိတ် animation မရှိသေး — GLB animation
#  ထည့်လိုလျှင် ဤ function ထဲမှာ တွဲခေါ်ရန် အသင့် — awning က truck_service မှာ)
func set_truck_open(open: bool) -> void:
	truck_open = open
	truck_open_changed.emit(open)
