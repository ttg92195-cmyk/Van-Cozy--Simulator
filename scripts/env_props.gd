# ==============================================================
# Restaurant Sim — Phase 3 တတိယအပိုင်း (v50.18) — Grab3D CC0 Nature
# (grab3d.com — CC0 1.0 Public Domain · no attribution)
#
# ၁ — တောင်တန်းဝန်းရံ — Mountain Range ×10 + Snowy Mountain Peak ×8 —
#     မြို့ (460×460, ±230) အပြင် horizon ring (radius ~300±22) —
#     scale/height/yaw အမျိုးမျိုး (တစ်ပုံစံတည်း မဟုတ်ရန်) — base ကို
#     y −5..−14 မြှုပ် (haze ထဲ သဘာဝကျရန်)
# ၂ — သစ်ပင်/ချုံ/ကျောက်/ပန်း — MultiMeshInstance3D (draw calls လျှော့) —
#     • street trees — GRID လမ်းများ sidewalk (±10.0) တစ်လျှောက် Oak/Pine
#     • green belt — အပြင် လမ်းနောက်ကြော (r 172..224) Pine/Bush/Boulder/
#       Daisy (တောင်ခြေ သဘာဝ)
#     • Park (−40,−40) + Plaza (120,−40) အနား — Bush/Daisy (ပန်းပွင့်)
# ၃ — Mobile — cast_shadow OFF အားလုံး + collision မထည့် (no StaticBody) +
#     mesh sharing (MultiMesh) — instance ~150, draw calls ~7
#
# လမ်းကြောင်းမပိတ်ရန် — van_city.gd GRID (±160/±80/0 · ROAD_W 14) + Parking
# Spots (−76.5,−40)/(76.5,8)/(140,−40) r15 + park/plaza paths — margin စစ်
# (placement_clearance_ok — runner က ဖတ်သည်)
# ==============================================================
extends Node3D

const MOUNTAIN_PATH := "res://assets/models/mountain_range.glb"
const PEAK_PATH := "res://assets/models/snowy_peak.glb"
const OAK_PATH := "res://assets/models/oak_tree.glb"
const PINE_PATH := "res://assets/models/pine_tree.glb"
const BUSH_PATH := "res://assets/models/bush.glb"
const BOULDER_PATH := "res://assets/models/boulder_set.glb"
const DAISY_PATH := "res://assets/models/daisy_patch.glb"

# van_city.gd layout နဲ့ တူညီရမည်
const GRID: Array[float] = [-160.0, -80.0, 0.0, 80.0, 160.0]
const SPOTS: Array[Vector2] = [Vector2(-76.5, -40.0), Vector2(76.5, 8.0),
	Vector2(140.0, -40.0)]
const PARK_C := Vector2(-40.0, -40.0)
const PLAZA_C := Vector2(120.0, -40.0)
const CITY_EDGE := 230.0

# v51.4 — Town 1 boundary အတွင်း vegetation ရှင်းလင်း (clean slate)
const TOWN_CLEAN := true

# v52 — white rock mountains ဖျောက် (user Step 5 checklist ①)
const MOUNTAINS_OFF := true
# v51.0 — Phase 5.0 မြို့သုံးမြို့ corridors (van_world.gd layout နဲ့ ကိုက်ရ) —
# တောင် ring က လမ်းကြောင်း/တံတား/ဇုန်အသစ်ပေါ် မရှိစေရ (mountain road / east
# road + river bridge / Town 3 + harbor)
const MTN_EXCLUDE: Array[Rect2] = [
	Rect2(-120, -430, 240, 190),   # Mountain Road corridor (north)
	Rect2(180, -120, 260, 240),    # East road + river bridge approach (z=0)
	Rect2(340, -780, 700, 1120),   # River + Town 3 + harbor/sea
]
# park ရှိပြီးသား placeholder သစ်ပင်/ခုံ (local offsets) — မထိစေရန်
const PARK_KEEP: Array[Vector2] = [
	Vector2(-22, -22), Vector2(22, -22), Vector2(-22, 22), Vector2(22, 22),
	Vector2(-10, -12), Vector2(12, -8), Vector2(-14, 14), Vector2(10, 18),
	Vector2(0, -26), Vector2(-4, 8), Vector2(4, -8), Vector2(8, 4)]

var prop_positions: PackedVector3Array = []
var placement_clearance_ok := true
var mountain_count := 0
var mountain_skipped := 0
var mountain_positions: PackedVector3Array = []
var mountain_corridors_ok := true
var multimesh_total := 0

var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.seed = 20261208
	if not MOUNTAINS_OFF:
		_place_mountains()   # v52 — OFF
	_place_vegetation()

# ================= GLB → mesh (single-mesh models) =================
func _mesh_of(path: String) -> Mesh:
	if not ResourceLoader.exists(path):
		return null
	var ps := load(path) as PackedScene
	if ps == null:
		return null
	var inst: Node = ps.instantiate()
	var found: Mesh = null
	var stack: Array[Node] = [inst]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			found = (n as MeshInstance3D).mesh
			break
		for c in n.get_children():
			stack.append(c)
	inst.free()
	return found

