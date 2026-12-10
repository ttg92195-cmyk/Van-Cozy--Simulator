# ==============================================================
# Town 1 Stage 1 — Foundation (sketch: "Base Layout & Road Network")
# အဆောက်အအုံ မရှိ — လမ်း + မြေပြင် အခြေခံ သာ (No Buildings)
# v51.3 — sketch အတိုင်း — local 250×150m (x east 0..250, z south 0..150)
# - Anchor layer (Marker3D ×12) — sketch မှတစ် နေရာအားလုံး
# - Path3D ×4 — WestEntry / MainStreet / SouthernLoop / NorthSpur (curved)
# - Ribbon road mesh (width 10m — sketch ~10m clear drive)
# - Roundabout r13 + island r6.5 (collider — road structure) +
#   Fountain footprint ring (Future)
# - North River / Stream (water + bank ribbon) + bridge rails ×2
#   (NorthBridge သေး + Bridge to Town 2 — collider ပါ — stage1_allowed)
# - Van Parking & Service Zone (Rect 36×28 · r15) + Turning Circle r15
# - Plot A/B/C/D dashed rects (future zones — ±10 corridor verify)
# စည်းမျဉ်း — မြေ/လမ်း/ရေ/paint အားလုံး cast_shadow OFF · decor collider
# မပါ (island + bridge rails သာ — လမ်းဖွဲ့စည်းပုံ) · tris ~12k — GLES3 60FPS
# runner: test_town1_stage1.gd (corridor/plots/r15/shadow/tri audit)
# ==============================================================
extends Node3D

const HW_ROAD := 5.0            # ribbon halfwidth — လမ်းအကျယ် 10m
const CORRIDOR := 10.0          # ±10m clearance စည်းမျဉ်း
const RB_C := Vector2(115, 72)  # Roundabout center (sketch ဗဟို)
const RB_R := 13.0
const ISLAND_R := 6.5
const TC_C := Vector2(185, 126) # Delivery Van Turning Circle r15
const LOT := Rect2(204, 86, 36, 28)   # Van Parking & Service Zone
# Plot A-D — geom_check_t1s1.py ALL OK (corridor ≥ 10.4)
const PLOTS := {
	"PlotA": Rect2(128, 34, 28, 11),   # North Residential (Stone & Timber)
	"PlotB": Rect2(66, 86, 26, 16),    # Market & Shop Fronts
	"PlotC": Rect2(95, 140, 55, 8),    # South Residential & Tiny House
	"PlotD": Rect2(12, 90, 52, 26),    # Western Green / Open Meadow
}
# လမ်း/မြစ် centerline (y စာရင်းမဟုတ် — x,z သာ)
const POLY_WE := [Vector2(0, 75), Vector2(60, 74), Vector2(115, 72)]
const POLY_MS := [Vector2(115, 72), Vector2(150, 62), Vector2(195, 50),
	Vector2(225, 44), Vector2(250, 40)]
const POLY_SL := [Vector2(115, 72), Vector2(104, 96), Vector2(108, 114),
	Vector2(130, 126), Vector2(165, 132), Vector2(200, 122), Vector2(222, 100)]
const POLY_NS := [Vector2(115, 72), Vector2(110, 48), Vector2(107, 26),
	Vector2(105, 4)]
const POLY_RIVER := [Vector2(0, 14), Vector2(60, 14), Vector2(105, 20),
	Vector2(170, 24), Vector2(210, 36), Vector2(250, 42)]
const RIVER_HW := 8.0

var _mat: Dictionary = {}

func _ready() -> void:
	_mk_mats()
	_add_sun_env()   # probe/render — main scene မှ ခွဲထွက်၍ ရှိရမည်
	_add_anchors()
	_build_ground()
	_build_river()
	_build_roads()
	_build_roundabout()
	_build_lot()
	_build_turn_circle()
	_build_plots()
	_build_bridges()
	print("[T1S1] built — anchors=%d paths=%d ribbons=%d" % [
		get_node("Anchors").get_child_count(),
		get_node("Roads").get_child_count(),
		get_tree().get_nodes_in_group("stage1_road").size()])

