extends Control


func _on_btn_quit_pressed() -> void:
	get_tree().quit()

func _on_btn_new_character_pressed() -> void:
	$".".hide()
	$"../NewChar".show()

func _on_btn_new_game_pressed() -> void:
	$".".hide()
	$"../MainGame".show()

func _on_btn_play_game_pressed() -> void:
	$".".hide()
	$"../MainGame".show()

func _on_btn_intro_pressed() -> void:
	$".".hide()
	$"../Intro".show()
