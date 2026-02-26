extends VideoStreamPlayer

func _ready():
	# Set video and play
	stream = load("res://assets/videos/intro.ogv")
	play()
	# Hide when video finishes
	connect("finished", Callable(self, "_on_video_finished"))

func _on_video_finished():
	visible = false
