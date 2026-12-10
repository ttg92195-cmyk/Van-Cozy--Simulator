# ==============================================================
# Van World — Phase 5.0 (v51.0) — မြို့သုံးမြို့ မြေပုံ Skeleton
# Town 1 (Cozy Plaza ×1.0–1.5 — van_city.gd) → Town 2 (Forest Valley ×2.0)
# → Town 3 (Busy Central City ×3.0) — လမ်းကြောင်း / တံတား / ရေပြင် /
# Boundary walls / Water Reset / Road signs / Zone HUD အခြေခံ
#
# ၁ — Ground 2800×2800 (±1400) — မြို့သုံးမြို့လုံးဝ ဆံ့ (van_city ground
#     နှစ်ခု ထပ်နေမှု z-fight ရှောင် — van_city._build_ground() ကို no-op)
# ၂ — Town 2 — တောင်ကြားလမ်း (Mountain Road) + သစ်တောချိုင့်ဝှမ်း + Lake +
#     Overlook Parking ×2.0 (meta title "Forest Overlook")
# ၃ — Town 3 — မြို့ကြီး grid skeleton + Harbor Pier + Sea + City Center
#     Parking ×3.0 (meta title "City Center Plaza")
# ၄ — တံတား — မြစ်ကူးတံတားကြီး ၂ ဆူ (z=0 / z=−600 — deck y1.2 + ramp 32m
#     ညင်သာ) + သစ်သားတံတားငယ် (stream ကူး — deck y0.9 + ramp 12m) —
#     flat deck collider + raycast suspension ချောမွေ့
# ၅ — ရေပြင် — Lake / Stream / River / Sea (visual alpha plane) + Area3D
#     Water Reset Zone (top y1.0 — ကား body နစ်မှု/ရေတိုက်မှု → အနီးဆုံး
#     လမ်း anchor ပေါ် respawn — camper_van.respawn_at)
# ၆ — Invisible Boundary Walls — ±1360 — collision layer 1|2 (bit2 dedicated)
# ၇ — Road signs (Label3D ×၄) + zone_name_for() → VanUI HUD zone label
# ၈ — Mobile — mesh အားလုံး cast_shadow OFF + road dash MultiMesh (၁ draw call)
#
# လမ်းကြောင်း အမြင့်စည်းမျဉ်း — လမ်း 0.02/0.03 · ramp 0→1.2 (32m, 4.3°) /
# 0→0.9 (12m) / 0→1.0 (8m pier) — step အကြီးဆုံး ~0.16m < raycast suspension
# travel 0.18 — တံတားပေါ် body bottom ≥1.16 > water area top 1.0 (reset
# false-positive မဖြစ်ရ)
# ==============================================================
extends Node3D

const UIFont = preload("res://scripts/ui_font.gd")

# ---- layout (van_city.gd GRID နဲ့ ဆက်စပ်) ----
const ROAD_W := 14.0
const TOP_EW := 0.02
const TOP_NS := 0.03
const GRASS := Color(0.32, 0.43, 0.25)
const ASPHALT := Color(0.165, 0.165, 0.185)
const ASPHALT_LOT := Color(0.20, 0.20, 0.22)
const PAVE_DIRT := Color(0.52, 0.44, 0.34)      # Town 2 မြေညိုလမ်း
const PAINT := Color(0.92, 0.92, 0.88)
const PAINT_BLUE := Color(0.16, 0.32, 0.72)
const WOOD := Color(0.55, 0.40, 0.25)
const WOOD_DARK := Color(0.42, 0.30, 0.19)
const WATER := Color(0.25, 0.50, 0.72, 0.78)
const SIGN_GREEN := Color(0.13, 0.36, 0.21)
const PILLAR := Color(0.5, 0.5, 0.52)

