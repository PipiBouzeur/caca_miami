extends RigidBody2D

# La force avec laquelle la porte essaie de se refermer (à ajuster)
@export var return_force: float = 3000.0 

var initial_rotation: float

func _ready() -> void:
	# Au lancement du jeu, la porte mémorise son angle exact (fermée)
	initial_rotation = global_rotation

func _physics_process(_delta: float) -> void:
	# 1. On calcule l'écart entre son angle actuel et son angle mémorisé
	# wrapf permet de toujours prendre le chemin le plus court pour se refermer
	var angle_difference: float = wrapf(initial_rotation - global_rotation, -PI, PI)
	
	# 2. On applique une force rotative (torque) pour la repousser vers sa position initiale
	apply_torque(angle_difference * return_force)
