extends Node
class_name Health

@export var is_player: bool = false

func take_damage():
	if is_player:
		# Si le joueur meurt, on recommence la salle instantanément
		get_tree().reload_current_scene()
	else:
		# Si l'ennemi meurt, on le supprime (on pourra ajouter du sang plus tard)
		get_parent().queue_free()