# ---- bridge geometry ----
const DECK_H := 1.2          # မြစ်ကူးတံတား deck
const WOOD_H := 0.9          # သစ်သားတံတား deck
const PIER_H := 1.0          # Harbor pier deck
const RAMP_LEN := 32.0       # မြစ်တံတား ramp (0→1.2)
const WRAMP_LEN := 12.0      # သစ်သား ramp (0→0.9)
const WATER_AREA_TOP := 1.0  # reset Area top — deck body bottom (≥1.16) အောက်

# ---- zones (HUD) — စစ်ဆေးရာ order အတိုင်း ----
const ZONE_BRIDGE0 := Rect2(366, -40, 178, 80)     # မြစ်ကူးတံတား (z=0)
const ZONE_T2 := Rect2(-320, -880, 540, 340)       # Town 2
const ZONE_MTN := Rect2(-150, -540, 200, 250)      # Mountain Road
const ZONE_RIVEROAD := Rect2(200, -640, 340, 80)   # Town 2→3 ကူးလမ်း
const ZONE_T3 := Rect2(430, -720, 540, 1040)       # Town 3

var ground_ext := 2800.0
var reset_area_count := 0
var boundary_count := 0
var sign_count := 0
var _mat: Dictionary = {}
var _reset_cd := 0.0
var _main: Node = null

func _ready() -> void:
	_main = get_parent()
	add_to_group("van_world")
	_make_materials()
	_build_ground()
	_build_town2_roads()
	_build_town3_roads()
	_build_bridges()
	_build_water()
	_build_boundary()
	_build_signs()
	_build_spots()
	_build_dashes()
	print("[VAN-WORLD] built — t2_roads + t3_roads + bridges=3 water=4 walls=4 spots=2 signs=%d" % sign_count)

# ================= materials =================
func _std(c: Color, trans: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.95
	if trans:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.15
		m.metallic = 0.1
	return m

func _make_materials() -> void:
	_mat["grass"] = _std(GRASS)
	_mat["asphalt"] = _std(ASPHALT)
	_mat["lot"] = _std(ASPHALT_LOT)
	_mat["dirt"] = _std(PAVE_DIRT)
	_mat["paint"] = _std(PAINT)
	_mat["paint_a"] = _std(Color(0.95, 0.95, 0.9, 0.32), true)
	_mat["water"] = _std(WATER, true)
	_mat["wood"] = _std(WOOD)
	_mat["wood_dark"] = _std(WOOD_DARK)
	_mat["sign"] = _std(SIGN_GREEN)
	_mat["pole"] = _std(Color(0.75, 0.75, 0.75))
	_mat["pillar"] = _std(PILLAR)

# ================= helpers =================
# slab — top = မျက်နှာပြင် အမြင့် (van_city.gd _slab နည်းတူ)
func _slab(parent: Node3D, nm: String, x: float, z: float, w: float, d: float,
		top: float, mat: Material, coll: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = Vector3(w, 0.1, d)
	mi.mesh = bm
	mi.position = Vector3(x, top - 0.05, z)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	if coll:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = Vector3(w, 0.1, d)
		cs.shape = sh
		sb.position = mi.position
		sb.add_child(cs)
		parent.add_child(sb)
	return mi

# rotated ramp/deck — run တလျှောက် (dx,dz) rise — flat collider ချောမွေ့
# (y0→y1 — pitch = atan2(rise, run) — box thickness 0.3 center = mid − 0.15)
func _ramp(parent: Node3D, nm: String, x0: float, z0: float, x1: float, z1: float,
		y0: float, y1: float, w: float, mat: Material) -> Node3D:
	var g := Node3D.new()
	g.name = nm
	parent.add_child(g)
	var dx := x1 - x0
	var dz := z1 - z0
	var run := sqrt(dx * dx + dz * dz)
	var mid := Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5 - 0.15, (z0 + z1) * 0.5)
	var yaw := atan2(dx, dz)
	var pitch := atan2(y1 - y0, run)
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -pitch)
	g.position = mid
	g.transform.basis = basis
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, 0.3, run)
	mi.mesh = bm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(mi)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(w, 0.3, run)
	cs.shape = sh
	sb.add_child(cs)
	g.add_child(sb)
	return g

