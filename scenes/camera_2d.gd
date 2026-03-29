extends Camera2D
class_name GameCamera

@export_group("Cible")
@export var target: Node2D # Glisse ton Player ici dans l'inspecteur
@export var mouse_influence: float = 0.4 # 0.1 = proche du joueur / 0.4 = vision très lointaine

@export_group("Lissage & Shake")
@export var follow_speed: float = 10.0
var shake_intensity: float = 0.0
var shake_fade: float = 35.0

func _ready() -> void:
	# 1. On active la caméra
	make_current()
	
	# 2. On la détache du mouvement parent pour qu'elle soit libre
	top_level = true 
	
	# 3. ÉVITE LE BUG DU NOIR : On se téléporte immédiatement sur le joueur au lancement
	if target:
		global_position = target.global_position
	elif get_tree().get_first_node_in_group("player"):
		target = get_tree().get_first_node_in_group("player")
		global_position = target.global_position

func _process(delta: float) -> void:
	if not target: 
		# Tentative de récupération automatique si target est vide
		target = get_tree().get_first_node_in_group("player")
		return

	# --- CALCUL DE LA POSITION "HOTLINE MIAMI" ---
	var mouse_pos = get_global_mouse_position()
	
	# On trouve le point entre le joueur et la souris selon l'influence
	var target_pos = target.global_position.lerp(mouse_pos, mouse_influence)
	
	# Mouvement fluide vers cette position
	global_position = global_position.lerp(target_pos, follow_speed * delta)

	# --- GESTION DU SCREEN SHAKE ---
	if shake_intensity > 0:
		shake_intensity = lerp(shake_intensity, 0.0, shake_fade * delta)
		offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_intensity
	else:
		offset = Vector2.ZERO

# Fonction à appeler depuis le script du joueur ou du flingue
func apply_shake(intensity: float):
	shake_intensity = intensity
