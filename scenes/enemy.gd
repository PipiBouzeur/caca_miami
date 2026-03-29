class_name Enemy extends Actor

# --- PRÉCHARGEMENTS ---
const BLOOD_SCENE = preload("res://scenes/blood_splatter.tscn")
const FLOATING_POINTS_SCENE = preload("res://scenes/floating_points.tscn") # Vérifie le chemin !

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D

# --- STATS IA (Randomisées pour le naturel) ---
var reaction_time: float
var accuracy_error: float
var hunt_speed_mult: float
var rotation_speed: float

# --- VARIABLES D'ÉTAT ---
var last_known_position: Vector2 = Vector2.ZERO
var is_alerted: bool = false
var is_ready: bool = false
var vision_timer: float = 0.0
var roam_timer: float = 0.0

func _ready() -> void:
	hp = 1
	# On rend chaque ennemi unique
	reaction_time = randf_range(0.4, 0.8)
	accuracy_error = randf_range(0.1, 0.3)
	hunt_speed_mult = randf_range(0.5, 0.7)
	rotation_speed = randf_range(6.0, 10.0)
	
	# Configuration de la navigation et de l'évitement
	nav_agent.avoidance_enabled = true
	nav_agent.radius = 20.0 # "Bulle" physique pour ne pas se traverser
	nav_agent.velocity_computed.connect(_on_velocity_computed)
	
	# Petit délai pour laisser la map se charger
	await get_tree().physics_frame
	is_ready = true

func _physics_process(delta: float) -> void:
	if hp <= 0 or not is_ready: return
	
	var player = get_tree().get_first_node_in_group("player")
	if not player or player.hp <= 0: return

	var can_see = _check_vision(player)

	# --- MACHINE À ÉTATS ---
	if can_see:
		# ÉTAT : CHASSE
		is_alerted = true
		last_known_position = player.global_position
		_smooth_look_at(player.global_position, delta)
		
		if global_position.distance_to(player.global_position) > 150:
			_request_move(player.global_position, hunt_speed_mult)
		else:
			_request_move(global_position, 0) # Trop proche, on s'arrête
		
		# Logique de tir
		vision_timer += delta
		if vision_timer >= reaction_time:
			_gun.shoot(player.global_position)
	
	elif is_alerted:
		# ÉTAT : RECHERCHE (va à la dernière position vue)
		vision_timer = 0.0
		_request_move(last_known_position, hunt_speed_mult)
		_smooth_look_at(last_known_position, delta)
		if global_position.distance_to(last_known_position) < 40:
			is_alerted = false
	
	else:
		# ÉTAT : PATROUILLE (Roaming)
		_do_roaming(delta)

# --- SYSTÈME DE DÉGÂTS ET MORT ---

func heal_hurt(amount: int) -> void:
	if hp <= 0: return
	super.heal_hurt(amount)
	
	if amount < 0:
		_spawn_blood_splash() # Giclée de sang
		
	if hp <= 0:
		_die()

func _die() -> void:
	# 1. Mise à jour du score global (Autoload)
	if is_instance_valid(ScoreManager):
		ScoreManager.add_kill()
		
		# --- CALCUL ET AFFICHAGE DES POINTS FLOTTANTS ---
		if FLOATING_POINTS_SCENE:
			# Récupération du combo actuel pour calculer les points
			var points_earned = 100 * ScoreManager.combo_count
			
			# Instance de la scène flottante
			var points_inst = FLOATING_POINTS_SCENE.instantiate()
			
			# --- LA CORRECTION EST ICI ---
			# On ajoute les points à la scène principale (le niveau "Room")
			# pour qu'ils soient indépendants de l'ennemi.
			get_tree().current_scene.add_child(points_inst)
			
			# MAINTENANT on fixe la position globale, après l'avoir ajouté à la scène
			points_inst.global_position = global_position
			points_inst.position.x += randf_range(-20, 20) # Décale un peu à gauche ou à droite
			
			# Mise à jour du texte
			points_inst.get_node("Label").text = "+" + str(points_earned)
	
	# 2. Suppression de l'ennemi
	queue_free()

# --- LOGIQUE DE SANG (Gestion Mur vs Sol) ---

func _spawn_blood_splash() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if not player: return
	
	# Direction opposée au joueur (impact de balle)
	var dir_away = player.global_position.direction_to(global_position)
	
	# Raycast pour détecter les murs (Layer 5 / bitmask 16)
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(
		global_position, 
		global_position + (dir_away * 65.0)
	)
	query.collision_mask = 16 
	query.exclude = [self]
	
	var result = space_state.intersect_ray(query)
	var blood = BLOOD_SCENE.instantiate()
	get_tree().current_scene.add_child(blood)
	
	if result:
		# Touche un mur : on plaque la tache dessus
		blood.global_position = result.position
		blood.z_index = 5 # Au-dessus des murs
		blood.scale.y *= 0.5 # Illusion de perspective
	else:
		# Touche rien : tombe au sol
		blood.global_position = global_position + (dir_away * randf_range(15, 35))
		blood.z_index = -1 # Sous les personnages

# --- NAVIGATION ET VISION ---

func _request_move(target_pos: Vector2, mult: float):
	nav_agent.target_position = target_pos
	var next_pos = nav_agent.get_next_path_position()
	var dir = global_position.direction_to(next_pos)
	
	# On envoie la vitesse souhaitée à l'agent d'évitement
	nav_agent.set_velocity(dir * (SPEED * mult))

# Appelé par le NavigationAgent après calcul des voisins (évite les collisions)
func _on_velocity_computed(safe_velocity: Vector2):
	# On ajoute de l'inertie (lerp) pour le feeling Hotline Miami
	velocity = velocity.lerp(safe_velocity, 10.0 * get_physics_process_delta_time())
	move_and_slide()

func _check_vision(target: Node2D) -> bool:
	var space = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, target.global_position)
	query.collision_mask = 1 | 16 # Joueur + Murs
	query.exclude = [self]
	var res = space.intersect_ray(query)
	return res and res.collider.is_in_group("player")

func _smooth_look_at(target_pos: Vector2, delta: float):
	var target_angle = global_position.direction_to(target_pos).angle()
	rotation = lerp_angle(rotation, target_angle, rotation_speed * delta)

func _do_roaming(delta: float):
	roam_timer += delta
	if roam_timer > 4.0:
		# Choisit un point de promenade aléatoire
		var random_offset = Vector2(randf_range(-200, 200), randf_range(-200, 200))
		nav_agent.target_position = global_position + random_offset
		roam_timer = 0.0
	
	_request_move(nav_agent.target_position, 0.3)
	
	# En patrouille, on tourne doucement vers là où on marche
	if velocity.length() > 20: 
		_smooth_look_at(global_position + velocity, delta * 0.5)
