extends Node


func get_four_direction_vector(diagonal_allowed: bool) -> Vector2:
	var velocity: Vector2 = Vector2.ZERO
	if Input.is_action_pressed("ui_left"):
		velocity.x -= 1
	elif Input.is_action_pressed("ui_right"):
		velocity.x += 1 
		
	if diagonal_allowed or is_zero_approx(velocity.x):
		if Input.is_action_pressed("ui_up"):
			velocity.y -= 1
		elif Input.is_action_pressed("ui_down"):
			velocity.y += 1
			
	if velocity != Vector2.ZERO:
		velocity = velocity / velocity.length()
	
	return velocity 

func add_with_random_spread(value: float, spread: float) -> float:
	return value + randf_range(-spread, spread)
