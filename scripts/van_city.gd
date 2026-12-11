# ==============================================================
# Van City — Phase 1 Van Simulator မြို့ map (drivable road grid)
# လမ်းများ / sidewalk / building / Park + Plaza block /
# Parking Spot ၃ နေရာ / street props / skyline backdrop
# v51.1 — Phase 5.1 — Town 1 Cozy Plaza — placeholder Box buildings
# အစား Kenney City Kit (Suburban / Commercial) GLB houses+shops အစားထိုး
# (CC0 — assets/models/kenney_*/ · texture shared) + Plaza — fountain/lantern/
# planter/market stall GLB + Park fence ring — clearance ±10 / r15 ထိန်း
# v51.2 — Phase 5.1 Polish — Plaza ကွက်လပ်ဖြည့် (market stall အစစ် ×2,
# stall-bench/stool, fountain planter ring, plaza trees) + GroundDetail
# (လမ်းဘေး tree-small/hedge/rock/barrier low-poly decor — collision မပါ)
# Block node အစီအစဉ် သန့်ရှင်းစွာ ခွဲထားသည် (Block_X_Z > BldgGLB_*)
# v51.4 — Clean slate: CLEAN_TOWN=true → old buildings / props /
# skyline / vegetation ခဏဖျောက် (နောက်အဆင့် 3D model အသစ် ထည့်ရန်) +
# perimeter wall (±230) + Town 2/3 gates — roads/spots/van/HUD/routes
# ပုံစံမပြောင်း · 60FPS (tri လျှော့)
# v52 — Town 1 Compact (user Step 1+2) — ground 140×140 (X/Z ±70) +
# outer 300×300 · wall ±70 h3 t1.2 + corner pillars ×4 · gates: west
# entry (−70,+20) · road to Town 2 (+70,−20) — 12m gap + pillars ×2 ·
# roads 10m flat: roundabout 30m (0,0) + loop ±45 + connectors ×4 +
# crosswalks ×8 + exit stubs 40m + T3 link — single ground collider
# (seam bump မရှိ) · Urban Street Kit model swap = နောက်အဆင့်
# ==============================================================
extends Node3D

const UIFont = preload("res://scripts/ui_font.gd")

const ROAD_W := 14.0           # လမ်း အကျယ် (၂ လမ်းသွား)
const HALF := 230.0            # မြို့ တစ်ဝက် အရွယ် (460×460 m)
const GRID := [-160.0, -80.0, 0.0, 80.0, 160.0]   # လမ်းရိုးများ (N-S နှင့် E-W အတူ)
const BLOCK := [-120.0, -40.0, 40.0, 120.0]       # block များ အလယ်
const TOP_EW := 0.02           # E-W လမ်း အမြင့် (z-fight ရှောင်)
const TOP_NS := 0.03           # N-S လမ်း အမြင့်
const SIDE_TOP := 0.12         # sidewalk အမြင့်
const GRASS := Color(0.32, 0.43, 0.25)
const PARK_GRASS := Color(0.38, 0.52, 0.28)
const ASPHALT := Color(0.165, 0.165, 0.185)
const ASPHALT_LOT := Color(0.20, 0.20, 0.22)
const SIDEWALK := Color(0.58, 0.58, 0.55)
const PAVE_PLAZA := Color(0.62, 0.58, 0.52)
const PAINT := Color(0.92, 0.92, 0.88)
const PAINT_BLUE := Color(0.16, 0.32, 0.72)

# v51.1 — Phase 5.1 Cozy kits (Kenney CC0 — audit probe_kit_dump.gd ကြည့်)
const KIT_SUB := "res://assets/models/kenney_suburban/"
const KIT_FAN := "res://assets/models/kenney_fantasy/"
const KIT_COM := "res://assets/models/kenney_commercial/"
const KIT_RAC := "res://assets/models/kenney_racing/"   # v51.2 barrier
const KIT_URBAN := "res://assets/models/urban_kit/"   # v52.1 — Urban
const KIT_COZY := "res://assets/models/cozy/"   # v53.3 — grab3d.com CC0 cozy
													  # Street Kit (grab3d — user upload ×10)
# Cozy houses pool (suburban building-types — tris 770-2062)
const POOL_HOUSE := ["building-type-a", "building-type-b", "building-type-c",
	"building-type-d", "building-type-e", "building-type-g", "building-type-j",
	"building-type-k", "building-type-l", "building-type-n", "building-type-o",
	"building-type-s"]
# Shop / Cafe / Bakery pool (commercial — awning ပါ)
const POOL_SHOP := ["building-a", "building-b", "building-c", "building-d",
	"building-e", "building-f", "building-g", "building-h"]
# Plaza/ဗဟို နား block များ — ဆိုင်ခန်းများ (Busy corner)
const SHOP_BLOCKS := [Vector2(40, -40), Vector2(40, 40), Vector2(120, 40),
	Vector2(120, 120)]
# Kenney model ရှေ့ဘက် (door) များသောအားဖြင့် −Z — probe နဲ့ အတည်ပြုပြီး
# လိုအပ်က PI လှည့် (FRONT_FLIP)
const FRONT_FLIP := 0.0

# v51.4 — clean slate + perimeter wall
const CLEAN_TOWN := true      # old buildings/props/skyline ဖျောက်
const WALL_H := 3.0           # နံရံ အမြင့်
const WALL_T := 1.2           # နံရံ အထူ
const GATE_HALF := 12.0       # gate အဝ ±12 (road 14 → ဘေး 5m ကျယ်)

# v52 — compact town geometry
const T_HALF := 70.0          # town 140×140 (wall ±70)
const RW := 10.0              # v52 road width
const LOOP := 45.0            # outer loop centerline ±45
const RA_R := 15.0            # roundabout outer radius (30m dia)
const RA_ISL := 7.5           # center island radius (fountain base)
const GATE_WZ := 20.0         # west gate z=+20 · east gate z=−20

var _mat: Dictionary = {}

func _ready() -> void:
	# v52 — old grid/park/plaza/wall builders အားလုံး dead code (အောက်)
	_make_materials()
	_make_terrain_material()   # v55 — terrain paint shader
	_build_ground_v52()
	_build_roads_v52()
	_build_zones_v53()   # v53 — Step ④ zones & props (GLB dress-up)
	_build_parking_spots_v52()
	_build_town_wall_v52()
	print("[VAN-CITY] v52 compact 140×140 — wall=6 gates=2 ra=30m loop=±45 cw=8 spots=3")

# ================= v52 — Town 1 Compact (user Step 1+2) =================
# flat BoxMesh roads — single flat ground collider (seam bump မရှိ)
func _build_ground_v52() -> void:
	var g := Node3D.new()
	g.name = "Ground"
	add_child(g)
	# outer 300×300 — wall အပြင် မှိုင်းမနေရ (world ground ပေါ် ထပ်)
	_slab(g, "OuterGrass", 0, 0, 300, 300, 0.015, _mat["terrain"],
		false)   # v55 — terrain shader
	# inner 140×140 Cozy Grass — single flat collider (top y=0.03)
	var sb := StaticBody3D.new()
	sb.name = "TownFloor"
	sb.collision_layer = 1
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(140, 0.2, 140)
	cs.shape = sh
	cs.position = Vector3(0, -0.07, 0)   # top = 0.03 — လမ်းအားလုံး flat
	sb.add_child(cs)
	g.add_child(sb)
	_slab(g, "InnerGrass", 0, 0, 140, 140, 0.03, _mat["terrain"],
		false)   # v55 — terrain shader

