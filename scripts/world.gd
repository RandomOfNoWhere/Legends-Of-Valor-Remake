# world.gd
extends Node3D

var mapDatabase: SQLite
var floors_visible: bool = true
var walls_visible: bool = true
var sprites_visible: bool = true

@onready var floor_container: Node3D = $Floors
@onready var wall_container: Node3D = $Walls
@onready var sprite_container: Node3D = $Sprites
@onready var edit_panel: Panel = $EditMenu

var current_edit_pos: Vector2i = Vector2i(-1, -1)

#Only make this once to save a bunch o' ram
var floor_mat_inside = StandardMaterial3D.new()
var floor_mat_outside = StandardMaterial3D.new()

var wallTextures = {}
var spriteTextures = {}

# Map dimensions (same as original Valor map)
const MAP_WIDTH = 85
const MAP_HEIGHT = 128

# Add near the top with other constants
const HOUSE_MIN_DISTANCE = 8		# tiles between house centers
const HOUSE_CLUSTER_CHANCE = 0.22	# chance to start a small cluster
const MAX_HOUSES = 35				# rough upper limit

# Simple house "template" variants
const HOUSE_TYPES = [
	{ "size": Vector2i(5,4), "roof_tex": 96, "wall_tex": 32, "door_dir": "south", "npc_name": "Villager" },
	{ "size": Vector2i(6,5), "roof_tex": 97, "wall_tex": 33, "door_dir": "east",  "npc_name": "Merchant" },
	{ "size": Vector2i(4,4), "roof_tex": 98, "wall_tex": 34, "door_dir": "north", "npc_name": "Farmer"  },
	{ "size": Vector2i(5,5), "roof_tex": 99, "wall_tex": 35, "door_dir": "west",  "npc_name": "Healer"  }
]

func _ready() -> void:
	#Only make StandardMaterial3D once to save a bunch o' ram
	floor_mat_inside.albedo_texture = load(Globals.INTERIOR_FLOOR_TEXTURE)
	floor_mat_outside.albedo_texture = load(Globals.EXTERIOR_FLOOR_TEXTURE)

	ResourceLoader.CACHE_MODE_REUSE
	add_to_group("world")

	# ------------------------------------------------------------------
	# Timing tracking
	# ------------------------------------------------------------------
	var timer := Time.get_ticks_usec()
	var timings := {}

	var start_part := func(part_name: String) -> void:
		timings[part_name] = Time.get_ticks_usec()

	var end_part := func(part_name: String) -> void:
		if timings.has(part_name):
			var start_time: int = timings[part_name]
			timings[part_name] = Time.get_ticks_usec() - start_time
		else:
			timings[part_name] = 0

	# ------------------------------------------------------------------
	# Choose generation mode (comment/uncomment as needed)
	# ------------------------------------------------------------------
	start_part.call("world_generation")

	# Option A: Load from SQLite (your original way)
	#var db_node = get_tree().get_first_node_in_group("mapDatabases")
	#if db_node:
	#	Globals.map_db = db_node
	#	if Globals.map_db.has_signal("tile_saved"):
	#		Globals.map_db.tile_saved.connect(_on_tile_saved)
	#	Globals.map_tiles["ground"] = db_node.getCityMap()
	#	Globals.map_tiles["first_floor"] = db_node.getInsideCityMap()
	#	Globals.map_tiles["catacombs"] = db_node.getCaveMap()
	#	for row in Globals.map_tiles["ground"]:
	#		_build_tile(row, 0.0)

	# Option B: Generate random map instead
	generate_random_world()

	end_part.call("world_generation")

	# ------------------------------------------------------------------
	# Triggers
	# ------------------------------------------------------------------
	start_part.call("create_triggers")
	_create_trigger("tavern_door", Vector3(21, 1, 21), "res://scenes/tavern.tscn")
	_create_trigger("sewer_door", Vector3(31, 1, 31), "res://scenes/catacombs.tscn")
	end_part.call("create_triggers")

	edit_panel.visible = false

	# Timing summary
	var total_usec: int = Time.get_ticks_usec() - timer
	var total_ms: float = total_usec / 1000.0
	print("\n=== World _ready() timing summary ===")
	for part in timings.keys():
		var usec: int = timings[part]
		var ms: float = usec / 1000.0
		var percent: float = (usec as float / total_usec as float) * 100.0 if total_usec > 0 else 0.0
		print("%-18s : %8.2f ms (%5.1f%%)" % [part, ms, percent])
	print("Total _ready() : %8.2f ms" % total_ms)
	print("=====================================\n")


