# ==============================================================
# Restaurant Sim — Phase 4 ပထမအပိုင်း (v50.19) — Ambient NPCs
# Grab3D CC0 Cozy Villagers + Cute Dog/Cat — plaza/park/sidewalk မှာ သဘာဝကျ
# ရပ်နေသော လူ/တိရစ္ဆာန် အလှ (မြို့ကို အသက်ဝင်စေရန်)
#
# Mobile — background ambience ဖြစ်သဖြင့် cast_shadow OFF + collision ၀ +
# PackedScene တူ mesh sharing — အရေအတွက် ၁၃ ခုသာ (draw calls နည်း)
# နေရာ — လမ်း (GRID ±10) / Parking Spots (r15) / fountain မပိတ် —
# clearance self-check (clearance_ok — runner က ဖတ်သည်)
# ==============================================================
extends Node3D

const Villagers = preload("res://scripts/villagers.gd")

# van_city.gd layout နည်းတူ
# v52 — loop ±45 + connector lines (x/z=0) — NPC ကြိတ်ခြင်း မရှိ
const GRID: Array[float] = [-45.0, 0.0, 45.0]
const SPOTS: Array[Vector2] = [Vector2(24.75, 32.5), Vector2(-27.5, 9.0),
	Vector2(0.0, -27.5)]
# v52 — park NE ထောင့် + plaza အလယ် (ဒီဂျင်နာ/ကြေးငါ အနီး)
const PARK_C := Vector2(44.0, -46.0)
const PLAZA_C := Vector2(-27.5, 0.0)

var npc_positions: PackedVector3Array = []
var npc_count := 0
var clearance_ok := true

# park/plaza/sidewalk နေရာ သတ်မှတ် (roads/spots ကင်း — ကြိုတွက်ထား)
# v52 — loop ဘေးဘက် (±55) + plaza/market/park အနား — road ±10 ကင်း
const STANDS: Array[Vector2] = [
	Vector2(-55, -20), Vector2(-55, 30), Vector2(-30, -55),    # loop W/N
	Vector2(30, -55), Vector2(55, 15), Vector2(55, -30),       # loop N/E
	Vector2(-20, 55), Vector2(20, 55), Vector2(-65, 60),       # loop S နား
	Vector2(65, -60), Vector2(-65, -10), Vector2(65, 10),      # park/market
]

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261209
	# ရပ်နေ villager များ — yaw ကျပန်း
	for p in STANDS:
		if _clear(p):
			_spawn(Villagers.random_scene(), p, rng.randf_range(0.0, TAU), rng)
	# dog/cat — park ၃ ကောင် + plaza ၂ ကောင် (ခြေထောက် မြေပြင်ပေါ်)
	for c in [PARK_C, PARK_C, PARK_C, PLAZA_C, PLAZA_C]:
		var a := rng.randf_range(0.0, TAU)
		var r := rng.randf_range(14.0, 24.0)
		var p: Vector2 = c + Vector2(cos(a), sin(a)) * r
		if _clear(p):
			_spawn(Villagers.random_animal_scene(), p, rng.randf_range(0.0, TAU), rng)
	# self-check — နေရာ အားလုံး လမ်း/spot ကင်းမှု (runner က ပြန်စစ်သည်)
	clearance_ok = true
	for p in npc_positions:
		var p2 := Vector2(p.x, p.z)
		for g in GRID:
			if absf(p2.x - g) < 10.0 or absf(p2.y - g) < 10.0:
				clearance_ok = false
		for s in SPOTS:
			if p2.distance_to(s) < 15.0:
				clearance_ok = false

# လမ်း (GRID ±10) / spot (r15) / park-plaza အလယ် (fountain/paths) ကင်း
func _clear(p: Vector2) -> bool:
	for g in GRID:
		if absf(p.x - g) < 10.0 or absf(p.y - g) < 10.0:
			return false
	for s in SPOTS:
		if p.distance_to(s) < 15.0:
			return false
	if p.distance_to(PARK_C) < 9.0 or p.distance_to(PLAZA_C) < 9.0:
		return false
	return true

func _spawn(ps: PackedScene, p: Vector2, yaw: float, rng) -> void:
	if ps == null:
		return
	var inst := ps.instantiate() as Node3D
	inst.position = Vector3(p.x, 0.0, p.y)   # feet y=0 — မြေပြင်ပေါ် တိကျ
	inst.rotation.y = yaw
	# dog/cat — အရွယ် အနည်းငယ် ကျပန်း; villager မူလ အရွယ် (1.18–1.90m)
	var sc := 1.0
	if not str(ps.resource_path).contains("villager"):
		sc = rng.randf_range(0.9, 1.15)
	inst.scale = Vector3(sc, sc, sc)
	# background ambience — shadow OFF (mobile FPS)
	var stack: Array[Node] = [inst]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			(n as MeshInstance3D).cast_shadow = \
				GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for c in n.get_children():
			stack.append(c)
	add_child(inst)
	npc_count += 1
	npc_positions.append(inst.position)
