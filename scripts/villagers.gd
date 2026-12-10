# ==============================================================
# Restaurant Sim — Phase 4 ပထမအပိုင်း (v50.19) — Grab3D CC0 Characters
# (grab3d.com — CC0 1.0 Public Domain · no attribution)
#
# Cozy Villagers Kit (၈ ယောက်) + Cozy Animals (Cute Dog/Cat) — single
# static mesh (feet y=0 · အရွယ် villager 1.18–1.90m · dog 0.6m · cat 0.49m)
# — PackedScene တစ်ခုတည်း ပြန်အသုံးပြု (mesh sharing — instance တိုင်း mesh/
# material resource မျှဝေ — draw call မတိုး) — bubble/sit/queue logic မပျက်
# ==============================================================
extends RefCounted

const PATHS := [
	"res://assets/models/cozy-villager-farmer.glb",
	"res://assets/models/cozy-villager-gardener.glb",
	"res://assets/models/cozy-villager-fisherman.glb",
	"res://assets/models/cozy-villager-grandma.glb",
	"res://assets/models/cozy-villager-doctor.glb",
	"res://assets/models/cozy-villager-firefighter.glb",
	"res://assets/models/cozy-villager-shopkeeper.glb",
	"res://assets/models/cozy-villager-kid.glb",
	"res://assets/models/cute-dog.glb",
	"res://assets/models/cute-cat.glb",
]

static var _cache: Array = []   # [ [PackedScene, height], ... ]

static func _entries() -> Array:
	# တစ်ခါ load — နောက် ပြန်သုံး (height များ Mesh AABB မှ တွက်)
	if _cache.is_empty():
		for p in PATHS:
			if ResourceLoader.exists(p):
				var ps := load(p) as PackedScene
				if ps != null:
					_cache.append([ps, _height_of(ps)])
	return _cache

static func _height_of(ps: PackedScene) -> float:
	var inst: Node = ps.instantiate()
	var h := 1.75
	var stack: Array[Node] = [inst]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			h = (n as MeshInstance3D).mesh.get_aabb().size.y
			break
		for c in n.get_children():
			stack.append(c)
	inst.free()
	return h

static func random_scene() -> PackedScene:
	# villager ကျပန်း (customer များ — animal မပါ)
	var pool: Array = []
	for e in _entries():
		if str((e[0] as PackedScene).resource_path).contains("villager"):
			pool.append(e)
	if pool.is_empty():
		return null
	return (pool[randi() % pool.size()] as Array)[0]

static func random_animal_scene() -> PackedScene:
	# dog/cat ကျပန်း (ambience prop)
	var pool: Array = []
	for e in _entries():
		if not str((e[0] as PackedScene).resource_path).contains("villager"):
			pool.append(e)
	if pool.is_empty():
		return null
	return (pool[randi() % pool.size()] as Array)[0]

static func scene_height(ps: PackedScene) -> float:
	for e in _entries():
		if e[0] == ps:
			return e[1]
	return 1.75