func _process(_delta: float) -> void:
	if Input.is_key_pressed(KEY_F3):
		walls_visible = !walls_visible
		sprite_container.visible = walls_visible
		wall_container.visible   = walls_visible
	
	if Globals.edit_mode:
		_update_edit_panel()
	else:
		edit_panel.visible = false


func _update_edit_panel() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if not player: return
	
	var tile_x := int(floor(player.global_position.x / 2.0))
	var tile_y := int(floor(player.global_position.z / 2.0))
	var pos := Vector2i(tile_x, tile_y)
	
	if pos != current_edit_pos:
		current_edit_pos = pos
		var tile = _get_tile_at("ground", pos.x, pos.y)
		if tile:
			edit_panel.update_from_tile("ground", pos)
		else:
			edit_panel.visible = false


# ------------------------------------------------------------
# Multi-floor tile builder – Y offset determines floor level
# ------------------------------------------------------------

func _build_tile(row: Dictionary, y_base: float = 0.0):
	var x: int = row.x
	var y: int = row.y
	var world_x = x * 2.0
	var world_z = y * 2.0
	var center = Vector3(world_x + 1, y_base, world_z + 1)
	
	# ----- Floor -----
	var floor_mi = MeshInstance3D.new()
	var floor_plane = PlaneMesh.new()
	floor_plane.size = Vector2(2, 2)
	floor_mi.mesh = floor_plane
	floor_mi.position = Vector3(center.x, center.y - 1, center.z)
	
	#var floor_mat = StandardMaterial3D.new()
	#floor_mat.albedo_texture = load(
	#	Globals.EXTERIOR_FLOOR_TEXTURE if row.type_int == 1 else Globals.INTERIOR_FLOOR_TEXTURE
	#)
	if row.type_int == 1:
		floor_mi.set_surface_override_material(0, floor_mat_inside)
	else:
		floor_mi.set_surface_override_material(0, floor_mat_outside)
	floor_container.add_child(floor_mi)
	
	# Floor collision (only for ground level for now – adjust if player can walk on other floors)
	if abs(y_base) < 0.1:  # Only ground layer gets walkable floor collision
		var floor_body = StaticBody3D.new()
		var floor_col  = CollisionShape3D.new()
		var floor_shape = BoxShape3D.new()
		floor_shape.extents = Vector3(1, 0.05, 1)
		floor_col.shape = floor_shape
		floor_body.add_child(floor_col)
		floor_mi.add_child(floor_body)
	
	# ----- Walls -----
	var wall_tex = null
	if wallTextures.has(row.texture_int):
		wall_tex = wallTextures[row.texture_int]
	else:
		wall_tex = load(Globals.TEXTURE_MAP.get(row.texture_int, Globals.TEXTURE_MAP[1]))
		wallTextures[row.texture_int] = wall_tex

	# North wall
	if row.north_wall:
		_create_wall(wall_container, center, Vector3(0, 0, -1),   0,   wall_tex)

	# South wall
	if row.south_wall:
		_create_wall(wall_container, center, Vector3(0, 0,  1),   0,   wall_tex)

	# East wall
	if row.east_wall:
		_create_wall(wall_container, center, Vector3( 1, 0,  0),  90,  wall_tex)

	# West wall
	if row.west_wall:
		_create_wall(wall_container, center, Vector3(-1, 0,  0),  90,  wall_tex)
	
	# ----- Sprite -----
	var spr_name := ""
	match row.sprite_int:
		1: spr_name = "lamp"
		2: spr_name = "tree"
		3: spr_name = "column"
		4: spr_name = "table"
		5: spr_name = "dragon_egg"
		6: spr_name = "menhir"
		7: spr_name = "vase"
	
	if spr_name:
		var s = Sprite3D.new()
		var path = "res://textures/sprites/" + spr_name + ".png"
		if spriteTextures.find_key(path):
			s.texture = spriteTextures[path]
		else:
			s.texture = load(path if ResourceLoader.exists(path) else "res://textures/sprites/table.png")
			spriteTextures[path] = s.texture
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.pixel_size = 0.023
		s.scale = Vector3(1.4, 1.4, 1.4)
		s.position = Vector3(center.x,
							center.y + (-0.5 if spr_name in ["table", "vase"] else 0.1),
							center.z)
		sprite_container.add_child(s)