# v53.2 — quarter-disc arc corner (procedural) — ASPHALT အတူ · top
# flush · handedness မရှိ (ထောင့် ၄ လုံး) · kit-curve margins ပြဿနာ မရှိ ·
# fan ~8 tris/corner · cull off (winding မစိုးရိမ်ရ) · meta "arc"
func _arc_corner(parent: Node3D, nm: String, cx: float, cz: float,
		r: float, a0: float, a1: float, y_top: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 8
	var c := Vector3.ZERO
	st.set_normal(Vector3.UP)   # fan vertex 3 ခုစီ (c, prev, p) — stray မထည့်ရ
	var prev := Vector3.ZERO
	for k in seg + 1:
		var a: float = a0 + (a1 - a0) * float(k) / float(seg)
		var p := Vector3(r * cos(a), 0.0, r * sin(a))
		if k > 0:
			st.add_vertex(c)
			st.add_vertex(prev)
			st.add_vertex(p)
		prev = p
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = st.commit()
	mi.position = Vector3(cx, y_top, cz)
	var m := StandardMaterial3D.new()
	m.albedo_color = ASPHALT
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.set_meta("arc", true)
	parent.add_child(mi)

func _build_roads_v52() -> void:
	var r := Node3D.new()
	r.name = "Roads2"
	add_child(r)
	# — Central Roundabout 30m (ring r15 + island r7.5 + fountain base) —
	var ra := Node3D.new()
	ra.name = "Roundabout"
	r.add_child(ra)
	_ra_disc(ra, "RARing", RA_R, 0.05, _mat["asphalt"])
	_ra_disc(ra, "RAIsland", RA_ISL, 0.08, _mat["park"])
	_ra_disc(ra, "FountainBase", 4.0, 0.14, _mat["b0"])
	# — Outer Ring Loop ±45 (4 slabs + 4 corner tiles — curve model swap) —
	var lp := Node3D.new()
	lp.name = "LoopRoad"
	r.add_child(lp)
	_slab(lp, "LoopN", 0, -LOOP, LOOP * 2, RW, 0.05, _mat["asphalt"], false)
	_slab(lp, "LoopS", 0, LOOP, LOOP * 2, RW, 0.05, _mat["asphalt"], false)
	_slab(lp, "LoopW", -LOOP, 0, RW, LOOP * 2, 0.05, _mat["asphalt"], false)
	_slab(lp, "LoopE", LOOP, 0, RW, LOOP * 2, 0.05, _mat["asphalt"], false)
	# — v53.2 — corner arc sectors (quarter-disc r=RW @ inner corner
	#	±(40,40) · ASPHALT · top 0.05 flush · outer curb rounded ×4 —
	#	slabs 45 အထိပါပြီး sector က 45..50 arc ဖုံး) —
	for c in [[LOOP, -LOOP], [-LOOP, -LOOP], [LOOP, LOOP], [-LOOP, LOOP]]:
		var sx := signf(c[0])
		var sz := signf(c[1])
		var diag := atan2(sz, sx)
		_arc_corner(lp, "LoopC_%d_%d" % [int(c[0]), int(c[1])],
			c[0] - sx * RW * 0.5, c[1] - sz * RW * 0.5, RW,
			diag - PI * 0.25, diag + PI * 0.25, 0.05)
	# — 4 cross connectors (RA ↔ loop · len 25 · x/z 15..40) —
	var cc := Node3D.new()
	cc.name = "Connectors"
	r.add_child(cc)
	var cmid := (RA_R + LOOP - RW * 0.5) * 0.5   # 27.5
	var cll := LOOP - RW * 0.5 - RA_R            # 25
	_slab(cc, "ConE", cmid, 0, cll, RW, 0.05, _mat["asphalt"], false)
	_slab(cc, "ConW", -cmid, 0, cll, RW, 0.05, _mat["asphalt"], false)
	_slab(cc, "ConN", 0, -cmid, RW, cll, 0.05, _mat["asphalt"], false)
	_slab(cc, "ConS", 0, cmid, RW, cll, 0.05, _mat["asphalt"], false)
	# — Entry/Exit roads (wall gap ↔ loop) + 40m stubs + T3 link —
	var ex := Node3D.new()
	ex.name = "ExitRoads"
	r.add_child(ex)
	_slab(ex, "WIn", -57.5, GATE_WZ, 25.0, RW, 0.05, _mat["asphalt"], false)
	_slab(ex, "WStub", -90.0, GATE_WZ, 40.0, RW, 0.05, _mat["asphalt"], false)
	_slab(ex, "EIn", 57.5, -GATE_WZ, 25.0, RW, 0.05, _mat["asphalt"], false)
	_slab(ex, "EStub", 90.0, -GATE_WZ, 40.0, RW, 0.05, _mat["asphalt"], false)
	# T3 link — EStub အဆုံး (110,−20) → EastRoadW (235,0) L-connector
	_slab(ex, "T3LinkH", 172.5, -GATE_WZ, 125.0, RW, 0.05,
		_mat["asphalt"], false)
	_slab(ex, "T3LinkV", 235.0, -10.0, RW, 20.0, 0.05, _mat["asphalt"], false)
	# — Crosswalks ×8 (RA ၀င်ပေါက် ×4 + loop junction ×4 — v53.1
	#	RAModel ဖျက်လို့ fat cw ပြန်) —
	var cw := Node3D.new()
	cw.name = "Crosswalks"
	r.add_child(cw)
	for wx in [[18.0, 0.0, false], [-18.0, 0.0, false], [37.0, 0.0, false],
			[-37.0, 0.0, false], [0.0, 18.0, true], [0.0, -18.0, true],
			[0.0, 37.0, true], [0.0, -37.0, true]]:
		_crosswalk(cw, wx[0], wx[1], wx[2])
	# — v53.1 — Road Curve-90 GLB test ပြန်ထုတ် — road 10m/အရောင် နီးစပ်
	#	/Y flush ✓ ပေမယ့် (1) granite margins က flat roads ပေါ် ဖြတ်သန်း
	#	(2) left-hand arc — ထောင့် ၂ ခု (SE/NW) ပဲ fit · NE/SW mirror
	#	လို — flat corners ×4 ထား (user principle — မတူရင် မထည့်) —
	# — zone pads (visual — Step 3 zones နောက်အဆင့် prop ထည့်) —
	var pd := Node3D.new()
	pd.name = "ZonePads"
	r.add_child(pd)
	_slab(pd, "PadPlaza", -27.5, 0, 25.0, 30.0, 0.045, _mat["plaza"], false)
	_slab(pd, "PadMarket", 28.0, 34.0, 24.0, 12.0, 0.045, _mat["lot"], false)
	for lx in [18.5, 21.0, 23.5, 26.0, 28.5]:
		_slab(pd, "SlotLine%d" % int(lx * 10.0), lx, 32.5, 0.15, 5.0, 0.06,
			_mat["paint"], false)

func _ra_disc(parent: Node3D, nm: String, rad: float, top: float,
		mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var cm := CylinderMesh.new()
	cm.top_radius = rad
	cm.bottom_radius = rad
	cm.height = 0.1
	mi.mesh = cm
	mi.position = Vector3(0, top - 0.05, 0)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

func _crosswalk(parent: Node3D, cx: float, cz: float, ns: bool) -> void:
	for k in 6:
		var off := -4.4 + k * 1.76
		if ns:
			_slab(parent, "CW_%d_%d" % [int(cx * 10.0 + cz), k],
				cx + off, cz, 0.6, 3.0, 0.06, _mat["paint"], false)
		else:
			_slab(parent, "CW_%d_%d" % [int(cx + cz * 10.0), k],
				cx, cz + off, 3.0, 0.6, 0.06, _mat["paint"], false)

func _build_parking_spots_v52() -> void:
	var ps := Node3D.new()
	ps.name = "ParkingSpots"
	add_child(ps)
	_spot(ps, "Spot_Market", 24.75, 32.5, PI, "Market Parking", 0.05, 1.2)
	_spot(ps, "Spot_Plaza", -27.5, 9.0, 0.0, "Plaza Parking", 0.05, 1.0)
	_spot(ps, "Spot_North", 0.0, -27.5, PI * 0.5, "Loop North", 0.05, 1.0)

func _build_town_wall_v52() -> void:
	# ±70 wall — gates: west (−70,+20) west entry · east (+70,−20) T2 —
	# 6 segs + gate pillars ×4 + corner pillars ×4 + labels ×2
	var w := Node3D.new()
	w.name = "TownWall"
	add_child(w)
	var e := T_HALF + WALL_T * 0.5
	var h2 := WALL_H * 0.5
	var segs := [
		[Vector3(0, h2, -T_HALF), Vector3(e * 2.0, WALL_H, WALL_T)],
		[Vector3(0, h2, T_HALF), Vector3(e * 2.0, WALL_H, WALL_T)],
		[Vector3(-T_HALF, h2, -28.3), Vector3(WALL_T, WALL_H, 84.6)],
		[Vector3(-T_HALF, h2, 48.3), Vector3(WALL_T, WALL_H, 44.6)],
		[Vector3(T_HALF, h2, -48.3), Vector3(WALL_T, WALL_H, 44.6)],
		[Vector3(T_HALF, h2, 28.3), Vector3(WALL_T, WALL_H, 84.6)],
	]
	var stone := _std(Color(0.52, 0.50, 0.46))
	var wood_d := _std(Color(0.42, 0.30, 0.19))
	for i in segs.size():
		var body := StaticBody3D.new()
		body.name = "WallSeg%d" % i
		body.collision_layer = 1 | 2
		body.collision_mask = 0
		body.position = segs[i][0]
		body.add_to_group("town_wall")
		var cs2 := CollisionShape3D.new()
		var sh2 := BoxShape3D.new()
		sh2.size = segs[i][1]
		cs2.shape = sh2
		body.add_child(cs2)
		var mi2 := MeshInstance3D.new()
		var bm2 := BoxMesh.new()
		bm2.size = segs[i][1]
		mi2.mesh = bm2
		mi2.material_override = stone
		mi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(mi2)
		w.add_child(body)
	var posts := [Vector3(-T_HALF, 0, 14.0), Vector3(-T_HALF, 0, 26.0),
		Vector3(T_HALF, 0, -26.0), Vector3(T_HALF, 0, -14.0)]
	for pi5 in posts.size():
		var pm := MeshInstance3D.new()
		pm.name = "GatePost%d" % pi5
		var pbm := BoxMesh.new()
		pbm.size = Vector3(1.0, 3.6, 1.0)
		pm.mesh = pbm
		pm.position = posts[pi5] + Vector3(0, 1.8, 0)
		pm.material_override = wood_d
		pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(pm)
	var corners := [Vector3(-70, 0, -70), Vector3(70, 0, -70),
		Vector3(-70, 0, 70), Vector3(70, 0, 70)]
	for ci in corners.size():
		var cm2 := MeshInstance3D.new()
		cm2.name = "Pillar%d" % ci
		var cbm := BoxMesh.new()
		cbm.size = Vector3(2.6, 3.6, 2.6)
		cm2.mesh = cbm
		cm2.position = corners[ci] + Vector3(0, 1.8, 0)
		cm2.material_override = stone
		cm2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(cm2)
	_gate_label_v52(w, "GateLabelW", "West Entry", Vector3(-70, 4.6, 20.0))
	_gate_label_v52(w, "GateLabelE", "Road to Town 2 (Forest Valley)",
		Vector3(70, 4.6, -20.0))

func _gate_label_v52(w: Node3D, nm: String, txt: String,
		pos: Vector3) -> void:
	var lb := Label3D.new()
	lb.name = nm
	lb.text = txt
	lb.font_size = 96
	lb.pixel_size = 0.006
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.modulate = Color(1, 0.95, 0.6)
	lb.outline_size = 12
	lb.outline_modulate = Color(0, 0, 0, 0.9)
	lb.position = pos
	lb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(lb)

# v53.1 — RAModel (roundabout-light.glb) ဖျက် — user request (grass/
# shrubs အရောင် မလိုက်) — flat procedural RA (r15 + island + fountain base)
# နဂိုမူလ အတိုင်း ပြန် — model file လည်း assets က ဖျက် (upload/ မှာ backup)

# ================= v53 — Step ④ Zones & Props (GLB dress-up) =================
# Fountain (RA island) · Plaza shops ×2 · Market stalls/carts · Houses ×8 ·
# Park pond + gazebo + rocks · Bus stop · lights/lanterns/trees/hedges/
# fences/planters — GLB အားလုံး decor (coll=false · shadow off · single
# flat floor အတိုင်း) — tri ~51k + RAModel 28.8k = ~80k (budget 100k)

func _build_zones_v53() -> void:
	var z := Node3D.new()
	z.name = "Zones"
	add_child(z)
	# — Fountain — FountainBase (top 0.14) ပေါ် — v53.1 RAModel ဖျက်လို့
	#	flat island ပြန် —
	_place_glb(z, "FountainGLB", KIT_URBAN, "fountain",
		Vector3(0, 0.14, 0), 0.0, 7.4, 7.4, false)
	_build_zone_plaza(z)
	_build_zone_market(z)
	_build_zone_houses(z)
	_build_zone_park(z)
	_build_scatter(z)   # v54_B Phase B
	_build_hills(z)     # v54_C Phase C
	_build_paths(z)     # v54_C Phase C
	_build_hex_plaza(z)   # v54_D Phase D
	_build_fences(z)      # v54_D Phase D
	_build_zone_lawn(z)   # v54_E Phase E
	_build_zone_bus(z)
	print("[VAN-CITY] Zones v53 built")

func _zone_node(z: Node3D, nm: String) -> Node3D:
	var p := Node3D.new()
	p.name = nm
	z.add_child(p)
	return p

# — W Plaza pad (x −40..−15 · z −15..15 · top 0.045) — shops အနောက်နား ·
# Plaza Parking (−27.5, 9) ကွင်း ဖယ် —
func _build_zone_plaza(z: Node3D) -> void:
	var p := _zone_node(z, "ZonePlaza")
	var y := 0.055
	_place_glb(p, "Shop_A", KIT_COM, "building-a",
		Vector3(-34, y, -9.5), PI * 0.5, 7.5, 7.5, false)   # road မဝင်
	_place_glb(p, "Shop_B", KIT_COM, "building-b",
		Vector3(-34, y, 9.5), PI * 0.5, 7.5, 7.5, false)
	_place_glb(p, "Stall_P", KIT_FAN, "stall",
		Vector3(-26, y, -7), 0.0, 2.2, 2.2, false)
	_place_glb(p, "Parasol_P", KIT_COM, "detail-parasol-a",
		Vector3(-24.4, y, -6.8), 0.0, 2.1, 2.4, false)
	_place_glb(p, "Bench_P0", KIT_FAN, "stall-bench",
		Vector3(-22, y, -8.5), -PI * 0.5, 0.8, 2.8, false)
	_place_glb(p, "Bench_P1", KIT_FAN, "stall-bench",
		Vector3(-22, y, 8), -PI * 0.5, 0.8, 2.8, false)   # road မဝင်
	_place_glb(p, "Planter_P0", KIT_SUB, "planter",
		Vector3(-19.5, y, -12), 0.0, 1.6, 1.2, false)
	_place_glb(p, "Planter_P1", KIT_SUB, "planter",
		Vector3(-19.5, y, 12), 0.0, 1.6, 1.2, false)
	_place_glb(p, "Lantern_P0", KIT_FAN, "lantern",
		Vector3(-16.5, y, -13), 0.0, 0.65, 0.67, false)
	_place_glb(p, "Lantern_P1", KIT_FAN, "lantern",
		Vector3(-16.5, y, 13), 0.0, 0.65, 0.67, false)
	_place_glb(p, "LightS_0", KIT_URBAN, "street-light",
		Vector3(-16.8, y, -6.5), PI * 0.5, 0.22, 1.22, false)   # road အလယ် မဟုတ်
	for k in 5:
		var fx := -33.0 + k * 2.8
		_place_glb(p, "FenceZ_%d" % k, KIT_SUB, "fence",
			Vector3(fx, y, -14.2), 0.0, 2.8, 0.45, false)

# — SE Cozy Market (x 16..40 · z 28..40) — v53.3 — grab3d.com CC0 cozy
#	GLB ×6 အစားထိုး (KitBash stall/cart/banner ဖယ်) — cafe + flower
#	shop + stall ×2 + bench ×2 + planter ×2 + oak ×2 (~32k tris ·
#	base y0 auto · buildings coll=true) —
func _build_zone_market(z: Node3D) -> void:
	var p := _zone_node(z, "ZoneMarket")
	var y := 0.055
	_place_glb(p, "CzCafe", KIT_COZY, "cafe-light",
		Vector3(34.6, y, 34.5), PI * 0.5, 10.6, 9.5, true)
	_place_glb(p, "CzFlower", KIT_COZY, "flower-shop-light",
		Vector3(19.8, y, 36.2), PI * 0.5, 7.6, 7.0, true)
	_place_glb(p, "CzStall_0", KIT_COZY, "market-stall-light",
		Vector3(23.8, y, 30.4), 0.0, 3.6, 2.6, false)   # front → south walkway
	_place_glb(p, "CzStall_1", KIT_COZY, "market-stall-light",
		Vector3(26.9, y, 30.4), 0.0, 3.6, 2.6, false)
	_place_glb(p, "CzBench_0", KIT_COZY, "park-bench",
		Vector3(27.6, y, 33.5), -PI * 0.5, 1.7, 0.8, false)
	_place_glb(p, "CzBench_1", KIT_COZY, "park-bench",
		Vector3(27.6, y, 36.2), -PI * 0.5, 1.7, 0.8, false)
	_place_glb(p, "CzPlanter_0", KIT_COZY, "street-planter",
		Vector3(21.2, y, 30.4), 0.0, 1.2, 1.2, false)
	_place_glb(p, "CzPlanter_1", KIT_COZY, "street-planter",
		Vector3(29.9, y, 27.7), 0.0, 1.2, 1.2, false)
	_place_glb(p, "CzTree_0", KIT_COZY, "oak-tree-light",
		Vector3(14.5, 0.04, 29.5), 0.0, 6.5, 6.5, false)
	_place_glb(p, "CzTree_1", KIT_COZY, "oak-tree-light",
		Vector3(36.5, 0.04, 27.0), 0.6, 5.5, 5.5, false)
	_place_glb(p, "LightS_1", KIT_URBAN, "street-light",
		Vector3(26.3, y, 34.8), PI * 1.5, 0.22, 1.22, false)

# — Houses ×8 (quadrant ၄ ခု — grab3d cozy ×4 model — v53.4 —
#	နောက်ကွပ် tree + hedge ×2 + plot fill oak/bench/planter) —
func _build_zone_houses(z: Node3D) -> void:
	var p := _zone_node(z, "ZoneHouses")
	var y := 0.04
	# [model, target_w, target_d, pos, yaw] — မြောက်တန်း yaw PI
	# (front တောင်/center) · တောင်တန်း 0.0 · townhouse ±PI/2 (front
	# plot-center — narrow 6×14.5) — grab3d default front −z —
	var hs := [
		["cottage-house-light", 9.0, 8.0, Vector3(-28, y, -28), PI],
		["log-cabin", 7.6, 10.3, Vector3(-32, y, -33.5), PI],
		["suburban-family-house", 12.5, 10.8, Vector3(28, y, -28), PI],
		["townhouse", 6.2, 14.5, Vector3(30.5, y, -33), PI * 0.5],
		["cottage-house-light", 9.0, 8.0, Vector3(-19, y, 21), 0.0],
		["townhouse", 6.2, 14.5, Vector3(-32.5, y, 20), PI * 0.5],
		["suburban-family-house", 12.5, 10.8, Vector3(33, y, 20.5), 0.0],
		["log-cabin", 7.6, 10.3, Vector3(19, y, 21.5), 0.0],
	]
	for i in hs.size():
		var h: Array = hs[i]
		var hp: Vector3 = h[3]
		var north: bool = hp.z < 0.0
		var fr: float = 4.8 if north else -4.8
		var bk: float = -6.8 if north else 6.8
		_place_glb(p, "House_%d" % i, KIT_COZY, h[0], hp, h[4],
			h[1], h[2], false)
		_place_glb(p, "Tree_H%d" % i, KIT_SUB, "tree-small",
			Vector3(hp.x, y, hp.z + bk), 0.0, 1.6, 1.9, false)
		var hx1 := hp.x - 6.0
		var hx2 := hp.x + 6.0
		if i == 5:
			hx1 = hp.x - 6.5   # H5 townhouse — front flanks
			hx2 = hp.x + 6.5
		_place_glb(p, "Hedge_H%d_a" % i, KIT_FAN, "hedge",
			Vector3(hx1, y, hp.z + fr), PI * 0.5, 1.2, 4.2, false)
		_place_glb(p, "Hedge_H%d_b" % i, KIT_FAN, "hedge",
			Vector3(hx2, y, hp.z + fr), PI * 0.5, 1.2, 4.2, false)
	# — plot fill (v53.4) — quadrant အလွတ်နေရာ — oak shade + bench +
	#	planter (cozy model ပြန်သုံး — mesh share · draw call မတိုး) —
	var fill := [
		["HzOak_0", "oak-tree-light", 6.5, Vector3(-14.5, y, -31), 0.0],
		["HzOak_1", "oak-tree-light", 5.5, Vector3(-21, y, -36.5), 0.8],
		["HzBench_0", "park-bench", 1.7, Vector3(-18, y, -21), -PI * 0.25],
		["HzPlan_0", "street-planter", 1.2, Vector3(-11.5, y, -26), 0.0],
		["HzOak_2", "oak-tree-light", 6.5, Vector3(12, y, -33), 0.4],
		["HzOak_3", "oak-tree-light", 5.5, Vector3(18, y, -37), 0.0],
		["HzBench_1", "park-bench", 1.7, Vector3(14, y, -22), PI * 0.5],
		["HzPlan_1", "street-planter", 1.2, Vector3(10.5, y, -28), 0.0],
		["HzOak_4", "oak-tree-light", 6.0, Vector3(-12, y, 33), 0.9],
		["HzBench_2", "park-bench", 1.7, Vector3(-11, y, 12), PI * 0.5],
		["HzPlan_2", "street-planter", 1.2, Vector3(-8.5, y, 20), 0.0],
		["HzOak_5", "oak-tree-light", 6.0, Vector3(10, y, 11), 0.3],
		["HzBench_3", "park-bench", 1.7, Vector3(28, y, 11), PI],
		["HzPlan_3", "street-planter", 1.2, Vector3(12.5, y, 13), 0.0],
	]
	for f in fill.size():
		var e: Array = fill[f]
		_place_glb(p, e[0], KIT_COZY, e[1], e[3], e[4], e[2],
			e[2], false)

# — SW Park — pond + rocks + gazebo + hedges (H4/H5 နဲ့ ကွင်း) —
func _build_zone_park(z: Node3D) -> void:
	var p := _zone_node(z, "ZonePark")
	var y := 0.04
	# pond water disc (procedural — cheap)
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.30, 0.50, 0.66)
	wm.roughness = 0.15
	var pond := MeshInstance3D.new()
	pond.name = "PondWater"
	var pm := CylinderMesh.new()
	pm.top_radius = 5.0
	pm.bottom_radius = 5.0
	pm.height = 0.08
	pond.mesh = pm
	pond.position = Vector3(-30, 0.03, 30)
	pond.material_override = wm
	pond.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.add_child(pond)
	_place_glb(p, "Rock_0", KIT_FAN, "rock-large",
		Vector3(-34.6, y, 26.4), 0.4, 4.2, 3.9, false)
	_place_glb(p, "Rock_1", KIT_FAN, "rock-large",
		Vector3(-26.2, y, 33.8), 2.4, 4.2, 3.9, false)
	_place_glb(p, "Rock_2", KIT_FAN, "rock-large",
		Vector3(-25.6, y, 26.2), 4.2, 4.2, 3.9, false)
	_build_gazebo(p, Vector3(-22, 0, 33))
	_place_glb(p, "Tree_P0", KIT_SUB, "tree-small",
		Vector3(-36, y, 31), 0.0, 1.6, 1.9, false)
	_place_glb(p, "Tree_P1", KIT_SUB, "tree-small",
		Vector3(-26, y, 22.6), 0.0, 1.6, 1.9, false)
	_place_glb(p, "Tree_P2", KIT_SUB, "tree-small",
		Vector3(-35, y, 35), 0.0, 1.6, 1.9, false)
	for hp in [[-33.5, 24.6], [-30.8, 24.4], [-28.1, 24.2], [-35.8, 25.4]]:
		_place_glb(p, "Hedge_P_%d" % int(hp[0] * 10.0), KIT_FAN, "hedge",
			Vector3(hp[0], y, hp[1]), PI * 0.5, 1.2, 4.2, false)
	_place_glb(p, "Lantern_Pk0", KIT_FAN, "lantern",
		Vector3(-24.4, y, 29.8), 0.0, 0.65, 0.67, false)
	_place_glb(p, "Lantern_Pk1", KIT_FAN, "lantern",
		Vector3(-29.8, y, 24.2), 0.0, 0.65, 0.67, false)

# — gazebo procedural — base + posts ×4 + cone roof (cheap mesh) —
func _build_gazebo(parent: Node3D, pos: Vector3) -> void:
	var gz := Node3D.new()
	gz.name = "Gazebo"
	gz.position = pos
	parent.add_child(gz)
	var m: Material = _mat["b0"]
	var base := MeshInstance3D.new()
	base.name = "GzBase"
	var bm := CylinderMesh.new()
	bm.top_radius = 2.2
	bm.bottom_radius = 2.3
	bm.height = 0.25
	base.mesh = bm
	base.position = Vector3(0, 0.16, 0)
	base.material_override = m
	base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gz.add_child(base)
	for gp in [[1.7, 1.7], [-1.7, 1.7], [1.7, -1.7], [-1.7, -1.7]]:
		var post := MeshInstance3D.new()
		post.name = "GzPost_%d_%d" % [int(gp[0] * 10.0), int(gp[1] * 10.0)]
		var pm2 := CylinderMesh.new()
		pm2.top_radius = 0.09
		pm2.bottom_radius = 0.11
		pm2.height = 2.3
		post.mesh = pm2
		post.position = Vector3(gp[0], 1.4, gp[1])
		post.material_override = m
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gz.add_child(post)
	var roof := MeshInstance3D.new()
	roof.name = "GzRoof"
	var rm := CylinderMesh.new()
	rm.top_radius = 0.15
	rm.bottom_radius = 2.7
	rm.height = 1.1
	roof.mesh = rm
	roof.position = Vector3(0, 3.1, 0)
	roof.material_override = m
	roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gz.add_child(roof)

# — Bus stop (WIn လမ်း တောင်ဘက် — procedural shelter + bench) —
func _build_zone_bus(z: Node3D) -> void:
	var p := _zone_node(z, "ZoneBus")
	var m: Material = _mat["b0"]
	var st := Node3D.new()
	st.name = "BusStop"
	st.position = Vector3(-54, 0, 28)
	p.add_child(st)
	var roof := MeshInstance3D.new()
	roof.name = "BusRoof"
	var rm2 := BoxMesh.new()
	rm2.size = Vector3(4.2, 0.14, 1.9)
	roof.mesh = rm2
	roof.position = Vector3(0, 2.55, 0)
	roof.material_override = m
	roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	st.add_child(roof)
	for bp in [-1.9, 1.9]:
		var post := MeshInstance3D.new()
		post.name = "BusPost_%d" % int(bp * 10.0)
		var pm3 := CylinderMesh.new()
		pm3.top_radius = 0.08
		pm3.bottom_radius = 0.08
		pm3.height = 2.5
		post.mesh = pm3
		post.position = Vector3(bp, 1.28, 0.8)
		post.material_override = m
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		st.add_child(post)
	var back := MeshInstance3D.new()
	back.name = "BusBack"
	var bm2 := BoxMesh.new()
	bm2.size = Vector3(4.0, 1.4, 0.08)
	back.mesh = bm2
	back.position = Vector3(0, 1.5, 0.85)
	back.material_override = m
	back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	st.add_child(back)
	_place_glb(p, "Bench_B", KIT_FAN, "stall-bench",
		Vector3(-54, 0.055, 27.6), 0.0, 0.8, 2.8, false)

# ================= v51.4 — Town 1 perimeter wall (dead — v52 အစားထိုး) =================

# v51.1 — GLB အစားထိုး building/prop အရေအတွက် (runner + log)
func cozy_glb_count() -> int:
	var n := 0
	var stack: Array[Node] = [self]
	while stack.size() > 0:
		var nd: Node = stack.pop_back()
		# v53 — meta အခြေခံ (place_glb node အားလုံး tris meta ပါ)
		if nd is Node3D and nd.has_meta("tris"):
			n += 1
		for c in nd.get_children():
			stack.append(c)
	return n

# ================= hex plaza + fences (v54_D Phase D) =================
# West Entry hex tile plaza — procedural hex (CylinderMesh 6-sided ·
#	24 tris/tile — GLB tile ×64 ရှောင် — kit tile real 11.6k!) ·
#	2-tone MultiMesh (draw call ×2) + grass-hex GLB accent ×2 (plaza
#	ထောင့် display) + picket-fence SW garden နားခြေ ×5 —
func _build_hex_plaza(z: Node3D) -> void:
	var p := _zone_node(z, "ZoneHex")
	var hex := CylinderMesh.new()
	hex.top_radius = 0.82
	hex.bottom_radius = 0.82
	hex.height = 0.09
	hex.radial_segments = 6
	hex.rings = 0
	var cols := [Color(0.85, 0.78, 0.64), Color(0.76, 0.65, 0.49)]
	for ci in 2:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = cols[ci]
		mat.roughness = 0.95
		hex.material = mat
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = hex
		var count := 36
		mm.instance_count = count
		var rng := RandomNumberGenerator.new()
		rng.seed = 777 + ci
		var idx := 0
		for row in 9:
			for col in 4:
				var lx := -71.2 + col * 2.3 \
					+ (0.0 if row % 2 == 0 else 1.15)
				var lz := 13.5 + row * 1.55
				var s: float = rng.randf_range(0.94, 1.05)
				mm.set_instance_transform(idx, Transform3D(
					Basis(Vector3.UP, rng.randf_range(0.0, TAU))
						.scaled(Vector3.ONE * s),
					Vector3(lx, 0.055, lz)))
				idx += 1
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Hex_Pave_%d" % ci
		mmi.multimesh = mm
		mmi.set_meta("tris", count * 24)
		p.add_child(mmi)
	# kit ရဲ့ အစစ် — Grass Hex Tile accent ×2 —
	_place_glb(p, "GrassHex0", KIT_COZY, "hex-tile-grass",
		Vector3(-53.5, 0.05, 15.0), 0.4, 4.4, 4.4, false)
	_place_glb(p, "GrassHex1", KIT_COZY, "hex-tile-grass",
		Vector3(-53.5, 0.05, 25.0), 2.1, 4.4, 4.4, false)

func _build_fences(z: Node3D) -> void:
	var p := _zone_node(z, "ZoneFence")
	for fi in 5:
		var fx := -30.5 - fi * 3.25
		var fz := 23.7
		var yaw := 0.0
		if fi >= 3:
			fx = -40.3
			fz = 26.5 + (fi - 3) * 3.25
			yaw = PI * 0.5
		_place_glb(p, "Pf_%d" % fi, KIT_COZY, "picket-fence",
			Vector3(fx, 0.04, fz), yaw, 3.2, 0.45, false)

# ================= lawn (v54_E Phase E) =================
# Reference map (Town 1 Cozy Plaza) မြေပုံစံ — quadrant plots ×4
# mottled lawn overlay (grass_mottle tileable · tri 2 ×4) + yard
# paths ×8 (pale tint dirt — အိမ်တွေကနေ အတွင်းဘက်) + soil beds ×6
# (dark tint) — အားလုံး coll=false · texture သက်သာ —
func _build_zone_lawn(z: Node3D) -> void:
	var p := _zone_node(z, "ZoneLawn")
	var mo := _std_tex("res://assets/textures/ground/grass_mottle.png",
		3.0)   # 35m ပေါ် tile ×3 — world triplanar
	var q := [Vector2(-22.5, -22.5), Vector2(22.5, -22.5),
		Vector2(-22.5, 22.5), Vector2(22.5, 22.5)]
	for qi in q.size():
		_slab(p, "Mo_%d" % qi, q[qi].x, q[qi].y, 35.0, 35.0, 0.045,
			mo, false)
	var yd := [Vector2(-28, -23), Vector2(-32, -28.5), Vector2(28, -23),
		Vector2(30.5, -28.5), Vector2(-19, 26), Vector2(-32.5, 25),
		Vector2(33, 25.5), Vector2(19, 26.5)]
	var pm := _std_tex("res://assets/textures/ground/dirt_path.png", 0.35)
	pm.albedo_color = Color(1.1, 1.04, 0.92)   # pale tan — map လို
	for yi in yd.size():
		_slab(p, "Yp_%d" % yi, yd[yi].x, yd[yi].y, 1.8, 6.0, 0.06,
			pm, false)
	var gd := [Vector2(-36, -12), Vector2(-12, -37), Vector2(36, -12),
		Vector2(12, -37), Vector2(-14, 38), Vector2(14, 38)]
	var sm := _std_tex("res://assets/textures/ground/dirt_path.png", 0.3)
	sm.albedo_color = Color(0.62, 0.48, 0.36)   # မြေဆီလွှာ အညိုရင့်
	for gi in gd.size():
		_slab(p, "Gd_%d" % gi, gd[gi].x, gd[gi].y, 1.8, 3.0, 0.055,
			sm, false)

# ================= hills + paths (v54_C Phase C) =================
# မြို့ပြင် rolling hills — procedural indexed ArrayMesh + smooth
# normals + world-triplanar grass texture + HeightMapShape3D —
# city blocks (block ±120 ±11 → r≤185) ရှောင် — hills ring 190..280 ·
# edge fade 280..299 · terrain ±300
func _hill_h(x: float, z: float) -> float:
	var r := sqrt(x * x + z * z)
	var ramp: float = smoothstep(190.0, 280.0, r)
	var edge: float = 1.0 - smoothstep(280.0, 299.0, r)
	# v54_C.3 — corner-only — N/S/E/W axis (signs/t2/t3 roads/river
	#	လမ်းကြောင်း) flat ထား — hills မြောက်-အရှေ့ စသည့် ဒိုင်အံǥလ် ၄ ပိုင်း
	#	မှာသာ —
	var corner: float = smoothstep(90.0, 130.0,
		minf(absf(x), absf(z)))
	var f: float = ramp * edge * corner
	if f <= 0.0:
		return 0.03
	var h := 3.4 * sin(x * 0.021 + 1.7) * cos(z * 0.017 + 0.6) \
		+ 2.2 * sin(x * 0.043 + 0.3) * sin(z * 0.031 + 2.2) \
		+ 1.6 * cos(x * 0.057 - 1.1) * cos(z * 0.049 - 0.4)
	return maxf(0.03, 0.03 + f * (h + 2.6) * 0.95)

func _build_hills(z: Node3D) -> void:
	var p := _zone_node(z, "ZoneHills")
	var n := 80
	var big := 600.0
	var step := big / n
	var x0 := -big * 0.5
	var z0 := -big * 0.5
	var pts := PackedVector3Array()
	var nrm := PackedVector3Array()
	var idx := PackedInt32Array()
	for zi in n + 1:
		for xi in n + 1:
			var wx := x0 + xi * step
			var wz := z0 + zi * step
			pts.append(Vector3(wx, _hill_h(wx, wz), wz))
			var e := 1.6
			var dhx := _hill_h(wx + e, wz) - _hill_h(wx - e, wz)
			var dhz := _hill_h(wx, wz + e) - _hill_h(wx, wz - e)
			nrm.append(Vector3(-dhx, 2.0 * e, -dhz).normalized())
	for zi in n:
		for xi in n:
			var a := zi * (n + 1) + xi
			idx.append_array([a, a + n + 1, a + 1,
				a + 1, a + n + 1, a + n + 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pts
	arr[Mesh.ARRAY_NORMAL] = nrm
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.name = "HillMesh"
	mi.mesh = mesh
	mi.material_override = _mat["terrain"]   # v55 — painted terrain
	mi.set_meta("tris", n * n * 2)
	var body := StaticBody3D.new()
	body.name = "HillBody"
	# v54_C.2 — HeightMapShape3D → trimesh (HeightMap က VehicleWheel
	#	raycast နဲ့ မဆက် — Godot quirk — drive tests ပျက်ခဲ့) —
	var cs := CollisionShape3D.new()
	var tri := ConcavePolygonShape3D.new()
	tri.set_faces(mesh.get_faces())
	cs.shape = tri
	body.add_child(cs)
	body.position = Vector3.ZERO
	p.add_child(mi)
	p.add_child(body)
	# hill-segment GLB ×2 — တောင်နား accent (real 7.0k tris) —
	for hi in 2:
		var hx := 150.0 if hi == 0 else 125.0
		var hz := 215.0 if hi == 0 else 195.0
		_place_glb(p, "HillSeg%d" % hi, KIT_COZY, "hill-segment",
			Vector3(hx, _hill_h(hx, hz) - 0.15, hz),
			0.7 + hi * 1.9, 9.0, 9.0, false)

# dirt paths ×2 — loop road ကနေ gate/wall အထိ (Phase A dirt texture ·
# _mat["plaza"] ပြန်သုံး) —
func _build_paths(z: Node3D) -> void:
	var p := _zone_node(z, "ZonePaths")
	_slab(p, "PathS", 0, 61.5, 3.2, 25.0, 0.05, _mat["plaza"], false)
	_slab(p, "PathW", -58.5, 20, 25.0, 3.2, 0.05, _mat["plaza"], false)

# ================= scatter (v54_B Phase B) =================
# MultiMesh ground scatter — GLB accent + billboard tuft — density
# မြင့်မားလှစေရန် · draw call အလွန်နည်း (model တစ်ခု = 1 call) —
func _scatter_zones(inner_only: bool) -> Array:
	# [Vector2(x0, z0), Vector2(w, d)] — quadrant plots ×4 (+ outer ring)
	var plots := [
		[Vector2(-40, -40), Vector2(35, 35)],
		[Vector2(5, -40), Vector2(35, 35)],
		[Vector2(-40, 5), Vector2(35, 35)],
		[Vector2(5, 5), Vector2(35, 35)],
	]
	if inner_only:
		return plots
	var outer := [
		[Vector2(-145, -145), Vector2(45, 290)],   # W band
		[Vector2(100, -145), Vector2(45, 290)],    # E band
		[Vector2(-100, -145), Vector2(200, 45)],   # N band
		[Vector2(-100, 100), Vector2(200, 45)],    # S band
	]   # v54_C — hills ring 190+ ရှောင် flat band
	return plots + outer

# c_avoid = Vector3(cx, cz, r) · r_avoid = [Vector2(x0, z0), Vector2(w, d)]
func _scatter_pick(rng: RandomNumberGenerator, zones: Array,
		c_avoid: Array, r_avoid: Array) -> Vector3:
	for _t in 40:
		var zn: Array = zones[rng.randi_range(0, zones.size() - 1)]
		var pos := Vector2(
			zn[0].x + rng.randf() * zn[1].x,
			zn[0].y + rng.randf() * zn[1].y)
		var ok := true
		for c in c_avoid:
			if Vector2(pos.x - c.x, pos.y - c.y).length() < c.z:
				ok = false
				break
		if ok:
			for r in r_avoid:
				if pos.x > r[0].x and pos.x < r[0].x + r[1].x \
						and pos.y > r[0].y and pos.y < r[0].y + r[1].y:
					ok = false
					break
		if ok:
			return Vector3(pos.x, 0.0, pos.y)
	return Vector3.ZERO

func _scatter_glb(p: Node3D, nm: String, model: String, count: int,
		zones: Array, c_avoid: Array, r_avoid: Array, y: float,
		smin: float, smax: float, seed_i: int) -> void:
	var info := _kit_get(KIT_COZY, model)
	if info.is_empty():
		return
	var src: Node3D = info["scene"].instantiate()
	var parts: Array = []
	for mi in src.find_children("*", "MeshInstance3D", true, false):
		parts.append((mi as MeshInstance3D).mesh)
	src.free()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5380 + seed_i * 13
	var pts: Array = []
	for i in count:
		pts.append(_scatter_pick(rng, zones, c_avoid, r_avoid))
	for pi in parts.size():
		if parts[pi] == null:
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = parts[pi]
		mm.instance_count = count
		for i in count:
			var pos: Vector3 = pts[i]
			var s: float = rng.randf_range(smin, smax)
			var b := Basis(Vector3.UP, rng.randf_range(0.0, TAU)) \
				.scaled(Vector3.ONE * s)
			mm.set_instance_transform(i,
				Transform3D(b, Vector3(pos.x, y, pos.z)))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Sc_%s_%d" % [nm, pi]
		mmi.multimesh = mm
		if pi == 0:
			mmi.set_meta("tris", int(info["tris"]) * count)
		p.add_child(mmi)

func _scatter_billboard(p: Node3D, nm: String, tex: Texture2D,
		count: int, zones: Array, c_avoid: Array, r_avoid: Array,
		y: float, size: float, seed_i: int) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	quad.center_offset = Vector3(0.0, size * 0.5, 0.0)   # base မြေနဲ့
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = 0.45
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	mat.roughness = 0.95
	quad.material = mat
	var rng := RandomNumberGenerator.new()
	rng.seed = 9210 + seed_i * 17
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = quad
	mm.instance_count = count
	for i in count:
		var pos: Vector3 = _scatter_pick(rng, zones, c_avoid, r_avoid)
		var s: float = rng.randf_range(0.75, 1.3)
		mm.set_instance_transform(i, Transform3D(
			Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(
				Vector3.ONE * s),
			Vector3(pos.x, y, pos.z)))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Sc_%s" % nm
	mmi.multimesh = mm
	mmi.set_meta("tris", count * 2)
	p.add_child(mmi)

func _build_scatter(z: Node3D) -> void:
	var p := _zone_node(z, "ZoneScatter")
	var y := 0.04
	var plots := _scatter_zones(true)
	var all := _scatter_zones(false)
	# keep-out — အိမ် ×8 · pond · gazebo · fountain —
	var c_av_in := [
		Vector3(-28, -28, 8.5), Vector3(-32, -33.5, 8.5),
		Vector3(28, -28, 9.0), Vector3(30.5, -33, 9.5),
		Vector3(-19, 21, 8.0), Vector3(-32.5, 20, 9.5),
		Vector3(33, 20.5, 9.5), Vector3(19, 21.5, 8.5),
		Vector3(-30, 30, 8.5), Vector3(-22, 33, 5.5),
		Vector3(0, 0, 22.0),
	]
	var c_av_out := [
		Vector3(0, 0, 100.0),   # မြို့ + wall band
	]
	var r_av_in := [
		[Vector2(16, 28), Vector2(24, 12)],    # SE market pad
		[Vector2(-40, -15), Vector2(25, 30)],  # W plaza pad
		[Vector2(-36, 24), Vector2(14, 12)],   # SW pond/gazebo band
	]
	var r_av_out: Array = []
	# grab3d real tris ≈ 3.6× probe undercount — accent နည်းနည်း
	# သာ (density = billboard tufts က ဆောင်) —
	_scatter_glb(p, "Bush", "bush", 1, plots, c_av_in, r_av_in,
		y, 0.8, 1.2, 1)
	_scatter_glb(p, "Stump", "tree-stump", 4, all, c_av_out, r_av_out,
		0.0, 0.8, 1.2, 3)
	_scatter_glb(p, "Log", "fallen-log", 2, all, c_av_out, r_av_out,
		0.0, 0.9, 1.2, 4)
	_scatter_glb(p, "Hay", "hay-bale", 1, all, c_av_out, r_av_out,
		0.0, 0.9, 1.1, 5)
	_scatter_glb(p, "Sunf", "sunflower", 3, plots, c_av_in, r_av_in,
		y, 0.9, 1.2, 6)
	var bill_av := c_av_in + c_av_out
	_scatter_billboard(p, "TuftGrass", load(
		"res://assets/textures/ground/tuft_grass.png"),
		340, all, bill_av, r_av_in, 0.02, 0.9, 7)
	_scatter_billboard(p, "TuftFlower", load(
		"res://assets/textures/ground/tuft_flower.png"),
		180, all, bill_av, r_av_in, 0.02, 0.45, 8)

# ================= materials =================
# v54_A — Phase A — tileable ground texture (world triplanar — slab
#	အရွယ် မတူလည်း world-scale တစ်သမတ်တည်း · tri 0 တိုး) —
func _std_tex(path: String, tscale: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1, 1, 1)
	m.albedo_texture = load(path)
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * tscale
	# texture_repeat default = true — repeat ဖြစ်ပြီးသား
	m.roughness = 0.95
	return m

# ================= terrain paint material (v55) =================
# terrain_cozy.gdshader — paint_map (R=sand · G=road · B=forest · A=dry)
# + rock/path/noise/detail textures — HillMesh + InnerGrass + OuterGrass
# ၃ ခုပေါ် — မြေပြင် painted island style (texture အစား shader paint) —
func _make_terrain_material() -> void:
	var sh := load("res://shaders/terrain_cozy.gdshader") as Shader
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("paint_map",
		load("res://assets/textures/ground/paint_map.png"))
	m.set_shader_parameter("rock_tex",
		load("res://assets/textures/ground/rock_tex.png"))
	m.set_shader_parameter("path_tex",
		load("res://assets/textures/ground/path_tex.png"))
	m.set_shader_parameter("noise_tex",
		load("res://assets/textures/ground/noise_tex.png"))
	m.set_shader_parameter("detail_tex",
		load("res://assets/textures/ground/detail_tex.png"))
	m.set_shader_parameter("island_size", 600.0)
	_mat["terrain"] = m

func _make_materials() -> void:
	_mat["grass"] = _std_tex(
		"res://assets/textures/ground/grass_base.png",
		0.071)   # tile 14m
	_mat["park"] = _std_tex(
		"res://assets/textures/ground/grass_base.png", 0.071)
	_mat["asphalt"] = _std_tex(
		"res://assets/textures/ground/road_asphalt.png",
		0.167)   # tile 6m
	_mat["lot"] = _std_tex(
		"res://assets/textures/ground/road_asphalt.png", 0.167)
	_mat["side"] = _std(SIDEWALK)
	_mat["plaza"] = _std_tex(
		"res://assets/textures/ground/dirt_path.png",
		0.2)   # tile 5m — cozy dirt plaza
	_mat["paint"] = _std(PAINT)
	_mat["paint_a"] = _std(Color(0.95, 0.95, 0.9, 0.32), true)
	_mat["trunk"] = _std(Color(0.35, 0.24, 0.16))
	_mat["leaf"] = _std(Color(0.30, 0.50, 0.24))
	_mat["leaf2"] = _std(Color(0.40, 0.58, 0.28))
	_mat["pole"] = _std(Color(0.42, 0.44, 0.46))
	_mat["lamp"] = _std(Color(1.0, 0.95, 0.8))
	_mat["lamp"].emission_enabled = true
	_mat["lamp"].emission = Color(1.0, 0.9, 0.65)
	_mat["lamp"].emission_energy_multiplier = 0.6
	_mat["bench"] = _std(Color(0.45, 0.32, 0.22))
	_mat["water"] = _std(Color(0.30, 0.55, 0.70))
	_mat["fount"] = _std(Color(0.66, 0.64, 0.60))
	_mat["sign_pole"] = _std(Color(0.75, 0.75, 0.75))
	_mat["sign_blue"] = _std(PAINT_BLUE)
	# v51.1 — GLB fallback box (kit ဖိုင် မတွေ့ပါက သာ)
	_mat["b0"] = _std(Color(0.55, 0.55, 0.57).darkened(0.08))

var _kit: Dictionary = {}   # kit model cache — name → {scene, aabb, tris}

func _std(c: Color, trans: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.95
	if trans:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

# ================= helpers =================
# ပြားချပ် (slab) — top = မျက်နှာပြင် အမြင့်၊ အထူ 0.1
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

# အဆောက်အအုံ placeholder — BoxMesh + collider (Kenney kit နေရာချလို့ ရဲ့ block node အတွင်း)
func _bldg(parent: Node3D, nm: String, x: float, z: float, w: float, h: float,
		d: float, mat: Material) -> Node3D:
	var g := Node3D.new()
	g.name = nm
	parent.add_child(g)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, h, d)
	mi.mesh = bm
	mi.position = Vector3(x, h * 0.5, z)
	mi.material_override = mat
	g.add_child(mi)
	# roof box — အရောင် ပိုမည်း
	var roof := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(w - 1.5, 0.6, d - 1.5)
	roof.mesh = rm
	roof.position = Vector3(x, h + 0.3, z)
	roof.material_override = _std((mat as StandardMaterial3D).albedo_color.darkened(0.35))
	g.add_child(roof)
	return g

# ================= v51.1 — Kenney kit GLB helpers =================
# kit model cache — AABB/tris တစ်ခါ တိုင်းပြီး ပြန်သုံး (mesh sharing)
func _kit_get(kit_dir: String, model: String) -> Dictionary:
	var key := kit_dir + model
	if _kit.has(key):
		return _kit[key]
	var out := {}
	var ps := load(kit_dir + model + ".glb") as PackedScene
	if ps != null:
		var inst: Node3D = ps.instantiate()
		# v52.1 — merged AABB + tris (multi-mesh GLB အတွက်)
		var aabb := AABB()
		var first := true
		var tris := 0
		for mi in inst.find_children("*", "MeshInstance3D", true, false):
			var xf := Transform3D.IDENTITY
			var n: Node = mi
			while n != null and n is Node3D and n != inst:
				xf = (n as Node3D).transform * xf
				n = n.get_parent()
			var mesh: Mesh = (mi as MeshInstance3D).mesh
			if mesh == null:
				continue
			var wa: AABB = xf * mesh.get_aabb()
			aabb = wa if first else aabb.merge(wa)
			first = false
			tris += int(mesh.get_faces().size() / 3)
		if not first:
			out["scene"] = ps
			out["aabb"] = aabb
			out["tris"] = tris
		inst.free()
	_kit[key] = out
	return out

# GLB building/prop နေရာချ — AABB အတိုင်း scale + center align + base y0 +
# collider box (AABB × scale · props များ coll=false — decor) — footprint meta
# (runner clearance စစ်ရန်)
func _place_glb(parent: Node3D, nm: String, kit_dir: String, model: String,
		pos: Vector3, yaw: float, target_w: float, target_d: float,
		coll: bool = true) -> Node3D:
	var info := _kit_get(kit_dir, model)
	if info.is_empty():
		return null
	var aabb: AABB = info["aabb"]
	var s := minf(target_w / maxf(aabb.size.x, 0.01),
		target_d / maxf(aabb.size.z, 0.01))
	var g := Node3D.new()
	g.name = nm
	parent.add_child(g)
	g.position = pos
	g.rotation.y = yaw
	var inst: Node3D = (info["scene"] as PackedScene).instantiate()
	inst.scale = Vector3(s, s, s)
	# AABB center ကို g origin ပေါ် တင် + base y0
	inst.position = Vector3(
		-(aabb.position.x + aabb.size.x * 0.5) * s, -aabb.position.y * s,
		-(aabb.position.z + aabb.size.z * 0.5) * s)
	g.add_child(inst)
	for gi in inst.find_children("*", "GeometryInstance3D", true, false):
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # mobile စည်းမျဉ်း
	var sz := aabb.size * s
	if coll:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = sz
		cs.shape = sh
		cs.position = Vector3(0, sz.y * 0.5, 0)
		sb.add_child(cs)
		g.add_child(sb)
		g.set_meta("has_coll", true)
	g.set_meta("footprint", Vector2(sz.x, sz.z))
	g.set_meta("model", kit_dir + model)
	g.set_meta("tris", int(info["tris"]))
	return g

# building ရှေ့က အနီးဆုံး လမ်းဘက် မျက်နှာမူ (front = +Z; FRONT_FLIP လှည့်)
func _face_road_yaw(bx: float, bz: float, cx: float, cz: float) -> float:
	var cands := [
		[bx - 40.0 - cx, -PI * 0.5, absf(cx - (bx - 40.0))],   # west လမ်း
		[bx + 40.0 - cx, PI * 0.5, absf((bx + 40.0) - cx)],    # east လမ်း
		[bz - 40.0 - cz, PI, absf(cz - (bz - 40.0))],          # north လမ်း
		[bz + 40.0 - cz, 0.0, absf((bz + 40.0) - cz)],         # south လမ်း
	]
	var best: Array = cands[0]
	for c in cands:
		if float(c[2]) < float(best[2]):
			best = c
	return float(best[1]) + FRONT_FLIP

func _tree(parent: Node3D, x: float, z: float, s: float = 1.0) -> void:
	var g := Node3D.new()
	g.name = "Tree"
	parent.add_child(g)
	g.position = Vector3(x, 0, z)
	g.scale = Vector3(s, s, s)
	var tr := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.13
	cm.bottom_radius = 0.17
	cm.height = 1.3
	tr.mesh = cm
	tr.position = Vector3(0, 0.65, 0)
	tr.material_override = _mat["trunk"]
	g.add_child(tr)
	for c in [[Vector3(0, 1.7, 0), 0.95, "leaf"], [Vector3(0.45, 1.4, 0.3), 0.6, "leaf2"],
			[Vector3(-0.4, 1.5, -0.25), 0.55, "leaf2"]]:
		var b := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = c[1]
		sm.height = c[1] * 1.8
		b.mesh = sm
		b.position = c[0]
		b.material_override = _mat[c[2]]
		g.add_child(b)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = 0.18
	sh.height = 2.0
	cs.shape = sh
	cs.position = Vector3(0, 1.0, 0)
	sb.add_child(cs)
	g.add_child(sb)

func _bench(parent: Node3D, x: float, z: float, yaw: float) -> void:
	var g := Node3D.new()
	g.name = "Bench"
	parent.add_child(g)
	g.position = Vector3(x, 0, z)
	g.rotation.y = yaw
	for it in [[Vector3(0, 0.45, 0), Vector3(1.7, 0.08, 0.5)],
			[Vector3(0, 0.72, -0.22), Vector3(1.7, 0.5, 0.07)],
			[Vector3(-0.7, 0.22, 0), Vector3(0.1, 0.44, 0.45)],
			[Vector3(0.7, 0.22, 0), Vector3(0.1, 0.44, 0.45)]]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = it[1]
		mi.mesh = bm
		mi.position = it[0]
		mi.material_override = _mat["bench"]
		g.add_child(mi)

func _lamp(parent: Node3D, x: float, z: float) -> void:
	var g := Node3D.new()
	g.name = "Lamp"
	parent.add_child(g)
	g.position = Vector3(x, 0, z)
	var p := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.06
	cm.bottom_radius = 0.09
	cm.height = 3.4
	p.mesh = cm
	p.position = Vector3(0, 1.7, 0)
	p.material_override = _mat["pole"]
	g.add_child(p)
	var h := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.16
	sm.height = 0.32
	h.mesh = sm
	h.position = Vector3(0, 3.5, 0)
	h.material_override = _mat["lamp"]
	g.add_child(h)

# ================= ground =================
func _build_ground() -> void:
	# v51.0 — Phase 5.0 — ground 2800×2800 ကို van_world.gd (VanWorld node)
	# မှ တည်ဆောက်ပြီ — မြို့သုံးမြို့လုံးဝ ဆံ့ + ဒီနေရာမှာ ထပ်ဆောက်လျှင်
	# ground နှစ်ခု ထပ်နေ (z-fight) သဖြင့် no-op ထားသည်
	pass

# ================= roads =================
func _build_roads() -> void:
	var roads := Node3D.new()
	roads.name = "Roads"
	add_child(roads)
	# E-W လမ်းများ (x တလျှောက်)
	for i in range(GRID.size()):
		_slab(roads, "RoadEW%d" % i, 0, GRID[i], HALF * 2 + 20, ROAD_W, TOP_EW, _mat["asphalt"], true)
	# N-S လမ်းများ (z တလျှောက်) — ၅ mm အမြင့် ကွာ (z-fight ရှောင်)
	for i in range(GRID.size()):
		_slab(roads, "RoadNS%d" % i, GRID[i], 0, ROAD_W, HALF * 2 + 20, TOP_NS, _mat["asphalt"], true)
	# center dash များ — MultiMesh (၁ draw call)
	var dash := MultiMesh.new()
	dash.transform_format = MultiMesh.TRANSFORM_3D
	var qm := QuadMesh.new()
	qm.size = Vector2(2.2, 0.18)
	dash.mesh = qm
	var xs: Array[Transform3D] = []
	for gx in GRID:   # N-S လမ်း — z တလျှောက် (dash အရှည် z အတိုင်း)
		var z := -HALF
		while z < HALF:
			var skip := false
			for g in GRID:
				if absf(z - g) < 11.0:
					skip = true
					break
			if not skip:
				# center line — ၂ ကြောင်း ကွာ
				xs.append(Transform3D(Basis.from_euler(Vector3(-PI * 0.5, PI * 0.5, 0)), Vector3(gx - 2.6, TOP_NS + 0.015, z)))
				xs.append(Transform3D(Basis.from_euler(Vector3(-PI * 0.5, PI * 0.5, 0)), Vector3(gx + 2.6, TOP_NS + 0.015, z)))
			z += 4.5
	for gz in GRID:   # E-W လမ်း — x တလျှောက် (dash အရှည် x အတိုင်း)
		var x := -HALF
		while x < HALF:
			var skip2 := false
			for g2 in GRID:
				if absf(x - g2) < 11.0:
					skip2 = true
					break
			if not skip2:
				xs.append(Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)), Vector3(x, TOP_EW + 0.015, gz - 2.6)))
				xs.append(Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)), Vector3(x, TOP_EW + 0.015, gz + 2.6)))
			x += 4.5
	dash.instance_count = xs.size()
	for i in range(xs.size()):
		dash.set_instance_transform(i, xs[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "RoadDashes"
	mmi.multimesh = dash
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	roads.add_child(mmi)
	# zebra crossing — ဗဟို လမ်းဆုံ (0,0) သာ (Mobile အတွက် လျှော့)
	var zeb := MultiMesh.new()
	zeb.transform_format = MultiMesh.TRANSFORM_3D
	var zq := QuadMesh.new()
	zq.size = Vector2(0.7, 3.4)
	zeb.mesh = zq
	var zs: Array[Transform3D] = []
	for k in range(7):
		var o := -7.5 + k * 2.5
		# N-S လမ်း တားမြစ်ကြောင်း (z = ±10.5)
		zs.append(Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)), Vector3(o, TOP_NS + 0.016, 10.5)))
		zs.append(Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)), Vector3(o, TOP_NS + 0.016, -10.5)))
		# E-W လမ်း တားမြစ်ကြောင်း (x = ±10.5)
		zs.append(Transform3D(Basis.from_euler(Vector3(-PI * 0.5, PI * 0.5, 0)), Vector3(10.5, TOP_EW + 0.016, o)))
		zs.append(Transform3D(Basis.from_euler(Vector3(-PI * 0.5, PI * 0.5, 0)), Vector3(-10.5, TOP_EW + 0.016, o)))
	zeb.instance_count = zs.size()
	for i in range(zs.size()):
		zeb.set_instance_transform(i, zs[i])
	var zmi := MultiMeshInstance3D.new()
	zmi.name = "ZebraCross"
	zmi.multimesh = zeb
	zmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	roads.add_child(zmi)