# ================= ၁ — တောင်တန်းဝန်းရံ =================
func _place_mountains() -> void:
	var range_mesh := _mesh_of(MOUNTAIN_PATH)
	var peak_mesh := _mesh_of(PEAK_PATH)
	var ring := 18
	for i in ring:
		var is_peak := (i % 2 == 1)
		var mesh := peak_mesh if is_peak else range_mesh
		if mesh == null:
			continue
		var ang := TAU * float(i) / float(ring) + _rng.randf_range(-0.05, 0.05)
		var r := 298.0 + _rng.randf_range(-22.0, 22.0)
		var mpos := Vector2(cos(ang) * r, sin(ang) * r)
		# v51.0 — မြို့သုံးမြို့ corridor အတွင်း တောင် မချ (လမ်းပိတ်မှု ရှောင်)
		var blocked := false
		for ex in MTN_EXCLUDE:
			if ex.has_point(mpos):
				blocked = true
				break
		if blocked:
			mountain_skipped += 1
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sx: float
		var sy: float
		if is_peak:                 # Snowy Mountain Peak — မြင့်+စိတ်ကြောင်း
			sx = _rng.randf_range(7.0, 12.0)
			sy = _rng.randf_range(9.0, 15.0)
		else:                       # Mountain Range — ကျယ်+လှိမ့်
			sx = _rng.randf_range(11.0, 19.0)
			sy = _rng.randf_range(6.5, 12.0)
		var sz := sx * _rng.randf_range(0.9, 1.25)
		mi.scale = Vector3(sx, sy, sz)
		mi.rotation.y = -(ang + PI * 0.5) + _rng.randf_range(-0.45, 0.45)
		mi.position = Vector3(cos(ang) * r, _rng.randf_range(-14.0, -5.0),
			sin(ang) * r)
		add_child(mi)
		mountain_count += 1
		mountain_positions.append(Vector3(mpos.x, 0.0, mpos.y))
	# self-check — တောင် ဘယ်တောင်မှ corridor အတွင်း မကျရ (runner က ပြန်စစ်)
	mountain_corridors_ok = true
	for mp2 in mountain_positions:
		for ex2 in MTN_EXCLUDE:
			if ex2.has_point(Vector2(mp2.x, mp2.z)):
				mountain_corridors_ok = false