# side rail — deck ဘေး တန်း (collider ပါ — deck ဘေးမှ မကျရ)
func _rail(parent: Node3D, nm: String, x: float, z: float, w: float, d: float,
		base_y: float, mat: Material) -> void:
	var sb := StaticBody3D.new()
	sb.name = nm
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(w, 1.0, d)
	cs.shape = sh
	cs.position = Vector3(x, base_y + 0.5, z)
	sb.add_child(cs)
	parent.add_child(sb)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, 1.0, d)
	mi.mesh = bm
	mi.position = Vector3(x, base_y + 0.5, z)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

# ================= ၁ — ground =================
func _build_ground() -> void:
	var sb := StaticBody3D.new()
	sb.name = "WorldGround"
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(ground_ext, 1.0, ground_ext)
	cs.shape = sh
	cs.position = Vector3(0, -0.5, 0)
	sb.add_child(cs)
	add_child(sb)
	var mi := MeshInstance3D.new()
	mi.name = "WorldGroundMesh"
	var bm := BoxMesh.new()
	bm.size = Vector3(ground_ext, 0.2, ground_ext)
	mi.mesh = bm
	mi.position = Vector3(0, -0.1, 0)
	mi.material_override = _mat["grass"]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

# ================= ၂ — Town 2 (Forest Valley) =================
func _build_town2_roads() -> void:
	var n := Node3D.new()
	n.name = "T2Roads"
	add_child(n)
	# Mountain Road — Town 1 north exit (0,−235) → တောင်ကြား → Town 2
	_slab(n, "MtnRoadA", 0, -297.5, ROAD_W, 125.0, TOP_NS, _mat["asphalt"], true)     # x=0 z −235..−360
	_ramp(n, "MtnRoadB1", 0, -360, -40, -430, TOP_NS, TOP_NS, ROAD_W, _mat["asphalt"])  # flat ကွေ့ seg
	_ramp(n, "MtnRoadB2", -40, -430, -60, -490, TOP_NS, TOP_NS, ROAD_W, _mat["asphalt"])
	_slab(n, "MtnRoadC", -60, -545, ROAD_W, 110.0, TOP_NS, _mat["asphalt"], true)     # x=−60 z −490..−600
	# Town 2 local roads (မြေညို dirt — သစ်တောဇုန်)
	_slab(n, "T2RoadEW", -30, -600, 640.0, ROAD_W, TOP_EW, _mat["dirt"], true)        # x −260..380
	_slab(n, "T2RoadNS", -60, -670, ROAD_W, 140.0, TOP_NS, _mat["dirt"], true)        # z −600..−740
	_slab(n, "T2Spur", 80, -646, ROAD_W, 92.0, TOP_NS, _mat["dirt"], true)            # overlook သွား
	_slab(n, "T2Lot", 80, -690, 40.0, 30.0, TOP_EW, _mat["lot"], true)                # overlook apron

