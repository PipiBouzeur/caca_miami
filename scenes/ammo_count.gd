extends Label

func _ready() -> void:
	# On se connecte au nouveau signal avec 3 arguments
	Events.ammo_updated.connect(_on_events_ammo_updated)

func _on_events_ammo_updated(ammo_size: int, ammo_count: int, is_player: bool) -> void:
	# SI CE N'EST PAS LE JOUEUR QUI A TIRÉ, ON IGNORE
	if not is_player:
		return
	
	# Formatage rapide avec des zéros (ex: 05/08)
	var size_text = "%02d" % ammo_size
	var count_text = "%02d" % ammo_count
	
	text = size_text + "/" + count_text