# ================= ၂ — MultiMesh vegetation =================
func _place_vegetation() -> void:
	if TOWN_CLEAN:
		return   # v51.4 — street/belt/park/plaza vegetation (boundary အတွင်း)
		         # အားလုံး ဖျောက် — mountains (r~298 · နံရံအပြင်) ကျန်
	var oak := _mesh_of(OAK_PATH)
	var pine := _mesh_of(PINE_PATH)
	var bush := _mesh_of(BUSH_PATH)
	var boulder := _mesh_of(BOULDER_PATH)
	var daisy := _mesh_of(DAISY_PATH)

	# --- street trees — sidewalk တစ်လျှောက် (Oak/Pine လှည့်) ---
	var oak_xf: Array[Transform3D] = []
	var pine_xf: Array[Transform3D] = []
	var flip := 0
	for g in GRID:
		for side in [-1.0, 1.0]:
			var along := -168.0
			while along <= 168.0:
				along += _rng.randf_range(26.0, 38.0)
				if absf(along) > 168.0:
					break
				var near_spot := false
				for s in SPOTS:   # spot driveway/apron ကင်း
					if Vector2(g + side * 10.0, along).distance_to(s) < 16.0 \
							or Vector2(along, g + side * 10.0).distance_to(s) < 16.0:
						near_spot = true
				if near_spot:
					continue
				var near_int := false   # လမ်းဆုံ ကင်း
				for g2 in GRID:
					if absf(along - g2) < 11.0:
						near_int = true
				if near_int:
					continue
				var street_pos := Vector3(g + side * 10.0, 0.1, along) \
					if (flip % 2 == 0) else Vector3(along, 0.1, g + side * 10.0)
				var yaw := _rng.randf_range(0.0, TAU)
				var sc := _rng.randf_range(0.9, 1.3)
				var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(
					Vector3(sc, sc, sc)), street_pos)
				if flip % 3 == 0:
					oak_xf.append(xf)
				else:
					pine_xf.append(xf)
				flip += 1

	# --- green belt — တောင်ခြေ (r 172..224) Pine အများစု ---
	var belt_pine: Array[Transform3D] = []
	var belt_bush: Array[Transform3D] = []
	var belt_boulder: Array[Transform3D] = []
	var belt_daisy: Array[Transform3D] = []
	var tries := 0
	while tries < 700 and (belt_pine.size() < 30 or belt_bush.size() < 20
			or belt_boulder.size() < 8 or belt_daisy.size() < 12):
		tries += 1
		if tries >= 700:
			break
		var ang := _rng.randf_range(0.0, TAU)
		var r := _rng.randf_range(172.0, 224.0)
		var p := Vector2(cos(ang) * r, sin(ang) * r)
		if not _clear(p):
			continue
		var yaw := _rng.randf_range(0.0, TAU)
		var pick := _rng.randf()
		if pick < 0.42 and belt_pine.size() < 30:
			var sc := _rng.randf_range(1.2, 1.9)
			belt_pine.append(Transform3D(Basis(Vector3.UP, yaw).scaled(
				Vector3(sc, sc, sc)), Vector3(p.x, 0.0, p.y)))
		elif pick < 0.68 and belt_bush.size() < 20:
			var sc := _rng.randf_range(0.9, 1.8)
			belt_bush.append(Transform3D(Basis(Vector3.UP, yaw).scaled(
				Vector3(sc, sc, sc)), Vector3(p.x, 0.0, p.y)))
		elif pick < 0.84 and belt_boulder.size() < 8:
			var sc := _rng.randf_range(1.0, 1.9)
			belt_boulder.append(Transform3D(Basis(Vector3.UP, yaw).scaled(
				Vector3(sc, sc, sc)), Vector3(p.x, 0.0, p.y)))
		elif belt_daisy.size() < 12:
			var sc := _rng.randf_range(1.6, 3.0)
			belt_daisy.append(Transform3D(Basis(Vector3.UP, yaw).scaled(
				Vector3(sc, sc, sc)), Vector3(p.x, 0.0, p.y)))

	# --- Park + Plaza အနား — Bush/Daisy ပန်းခင်းလေးများ ---
	var park_bush: Array[Transform3D] = []
	var park_daisy: Array[Transform3D] = []
	var plaza_bush: Array[Transform3D] = []
	var plaza_daisy: Array[Transform3D] = []
	for i in 26:
		var c := PARK_C if i < 13 else PLAZA_C
		var ang := TAU * float(i % 13) / 13.0 + _rng.randf_range(-0.12, 0.12)
		var rr := _rng.randf_range(23.0, 28.0)
		var p := c + Vector2(cos(ang) * rr, sin(ang) * rr)
		if i < 13:
			var blocked := false
			for k in PARK_KEEP:
				if p.distance_to(PARK_C + k) < 5.0:
					blocked = true
			if blocked or not _clear(p):
				continue
		else:
			if p.distance_to(PLAZA_C) < 10.0 or not _plaza_clear(p):
				continue
		var yaw := _rng.randf_range(0.0, TAU)
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(
			Vector3.ONE), Vector3(p.x, 0.07, p.y))
		if i % 2 == 0:
			(park_bush if i < 13 else plaza_bush).append(xf)
		else:
			var sc := _rng.randf_range(1.6, 2.8)
			var xfd := Transform3D(Basis(Vector3.UP, yaw).scaled(
				Vector3(sc, sc, sc)), Vector3(p.x, 0.07, p.y))
			(park_daisy if i < 13 else plaza_daisy).append(xfd)

	_build_mm(oak, oak_xf)
	_build_mm(pine, pine_xf)
	_build_mm(pine, belt_pine)
	_build_mm(bush, belt_bush)
	_build_mm(boulder, belt_boulder)
	_build_mm(daisy, belt_daisy)
	_build_mm(bush, park_bush)
	_build_mm(bush, plaza_bush)
	_build_mm(daisy, park_daisy)
	_build_mm(daisy, plaza_daisy)

	# self-check — prop အားလုံး လမ်း (±9.5) / spot (r14) ကင်းမှု — မဟုတ်ရင်
	# flag false (runner က ပြန်စစ်သည်)
	placement_clearance_ok = true
	for p3 in prop_positions:
		var p2 := Vector2(p3.x, p3.z)
		for g in GRID:
			if absf(p2.x - g) < 9.5 or absf(p2.y - g) < 9.5:
				placement_clearance_ok = false
		for s in SPOTS:
			if p2.distance_to(s) < 14.0:
				placement_clearance_ok = false

# roads (GRID ±10) / spots (r15) / park-plaza အလယ် (r9) ကင်း — random zone
func _clear(p: Vector2) -> bool:
	for g in GRID:
		if absf(p.x - g) < 10.0 or absf(p.y - g) < 10.0:
			return false
	for s in SPOTS:
		if p.distance_to(s) < 15.0:
			return false
	if p.distance_to(PARK_C) < 42.0 or p.distance_to(PLAZA_C) < 42.0:
		return false
	return true

# plaza block အတွင်း (pave 88..152 × −72..−8) — fountain r10 + spot r16 ကင်း
func _plaza_clear(p: Vector2) -> bool:
	if p.x < 90.0 or p.x > 150.0 or p.y < -70.0 or p.y > -10.0:
		return false
	if p.distance_to(PLAZA_C) < 10.0:
		return false
	if p.distance_to(Vector2(140.0, -40.0)) < 16.0:
		return false
	return true

func _build_mm(mesh: Mesh, xforms: Array[Transform3D]) -> void:
	if mesh == null or xforms.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		var xf := xforms[i]
		mm.set_instance_transform(i, xf)
		prop_positions.append(xf.origin)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	multimesh_total += xforms.size()