# ================= ၃ — Town 3 (Busy Central City) =================
func _build_town3_roads() -> void:
	var n := Node3D.new()
	n.name = "T3Roads"
	add_child(n)
	for gx in [560.0, 640.0, 720.0, 800.0]:   # N-S — z −180..180
		_slab(n, "T3NS%d" % int(gx), gx, 0, ROAD_W, 360.0, TOP_NS, _mat["asphalt"], true)
	for gz in [-80.0, 0.0, 80.0]:            # E-W — x 510..850
		_slab(n, "T3EW%d" % int(gz), 680, gz, 340.0, ROAD_W, TOP_EW, _mat["asphalt"], true)
	# Town 1 → Town 3 အရှေ့လမ်း (z=0) — မြစ်တံတား ၀င်/ထွက်
	_slab(n, "EastRoadW", 307.5, 0, 145.0, ROAD_W, TOP_EW, _mat["asphalt"], true)     # x 235..380
	_slab(n, "EastRoadE", 532, 0, 56.0, ROAD_W, TOP_EW, _mat["asphalt"], true)        # x 504..560
	# Town 2 → Town 3 (z=−600) — မြစ်တံတား ၂
	_slab(n, "NE_RoadW", 532, -600, 56.0, ROAD_W, TOP_EW, _mat["dirt"], true)         # x 504..560
	_ramp(n, "NE_LinkNS", 560, -620, 560, -180, TOP_NS, TOP_NS, ROAD_W, _mat["asphalt"])  # x=560 z −620..−180
	# v52 — gap ပိတ် — T3 (NE_Link) → T2RoadEW ကားလမ်း ဆက်သည်
	_slab(n, "NE_Gap", 470, -600, 180.0, ROAD_W, TOP_EW, _mat["dirt"], true)
	# Harbor approach + pier
	_slab(n, "HarborRoad", 760, 131, 12.0, 102.0, TOP_NS, _mat["asphalt"], true)      # x=760 z 80..182
	_ramp(n, "PierRamp", 760, 182, 760, 190, TOP_NS, PIER_H, 12.0, _mat["wood"])
	var pier := Node3D.new()
	pier.name = "Pier"
	n.add_child(pier)
	var pd := _slab(pier, "PierDeck", 760, 275, 12.0, 170.0, PIER_H, _mat["wood"], true)  # z 190..360
	pd.name = "PierDeck"
	_rail(pier, "PierRailW", 754.2, 275, 0.3, 170.0, PIER_H, _mat["wood_dark"])
	_rail(pier, "PierRailE", 765.8, 275, 0.3, 170.0, PIER_H, _mat["wood_dark"])

# ================= ၄ — တံတားများ =================
func _build_bridges() -> void:
	# မြစ်ကူးတံတားကြီး ၂ ဆူ — z=0 (Town1→T3) / z=−600 (T2→T3)
	for i in 2:
		var zc := 0.0 if i == 0 else -600.0
		var b := Node3D.new()
		b.name = "BridgeRiver%d" % i
		add_child(b)
		# deck — x 408..472 (river 400..460 ကျော်) top DECK_H
		var deck := Node3D.new()
		deck.name = "Deck"
		b.add_child(deck)
		var dmi := MeshInstance3D.new()
		var dbm := BoxMesh.new()
		dbm.size = Vector3(64, 0.3, ROAD_W)
		dmi.mesh = dbm
		dmi.position = Vector3(440, DECK_H - 0.15, zc)
		dmi.material_override = _mat["asphalt"]
		dmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		deck.add_child(dmi)
		var dsb := StaticBody3D.new()
		var dcs := CollisionShape3D.new()
		var dsh := BoxShape3D.new()
		dsh.size = Vector3(64, 0.3, ROAD_W)
		dcs.shape = dsh
		dsb.position = dmi.position
		deck.add_child(dsb)
		dsb.add_child(dcs)
		# ramps — x 376..408 / 472..504 (0→1.2 · 32m · 4.3° ညင်သာ)
		_ramp(b, "RampW", 376, zc, 408, zc, TOP_EW, DECK_H, ROAD_W, _mat["asphalt"])
		_ramp(b, "RampE", 472, zc, 504, zc, DECK_H, TOP_EW, ROAD_W, _mat["asphalt"])
		# rails — deck ဘေး (ကား ဘေးမှ မကျရ)
		_rail(b, "RailN", 440, zc - 7.2, 64.0, 0.4, DECK_H, _mat["wood_dark"])
		_rail(b, "RailS", 440, zc + 7.2, 64.0, 0.4, DECK_H, _mat["wood_dark"])
		# pillars — visual (ရေအောက်)
		for px in [425.0, 455.0]:
			var pm := MeshInstance3D.new()
			var pcm := CylinderMesh.new()
			pcm.top_radius = 1.2
			pcm.bottom_radius = 1.4
			pcm.height = 1.4
			pm.mesh = pcm
			pm.position = Vector3(px, 0.5, zc)
			pm.material_override = _mat["pillar"]
			pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			b.add_child(pm)
	# သစ်သားတံတားငယ် — stream ကူး (−60,−500) — deck y0.9 + ramp 12m
	var wb := Node3D.new()
	wb.name = "BridgeWood"
	add_child(wb)
	var wmi := MeshInstance3D.new()
	var wbm := BoxMesh.new()
	wbm.size = Vector3(ROAD_W, 0.3, 16)
	wmi.mesh = wbm
	wmi.position = Vector3(-60, WOOD_H - 0.15, -500)
	wmi.material_override = _mat["wood"]
	wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wb.add_child(wmi)
	var wsb := StaticBody3D.new()
	var wcs := CollisionShape3D.new()
	var wsh := BoxShape3D.new()
	wsh.size = Vector3(ROAD_W, 0.3, 16)
	wcs.shape = wsh
	wsb.position = wmi.position
	wb.add_child(wsb)
	wsb.add_child(wcs)
	var wd := Node3D.new()
	wd.name = "Deck"
	wb.add_child(wd)
	_ramp(wb, "RampN", -60, -492, -60, -480, WOOD_H, TOP_NS, ROAD_W, _mat["wood"])
	_ramp(wb, "RampS", -60, -508, -60, -520, WOOD_H, TOP_NS, ROAD_W, _mat["wood"])
	_rail(wb, "RailW", -67.2, -500, 0.4, 16.0, WOOD_H, _mat["wood_dark"])
	_rail(wb, "RailE", -52.8, -500, 0.4, 16.0, WOOD_H, _mat["wood_dark"])

