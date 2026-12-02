extends Node

@onready var main_menu: PanelContainer = $Menu/MainMenu
@onready var options_menu: PanelContainer = $Menu/Options
@onready var pause_menu: PanelContainer = $Menu/PauseMenu
@onready var menu_music: AudioStreamPlayer = %MenuMusic

const Player = preload("res://player.tscn")
var paused := false
var options := false

func _ready() -> void:
	# The current build is a local offline prototype. No ENet peer is created.
	pass

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("pause") and not main_menu.visible and not options_menu.visible:
		toggle_pause()

func toggle_pause() -> void:
	paused = not paused
	var player := get_node_or_null("1")
	if player:
		player.set_process(not paused)
		player.set_physics_process(not paused)
	$Menu/Blur.visible = paused
	pause_menu.visible = paused

func _on_resume_pressed() -> void:
	paused = false
	var player := get_node_or_null("1")
	if player:
		player.set_process(true)
		player.set_physics_process(true)
	$Menu/Blur.hide()
	pause_menu.hide()

func _on_options_pressed() -> void:
	_on_resume_pressed()
	$Menu/Options.show()
	$Menu/Blur.show()
	options = true

func _on_back_pressed() -> void:
	if options:
		$Menu/Blur.hide()
		options = false

func _on_host_button_pressed() -> void:
	if get_node_or_null("1") != null:
		return
	main_menu.hide()
	$Menu/DollyCamera.hide()
	$Menu/Blur.hide()
	menu_music.stop()
	if options_menu.visible:
		options_menu.hide()
	var player: CharacterBody3D = Player.instantiate()
	player.name = "1"
	add_child(player)

func _on_options_button_toggled(toggled_on: bool) -> void:
	options_menu.visible = toggled_on

func _on_music_toggle_toggled(toggled_on: bool) -> void:
	if toggled_on:
		menu_music.play()
	else:
		menu_music.stop()
