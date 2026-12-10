# v53 — kit candidates inspect — merged AABB + tris (headless -s)
extends SceneTree

const DIRS := {
	"urban_kit": ["fountain", "street-light", "street-planter"],
	"kenney_commercial": ["building-a", "building-b", "building-c",
		"building-d", "detail-awning", "detail-parasol-a"],
	"kenney_suburban": ["building-type-b", "building-type-d",
		"building-type-e", "building-type-f", "building-type-i",
		"building-type-j", "building-type-o", "building-type-q",
		"fence", "fence-low", "planter", "tree-small"],
	"kenney_fantasy": ["cart", "stall", "stall-green", "stall-red",
		"stall-bench", "stall-stool", "hedge", "lantern", "rock-large",
		"banner-green"],
}

func _init() -> void:
	for d in DIRS:
		for m in DIRS[d]:
			var ps: PackedScene = load("res://assets/models/" + d + "/" + m
				+ ".glb") as PackedScene
			if ps == null:
				print("INSPECT %s — LOAD FAIL" % m)
				continue
			var inst: Node3D = ps.instantiate()
			var aabb := AABB()
			var first := true
			var tris := 0
			var meshes := 0
			for mi in inst.find_children("*", "MeshInstance3D", true, false):
				var xf := Transform3D.IDENTITY
				var n: Node = mi
				while n != null and n is Node3D and n != inst:
					xf = (n as Node3D).transform * xf
					n = n.get_parent()
				var mesh: Mesh = (mi as MeshInstance3D).mesh
				if mesh == null:
					continue
				meshes += 1
				var wa: AABB = xf * mesh.get_aabb()
				aabb = wa if first else aabb.merge(wa)
				first = false
				tris += int(mesh.get_faces().size() / 3)
			print("INSPECT %s|%s — meshes=%d aabb=%s size=%s tris=%d" % [
				d, m, meshes, str(aabb.position), str(aabb.size), tris])
			inst.free()
	print("INSPECT DONE")
	quit(0)