# ================= ၅ — ရေပြင် + Water Reset =================
# water visual (alpha plane) + Area3D (top WATER_AREA_TOP — body overlap → respawn)
func _water(parent: Node3D, nm: String, size: Vector3, pos: Vector3, yaw: float,
		anchors: Array) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nm
	if absf(yaw) > 0.01:
		var bm := BoxMesh.new()
		bm.size = size
		mi.mesh = bm
		mi.transform = Transform3D(Basis(Vector3.UP, yaw), pos)
	else:
		var bm2 := BoxMesh.new()
		bm2.size = size
		mi.mesh = bm2
		mi.position = pos
	mi.material_override = _mat["water"]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	# reset area — top = WATER_AREA_TOP
	var area := Area3D.new()
	area.name = nm + "Reset"
	var aya := 3.0
	area.position = Vector3(pos.x, WATER_AREA_TOP - aya * 0.5, pos.z)
	area.transform.basis = Basis(Vector3.UP, yaw)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(size.x, aya, size.z)
	cs.shape = sh
	area.add_child(cs)
	area.set_meta("anchors", anchors)
	area.body_entered.connect(_on_water_body.bind(area))
	parent.add_child(area)
	reset_area_count += 1

func _build_water() -> void:
	var w := Node3D.new()
	w.name = "WaterZones"
	add_child(w)
	# Lake (Town 2) — ellipse 110×80 → rect 160×110 reset
	_water(w, "WaterLake", Vector3(160, 0.08, 110), Vector3(-190, 0.05, -700), 0.0,
		[[Vector3(-60, 0.0, -606), 0.0]])
	# Stream — (−10,−455)→(−160,−590) — သစ်သားတံတား အောက်
	var sdx := -150.0
	var sdz := -135.0
	var slen := sqrt(sdx * sdx + sdz * sdz)
	_water(w, "WaterStream", Vector3(10, 0.08, slen), Vector3(-85, 0.05, -522.5),
		atan2(sdx, sdz), [[Vector3(-60, 0.0, -560), 0.0]])
	# River — x 400..460, z −900..300 (တံတား ၂ ဆူ အောက်)
	_water(w, "WaterRiver", Vector3(60, 0.08, 1200), Vector3(430, 0.05, -300), 0.0,
		[[Vector3(340, 0.0, 0), PI * 0.5], [Vector3(530, 0.0, 0), PI * 0.5],
		 [Vector3(530, 0.0, -600), PI * 0.5]])
	# Sea — SE quadrant (harbor ရှေ့)
	_water(w, "WaterSea", Vector3(540, 0.08, 700), Vector3(730, 0.05, 650), 0.0,
		[[Vector3(720, 0.0, 170), PI]])

