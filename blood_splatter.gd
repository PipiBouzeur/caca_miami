extends Sprite2D
class_name BloodSplatter

# PRECHARGEMENT DES TEXTURES (Améliore les performances)
const TEXTURES = [
	preload("res://Art/BloodSplatter1.png"),       
	preload("res://Art/BloodSplatter2.png"),      
	preload("res://Art/BloodSplatter3.png")       
]

@onready var _sound: AudioStreamPlayer2D = $Sound  # Récupère le nœud audio

func start(start_pos: Vector2) -> void:
	global_position = start_pos                    # Place la tache au point d'impact
	rotation_degrees = randf_range(0, 360)         # Rotation aléatoire complète
	
	# RANDOMISATION VISUELLE
	texture = TEXTURES.pick_random()               # Choisit une image au hasard
	
	# Petite variation de taille pour plus de réalisme
	var random_scale = randf_range(0.8, 1.2)        # Entre 80% et 120% de la taille
	scale = Vector2(random_scale, random_scale)     # Applique la taille
	
	_sound.play()                                  # Joue le son de l'impact
	