# ================= sidewalks =================
func _build_sidewalks() -> void:
	var sw := Node3D.new()
	sw.name = "Sidewalks"
	add_child(sw)
	var off := ROAD_W * 0.5 + 1.5
	for gx in GRID:   # N-S လမ်း နစ်ဘက်
		var z := -HALF
		while z < HALF:
			var skip := false
			for g in GRID:
				if z > g - 12.0 and z < g + 12.0:
					skip = true
			if not skip:
				var seg_len := 24.0
				var end_z: float = minf(z + seg_len, HALF)
				for g2 in GRID:
					if z < g2 + 12.0 and end_z > g2 - 12.0:
						end_z = g2 - 12.0
				if end_z > z:
					_slab(sw, "SwN%d_%d" % [int(gx), int(z)], gx - off, z + (end_z - z) * 0.5, 3.0, end_z - z, SIDE_TOP, _mat["side"], false)
					_slab(sw, "SwS%d_%d" % [int(gx), int(z)], gx + off, z + (end_z - z) * 0.5, 3.0, end_z - z, SIDE_TOP, _mat["side"], false)
					z = end_z
			z += 0.01
	for gz in GRID:   # E-W လမ်း နစ်ဘက်
		var x := -HALF
		while x < HALF:
			var skip2 := false
			for g in GRID:
				if x > g - 12.0 and x < g + 12.0:
					skip2 = true
			if not skip2:
				var seg_len := 24.0
				var end_x: float = minf(x + seg_len, HALF)
				for g2 in GRID:
					if x < g2 + 12.0 and end_x > g2 - 12.0:
						end_x = g2 - 12.0
				if end_x > x:
					_slab(sw, "SwW%d_%d" % [int(gz), int(x)], x + (end_x - x) * 0.5, gz - off, end_x - x, 3.0, SIDE_TOP, _mat["side"], false)
					_slab(sw, "SwE%d_%d" % [int(gz), int(x)], x + (end_x - x) * 0.5, gz + off, end_x - x, 3.0, SIDE_TOP, _mat["side"], false)
					x = end_x
			x += 0.01