# body_entered — VehicleBody3D (van) သာ — Player လမ်းလျှောက်မှု မထိခိုက်
func _on_water_body(body: Node3D, area: Area3D) -> void:
	if not (body is VehicleBody3D):
		return
	if _reset_cd > 0.0:
		return
	_reset_cd = 1.0
	var anchors: Array = area.get_meta("anchors", [])
	if anchors.is_empty():
		return
	var rig := body.get_parent()
	if rig == null or not rig.has_method("respawn_at"):
		return
	var pos: Vector3 = body.global_position
	var best: Array = anchors[0]
	var bd := 1e12
	for a2 in anchors:
		var d: float = pos.distance_to(a2[0])
		if d < bd:
			bd = d
			best = a2
	var keep_frozen := false
	if _main != null and _main.get("mode") != null and str(_main.get("mode")) != "drive":
		keep_frozen = true
	rig.respawn_at(best[0], best[1], keep_frozen)
	var ui := _main.get_node_or_null("VanUI") if _main != null else null
	if ui != null and ui.has_method("toast"):
		ui.toast("ရေထဲ ကျသွားပါသည် — လမ်းမပေါ် ပြန်တင်ပြီးပါပြီ!", 3.0)

func _process(delta: float) -> void:
	if _reset_cd > 0.0:
		_reset_cd = maxf(0.0, _reset_cd - delta)

# ================= ၆ — Invisible Boundary Walls =================
func _build_boundary() -> void:
	var bw := Node3D.new()
	bw.name = "BoundaryWalls"
	add_child(bw)
	var e := ground_ext * 0.5 - 40.0   # ±1360
	var h := 30.0
	var t := 6.0
	var defs := [
		[Vector3(0, h * 0.5, -e), Vector3(e * 2.0 + t, h, t)],
		[Vector3(0, h * 0.5, e), Vector3(e * 2.0 + t, h, t)],
		[Vector3(-e, h * 0.5, 0), Vector3(t, h, e * 2.0 + t)],
		[Vector3(e, h * 0.5, 0), Vector3(t, h, e * 2.0 + t)],
	]
	for i in defs.size():
		var sb := StaticBody3D.new()
		sb.name = "Wall%d" % i
		# dedicated barrier layer — bit1 (world) + bit2 (barrier) — van/player
		# mask 1 နဲ့ တိုက်သည် + runner က bit2 စစ်သည်
		sb.collision_layer = 1 | 2
		sb.collision_mask = 0
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = defs[i][1]
		cs.shape = sh
		sb.position = defs[i][0]
		sb.add_child(cs)
		bw.add_child(sb)
		boundary_count += 1

# ================= ၇ — Road signs =================
func _sign(parent: Node3D, nm: String, pos: Vector3, yaw: float, text: String) -> void:
	var g := Node3D.new()
	g.name = nm
	g.position = pos
	g.rotation.y = yaw
	parent.add_child(g)
	var pole := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.07
	cm.bottom_radius = 0.09
	cm.height = 3.0
	pole.mesh = cm
	pole.position = Vector3(0, 1.5, 0)
	pole.material_override = _mat["pole"]
	pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(pole)
	var board := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(3.8, 1.1, 0.12)
	board.mesh = bm
	board.position = Vector3(0, 2.7, 0)
	board.material_override = _mat["sign"]
	board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(board)
	for side in [[0.08, 0.0], [-0.08, PI]]:
		var lbl := Label3D.new()
		lbl.text = text
		lbl.font_size = 84
		lbl.pixel_size = 0.009
		lbl.modulate = Color(1, 1, 1)
		lbl.outline_size = 10
		lbl.outline_modulate = Color(0, 0, 0, 0.9)
		lbl.position = Vector3(0, 2.7, side[0])
		if side[1] != 0.0:
			lbl.rotation.y = side[1]
		UIFont.apply3d(lbl)
		g.add_child(lbl)
	sign_count += 1

