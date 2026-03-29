extends CharacterBody2D
class_name Bullet

const SPEED: int = 800
const DAMAGE: int = 1
const SHELL_CASING: PackedScene = preload("res://scenes/shell_casing.tscn")

var shooter: Node2D # Qui a tiré la balle

func _physics_process(_delta: float) -> void:
	# Si la balle touche n'importe quoi (mur ou perso)
	if move_and_slide():
		var collision = get_last_slide_collision()
		if collision:
			var collider = collision.get_collider()
			
			if collider is Actor:
				# --- CORRECTION DE L'ERREUR ---
				# On vérifie si le tireur existe encore en mémoire avant de comparer
				if is_instance_valid(shooter):
					# Logique anti tir-ami classique
					if (shooter is Enemy and not collider is Enemy) or (not shooter is Enemy and collider is Enemy):
						collider.heal_hurt(-DAMAGE)
				else:
					# Si le tireur est mort entre temps, on blesse quand même la cible
					# (Une balle perdue reste dangereuse !)
					collider.heal_hurt(-DAMAGE)

			# La balle disparaît au premier impact (mur ou perso)
			queue_free()

func start(start_pos: Vector2, direction: Vector2, source: Node2D) -> void:
	global_position = start_pos
	shooter = source
	velocity = direction * SPEED
	
	# Rotation du sprite (ajustée selon ton image)
	rotation = direction.angle() + (PI / 2.0)

	# La balle ignore physiquement son propre tireur au spawn
	if is_instance_valid(source):
		add_collision_exception_with(source)

	# Création de la douille (effet visuel)
	if SHELL_CASING:
		var inst = SHELL_CASING.instantiate()
		get_tree().current_scene.add_child(inst)
		if inst.has_method("start"):
			inst.start(start_pos)
