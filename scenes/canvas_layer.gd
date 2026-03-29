extends CanvasLayer

# --- RÉFÉRENCES AUX NŒUDS DE TON HBOX ---
@onready var combo_label: Label = $MarginContainer/HBoxContainer/ComboLabel
@onready var combo_bar: ProgressBar = $MarginContainer/HBoxContainer/ComboBar
@onready var score_label: Label = $MarginContainer/HBoxContainer/ScoreLabel # Si tu l'as ajouté

# Couleurs pour le feedback
const COLOR_COMBO = Color.YELLOW
const COLOR_DANGER = Color.RED

func _ready() -> void:
	# On se connecte aux signaux de l'Autoload ScoreManager
	# (Vérifie bien que ScoreManager est bien dans tes Autoloads !)
	if is_instance_valid(ScoreManager):
		ScoreManager.combo_updated.connect(_on_combo_updated)
		ScoreManager.score_updated.connect(_on_score_updated)
	
	# Initialisation : tout est caché
	combo_label.hide()
	combo_bar.hide()
	if score_label: score_label.text = "000000"

# --- MISE À JOUR DU COMBO ET DE LA BARRE ---
func _on_combo_updated(combo: int, time_left_percent: float):
	if combo > 1:
		# On affiche le combo
		combo_label.show()
		combo_bar.show()
		combo_label.text = "X" + str(combo) + " COMBO"
		combo_bar.value = time_left_percent
		
		# Feedback visuel : la barre clignote en rouge quand le temps presse
		if time_left_percent < 25:
			# Petite animation de pulsation rouge
			combo_bar.modulate = COLOR_DANGER if Engine.get_frames_drawn() % 10 < 5 else COLOR_COMBO
		else:
			combo_bar.modulate = COLOR_COMBO
			
		# Petit effet de "pop" quand le combo augmente
		var tween = create_tween()
		tween.tween_property(combo_label, "scale", Vector2(1.2, 1.2), 0.05)
		tween.tween_property(combo_label, "scale", Vector2.ONE, 0.1)
		
	else:
		# Combo perdu ou pas encore actif
		combo_label.hide()
		combo_bar.hide()

# --- MISE À JOUR DU SCORE GLOBAL (Si ajouté) ---
func _on_score_updated(new_score: int):
	if score_label:
		# Formatage avec zéros (ex: 001200)
		score_label.text = "%06d" % new_score
