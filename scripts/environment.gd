extends Node3D

var time = 0.0
var cycle_duration = 600.0  # 10min in seconds

func _ready():
	var light = DirectionalLight3D.new()
	light.name = "DirectionalLight"
	add_child(light)

	var sky = WorldEnvironment.new()
	sky.environment = Environment.new()
	sky.environment.background_mode = Environment.BG_SKY
	add_child(sky)

func _process(delta):
	time += delta
	var t = fmod(time, cycle_duration) / cycle_duration
	var angle = t * 2 * PI
	var light = $DirectionalLight
	light.rotation = Vector3(sin(angle) * deg_to_rad(60), 0, cos(angle) * deg_to_rad(60))
	var day_color = Color(1, 1, 0.8)  # Warm daylight
	var night_color = Color(0.2, 0.2, 0.5)  # Cool moonlight
	light.light_color = day_color.lerp(night_color, sin(t * PI))
	var sky = $WorldEnvironment
	sky.environment.sky.brightness = 0.5 + 0.5 * cos(t * PI)
