extends Control

var peer = WebRTCPeerConnection.new()

func _ready() -> void:
	peer.initialize({
		"iceServers": [{
			"urls": "stun:stun.l.google.com:19302"
		}]
	})
	
	peer.session_description_created.connect(on_session_description_created)
	peer.ice_candidate_created.connect(on_ice_candiate_created)
	
func on_session_description_created(type: String, sdp: String):
	pass
	
func on_ice_candiate_created(media: String, index: int, name: String):
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