# ================= blocks (buildings) — v51.1 Cozy GLB =================
func _build_blocks() -> void:
	var blds := Node3D.new()
	blds.name = "Buildings"
	add_child(blds)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261207
	for bx in BLOCK:
		for bz in BLOCK:
			# special blocks — park / plaza သီးသန့်
			if (bx == -40 and bz == -40) or (bx == 120 and bz == -40):
				continue
			var block := Node3D.new()
			block.name = "Block_%d_%d" % [int(bx), int(bz)]
			blds.add_child(block)
			var is_shop := SHOP_BLOCKS.has(Vector2(bx, bz))
			var pool: Array = POOL_SHOP if is_shop else POOL_HOUSE
			var kit := KIT_COM if is_shop else KIT_SUB
			# v51.1 — corner grid placement (±11) — block တစ်ခု 2-3 လုံး —
			# footprint 15..17 · grow 1.5 — လမ်း ±10 / spot r15 clearance အာမခံ
			var corners := [Vector2(-11, -11), Vector2(11, -11),
				Vector2(-11, 11), Vector2(11, 11)]
			var order := [0, 1, 2, 3]
			for si in range(3, 0, -1):
				var j := rng.randi_range(0, si)
				var tmp3: int = order[si]
				order[si] = order[j]
				order[j] = tmp3
			var n := rng.randi_range(2, 3)
			var placed: Array[Rect2] = []
			for k in range(n):
				var c2: Vector2 = corners[order[k]]
				var w := rng.randf_range(15.0, 17.0)
				var d := rng.randf_range(15.0, 17.0)
				var cx: float = float(bx) + c2.x
				var cz: float = float(bz) + c2.y
				var r := Rect2(cx - w * 0.5, cz - d * 0.5, w, d)
				var ok := true
				for pr in placed:
					if pr.intersects(r.grow(1.5)):
						ok = false
						break
				if not ok:
					continue
				placed.append(r)
				var model: String = pool[rng.randi_range(0, pool.size() - 1)]
				var yaw := _face_road_yaw(bx, bz, cx, cz)
				var g := _place_glb(block, "BldgGLB_%d" % k, kit, model,
					Vector3(cx, 0, cz), yaw, w, d)
				if g == null:
					# GLB မတွေ့ — placeholder box fallback
					var bg := _bldg(block, "Bldg_%d" % k, cx, cz, w, 12.0, d,
						_mat["b0"])
					bg.set_meta("footprint", Vector2(w, d))
					bg.set_meta("fallback", true)

