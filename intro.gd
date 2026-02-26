extends Control

var click_count = 0
var timer: Timer

func _ready() -> void:
	# Create and configure timer
	timer = Timer.new()
	#timer.wait_time = 0.5  # Half second
	timer.wait_time = 1  # Half second
	timer.one_shot = false  # Continuous
	timer.autostart = true
	add_child(timer)
	timer.connect("timeout", _on_timer_timeout)
	updateIntroSeq()

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		click_count += 1
		updateIntroSeq()
		if not click_count in [7, 11, 15, 19]:  # Don't reset timer if clicking into a video state
			timer.start()

func _on_timer_timeout() -> void:
	# Only advance if video is not playing
	if not $VideoStreamPlayer.is_playing():
		click_count += 1
		updateIntroSeq()

func updateIntroSeq():
	# Explicitly stop timer during video playback
	if click_count in [7, 11, 15, 19]:  # Video cases
		timer.stop()
	else:
		timer.start()  # Start timer for non-video states
	
	#get_node("HTMLDebugger").export_to_html("user://snapshot_01.html")
	
	match click_count:
		0: # Just here to track which one should be first
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/BlankBlackScreen.png")
		1:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/TITLE.png")
		2:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/BlankBlackScreen.png")
		3:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/TITLE1.png")
		4:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/BlankBlackScreen.png")
		5:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/CRED1.png")
		6:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/BlankBlackScreen.png")
		7:
			print("land vid")
			$TextureRect.hide()
			$VideoStreamPlayer.show()
			$VideoStreamPlayer.stream = load("res://video/LAND2.ogv")
			$VideoStreamPlayer.autoplay = true
			$VideoStreamPlayer.play()
		8:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/BlankBlackScreen.png")
		9:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/CRED2.png")
		10:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/BlankBlackScreen.png")
		11:
			print("eagle vid")
			$TextureRect.hide()
			$VideoStreamPlayer.show()
			$VideoStreamPlayer.stream = load("res://video/EAGLE.ogv")
			$VideoStreamPlayer.autoplay = true
			$VideoStreamPlayer.play()
		12:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/BlankBlackScreen.png")
		13:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/CRED3.png")
		14:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/BlankBlackScreen.png")
		15:
			print("dragonfly vid")
			$TextureRect.hide()
			$VideoStreamPlayer.show()
			$VideoStreamPlayer.stream = load("res://video/DragonFlyLoop.ogv")
			$VideoStreamPlayer.autoplay = true
			$VideoStreamPlayer.play()
		16:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/BlankBlackScreen.png")
		17:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/CRED4.png")
		18:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/BlankBlackScreen.png")
		19:
			print("manta vid")
			$TextureRect.hide()
			$VideoStreamPlayer.show()
			$VideoStreamPlayer.stream = load("res://video/MANTARAE.ogv")
			$VideoStreamPlayer.autoplay = true
			$VideoStreamPlayer.play()
		20:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/BlankBlackScreen.png")
		21:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/CRED5.png")
		22:
			$TextureRect.show()
			$TextureRect.texture = load("res://textures/intro/LOADING.png")
		_:
			$".".hide()
			timer.stop()
			$"../MainMenu".show() #Turned off while debugging 
			
			# Swap to main menu in the future here
			#$TextureRect.show()
			#$TextureRect.texture = load("res://textures/intro/CRED3.png")
			#click_count = 0  # Reset to first image
			#timer.start()

func _on_video_stream_player_finished() -> void:
	click_count += 1
	updateIntroSeq()


func _on_btn_general_store_mouse_entered() -> void:
	pass # Replace with function body.


func _on_video_stream_player_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		click_count += 1
		updateIntroSeq()
		#if not click_count in [7, 11, 15, 19]:  # Don't reset timer if clicking into a video state
		timer.start()
