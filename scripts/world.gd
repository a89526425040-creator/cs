extends Node

@onready var main_menu: PanelContainer = $Menu/MainMenu
@onready var options_menu: PanelContainer = $Menu/Options
@onready var pause_menu: PanelContainer = $Menu/PauseMenu
@onready var address_entry: LineEdit = %AddressEntry
@onready var menu_music: AudioStreamPlayer = %MenuMusic

const Player = preload("res://player.tscn")
const PORT = 9999

var enet_peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
var paused: bool = false
var options: bool = false
var controller: bool = false

func _ready() -> void:
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("pause") and not main_menu.visible and not options_menu.visible:
		paused = not paused
	if event is InputEventJoypadMotion:
		controller = true
	elif event is InputEventMouseMotion:
		controller = false

func _process(_delta: float) -> void:
	if paused:
		$Menu/Blur.show()
		pause_menu.show()
		if not controller:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_resume_pressed() -> void:
	if not options:
		$Menu/Blur.hide()
	$Menu/PauseMenu.hide()
	if not controller:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	paused = false

func _on_options_pressed() -> void:
	_on_resume_pressed()
	$Menu/Options.show()
	$Menu/Blur.show()
	%Fullscreen.grab_focus()
	if not controller:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	options = true

func _on_back_pressed() -> void:
	if options:
		$Menu/Blur.hide()
		if not controller:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		options = false

func _on_host_button_pressed() -> void:
	enet_peer = ENetMultiplayerPeer.new()
	var result: Error = enet_peer.create_server(PORT)
	if result != OK:
		push_error("Не удалось создать сервер ENet. Код ошибки: %s" % error_string(result))
		return

	multiplayer.multiplayer_peer = enet_peer
	if not multiplayer.peer_connected.is_connected(add_player):
		multiplayer.peer_connected.connect(add_player)
	if not multiplayer.peer_disconnected.is_connected(remove_player):
		multiplayer.peer_disconnected.connect(remove_player)

	main_menu.hide()
	$Menu/DollyCamera.hide()
	$Menu/Blur.hide()
	menu_music.stop()
	if options_menu.visible:
		options_menu.hide()

	add_player(multiplayer.get_unique_id())
	upnp_setup.call_deferred()

func _on_join_button_pressed() -> void:
	var address := address_entry.text.strip_edges()
	if address.is_empty():
		push_warning("Введите IP-адрес сервера.")
		return

	enet_peer = ENetMultiplayerPeer.new()
	var result: Error = enet_peer.create_client(address, PORT)
	if result != OK:
		push_error("Не удалось начать подключение к %s. Код ошибки: %s" % [address, error_string(result)])
		return

	multiplayer.multiplayer_peer = enet_peer
	main_menu.hide()
	$Menu/Blur.hide()
	menu_music.stop()
	if options_menu.visible:
		options_menu.hide()

func _on_connected_to_server() -> void:
	print("Успешно подключено к серверу.")

func _on_connection_failed() -> void:
	push_error("Подключение к серверу не удалось.")
	_restore_main_menu()

func _on_server_disconnected() -> void:
	push_warning("Соединение с сервером потеряно.")
	_restore_main_menu()

func _restore_main_menu() -> void:
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	main_menu.show()
	$Menu/DollyCamera.show()
	$Menu/Blur.show()
	menu_music.play()

func _on_options_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		options_menu.show()
	else:
		options_menu.hide()

func _on_music_toggle_toggled(toggled_on: bool) -> void:
	if toggled_on:
		menu_music.play()
	else:
		menu_music.stop()

func add_player(peer_id: int) -> void:
	if get_node_or_null(str(peer_id)) != null:
		return
	var player: Node = Player.instantiate()
	player.name = str(peer_id)
	add_child(player)

func remove_player(peer_id: int) -> void:
	var player: Node = get_node_or_null(str(peer_id))
	if player:
		player.queue_free()

func upnp_setup() -> void:
	var upnp := UPNP.new()
	var discover_result: int = upnp.discover()
	if discover_result != UPNP.UPNP_RESULT_SUCCESS:
		push_warning("UPnP: поиск маршрутизатора не удался. Код: %s" % discover_result)
		return

	var gateway := upnp.get_gateway()
	if gateway == null or not gateway.is_valid_gateway():
		push_warning("UPnP: совместимый интернет-шлюз не найден.")
		return

	var mapping_result: int = upnp.add_port_mapping(PORT, PORT, "", "UDP")
	if mapping_result != UPNP.UPNP_RESULT_SUCCESS:
		push_warning("UPnP: не удалось открыть UDP-порт %s. Код: %s" % [PORT, mapping_result])
		return

	var external_ip: String = upnp.query_external_address()
	if external_ip.is_empty():
		push_warning("UPnP: внешний IP-адрес получить не удалось.")
	else:
		print("Сервер запущен. Внешний адрес для подключения: %s:%s" % [external_ip, PORT])
