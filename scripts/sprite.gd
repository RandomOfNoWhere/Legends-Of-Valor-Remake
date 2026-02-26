extends Sprite3D

func _ready():
	texture = load("res://textures/TAPESTRY.png")
	billboard = BaseMaterial3D.BILLBOARD_ENABLED  # Use enum instead of boolean
