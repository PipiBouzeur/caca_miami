extends Node2D

func _ready() -> void:
	# On part d'un scale de 0 pour un effet d'apparition
	scale = Vector2.ZERO
	
	var tween = create_tween()
	
	# 1. APPARITION ET MONTÉE DOUCE (Parallel)
	tween.set_parallel(true)
	
	# Distance réduite à 60px (au lieu de 100) et temps monté à 1.2s (au lieu de 0.6)
	tween.tween_property(self, "position:y", position.y - 60, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	# Le texte grossit vite au début (0.2s) puis reste stable
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# 2. DISPARITION PROGRESSIVE (Chain)
	# On attend que la montée soit bien entamée avant de disparaître
	tween.set_parallel(false)
	# On commence à s'effacer après 0.6s de vol
	tween.chain().tween_property(self, "modulate:a", 0.0, 0.6).set_delay(0.6)
	
	# 3. SUPPRESSION
	tween.finished.connect(queue_free)
