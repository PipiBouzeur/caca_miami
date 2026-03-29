extends Sprite2D
class_name Gun

const BULLET: PackedScene = preload("res://scenes/bullet.tscn")
var data: GunData = Data.guns.submachine_gun

@onready var ammo: int = data.rounds
@onready var ammo_count: int = data.rounds * 2

# NŒUDS (Vérifiés d'après ton image)
@onready var _fire_sound: AudioStreamPlayer2D = $FireGun
@onready var _reload_sound: AudioStreamPlayer2D = $Reload
@onready var _out_of_ammo_click: AudioStreamPlayer2D = $OutOfAmmoClick
@onready var _fire_rate_timer: Timer = $FireRate
@onready var _reload_timer: Timer = $ReloadTime

func _ready() -> void:
	await get_tree().process_frame
	_update_ui()

func shoot(target_pos: Vector2 = Vector2.ZERO) -> bool:
	# 1. Empêche de tirer (ou de cliquer) si le timer tourne
	if !_fire_rate_timer.is_stopped() or !_reload_timer.is_stopped():
		return false
	
	# 2. GESTION DES MUNITIONS VIDES
	if ammo <= 0:
		if ammo_count > 0: 
			_handle_reload()
		else:
			# --- LE FIX POUR LE CLIC ---
			# On joue le son de clic
			if _out_of_ammo_click: _out_of_ammo_click.play()
			# On lance le timer de cadence de tir pour espacer les clics !
			_fire_rate_timer.start(data.fire_rate) 
		return false
	
	# 3. CRÉATION DE LA BALLE
	var bullet: Bullet = BULLET.instantiate()
	get_tree().current_scene.add_child(bullet)
	
	var final_target = target_pos if target_pos != Vector2.ZERO else get_global_mouse_position()
	var direction = global_position.direction_to(final_target)
	
	bullet.start(global_position, direction, get_parent())
	
	# 4. EFFETS DE TIR
	ammo -= 1
	if _fire_sound: _fire_sound.play()
	_fire_rate_timer.start(data.fire_rate)
	_update_ui()
	
	return true

func _handle_reload() -> void:
	if !_reload_timer.is_stopped(): return
	if _reload_sound: _reload_sound.play()
	_reload_timer.start(data.reload_time)
	
	await _reload_timer.timeout
	
	var needed = data.rounds - ammo
	var transfer = min(needed, ammo_count)
	ammo += transfer
	ammo_count -= transfer
	_update_ui()

func _update_ui() -> void:
	# On vérifie si le parent du flingue est dans le groupe "player"
	var is_player = get_parent().is_in_group("player")
	Events.ammo_updated.emit(ammo, ammo_count, is_player)
