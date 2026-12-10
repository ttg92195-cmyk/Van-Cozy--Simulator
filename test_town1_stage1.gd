# ==============================================================
# Town 1 Stage 1 — Foundation runner (v51.3)
# sketch "Base Layout & Road Network (Stage 1)" စစ်ဆေးမှု
# — anchors / paths / ribbon width 10 / roundabout+island / river /
#   bridges / parking r15 / turning circle r15 / plots ±10 corridor /
#   no-buildings / shadow OFF / tri budget
# ==============================================================
extends Node3D

const T1S1 := preload("res://scripts/town1_stage1.gd")

var _fails := 0
var _n := 0

func _check(nm: String, ok: bool, info: String = "") -> void:
	_n += 1
	if ok:
		print("PASS  ", nm, "  ", info)
	else:
		_fails += 1
		print("FAIL  ", nm, "  ", info)

func _ready() -> void:
	var t1: Node3D = load("res://town1_stage1.tscn").instantiate()
	add_child(t1)
	await get_tree().process_frame

	# ၁ — anchors (Marker3D ≥ 10)
	var anchors: Node3D = t1.get_node_or_null("Anchors")
	var an := anchors.get_child_count() if anchors != null else 0
	_check("anchors", an >= 10, "n=%d" % an)

	# ၂ — Path3D ×4 + curve lengths (sketch လမ်း ၄ သွယ်)
	var paths := 0
	var ok_len := true
	var min_len := {"WestEntry": 110.0, "MainStreet": 130.0,
		"SouthernLoop": 150.0, "NorthSpur": 65.0}
	var rd: Node3D = t1.get_node_or_null("Roads")
	if rd != null:
		for c in rd.get_children():
			if c is Path3D:
				paths += 1
				var ln: float = (c as Path3D).curve.get_baked_length()
				if ln < float(min_len.get(String(c.name), 1e9)):
					ok_len = false
	_check("paths", paths == 4 and ok_len, "n=%d" % paths)

	# ၃ — ribbon roads (width 10m — hw 5) + shadow OFF
	var rib := get_tree().get_nodes_in_group("stage1_road")
	var rib_ok := rib.size() >= 5
	var hw_ok := true
	var sh_ok := true
	for r in rib:
		var mi := r as MeshInstance3D
		if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			sh_ok = false
		if mi.has_meta("hw") and float(mi.get_meta("hw")) != 5.0:
			hw_ok = false
	_check("ribbons_hw5_shadow_off", rib_ok and hw_ok and sh_ok,
		"n=%d" % rib.size())

	# ၄ — roundabout + island (road structure collider) + fountain footprint
	var isl := t1.get_node_or_null("Roundabout/Island") as MeshInstance3D
	var isl_body: StaticBody3D = t1.get_node_or_null("Roundabout/IslandBody")
	var fp := 0
	var fpn: Node3D = t1.get_node_or_null("Roundabout")
	if fpn != null:
		for c in fpn.get_children():
			if String(c.name).begins_with("FountainFP"):
				fp += 1
	var isl_r: float = isl.get_meta("r") if isl != null and isl.has_meta("r") \
		else 0.0
	_check("roundabout_island", isl != null and isl_body != null \
		and absf(isl_r - 6.5) < 0.01 and fp >= 12,
		"r=%.1f fp=%d body=%s" % [isl_r, fp, str(isl_body != null)])

	# ၅ — corridor clear (±10) — လမ်း+မြစ် centerline နမူနာ vs StaticBody
	var samples: PackedVector3Array = []
	var rd2: Node3D = t1.get_node("Roads")
	for c in rd2.get_children():
		if c is Path3D:
			samples.append_array((c as Path3D).curve.get_baked_points())
	var rv := Curve3D.new()
	for p in T1S1.POLY_RIVER:
		rv.add_point(Vector3(p.x, 0, p.y))
	rv.bake_interval = 2.0
	samples.append_array(rv.get_baked_points())
	var bad := 0
	var allowed_cnt := 0
	for b in get_tree().get_nodes_in_group("stage1_allowed"):
		allowed_cnt += 1
	for b in _all_bodies(t1):
		if b.is_in_group("stage1_allowed"):
			continue
		bad += 1
	var near_cnt := 0
	for b in get_tree().get_nodes_in_group("stage1_allowed"):
		var p: Vector3 = (b as Node3D).global_position
		var dmin := 1e9
		for s in samples:
			dmin = minf(dmin, Vector2(p.x - s.x, p.z - s.z).length())
		if dmin <= T1S1.CORRIDOR:
			near_cnt += 1
	_check("corridor_clear_pm10", bad == 0,
		"non_allowed=%d allowed=%d(near_road=%d)" % [bad, allowed_cnt,
		near_cnt])

	# ၆ — no buildings (Stage 1 = Foundation)
	var bldg := 0
	var stack: Array[Node] = [t1]
	while stack.size() > 0:
		var nd: Node = stack.pop_back()
		if String(nd.name).begins_with("BldgGLB_"):
			bldg += 1
		for c in nd.get_children():
			stack.append(c)
	_check("no_buildings", bldg == 0, "n=%d" % bldg)

	# ၇ — plots A-D — rect ↔ corridor ≥ 9.5 (±10 စည်းမျဉ်း အသေချာ)
	var plot_ok := true
	var plot_info := ""
	for nm in T1S1.PLOTS:
		var r: Rect2 = T1S1.PLOTS[nm]
		var pg: Node3D = t1.get_node_or_null("Plots/" + nm)
		if pg == null:
			plot_ok = false
			continue
		var dmin := 1e9
		for s in samples:
			var dx := maxf(r.position.x - s.x, 0.0)
			dx = maxf(dx, s.x - r.end.x)
			var dz := maxf(r.position.y - s.z, 0.0)
			dz = maxf(dz, s.z - r.end.y)
			if dx <= 0.001 and dz <= 0.001:
				dmin = -1.0
				break
			dmin = minf(dmin, Vector2(dx, dz).length())
		if dmin < 9.5:
			plot_ok = false
		plot_info += "%s=%.1f " % [nm.right(1), dmin]
	_check("plots_corridor", plot_ok, plot_info)

	# ၈ — parking lot (r15 free + bays ×3)
	var bays := 0
	var lotn: Node3D = t1.get_node_or_null("ParkingLot")
	if lotn != null:
		for c in lotn.get_children():
			if String(c.name).begins_with("Bay_"):
				bays += 1
	var pc := Vector3(222, 0, 100)
	var lot_bad := 0
	for b in _all_bodies(t1):
		if b.is_in_group("stage1_allowed"):
			continue
		var p: Vector3 = (b as Node3D).global_position
		if Vector2(p.x - pc.x, p.z - pc.z).length() < 15.0:
			lot_bad += 1
	_check("parking_r15_free", bays >= 3 and lot_bad == 0,
		"bays=%d bad=%d" % [bays, lot_bad])

	# ၉ — turning circle r15 (dashes ≥ 24 · radius ±1)
	var tc_dashes := 0
	var tc_rad_ok := false
	var tcn: Node3D = t1.get_node_or_null("TurnCircle")
	if tcn != null:
		for c in tcn.get_children():
			if String(c.name).begins_with("TCDash"):
				tc_dashes += 1
				var p3: Vector3 = (c as Node3D).position
				var d := Vector2(p3.x - T1S1.TC_C.x,
					p3.z - T1S1.TC_C.y).length()
				if absf(d - 15.0) <= 1.0:
					tc_rad_ok = true
	_check("turn_circle_r15", tc_dashes >= 24 and tc_rad_ok,
		"dashes=%d rad_ok=%s" % [tc_dashes, str(tc_rad_ok)])

	# ၁၀ — river (bank + water)
	var wtr := t1.get_node_or_null("River/RiverWater")
	var bnk := t1.get_node_or_null("River/RiverBank")
	_check("river", wtr != null and bnk != null)

	# ၁၁ — bridges — rails (mesh + collider) ×2 တံတား
	var rail_m := 0
	var rail_b := 0
	for n in get_tree().get_nodes_in_group("bridge_rail"):
		if n is StaticBody3D:
			rail_b += 1
		elif n is MeshInstance3D:
			rail_m += 1
	_check("bridge_rails", rail_m >= 8 and rail_b >= 8,
		"mesh=%d body=%d" % [rail_m, rail_b])

	# ၁၂ — shadow audit — scene အားလုံး OFF
	var viol := 0
	var stack2: Array[Node] = [t1]
	while stack2.size() > 0:
		var nd2: Node = stack2.pop_back()
		if nd2 is MeshInstance3D:
			if (nd2 as MeshInstance3D).cast_shadow \
					!= GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				viol += 1
		for c in nd2.get_children():
			stack2.append(c)
	_check("shadow_all_off", viol == 0, "viol=%d" % viol)

	# ၁၃ — tri budget (GLES3 60FPS)
	var tris := 0
	var stack3: Array[Node] = [t1]
	while stack3.size() > 0:
		var nd3: Node = stack3.pop_back()
		if nd3 is MeshInstance3D:
			var m: Mesh = (nd3 as MeshInstance3D).mesh
			if m != null:
				tris += m.get_faces().size() / 3
		for c in nd3.get_children():
			stack3.append(c)
	_check("tri_budget", tris <= 25000, "n=%d" % tris)

	# ၁၄ — labels (Fountain Future / Bridge to Town 2)
	var fl: Label3D = t1.get_node_or_null("Roundabout/FountainLabel")
	var tl: Label3D = t1.get_node_or_null("Bridges/T2Label")
	_check("labels", fl != null and tl != null)

	print("T1S1 RUNNER RESULT: ", "ALL PASS" if _fails == 0 \
		else "%d FAIL" % _fails, "  (checks=%d)" % _n)
	get_tree().quit(0 if _fails == 0 else 1)

func _all_bodies(root: Node) -> Array[StaticBody3D]:
	var out: Array[StaticBody3D] = []
	var stack: Array[Node] = [root]
	while stack.size() > 0:
		var nd: Node = stack.pop_back()
		if nd is StaticBody3D:
			out.append(nd as StaticBody3D)
		for c in nd.get_children():
			stack.append(c)
	return out
