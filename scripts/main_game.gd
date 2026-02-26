extends Control

func _on_btn_trade_good_gem_button_down() -> void:
	$LblMoneyGoods.text = "%04d" % Globals.TRADE_GOODS["gem"]

func _on_btn_trade_good_spice_button_down() -> void:
	$LblMoneyGoods.text = "%04d" % Globals.TRADE_GOODS["spice"]

func _on_btn_trade_good_pigment_button_down() -> void:
	$LblMoneyGoods.text = "%04d" % Globals.TRADE_GOODS["pigment"]

func _on_btn_trade_good_ore_button_down() -> void:
	$LblMoneyGoods.text = "%04d" % Globals.TRADE_GOODS["ore"]

func _on_btn_trade_good_hide_button_down() -> void:
	$LblMoneyGoods.text = "%04d" % Globals.TRADE_GOODS["hide"]

func _on_btn_trade_good_tar_button_down() -> void:
	$LblMoneyGoods.text = "%04d" % Globals.TRADE_GOODS["tar"]

func _on_btn_trade_good_button_up() -> void:
	$LblMoneyGoods.text = "%04d" % Globals.TRADE_GOODS["groats"]

func _on_btn_look_at_item_pressed() -> void:
	$LblChatBox.text = "Empty"
	#$LblChatBox.text = "Nothing here"
	if $ViewControl/WorldWindow.visible:
		$ViewControl/WorldWindow.hide()
		$LblChatBox.text = "Shown World"
	else:
		# Center the window
		var screen_size = get_viewport_rect().size
		#var window_size = cube_window.size  # Or Vector2(400, 400) if fixed
		var window_size = Vector2(400, 400)
		$ViewControl/WorldWindow.position = (screen_size - window_size) / 2
		$ViewControl/WorldWindow.show()
		$LblChatBox.text = "Viewing 3D Cube"

func _on_btn_settings_pressed() -> void:
	$OptionsMenu.show()

func _on_options_menu_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		$OptionsMenu.hide()


func _on_btn_exit_game_pressed() -> void:
	$".".hide()
	$"../MainMenu".show()


func _on_btn_view_swap_pressed() -> void:
	if ($Textures/MainViewTop.is_visible_in_tree()):
		$Textures/MainViewTop.hide()
		$Textures/MainViewBottum.hide()
		$Textures/MainViewLeft.hide()
		$Textures/MainViewRight.hide()
	else:
		$Textures/MainViewTop.show()
		$Textures/MainViewBottum.show()
		$Textures/MainViewLeft.show()
		$Textures/MainViewRight.show()


func _on_btn_guilds_pressed() -> void:
	$"../Guilds".show()