func _rebuild_tile(pos: Vector2i, row: Dictionary):
	# Simple rebuild – currently only used for ground layer
	for child in floor_container.get_children():
		if child is MeshInstance3D and child.position.x == pos.x * 2 + 1 and child.position.z == pos.y * 2 + 1:
			child.queue_free()
	_build_tile(row, 0.0)


func _create_wall(parent: Node3D, center: Vector3, offset: Vector3, y_rotation_deg: float, tex: Texture2D):
	var mi = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(2, 2)
	mi.mesh = plane

	var mat = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.cull_mode = StandardMaterial3D.CULL_DISABLED

	# Better UV handling for different orientations
	if abs(offset.x) > 0.5:  # east/west walls
		mat.uv1_scale = Vector3(-1, 1, 1)
		mat.uv1_offset = Vector3(1, 0, 0)
	else:  # north/south — default is fine, or tweak if texture is rotated
		pass

	mi.set_surface_override_material(0, mat)
	mi.position = center + offset
	mi.rotation_degrees.y = y_rotation_deg
	mi.rotation_degrees.x = 90
	parent.add_child(mi)

	# Collision
	var body = StaticBody3D.new()
	body.position = center + offset
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()

	if abs(offset.z) > 0.5:   # north/south wall → thin in Z
		shape.extents = Vector3(1.0, 1.0, 0.05)
	else:                     # east/west wall → thin in X
		shape.extents = Vector3(0.05, 1.0, 1.0)

	col.shape = shape
	body.add_child(col)
	parent.add_child(body)
	body.name = "WallCollision_" + ("NS" if abs(offset.z) > 0.5 else "EW")


func _create_trigger(name_str: String, pos: Vector3, scene: String):
	var a = Area3D.new()
	a.name = name_str
	a.position = pos
	var col = CollisionShape3D.new()
	col.shape = BoxShape3D.new()
	col.shape.extents = Vector3(0.5, 1, 0.5)
	a.add_child(col)
	a.body_entered.connect(func(b):
		if b.is_in_group("player"):
			get_tree().change_scene_to_file(scene))
	add_child(a)


func _get_tile_at(layer: String, x: int, y: int) -> Dictionary:
	for tile in Globals.map_tiles[layer]:
		if tile.x == x and tile.y == y:
			return tile.duplicate()
	return {}


func _on_tile_saved(table: String, pos: Vector2i, new_data: Dictionary) -> void:
	if not Globals.map_tiles.has(table):
		return
		
	# Update in-memory cache
	for i in Globals.map_tiles[table].size():
		if Globals.map_tiles[table][i].x == pos.x and Globals.map_tiles[table][i].y == pos.y:
			Globals.map_tiles[table][i] = new_data.duplicate()
			break
	
	# Rebuild only ground layer visuals for now (you can extend this later)
	if table == "ground":
		_remove_tile_visuals(pos)
		_build_tile(new_data, 0.0)
	
	if current_edit_pos == pos and Globals.edit_mode:
		edit_panel.update_from_tile(table, pos)


