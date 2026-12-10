# v53.1 — road-curve-90 mesh measure — native road width / top Y /
# connection edges (headless -s) — color match စစ်ရန် အချက်အလက်
extends SceneTree

func _init() -> void:
	var ps: PackedScene = load(
		"res://assets/models/urban_kit/road-curve-90.glb") as PackedScene
	if ps == null:
		print("MEASURE LOAD FAIL")
		quit(1)
		return
	var inst: Node3D = ps.instantiate()
	# edges — x=±11.8 / z=±11.8 band (0.4) — road band z-range + y clusters
	var bands := {"w": [], "e": [], "n": [], "s": []}
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var xf := Transform3D.IDENTITY
		var n: Node = mi
		while n != null and n is Node3D and n != inst:
			xf = (n as Node3D).transform * xf
			n = n.get_parent()
		var mesh: Mesh = (mi as MeshInstance3D).mesh
		if mesh == null:
			continue
		for sidx in mesh.get_surface_count():
			var arr := mesh.surface_get_arrays(sidx)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			if verts.size() == 0:
				continue
			for v in verts:
				var w: Vector3 = xf * v
				if absf(w.x - (-11.8)) < 0.4:
					bands["w"].append(w)
				if absf(w.x - 11.8) < 0.4:
					bands["e"].append(w)
				if absf(w.z - (-11.8)) < 0.4:
					bands["n"].append(w)
				if absf(w.z - 11.8) < 0.4:
					bands["s"].append(w)
	for k in bands:
		var pts: Array = bands[k]
		if pts.size() == 0:
			print("EDGE %s — empty (no road)" % k)
			continue
		var zmin := 999.0
		var zmax := -999.0
		var ymin := 999.0
		var ymax := -999.0
		var xs := {}
		for p in pts:
			zmin = minf(zmin, p.z)
			zmax = maxf(zmax, p.z)
			ymin = minf(ymin, p.y)
			ymax = maxf(ymax, p.y)
		print("EDGE %s — n=%d z=[%.2f..%.2f] w=%.2f y=[%.2f..%.2f]" % [
			k, pts.size(), zmin, zmax, zmax - zmin, ymin, ymax])
	# y histogram — road top ရှာ
	var ys := {}
	for mi2 in inst.find_children("*", "MeshInstance3D", true, false):
		var mesh2: Mesh = (mi2 as MeshInstance3D).mesh
		if mesh2 == null:
			continue
		for sidx2 in mesh2.get_surface_count():
			var arr2 := mesh2.surface_get_arrays(sidx2)
			var verts2: PackedVector3Array = arr2[Mesh.ARRAY_VERTEX]
			for v2 in verts2:
				var q := snappedf(v2.y, 0.05)
				ys[q] = int(ys.get(q, 0)) + 1
	var keys := ys.keys()
	keys.sort()
	var out := []
	for k2 in keys:
		out.append("%.2f:%d" % [k2, ys[k2]])
	print("YHIST ", " ".join(out))
	inst.free()
	quit(0)
