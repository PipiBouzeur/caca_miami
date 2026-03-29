extends Node

# Signaux pour prévenir l'UI quand ça change
signal score_updated(new_score: int)
signal combo_updated(combo: int, time_left_percent: float)

var total_score: int = 0
var combo_count: int = 0
var combo_timer: float = 0.0
const COMBO_MAX_TIME: float = 3.5 # Secondes pour tuer le prochain ennemi

func _process(delta: float) -> void:
	if combo_timer > 0:
		combo_timer -= delta
		# On envoie le pourcentage de temps restant pour la barre de combo
		combo_updated.emit(combo_count, (combo_timer / COMBO_MAX_TIME) * 100)
		
		if combo_timer <= 0:
			_reset_combo()

func add_kill():
	combo_count += 1
	combo_timer = COMBO_MAX_TIME
	
	# Calcul du score : 100 points de base * le multiplicateur de combo
	var points = 100 * combo_count
	total_score += points
	
	score_updated.emit(total_score)
	combo_updated.emit(combo_count, 100.0)

func _reset_combo():
	combo_count = 0
	combo_updated.emit(0, 0.0)

func reset_game():
	total_score = 0
	combo_count = 0
	combo_timer = 0.0
	score_updated.emit(total_score)
	combo_updated.emit(0, 0.0)