func _remove_tile_visuals(pos: Vector2i):
	var world_x = pos.x * 2 + 1
	var world_z = pos.y * 2 + 1
	
	# Floor
	for child in floor_container.get_children():
		if child is MeshInstance3D and \
		   abs(child.position.x - world_x) < 0.01 and \
		   abs(child.position.z - world_z) < 0.01:
			child.queue_free()
	
	# Walls (north & west edges)
	for child in wall_container.get_children():
		if child.position.x == world_x and child.position.z == world_z + 1:   # north
			child.queue_free()
		if child.position.x == world_x - 1 and child.position.z == world_z: # west
			child.queue_free()
	
	# Sprite
	for child in sprite_container.get_children():
		if child is Sprite3D and \
		   abs(child.position.x - world_x) < 0.01 and \
		   abs(child.position.z - world_z) < 0.01:
			child.queue_free()


func generate_random_world() -> void:
	# Clear old children
	for child in [floor_container, wall_container, sprite_container]:
		for c in child.get_children():
			c.queue_free()

	print("Generating random world (" + str(MAP_WIDTH) + "×" + str(MAP_HEIGHT) + ")...")

	for y in range(MAP_HEIGHT):
		for x in range(MAP_WIDTH):
			var tile: Dictionary = {
				"x": x,
				"y": y,
				"type_int": 0,
				"sprite_int": 0,
				"texture_int": 160,		# default grass
				"north_wall": false,
				"south_wall": false,
				"east_wall": false,
				"west_wall": false,
				"second_floor": false
			}

			# Random roads
			if (y % 11 == 0) or (x % 13 == 0) or randf() < 0.04:
				tile.texture_int = 1

			# Random trees
			if randf() < 0.09:
				tile.sprite_int = 2
				if randf() < 0.25:
					tile.type_int = 1

			# Random buildings — now with 4-sided walls
			if randf() < 0.018:
				tile.type_int = 1
				tile.texture_int = 96

				# Give buildings proper 4 walls (with possible openings later)
				tile.north_wall = true
				tile.south_wall = true
				tile.east_wall  = true
				tile.west_wall  = true

				# Randomly remove one wall → create a doorway
				if randf() < 0.7:
					var open_side = randi() % 4
					match open_side:
						0: tile.north_wall = false
						1: tile.south_wall = false
						2: tile.east_wall  = false
						3: tile.west_wall  = false

			# Random furniture inside buildings
			if tile.type_int == 1 and randf() < 0.22:
				tile.sprite_int = 4

			# Outer world border — full walls on all sides
			if x <= 1 or x >= MAP_WIDTH-2 or y <= 1 or y >= MAP_HEIGHT-2:
				tile.type_int = 2
				tile.texture_int = 33
				tile.north_wall = true
				tile.south_wall = true
				tile.east_wall  = true
				tile.west_wall  = true

			_build_tile(tile, 0.0)

	place_random_npc_houses()   # if you already have this

	print("Random world generation complete!")

#────────────────────────────────────────────────────────────────
# Place random NPC houses with small yards / separation
# ────────────────────────────────────────────────────────────────
func place_random_npc_houses() -> void:
	print("Placing random NPC houses...")
	var placed_centers: Array[Vector2i] = []
	var attempts = 0
	var max_attempts = 300
	
	while placed_centers.size() < MAX_HOUSES and attempts < max_attempts:
		attempts += 1
		
		var cx = randi_range(4, MAP_WIDTH - 6)
		var cy = randi_range(4, MAP_HEIGHT - 6)
		var center = Vector2i(cx, cy)
		
		# Too close to another house?
		var too_close = false
		for prev in placed_centers:
			var dist = (center - prev).length()
			if dist < HOUSE_MIN_DISTANCE:
				too_close = true
				break
		if too_close:
			continue
		
		# Occasionally start a small cluster (2–4 houses close together)
		var is_cluster = randf() < HOUSE_CLUSTER_CHANCE
		var cluster_size = randi_range(2, 4) if is_cluster else 1
		
		for i in range(cluster_size):
			var offset = Vector2i.ZERO
			if i > 0:
				offset = Vector2i(randi_range(-3,3), randi_range(-3,3))
			
			var hx = cx + offset.x
			var hy = cy + offset.y
			
			if hx < 3 or hx > MAP_WIDTH-4 or hy < 3 or hy > MAP_HEIGHT-4:
				continue
			
			var house_center = Vector2i(hx, hy)
			
			# Skip if overlapping another house too much
			var overlap = false
			for prev in placed_centers:
				if (house_center - prev).length() < 4:
					overlap = true
					break
			if overlap:
				continue
			
			placed_centers.append(house_center)
			
			# Pick random house type
			var htype = HOUSE_TYPES[randi() % HOUSE_TYPES.size()]
			
			# Build house footprint (walls + roof floor)
			build_house(house_center, htype)
			
			# Place a simple door trigger / interaction area
			var door_pos_3d = get_door_world_position(house_center, htype.door_dir)
			_create_npc_house_trigger(door_pos_3d, htype.npc_name)
		
		# Small delay between clusters to feel more natural
		if is_cluster:
			await get_tree().create_timer(0.01).timeout  # helps prevent stutter in editor
	
	print("Placed %d NPC houses" % placed_centers.size())