# ================= park block =================
func _build_park() -> void:
	var park := Node3D.new()
	park.name = "ParkBlock"
	park.position = Vector3(-40, 0, -40)
	add_child(park)
	_slab(park, "Lawn", 0, 0, 64, 64, 0.06, _mat["park"], false)
	_slab(park, "PathNS", 0, 0, 3, 64, 0.08, _mat["plaza"], false)
	_slab(park, "PathEW", 0, 0, 64, 3, 0.081, _mat["plaza"], false)
	if CLEAN_TOWN:
		return   # v51.4 — lawn/path slabs သာ — trees/bench/fence ခဏဖျောက်
	for t in [[-22, -22, 1.2], [22, -22, 1.0], [-22, 22, 1.0], [22, 22, 1.2],
			[-10, -12, 0.9], [12, -8, 1.1], [-14, 14, 1.0], [10, 18, 0.95], [0, -26, 1.0]]:
		_tree(park, t[0], t[1], t[2])
	_bench(park, -4.0, 8.0, PI * 0.5)
	_bench(park, 4.0, -8.0, -PI * 0.5)
	_bench(park, 8.0, 4.0, PI)
	# v51.1 — wooden fence ring (lawn အနား ±30 — path ဝင်ပေါက် gap ±6) —
	# decor only (collision မပါ — Spot_Park r15 / ကားလမ်းကြောင်း မပိတ်ရ)
	var fi := 0
	var sides := [
		[Vector3(0, 0, -30.0), 0.0], [Vector3(0, 0, 30.0), 0.0],
		[Vector3(-30.0, 0, 0), PI * 0.5], [Vector3(30.0, 0, 0), PI * 0.5],
	]
	for side in sides:
		var v := -30.0
		while v < 30.0:
			if v > -6.0 and v < 6.0:
				v = 6.0   # path gap ကျော်
				continue
			var seg_len := minf(2.4, 30.0 - v)
			var base: Vector3 = side[0]
			var pos: Vector3
			if float(side[1]) == 0.0:
				pos = Vector3(v + seg_len * 0.5, 0, base.z)
			else:
				pos = Vector3(base.x, 0, v + seg_len * 0.5)
			_place_glb(park, "Fence_%d" % fi, KIT_SUB, "fence", pos,
				float(side[1]), seg_len, 2.4, false)
			fi += 1
			v += 2.4
	# v51.1 — planter ×4 (ထောင့်များ အတွင်းဘက်)
	for pi2 in [[-26, -26], [26, -26], [-26, 26], [26, 26]].size():
		var pc: Array = [[-26, -26], [26, -26], [-26, 26], [26, 26]][pi2]
		_place_glb(park, "PlanterP_%d" % pi2, KIT_SUB, "planter",
			Vector3(pc[0], 0, pc[1]), 0.0, 1.6, 1.6, false)