func _build_signs() -> void:
	var sg := Node3D.new()
	sg.name = "Signs"
	add_child(sg)
	_sign(sg, "SignT1", Vector3(12, 0, -252), 0.0, "Town 1: Cozy Plaza")
	_sign(sg, "SignT2", Vector3(-44, 0, -468), 0.0, "Town 2: Forest Valley")
	_sign(sg, "SignT3", Vector3(300, 0, 14), -PI * 0.5, "Town 3: Busy Central City")
	_sign(sg, "SignHarbor", Vector3(774, 0, 150), -PI * 0.5, "Harbor →")

# ================= Parking spots (Town 2 / Town 3) =================
func _spot(nm: String, x: float, z: float, title: String, mult: float,
		base_top: float, mat_key: String) -> void:
	var g := Node3D.new()
	g.name = nm
	g.position = Vector3(x, 0, z)
	add_child(g)
	_slab(g, "PaintBase", 0, 0, 2.6, 5.6, base_top, _mat["paint_a"], false)
	_slab(g, "LineN", 0, -2.7, 2.6, 0.16, base_top + 0.005, _mat["paint"], false)
	_slab(g, "LineS", 0, 2.7, 2.6, 0.16, base_top + 0.005, _mat["paint"], false)
	_slab(g, "LineW", -1.3, 0, 0.16, 5.6, base_top + 0.005, _mat["paint"], false)
	_slab(g, "LineE", 1.3, 0, 0.16, 5.6, base_top + 0.005, _mat["paint"], false)
	var pole := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.04
	cm.bottom_radius = 0.05
	cm.height = 2.4
	pole.mesh = cm
	pole.position = Vector3(1.9, 1.2, -2.5)
	pole.material_override = _mat["pole"]
	pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(pole)
	var board := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.62, 0.62, 0.05)
	board.mesh = bm
	board.position = Vector3(1.9, 2.5, -2.5)
	board.material_override = _mat["sign"]
	board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(board)
	var lbl := Label3D.new()
	lbl.text = "P"
	lbl.font_size = 200
	lbl.pixel_size = 0.0022
	lbl.modulate = Color(1, 1, 1)
	lbl.outline_size = 12
	lbl.position = Vector3(1.9, 2.5, -2.46)
	g.add_child(lbl)
	var hint := Label3D.new()
	hint.text = title
	hint.font_size = 72
	hint.pixel_size = 0.0035
	hint.modulate = Color(1, 0.95, 0.6)
	hint.outline_size = 10
	hint.outline_modulate = Color(0, 0, 0, 0.9)
	hint.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	hint.position = Vector3(0, 3.2, 0)
	UIFont.apply3d(hint)
	g.add_child(hint)
	var mk := Marker3D.new()
	mk.name = "SpotCenter"
	mk.position = Vector3(0, 0.6, 0)
	mk.set_meta("title", title)
	mk.set_meta("mult", mult)
	mk.add_to_group("van_parking_spot")
	g.add_child(mk)

func _build_spots() -> void:
	# Town 2 — Overlook Parking ×2.0 (spur အဆုံး apron ပေါ်)
	_spot("Spot_Overlook", 80.0, -688.0, "Forest Overlook", 2.0, 0.07, "lot")
	# Town 3 — City Center Parking ×3.0 (x=640 လမ်းနား)
	_spot("Spot_CityCenter", 643.5, 40.0, "City Center Plaza", 3.0, 0.05, "asphalt")