# Helper: build simple rectangular house with walls + roof floor
func build_house(center: Vector2i, htype: Dictionary) -> void:
	var w = htype.size.x
	var h = htype.size.y
	var half_w = w / 2
	var half_h = h / 2
	
	# Floor (roof from above)
	for dy in range(-half_h, half_h + 1):
		for dx in range(-half_w, half_w + 1):
			var tx = center.x + dx
			var ty = center.y + dy
			
			if tx < 0 or tx >= MAP_WIDTH or ty < 0 or ty >= MAP_HEIGHT:
				continue
			
			# Fake "roof" floor tile
			var tile = {
				"x": tx, "y": ty,
				"type_int": 1,					# exterior
				"sprite_int": 0,
				"texture_int": htype.roof_tex,	# roof texture
				"north_wall": false,
				"west_wall": false,
				"second_floor": false
			}
			_build_tile(tile, 2.0)  # place on upper floor level

	# Walls around perimeter
	for dy in range(-half_h - 1, half_h + 2):
		for dx in range(-half_w - 1, half_w + 2):
			var tx = center.x + dx
			var ty = center.y + dy
			
			if tx < 0 or tx >= MAP_WIDTH or ty < 0 or ty >= MAP_HEIGHT:
				continue
			
			var is_corner_or_edge = (
				dx == -half_w-1 or dx == half_w+1 or
				dy == -half_h-1 or dy == half_h+1
			)
			
			if is_corner_or_edge:
				var tile = {
					"x": tx, "y": ty,
					"type_int": 1,
					"sprite_int": 0,
					"texture_int": htype.wall_tex,
					"north_wall": dy == -half_h-1,
					"west_wall": dx == -half_w-1,
					"second_floor": true
				}
				_build_tile(tile, 2.0)

# Helper: calculate 3D world position for door
func get_door_world_position(center: Vector2i, door_dir: String) -> Vector3:
	var wx = center.x * 2.0 + 1.0
	var wz = center.y * 2.0 + 1.0
	
	match door_dir:
		"south": return Vector3(wx, 1.0, wz + (MAP_HEIGHT / 2.0) * 2.0 + 1.0)
		"north": return Vector3(wx, 1.0, wz - (MAP_HEIGHT / 2.0) * 2.0 - 1.0)
		"east":  return Vector3(wx + 1.0, 1.0, wz)
		"west":  return Vector3(wx - 1.0, 1.0, wz)
	
	return Vector3(wx, 1.0, wz)  # fallback

# Create simple interaction trigger for house (can later open dialog)
func _create_npc_house_trigger(pos: Vector3, npc_name: String) -> void:
	var area = Area3D.new()
	area.name = "HouseTrigger_" + npc_name
	area.position = pos
	
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.extents = Vector3(1.2, 1.8, 1.2)
	col.shape = shape
	area.add_child(col)
	
	area.body_entered.connect(func(body):
		if body.is_in_group("player"):
			print("Approached " + npc_name + "'s house")
			# Here you can later emit signal, show dialog, change scene, etc.
			# Example: DialogSystem.show_npc_dialog(npc_name)
	)
	
	add_child(area)