# ================= plaza block =================
func _build_plaza() -> void:
	var pl := Node3D.new()
	pl.name = "PlazaBlock"
	pl.position = Vector3(120, 0, -40)
	add_child(pl)
	_slab(pl, "Pave", 0, 0, 64, 64, 0.07, _mat["plaza"], false)
	if CLEAN_TOWN:
		return   # v51.4 — pave slab သာ — fountain/stalls ခဏဖျောက်
	# ရေပန်း — v51.1 Kenney fountain-round GLB (6m × 0.84m) + ရေ disc + collider
	var fg := _place_glb(pl, "FountainGLB", KIT_FAN, "fountain-round",
		Vector3(0, 0, 0), 0.0, 6.0, 6.0)
	if fg == null:
		# fallback — procedural bowl
		var f := MeshInstance3D.new()
		f.name = "Fountain"
		var cm := CylinderMesh.new()
		cm.top_radius = 2.6
		cm.bottom_radius = 2.8
		cm.height = 0.8
		f.mesh = cm
		f.position = Vector3(0, 0.47, 0)
		f.material_override = _mat["fount"]
		pl.add_child(f)
	var wtr := MeshInstance3D.new()
	var wm := CylinderMesh.new()
	wm.top_radius = 2.3
	wm.bottom_radius = 2.3
	wm.height = 0.08
	wtr.mesh = wm
	wtr.position = Vector3(0, 0.85, 0)
	wtr.material_override = _mat["water"]
	wtr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pl.add_child(wtr)
	var fbody := StaticBody3D.new()
	var fcs := CollisionShape3D.new()
	var fsh := CylinderShape3D.new()
	fsh.radius = 3.0
	fsh.height = 1.0
	fcs.shape = fsh
	fcs.position = Vector3(0, 0.5, 0)
	fbody.add_child(fcs)
	pl.add_child(fbody)
	for t in [[-20, -20, 1.0], [20, -20, 1.1], [-20, 20, 1.05], [20, 20, 1.0]]:
		_tree(pl, t[0], t[1], t[2])
	_bench(pl, -6.0, 6.0, PI * 0.5)
	_bench(pl, 6.0, 6.0, -PI * 0.5)
	# v51.1 — street lantern ×4 (Kenney lantern — _lamp အစား)
	var li := 0
	for lp in [[-8, -8], [8, -8], [-8, 8], [8, 8]]:
		_place_glb(pl, "Lantern_%d" % li, KIT_FAN, "lantern",
			Vector3(lp[0], 0, lp[1]), 0.0, 0.5, 0.5, false)
		li += 1
	# v51.1 — flower planter ×4 (လမ်းဝင်ဆုံ ၄ ဘက် — decor သာ)
	var pi3 := 0
	for pp in [[-12, 0], [12, 0], [0, -12], [0, 12]]:
		_place_glb(pl, "Planter_%d" % pi3, KIT_SUB, "planter",
			Vector3(pp[0], 0, pp[1]), 0.0, 1.6, 1.6, false)
		pi3 += 1
	# v51.1 — market stall vibe — cart ×2 + parasol ×2 (decor — Spot_Plaza
	# r15 အတွင်း collider မဝင် · ကား/queue/service မပိတ်)
	var si := 0
	for st in [[-14, -14, PI * 0.5], [14, 14, PI * 0.5]]:
		_place_glb(pl, "Stall_Cart%d" % si, KIT_FAN, "cart",
			Vector3(st[0], 0, st[1]), st[2], 2.2, 3.0, false)
		si += 1
	# v51.2 — market stall အစစ် (stall-red/green — awning ပါ) ×2 — parasol
	# အစား အဆင့်မြှင့် (Spot_Plaza r15 အတွင်း collider မဝင် · decor သာ —
	# queue/service မပိတ်)
	var si2 := 0
	for st4 in [[14, -14, -PI * 0.5, "stall-red"], [-14, 14, PI * 0.5, "stall-green"]]:
		_place_glb(pl, "Stall_Real%d" % si2, KIT_FAN, str(st4[3]),
			Vector3(float(st4[0]), 0, float(st4[1])), float(st4[2]), 3.5, 3.5, false)
		si2 += 1
	# v51.2 — stall-bench ×3 (ရေပန်းပတ်လည် r9) + stall-stool ×2 (stall နား)
	var bi2 := 0
	for bb in [[0.0, -9.0, PI * 0.5], [9.0, 0.0, PI], [-9.0, 0.0, 0.0]]:
		_place_glb(pl, "Bench_%d" % bi2, KIT_FAN, "stall-bench",
			Vector3(bb[0], 0, bb[1]), float(bb[2]), 2.8, 2.8, false)
		bi2 += 1
	for sc in [[11.0, -11.0], [-11.0, 11.0]]:
		_place_glb(pl, "Bench_%d" % bi2, KIT_FAN, "stall-stool",
			Vector3(sc[0], 0, sc[1]), 0.0, 0.8, 0.8, false)
		bi2 += 1
	# v51.2 — ရေပန်းပတ်လည် planter ring ×6 (r5.5 — 60° step)
	var rpi := 0
	for a in 6:
		var ang := a * PI / 3.0
		_place_glb(pl, "PlanterF_%d" % rpi, KIT_SUB, "planter",
			Vector3(cos(ang) * 5.5, 0, sin(ang) * 5.5), -ang, 1.6, 1.6, false)
		rpi += 1
	# v51.2 — plaza အတွင်း သစ်ပင်လေး ×2 (tree-small low-poly)
	var pti := 0
	for pt in [[-18.0, -4.0], [18.0, 4.0]]:
		_place_glb(pl, "PlazaTree_%d" % pti, KIT_SUB, "tree-small",
			Vector3(pt[0], 0, pt[1]), PI * 0.5 * pti, 2.5, 2.5, false)
		pti += 1

