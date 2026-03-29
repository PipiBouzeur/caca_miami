class_name Player extends Actor

# --- RÉGLAGES ---
@export var acceleration: float = 15.0
@export var friction: float = 12.0
@export var push_force: float = 50.0

# --- NŒUDS ---
@onready var _animated_sprite: AnimatedSprite2D = $PlayerSprite
# On garde ta référence au son de clic vide
@onready var _out_of_ammo_sound: AudioStreamPlayer2D = $Gun/_out_of_ammo_click 

func _ready() -> void:
	hp = 3
	add_to_group("player")
	# On s'assure que la caméra globale nous cible au départ
	_update_camera_target()

func _physics_process(delta: float) -> void:
	if hp <= 0: return

	# 1. MOUVEMENT AVEC INERTIE (Feeling Hotline Miami)
	var input_dir = Tools.get_four_direction_vector(true)
	
	if input_dir != Vector2.ZERO:
		velocity = velocity.lerp(input_dir * SPEED, acceleration * delta)
	else:
		velocity = velocity.lerp(Vector2.ZERO, friction * delta)
	
	move_and_slide()
	
	# 2. ROTATION VERS SOURIS GLOBALE
	look_at(get_global_mouse_position())

	# 3. ANIMATIONS
	if velocity.length() < 10:
		_animated_sprite.play("default")
	else:
		_animated_sprite.play("walk")
	
	# 4. GESTION DU TIR ET DU SHAKE
	if Input.is_action_pressed("left_click_pressed"):
		var success = _gun.shoot()
		
		if success:
			# Appel au Screen Shake de la caméra globale
			_apply_camera_shake(0.3) 
		
		# GESTION DU SON "CLIC" (Si plus aucune munition)
		elif _gun.ammo <= 0 and _gun.ammo_count <= 0:
			if Input.is_action_just_pressed("left_click_pressed"):
				if _out_of_ammo_sound: _out_of_ammo_sound.play()

	# 5. SYSTÈME DE POUSSÉE (Portes / RigidBody2D)
	_handle_pushing()

# --- FONCTIONS DE SOUTIEN ---

func _handle_pushing() -> void:
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider is RigidBody2D:
			# On pousse dans la direction opposée à la normale de collision
			collider.apply_central_impulse(-collision.get_normal() * push_force)

func _apply_camera_shake(intensity: float) -> void:
	var cam = get_viewport().get_camera_2d()
	# On vérifie si c'est bien notre GameCamera qui a la méthode apply_shake
	if cam and cam.has_method("apply_shake"):
		cam.apply_shake(intensity * 30.0) # On multiplie par 30 pour l'échelle du nouveau script

func _update_camera_target() -> void:
	var cam = get_viewport().get_camera_2d()
	if cam and "target" in cam:
		cam.target = self

func _die():
	# On remet les compteurs à zéro
	if is_instance_valid(ScoreManager):
		ScoreManager.reset_game()
	
	# Tu peux ajouter ici un effet de "Game Over" ou de particules de sang
	super._die()