# ================= road dashes (MultiMesh — ၁ draw call) =================
func _build_dashes() -> void:
	var segs := [
		# [x0, z0, x1, z1, top] — straight လမ်းများသာ (ကွေ့ segs ကျော်)
		[0.0, -235.0, 0.0, -360.0, TOP_NS],            # MtnRoadA
		[-60.0, -520.0, -60.0, -740.0, TOP_NS],        # MtnRoadC + T2NS (တံတားအောက် ကျော်)
		[-260.0, -600.0, 200.0, -600.0, TOP_EW],       # T2 EW
		[200.0, -600.0, 376.0, -600.0, TOP_EW],        # T2→T3 road W
		[504.0, -600.0, 560.0, -600.0, TOP_EW],        # T2→T3 road E
		[560.0, -620.0, 560.0, -180.0, TOP_NS],        # NE link
		[235.0, 0.0, 376.0, 0.0, TOP_EW],              # East road W
		[504.0, 0.0, 560.0, 0.0, TOP_EW],              # East road E
		[510.0, -80.0, 850.0, -80.0, TOP_EW],          # T3 EW
		[510.0, 0.0, 850.0, 0.0, TOP_EW],
		[510.0, 80.0, 850.0, 80.0, TOP_EW],
		[560.0, -180.0, 560.0, 180.0, TOP_NS],         # T3 NS (0 မှာ ဆက်)
		[640.0, -180.0, 640.0, 180.0, TOP_NS],
		[720.0, -180.0, 720.0, 180.0, TOP_NS],
		[800.0, -180.0, 800.0, 180.0, TOP_NS],
	]
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var qm := QuadMesh.new()
	qm.size = Vector2(2.2, 0.18)
	mm.mesh = qm
	var xs: Array[Transform3D] = []
	for s in segs:
		var along_x: bool = absf(s[2] - s[0]) > absf(s[3] - s[1])
		var a0: float = s[0] if along_x else s[1]
		var a1: float = s[2] if along_x else s[3]
		var fixed: float = s[1] if along_x else s[0]
		var top: float = s[4]
		var v: float = minf(a0, a1)
		while v < maxf(a0, a1):
			if along_x:
				xs.append(Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)),
					Vector3(v, top + 0.015, fixed - 2.6)))
				xs.append(Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)),
					Vector3(v, top + 0.015, fixed + 2.6)))
			else:
				xs.append(Transform3D(Basis.from_euler(Vector3(-PI * 0.5, PI * 0.5, 0)),
					Vector3(fixed - 2.6, top + 0.015, v)))
				xs.append(Transform3D(Basis.from_euler(Vector3(-PI * 0.5, PI * 0.5, 0)),
					Vector3(fixed + 2.6, top + 0.015, v)))
			v += 4.5
	mm.instance_count = xs.size()
	for i in xs.size():
		mm.set_instance_transform(i, xs[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "WorldDashes"
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)

# ================= zone detection (HUD) =================
# စစ်ဆေးရာ order — bridge → T2 → mountain → river road → T3 → Town 1 default
func zone_name_for(p: Vector3) -> String:
	var p2 := Vector2(p.x, p.z)
	if ZONE_BRIDGE0.has_point(p2):
		return "မြစ်ကူးတံတား (River Bridge)"
	if ZONE_T2.has_point(p2):
		return "Town 2: Forest Valley ×2.0"
	if ZONE_MTN.has_point(p2):
		return "တောင်ကြားလမ်း (Mountain Road)"
	if ZONE_RIVEROAD.has_point(p2):
		return "Town 3 လမ်းကြောင်း (River Road)"
	if ZONE_T3.has_point(p2):
		return "Town 3: Busy Central City ×3.0"
	return "Town 1: Cozy Plaza ×1.0–1.5"
