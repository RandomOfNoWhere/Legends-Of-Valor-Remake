extends MeshInstance3D

func _ready():
	mesh = load("res://assets/meshes/cube.mesh")
	var material = StandardMaterial3D.new()
	material.albedo_texture = load("res://assets/textures/wall_stone.btex")
	material_override = material
	position = Vector3(0, 0.5, -5)