# ============ materials ============
func _std(c: Color, trans: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.95
	if trans:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func _mk_mats() -> void:
	_mat["grass"] = _std(Color(0.32, 0.43, 0.25))
	_mat["plot"] = _std(Color(0.36, 0.46, 0.27))
	_mat["asphalt"] = _std(Color(0.165, 0.165, 0.185))
	_mat["lot"] = _std(Color(0.20, 0.20, 0.22))
	_mat["paint"] = _std(Color(0.92, 0.92, 0.88))
	_mat["paint_a"] = _std(Color(0.95, 0.95, 0.9, 0.32), true)
	_mat["water"] = _std(Color(0.30, 0.55, 0.70, 0.85), true)
	_mat["bank"] = _std(Color(0.72, 0.66, 0.50))
	_mat["wood"] = _std(Color(0.55, 0.42, 0.28))
	_mat["island"] = _std(Color(0.38, 0.52, 0.28))
	_mat["curb"] = _std(Color(0.60, 0.58, 0.54))
	_mat["sign"] = _std(Color(0.16, 0.32, 0.72))
	_mat["pole"] = _std(Color(0.75, 0.75, 0.75))

# ============ helpers ============
# flat box slab (paint / tint) — top = y
func _slab(parent: Node3D, nm: String, cx: float, cz: float, w: float, d: float,
		top: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = Vector3(w, 0.1, d)
	mi.mesh = bm
	mi.position = Vector3(cx, top - 0.05, cz)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

# ribbon mesh — polyline → flat strip (hw = halfwidth)
# ribbon — polyline တစ်လျှောက် thick box segments (overlap 2.5m) —
# BoxMesh = project proven path · y = top အမြင့်
func _ribbon(parent: Node3D, nm: String, poly: Array, hw: float, y: float,
		mat: Material, grp: String) -> Node3D:
	var curve := Curve3D.new()
	for p in poly:
		curve.add_point(Vector3(p.x, 0, p.y))
	curve.bake_interval = 4.0
	var bp := curve.get_baked_points()
	var g := Node3D.new()
	g.name = nm
	parent.add_child(g)
	for i in bp.size() - 1:
		var a := bp[i]
		var b := bp[i + 1]
		var seg := b - a
		var ln := seg.length()
		if ln < 0.05:
			continue
		var mi := MeshInstance3D.new()
		mi.name = "Seg%d" % i
		var bm := BoxMesh.new()
		bm.size = Vector3(hw * 2.0, 0.3, ln + 2.5)
		mi.mesh = bm
		mi.position = Vector3((a.x + b.x) * 0.5, y - 0.15, (a.z + b.z) * 0.5)
		mi.rotation.y = atan2(seg.x, seg.z) + PI
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("hw", hw)
		if grp != "":
			mi.add_to_group(grp)
		g.add_child(mi)
	return g

# dashed ring (fountain footprint / turning circle)
func _dash_ring(parent: Node3D, prefix: String, c: Vector2, r: float, count: int,
		dash_len: float, y: float, mat: Material) -> void:
	for i in count:
		var ang := TAU * i / count
		var px := c.x + cos(ang) * r
		var pz := c.y + sin(ang) * r
		var mi := _slab(parent, "%s%d" % [prefix, i], px, pz, dash_len, 0.18,
			y, mat)
		mi.rotation.y = -ang + PI * 0.5

func _label3d(parent: Node3D, nm: String, txt: String, pos: Vector3, size: int,
		col: Color, flat: bool) -> void:
	var lb := Label3D.new()
	lb.name = nm
	lb.text = txt
	lb.font_size = size
	lb.pixel_size = 0.004
	lb.modulate = col
	lb.outline_size = 10
	lb.outline_modulate = Color(0, 0, 0, 0.85)
	if flat:
		lb.rotation_degrees.x = -90
		lb.position = pos
	else:
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.position = pos
	lb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(lb)

# ============ sun + environment (Stage-1 standalone render) ============
func _add_sun_env() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.2
	sun.shadow_enabled = false   # shadow OFF စည်းမျဉ်း
	add_child(sun)
	var env := WorldEnvironment.new()
	var ee := Environment.new()
	ee.background_mode = Environment.BG_COLOR
	ee.background_color = Color(0.62, 0.75, 0.92)
	ee.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ee.ambient_light_color = Color(0.78, 0.8, 0.85)
	ee.ambient_light_energy = 1.0
	env.environment = ee
	add_child(env)

# ============ anchors ============
func _add_anchors() -> void:
	var an := Node3D.new()
	an.name = "Anchors"
	add_child(an)
	var anchors := {
		"WestGate": Vector2(0, 75), "Roundabout": RB_C,
		"Town2Bridge": Vector2(250, 40), "NorthBridge": Vector2(105, 20),
		"ParkingCenter": Vector2(222, 100), "TurnCircle": TC_C,
		"PlotA": Vector2(142, 39.5), "PlotB": Vector2(79, 94),
		"PlotC": Vector2(122.5, 144), "PlotD": Vector2(38, 103),
	}
	for nm in anchors:
		var mk := Marker3D.new()
		mk.name = nm
		mk.position = Vector3(anchors[nm].x, 0, anchors[nm].y)
		an.add_child(mk)

# ============ ground ============
func _build_ground() -> void:
	var g := Node3D.new()
	g.name = "Ground"
	add_child(g)
	_slab(g, "Ground250x150", 125, 75, 250, 150, 0.0, _mat["grass"])
	# plot tint ပြားများ (dashed border အောက်ခံ)
	for nm in PLOTS:
		var r: Rect2 = PLOTS[nm]
		_slab(g, "Tint_%s" % nm, r.position.x + r.size.x * 0.5,
			r.position.y + r.size.y * 0.5, r.size.x, r.size.y, 0.10,
			_mat["plot"])

# ============ river ============
func _build_river() -> void:
	var rv := Node3D.new()
	rv.name = "River"
	add_child(rv)
	_ribbon(rv, "RiverBank", POLY_RIVER, RIVER_HW + 2.0, 0.10, _mat["bank"],
		"")
	_ribbon(rv, "RiverWater", POLY_RIVER, RIVER_HW, 0.20, _mat["water"], "")

# ============ roads (Path3D + ribbon) ============
func _build_roads() -> void:
	var rd := Node3D.new()
	rd.name = "Roads"
	add_child(rd)
	var defs := {
		"WestEntry": {"poly": POLY_WE, "y": 0.30},
		"MainStreet": {"poly": POLY_MS, "y": 0.30},
		"SouthernLoop": {"poly": POLY_SL, "y": 0.30},
		"NorthSpur": {"poly": POLY_NS, "y": 0.30},
	}
	for nm in defs:
		var path := Path3D.new()
		path.name = nm
		var curve := Curve3D.new()
		for p in defs[nm]["poly"]:
			curve.add_point(Vector3(p.x, 0, p.y))
		curve.bake_interval = 2.0
		path.curve = curve
		rd.add_child(path)
		_ribbon(rd, "Mesh_%s" % nm, defs[nm]["poly"], HW_ROAD,
			defs[nm]["y"], _mat["asphalt"], "stage1_road")

# ============ roundabout ============
func _build_roundabout() -> void:
	var ra := Node3D.new()
	ra.name = "Roundabout"
	add_child(ra)
	var disc := MeshInstance3D.new()
	disc.name = "Disc"
	var cm := CylinderMesh.new()
	cm.top_radius = RB_R
	cm.bottom_radius = RB_R
	cm.height = 0.1
	disc.mesh = cm
	disc.position = Vector3(RB_C.x, 0.10, RB_C.y)
	disc.material_override = _mat["asphalt"]
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disc.set_meta("r", RB_R)
	disc.add_to_group("stage1_road")
	ra.add_child(disc)
	# curb ring (paint)
	_dash_ring(ra, "Curb", RB_C, RB_R + 0.8, 28, 1.6, 0.40, _mat["curb"])
	# island — road structure (collider ပါ — stage1_allowed)
	var isl := MeshInstance3D.new()
	isl.name = "Island"
	var im := CylinderMesh.new()
	im.top_radius = ISLAND_R
	im.bottom_radius = ISLAND_R + 0.6
	im.height = 0.7
	isl.mesh = im
	isl.position = Vector3(RB_C.x, 0.35, RB_C.y)
	isl.material_override = _mat["island"]
	isl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	isl.set_meta("r", ISLAND_R)
	ra.add_child(isl)
	var body := StaticBody3D.new()
	body.name = "IslandBody"
	body.add_to_group("stage1_allowed")
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = ISLAND_R + 0.4
	sh.height = 1.0
	cs.shape = sh
	cs.position = Vector3(RB_C.x, 0.5, RB_C.y)
	body.add_child(cs)
	ra.add_child(body)
	# fountain footprint (Future) — dashed ring r3.5 + label
	_dash_ring(ra, "FountainFP", RB_C, 3.5, 12, 1.2, 0.75, _mat["paint"])
	_label3d(ra, "FountainLabel", "Fountain (Future)",
		Vector3(RB_C.x, 1.0, RB_C.y), 96, Color(1, 0.95, 0.6), false)

# ============ parking & service zone ============
func _build_lot() -> void:
	var lot := Node3D.new()
	lot.name = "ParkingLot"
	add_child(lot)
	var c := LOT.get_center()
	_slab(lot, "LotSlab", c.x, c.y, LOT.size.x, LOT.size.y, 0.15,
		_mat["lot"])
	for i in 3:   # bays ×3 (2.6 × 5.6)
		_slab(lot, "Bay_%d" % i, LOT.position.x + 4.5 + i * 3.4,
			LOT.position.y + 8.0, 2.6, 5.6, 0.30, _mat["paint_a"])
		_slab(lot, "BayLine%d" % i, LOT.position.x + 4.5 + i * 3.4 - 1.3,
			LOT.position.y + 8.0, 0.16, 5.6, 0.30, _mat["paint"])
	_label3d(lot, "LotLabel", "Van Parking & Service (r15)",
		Vector3(c.x, 0.34, c.y), 110, Color(1, 0.95, 0.6), true)
	# P sign (paint-only stage — pole + board)
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.04
	pm.bottom_radius = 0.05
	pm.height = 2.4
	pole.mesh = pm
	pole.position = Vector3(LOT.position.x + 1.0, 1.2, LOT.position.y + 1.0)
	pole.material_override = _mat["pole"]
	pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lot.add_child(pole)
	var board := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.62, 0.62, 0.05)
	board.mesh = bm
	board.position = Vector3(LOT.position.x + 1.0, 2.5, LOT.position.y + 1.0)
	board.material_override = _mat["sign"]
	board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lot.add_child(board)
	_label3d(lot, "PSign", "P", Vector3(LOT.position.x + 1.0, 2.5,
		LOT.position.y + 1.05), 200, Color(1, 1, 1), false)

# ============ turning circle r15 ============
func _build_turn_circle() -> void:
	var tc := Node3D.new()
	tc.name = "TurnCircle"
	add_child(tc)
	_dash_ring(tc, "TCDash", TC_C, 15.0, 24, 2.2, 0.20, _mat["paint"])
	_label3d(tc, "TCLabel", "Turning r15", Vector3(TC_C.x, 0.22, TC_C.y),
		90, Color(1, 0.95, 0.6), true)

# ============ plots A-D (dashed future zones) ============
func _build_plots() -> void:
	var pl := Node3D.new()
	pl.name = "Plots"
	add_child(pl)
	var titles := {
		"PlotA": "Plot A — North Residential (Future)",
		"PlotB": "Plot B — Market & Shop Fronts",
		"PlotC": "Plot C — South Residential",
		"PlotD": "Plot D — Western Green",
	}
	for nm in PLOTS:
		var r: Rect2 = PLOTS[nm]
		var pg := Node3D.new()
		pg.name = nm
		pl.add_child(pg)
		# dashed border — ဘေးတစ်ဘက် ၄ ချက်
		var seg := 6
		for e in 4:
			for i in seg:
				var t := (i + 0.5) / seg
				var px: float
				var pz: float
				var w := 2.0
				var d := 2.0
				if e < 2:   # N/S edges
					px = r.position.x + r.size.x * t
					pz = r.position.y if e == 0 \
						else r.position.y + r.size.y
					w = 2.4
					d = 0.2
				else:       # W/E edges
					pz = r.position.y + r.size.y * t
					px = r.position.x if e == 2 \
						else r.position.x + r.size.x
					w = 0.2
					d = 2.4
				_slab(pg, "Dash_%d_%d" % [e, i], px, pz, w, d, 0.20,
					_mat["paint"])
		var cc := r.get_center()
		_label3d(pg, "Label", titles[nm], Vector3(cc.x, 0.22, cc.y), 72,
			Color(1, 1, 0.92), true)

# ============ bridges (rails — collider ပါ) ============
func _build_bridges() -> void:
	var br := Node3D.new()
	br.name = "Bridges"
	add_child(br)
	# NorthBridge — NorthSpur river-crossing (z ~10..30)
	var ns := Curve3D.new()
	for p in POLY_NS:
		ns.add_point(Vector3(p.x, 0, p.y))
	ns.bake_interval = 2.0
	_bridge_rails(br, ns, func(p: Vector3) -> bool: return p.z >= 8.0 \
		and p.z <= 30.0, "NorthBridge")
	# Town 2 bridge — MainStreet river-crossing (x ~214..250)
	var ms := Curve3D.new()
	for p in POLY_MS:
		ms.add_point(Vector3(p.x, 0, p.y))
	ms.bake_interval = 2.0
	_bridge_rails(br, ms, func(p: Vector3) -> bool: return p.x >= 214.0,
		"Town2Bridge")
	_label3d(br, "T2Label", "Bridge to Town 2 (Forest Valley)",
		Vector3(232, 2.6, 42), 84, Color(1, 0.9, 0.55), false)

func _bridge_rails(parent: Node3D, curve: Curve3D, inside: Callable,
		nm: String) -> void:
	var bp := curve.get_baked_points()
	var g := Node3D.new()
	g.name = nm + "Rails"
	parent.add_child(g)
	var i := 0
	var prev_l: Vector3
	var prev_r: Vector3
	var started := false
	for k in bp.size():
		var p := bp[k]
		if not inside.call(p):
			started = false
			continue
		var t := (bp[min(k + 1, bp.size() - 1)] \
			- bp[max(k - 1, 0)]).normalized()
		var n := Vector3(-t.z, 0, t.x) * (HW_ROAD + 0.5)
		var pl := Vector3(p.x - n.x, 0, p.z - n.z)
		var pr := Vector3(p.x + n.x, 0, p.z + n.z)
		if started:
			_rail_seg(g, "%s_L%d" % [nm, i], prev_l, pl)
			_rail_seg(g, "%s_R%d" % [nm, i], prev_r, pr)
			i += 1
		prev_l = pl
		prev_r = pr
		started = true

func _rail_seg(parent: Node3D, nm: String, a: Vector3, b: Vector3) -> void:
	var mid := (a + b) * 0.5
	var ln := (b - a).length()
	if ln < 0.5:
		return
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = Vector3(0.14, 1.1, ln)
	mi.mesh = bm
	mi.position = Vector3(mid.x, 0.55, mid.z)
	mi.rotation.y = atan2(b.x - a.x, b.z - a.z) + PI
	mi.material_override = _mat["wood"]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.add_to_group("bridge_rail")
	parent.add_child(mi)
	var body := StaticBody3D.new()
	body.name = nm + "Body"
	body.add_to_group("stage1_allowed")
	body.add_to_group("bridge_rail")
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.14, 1.1, ln)
	cs.shape = sh
	cs.position = mi.position
	body.rotation = mi.rotation
	body.add_child(cs)
	parent.add_child(body)
