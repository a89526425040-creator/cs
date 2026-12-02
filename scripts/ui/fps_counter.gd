extends Label

var fps_bool := false
var ping_bool := false

func _process(_delta: float) -> void:
	var fps_text := "FPS %s\n" % Engine.get_frames_per_second() if fps_bool else ""
	var ping_text := ""
	if ping_bool:
		ping_text = "PING —"
		if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
			var peer_id := 1
			if multiplayer.is_server():
				var connected_peers := multiplayer.get_peers()
				if not connected_peers.is_empty():
					peer_id = connected_peers[0]
				else:
					peer_id = 0
			if peer_id != 0:
				var enet: ENetMultiplayerPeer = multiplayer.multiplayer_peer as ENetMultiplayerPeer
				var peer: ENetPacketPeer = enet.get_peer(peer_id)
				if peer != null:
					var ping_ms := int(peer.get_statistic(ENetPacketPeer.PeerStatistic.PEER_ROUND_TRIP_TIME))
					ping_text = "PING %s ms" % ping_ms
	text = fps_text + ping_text

func _on_fps_counter_toggled(toggled_on: bool) -> void:
	fps_bool = toggled_on

func _on_ping_toggled(toggled_on: bool) -> void:
	ping_bool = toggled_on
