class_name Actor extends CharacterBody2D

const SPEED: int = 90
const BLOOD_SPLATTER: PackedScene = preload("res://scenes/blood_splatter.tscn")

var hp: float = 1
var _is_dying: bool = false

@onready var _gun: Gun = $Gun
@onready var _blood_particles: GPUParticles2D = $BloodParticles
@onready var _sprite: Node2D = get_node_or_null("PlayerSprite") if has_node("PlayerSprite") else get_node_or_null("Sprite2D")


func heal_hurt(damage: int) -> void:
	hp += damage
	
	if damage < 0:
		_spawn_blood()

	if hp <= 0:
		_die()

func _spawn_blood() -> void:
	# 1. Tache de sang au sol
	var inst: BloodSplatter = BLOOD_SPLATTER.instantiate()
	get_tree().current_scene.add_child(inst)
	inst.start(global_position)
	
	# 2. Explosion de particules
	if _blood_particles:
		_blood_particles.restart()
		_blood_particles.emitting = true

func _die() -> void:
	if _is_dying:
		return
	_is_dying = true
	
	# Désactive les collisions
	set_collision_layer_value(2, false)
	set_collision_mask_value(1, false)

	if _sprite:
		_sprite.hide()

	if _gun:
		_gun.hide()

	if self is Player:
		await get_tree().create_timer(0.6).timeout
		RunManager.end_run()
	else:
		if _blood_particles:
			await get_tree().create_timer(_blood_particles.lifetime).timeout
		queue_free()
