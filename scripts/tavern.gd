extends TileMap

func _ready():
	# Tile size set in editor (2m x 2m)
	var mesh_library = MeshLibrary.new()

	var wall_mesh = BoxMesh.new()
	wall_mesh.size = Vector3(2, 2, 2)
	var wall_material = StandardMaterial3D.new()
	wall_material.albedo_texture = load("res://assets/textures/wall_stone.btex")
	wall_mesh.material = wall_material
	mesh_library.create_item(0)
	mesh_library.set_item_mesh(0, wall_mesh)
	mesh_library.set_item_name(0, "wall")

	var floor_mesh = BoxMesh.new()
	floor_mesh.size = Vector3(2, 0.1, 2)
	var floor_material = StandardMaterial3D.new()
	floor_material.albedo_texture = load("res://assets/textures/floor_wood.btex")
	floor_mesh.material = floor_material
	mesh_library.create_item(1)
	mesh_library.set_item_mesh(1, floor_mesh)
	mesh_library.set_item_name(1, "floor")

	tile_set = mesh_library

	for x in range(8):
		for y in range(8):
			var tile_id = 0 if (x == 0 or x == 7 or y == 0 or y == 7) else 1
			set_cell(0, Vector2i(x, y), tile_id)

	var counter = MeshInstance3D.new()
	counter.mesh = load("res://assets/meshes/counter.mesh")
	var counter_material = StandardMaterial3D.new()
	counter_material.albedo_texture = load("res://assets/textures/tavern_counter.btex")
	counter.material_override = counter_material
	counter.position = Vector3(4, 0.5, 4)
	add_child(counter)

	var exit = Area3D.new()
	exit.name = "exit"
	exit.position = Vector3(4 * 2, 0, 7 * 2)
	var exit_collision = CollisionShape3D.new()
	exit_collision.shape = BoxShape3D.new()
	exit_collision.shape.extents = Vector3(0.5, 1, 0.5)
	exit.add_child(exit_collision)
	exit.connect("body_entered", Callable(self, "_on_area_entered"))
	add_child(exit)

func _on_area_entered(body):
	if body.is_in_group("player"):
		get_tree().change_scene_to_file("res://scenes/city.tscn")