# ================= v51.2 ground detail (လမ်းဘေး/မြေပြင် decor) =================
# low-poly Kenney props သာ (tree-small 42 / hedge 54 / rock 128-200 /
# barrier 28 tris) — Quaternius bush/daisy (11k tris) မသုံး — Android budget
# အားလုံး decor (collision မပါ) · cast_shadow OFF (_place_glb အတွင်း)
func _build_ground_detail() -> void:
	var gd := Node3D.new()
	gd.name = "GroundDetail"
	add_child(gd)
	var i := 0
	# လမ်းဘေး သစ်ပင်လေး ×10 — ပင်မလမ်း (x=0) sidewalk နှင့် လမ်းဆုံ
	# အနီး (intersection/zebra |x|,|z| < 12 ကျော်) · sidewalk ±8.7
	for tx in [[8.7, -90.0], [-8.7, -60.0], [8.7, -30.0], [-8.7, 30.0],
			[8.7, 60.0], [-8.7, 90.0], [45.0, -8.7], [65.0, 8.7],
			[105.0, -8.7], [115.0, 8.7]]:
		_place_glb(gd, "GD_Tree%d" % i, KIT_SUB, "tree-small",
			Vector3(tx[0], 0, tx[1]), PI * 0.5 * (i % 4), 2.5, 2.5, false)
		i += 1
	# hedge ရိုး ×6 — sidewalk အပြင်ဘက် (x ±9.9) — တစ်ရောင်တည်း မပြန့်
	var hp := [[9.9, -100.0], [-9.9, -70.0], [9.9, -70.0], [-9.9, 40.0],
		[9.9, 70.0], [-9.9, 100.0]]
	for h in hp:
		_place_glb(gd, "GD_Hedge%d" % i, KIT_FAN, "hedge",
			Vector3(h[0], 0, h[1]), 0.0, 3.0, 3.0, false)
		i += 1
	# rock ×6 — block ထောင့် မြက်ဇုန် (လမ်း corridor ±10 အပြင် ≥12)
	for rp in [[13.0, -85.0, "rock-large"], [-13.0, -55.0, "rock-small"],
			[13.0, 55.0, "rock-small"], [-13.0, 85.0, "rock-large"],
			[52.0, 13.0, "rock-small"], [-52.0, -13.0, "rock-large"]]:
		_place_glb(gd, "GD_Rock%d" % i, KIT_FAN, str(rp[2]),
			Vector3(rp[0], 0, rp[1]), PI * 0.25 * (i % 4), 2.6, 2.6, false)
		i += 1
	# road work barrier ×6 — Spot_Intersection (80,0) ဆုံနား decor
	for bp in [[68.0, -3.0, PI * 0.5], [68.0, 3.0, PI * 0.5],
			[92.0, -3.0, PI * 0.5], [92.0, 3.0, PI * 0.5],
			[76.5, -14.0, 0.0], [76.5, 14.0, 0.0]]:
		_place_glb(gd, "GD_Barrier%d" % i, KIT_RAC,
			"barrierRed" if (i % 2) == 0 else "barrierWhite",
			Vector3(bp[0], 0, bp[1]), float(bp[2]), 1.1, 1.1, false)
		i += 1
	# Park အတွင်း rock ×2 (fence အတွင်းဘက်)
	for pr2 in [[24.0, 24.0], [-24.0, -20.0]]:
		_place_glb(gd, "GD_Rock%d" % i, KIT_FAN, "rock-small",
			Vector3(pr2[0] - 40.0, 0, pr2[1] - 40.0), PI * 0.5 * (i % 4),
			1.8, 1.8, false)
		i += 1

# ================= parking spots =================
func _build_parking_spots() -> void:
	var ps := Node3D.new()
	ps.name = "ParkingSpots"
	add_child(ps)
	# ၁ — Park block ရှေ့ (လမ်း x=-80 ညာဘက် နား) — မိသားစု ဇုန် ×1.2
	_spot(ps, "Spot_Park", -76.5, -40.0, 0.0, "Park ရှေ့", 0.05, 1.2)
	# ၂ — လမ်းဆုံ (x=80, z=0) နား — ပုံမှန် ×1.0
	_spot(ps, "Spot_Intersection", 76.5, 8.0, 0.0, "လမ်းဆုံ", 0.05, 1.0)
	# ၃ — Plaza အတွင်း Parking zone (pave ပေါ် တိုက်ရိုက်) — ပရီမီယံ ×1.5
	_spot(ps, "Spot_Plaza", 140.0, -40.0, 0.0, "Plaza Parking", 0.09, 1.5)

func _spot(parent: Node3D, nm: String, x: float, z: float, yaw: float, title: String,
		base_top: float = 0.05, revenue_mult: float = 1.0) -> void:
	var g := Node3D.new()
	g.name = nm
	g.position = Vector3(x, 0, z)
	g.rotation.y = yaw
	parent.add_child(g)
	# paint — ထောင့် ၄ ထောင့် + အလယ် P (z-fight ရှောင် အမြင့် များ)
	var top := base_top
	_slab(g, "PaintBase", 0, 0, 2.6, 5.6, top, _mat["paint_a"], false)
	_slab(g, "LineN", 0, -2.7, 2.6, 0.16, top + 0.005, _mat["paint"], false)
	_slab(g, "LineS", 0, 2.7, 2.6, 0.16, top + 0.005, _mat["paint"], false)
	_slab(g, "LineW", -1.3, 0, 0.16, 5.6, top + 0.005, _mat["paint"], false)
	_slab(g, "LineE", 1.3, 0, 0.16, 5.6, top + 0.005, _mat["paint"], false)
	# P sign
	var pole := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.04
	cm.bottom_radius = 0.05
	cm.height = 2.4
	pole.mesh = cm
	pole.position = Vector3(1.9, 1.2, -2.5)
	pole.material_override = _mat["sign_pole"]
	g.add_child(pole)
	var board := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.62, 0.62, 0.05)
	board.mesh = bm
	board.position = Vector3(1.9, 2.5, -2.5)
	board.material_override = _mat["sign_blue"]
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
	# spot marker — van script မှ ရှာသည်
	var mk := Marker3D.new()
	mk.name = "SpotCenter"
	mk.position = Vector3(0, 0.6, 0)
	mk.set_meta("title", title)
	mk.set_meta("mult", revenue_mult)   # v50.15 — Food Truck ဝင်ငွေ multiplier
	mk.add_to_group("van_parking_spot")
	g.add_child(mk)

# ================= props =================
func _build_props() -> void:
	var pr := Node3D.new()
	pr.name = "Props"
	add_child(pr)
	# ပင်မ လမ်း (x=0) တစ်လျှောက် မီးတိုင် + သစ်ပင်
	for k in range(5):
		var zz := -100.0 + k * 50.0
		if absf(zz) > 10.0:
			_lamp(pr, 8.6, zz)
			_lamp(pr, -8.6, zz + 25.0)
	for k in range(4):
		var zz2 := -75.0 + k * 50.0
		if absf(zz2) > 10.0:
			_tree(pr, 11.5, zz2, 0.9)
			_tree(pr, -11.5, zz2 + 20.0, 0.85)

# ================= v51.4 — Town 1 perimeter wall + gates =================
# လေးထောင့်နံရံ (±230 · h3 · t1.2) — north gate (0,−230) → Town 2 ·
# east gate (230,0) → Town 3 — collider layer 1|2 (boundary pattern) ·
# roads ±240 သည် gate အဝထဲ ဖြတ်၍ MtnRoadA/EastRoadW နှင့် ဆက်နေသည်
func _build_town_wall() -> void:
	var w := Node3D.new()
	w.name = "TownWall"
	add_child(w)
	var e := 230.0 + WALL_T * 0.5
	var seg_len := e - GATE_HALF
	var mid := (e + GATE_HALF) * 0.5
	var full := e * 2.0
	var segs := [
		[Vector3(-mid, WALL_H * 0.5, -230.0),
			Vector3(seg_len, WALL_H, WALL_T)],
		[Vector3(mid, WALL_H * 0.5, -230.0),
			Vector3(seg_len, WALL_H, WALL_T)],
		[Vector3(0, WALL_H * 0.5, 230.0), Vector3(full, WALL_H, WALL_T)],
		[Vector3(-230.0, WALL_H * 0.5, 0), Vector3(WALL_T, WALL_H, full)],
		[Vector3(230.0, WALL_H * 0.5, -mid),
			Vector3(WALL_T, WALL_H, seg_len)],
		[Vector3(230.0, WALL_H * 0.5, mid),
			Vector3(WALL_T, WALL_H, seg_len)],
	]
	var stone := _std(Color(0.52, 0.50, 0.46))
	var wood_d := _std(Color(0.42, 0.30, 0.19))
	for i in segs.size():
		var body := StaticBody3D.new()
		body.name = "WallSeg%d" % i
		body.collision_layer = 1 | 2   # van/player ထိခတ် + runner bit2 စစ်
		body.collision_mask = 0
		body.position = segs[i][0]
		body.add_to_group("town_wall")
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = segs[i][1]
		cs.shape = sh
		body.add_child(cs)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = segs[i][1]
		mi.mesh = bm
		mi.material_override = stone
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(mi)
		w.add_child(body)
	var posts := [Vector3(-GATE_HALF, 0, -230.0),
		Vector3(GATE_HALF, 0, -230.0), Vector3(230.0, 0, -GATE_HALF),
		Vector3(230.0, 0, GATE_HALF)]
	for pi5 in posts.size():
		var pm := MeshInstance3D.new()
		pm.name = "GatePost%d" % pi5
		var pbm := BoxMesh.new()
		pbm.size = Vector3(1.0, 4.2, 1.0)
		pm.mesh = pbm
		pm.position = posts[pi5] + Vector3(0, 2.1, 0)
		pm.material_override = wood_d
		pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(pm)
	var corners := [Vector3(-230, 0, -230), Vector3(230, 0, -230),
		Vector3(-230, 0, 230), Vector3(230, 0, 230)]
	for ci in corners.size():
		var cm := MeshInstance3D.new()
		cm.name = "Pillar%d" % ci
		var cbm := BoxMesh.new()
		cbm.size = Vector3(2.6, 3.8, 2.6)
		cm.mesh = cbm
		cm.position = corners[ci] + Vector3(0, 1.9, 0)
		cm.material_override = stone
		cm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(cm)
	_gate_label(w, "GateLabelN", "North Gate → Town 2 (Forest Valley)",
		Vector3(0, 5.0, -230.0))
	_gate_label(w, "GateLabelE", "East Gate → Town 3 (Busy Central City)",
		Vector3(230.0, 5.0, 0))

func _gate_label(w: Node3D, nm: String, txt: String, pos: Vector3) -> void:
	var lb := Label3D.new()
	lb.name = nm
	lb.text = txt
	lb.font_size = 96
	lb.pixel_size = 0.006
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.modulate = Color(1, 0.95, 0.6)
	lb.outline_size = 12
	lb.outline_modulate = Color(0, 0, 0, 0.9)
	lb.position = pos
	lb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(lb)

# ================= skyline backdrop =================
func _build_skyline() -> void:
	var sc := load("res://assets/models/city-kit-nyc.glb")
	if sc == null:
		return
	for cfg in [[Vector3(0, 0, -235), 0.0], [Vector3(235, 0, 60), PI * 0.5]]:
		var inst: Node3D = sc.instantiate()
		inst.name = "Skyline"
		inst.position = cfg[0]
		inst.rotation.y = cfg[1]
		add_child(inst)
		# single-mesh GLB — mesh အတွင်း GeometryInstance3D များ အရိုး Shadow ပိတ်
		for gi in inst.find_children("*", "GeometryInstance3D", true, false):
			gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
